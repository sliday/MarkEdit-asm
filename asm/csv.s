// csv.s: CSV scanner, tidy text, row index, one cell. Contract: FORMATS.md.
//   _c_scan(x0 text, x1 len, x2 cls, x3 toc, x4 scratch) -> x0 offset of a quote with no end, or -1
//   _c_tidy(x0 text, x1 len, x2 out, x3 scratch) -> x0 -1: every text has a reading
//   _c_index(x0 text, x1 len, x2 rows) -> x0 rows, x1 columns of the widest row, w2 separator
//   _c_cell(x0 text, x1 len, x2 row start, x3 column, w4 separator, x5 out) -> x0 pointer, x1 bytes or -1
// All four go 64 bytes at a time with one bit for each byte. A prefix XOR of the quote bits tells which bytes are in
// quotes; that is right only while each quote that opens stands at the start of a field or right after a quote.
// QFIX finds the first quote that breaks this, drops it with all others up to the next separator or LF (they are
// plain data), and tries again. Each try uses up one field, so a block needs at most 22.
.include "defs.inc"
.section __TEXT,__text,regular,pure_instructions
.globl _c_scan, _c_tidy, _c_index, _c_cell

// Fixed in all routines: v16 separator  v17 quote  v18 LF  v19 bit weights  v23 all ones. v0-v3 = the 64 bytes
.macro CONSTS tmp
    movi  v17.16b, #'"'
    movi  v18.16b, #10
    LA    \tmp, _rt_bits
    ldr   q19, [\tmp]
    movi  v23.16b, #0xff
.endm

// bit i of dst = byte i of the block is the byte in v\c
.macro EQ c, dst
    cmeq  v4.16b, v0.16b, v\c\().16b
    cmeq  v5.16b, v1.16b, v\c\().16b
    cmeq  v6.16b, v2.16b, v\c\().16b
    cmeq  v7.16b, v3.16b, v\c\().16b
    and   v4.16b, v4.16b, v19.16b
    and   v5.16b, v5.16b, v19.16b
    and   v6.16b, v6.16b, v19.16b
    and   v7.16b, v7.16b, v19.16b
    addp  v4.16b, v4.16b, v5.16b
    addp  v6.16b, v6.16b, v7.16b
    addp  v4.16b, v4.16b, v6.16b
    addp  v4.16b, v4.16b, v4.16b
    fmov  \dst, d4
.endm

// q quotes, b separators and LF -> q without the plain ones, ins = bytes in quotes (from the opening quote on, without
// the closing one). Carried from block to block: in = 0 or -1, ok = 1 if a quote as the next byte would open
.macro QFIX q, b, ins, in, ok, t1, t2, t3
    mov   \ins, \in
    cbz   \q, Lqn\@
Lqa\@:
    fmov  d4, \q
    pmull v4.1q, v4.1d, v23.1d
    fmov  \ins, d4
    eor   \ins, \ins, \in
    orr   \t1, \b, \q
    orr   \t1, \ok, \t1, lsl #1
    and   \t2, \q, \ins
    bics  \t2, \t2, \t1                     // opens where it must not
    b.eq  Lqe\@
    sub   \t3, \t2, #1
    bic   \t2, \t3, \t2                     // the bits below the first of them
    bic   \t3, \b, \t2
    sub   \t1, \t3, #1
    bic   \t1, \t1, \t3                     // the bits below the next separator or LF
    bic   \t1, \t1, \t2
    bic   \q, \q, \t1
    b     Lqa\@
Lqe\@:
    asr   \in, \ins, #63
Lqn\@:
    orr   \t1, \b, \q
    lsr   \ok, \t1, #63
.endm

.macro POP dst, x                           // number of set bits
    fmov  d4, \x
    cnt   v4.8b, v4.8b
    addv  b4, v4.8b
    fmov  \dst, s4
.endm

.macro CTZ dst, x
    rbit  \dst, \x
    clz   \dst, \dst
.endm

// Separator of a text. In: x0 text, x1 len. Out: x0 start after a BOM, x1 end, w2 separator, and v16-v19, v23 set.
// One pass: here a quote opens after any of the four candidates. A line is a row, so LF in quotes does not end it.
//   x3 in  x4 ok  x5 rows to go  x6 1 = the byte before ended a row  v24, v25 the four counts
.p2align 4
Lsep:
    add   x1, x0, x1
    ldr   w9, [x0]
    and   w9, w9, #0xffffff
    mov   w10, #0xbbef
    movk  w10, #0xbf, lsl #16
    cmp   w9, w10
    b.ne  1f
    add   x0, x0, #3
1:  CONSTS x9
    movi  v16.16b, #','
    movi  v20.16b, #';'
    movi  v21.16b, #9
    movi  v22.16b, #'|'
    movi  v24.2d, #0
    movi  v25.2d, #0
    mov   x2, x0
    mov   x3, #0
    mov   x4, #1
    mov   x5, #10
    mov   x6, #1
2:  cmp   x2, x1
    b.hs  5f
    ldp   q0, q1, [x2]
    ldp   q2, q3, [x2, #32]
    add   x2, x2, #64
    EQ    16, x9
    EQ    20, x10
    EQ    21, x11
    EQ    22, x12
    EQ    18, x13
    EQ    17, x14
    orr   x15, x9, x10
    orr   x16, x11, x12
    orr   x15, x15, x13
    orr   x15, x15, x16
    QFIX  x14, x15, x16, x3, x4, x7, x8, x17
    bic   x13, x13, x16                     // row ends
    orr   x7, x6, x13, lsl #1
    lsr   x6, x13, #63
    bics  x7, x13, x7                       // ends of rows that are not empty
    b.eq  4f
3:  sub   x8, x7, #1
    subs  x5, x5, #1
    b.eq  6f
    ands  x7, x7, x8
    b.ne  3b
4:  fmov  d4, x9
    ins   v4.d[1], x10
    fmov  d5, x11
    ins   v5.d[1], x12
    dup   v6.2d, x16
    bic   v4.16b, v4.16b, v6.16b
    bic   v5.16b, v5.16b, v6.16b
    cnt   v4.16b, v4.16b
    cnt   v5.16b, v5.16b
    uaddlp v4.8h, v4.16b
    uaddlp v5.8h, v5.16b
    uaddlp v4.4s, v4.8h
    uaddlp v5.4s, v5.8h
    uadalp v24.2d, v4.4s
    uadalp v25.2d, v5.4s
    cbnz  x5, 2b
5:  fmov  x9, d24
    umov  x10, v24.d[1]
    fmov  x11, d25
    umov  x12, v25.d[1]
    mov   w2, #','
    mov   w13, #';'
    cmp   x10, x9
    csel  x9, x10, x9, hi
    csel  w2, w13, w2, hi
    mov   w13, #9
    cmp   x11, x9
    csel  x9, x11, x9, hi
    csel  w2, w13, w2, hi
    mov   w13, #'|'
    cmp   x12, x9
    csel  w2, w13, w2, hi
    dup   v16.16b, w2
    ret
6:  bic   x8, x8, x7                        // the tenth row ends here: count only the bits below
    orn   x16, x16, x8
    b     4b

// Load 64 bytes at x0 -> x14 separators, x15 LF, both outside quotes; x16 live quotes, x17 bytes in quotes.
// Carried: x3, x4 as in QFIX. Kills x19-x22, v0-v7.
.macro BLOCK
    ldp   q0, q1, [x0]
    ldp   q2, q3, [x0, #32]
    EQ    16, x14
    EQ    18, x15
    EQ    17, x16
    orr   x19, x14, x15
    QFIX  x16, x19, x17, x3, x4, x20, x21, x22
    bic   x14, x14, x17
    bic   x15, x15, x17
.endm

.macro SAVE n                               // frame with x19-x22 and n bytes more, at sp
    stp   x29, x30, [sp, #-48]!
    mov   x29, sp
    stp   x19, x20, [sp, #16]
    stp   x21, x22, [sp, #32]
    .if \n
    sub   sp, sp, #\n
    .endif
.endm
.macro UNSAVE
    mov   sp, x29
    ldp   x19, x20, [sp, #16]
    ldp   x21, x22, [sp, #32]
    ldp   x29, x30, [sp], #48
    ret
.endm

// ---------------------------------------------------------------- index
//   x0 place  x1 end  w2 separator  x5 text  x6 rows arena  x7 cur  x8 limit  x9 most columns
//   x10 separators so far  x11 separators before this row  x12 1 = the byte before ended a row  x13 not 0 = a row has a cell
.p2align 4
_c_index:
    SAVE  16
    stp   x0, x2, [sp]
    bl    Lsep
    ldp   x5, x6, [sp]
    ldp   x7, x8, [x6, #A_CUR]
    sub   x14, x8, x7
    cmp   x14, #8
    b.lo  Loom
    sub   x14, x0, x5
    str   w14, [x7], #4
    mov   x3, #0
    mov   x4, #1
    mov   x9, #0
    mov   x10, #0
    mov   x11, #0
    mov   x12, #1
    mov   x13, #0
    cmp   x0, x1
    b.hs  5f
    .p2align 5
1:  BLOCK
    POP   w20, x14
    cbz   x15, 3f
    POP   w21, x15
    sub   x22, x8, x7
    add   x21, x21, #1                      // and the end of the table
    cmp   x22, x21, lsl #2
    b.lo  Loom
    orr   x21, x12, x15, lsl #1
    bic   x21, x15, x21
    orr   x13, x13, x21                     // ends of rows that are not empty
    lsr   x12, x15, #63
    sub   x22, x0, x5
    add   x22, x22, #1
2:  sub   x16, x15, #1
    bic   x17, x16, x15                     // the bits below this LF
    CTZ   x19, x15
    and   x15, x15, x16
    and   x17, x17, x14
    add   x19, x19, x22
    POP   w17, x17
    str   w19, [x7], #4
    add   x17, x17, x10
    sub   x11, x17, x11
    cmp   x11, x9
    csel  x9, x11, x9, hi
    mov   x11, x17
    cbnz  x15, 2b
    add   x10, x10, x20
    add   x0, x0, #64
    cmp   x0, x1
    b.lo  1b
    b     5f
3:  mov   x12, #0
    add   x10, x10, x20
    add   x0, x0, #64
    cmp   x0, x1
    b.lo  1b
5:  sub   x11, x10, x11                     // the row with no LF at its end
    ldr   w14, [x7, #-4]
    sub   x15, x1, x5
    cmp   x14, x15
    b.eq  6f
    cmp   x11, x9
    csel  x9, x11, x9, hi
    mov   x13, #1
    str   w15, [x7], #4
6:  cmp   x13, #0
    cinc  x1, x9, ne                        // cells = separators + 1
    ldr   x0, [x6, #A_CUR]
    str   x7, [x6, #A_CUR]
    sub   x0, x7, x0
    lsr   x0, x0, #2
    sub   x0, x0, #1
    UNSAVE
Loom:
    bl    _ar_oom
    brk   #1

// ---------------------------------------------------------------- colours
//   x0 place  x1 end  x5 class bytes - text  x6 start of the cell  w7 X_KEY in the first row, else 0
//   x8 1 = the byte before is a live quote  x9 text  x10 end of the cell  x14, x15 as in BLOCK, x16 both
.p2align 4
_c_scan:
    SAVE  16
    stp   x0, x2, [sp]
    bl    Lsep
    ldp   x9, x5, [sp]
    sub   x5, x5, x9
    mov   x3, #0
    mov   x4, #1
    mov   x6, x0
    mov   w7, #X_KEY
    mov   x8, #0
    LA    x2, Lkeep
    movi  v20.16b, #'0'
    movi  v21.16b, #9
    cmp   x0, x1
    b.hs  5f
1:  BLOCK
    cbz   x16, 3f
    // A quote that opens right after a live quote: the two are one quote. Fill ORs the colour of the cell over them:
    // X_ESCAPE has all the bits of X_KEY and X_STRING
    orr   x19, x8, x16, lsl #1
    and   x19, x19, x16
    and   x19, x19, x17
    lsr   x8, x16, #63
    cbz   x19, 4f
    mov   w20, #(X_ESCAPE | X_ESCAPE << 8)
    add   x21, x0, x5
    sub   x21, x21, #1
2:  CTZ   x22, x19
    sub   x17, x19, #1
    strh  w20, [x21, x22]
    ands  x19, x19, x17
    b.ne  2b
    b     4f
3:  mov   x8, #0
4:  orr   x16, x14, x15
    cbz   x16, 7f
6:  CTZ   x20, x16
    add   x10, x0, x20
    bl    Lpaint
    lsr   x21, x15, x20
    tbnz  w21, #0, 8f
    mov   w21, #X_PUNCT
    strb  w21, [x10, x5]
9:  add   x6, x10, #1
    sub   x21, x16, #1
    ands  x16, x16, x21
    b.ne  6b
7:  add   x0, x0, #64
    cmp   x0, x1
    b.lo  1b
5:  mov   x10, x1
    bl    Lpaint
    mov   x0, #-1
    cbz   x3, 6f
    mov   w21, #X_ERROR                     // the cell never closed, so its quote is its first byte
    strb  w21, [x6, x5]
    sub   x0, x6, x9
6:  UNSAVE
8:  mov   w7, #0
    b     9b

// colour of the cell x6..x10. Kills x11-x13, x17, x19, x21, x22, v0-v5. v20 '0' x 16, v21 9 x 16, x2 Lkeep
.p2align 4
Lpaint:
    subs  x11, x10, x6                      // bytes
    b.eq  9f
    mov   w12, w7
    add   x13, x6, x5
    cbnz  w12, 6f
    ldrb  w17, [x6]
    mov   w12, #X_STRING
    cmp   w17, #'"'
    b.eq  6f
    mov   w12, #X_NUMBER
    mov   x19, x6
    cmp   w17, #'-'
    cinc  x19, x19, eq
    ldrb  w17, [x19]
    sub   w17, w17, #'0'
    cmp   w17, #9
    b.hi  9f
    // digits, 16 at a time. The byte at x10 is no digit, so a run ends there at the latest
1:  ldr   q0, [x19], #16
    sub   v0.16b, v0.16b, v20.16b
    cmhi  v0.16b, v0.16b, v21.16b
    shrn  v0.8b, v0.8h, #4
    fmov  x17, d0
    cbz   x17, 1b
    CTZ   x17, x17
    sub   x19, x19, #16
    add   x19, x19, x17, lsr #2
    cmp   x19, x10
    b.eq  6f
    ldrb  w17, [x19]
    cmp   w17, #'.'
    b.ne  3f
    mov   x21, x19
2:  ldrb  w17, [x19, #1]!
    sub   w22, w17, #'0'
    cmp   w22, #9
    b.ls  2b
    sub   x21, x19, x21
    cmp   x21, #1
    b.eq  9f                                // no digit after the dot
    cmp   x19, x10
    b.eq  6f
3:  orr   w17, w17, #0x20
    cmp   w17, #'e'
    b.ne  9f
    ldrb  w17, [x19, #1]!
    sub   w22, w17, #'+'
    cmp   w22, #0
    ccmp  w22, #('-' - '+'), #4, ne
    cinc  x19, x19, eq
    mov   x21, x19
4:  ldrb  w17, [x19], #1
    sub   w17, w17, #'0'
    cmp   w17, #9
    b.ls  4b
    sub   x19, x19, #1
    cmp   x19, x21
    b.eq  9f
    cmp   x19, x10
    b.ne  9f
6:  dup   v1.16b, w12
    subs  x11, x11, #16
    b.ls  8f
7:  ldr   q0, [x13]
    orr   v0.16b, v0.16b, v1.16b
    str   q0, [x13], #16
    subs  x11, x11, #16
    b.hi  7b
8:  neg   x11, x11                          // 0..15 of the next 16 bytes are not ours
    ldr   q2, [x2, x11]
    ldr   q0, [x13]
    and   v1.16b, v1.16b, v2.16b
    orr   v0.16b, v0.16b, v1.16b
    str   q0, [x13]
9:  ret

// ---------------------------------------------------------------- tidy
//   x0 place  x1 end  x2 out arena  x6 start of the cell  w7 first bytes of the cell: [" or ,"  x8 cur  x9 limit
//   x10 end of the cell  x16 separators and LF still to do  v20 control bytes  v21 backslash
.set OPEN_ROW, '[' | '"' << 8
.set NEXT_CELL, ',' | '"' << 8
.p2align 4
_c_tidy:
    SAVE  16
    str   x2, [sp]
    bl    Lsep
    ldr   x2, [sp]
    ldp   x8, x9, [x2, #A_CUR]
    mov   x3, #0
    mov   x4, #1
    mov   x6, x0
    mov   w7, #OPEN_ROW
    movi  v20.16b, #0x20
    movi  v21.16b, #'\\'
    cmp   x0, x1
    b.hs  5f
1:  BLOCK
    orr   x16, x14, x15
    cbz   x16, 4f
2:  CTZ   x20, x16
    add   x10, x0, x20
    bl    Lquote
    lsr   x21, x15, x20
    add   x6, x10, #1
    mov   w7, #NEXT_CELL
    tbz   w21, #0, 3f
    mov   w7, #OPEN_ROW
    mov   w21, #(']' | 10 << 8)
    strh  w21, [x8], #2
3:  sub   x21, x16, #1
    ands  x16, x16, x21
    b.ne  2b
4:  add   x0, x0, #64
    cmp   x0, x1
    b.lo  1b
5:  mov   x10, x1
    mov   x20, #0
    and   w21, w7, #0xff
    cmp   w21, #'['
    ccmp  x6, x1, #0, eq
    b.eq  6f                                // no row after a final LF
    bl    Lquote
    mov   w21, #(']' | 10 << 8)
    strh  w21, [x8], #2
6:  str   x8, [x2, #A_CUR]
    mov   x0, #-1
    UNSAVE

// the cell x6..x10 as [" or ," and a JSON string; only [ for a row with no cell (x15 bit x20 set: a LF ends it).
// Leaves room for the end of the row. Kills x11-x13, x17, x19, x21, x22, v0-v3
// lint: returns x8; clobbers x8, x11-x13, x17, x19, x21, x22, v0-v3; takes x20
.p2align 4
Lquote:
    sub   x11, x10, x6
    add   x12, x11, x11, lsl #1
    lsl   x12, x12, #1                      // 6 bytes for each byte at most: \u0001
    add   x12, x12, #64                     // and the marks, and the last 16-byte store
    sub   x13, x9, x8
    cmp   x13, x12
    b.lo  Loom
    strh  w7, [x8], #2
    mov   x19, x6
    cbz   x11, 7f
    ldrb  w12, [x6]
    cmp   w12, #'"'
    cset  w22, eq                           // 1 = in quotes
    cinc  x19, x19, eq
1:  ldr   q0, [x19]
    cmhi  v1.16b, v20.16b, v0.16b
    cmeq  v2.16b, v0.16b, v17.16b
    cmeq  v3.16b, v0.16b, v21.16b
    orr   v1.16b, v1.16b, v2.16b
    orr   v1.16b, v1.16b, v3.16b
    shrn  v1.8b, v1.8h, #4
    fmov  x12, d1
    str   q0, [x8]
    CTZ   x12, x12
    lsr   x12, x12, #2                      // plain bytes, 0 to 16
    sub   x13, x10, x19
    cmp   x12, x13
    csel  x12, x12, x13, lo
    add   x19, x19, x12
    add   x8, x8, x12
    cmp   x19, x10
    b.eq  6f
    tbnz  w12, #4, 1b
    ldrb  w12, [x19], #1
    cmp   w12, #'"'
    b.ne  3f
    cbz   w22, 2f
    ldrb  w13, [x19]
    sub   w13, w13, #'"'
    cmp   x19, x10
    ccmp  w13, #0, #0, ne
    cset  w22, eq                           // two are one, one alone closes
    cinc  x19, x19, eq
    b.ne  5f
2:  mov   w13, #('\\' | '"' << 8)
    strh  w13, [x8], #2
    b     5f
3:  cmp   w12, #'\\'
    b.eq  4f
    LA    x13, Lctrl
    ldrb  w13, [x13, x12]
    cbz   w13, 8f
    mov   w12, w13
4:  mov   w13, #'\\'
    orr   w13, w13, w12, lsl #8
    strh  w13, [x8], #2
5:  cmp   x19, x10
    b.lo  1b
6:  mov   w12, #'"'
    strb  w12, [x8], #1
    ret
7:  tbz   w7, #0, 6b                        // no bytes: "" but for a row that is empty (bit 0: [ and not ,)
    lsr   x12, x15, x20
    tbz   w12, #0, 6b
    sub   x8, x8, #1
    ret
8:  movz  x13, #0x755c                      // \u00
    movk  x13, #0x3030, lsl #16
    lsr   w17, w12, #4
    add   w17, w17, #'0'
    orr   x13, x13, x17, lsl #32
    and   w17, w12, #15
    add   w12, w17, #'0'
    add   w21, w17, #('a' - 10)
    cmp   w17, #9
    csel  w12, w21, w12, hi
    orr   x13, x13, x12, lsl #40
    str   x13, [x8]
    add   x8, x8, #6
    b     5b

// ---------------------------------------------------------------- one cell
.p2align 4
_c_cell:
    SAVE  0
    mov   x6, x0
    add   x1, x0, x1
    add   x0, x0, x2
    mov   x8, x3
    cbnz  x2, 1f                            // a row start of 0 may stand before a BOM
    ldr   w9, [x0]
    and   w9, w9, #0xffffff
    mov   w10, #0xbbef
    movk  w10, #0xbf, lsl #16
    cmp   w9, w10
    b.ne  1f
    add   x0, x0, #3
1:  cmp   x0, x1
    b.hs  Lc_none
    dup   v16.16b, w4
    CONSTS x9
    mov   x3, #0
    cbnz  x8, 2f
    ldrb  w9, [x0]
    cmp   w9, #10
    b.eq  Lc_none
    b     5f
2:  mov   w7, w4
    mov   x4, #1
3:  BLOCK
    cbz   x15, 4f
    sub   x9, x15, #1
    bic   x9, x9, x15
    and   x14, x14, x9                      // up to the end of the row
4:  POP   w9, x14
    cmp   x8, x9
    b.ls  6f
    cbnz  x15, Lc_none
    sub   x8, x8, x9
    add   x0, x0, #64
    cmp   x0, x1
    b.lo  3b
Lc_none:
    mov   x0, x6
    mov   x1, #-1
    UNSAVE
6:  subs  x8, x8, #1                        // the separator before the cell: bit number x8 of x14
    b.eq  7f
    sub   x9, x14, #1
    and   x14, x14, x9
    b     6b
7:  CTZ   x9, x14
    add   x0, x0, x9
    add   x0, x0, #1
    mov   w4, w7
5:  mov   x7, x0                            // the cell starts here
    ldrb  w9, [x0]
    cmp   w9, #'"'
    b.eq  Lc_quoted
8:  cmp   x7, x1
    b.hs  9f
    ldr   q0, [x7], #16
    cmeq  v1.16b, v0.16b, v16.16b
    cmeq  v2.16b, v0.16b, v18.16b
    orr   v1.16b, v1.16b, v2.16b
    shrn  v1.8b, v1.8h, #4
    fmov  x9, d1
    cbz   x9, 8b
    CTZ   x9, x9
    sub   x7, x7, #16
    add   x7, x7, x9, lsr #2
    sub   x1, x7, x0
    UNSAVE
9:  sub   x1, x1, x0                        // the last cell of a text with no LF at its end
    UNSAVE

Lc_quoted:
    add   x0, x0, #1
    mov   x7, x0
1:  cmp   x7, x1
    b.hs  9b                                // never closed
    ldr   q0, [x7], #16
    cmeq  v1.16b, v0.16b, v17.16b
    shrn  v1.8b, v1.8h, #4
    fmov  x9, d1
    cbz   x9, 1b
    CTZ   x9, x9
    sub   x7, x7, #16
    add   x7, x7, x9, lsr #2
    ldrb  w9, [x7, #1]
    add   x10, x7, #1
    cmp   x10, x1
    b.hs  2f
    cmp   w9, w4
    ccmp  w9, #10, #4, ne
    b.ne  3f
2:  sub   x1, x7, x0                        // one piece, closed at the end of the cell
    UNSAVE
    // Copy without the marks. x0 place  x7 dst  x8 limit  x11 start of the result  w12 1 = in quotes
3:  ldp   x7, x8, [x5, #A_CUR]
    mov   x11, x7
    mov   w12, #1
    mov   v3.16b, v17.16b                   // stop at: a quote, later a separator or LF
    mov   v4.16b, v17.16b
4:  sub   x9, x8, x7
    cmp   x9, #32
    b.lo  Loom
    ldr   q0, [x0]
    str   q0, [x7]
    cmeq  v1.16b, v0.16b, v3.16b
    cmeq  v2.16b, v0.16b, v4.16b
    orr   v1.16b, v1.16b, v2.16b
    shrn  v1.8b, v1.8h, #4
    fmov  x9, d1
    CTZ   x9, x9
    lsr   x9, x9, #2
    sub   x10, x1, x0
    cmp   x9, x10
    csel  x9, x9, x10, lo
    add   x0, x0, x9
    add   x7, x7, x9
    cmp   x0, x1
    b.eq  6f
    tbnz  w9, #4, 4b
    cbz   w12, 6f
    ldrb  w9, [x0, #1]
    add   x0, x0, #1
    cmp   x0, x1
    b.eq  6f
    cmp   w9, #'"'
    b.ne  5f
    strb  w9, [x7], #1
    add   x0, x0, #1
    cmp   x0, x1
    b.lo  4b
    b     6f
5:  mov   w12, #0
    mov   v3.16b, v16.16b
    mov   v4.16b, v18.16b
    b     4b
6:  str   x7, [x5, #A_CUR]
    mov   x0, x11
    sub   x1, x7, x11
    UNSAVE

.section __TEXT,__const
    .p2align 4
Lkeep:                                      // 16 bytes at Lkeep + k: the last k are 0
    .fill 16, 1, 0xff
    .space 16
Lctrl:                                      // the letter after \ for a control byte, 0 = \u00XX
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 'b', 't', 'n', 0, 'f', 'r', 0, 0
    .space 16
