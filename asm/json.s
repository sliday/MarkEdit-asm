// json.s: colours, outline and tidy text of JSON. Contract: FORMATS.md. Owner: json lane.
//   _j_scan(x0 text, x1 len, x2 cls, x3 toc, x4 scratch) -> x0 first error offset or -1
//   _j_tidy(x0 text, x1 len, x2 out, x3 scratch) -> x0 -1, or the offset of the first bad byte
// The state of the grammar is the place in the code; a byte stack holds the kind of each open bracket.
// The zero byte after the text belongs to no token, so the hot paths need no bounds check: byte 0 leads to the end test.
// Offsets: the first byte that no valid text can have there, len if the text ends too soon. Both routines agree, comments aside.
// Worst case per text byte: scratch 1; out 82 (LF, 80 blanks, bracket); toc 5000 lines, each key copied once, so below 1 + 1 MB.
.include "defs.inc"
.section __TEXT,__text,regular,pure_instructions
.globl _j_scan, _j_tidy
// lint: global x12-x15, x19-x29
// lint: global v16-v25

// Registers of both routines
//   x19 cursor  x20 end  x23 stack top  x24 stack base  x27 text
//   x14 Lslide + 15  x15 Lctab  v16 quote  v17 backslash  v18 blank  v19 '0'  v20 10  v21 tab, LF, CR for tbx
// scan: x21 cls - text  x22 first error or 0  x25 last key or 0  x26 end of the last string, before its quote  x28 toc
//   w13 X_PUNCT  w12 X_ERROR  v22 X_STRING  v23 X_KEY
// tidy: x21 write pointer  x22 indent  x28 out  v24 LF and blanks  v25 blanks
.set F_LR,   96
.set F_POS,  104                            // lines are counted up to here
.set F_LINE, 112
.set F_N,    120                            // outline lines so far
.set F_SIZE, 128

.set S_T,   0                               // a value or the end
.set S_VA0, 1                               // after [
.set S_VA,  2                               // after , in an array
.set S_VO,  3                               // after :
.set S_KO0, 4                               // after {
.set S_KO,  5                               // after , in an object
.set S_CO,  6                               // after a key
.set S_EO,  7                               // after a value in an object
.set S_EA,  8                               // after a value in an array

.set T_WORD, 1                              // bits of Lctab
.set T_HEX,  2
.set T_ESC,  4

// w0 = next byte that is no blank, x19 at it
.macro NEXT
    ldrb  w0, [x19]
    cmp   w0, #32
    b.hi  Lnx\@
    bl    Lskip
Lnx\@:
.endm
// x1 = 4 bits for each byte of v0 that is a quote, a backslash or a control byte
.macro SPECIAL
    cmeq  v1.16b, v0.16b, v16.16b
    cmeq  v2.16b, v0.16b, v17.16b
    cmhi  v3.16b, v18.16b, v0.16b
    orr   v1.16b, v1.16b, v2.16b
    orr   v1.16b, v1.16b, v3.16b
    shrn  v1.8b, v1.8h, #4
    fmov  x1, d1
.endm
// x3 past the digits
.macro DIGITS
Ldg\@:
    ldr   q0, [x3]
    sub   v0.16b, v0.16b, v19.16b
    cmhi  v0.16b, v20.16b, v0.16b
    shrn  v0.8b, v0.8h, #4
    fmov  x1, d0
    mvn   x1, x1
    rbit  x4, x1
    clz   x4, x4
    add   x3, x3, x4, lsr #2
    cbz   x1, Ldg\@
.endm
.macro ERR at
    cmp   x22, #0
    csel  x22, \at, x22, eq
.endm
.macro PUNCT
    strb  w13, [x19, x21]
    add   x19, x19, #1
.endm
// a string from its quote at x19, in one colour if it is short and has no escape
.macro STR splat, class
    ldr   q0, [x19, #1]
    SPECIAL
    rbit  x1, x1
    clz   x2, x1
    add   x3, x19, x2, lsr #2
    lsr   x2, x2, #2
    cbz   x1, Lsl\@
    ldrb  w4, [x3, #1]
    cmp   w4, #'"'
    b.ne  Lsl\@
    sub   x4, x14, x2
    ldr   q1, [x4]                          // text after the string gets zeros, it has no colour yet
    and   v1.16b, v1.16b, \splat\().16b
    add   x5, x19, x21
    mov   w4, #\class
    strb  w4, [x5]
    str   q1, [x5, #1]
    add   x26, x3, #1
    add   x19, x3, #2
    b     Lsd\@
Lsl\@:
    mov   w7, #\class
    mov   w8, #X_ESCAPE
    bl    Lstr
Lsd\@:
.endm

// ---------------------------------------------------------------- shared
.p2align 4
Lconsts:
    LA    x14, Lslide
    add   x14, x14, #15
    LA    x15, Lctab
    mov   w13, #X_PUNCT
    mov   w12, #X_ERROR
    movi  v16.16b, #'"'
    movi  v17.16b, #92
    movi  v18.16b, #32
    movi  v19.16b, #'0'
    movi  v20.16b, #10
    ldr   q21, [x14, #17]                   // Lblank
    movi  v22.16b, #X_STRING
    movi  v23.16b, #X_KEY
    ret

.p2align 5
Lskip:
    ldr   q0, [x19]
    cmeq  v1.16b, v0.16b, v18.16b
    tbx   v1.16b, {v21.16b}, v0.16b         // bytes below 16 come from the table, the rest keep the compare
    shrn  v1.8b, v1.8h, #4
    fmov  x1, d1
    mvn   x1, x1
    rbit  x2, x1
    clz   x2, x2
    add   x19, x19, x2, lsr #2
    cbz   x1, Lskip
    ldrb  w0, [x19]
    ret

// Lnumword: a number or word at x19, w0 = its first byte -> x3 its end, w2 0 number, 1 word, 2 bad with x3 at the bad byte
// lint: returns x0-x3
.p2align 5
Lnumword:
    mov   x3, x19
    mov   w2, #0
    sub   w1, w0, #'0'
    cmp   w1, #9
    b.ls  1f
    cmp   w0, #'-'
    b.ne  Lword
    ldrb  w1, [x3, #1]!
    sub   w1, w1, #'0'
    cmp   w1, #9
    b.hi  Lnw_bad
1:  cbnz  w1, 2f
    add   x3, x3, #1                        // no digit may follow a leading zero
    b     3f
2:  DIGITS
3:  ldrb  w0, [x3]
    cmp   w0, #'.'
    b.ne  4f
    ldrb  w1, [x3, #1]!
    sub   w1, w1, #'0'
    cmp   w1, #9
    b.hi  Lnw_bad
    DIGITS
    ldrb  w0, [x3]
4:  orr   w1, w0, #32
    cmp   w1, #'e'
    b.ne  Lnw_end
    ldrb  w1, [x3, #1]!
    mov   w4, #'-'
    cmp   w1, #'+'
    ccmp  w1, w4, #4, ne
    b.ne  5f
    ldrb  w1, [x3, #1]!
5:  sub   w1, w1, #'0'
    cmp   w1, #9
    b.hi  Lnw_bad
    DIGITS
Lnw_end:
    ldrb  w0, [x3]
    ldrb  w1, [x15, w0, uxtw]
    tbnz  w1, #0, Lnw_bad                   // 01, 1.2.3, truex
    ret
Lnw_bad:
    mov   w2, #2
    ret
Lword:
    ldr   w1, [x19]
    movz  w4, #0x7274                       // "true"
    movk  w4, #0x6575, lsl #16
    movz  w5, #0x756e                       // "null"
    movk  w5, #0x6c6c, lsl #16
    mov   w2, #1
    add   x3, x19, #4
    cmp   w1, w4
    ccmp  w1, w5, #4, ne
    b.eq  Lnw_end
    ldr   w1, [x19, #1]
    movz  w4, #0x6c61                       // "alse"
    movk  w4, #0x6573, lsl #16
    add   x3, x19, #5
    cmp   w1, w4
    mov   w5, #'f'
    ccmp  w0, w5, #0, eq
    b.eq  Lnw_end
    LA    x4, Lwords                        // where does it leave the word that starts like it?
    mov   x3, x19
1:  ldrb  w1, [x4], #8
    cbz   w1, Lnw_bad
    cmp   w1, w0
    b.ne  1b
    sub   x4, x4, #8
2:  ldrb  w1, [x3]
    ldrb  w5, [x4], #1
    cmp   w1, w5
    b.ne  Lnw_bad
    add   x3, x3, #1
    b     2b

// ---------------------------------------------------------------- scan
.p2align 5
_j_scan:
    stp   x29, x30, [sp, #-F_SIZE]!
    mov   x29, sp
    stp   x19, x20, [sp, #16]
    stp   x21, x22, [sp, #32]
    stp   x23, x24, [sp, #48]
    stp   x25, x26, [sp, #64]
    stp   x27, x28, [sp, #80]
    mov   x27, x0
    mov   x19, x0
    add   x20, x0, x1
    sub   x21, x2, x0
    mov   x28, x3
    mov   x22, #0
    mov   x25, #0
    mov   x26, #0
    mov   x2, #1
    stp   x0, x2, [x29, #F_POS]
    str   xzr, [x29, #F_N]
    mov   x0, x4
    add   x1, x1, #32
    bl    _ar_alloc
    mov   w1, #2                            // below the stack: no bracket is open
    strb  w1, [x0, #15]
    add   x24, x0, #16
    mov   x23, x24
    bl    Lconsts
    ldr   w0, [x19]
    and   w0, w0, #0xffffff
    mov   w1, #0xbbef                       // BOM
    movk  w1, #0xbf, lsl #16
    cmp   w0, w1
    b.ne  Lt
    add   x19, x19, #3

.p2align 4
Lt: NEXT
    cmp   w0, #'"'
    b.eq  1f
    cmp   w0, #'{'
    b.eq  Lopen_o
    cmp   w0, #'['
    b.eq  Lopen_a
    ldrb  w1, [x15, w0, uxtw]
    mov   w6, #S_T
    tbz   w1, #0, Lwrong
    bl    Lscalar
    b     Lt
1:  STR   v22, X_STRING
    b     Lt

.p2align 4
Lopen_o:
    PUNCT
    mov   w1, #1
    strb  w1, [x23], #1
Lko0:
    NEXT
    cmp   w0, #'"'
    b.eq  Lkey
    mov   w6, #S_KO0
    cmp   w0, #'}'
    b.ne  Lwrong
Lclose:
    PUNCT
Lpop:                                       // to the state after a value of the bracket outside
    sub   x23, x23, #1
    ldrb  w1, [x23, #-1]
    cbz   w1, Lea
    tbz   w1, #0, Lt
    b     Leo
.p2align 4
Lopen_a:
    PUNCT
    strb  wzr, [x23], #1
Lva0:
    NEXT
    cmp   w0, #']'
    b.eq  Lclose
    mov   w6, #S_VA0
    b     1f
Lcomma_a:
    PUNCT
Lva:
    NEXT
    mov   w6, #S_VA
1:  cmp   w0, #'"'
    b.eq  2f
    cmp   w0, #'{'
    b.eq  Lopen_o
    cmp   w0, #'['
    b.eq  Lopen_a
    ldrb  w1, [x15, w0, uxtw]
    tbz   w1, #0, Lwrong
    bl    Lscalar
    b     Lea
2:  STR   v22, X_STRING
Lea:
    NEXT
    cmp   w0, #','
    b.eq  Lcomma_a
    cmp   w0, #']'
    b.eq  Lclose
    mov   w6, #S_EA
    b     Lwrong

.p2align 4
Lcomma_o:
    PUNCT
Lko:
    NEXT
    mov   w6, #S_KO
    cmp   w0, #'"'
    b.ne  Lwrong
Lkey:
    mov   x25, x19
    STR   v23, X_KEY
    sub   x1, x23, x24
    cmp   x1, #1
    b.ne  1f
    bl    Lemit
1:
Lco:
    NEXT
    cmp   w0, #':'
    mov   w6, #S_CO
    b.ne  Lwrong
    PUNCT
    ldrb  w0, [x19]                         // one blank is the usual case
    cmp   w0, #32
    cinc  x19, x19, eq
Lvo:
    NEXT
    cmp   w0, #'"'
    b.eq  2f
    cmp   w0, #'{'
    b.eq  3f
    cmp   w0, #'['
    b.eq  3f
    ldrb  w1, [x15, w0, uxtw]
    mov   w6, #S_VO
    tbz   w1, #0, Lwrong
    bl    Lscalar
    b     Leo
2:  STR   v22, X_STRING
Leo:
    NEXT
    cmp   w0, #','
    b.eq  Lcomma_o
    cmp   w0, #'}'
    b.eq  Lclose
    mov   w6, #S_EO
    b     Lwrong
3:  sub   x1, x23, x24                      // an object or array with a key: outline at depth 2 and 3
    sub   x1, x1, #2
    cmp   x1, #1
    b.hi  4f
    cbz   x25, 4f
    bl    Lemit
    ldrb  w0, [x19]
4:  cmp   w0, #'{'
    b.eq  Lopen_o
    b     Lopen_a

// Lscalar: colour the number or word at x19, w0 = its first byte
.p2align 4
Lscalar:
    mov   x9, x30
    bl    Lnumword
    mov   x30, x9
    cmp   w2, #1
    b.hi  1f
    cinc  w1, w13, eq
    add   w1, w1, #(X_NUMBER - X_PUNCT)     // or X_WORD, the next one
    dup   v1.16b, w1
    b     Lfill
1:  ERR   x3
Lred_word:                                  // the whole run of word bytes from x19 is wrong; x3 = a place in it
    ldrb  w0, [x3]
    ldrb  w1, [x15, w0, uxtw]
    tbz   w1, #0, 2f
    add   x3, x3, #1
    b     Lred_word
2:  movi  v1.16b, #X_ERROR
Lfill:                                      // colour v1 for x19 to x3, x19 = x3
    sub   x4, x3, x19
    add   x5, x19, x21
    mov   x19, x3
    cmp   x4, #16
    b.hi  4f
3:  sub   x6, x14, x4
    ldr   q2, [x6, #1]
    and   v2.16b, v2.16b, v1.16b
    str   q2, [x5]
    ret
4:  str   q1, [x5], #16
    sub   x4, x4, #16
    cmp   x4, #16
    b.hi  4b
    b     3b

// Lstr: any string from its quote at x19. w7 = its colour, w8 = colour of its escapes. x26 = end without the quote
.p2align 4
Lstr:
    mov   x10, x19
    dup   v4.16b, w7
    strb  w7, [x19, x21]
    add   x19, x19, #1
1:  ldr   q0, [x19]
    SPECIAL
    cbnz  x1, 2f
    str   q4, [x19, x21]
    add   x19, x19, #16
    b     1b
2:  rbit  x1, x1
    clz   x1, x1
    lsr   x1, x1, #2
    sub   x2, x14, x1
    ldr   q1, [x2, #1]
    and   v1.16b, v1.16b, v4.16b
    str   q1, [x19, x21]
    add   x19, x19, x1
    ldrb  w0, [x19]
    cmp   w0, #92
    b.eq  5f
    mov   x26, x19
    cmp   w0, #'"'
    b.ne  3f
    strb  w7, [x19, x21]
    add   x19, x19, #1
    ret
3:  ERR   x19                               // control byte, LF or the end
    cmp   w0, #10
    b.eq  4f
    cbnz  w0, 31f
    cmp   x19, x20
    b.hs  4f
31: strb  w12, [x19, x21]
    add   x19, x19, #1
    b     1b
4:  strb  w12, [x10, x21]                   // no end: the opening quote is wrong
    ret
5:  ldrb  w0, [x19, #1]                     // escape
    ldrb  w1, [x15, w0, uxtw]
    add   x3, x19, #1
    tbz   w1, #2, 6f
    add   x5, x19, x21
    strb  w8, [x5]
    strb  w8, [x5, #1]
    ldrb  w0, [x19, #2]!
    cmp   w0, #92
    b.eq  5b
    b     1b
6:  cmp   w0, #'u'
    b.ne  8f
    add   x3, x19, #2
    add   x2, x19, #6
7:  ldrb  w0, [x3]
    ldrb  w1, [x15, w0, uxtw]
    tbz   w1, #1, 8f
    add   x3, x3, #1
    cmp   x3, x2
    b.ne  7b
    mov   w4, w8
    b     9f
8:  ERR   x3                                // wrong up to the bad byte, which is text again
    mov   w4, #X_ERROR
9:  strb  w4, [x19, x21]
    add   x19, x19, #1
    cmp   x19, x3
    b.ne  9b
    b     1b

// Lwrong: byte w0 at x19 does not fit in state w6: the end, a comment, or an error that is marked and repaired
.p2align 4
Lwrong:
    cbnz  w0, 1f
    cmp   x19, x20
    b.hs  Lend
1:  cmp   w0, #'/'
    b.eq  Lcomment
Lw_byte:
    ERR   x19
    ldrb  w1, [x15, w0, uxtw]
    tbnz  w1, #0, Lw_scalar
    cmp   w0, #'"'
    b.eq  Lw_string
    strb  w12, [x19, x21]
    add   x19, x19, #1
    sub   w2, w6, #S_VO                     // 0 to 4: in an object
    cmp   w0, #','
    b.eq  Lw_comma
    cmp   w0, #':'
    b.eq  Lw_colon
    cmp   w0, #'{'
    b.eq  Lw_open_o
    cmp   w0, #'['
    b.eq  Lw_open_a
    cbz   w6, Lgo
    cmp   w0, #'}'
    b.eq  Lpop
    cmp   w0, #']'
    b.eq  Lpop
Lgo:                                        // to state w6
    adr   x1, Ljump
    add   x1, x1, w6, uxtw #2
    br    x1
Ljump:
    b     Lt
    b     Lva0
    b     Lva
    b     Lvo
    b     Lko0
    b     Lko
    b     Lco
    b     Leo
    b     Lea
Lw_comma:
    cbz   w6, Lgo
    cmp   w2, #4
    b.ls  Lko
    b     Lva
Lw_colon:
    cmp   w2, #4
    b.hi  Lgo
    mov   x25, #0
    b     Lvo
Lw_open_o:
    mov   w1, #1
    strb  w1, [x23], #1
    b     Lko0
Lw_open_a:
    strb  wzr, [x23], #1
    b     Lva0
Lw_scalar:
    LA    x1, Lgoscalar
    ldrb  w11, [x1, w6, uxtw]
    mov   x25, #0
    mov   x3, x19
    bl    Lred_word
    mov   w6, w11
    b     Lgo
Lw_string:
    LA    x1, Lgostring
    ldrb  w6, [x1, w6, uxtw]
    mov   x25, #0
    mov   w7, #X_ERROR
    mov   w8, #X_ERROR
    bl    Lstr
    b     Lgo

Lcomment:
    movi  v1.16b, #X_COMMENT
    ldrb  w1, [x19, #1]
    cmp   w1, #'*'
    b.eq  Lblock
    cmp   w1, #'/'
    b.ne  Lw_byte
    mov   x3, x19
1:  ldr   q0, [x3]
    cmeq  v0.16b, v0.16b, v20.16b           // LF
    shrn  v0.8b, v0.8h, #4
    fmov  x1, d0
    rbit  x2, x1
    clz   x2, x2
    add   x3, x3, x2, lsr #2
    cbnz  x1, 3f
    cmp   x3, x20
    b.lo  1b
3:  cmp   x3, x20
    csel  x3, x3, x20, lo
4:  mov   w11, w6
    bl    Lfill
    mov   w6, w11
    b     Lgo
Lblock:
    movi  v2.16b, #'*'
    movi  v3.16b, #'/'
    add   x3, x19, #2
5:  ldr   q0, [x3]
    ldr   q4, [x3, #1]
    cmeq  v0.16b, v0.16b, v2.16b
    cmeq  v4.16b, v4.16b, v3.16b
    and   v0.16b, v0.16b, v4.16b
    shrn  v0.8b, v0.8h, #4
    fmov  x1, d0
    rbit  x2, x1
    clz   x2, x2
    add   x3, x3, x2, lsr #2
    cbnz  x1, 6f
    cmp   x3, x20
    b.lo  5b
    mov   x3, x20
    ERR   x20
    b     4b
6:  add   x3, x3, #2
    b     4b

Lend:
    cbz   w6, 1f
    ERR   x20
1:  sub   x0, x22, x27
    cmp   x22, #0
    csinv x0, x0, xzr, ne
    ldp   x19, x20, [sp, #16]
    ldp   x21, x22, [sp, #32]
    ldp   x23, x24, [sp, #48]
    ldp   x25, x26, [sp, #64]
    ldp   x27, x28, [sp, #80]
    ldp   x29, x30, [sp], #F_SIZE
    ret

// Lemit: one outline line for the key x25, x26. Level = open brackets
.macro PUTC c
    ldr   x3, [x28, #A_CUR]
    mov   w4, #\c
    strb  w4, [x3], #1
    str   x3, [x28, #A_CUR]
.endm
.p2align 4
Lemit:
    ldr   x1, [x29, #F_N]
    mov   w2, #5000
    cmp   x1, x2
    b.lo  1f
    ret
1:  add   x1, x1, #1
    str   x1, [x29, #F_N]
    str   x30, [x29, #F_LR]
    ldp   x2, x3, [x29, #F_POS]             // count the lines since the last key
2:  sub   x4, x25, x2
    cmp   x4, #16
    b.lo  3f
    ldr   q0, [x2], #16
    cmeq  v0.16b, v0.16b, v20.16b
    saddlv h0, v0.16b                       // -1 for each LF
    smov  x1, v0.h[0]
    sub   x3, x3, x1
    b     2b
3:  ldr   q0, [x2]
    sub   x1, x14, x4
    ldr   q1, [x1, #1]
    cmeq  v0.16b, v0.16b, v20.16b
    and   v0.16b, v0.16b, v1.16b
    saddlv h0, v0.16b
    smov  x1, v0.h[0]
    sub   x3, x3, x1
    stp   x25, x3, [x29, #F_POS]
    sub   x1, x26, x25
    add   x1, x1, #160                      // title, numbers, slack for whole vectors
    ROOM  x28, x1, x3, x4                  // lint: ok lr (never returns)
    sub   x4, x23, x24
    add   w4, w4, #'0'
    mov   w5, #9
    strb  w4, [x3]
    strb  w5, [x3, #1]
    add   x3, x3, #2
    str   x3, [x28, #A_CUR]
    mov   x0, x28
    sub   x1, x25, x27
    bl    _out_dec
    PUTC  9
    ldrb  w2, [x26]                         // a string without end stops at LF or at the end, not at a quote
    cmp   w2, #'"'
    cinc  x1, x26, eq
    sub   x1, x1, x27
    mov   x0, x28
    bl    _out_dec
    PUTC  9
    mov   x0, x28
    ldr   x1, [x29, #F_LINE]
    bl    _out_dec
    PUTC  9
    bl    Lconsts
    movi  v2.16b, #9
    add   x1, x25, #1
    sub   x2, x26, x1
    ldr   x3, [x28, #A_CUR]
    add   x4, x3, x2
4:  ldr   q0, [x1], #16
    cmeq  v1.16b, v0.16b, v2.16b
    bit   v0.16b, v18.16b, v1.16b
    str   q0, [x3], #16
    cmp   x3, x4
    b.lo  4b
    mov   w5, #10
    strb  w5, [x4], #1
    str   x4, [x28, #A_CUR]
    ldr   x30, [x29, #F_LR]
    ret                                     // lint: ok lr, contract (x30 is back; v24, v25 belong to tidy)

// ---------------------------------------------------------------- tidy
.macro PUT c                                // one byte that is in the text too
    mov   w1, #\c
    strb  w1, [x21], #1
    add   x19, x19, #1
.endm
.macro NL                                   // LF and the indent; writes up to 96 bytes
    str   q24, [x21]
    stp   q25, q25, [x21, #16]
    cmp   x22, #47
    b.ls  Lnl\@
    stp   q25, q25, [x21, #48]
    str   q25, [x21, #80]
Lnl\@:
    add   x21, x21, x22
    add   x21, x21, #1
.endm
.macro INDENT                               // x22 from the depth
    sub   x22, x23, x24
    cmp   x22, #40
    csel  x22, x22, x3, lo
    lsl   x22, x22, #1
.endm
.macro TSTR
    ldr   q0, [x19, #1]
    SPECIAL
    mov   w4, #'"'
    strb  w4, [x21]
    str   q0, [x21, #1]
    rbit  x1, x1
    clz   x2, x1
    lsr   x2, x2, #2
    cbz   x1, Lts\@
    add   x3, x19, x2
    ldrb  w4, [x3, #1]
    cmp   w4, #'"'
    b.ne  Lts\@
    add   x2, x2, #2
    add   x19, x19, x2
    add   x21, x21, x2
    b     Ltd\@
Lts\@:
    bl    Ltstr
Ltd\@:
.endm
.p2align 5
_j_tidy:
    stp   x29, x30, [sp, #-96]!
    mov   x29, sp
    stp   x19, x20, [sp, #16]
    stp   x21, x22, [sp, #32]
    stp   x23, x24, [sp, #48]
    stp   x25, x26, [sp, #64]
    stp   x27, x28, [sp, #80]
    mov   x27, x0
    mov   x19, x0
    add   x20, x0, x1
    mov   x28, x2
    mov   w25, #82                          // the one check for all that follows
    mul   x25, x1, x25
    add   x25, x25, #256
    mov   x0, x3
    add   x1, x1, #32
    bl    _ar_alloc
    mov   w1, #2
    strb  w1, [x0, #15]
    add   x24, x0, #16
    mov   x23, x24
    ROOM  x28, x25, x21, x4
    mov   x22, #0
    bl    Lconsts
    movi  v25.16b, #32
    mov   v24.16b, v25.16b
    mov   w0, #10
    ins   v24.b[0], w0
    ldr   w0, [x19]
    and   w0, w0, #0xffffff
    mov   w1, #0xbbef                       // BOM
    movk  w1, #0xbf, lsl #16
    cmp   w0, w1
    b.ne  Ly_top
    add   x19, x19, #3
    b     Ly_top

Ly_value_end:                               // after a bracket is closed
    ldrb  w1, [x23, #-1]
    cbz   w1, Ly_ea
    tbnz  w1, #0, Ly_eo
Ly_lf:
    mov   w1, #10
    strb  w1, [x21], #1
Ly_top:
    NEXT
    cmp   w0, #'"'
    b.eq  1f
    cmp   w0, #'{'
    b.eq  Ly_open_o
    cmp   w0, #'['
    b.eq  Ly_open_a
    cbz   w0, 2f
    ldrb  w1, [x15, w0, uxtw]
    tbz   w1, #0, Ly_bad
    bl    Ly_scalar
    b     Ly_lf
1:  TSTR
    b     Ly_lf
2:  cmp   x19, x20
    b.lo  Ly_bad
    str   x21, [x28, #A_CUR]
    mov   x0, #-1
Ly_ret:
    ldp   x19, x20, [sp, #16]
    ldp   x21, x22, [sp, #32]
    ldp   x23, x24, [sp, #48]
    ldp   x25, x26, [sp, #64]
    ldp   x27, x28, [sp, #80]
    ldp   x29, x30, [sp], #96                     // lint: ok lr
    ret                                     // lint: ok lr, sp-balance (Ly_scalar and Ltstr leave through Ly_bad)
Ly_bad:
    sub   x0, x19, x27
    b     Ly_ret

.p2align 4
Ly_open_o:
    PUT   '{'
    NEXT
    cmp   w0, #'}'
    b.eq  Ly_empty
    mov   w1, #1
    strb  w1, [x23], #1
    mov   w3, #40
    INDENT
    b     1f
Ly_comma_o:
    PUT   ','
    NEXT
1:  NL
    cmp   w0, #'"'
    b.ne  Ly_bad
    TSTR
    NEXT
    cmp   w0, #':'
    b.ne  Ly_bad
    mov   w1, #0x203a                       // ": "
    strh  w1, [x21], #2
    ldrb  w0, [x19, #1]!
    cmp   w0, #32
    cinc  x19, x19, eq
    NEXT
    cmp   w0, #'"'
    b.eq  2f
    cmp   w0, #'{'
    b.eq  Ly_open_o
    cmp   w0, #'['
    b.eq  Ly_open_a
    ldrb  w1, [x15, w0, uxtw]
    tbz   w1, #0, Ly_bad
    bl    Ly_scalar
    b     Ly_eo
2:  TSTR
Ly_eo:
    NEXT
    cmp   w0, #','
    b.eq  Ly_comma_o
    cmp   w0, #'}'
    b.ne  Ly_bad
Ly_close:
    sub   x23, x23, #1
    mov   w3, #40
    INDENT
    NL
Ly_empty:                                   // w0 = the closing bracket
    strb  w0, [x21], #1
    add   x19, x19, #1
    b     Ly_value_end

.p2align 4
Ly_open_a:
    PUT   '['
    NEXT
    cmp   w0, #']'
    b.eq  Ly_empty
    strb  wzr, [x23], #1
    mov   w3, #40
    INDENT
    b     1f
Ly_comma_a:
    PUT   ','
    NEXT
1:  NL
    cmp   w0, #'"'
    b.eq  2f
    cmp   w0, #'{'
    b.eq  Ly_open_o
    cmp   w0, #'['
    b.eq  Ly_open_a
    ldrb  w1, [x15, w0, uxtw]
    tbz   w1, #0, Ly_bad
    bl    Ly_scalar
    b     Ly_ea
2:  TSTR
Ly_ea:
    NEXT
    cmp   w0, #','
    b.eq  Ly_comma_a
    cmp   w0, #']'
    b.eq  Ly_close
    b     Ly_bad

.p2align 4
Ly_scalar:
    mov   x9, x30
    bl    Lnumword
    mov   x30, x9
    cmp   w2, #1
    b.hi  3f
    sub   x4, x3, x19
1:  ldr   q0, [x19], #16
    str   q0, [x21], #16
    subs  x4, x4, #16
    b.hi  1b
    add   x21, x21, x4                      // back to the end of the copy
    mov   x19, x3
    ret
3:  mov   x19, x3
    b     Ly_bad

.p2align 4
Ltstr:                                      // any string from its quote at x19; the quote is written
    add   x19, x19, #1
    add   x21, x21, #1
1:  ldr   q0, [x19]
    str   q0, [x21]
    SPECIAL
    cbnz  x1, 2f
    add   x19, x19, #16
    add   x21, x21, #16
    b     1b
2:  rbit  x1, x1
    clz   x1, x1
    add   x19, x19, x1, lsr #2
    add   x21, x21, x1, lsr #2
    ldrb  w0, [x19]
    cmp   w0, #92
    b.eq  3f
    cmp   w0, #'"'
    b.ne  Ly_bad
    add   x19, x19, #1                      // the vector store wrote the quote
    add   x21, x21, #1
    ret
3:  ldr   d0, [x19]
    str   d0, [x21]
    ldrb  w0, [x19, #1]!
    ldrb  w1, [x15, w0, uxtw]
    tbz   w1, #2, 4f
    add   x21, x21, #2
    ldrb  w0, [x19, #1]!
    cmp   w0, #92
    b.eq  3b
    b     1b
4:  cmp   w0, #'u'
    b.ne  Ly_bad
    mov   w2, #4
5:  ldrb  w0, [x19, #1]!
    ldrb  w1, [x15, w0, uxtw]
    tbz   w1, #1, Ly_bad
    subs  w2, w2, #1
    b.ne  5b
    add   x19, x19, #1
    add   x21, x21, #6
    b     1b

.section __TEXT,__const
    .p2align 4
Lslide:                                     // at 16 - k: k bytes ff, then zeros
    .fill 16, 1, 255
    .fill 16, 1, 0
Lblank:                                     // must follow Lslide
    .byte 0,0,0,0,0,0,0,0,0,255,255,0,0,255,0,0
Lctab:
.set Lc, 0
.rept 256
  .set Lv, 0
  .if (Lc >= '0' && Lc <= '9') || (Lc >= 'a' && Lc <= 'z') || (Lc >= 'A' && Lc <= 'Z') || Lc == '_' || Lc == '+' || Lc == '-' || Lc == '.'
    .set Lv, Lv | T_WORD
  .endif
  .if (Lc >= '0' && Lc <= '9') || (Lc >= 'a' && Lc <= 'f') || (Lc >= 'A' && Lc <= 'F')
    .set Lv, Lv | T_HEX
  .endif
  .if Lc == '"' || Lc == 92 || Lc == '/' || Lc == 'b' || Lc == 'f' || Lc == 'n' || Lc == 'r' || Lc == 't'
    .set Lv, Lv | T_ESC
  .endif
  .byte Lv
  .set Lc, Lc + 1
.endr
Lwords: .ascii "true\0\0\0\0false\0\0\0null\0\0\0\0\0"
Lgoscalar: .byte 0, 8, 8, 7, S_CO, S_CO, S_EO, S_EO, S_EA     // state after a number or word in the wrong place
Lgostring: .byte 0, 8, 8, 7, S_CO, S_CO, S_EO, S_CO, S_EA     // the same for a string
