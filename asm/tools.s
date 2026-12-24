// tools.s: output formatting for tokens, and toc, eol, find, fuzzy, fmt. Owner: main.
//   _t_tokens(x0 nodes, x1 count, x2 out)
//   _t_toc(x0 text, x1 len, x2 nodes, x3 count, x4 out)
//   _t_eol(x0 raw, x1 len, x2 mode 0 detect 1 lf 2 crlf 3 cr, x3 out)
//   _t_find(x0 text, x1 len, x2 needle, x3 nlen, x4 out)
//   _t_fuzzy(x0 text, x1 len, x2 query, x3 qlen, x4 out, x5 scratch)
//   _t_fmt(x0 text, x1 len, x2 kind, x3 from, x4 to, x5 out, x6 nodes, x7 scratch) -> w0 0 ok / 2 bad
// Each text has 64 zero bytes after its end; fuzzy may read 2 bytes more than that.
// Local functions have plain names; labels inside a function start with L.
.include "defs.inc"
.section __TEXT,__text,regular,pure_instructions
.globl _t_tokens, _t_toc, _t_eol, _t_find, _t_fuzzy, _t_fmt

// ================================================================ numbers

// putdec(x0 ptr, x1 value) -> x0 after the digits. Any u64. May write 20 bytes. Kills x1-x7.
.p2align 4
putdec:
    cmp   x1, #10
    b.hs  1f
    add   w1, w1, #'0'
    strb  w1, [x0], #1
    ret
1:  mov   x2, #0xcccccccccccccccc
    movk  x2, #0xcccd
    sub   x3, sp, #8                        // digits go down from here (red zone)
    mov   x4, x3
2:  umulh x5, x1, x2
    lsr   x5, x5, #3                        // q = n / 10
    add   x6, x5, x5, lsl #2
    sub   x6, x1, x6, lsl #1                // n - 10 q
    add   w6, w6, #'0'
    strb  w6, [x4, #-1]!
    mov   x1, x5
    cbnz  x5, 2b
    sub   x3, x3, x4                        // digit count
    ldp   x5, x6, [x4]
    ldr   w7, [x4, #16]
    stp   x5, x6, [x0]
    str   w7, [x0, #16]
    add   x0, x0, x3
    ret

// NUM2 p: digits of v0.s[0], tab, digits of v0.s[1] at p; p moves on. Both below 10^8. Writes at most 8 bytes past the end.
// Each number splits into 4 + 4, 2 + 2 .. digits with three multiplies for the pair, no division chain.
//   needs NUM2_INIT; kills v0-v3, x4-x7
.macro NUM2_INIT
    adr   x5, Lnum2
    ldp   q24, q25, [x5]
    ldp   q26, q27, [x5, #32]
    ldp   q28, q29, [x5, #64]
.endm
.macro NUM2 p
    umull v1.2d, v0.2s, v24.2s
    ushr  v1.2d, v1.2d, #45                 // hi = n / 10000
    ushll v0.2d, v0.2s, #0
    mls   v0.4s, v1.4s, v25.4s              // lo = n - 10000 hi
    sli   v1.2d, v0.2d, #32                 // hi, lo, hi, lo as words
    mul   v2.4s, v1.4s, v26.4s
    ushr  v2.4s, v2.4s, #19                 // / 100
    mls   v1.4s, v2.4s, v27.4s
    sli   v2.4s, v1.4s, #16                 // 8 numbers below 100 as halfwords
    sqdmulh v3.8h, v2.8h, v28.8h            // / 10
    shl   v2.8h, v2.8h, #8
    mls   v2.8h, v3.8h, v29.8h              // tens | ones << 8
    fmov  x4, d2
    umov  x5, v2.d[1]
    orr   x6, x4, #0x0100000000000000       // at least one digit stays
    orr   x4, x4, #0x3030303030303030
    rbit  x6, x6
    clz   x6, x6
    and   x6, x6, #0x38                     // leading zero digits * 8
    lsr   x4, x4, x6
    str   x4, [\p], #8
    sub   \p, \p, x6, lsr #3
    mov   w7, #9
    strb  w7, [\p], #1
    orr   x6, x5, #0x0100000000000000
    orr   x5, x5, #0x3030303030303030
    rbit  x6, x6
    clz   x6, x6
    and   x6, x6, #0x38
    lsr   x5, x5, x6
    str   x5, [\p], #8
    sub   \p, \p, x6, lsr #3
.endm
.p2align 4
Lnum2:
    .long 0xd1b71759, 0xd1b71759, 0, 0
    .long 10000, 10000, 10000, 10000
    .long 5243, 5243, 5243, 5243
    .long 100, 100, 100, 100
    .short 3296, 3296, 3296, 3296, 3296, 3296, 3296, 3296
    .short 2559, 2559, 2559, 2559, 2559, 2559, 2559, 2559

// ================================================================ tokens
//   x8 node  x9 nodes left  x10 write pointer  x11 name rows  x12 10^8  x16 out arena
.p2align 4
_t_tokens:
    stp   x29, x30, [sp, #-16]!
    mov   x29, sp
    mov   x16, x2
    lsl   x3, x1, #6                        // at most 10 + 1 + 10 + 28 bytes for a node, stores reach 32 past the numbers
    add   x3, x3, #64
    ROOM  x16, x3, x10, x5
    cbz   x1, 9f
    mov   x8, x0
    mov   x9, x1
    LA    x11, token_rows
    mov   w12, #0xe100
    movk  w12, #0x5f5, lsl #16
    NUM2_INIT
.p2align 5
1:  ldr   d0, [x8]                          // from, to
    ldp   w13, w14, [x8, #4]                // to, kind
    cmp   w13, w12
    b.hs  3f
    NUM2  x10
2:  add   x14, x11, x14, lsl #5             // row: tab, name, LF, zeros; length in the last byte
    ldp   q0, q1, [x14]
    ldrb  w4, [x14, #31]
    stp   q0, q1, [x10]
    add   x10, x10, x4
    add   x8, x8, #N_SIZE
    subs  x9, x9, #1
    b.ne  1b
9:  str   x10, [x16, #A_CUR]
    ldp   x29, x30, [sp], #16
    ret
3:  mov   x0, x10                           // offsets of 10^8 and more
    ldr   w1, [x8]
    bl    putdec
    mov   w1, #9
    strb  w1, [x0], #1
    ldr   w1, [x8, #N_TO]
    bl    putdec
    mov   x10, x0
    b     2b

// ================================================================ toc
// count_lf(x0 ptr, x1 end) -> x0 number of LF in [ptr, end). Reads up to 15 past the end. Kills x1-x3, v0-v5.
.p2align 4
count_lf:
    sub   x1, x1, x0                        // bytes left
    mov   x2, #0
    movi  v4.16b, #10
    subs  x1, x1, #64
    b.lo  2f
1:  ldp   q0, q1, [x0], #64
    ldp   q2, q3, [x0, #-32]
    cmeq  v0.16b, v0.16b, v4.16b
    cmeq  v1.16b, v1.16b, v4.16b
    cmeq  v2.16b, v2.16b, v4.16b
    cmeq  v3.16b, v3.16b, v4.16b
    add   v0.16b, v0.16b, v1.16b
    add   v2.16b, v2.16b, v3.16b
    add   v0.16b, v0.16b, v2.16b            // each byte 0 .. -4
    addv  b0, v0.16b                        // -64 at the least
    smov  w3, v0.b[0]
    sub   x2, x2, w3, sxtw
    subs  x1, x1, #64
    b.hs  1b
2:  adds  x1, x1, #64
    b.eq  4f
    adr   x3, Liota
    ldr   q5, [x3]
3:  ldr   q0, [x0], #16                     // 1..63 left
    dup   v1.16b, w1
    cmhi  v1.16b, v1.16b, v5.16b            // lanes inside the range
    cmeq  v0.16b, v0.16b, v4.16b
    and   v0.16b, v0.16b, v1.16b
    addv  b0, v0.16b
    smov  w3, v0.b[0]
    sub   x2, x2, w3, sxtw
    subs  x1, x1, #16
    b.hi  3b
4:  mov   x0, x2
    ret
.p2align 4
Liota: .byte 0,1,2,3,4,5,6,7,8,9,10,11,12,13,14,15

// ws_fwd(x0 ptr, x1 end) -> x0 after leading JS white space (String.trim set). Kills x2-x5.
.p2align 4
ws_fwd:
    mov   x5, #0x3e00                       // 9..13 and 32
    movk  x5, #1, lsl #32
1:  cmp   x0, x1
    b.hs  9f
    ldrb  w2, [x0]
    tbnz  w2, #7, 3f
    cmp   w2, #32
    b.hi  9f
    lsr   x3, x5, x2
    tbz   w3, #0, 9f
2:  add   x0, x0, #1
    b     1b
3:  cmp   w2, #0xc2                         // U+00A0
    b.ne  4f
    ldrb  w3, [x0, #1]
    cmp   w3, #0xa0
    b.ne  9f
    add   x0, x0, #2
    b     1b
4:  ldrb  w3, [x0, #1]
    ldrb  w4, [x0, #2]
    orr   w2, w4, w2, lsl #16               // the three bytes as one number
    orr   w2, w2, w3, lsl #8
    mov   w3, #0x9a80                       // U+1680
    movk  w3, #0xe1, lsl #16
    cmp   w2, w3
    b.eq  5f
    mov   w3, #0x8080                       // U+2000..200A
    movk  w3, #0xe2, lsl #16
    sub   w4, w2, w3
    cmp   w4, #10
    b.ls  5f
    sub   w4, w4, #0x28                     // U+2028, 2029
    cmp   w4, #1
    b.ls  5f
    cmp   w4, #7                            // U+202F
    b.eq  5f
    mov   w3, #0x819f                       // U+205F
    movk  w3, #0xe2, lsl #16
    cmp   w2, w3
    b.eq  5f
    mov   w3, #0x8080                       // U+3000
    movk  w3, #0xe3, lsl #16
    cmp   w2, w3
    b.eq  5f
    mov   w3, #0xbbbf                       // U+FEFF
    movk  w3, #0xef, lsl #16
    cmp   w2, w3
    b.ne  9f
5:  add   x0, x0, #3
    b     1b
9:  ret

// ws_back(x0 start, x1 end) -> x1 before trailing JS white space. Kills x0-x9.
.p2align 4
ws_back:
    stp   x29, x30, [sp, #-16]!
    mov   x29, sp
    mov   x8, x0
1:  cmp   x1, x8
    b.ls  9f
    mov   x9, x1
2:  ldrb  w2, [x9, #-1]!                    // back to the lead byte of the last scalar
    and   w2, w2, #0xc0
    cmp   w2, #0x80
    b.eq  2b
    mov   x0, x9
    bl    ws_fwd                            // is that one scalar white space?
    cmp   x0, x9
    b.eq  9f
    mov   x1, x9
    b     1b
9:  ldp   x29, x30, [sp], #16
    ret

//   x19 text  x20 node  x21 nodes base  x22 nodes end  x23 out  x24 line  x25 counted up to  x26 title from  x27 title to  x28 level
.p2align 4
_t_toc:
    stp   x29, x30, [sp, #-96]!
    mov   x29, sp
    stp   x19, x20, [sp, #16]
    stp   x21, x22, [sp, #32]
    stp   x23, x24, [sp, #48]
    stp   x25, x26, [sp, #64]
    stp   x27, x28, [sp, #80]
    mov   x19, x0
    mov   x20, x2
    mov   x21, x2
    add   x22, x2, x3, lsl #4
    mov   x23, x4
    mov   x24, #1
    mov   x25, x0
    mov   w9, #0xe9                         // Document, Blockquote, both lists, ListItem: headings can sit inside
1:  cmp   x20, x22
    b.hs  9f
    ldr   w0, [x20, #N_KIND]
    sub   w1, w0, #K_ATXHeading1
    cmp   w1, #8
    b.lo  2f
    lsr   x1, x9, x0                        // kinds are below 64
    add   x2, x20, #N_SIZE                  // step in
    ldr   w3, [x20, #N_END]
    add   x3, x21, x3, lsl #4               // step over
    tst   x1, #1
    csel  x20, x2, x3, ne
    b     1b
2:  add   w28, w1, #1                       // level; Setext is 7 and 8 here
    ldp   w26, w27, [x20]
    add   x26, x19, x26
    add   x27, x19, x27
    ldr   w3, [x20, #N_END]
    add   x20, x21, x3, lsl #4
    mov   x0, x25
    mov   x1, x26
    bl    count_lf
    add   x24, x24, x0
    mov   x25, x26
    sub   x3, x27, x26
    add   x3, x3, #128
    ROOM  x23, x3, x0, x4
    sub   w1, w28, #6
    cmp   w28, #6
    csel  w1, w1, w28, hi
    add   w1, w1, #'0'
    strb  w1, [x0], #1
    mov   w1, #9
    strb  w1, [x0], #1
    sub   x1, x26, x19
    bl    putdec
    mov   w1, #9
    strb  w1, [x0], #1
    sub   x1, x27, x19
    bl    putdec
    mov   w1, #9
    strb  w1, [x0], #1
    mov   x1, x24
    bl    putdec
    mov   w1, #9
    strb  w1, [x0], #1
    str   x0, [x23, #A_CUR]
    cmp   w28, #6
    b.hi  5f
// ATX: drop the first " {0,3}#+ +"
    mov   x2, x26                           // scan
3:  cmp   x2, x27
    b.hs  7f                                // none: the whole text
    ldrb  w3, [x2]
    cmp   w3, #'#'
    b.eq  4f
    add   x2, x2, #1
    b     3b
4:  mov   x4, x2                            // first #
41: add   x2, x2, #1
    cmp   x2, x27
    b.hs  7f
    ldrb  w3, [x2]
    cmp   w3, #'#'
    b.eq  41b
    cmp   w3, #' '
    b.ne  3b
    sub   x5, x4, #3                        // up to 3 spaces before it
    cmp   x5, x26
    csel  x5, x5, x26, hi
42: cmp   x4, x5
    b.ls  43f
    ldrb  w3, [x4, #-1]
    cmp   w3, #' '
    b.ne  43f
    sub   x4, x4, #1
    b     42b
43: add   x2, x2, #1
    cmp   x2, x27
    b.hs  44f
    ldrb  w3, [x2]
    cmp   w3, #' '
    b.eq  43b
44: mov   x1, x26                           // [from, cut start) then [cut end, to)
    mov   x26, x2
    subs  x2, x4, x1
    b.eq  7f
    mov   x0, x23
    bl    _out_put
    b     7f
// Setext: the first line, trimmed
5:  mov   x2, x26
51: cmp   x2, x27
    b.hs  52f
    ldrb  w3, [x2]
    cmp   w3, #10
    b.eq  52f
    add   x2, x2, #1
    b     51b
52: mov   x27, x2
    mov   x0, x26
    mov   x1, x27
    bl    ws_fwd
    mov   x26, x0
    mov   x1, x27
    bl    ws_back
    mov   x27, x1
7:  mov   x0, x23
    mov   x1, x26
    subs  x2, x27, x26
    b.ls  8f
    bl    _out_put
8:  ldr   x0, [x23, #A_CUR]                 // room for this was checked above
    mov   w1, #10
    strb  w1, [x0], #1
    str   x0, [x23, #A_CUR]
    mov   w9, #0xe9
    b     1b
9:  ldp   x19, x20, [sp, #16]
    ldp   x21, x22, [sp, #32]
    ldp   x23, x24, [sp, #48]
    ldp   x25, x26, [sp, #64]
    ldp   x27, x28, [sp, #80]
    ldp   x29, x30, [sp], #96
    ret

// ================================================================ eol
.p2align 4
_t_eol:
    stp   x29, x30, [sp, #-32]!
    mov   x29, sp
    stp   x19, x20, [sp, #16]
    mov   x19, x3
    cbz   w2, Le_detect
    cmp   w2, #2
    b.eq  Le_crlf
    mov   w20, w2
    add   x3, x1, #TEXT_SLACK
    ROOM  x19, x3, x4, x5
    mov   x2, x4
    cmp   w20, #1
    b.ne  1f
    bl    _normalize
    b     2f
1:  bl    _to_cr
2:  ldr   x1, [x19, #A_CUR]
    add   x1, x1, x0
    str   x1, [x19, #A_CUR]
Le_ret:
    ldp   x19, x20, [sp, #16]
    ldp   x29, x30, [sp], #32
    ret

// detect: count LF (x9), CR (x10) and CRLF (x11). Bytes past the end are zero and count as nothing.
Le_detect:
    mov   x9, #0
    mov   x10, #0
    mov   x11, #0
    movi  v16.16b, #13
    movi  v17.16b, #10
    movi  v19.2d, #0                        // CR mask of the 16 bytes before
    add   x1, x0, x1                        // end
// No CR yet: count LF only, 60 blocks at a time. A CR in them: count these blocks again below, and stay there.
Ld_plain:
    cmp   x0, x1
    b.hs  Ld_done
    movi  v20.2d, #0
    movi  v21.2d, #0
    mov   x4, x0
    mov   w3, #60                           // rounds before a byte counter could wrap: 4 per round
1:  ldp   q0, q1, [x0], #64
    ldp   q2, q3, [x0, #-32]
    cmeq  v4.16b, v0.16b, v17.16b
    cmeq  v5.16b, v1.16b, v17.16b
    cmeq  v6.16b, v2.16b, v17.16b
    cmeq  v7.16b, v3.16b, v17.16b
    cmeq  v0.16b, v0.16b, v16.16b
    cmeq  v1.16b, v1.16b, v16.16b
    cmeq  v2.16b, v2.16b, v16.16b
    cmeq  v3.16b, v3.16b, v16.16b
    add   v4.16b, v4.16b, v5.16b            // join first: one step of each running sum per round
    add   v6.16b, v6.16b, v7.16b
    orr   v0.16b, v0.16b, v1.16b
    orr   v2.16b, v2.16b, v3.16b
    add   v4.16b, v4.16b, v6.16b
    orr   v0.16b, v0.16b, v2.16b
    sub   v20.16b, v20.16b, v4.16b
    orr   v21.16b, v21.16b, v0.16b
    sub   w3, w3, #1
    cmp   x0, x1
    ccmp  w3, #0, #4, lo
    b.ne  1b
    umaxv b21, v21.16b
    fmov  w5, s21
    cbnz  w5, 5f
    uaddlv h20, v20.16b
    umov  w5, v20.h[0]
    add   x9, x9, x5
    b     Ld_plain
5:  mov   x0, x4
1:  movi  v20.2d, #0
    movi  v21.2d, #0
    movi  v22.2d, #0
    mov   w3, #60
2:  cmp   x0, x1
    b.hs  3f
    ldp   q0, q1, [x0], #64
    ldp   q2, q3, [x0, #-32]
    cmeq  v4.16b, v0.16b, v16.16b
    cmeq  v5.16b, v1.16b, v16.16b
    cmeq  v6.16b, v2.16b, v16.16b
    cmeq  v7.16b, v3.16b, v16.16b
    cmeq  v0.16b, v0.16b, v17.16b
    cmeq  v1.16b, v1.16b, v17.16b
    cmeq  v2.16b, v2.16b, v17.16b
    cmeq  v3.16b, v3.16b, v17.16b
    ext   v24.16b, v19.16b, v4.16b, #15
    ext   v25.16b, v4.16b, v5.16b, #15
    ext   v26.16b, v5.16b, v6.16b, #15
    ext   v27.16b, v6.16b, v7.16b, #15
    mov   v19.16b, v7.16b
    and   v24.16b, v24.16b, v0.16b
    and   v25.16b, v25.16b, v1.16b
    and   v26.16b, v26.16b, v2.16b
    and   v27.16b, v27.16b, v3.16b
    add   v0.16b, v0.16b, v1.16b
    add   v2.16b, v2.16b, v3.16b
    add   v4.16b, v4.16b, v5.16b
    add   v6.16b, v6.16b, v7.16b
    add   v24.16b, v24.16b, v25.16b
    add   v26.16b, v26.16b, v27.16b
    add   v0.16b, v0.16b, v2.16b
    add   v4.16b, v4.16b, v6.16b
    add   v24.16b, v24.16b, v26.16b
    sub   v20.16b, v20.16b, v0.16b
    sub   v21.16b, v21.16b, v4.16b
    sub   v22.16b, v22.16b, v24.16b
    subs  w3, w3, #1
    b.ne  2b
3:  uaddlv h20, v20.16b
    uaddlv h21, v21.16b
    uaddlv h22, v22.16b
    umov  w4, v20.h[0]
    umov  w5, v21.h[0]
    umov  w6, v22.h[0]
    add   x9, x9, x4
    add   x10, x10, x5
    add   x11, x11, x6
    cmp   x0, x1
    b.lo  1b
Ld_done:
    sub   x9, x9, x11                       // lone LF
    sub   x10, x10, x11                     // lone CR
    cmp   x9, x10
    csel  x2, x9, x10, hi
    cmp   x2, x11
    csel  x2, x2, x11, hi                   // the most
    LA    x1, Leol_names
    cbz   x2, 4f                            // none
    add   x1, x1, #8
    cmp   x11, x2
    b.eq  4f                                // crlf wins a tie, then cr
    add   x1, x1, #8
    cmp   x10, x2
    b.eq  4f
    add   x1, x1, #8
4:  ldrb  w2, [x1, #7]
    mov   x0, x19
    bl    _out_put
    b     Le_ret
.p2align 3

// crlf: copy line by line. Bits of the 64-byte block tell where lines end; stores overshoot, the next line repairs it.
//   x0 block  x1 end  x9 line start  x10 write pointer  x12 line ends left in the block  x15 last CR bit of the block before
Le_crlf:
    lsl   x3, x1, #1
    add   x3, x3, #192
    ROOM  x19, x3, x10, x5
    add   x1, x0, x1
    mov   x9, x0
    mov   x15, #0
    mov   w14, #0x0a0d
    movi  v16.16b, #13
    movi  v17.16b, #10
    LA    x3, _rt_bits
    ldr   q18, [x3]
.p2align 5
1:  cmp   x0, x1
    b.hs  7f
    ldp   q0, q1, [x0]
    ldp   q2, q3, [x0, #32]
    cmeq  v4.16b, v0.16b, v16.16b
    cmeq  v5.16b, v1.16b, v16.16b
    cmeq  v6.16b, v2.16b, v16.16b
    cmeq  v7.16b, v3.16b, v16.16b
    cmeq  v0.16b, v0.16b, v17.16b
    cmeq  v1.16b, v1.16b, v17.16b
    cmeq  v2.16b, v2.16b, v17.16b
    cmeq  v3.16b, v3.16b, v17.16b
    and   v0.16b, v0.16b, v18.16b
    and   v1.16b, v1.16b, v18.16b
    and   v2.16b, v2.16b, v18.16b
    and   v3.16b, v3.16b, v18.16b
    and   v4.16b, v4.16b, v18.16b
    and   v5.16b, v5.16b, v18.16b
    and   v6.16b, v6.16b, v18.16b
    and   v7.16b, v7.16b, v18.16b
    addp  v0.16b, v0.16b, v1.16b
    addp  v2.16b, v2.16b, v3.16b
    addp  v4.16b, v4.16b, v5.16b
    addp  v6.16b, v6.16b, v7.16b
    addp  v0.16b, v0.16b, v2.16b
    addp  v4.16b, v4.16b, v6.16b
    addp  v0.16b, v0.16b, v4.16b
    fmov  x12, d0                           // LF
    umov  x13, v0.d[1]                      // CR
    orr   x2, x15, x13, lsl #1
    bic   x12, x12, x2                      // an LF after a CR is no line end of its own
    orr   x12, x12, x13
    lsr   x15, x13, #63
    cbz   x12, 6f
2:  rbit  x2, x12
    clz   x2, x2
    sub   x3, x12, #1
    and   x12, x12, x3
    add   x2, x0, x2                        // the line end
    sub   x4, x2, x9                        // line length
    ldrh  w6, [x2]                          // is it CR LF?
3:  ldp   q0, q1, [x9]
    ldp   q2, q3, [x9, #32]
    stp   q0, q1, [x10]
    stp   q2, q3, [x10, #32]
    subs  x5, x4, #64
    b.hi  5f
4:  add   x10, x10, x4
    strh  w14, [x10], #2
    cmp   w6, w14
    add   x9, x2, #1
    cinc  x9, x9, eq
    cbnz  x12, 2b
6:  add   x0, x0, #64
    b     1b
5:  mov   x4, x5                            // lines above 64 bytes
    add   x9, x9, #64
    add   x10, x10, #64
    b     3b
7:  str   x10, [x19, #A_CUR]
    subs  x2, x1, x9                        // text after the last line end
    b.ls  Le_ret
    mov   x0, x19
    mov   x1, x9
    bl    _out_put
    b     Le_ret

// ================================================================ search core, shared by find and fuzzy
// ASCII letters compare with bit 0x20 set on both sides, every other byte compares as it is:
// (text | mask) == fold. Both arrays are padded with 0xff (mask and fold), which matches any text.
.set S_FOLD,  0         // folded needle
.set S_MASK,  8         // 0x20 for a letter, else 0
.set S_N,     16
.set S_FAIL,  24        // KMP table, u32 each
.set S_BUILT, 32        // table is filled
.set S_SIZE,  40
// memory: 2 * (n + 32) + 4 n bytes

// sub_init(x0 ctx, x1 needle, x2 n > 0, x3 memory)
.p2align 4
sub_init:
    add   x4, x2, #32
    add   x5, x3, x4                        // mask array
    add   x6, x5, x4
    add   x6, x6, #15
    and   x6, x6, #~15                      // KMP table
    stp   x3, x5, [x0]
    stp   x2, x6, [x0, #S_N]
    str   xzr, [x0, #S_BUILT]
    mov   w10, #0x20
1:  ldrb  w7, [x1], #1
    orr   w8, w7, #0x20
    sub   w9, w8, #'a'
    cmp   w9, #26
    csel  w7, w8, w7, lo
    csel  w9, w10, wzr, lo
    strb  w7, [x3], #1
    strb  w9, [x5], #1
    subs  x2, x2, #1
    b.ne  1b
    movi  v0.16b, #0xff
    str   q0, [x3]
    str   q0, [x5]
    ret

// kmp_next(x0 from, x1 end, x2 ctx) -> x0 first match in [from, end), 0 if none. Linear time for any input.
.p2align 4
kmp_next:
    ldp   x3, x4, [x2]
    ldp   x4, x5, [x2, #S_N]                // x3 needle  x4 n  x5 table
    ldr   x6, [x2, #S_BUILT]
    cbnz  x6, 5f
    mov   x6, #1
    str   x6, [x2, #S_BUILT]
    str   wzr, [x5]
    mov   x7, #0                            // length of the border so far
1:  cmp   x6, x4
    b.hs  5f
    ldrb  w8, [x3, x6]
2:  ldrb  w9, [x3, x7]
    cmp   w8, w9
    b.eq  3f
    cbz   x7, 4f
    sub   x7, x7, #1
    ldr   w7, [x5, x7, lsl #2]
    b     2b
3:  add   x7, x7, #1
4:  str   w7, [x5, x6, lsl #2]
    add   x6, x6, #1
    b     1b
5:  mov   x7, #0                            // bytes matched
6:  cmp   x0, x1
    b.hs  9f
    ldrb  w8, [x0], #1
    sub   w9, w8, #'A'
    orr   w10, w8, #0x20
    cmp   w9, #26
    csel  w8, w10, w8, lo
7:  ldrb  w9, [x3, x7]
    cmp   w8, w9
    b.eq  8f
    cbz   x7, 6b
    sub   x7, x7, #1
    ldr   w7, [x5, x7, lsl #2]
    b     7b
8:  add   x7, x7, #1
    cmp   x7, x4
    b.ne  6b
    sub   x0, x0, x4
    ret
9:  mov   x0, #0
    ret

// sub_next(x0 from, x1 end, x2 ctx) -> x0 first match in [from, end), 0 if none. Reads up to 15 past the end.
// Filter on the first and last needle byte, then compare. Too many false starts: kmp_next takes over.
.p2align 4
sub_next:
    ldp   x3, x4, [x2]
    ldr   x5, [x2, #S_N]
    subs  x6, x1, x5                        // last start
    b.lo  8f
    sub   x7, x5, #1
    ld1r  {v16.16b}, [x3]
    ld1r  {v17.16b}, [x4]
    add   x8, x3, x7
    ld1r  {v18.16b}, [x8]
    add   x8, x4, x7
    ld1r  {v19.16b}, [x8]
    mov   x13, x0
    mov   x14, #0                           // blocks compared
1:  cmp   x0, x6
    b.hi  8f
    ldr   q0, [x0]
    ldr   q1, [x0, x7]
    orr   v0.16b, v0.16b, v17.16b
    orr   v1.16b, v1.16b, v19.16b
    cmeq  v0.16b, v0.16b, v16.16b
    cmeq  v1.16b, v1.16b, v18.16b
    and   v0.16b, v0.16b, v1.16b
    shrn  v0.8b, v0.8h, #4
    fmov  x9, d0
    cbnz  x9, 3f
2:  add   x0, x0, #16
    b     1b
3:  and   x9, x9, #0x8888888888888888       // one bit per byte
4:  rbit  x10, x9
    clz   x10, x10
    add   x10, x0, x10, lsr #2
    cmp   x10, x6
    b.hi  8f
    mov   x11, #0
5:  ldr   q0, [x10, x11]
    ldr   q1, [x4, x11]
    ldr   q2, [x3, x11]
    orr   v0.16b, v0.16b, v1.16b
    cmeq  v0.16b, v0.16b, v2.16b
    uminv b0, v0.16b
    fmov  w12, s0
    add   x14, x14, #1
    cbz   w12, 6f
    add   x11, x11, #16
    cmp   x11, x5
    b.lo  5b
    mov   x0, x10
    ret
6:  sub   x12, x10, x13                     // more than one block for each byte passed: stop guessing
    add   x12, x12, #1, lsl #12
    cmp   x14, x12
    b.hi  7f
    sub   x12, x9, #1
    ands  x9, x9, x12
    b.ne  4b
    b     2b
7:  add   x0, x10, #1
    b     kmp_next
8:  mov   x0, #0
    ret

// ================================================================ find
//   x19 out  x20 text  x21 end  x22 ctx  x9 block  x10 last start  x11 end of the last match  x12 candidate bits
//   x13 write pointer  x14 n - 1  x15 blocks compared  x16, x17 fold and mask arrays
.p2align 4
_t_find:
    stp   x29, x30, [sp, #-64]!
    mov   x29, sp
    stp   x19, x20, [sp, #16]
    stp   x21, x22, [sp, #32]
    str   x23, [sp, #48]
    sub   sp, sp, #48
    mov   x19, x4
    mov   x20, x0
    add   x21, x0, x1
    mov   x22, sp
    cbz   x3, 9f
    cmp   x3, x1
    b.hi  9f
    ldr   x23, [x19, #A_LIMIT]              // the needle tables borrow the top of the out arena
    mov   x1, x2
    mov   x2, x3
    add   x3, x2, x2, lsl #1
    lsl   x3, x3, #1
    add   x3, x3, #96
    ROOM  x19, x3, x4, x5
    sub   x3, x23, x3
    and   x3, x3, #~15
    str   x3, [x19, #A_LIMIT]
    mov   x0, x22
    bl    sub_init
    ldp   x16, x17, [x22]
    ldr   x14, [x22, #S_N]
    sub   x10, x21, x14
    sub   x14, x14, #1
    ld1r  {v16.16b}, [x16]
    ld1r  {v17.16b}, [x17]
    add   x3, x16, x14
    ld1r  {v18.16b}, [x3]
    add   x3, x17, x14
    ld1r  {v19.16b}, [x3]
    LA    x3, _rt_bits
    ldr   q20, [x3]
    NUM2_INIT
    mov   x9, x20
    mov   x15, #0
.p2align 5
1:  cmp   x9, x10
    b.hi  8f
    add   x3, x9, x14
    ldp   q0, q1, [x9]
    ldp   q2, q3, [x9, #32]
    ldp   q4, q5, [x3]
    ldp   q6, q7, [x3, #32]
    orr   v0.16b, v0.16b, v17.16b
    orr   v1.16b, v1.16b, v17.16b
    orr   v2.16b, v2.16b, v17.16b
    orr   v3.16b, v3.16b, v17.16b
    orr   v4.16b, v4.16b, v19.16b
    orr   v5.16b, v5.16b, v19.16b
    orr   v6.16b, v6.16b, v19.16b
    orr   v7.16b, v7.16b, v19.16b
    cmeq  v0.16b, v0.16b, v16.16b
    cmeq  v1.16b, v1.16b, v16.16b
    cmeq  v2.16b, v2.16b, v16.16b
    cmeq  v3.16b, v3.16b, v16.16b
    cmeq  v4.16b, v4.16b, v18.16b
    cmeq  v5.16b, v5.16b, v18.16b
    cmeq  v6.16b, v6.16b, v18.16b
    cmeq  v7.16b, v7.16b, v18.16b
    and   v0.16b, v0.16b, v4.16b
    and   v1.16b, v1.16b, v5.16b
    and   v2.16b, v2.16b, v6.16b
    and   v3.16b, v3.16b, v7.16b
    orr   v4.16b, v0.16b, v1.16b
    orr   v5.16b, v2.16b, v3.16b
    orr   v4.16b, v4.16b, v5.16b
    umaxv b4, v4.16b
    fmov  w3, s4
    cbnz  w3, 3f
2:  add   x9, x9, #64
    b     1b
3:  and   v0.16b, v0.16b, v20.16b
    and   v1.16b, v1.16b, v20.16b
    and   v2.16b, v2.16b, v20.16b
    and   v3.16b, v3.16b, v20.16b
    addp  v0.16b, v0.16b, v1.16b
    addp  v2.16b, v2.16b, v3.16b
    addp  v0.16b, v0.16b, v2.16b
    addp  v0.16b, v0.16b, v0.16b
    fmov  x12, d0
    sub   x3, x10, x9                       // starts after the last one do not fit
    cmp   x3, #63
    b.hs  4f
    mov   x4, #-2
    lsl   x4, x4, x3
    bic   x12, x12, x4
4:  cbz   x12, 2b
    ROOM  x19, #2048, x13, x5               // 64 matches of 20 bytes
5:  rbit  x3, x12
    clz   x3, x3
    add   x3, x9, x3                        // candidate
    cmp   x14, #2
    b.lo  Lf_hit                            // the filter saw every byte
    mov   x6, #0
6:  ldr   q0, [x3, x6]
    ldr   q1, [x17, x6]
    ldr   q2, [x16, x6]
    orr   v0.16b, v0.16b, v1.16b
    cmeq  v0.16b, v0.16b, v2.16b
    uminv b0, v0.16b
    fmov  w4, s0
    cbz   w4, Lf_miss
    add   x6, x6, #16
    cmp   x6, x14
    b.ls  6b
Lf_hit:
    sub   x4, x3, x20                       // from, to
    add   x5, x4, x14
    add   x5, x5, #1
    add   x11, x3, x14
    add   x11, x11, #1                      // the next match starts here or later: bits below go, or the block moves
    bl    put_pair                          // lint: ok dead-reg (x13 moves on)
    sub   x3, x11, x9
    cmp   x3, #63
    b.hi  7f
    mov   x4, #-1
    lsl   x4, x4, x3
    ands  x12, x12, x4
    b.ne  5b
    str   x13, [x19, #A_CUR]
    b     2b
7:  str   x13, [x19, #A_CUR]
    mov   x9, x11
    b     1b
Lf_miss:
    add   x15, x15, x6, lsr #4
    sub   x4, x3, x20
    add   x4, x4, #16, lsl #12              // 64 K blocks of patience, then one for each byte passed
    cmp   x15, x4
    b.hi  Lf_kmp
    sub   x4, x12, #1
    ands  x12, x12, x4
    b.ne  5b
    str   x13, [x19, #A_CUR]
    b     2b
Lf_kmp:                                     // hostile text: linear search from here on
    str   x13, [x19, #A_CUR]
    add   x0, x3, #1
1:  mov   x1, x21
    mov   x2, x22
    bl    kmp_next
    cbz   x0, 8f
    ROOM  x19, #64, x13, x5
    sub   x4, x0, x20
    ldr   x5, [x22, #S_N]
    add   x11, x0, x5
    add   x5, x4, x5
    bl    put_pair                          // lint: ok dead-reg (x13 moves on)
    str   x13, [x19, #A_CUR]
    mov   x0, x11
    b     1b                                // lint: ok dead-reg
8:  str   x23, [x19, #A_LIMIT]
9:  mov   sp, x29
    ldr   x23, [sp, #48]
    ldp   x19, x20, [sp, #16]
    ldp   x21, x22, [sp, #32]
    ldp   x29, x30, [sp], #64
    ret

// put_pair: "x4 tab x5 LF" at x13. Kills x0-x7 and v0-v3; needs NUM2_INIT.
.p2align 4
put_pair:
    lsr   x6, x5, #26                       // below 2^26 is below 10^8
    cbnz  x6, 1f
    fmov  s0, w4
    mov   v0.s[1], w5
    NUM2  x13
    mov   w7, #10
    strb  w7, [x13], #1
    ret
1:  stp   x29, x30, [sp, #-32]!
    mov   x29, sp
    str   x5, [sp, #16]
    mov   x0, x13
    mov   x1, x4
    bl    putdec
    mov   w1, #9
    strb  w1, [x0], #1
    ldr   x1, [sp, #16]
    bl    putdec
    mov   w1, #10
    strb  w1, [x0], #1
    mov   x13, x0
    ldp   x29, x30, [sp], #32
    ret

// ================================================================ fuzzy
// A match is a set of positions, so a line of at most 63 bytes is one 64-bit word: for each query element one mask of the
// places where it occurs. Greedy search = lowest bit above the last one. Longer lines search the text itself.
// Facts used (from FuzzyMatcher.swift, proved on paper, then fuzzed):
//  - greedy from a later start never moves an index back;
//  - the first contiguous occurrence always wins: a later one costs at least 1 more and gains at most 1;
//  - rank 3 penalty = 10 * (last + 1 - Q) - 20 * boundaries: the start cancels out. So a later start wins only by more
//    boundaries, and the search stops when the last index alone costs too much.
// Element: 16 bytes = 4 folded bytes, length, letter flag, byte offset in the query.
.set E_LEN, 4
.set E_LETTER, 8
.set E_OFF, 12
// frame
.set F_CTX,   0         // sub_next context
.set F_OUT,   40
.set F_BQ,    48        // word starts inside the query, first element not counted
.set F_IDX,   56        // u32 per element: greedy positions in a long line
.set F_BEST,  64        // copy of the best ones
.set F_ELEM,  72
.set F_Q,     80
.set F_QB,    88
.set F_SIZE,  96

.macro BITS64 xd, a, b, c, d                // one bit per byte of 4 compare masks; v18 = weights
    and   v\a\().16b, v\a\().16b, v18.16b
    and   v\b\().16b, v\b\().16b, v18.16b
    and   v\c\().16b, v\c\().16b, v18.16b
    and   v\d\().16b, v\d\().16b, v18.16b
    addp  v\a\().16b, v\a\().16b, v\b\().16b
    addp  v\c\().16b, v\c\().16b, v\d\().16b
    addp  v\a\().16b, v\a\().16b, v\c\().16b
    addp  v\a\().16b, v\a\().16b, v\a\().16b
    fmov  \xd, d\a
.endm
.macro CTZ xd, xn
    rbit  \xd, \xn
    clz   \xd, \xd
.endm
.macro POPCNT xd, xn                        // kills v30
    fmov  d30, \xn
    cnt   v30.8b, v30.8b
    addv  b30, v30.8b
    fmov  w\xd, s30                         // \xd is a register number
.endm
.macro NONWORD v, t                         // \v = 0xff where the byte is ASCII and no letter or digit. v21 0x20 v22 'a' v23 26 v24 '0' v25 10
    orr   \t\().16b, \v\().16b, v21.16b
    sub   \t\().16b, \t\().16b, v22.16b
    cmhi  \t\().16b, v23.16b, \t\().16b      // letter
    sub   v31.16b, \v\().16b, v24.16b
    cmhi  v31.16b, v25.16b, v31.16b         // digit
    orr   \t\().16b, \t\().16b, v31.16b
    cmlt  v31.16b, \v\().16b, #0            // above ASCII
    orr   \t\().16b, \t\().16b, v31.16b
    mvn   \v\().16b, \t\().16b
.endm
.macro NONWORD_INIT
    movi  v21.16b, #0x20
    movi  v22.16b, #'a'
    movi  v23.16b, #26
    movi  v24.16b, #'0'
    movi  v25.16b, #10
.endm

// word_byte(w0 byte) -> w0 1 for a letter, a digit or a byte above ASCII. Kills w1, w2.
.p2align 3
word_byte:
    orr   w1, w0, #0x20
    sub   w1, w1, #'a'
    sub   w2, w0, #'0'
    cmp   w1, #26
    ccmp  w2, #10, #0, hs
    cset  w1, lo                            // ASCII letter or digit
    cmp   w0, #0x80
    csinc w0, w1, wzr, lo
    ret

//   x19 line  x20 text end  x21 line number  x22 write pointer  x23 elements  x24 Q  x25 query bytes  x26 masks  x27 line length
//   x28 frame  v16 LF  v18 weights  v21-v25 NONWORD constants
.p2align 4
_t_fuzzy:
    stp   x29, x30, [sp, #-96]!
    mov   x29, sp
    stp   x19, x20, [sp, #16]
    stp   x21, x22, [sp, #32]
    stp   x23, x24, [sp, #48]
    stp   x25, x26, [sp, #64]
    stp   x27, x28, [sp, #80]
    sub   sp, sp, #F_SIZE
    mov   x28, sp
    cbz   x3, Lz_ret
    cmp   x3, x1
    b.hi  Lz_ret
    mov   x19, x0
    add   x20, x0, x1
    mov   x21, x2                           // query, for now
    mov   x25, x3
    mov   x22, x5                           // scratch, for now
    str   x4, [x28, #F_OUT]
    mov   x0, x22                           // elements 16, masks 8, two index arrays 4 + 4, search tables 6: all per query byte
    add   x1, x25, x25, lsl #2
    lsl   x1, x1, #3
    add   x1, x1, #256
    bl    _ar_alloc
    mov   x23, x0
    add   x26, x23, x25, lsl #4             // masks
    add   x1, x26, x25, lsl #3
    add   x2, x1, x25, lsl #2
    stp   x1, x2, [x28, #F_IDX]
    add   x3, x2, x25, lsl #2               // search tables
    mov   x0, x28
    mov   x1, x21
    mov   x2, x25
    bl    sub_init
    ldr   x9, [x28, #S_FOLD]                // split the folded query into elements
    ldr   x10, [x28, #S_MASK]
    mov   x11, x23
    mov   x12, #0                           // offset
    mov   x13, #0                           // word starts
1:  ldrb  w4, [x9, x12]
    mov   w5, #1
    cmp   w4, #0xc0
    cinc  w5, w5, hs
    cmp   w4, #0xe0
    cinc  w5, w5, hs
    cmp   w4, #0xf0
    cinc  w5, w5, hs
    ldrb  w6, [x10, x12]
    lsr   w6, w6, #5
    stp   w5, w6, [x11, #E_LEN]
    str   w12, [x11, #E_OFF]
    str   wzr, [x11]
    cbz   x12, 2f
    sub   x7, x12, #1
    ldrb  w0, [x9, x7]
    bl    word_byte
    add   x13, x13, #1
    sub   x13, x13, x0
2:  mov   x7, #0
3:  ldrb  w4, [x9, x12]
    strb  w4, [x11, x7]
    add   x12, x12, #1
    add   x7, x7, #1
    cmp   w7, w5
    b.lo  3b
    add   x11, x11, #16
    cmp   x12, x25
    b.lo  1b
    sub   x24, x11, x23
    lsr   x24, x24, #4                      // Q
    str   x13, [x28, #F_BQ]
    stp   x23, x24, [x28, #F_ELEM]
    str   x25, [x28, #F_QB]
    mov   x21, #0
    ldr   x0, [x28, #F_OUT]
    ldr   x22, [x0, #A_CUR]
    LA    x3, _rt_bits
    ldr   q18, [x3]
    movi  v16.16b, #10
    NONWORD_INIT
.p2align 5
Lz_line:
    cmp   x19, x20
    b.hs  Lz_done
    ldp   q0, q1, [x19]
    ldp   q2, q3, [x19, #32]
    cmeq  v4.16b, v0.16b, v16.16b
    cmeq  v5.16b, v1.16b, v16.16b
    cmeq  v6.16b, v2.16b, v16.16b
    cmeq  v7.16b, v3.16b, v16.16b
    BITS64 x9, 4, 5, 6, 7
    sub   x10, x20, x19
    cmp   x10, #64
    b.hs  1f
    mov   x11, #1                           // the text ends here: a line end for the search
    lsl   x11, x11, x10
    orr   x9, x9, x11
1:  add   x21, x21, #1
    cbz   x9, Lz_long
    CTZ   x27, x9
    cmp   x27, x25
    b.lo  Lz_next
    mov   x11, #-1
    lsl   x11, x11, x27
    mvn   x11, x11                          // bits of this line
    orr   v4.16b, v0.16b, v21.16b
    orr   v5.16b, v1.16b, v21.16b
    orr   v6.16b, v2.16b, v21.16b
    orr   v7.16b, v3.16b, v21.16b
    mov   x12, x11                          // places still allowed
    mov   x13, #0                           // places taken
    mov   x14, x23
    mov   x15, x26
    mov   x16, x24
2:  ld1r  {v19.16b}, [x14]
    ldp   w4, w5, [x14, #E_LEN]
    cbz   w5, 3f
    cmeq  v26.16b, v4.16b, v19.16b          // a letter: the text with bit 0x20 set
    cmeq  v27.16b, v5.16b, v19.16b
    cmeq  v28.16b, v6.16b, v19.16b
    cmeq  v29.16b, v7.16b, v19.16b
    b     4f
3:  cmeq  v26.16b, v0.16b, v19.16b
    cmeq  v27.16b, v1.16b, v19.16b
    cmeq  v28.16b, v2.16b, v19.16b
    cmeq  v29.16b, v3.16b, v19.16b
    cmp   w4, #1
    b.ne  Lz_wide
4:  BITS64 x17, 26, 27, 28, 29
    and   x17, x17, x11
    str   x17, [x15], #8
    ands  x17, x17, x12
    b.eq  Lz_next
    neg   x9, x17
    and   x17, x17, x9                      // lowest place
    orr   x13, x13, x17
    neg   x9, x17
    bic   x12, x9, x17                      // places above it
    add   x14, x14, #16
    subs  x16, x16, #1
    b.ne  2b
// the line matches. One run of bytes?
    mov   x9, x11
    mov   x14, x23
    mov   x15, x26
    mov   x16, x24
5:  ldr   w4, [x14, #E_OFF]
    ldr   x5, [x15], #8
    lsr   x5, x5, x4
    and   x9, x9, x5
    add   x14, x14, #16
    subs  x16, x16, #1
    b.ne  5b
    movi  v31.16b, #0xbf                    // continuation bytes are -128 .. -65
    cmgt  v26.16b, v0.16b, v31.16b
    cmgt  v27.16b, v1.16b, v31.16b
    cmgt  v28.16b, v2.16b, v31.16b
    cmgt  v29.16b, v3.16b, v31.16b
    BITS64 x10, 26, 27, 28, 29              // x10 = first bytes of scalars
    cbz   x9, Lz_rank3
    CTZ   x4, x9                            // start of the run
    mov   x5, #-1
    lsl   x5, x5, x25
    mvn   x5, x5
    lsl   x13, x5, x4
    ldr   x8, [x28, #F_BQ]
    cbz   x4, 6f
    mov   x5, #-1
    lsl   x5, x5, x4
    bic   x5, x10, x5
    POPCNT 9, x5                            // elements before the run
    sub   x9, x9, x8
    sub   x5, x4, #1
    ldrb  w0, [x19, x5]
    bl    word_byte
    add   x9, x9, x0
    sub   x9, x9, #1                        // penalty
    mov   w8, #2
    b     Lz_emit
6:  mvn   x9, x8                            // -(1 + BQ)
    cmp   x27, x25
    cset  w8, ne                            // rank 0: the whole line
    b     Lz_emit

Lz_wide:                                    // an element of 2 to 4 bytes: and the masks of its bytes
    mov   x6, #1
7:  add   x7, x19, x6
    ldrb  w8, [x14, x6]
    dup   v19.16b, w8
    ldp   q30, q31, [x7]
    cmeq  v30.16b, v30.16b, v19.16b
    cmeq  v31.16b, v31.16b, v19.16b
    and   v26.16b, v26.16b, v30.16b
    and   v27.16b, v27.16b, v31.16b
    ldp   q30, q31, [x7, #32]
    cmeq  v30.16b, v30.16b, v19.16b
    cmeq  v31.16b, v31.16b, v19.16b
    and   v28.16b, v28.16b, v30.16b
    and   v29.16b, v29.16b, v31.16b
    add   x6, x6, #1
    cmp   w6, w4
    b.lo  7b
    b     4b

Lz_rank3:                                   // x13 places, x17 last place, x10 scalars, x11 line
    NONWORD v0, v4
    NONWORD v1, v5
    NONWORD v2, v6
    NONWORD v3, v7
    BITS64 x14, 0, 1, 2, 3
    lsl   x14, x14, #1
    orr   x14, x14, #1                      // word starts
    mov   x9, #0x7fffffff                   // best penalty
    mov   x8, #0                            // its places
    ldr   x15, [x26]                        // starts
    sub   x0, x24, #1                       // Q - 1
8:  sub   x4, x17, #1
    and   x4, x4, x10
    POPCNT 4, x4                            // index of the last element
    sub   x4, x4, x0                        // last + 1 - Q; costs count in tens here
    sub   x5, x4, x24, lsl #1               // the least any start from here on can cost
    cmp   x5, x9
    b.ge  Lz_r3done
    and   x5, x13, x14
    POPCNT 5, x5
    sub   x4, x4, x5, lsl #1                // last + 1 - Q - 2 * word starts
    cmp   x4, x9
    csel  x9, x4, x9, lt
    csel  x8, x13, x8, lt
    sub   x4, x15, #1                       // next start
    ands  x15, x15, x4
    b.eq  Lz_r3done
    neg   x17, x15
    and   x17, x17, x15
    mov   x13, x17
    cbz   x0, 8b
    mov   x16, x0
    add   x5, x26, #8
9:  neg   x12, x17
    bic   x12, x12, x17
    ldr   x4, [x5], #8
    ands  x4, x4, x12
    b.eq  Lz_r3done                         // no later start can match
    neg   x17, x4
    and   x17, x17, x4
    orr   x13, x13, x17
    subs  x16, x16, #1
    b.ne  9b
    b     8b
Lz_r3done:
    mov   x13, x8
    cmp   x24, x25
    b.eq  1f
    bic   x10, x11, x10                     // continuation bytes belong to their element
    and   x4, x10, x13, lsl #1
    orr   x13, x13, x4
    and   x4, x10, x13, lsl #1
    orr   x13, x13, x4
    and   x4, x10, x13, lsl #1
    orr   x13, x13, x4
1:  add   x9, x9, x9, lsl #2
    lsl   x9, x9, #1                        // * 10
    mov   w8, #3

// line number, rank w8, penalty x9, runs of x13
Lz_emit:
    ldr   x0, [x28, #F_OUT]
    str   x22, [x0, #A_CUR]
    ROOM  x0, #1024, x4, x5
    mov   x0, x22
    mov   x1, x21
    bl    putdec
    mov   w1, #9
    add   w8, w8, #'0'
    strb  w1, [x0], #1
    strb  w8, [x0], #1
    strb  w1, [x0], #1
    tbz   x9, #63, 1f
    mov   w1, #'-'
    strb  w1, [x0], #1
    neg   x9, x9
1:  mov   x1, x9
    bl    putdec
    mov   w1, #9
2:  strb  w1, [x0], #1                      // tab or comma
    CTZ   x8, x13
    lsr   x9, x13, x8
    mvn   x9, x9
    CTZ   x9, x9                            // run length
    add   x9, x9, x8                        // run end, 63 at most
    mov   x1, x8
    bl    putdec
    mov   w1, #'-'
    strb  w1, [x0], #1
    mov   x1, x9
    bl    putdec
    mov   x10, #-1
    lsl   x10, x10, x9
    mov   w1, #','
    ands  x13, x13, x10
    b.ne  2b
    mov   w1, #10
    strb  w1, [x0], #1
    mov   x22, x0
Lz_next:
    add   x19, x19, x27
    add   x19, x19, #1
    b     Lz_line

Lz_long:                                    // 64 bytes or more
    add   x0, x19, #64
    mov   x1, x20
    bl    line_end
    sub   x27, x0, x19
    cmp   x27, x25
    b.lo  Lz_next
    ldr   x0, [x28, #F_OUT]
    str   x22, [x0, #A_CUR]
    mov   x0, x28
    mov   x1, x19
    mov   x2, x27
    mov   x3, x21
    bl    fuzzy_long
    ldr   x0, [x28, #F_OUT]
    ldr   x22, [x0, #A_CUR]
    LA    x3, _rt_bits
    ldr   q18, [x3]
    movi  v16.16b, #10
    NONWORD_INIT
    b     Lz_next
Lz_done:
    ldr   x0, [x28, #F_OUT]
    str   x22, [x0, #A_CUR]
Lz_ret:
    mov   sp, x29
    ldp   x19, x20, [sp, #16]
    ldp   x21, x22, [sp, #32]
    ldp   x23, x24, [sp, #48]
    ldp   x25, x26, [sp, #64]
    ldp   x27, x28, [sp, #80]
    ldp   x29, x30, [sp], #96
    ret

// next_occ(x0 from, x1 end, x2 element) -> x0 place or 0. Reads up to 18 past the end. Kills x3-x9, v0-v5.
.p2align 4
next_occ:
    ldp   w3, w4, [x2, #E_LEN]
    lsl   w4, w4, #5
    dup   v2.16b, w4                        // 0x20 for a letter
    ld1r  {v3.16b}, [x2]
    sub   x5, x3, #1
    add   x6, x2, x5
    ld1r  {v4.16b}, [x6]
1:  cmp   x0, x1
    b.hs  8f
    ldr   q0, [x0]
    ldr   q1, [x0, x5]
    orr   v0.16b, v0.16b, v2.16b
    orr   v1.16b, v1.16b, v2.16b
    cmeq  v0.16b, v0.16b, v3.16b
    cmeq  v1.16b, v1.16b, v4.16b
    and   v0.16b, v0.16b, v1.16b
    shrn  v0.8b, v0.8h, #4
    fmov  x6, d0
    cbnz  x6, 2f
    add   x0, x0, #16
    b     1b
2:  and   x6, x6, #0x8888888888888888
3:  rbit  x7, x6
    clz   x7, x7
    add   x7, x0, x7, lsr #2
    cmp   x7, x1
    b.hs  8f
    cmp   w3, #2
    b.hi  4f
    mov   x0, x7                            // first and last byte are the element
    ret
4:  ldr   w8, [x7]                          // 3 or 4 bytes
    ldr   w9, [x2]
    eor   w8, w8, w9
    lsl   w9, w3, #3                        // drop the bytes above the length
    neg   w9, w9
    lsl   w8, w8, w9                        // shift is 32 - 8 len, modulo 32
    cbnz  w8, 5f
    mov   x0, x7
    ret
5:  sub   x7, x6, #1
    ands  x6, x6, x7
    b.ne  3b
    add   x0, x0, #16
    b     1b
8:  mov   x0, #0
    ret

// count_scalars / count_nonword (x0 ptr, x1 end) -> x0. Read up to 15 past the end. Kill x1-x3, v0, v1, v4-v7, v21-v25, v31.
.macro COUNTER name, nonword
.p2align 4
\name:
    sub   x1, x1, x0
    mov   x2, #0
    adr   x3, Liota
    ldr   q5, [x3]
  .if \nonword
    NONWORD_INIT
  .else
    movi  v7.16b, #0xbf
  .endif
1:  cmp   x1, #0
    b.le  2f
    cmp   x1, #16
    mov   w3, #16
    csel  w3, w1, w3, lo
    dup   v6.16b, w3
    ldr   q0, [x0], #16
  .if \nonword
    NONWORD v0, v4
  .else
    cmgt  v0.16b, v0.16b, v7.16b
  .endif
    cmhi  v6.16b, v6.16b, v5.16b            // lanes inside the range
    and   v0.16b, v0.16b, v6.16b
    addv  b0, v0.16b
    smov  w3, v0.b[0]
    sub   x2, x2, w3, sxtw
    sub   x1, x1, #16
    b     1b
2:  mov   x0, x2
    ret
.endm
    COUNTER count_scalars, 0
    COUNTER count_nonword, 1

// fuzzy_long(x0 frame, x1 line, x2 length, x3 line number): one line of 64 bytes or more, writes its row if it matches
//   x19 frame  x20 line  x21 line end  x22 places (u32)  x23 elements  x24 Q  x25 index of the last element
//   x26 best penalty  x27 word starts among the places  x28 word starts left in the line
//   stack: line number, start, address of the last place, rank
.p2align 4
fuzzy_long:
    stp   x29, x30, [sp, #-144]!
    mov   x29, sp
    stp   x19, x20, [sp, #16]
    stp   x21, x22, [sp, #32]
    stp   x23, x24, [sp, #48]
    stp   x25, x26, [sp, #64]
    stp   x27, x28, [sp, #80]
    str   x3, [sp, #96]
    mov   x19, x0
    mov   x20, x1
    add   x21, x1, x2
    ldr   x22, [x19, #F_IDX]
    ldp   x23, x24, [x19, #F_ELEM]
    mov   x0, x20                           // greedy from the first start
    mov   x25, #0
1:  mov   x1, x21
    add   x2, x23, x25, lsl #4
    bl    next_occ
    cbz   x0, Ll_ret
    sub   x1, x0, x20
    str   w1, [x22, x25, lsl #2]
    add   x2, x23, x25, lsl #4
    ldr   w2, [x2, #E_LEN]
    str   x0, [x29, #112]
    add   x0, x0, x2
    add   x25, x25, #1
    cmp   x25, x24
    b.lo  1b
    ldr   w0, [x22]                         // one run?
    add   x0, x0, x20
    str   x0, [x29, #104]
    mov   x1, x21
    mov   x2, x19
    bl    sub_next
    cbz   x0, Ll_rank3
    sub   x25, x0, x20                      // yes: from x25
    ldr   x26, [x19, #F_BQ]
    ldr   x27, [x19, #F_QB]
    cbz   x25, 2f
    mov   x1, x0
    mov   x0, x20
    bl    count_scalars
    sub   x26, x0, x26
    add   x1, x20, x25
    ldrb  w0, [x1, #-1]
    bl    word_byte
    add   x26, x26, x0
    sub   x26, x26, #1
    mov   w8, #2
    b     3f
2:  mvn   x26, x26
    sub   x1, x21, x20
    cmp   x1, x27
    cset  w8, ne
3:  str   w25, [x22]                        // the row has one range: one element of the query's length
    add   x27, x27, x25
    bl    fuzzy_head
    mov   x1, x25
    bl    putdec
    mov   w1, #'-'
    strb  w1, [x0], #1
    mov   x1, x27
    bl    putdec
    b     Ll_row_end

Ll_rank3:
    mov   x0, x20                           // word starts: the line start and each place after a non-word byte
    sub   x1, x21, #1
    bl    count_nonword
    add   x28, x0, #1
    mov   x0, x20
    ldr   x1, [x29, #112]
    bl    count_scalars
    mov   x25, x0
    mov   x27, #0
    mov   x9, #0
4:  ldr   w0, [x22, x9, lsl #2]
    bl    word_start
    add   x27, x27, x0
    add   x9, x9, #1
    cmp   x9, x24
    b.lo  4b
    mov   x26, #0x7fffffffffff
Ll_score:                                   // the places are set: x25, x27 fit them
    sub   x1, x25, x24
    add   x1, x1, #1
    cmp   x28, x24                          // last + 1 - Q; costs count in tens here
    csel  x2, x28, x24, lo
    sub   x2, x1, x2, lsl #1
    cmp   x26, x2                           // no start from here on can cost less
    b.le  Ll_best
    sub   x1, x1, x27, lsl #1
    cmp   x1, x26
    b.ge  5f
    mov   x26, x1
    ldr   x0, [x19, #F_BEST]
    mov   x1, x22
    lsl   x2, x24, #2
    bl    _memcpy
5:  ldr   x0, [x29, #104]                   // next start
    add   x0, x0, #1
    mov   x1, x21
    mov   x2, x23
    bl    next_occ
    cbz   x0, Ll_best
    ldr   x10, [x29, #104]
    str   x0, [x29, #104]
    sub   x11, x0, x20
6:  sub   x0, x10, x20                      // word starts passed: they are at or below the old start .. new start - 1
    bl    word_start
    sub   x28, x28, x0
    add   x10, x10, #1
    sub   x0, x10, x20
    cmp   x0, x11
    b.lo  6b
    mov   x9, #0                            // move the places that the new start pushes on
7:  ldr   w0, [x22, x9, lsl #2]
    bl    word_start
    sub   x27, x27, x0
    str   w11, [x22, x9, lsl #2]
    mov   x0, x11
    bl    word_start
    add   x27, x27, x0
    add   x2, x23, x9, lsl #4
    ldr   w2, [x2, #E_LEN]
    add   x0, x11, x2                       // the next element starts here or later
    add   x9, x9, #1
    cmp   x9, x24
    b.hs  8f
    ldr   w1, [x22, x9, lsl #2]
    cmp   x1, x0
    b.hs  Ll_score                          // still good, and so are all after it
    add   x0, x20, x0
    mov   x1, x21
    add   x2, x23, x9, lsl #4
    mov   x10, x9
    bl    next_occ
    mov   x9, x10
    cbz   x0, Ll_best
    sub   x11, x0, x20
    b     7b
8:  ldr   x0, [x29, #112]                   // the last place moved
    add   x1, x20, x11
    str   x1, [x29, #112]
    bl    count_scalars
    add   x25, x25, x0
    b     Ll_score

Ll_best:
    add   x26, x26, x26, lsl #2
    lsl   x26, x26, #1                      // * 10
    mov   w8, #3
    bl    fuzzy_head
    ldr   x22, [x19, #F_BEST]
    mov   x9, #0
9:  ldr   w10, [x22, x9, lsl #2]            // a range starts
    mov   x11, x10
10: add   x2, x23, x9, lsl #4
    ldr   w2, [x2, #E_LEN]
    add   x11, x11, x2
    add   x9, x9, #1
    cmp   x9, x24
    b.hs  11f
    ldr   w1, [x22, x9, lsl #2]
    cmp   x1, x11
    b.eq  10b
11: mov   x1, x10
    bl    putdec
    mov   w1, #'-'
    strb  w1, [x0], #1
    mov   x1, x11
    bl    putdec
    cmp   x9, x24
    b.hs  Ll_row_end
    mov   w1, #','
    strb  w1, [x0], #1
    b     9b
Ll_row_end:
    mov   w1, #10
    strb  w1, [x0], #1
    ldr   x1, [x19, #F_OUT]
    str   x0, [x1, #A_CUR]
Ll_ret:
    ldp   x19, x20, [sp, #16]
    ldp   x21, x22, [sp, #32]
    ldp   x23, x24, [sp, #48]
    ldp   x25, x26, [sp, #64]
    ldp   x27, x28, [sp, #80]
    ldp   x29, x30, [sp], #144
    ret

// word_start(x0 place in the line x20) -> x0 1 when it is 0 or follows a non-word byte. Kills x1, x2.
word_start:
    cbz   x0, 1f
    add   x1, x20, x0
    ldrb  w0, [x1, #-1]
    orr   w1, w0, #0x20
    sub   w1, w1, #'a'
    sub   w2, w0, #'0'
    cmp   w1, #26
    ccmp  w2, #10, #0, hs
    cset  w1, hs
    cmp   w0, #0x80
    csel  w0, w1, wzr, lo
    ret
1:  mov   x0, #1
    ret

// fuzzy_head(w8 rank): part of fuzzy_long. Checks room for the row, writes number, rank, penalty x26 -> x0 write pointer
fuzzy_head:
    stp   x29, x30, [sp, #-16]!
    ldr   x0, [x19, #F_OUT]
    add   x1, x24, x24, lsl #1
    lsl   x1, x1, #3                        // 24 bytes per element at most
    add   x1, x1, #128
    ROOM  x0, x1, x2, x3
    ldr   x1, [x29, #96]
    mov   x0, x2
    bl    putdec
    mov   w1, #9
    add   w8, w8, #'0'
    strb  w1, [x0], #1
    strb  w8, [x0], #1
    strb  w1, [x0], #1
    tbz   x26, #63, 1f
    mov   w1, #'-'
    strb  w1, [x0], #1
    neg   x26, x26
1:  mov   x1, x26
    bl    putdec
    mov   w1, #9
    strb  w1, [x0], #1
    ldp   x29, x30, [sp], #16
    ret

// ================================================================ lines
// line_end(x0 from, x1 text end) -> x0 the next LF, or the text end. Reads up to 63 past the end. Kills x2, v0-v4.
.p2align 4
line_end:
    movi  v4.16b, #10
1:  cmp   x0, x1
    b.hs  8f
    ldr   q0, [x0]
    cmeq  v0.16b, v0.16b, v4.16b
    shrn  v0.8b, v0.8h, #4
    fmov  x2, d0
    cbnz  x2, 7f
    add   x0, x0, #16
2:  ldp   q0, q1, [x0]                      // a long line: 32 bytes per step
    cmeq  v0.16b, v0.16b, v4.16b
    cmeq  v1.16b, v1.16b, v4.16b
    orr   v2.16b, v0.16b, v1.16b
    umaxv b2, v2.16b
    fmov  w2, s2
    cbnz  w2, 3f
    add   x0, x0, #32
    cmp   x0, x1
    b.lo  2b
8:  mov   x0, x1
    ret
3:  shrn  v0.8b, v0.8h, #4
    fmov  x2, d0
    cbnz  x2, 7f
    add   x0, x0, #16
    shrn  v1.8b, v1.8h, #4
    fmov  x2, d1
7:  rbit  x2, x2
    clz   x2, x2
    add   x0, x0, x2, lsr #2
    cmp   x0, x1
    csel  x0, x0, x1, lo
    ret

// line_start(x0 place, x1 text start) -> x0 start of its line. Kills x2.
.p2align 4
line_start:
1:  cmp   x0, x1
    b.ls  2f
    ldrb  w2, [x0, #-1]
    cmp   w2, #10
    b.eq  2f
    sub   x0, x0, #1
    b     1b
2:  ret

// ================================================================ fmt
// Each toggle builds one replaced region, then writes: header, text before, region, text after.
// Selection arithmetic in MarkEdit counts UTF-16 units. All inserted and removed text is ASCII, so bytes give the same
// result except when a position moves out of the edited piece into other text: utf16_fwd and utf16_back do those steps.
// When MarkEdit's toggle throws, text and selection stay: Lx_same.
//   in every fmt routine: x19 text  x20 length  x21 from  x22 to  x23 out  x24 kind  x25 node arena  x26 scratch

// put_header(x0 anchor, x1 head): "anchor tab head LF" at out
.p2align 4
put_header:
    stp   x29, x30, [sp, #-32]!
    mov   x29, sp
    str   x1, [sp, #16]
    mov   x1, x0
    ROOM  x23, #64, x0, x3
    bl    putdec
    mov   w1, #9
    strb  w1, [x0], #1
    ldr   x1, [sp, #16]
    bl    putdec
    mov   w1, #10
    strb  w1, [x0], #1
    str   x0, [x23, #A_CUR]
    ldp   x29, x30, [sp], #32
    ret

// fmt_write(x0 anchor, x1 head, x2 cut start, x3 region, x4 region length, x5 cut end)
.p2align 4
fmt_write:
    stp   x29, x30, [sp, #-48]!
    mov   x29, sp
    stp   x2, x3, [sp, #16]
    stp   x4, x5, [sp, #32]
    bl    put_header
    mov   x0, x23
    mov   x1, x19
    ldr   x2, [sp, #16]
    bl    _out_put
    mov   x0, x23
    ldp   x1, x2, [sp, #24]
    bl    _out_put
    mov   x0, x23
    ldr   x3, [sp, #40]
    add   x1, x19, x3
    sub   x2, x20, x3
    bl    _out_put
    ldp   x29, x30, [sp], #48
    ret

// utf16_fwd(x0 place, x1 units) -> x0 place that many UTF-16 units on, or -1 past the end.
// Half of a 4-byte scalar is 2 bytes. Kills x1-x4.
utf16_fwd:
1:  cbz   x1, 3f
    cmp   x0, x20
    b.hs  4f
    ldrb  w2, [x19, x0]
    mov   w3, #1
    cmp   w2, #0xc0
    cinc  w3, w3, hs
    cmp   w2, #0xe0
    cinc  w3, w3, hs
    cmp   w2, #0xf0
    b.hs  2f
    add   x0, x0, x3
    sub   x1, x1, #1
    b     1b
2:  add   x0, x0, #2                        // first half
    subs  x1, x1, #1
    b.eq  3f
    add   x0, x0, #2
    sub   x1, x1, #1
    b     1b
3:  ret
4:  mov   x0, #-1
    ret

// utf16_back(x0 place, x1 units) -> x0 place that many UTF-16 units back, 0 at the least. Kills x1-x3.
utf16_back:
1:  cbz   x1, 4f
    cbz   x0, 4f
    mov   x3, x0
2:  sub   x0, x0, #1
    ldrb  w2, [x19, x0]
    and   w2, w2, #0xc0
    cmp   w2, #0x80
    b.eq  2b
    sub   x3, x3, x0
    sub   x1, x1, #1
    cmp   x3, #4
    b.ne  1b
    cbz   x1, 3f                            // stops between the halves
    sub   x1, x1, #1
    b     1b
3:  add   x0, x0, #2
4:  ret

// ---- the part of the text that decides bold, italic, strike and code
// Only the inline nodes round `from` count, and they lie in one leaf block. A blank line ends every leaf, so the region
// ends at the first blank line after `from`. It starts at a line that finds the block parser in its first state:
//   at column 0, after a blank line, no list mark, no '>': such a line closes each container and each leaf.
// Then only a top-level fence or an HTML block that runs over blank lines can still be open there. One pass over the
// text before the line follows these. A fence or comment at column 0 leaves its containers too, so it is top-level for
// sure and is itself a good start. One with 1-3 spaces may belong to a list item: it counts as closed only if no line in
// it can leave that item. In all other cases of doubt the region starts at 0.

// fmt_region(x19 text, x20 length, x21 from) -> x0 region start, x1 region end (offsets)
//   x22 text end  x23 region start  x24 open fence byte, or 0  x25 its line start  x26 its length  x27 its indent
//   x28 blank line that ends the last run of lines with a '<' line in it   x9 block  x10 candidates in it
.macro MOVW3 reg, a, b, c
    mov   \reg, #(\a | \b << 8)
    movk  \reg, #\c, lsl #16
.endm
.set REGION_BACK, 65536                     // look back at most this far for a start line
.p2align 4
fmt_region:
    stp   x29, x30, [sp, #-96]!
    mov   x29, sp
    stp   x22, x23, [sp, #16]
    stp   x24, x25, [sp, #32]
    stp   x26, x27, [sp, #48]
    str   x28, [sp, #64]
    add   x22, x19, x20
    add   x0, x19, x21
    mov   x1, x22
    bl    blank_after
    sub   x0, x0, x19
    str   x0, [sp, #72]
// back to a start line
    add   x0, x19, x21
    mov   x1, x19
    bl    line_start
    mov   x23, x0
    sub   x24, x0, #REGION_BACK
1:  cmp   x23, x19
    b.ls  Lg_done
    cmp   x23, x24
    b.lo  Lg_unsure
    ldrb  w2, [x23]
    ldrb  w3, [x23, #1]
    cmp   w2, #' '                          // space, tab, LF, end of text
    b.ls  4f
    sub   w4, w2, #'0'
    cmp   w4, #9
    b.ls  4f
    cmp   w2, #'>'
    b.eq  4f
    cmp   w2, #'-'
    mov   w5, #'+'
    ccmp  w2, w5, #4, ne
    mov   w5, #'*'
    ccmp  w2, w5, #4, ne
    b.ne  2f
    cmp   w3, #' '                          // a list mark
    b.ls  4f
2:  sub   x4, x23, #1                       // is the line before blank?
3:  cmp   x4, x19
    b.ls  Lg_scan
    ldrb  w5, [x4, #-1]!
    cmp   w5, #10
    b.eq  Lg_scan
    cmp   w5, #' '
    b.eq  3b
    cmp   w5, #9
    b.eq  3b
4:  sub   x0, x23, #1
    mov   x1, x19
    bl    line_start
    mov   x23, x0
    b     1b

Lg_scan:
    mov   x24, #0
    mov   x28, x19
    LA    x3, _rt_bits
    ldr   q20, [x3]
    movi  v21.16b, #'`'
    movi  v22.16b, #'~'
    movi  v23.16b, #'<'
    movi  v24.16b, #10
    movi  v25.16b, #' '
    sub   x9, x19, #63                      // the first byte goes in as a candidate, then blocks from byte 1
    mov   x10, #0
    mov   x11, x19
    b     Lg_cand

// candidates: "``", "~~" or '<', with a line end or a space before
.macro GCAND out, pre, cur, nxt
    cmeq  v5.16b, \cur\().16b, v21.16b
    cmeq  v6.16b, \cur\().16b, v22.16b
    cmeq  v7.16b, \cur\().16b, \nxt\().16b
    orr   v5.16b, v5.16b, v6.16b
    and   v5.16b, v5.16b, v7.16b
    cmeq  v6.16b, \cur\().16b, v23.16b
    cmeq  v7.16b, \pre\().16b, v24.16b
    orr   v5.16b, v5.16b, v6.16b
    cmeq  v6.16b, \pre\().16b, v25.16b
    orr   v7.16b, v7.16b, v6.16b
    and   \out\().16b, v5.16b, v7.16b
.endm
.p2align 5
Lg_next:
    cbnz  x10, Lg_bit
Lg_block:
    add   x9, x9, #64
Lg_load:
    cmp   x9, x23
    b.hs  Lg_end
    ldp   q0, q1, [x9]
    ldp   q2, q3, [x9, #32]
    ldur  q16, [x9, #-1]
    ldur  q17, [x9, #1]
    GCAND v26, v16, v0, v17
    ldur  q16, [x9, #15]
    ldur  q17, [x9, #17]
    GCAND v27, v16, v1, v17
    ldur  q16, [x9, #31]
    ldur  q17, [x9, #33]
    GCAND v28, v16, v2, v17
    ldur  q16, [x9, #47]
    ldur  q17, [x9, #49]
    GCAND v29, v16, v3, v17
    orr   v0.16b, v26.16b, v27.16b
    orr   v1.16b, v28.16b, v29.16b
    orr   v0.16b, v0.16b, v1.16b
    umaxv b0, v0.16b
    fmov  w0, s0
    cbz   w0, Lg_block
    and   v26.16b, v26.16b, v20.16b
    and   v27.16b, v27.16b, v20.16b
    and   v28.16b, v28.16b, v20.16b
    and   v29.16b, v29.16b, v20.16b
    addp  v26.16b, v26.16b, v27.16b
    addp  v28.16b, v28.16b, v29.16b
    addp  v26.16b, v26.16b, v28.16b
    addp  v26.16b, v26.16b, v26.16b
    fmov  x10, d26
Lg_bit:
    rbit  x0, x10
    clz   x0, x0
    add   x11, x9, x0
    sub   x0, x10, #1
    and   x10, x10, x0
    cmp   x11, x23
    b.hs  Lg_end
Lg_cand:                                    // x11 candidate
    mov   x12, x11                          // line start, if at most 3 spaces lie between
1:  cmp   x12, x19
    b.ls  2f
    ldrb  w0, [x12, #-1]
    cmp   w0, #10
    b.eq  2f
    cmp   w0, #' '
    b.ne  Lg_next
    sub   x12, x12, #1
    sub   x0, x11, x12
    cmp   x0, #3
    b.ls  1b
    b     Lg_next
2:  sub   x13, x11, x12                     // indent
    ldrb  w14, [x11]
    cbnz  x24, Lg_in_fence
    cmp   w14, #'<'
    b.eq  Lg_html
    cmp   w14, #'`'
    b.eq  3f
    cmp   w14, #'~'                         // the first byte of the text comes here unchecked
    b.ne  Lg_next
3:  mov   x15, x11
4:  ldrb  w0, [x15, #1]!
    cmp   w0, w14
    b.eq  4b
    sub   x15, x15, x11                     // fence length
    cmp   x15, #3
    b.lo  Lg_next
    cmp   w14, #'`'
    b.ne  6f
    add   x1, x11, x15                      // no '`' may follow in the line
5:  cmp   x1, x22
    b.hs  6f
    ldrb  w0, [x1], #1
    cmp   w0, #10
    b.eq  6f
    cmp   w0, #'`'
    b.ne  5b
    b     Lg_next
6:  cmp   x11, x28                          // maybe inside an HTML block that ends at a blank line
    b.lo  Lg_unsure
    mov   x24, x14
    mov   x25, x12
    mov   x26, x15
    mov   x27, x13
    b     Lg_next

Lg_in_fence:                                // does this line close it?
    cmp   x14, x24
    b.ne  Lg_next
    mov   x15, x11
1:  ldrb  w0, [x15, #1]!
    cmp   w0, w14
    b.eq  1b
    sub   x0, x15, x11
    cmp   x0, x26
    b.lo  Lg_next
2:  cmp   x15, x22
    b.hs  3f
    ldrb  w0, [x15], #1
    cmp   w0, #' '
    b.eq  2b
    cmp   w0, #9
    b.eq  2b
    cmp   w0, #10
    b.ne  Lg_next
3:  mov   x24, #0
    cbz   x27, Lg_next
    cmp   x13, x27                          // it may stand in a list item: did each line stay in the item?
    b.lo  Lg_unsure
4:  cmp   x25, x11                          // x25 walks over the lines
    b.hs  Lg_next
    mov   x0, x25
5:  ldrb  w1, [x0], #1
    cmp   w1, #' '
    b.eq  5b
    cmp   w1, #9                            // a tab reaches column 4
    b.eq  6f
    cmp   w1, #10
    b.eq  6f
    sub   x0, x0, #1
    sub   x0, x0, x25
    cmp   x0, x27
    b.lo  Lg_unsure
6:  mov   x0, x25
    mov   x1, x22
    bl    line_end
    add   x25, x0, #1
    b     4b

Lg_html:
    ldrb  w0, [x11, #1]
    cmp   w0, #'?'
    b.eq  Lg_unsure
    cmp   w0, #'!'
    b.eq  Lg_comment
    ldr   w0, [x11, #1]                     // script style pre textarea: 3 letters are enough to doubt
    orr   w0, w0, #0x20202020
    and   w0, w0, #0xffffff
    MOVW3 w1, 's', 'c', 'r'
    MOVW3 w2, 's', 't', 'y'
    cmp   w0, w1
    ccmp  w0, w2, #4, ne
    MOVW3 w1, 'p', 'r', 'e'
    MOVW3 w2, 't', 'e', 'x'
    ccmp  w0, w1, #4, ne
    ccmp  w0, w2, #4, ne
    b.eq  Lg_unsure
    cmp   x11, x28
    b.lo  Lg_next
    mov   x0, x11
    mov   x1, x22
    bl    blank_after
    mov   x28, x0
    b     Lg_next

Lg_comment:
    ldrh  w0, [x11, #2]
    mov   w1, #0x2d2d                       // "--"
    cmp   w0, w1
    b.ne  Lg_unsure
    add   x15, x11, #4                      // first "-->": x15 at its '>'
    movi  v0.16b, #'>'
    movi  v1.16b, #'-'
1:  cmp   x15, x22
    b.hs  Lg_open
    ldr   q2, [x15]
    ldur  q3, [x15, #-1]
    ldur  q4, [x15, #-2]
    cmeq  v2.16b, v2.16b, v0.16b
    cmeq  v3.16b, v3.16b, v1.16b
    cmeq  v4.16b, v4.16b, v1.16b
    and   v2.16b, v2.16b, v3.16b
    and   v2.16b, v2.16b, v4.16b
    shrn  v2.8b, v2.8h, #4
    fmov  x0, d2
    cbnz  x0, 2f
    add   x15, x15, #16
    b     1b
2:  rbit  x0, x0
    clz   x0, x0
    add   x15, x15, x0, lsr #2
    mov   x0, x11
    mov   x1, x22
    bl    line_end
    cmp   x15, x0
    b.lo  Lg_next                           // closed in its own line
    cbnz  x13, Lg_unsure
    cmp   x11, x28
    b.lo  Lg_unsure
    mov   x0, x15
    mov   x1, x22
    bl    line_end
    cmp   x0, x23
    b.hs  3f
    mov   x9, x0                            // go on at the end of its last line
    b     Lg_load
3:  mov   x23, x11                          // the start line lies in the comment: start at the comment
    b     Lg_done
Lg_open:                                    // no end at all
    cbnz  x13, Lg_unsure
    cmp   x11, x28
    b.hs  3b
Lg_unsure:
    mov   x23, x19
    b     Lg_done
Lg_end:
    cbz   x24, Lg_done
    cbnz  x27, Lg_unsure
    mov   x23, x25                          // the start line lies in a fence: start at the fence
Lg_done:
    sub   x0, x23, x19
    ldr   x1, [sp, #72]
    ldp   x22, x23, [sp, #16]
    ldp   x24, x25, [sp, #32]
    ldp   x26, x27, [sp, #48]
    ldr   x28, [sp, #64]
    ldp   x29, x30, [sp], #96
    ret

// blank_after(x0 place, x1 text end) -> x0 start of the first blank line after the line of x0, or the text end.
// Kills x1-x5, v0-v4.
blank_after:
    stp   x29, x30, [sp, #-16]!
    mov   x29, sp
    mov   x5, x1
1:  mov   x1, x5
    bl    line_end
    cmp   x0, x5
    b.hs  3f
    add   x0, x0, #1
    mov   x3, x0
2:  cmp   x3, x5
    b.hs  3f
    ldrb  w2, [x3], #1
    cmp   w2, #' '
    b.eq  2b
    cmp   w2, #9
    b.eq  2b
    cmp   w2, #10
    b.ne  1b
3:  ldp   x29, x30, [sp], #16
    ret

.p2align 4
_t_fmt:
    stp   x29, x30, [sp, #-96]!
    mov   x29, sp
    stp   x19, x20, [sp, #16]
    stp   x21, x22, [sp, #32]
    stp   x23, x24, [sp, #48]
    stp   x25, x26, [sp, #64]
    stp   x27, x28, [sp, #80]
    mov   x19, x0
    mov   x20, x1
    mov   x24, x2
    mov   x21, x3
    mov   x22, x4
    mov   x23, x5
    mov   x25, x6
    mov   x26, x7
    cmp   x22, x20
    ccmp  x21, x22, #2, ls                  // hi: from > to, or to > length
    b.hi  Lx_bad
    ldrb  w0, [x19, x21]                    // the byte after the text is 0
    ldrb  w1, [x19, x22]
    and   w0, w0, #0xc0
    and   w1, w1, #0xc0
    cmp   w0, #0x80                         // inside a scalar
    b.eq  Lx_bad
    cmp   w1, #0x80
    b.eq  Lx_bad
    cmp   x24, #F_H1
    b.lo  Lx_marks
    cmp   x24, #F_BULLET
    b.lo  1f
    cmp   x24, #F_TODO
    b.hi  Lx_bad
    bl    fmt_list
    b     Lx_ok
1:  bl    fmt_lead
Lx_ok:
    mov   w0, #0
Lx_ret:
    ldp   x19, x20, [sp, #16]
    ldp   x21, x22, [sp, #32]
    ldp   x23, x24, [sp, #48]
    ldp   x25, x26, [sp, #64]
    ldp   x27, x28, [sp, #80]
    ldp   x29, x30, [sp], #96
    ret
Lx_bad:
    mov   w0, #2
    b     Lx_ret
Lx_same:
    mov   x0, x21
    mov   x1, x22
    mov   x2, x20
    mov   x3, x19
    mov   x4, #0
    mov   x5, x20
    bl    fmt_write
    b     Lx_ok

// ---- bold, italic, strike, code. x27 row of the table below, x28 mark length
Lx_marks:
    adr   x27, Lmarks
    add   x27, x27, x24, lsl #3
    ldrb  w28, [x27, #2]
    bl    fmt_region
    mov   x24, x0                           // region start (the kind is not needed any more)
    ldr   x9, [x26, #A_CUR]
    sub   x1, x1, x0
    stp   x1, x9, [sp, #-16]!
    mov   x0, x19
    cmp   x1, x20
    b.eq  1f
    add   x1, x1, #64                       // the parser wants 64 zero bytes after its text: use a copy
    mov   x0, x26
    bl    _ar_alloc
    ldr   x2, [sp]
    add   x9, x0, x2
    stp   xzr, xzr, [x9]
    stp   xzr, xzr, [x9, #16]
    stp   xzr, xzr, [x9, #32]
    stp   xzr, xzr, [x9, #48]
    add   x1, x19, x24
    bl    _memcpy
1:  ldr   x1, [sp]
    mov   x2, x25
    mov   x3, x26
    bl    _md_parse
    ldp   x1, x9, [sp], #16
    str   x9, [x26, #A_CUR]
    sub   x5, x21, x24                      // from, in the region
    ldrb  w6, [x27, #3]                     // main kind
    ldrb  w7, [x27, #4]                     // mark kind
    mov   x9, x0                            // innermost node with from < place < to (tree.resolve, side 0)
1:  add   x10, x9, #N_SIZE
    ldr   w11, [x9, #N_END]
    add   x11, x0, x11, lsl #4
2:  cmp   x10, x11
    b.hs  3f
    ldp   w12, w13, [x10]
    cmp   x12, x5
    b.hs  3f                                // children are in order: none further can hold it
    ldr   w14, [x10, #N_END]
    cmp   x13, x5
    csel  x9, x10, x9, hi
    b.hi  1b
    add   x10, x0, x14, lsl #4
    b     2b
3:  ldr   w12, [x9, #N_KIND]
    cmp   w12, w6
    b.ne  Lx_plain
    add   x10, x9, #N_SIZE                  // its marks: exactly two children of the mark kind
    mov   w15, #0
4:  cmp   x10, x11
    b.hs  5f
    ldp   w13, w14, [x10, #N_KIND]
    cmp   w13, w7
    b.ne  41f
    add   w15, w15, #1
    cmp   w15, #1
    csel  x16, x10, x16, eq                 // the first. lint: ok dead-reg (set in round 1, read when w15 is 2)
    csel  x17, x17, x10, eq                 // the last. lint: ok dead-reg
41: add   x10, x0, x14, lsl #4
    b     4b
5:  cmp   w15, #2
    b.ne  Lx_plain
// remove both marks
    ldp   w10, w11, [x16]                   // open mark
    ldp   w12, w13, [x17]                   // close mark
    ldp   w14, w15, [x9]                    // the node
    add   x10, x10, x24                     // region places to text places
    add   x11, x11, x24
    add   x12, x12, x24
    add   x13, x13, x24
    add   x14, x14, x24
    add   x15, x15, x24
    sub   x28, x11, x10                     // removed length
    str   x14, [sp, #-48]!
    stp   x11, x12, [sp, #16]
    str   x15, [sp, #32]
    sub   x27, x22, x28                     // head, if `to` is not past the text inside
    cmp   x22, x12
    b.ls  6f
    subs  x1, x22, x15                      // `to` lies past it: head = that many UTF-16 units after the text inside
    add   x0, x15, x1
    sub   x1, x15, x12                      // behind the node: the close mark's length more
    b.hs  51f
    mov   x0, x15
    sub   x1, x22, x12
51: bl    utf16_fwd
    tbnz  x0, #63, 7f                       // past the end of the new text: MarkEdit throws
    ldr   x15, [sp, #32]
    ldr   x12, [sp, #24]
    sub   x0, x0, x15
    sub   x12, x12, x28
    add   x27, x12, x0
6:  sub   x0, x21, x28
    mov   x1, x27
    ldr   x2, [sp]
    ldp   x3, x4, [sp, #16]
    sub   x4, x4, x3
    add   x3, x19, x3
    ldr   x5, [sp, #32]
    add   sp, sp, #48
    bl    fmt_write
    b     Lx_ok
7:  add   sp, sp, #48
    b     Lx_same
Lx_plain:
    subs  x0, x21, x28                      // are the marks right outside the selection?
    b.lo  8f
    add   x1, x22, x28
    cmp   x1, x20
    b.hi  8f
    ldrb  w2, [x27]                         // every mark is one repeated byte
    ldrb  w3, [x19, x0]
    ldrb  w4, [x19, x22]
    add   x5, x19, x1
    ldrb  w5, [x5, #-1]
    add   x6, x19, x21
    ldrb  w6, [x6, #-1]
    cmp   w3, w2
    ccmp  w4, w2, #0, eq
    ccmp  w5, w2, #0, eq
    ccmp  w6, w2, #0, eq
    b.ne  8f
    mov   x5, x1                            // yes: take them away
    sub   x1, x22, x28
    mov   x2, x0
    add   x3, x19, x21
    sub   x4, x22, x21
    bl    fmt_write
    b     Lx_ok
8:  add   x0, x21, x28                      // no: put them around it
    add   x1, x22, x28
    bl    put_header
    mov   x0, x23
    mov   x1, x19
    mov   x2, x21
    bl    _out_put
    mov   x0, x23
    mov   x1, x27
    mov   x2, x28
    bl    _out_put
    mov   x0, x23
    add   x1, x19, x21
    sub   x2, x22, x21
    bl    _out_put
    mov   x0, x23
    mov   x1, x27
    mov   x2, x28
    bl    _out_put
    mov   x0, x23
    add   x1, x19, x22
    sub   x2, x20, x22
    bl    _out_put
    b     Lx_ok
.p2align 3
Lmarks:
    .byte '*', '*', 2, K_StrongEmphasis, K_EmphasisMark, 0, 0, 0
    .byte '*', 0,   1, K_Emphasis, K_EmphasisMark, 0, 0, 0
    .byte '~', '~', 2, K_Strikethrough, K_StrikethroughMark, 0, 0, 0
    .byte '`', 0,   1, K_InlineCode, K_CodeMark, 0, 0, 0

// ---- h1..h6, quote: ^( *)(#+)( +) on each selected line
// lead_marks(x0 line, x1 line end, w2 mark) -> x3 spaces, x4 marks, x5 spaces after them (0: no match). Kills x6, x7.
.p2align 4
lead_marks:
    mov   x3, #0
    mov   x4, #0
    mov   x5, #0
    mov   x7, x0
1:  cmp   x7, x1
    b.hs  9f
    ldrb  w6, [x7]
    cmp   w6, #' '
    b.ne  2f
    add   x7, x7, #1
    add   x3, x3, #1
    b     1b
2:  cmp   w6, w2
    b.ne  3f
    add   x7, x7, #1
    add   x4, x4, #1
    cmp   x7, x1
    b.hs  9f
    ldrb  w6, [x7]
    b     2b
3:  cbz   x4, 9f
4:  cmp   w6, #' '
    b.ne  9f
    add   x7, x7, #1
    add   x5, x5, #1
    cmp   x7, x1
    b.hs  9f
    ldrb  w6, [x7]
    b     4b
9:  ret

// map_pos(x0 place, x1 edit, x2 removed, x3 inserted, w4 1: stay after an insertion here) -> x0 (ChangeSet.mapPos)
map_pos:
    cmp   x0, x1
    b.lo  9f
    b.hi  1f
    cbnz  x2, 9f                            // at the start of a removed piece
    cmp   w4, #0
    csel  x3, x3, xzr, ne
    add   x0, x0, x3
    ret
1:  add   x5, x1, x2
    cmp   x0, x5
    b.hs  2f
    cmp   w4, #0                            // inside the removed piece
    csel  x3, x3, xzr, ne
    add   x0, x1, x3
    ret
2:  add   x0, x0, x3
    sub   x0, x0, x2
9:  ret

// frame slots shared by fmt_lead and fmt_list (from x29)
.set L_START, 96        // offset of the first selected line
.set L_END,   104       // offset of the end of the last one
.set L_LINES, 112
.set L_KEEP,  120       // nonzero: some line lacks the mark, so marks are added
.set L_BUF,   128
.set L_FROM,  136
.set L_TO,    144
.set L_DELTA, 152
.set L_LEVEL, 160
.set L_MARK,  168
.set L_FIRST, 176       // first shift (list), -2^63 while there is none
.set L_HINT,  184       // first byte of the last matching line (list)
.set L_INDEX, 192
.set L_TEXT,  200       // 24 bytes: a list mark
.set L_FRAME, 224

.macro LFRAME
    stp   x29, x30, [sp, #-L_FRAME]!
    mov   x29, sp
    stp   x27, x28, [sp, #16]
.endm
.macro LRET
    ldp   x27, x28, [sp, #16]
    ldp   x29, x30, [sp], #L_FRAME
    ret
.endm

// sel_lines(): L_START and L_END from the selection
sel_lines:
    stp   x29, x30, [sp, #-16]!
    add   x0, x19, x21
    mov   x1, x19
    bl    line_start
    sub   x0, x0, x19
    str   x0, [x29, #L_START]
    add   x0, x19, x22
    add   x1, x19, x20
    bl    line_end
    sub   x0, x0, x19
    str   x0, [x29, #L_END]
    ldp   x29, x30, [sp], #16
    ret

// region_alloc(): L_BUF with 24 spare bytes for each line; returns it in x0
region_alloc:
    stp   x29, x30, [sp, #-16]!
    ldp   x2, x3, [x29, #L_START]
    ldr   x4, [x29, #L_LINES]
    sub   x1, x3, x2
    add   x4, x4, x4, lsl #1
    add   x1, x1, x4, lsl #3
    add   x1, x1, #64
    mov   x0, x26
    bl    _ar_alloc
    str   x0, [x29, #L_BUF]
    ldp   x29, x30, [sp], #16
    ret

// put_text(x1 from, x2 length): copies to x27 and moves x27
put_text:
    mov   x0, x27
    add   x27, x27, x2
    b     _memcpy                           // lint: ok callee-saved (x27 is the shared write pointer)

//   x27 write pointer  x28 line  [L_*] frame
.p2align 4
fmt_lead:
    LFRAME
    bl    sel_lines
    sub   x3, x24, #(F_H1 - 1)              // level
    mov   w2, #'#'
    cmp   x24, #F_QUOTE
    csinc x3, x3, xzr, ne                   // quote: '>' once
    mov   w4, #'>'
    csel  w2, w2, w4, ne
    stp   x3, x2, [x29, #L_LEVEL]
    str   xzr, [x29, #L_KEEP]
    str   xzr, [x29, #L_LINES]
    str   xzr, [x29, #L_DELTA]
    ldr   x28, [x29, #L_START]
    add   x28, x19, x28
1:  mov   x0, x28                           // pass 1: does each line have exactly this mark?
    add   x1, x19, x20
    bl    line_end
    mov   x1, x0
    mov   x0, x28
    ldr   x2, [x29, #L_MARK]
    bl    lead_marks
    ldr   x2, [x29, #L_LEVEL]
    cmp   x5, #0
    ccmp  x4, x2, #0, ne
    b.eq  2f
    str   x1, [x29, #L_KEEP]
2:  ldr   x2, [x29, #L_LINES]
    add   x2, x2, #1
    str   x2, [x29, #L_LINES]
    add   x28, x1, #1
    ldr   x2, [x29, #L_END]
    add   x2, x2, x19
    cmp   x1, x2
    b.lo  1b
    bl    region_alloc
    mov   x27, x0
    ldr   x28, [x29, #L_START]
    add   x28, x19, x28
3:  mov   x0, x28                           // pass 2: one edit per line = place x1, removed x2, inserted x3
    add   x1, x19, x20
    bl    line_end
    mov   x1, x0
    mov   x0, x28
    ldr   x2, [x29, #L_MARK]
    bl    lead_marks
    str   x1, [x29, #L_INDEX]               // line end
    ldr   x6, [x29, #L_LEVEL]
    ldr   x7, [x29, #L_KEEP]
    ldr   x8, [x29, #L_LINES]
    mov   x9, #0                            // 1: a space follows the inserted marks
    cbz   x5, 5f
    add   x10, x28, x3                      // the marks
    cmp   x4, x6
    b.ne  4f
    cmp   x7, #0
    add   x2, x4, x5
    csel  x2, x2, xzr, eq                   // all lines have it: remove marks and spaces; else leave the line
    mov   x3, #0
    b     7f
4:  mov   x2, x4                            // another level: replace the marks
    mov   x3, x6
    b     7f
5:  mov   x10, x28                          // no mark: put it in front, but not on an empty line among others
    mov   x2, #0
    mov   x3, #0
    cmp   x1, x28
    ccmp  x8, #1, #4, eq
    b.eq  6f
    b     7f
6:  add   x3, x6, #1
    mov   x9, #1
7:  stp   x2, x3, [sp, #-32]!
    stp   x9, x10, [sp, #16]
    sub   x12, x28, x19                     // selection ends
    ldr   x13, [x29, #L_START]
    cmp   x12, x13
    b.ne  71f
    cmp   x21, x22
    cset  w4, ne                            // a caret stays before an insertion, a range start moves after it
    mov   x0, x21
    sub   x1, x10, x19
    bl    map_pos
    str   x0, [x29, #L_FROM]
71: ldr   x12, [x29, #L_INDEX]
    sub   x12, x12, x19
    ldr   x13, [x29, #L_END]
    cmp   x12, x13
    b.ne  72f
    ldp   x2, x3, [sp]
    ldr   x10, [sp, #24]
    mov   x0, x22
    sub   x1, x10, x19
    mov   w4, #0
    bl    map_pos
    ldr   x1, [x29, #L_DELTA]
    add   x0, x0, x1
    str   x0, [x29, #L_TO]
72: ldp   x2, x3, [sp]
    ldr   x10, [sp, #24]
    ldr   x1, [x29, #L_DELTA]
    add   x1, x1, x3
    sub   x1, x1, x2
    str   x1, [x29, #L_DELTA]
    mov   x1, x28
    sub   x2, x10, x28
    bl    put_text
    ldp   x2, x3, [sp]
    ldp   x9, x10, [sp, #16]
    add   sp, sp, #32
    sub   x3, x3, x9                        // marks
    ldr   x4, [x29, #L_MARK]
73: cbz   x3, 74f
    strb  w4, [x27], #1
    sub   x3, x3, #1
    b     73b
74: mov   w4, #' '
    strb  w4, [x27]
    add   x27, x27, x9
    add   x1, x10, x2
    ldr   x28, [x29, #L_INDEX]
    sub   x2, x28, x1
    bl    put_text
    ldr   x2, [x29, #L_END]
    add   x2, x2, x19
    cmp   x28, x2
    b.hs  8f
    mov   w4, #10
    strb  w4, [x27], #1
    add   x28, x28, #1
    b     3b
8:  ldp   x0, x1, [x29, #L_FROM]
    ldp   x2, x5, [x29, #L_START]
    cmp   x2, x5
    b.ne  9f
    ldr   x6, [x29, #L_LEVEL]               // one empty line: the caret goes behind the new mark
    add   x0, x5, x6
    add   x0, x0, #1
    mov   x1, x0
9:  ldr   x3, [x29, #L_BUF]
    sub   x4, x27, x3
    bl    fmt_write
    LRET

// ---- bullet, number, todo
.macro BULLETCHAR c, t                      // eq: \c is '*', '+' or '-' (42, 43, 45)
    sub   \t, \c, #'*'
    cmp   \t, #0
    ccmp  \t, #1, #4, ne
    ccmp  \t, #3, #4, ne
.endm

// list_match(x0 line, x1 line end, x2 number for this line) -> x0 length of the list mark, 0 if none. Kills x1-x9, x12-x15.
//   bullet ^([ \t]*[-*+] )(?! *\[[ xX]\]) *     number ^([ \t]*N\. )     todo ^([ \t]*[-*+] +\[[ xX]\] +)
.p2align 4
list_match:
    mov   x8, x0
1:  cmp   x0, x1
    b.hs  8f
    ldrb  w9, [x0], #1
    cmp   w9, #' '
    ccmp  w9, #9, #4, ne
    b.eq  1b
    cmp   x24, #F_NUMBER
    b.eq  5f
    BULLETCHAR w9, w3
    b.ne  8f
    mov   x12, x0                           // spaces after the mark
2:  cmp   x0, x1
    b.hs  3f
    ldrb  w9, [x0]
    cmp   w9, #' '
    b.ne  3f
    add   x0, x0, #1
    b     2b
3:  cmp   x0, x12
    b.eq  8f
    sub   x13, x1, x0                       // a box?
    mov   w14, #0
    cmp   x13, #3
    b.lo  4f
    ldrb  w9, [x0]
    ldrb  w3, [x0, #1]
    ldrb  w4, [x0, #2]
    orr   w5, w3, #0x20
    sub   w5, w5, #'x'
    sub   w9, w9, #'['
    sub   w4, w4, #']'
    cmp   w3, #' '
    ccmp  w5, #0, #4, ne
    ccmp  w9, #0, #0, eq
    ccmp  w4, #0, #0, eq
    cset  w14, eq
4:  cmp   x24, #F_BULLET
    b.ne  6f
    cbnz  w14, 8f                           // a todo is no bullet
    sub   x0, x0, x8
    ret
6:  cbz   w14, 8f
    add   x0, x0, #3
    mov   x12, x0                           // one or more spaces after the box
7:  cmp   x0, x1
    b.hs  71f
    ldrb  w9, [x0]
    cmp   w9, #' '
    b.ne  71f
    add   x0, x0, #1
    b     7b
71: cmp   x0, x12
    b.eq  8f
    sub   x0, x0, x8
    ret
5:  sub   x12, x0, #1                       // the number: read digits, no leading zero, then ". "
    mov   x13, #0
    mov   w15, #10
    cmp   w9, #'0'
    b.eq  8f
51: sub   w9, w9, #'0'
    cmp   w9, #9
    b.hi  52f
    madd  x13, x13, x15, x9
    cmp   x13, x2
    b.hi  8f                                // above the number wanted: no match, and no overflow
    cmp   x0, x1
    b.hs  8f
    ldrb  w9, [x0], #1
    b     51b
52: cmn   w9, #2                            // '.' - '0'
    ccmp  x13, x2, #0, eq
    ccmp  x0, x1, #2, eq
    b.hs  8f
    ldrb  w9, [x0], #1
    cmp   w9, #' '
    b.ne  8f
    sub   x0, x0, x8
    ret
8:  mov   x0, #0
    ret

// drop_len(x0 line, x1 line end) -> x0 bytes that removeListMarkers takes off. Kills x2-x6.
//   ^([-*+] +\[[ xX]\] )|^([-*+] )|^(\d+\. )
.p2align 4
drop_len:
    mov   x2, x0
    cmp   x0, x1
    b.hs  8f
    ldrb  w3, [x0], #1
    BULLETCHAR w3, w4
    b.ne  4f
    mov   x4, x0
1:  cmp   x0, x1
    b.hs  2f
    ldrb  w3, [x0]
    cmp   w3, #' '
    b.ne  2f
    add   x0, x0, #1
    b     1b
2:  cmp   x0, x4
    b.eq  8f
    sub   x4, x1, x0
    cmp   x4, #4
    b.lo  3f
    ldr   w4, [x0]                          // "[ ] " or "[x] "
    ubfx  w5, w4, #8, #8
    orr   w6, w5, #0x20
    sub   w6, w6, #'x'
    cmp   w5, #' '
    ccmp  w6, #0, #4, ne
    b.ne  3f
    and   w4, w4, #0xffff00ff
    mov   w5, #0x005b                       // '[', 0, ']', ' '
    movk  w5, #0x205d, lsl #16
    cmp   w4, w5
    b.ne  3f
    add   x0, x0, #4
    sub   x0, x0, x2
    ret
3:  mov   x0, #2
    ret
4:  sub   w3, w3, #'0'
    cmp   w3, #9
    b.hi  8f
5:  cmp   x0, x1
    b.hs  8f
    ldrb  w3, [x0], #1
    sub   w4, w3, #'0'
    cmp   w4, #9
    b.ls  5b
    cmp   w3, #'.'
    ccmp  x0, x1, #2, eq
    b.hs  8f
    ldrb  w3, [x0], #1
    cmp   w3, #' '
    b.ne  8f
    sub   x0, x0, x2
    ret
8:  mov   x0, #0
    ret

// open_box(x0 line, x1 line end) -> x0 address of the space in the first "[-*+] +\[ \]", 0 if none. Kills x2-x4.
.p2align 4
open_box:
1:  cmp   x0, x1
    b.hs  8f
    ldrb  w2, [x0], #1
2:  BULLETCHAR w2, w3
    b.ne  1b
    mov   x3, x0
3:  cmp   x0, x1
    b.hs  8f
    ldrb  w2, [x0], #1
    cmp   w2, #' '
    b.eq  3b
    sub   x4, x0, x3
    cmp   x4, #2                            // at least one space before this byte
    b.lo  2b
    cmp   w2, #'['
    b.ne  2b
    sub   x4, x1, x0
    cmp   x4, #2
    b.lo  8f
    ldrh  w2, [x0]
    mov   w3, #0x5d20                       // " ]"
    cmp   w2, w3
    b.ne  1b
    ret
8:  mov   x0, #0
    ret

//   x27 write pointer  x28 line
.p2align 4
fmt_list:
    LFRAME
    bl    sel_lines
    mov   x0, #0x8000000000000000
    str   x0, [x29, #L_FIRST]
    str   xzr, [x29, #L_KEEP]
    str   xzr, [x29, #L_LINES]
    str   xzr, [x29, #L_DELTA]
    mov   x0, #'-'
    str   x0, [x29, #L_HINT]
    mov   x0, #1
    str   x0, [x29, #L_INDEX]               // number of the next line that is not empty
    ldr   x28, [x29, #L_START]
    add   x28, x19, x28
1:  mov   x0, x28                           // pass 1: does each line that is not empty have the mark?
    add   x1, x19, x20
    bl    line_end
    mov   x27, x0
    mov   x1, x0
    mov   x0, x28
    ldr   x2, [x29, #L_INDEX]
    bl    list_match
    cbz   x0, 2f
    ldrb  w1, [x28]
    str   x1, [x29, #L_HINT]                // the first byte of the match, a space if the line is indented
    b     3f
2:  cmp   x27, x28
    b.eq  4f
    str   x27, [x29, #L_KEEP]
3:  ldr   x2, [x29, #L_INDEX]
    add   x2, x2, #1
    str   x2, [x29, #L_INDEX]
4:  ldr   x2, [x29, #L_LINES]
    add   x2, x2, #1
    str   x2, [x29, #L_LINES]
    add   x28, x27, #1
    ldr   x2, [x29, #L_END]
    add   x2, x2, x19
    cmp   x27, x2
    b.lo  1b
    ldp   x2, x3, [x29, #L_START]
    cmp   x2, x3
    b.ne  41f
    str   x28, [x29, #L_KEEP]               // one empty line gets a mark
41: bl    region_alloc
    mov   x27, x0
    mov   x0, #1
    str   x0, [x29, #L_INDEX]
    ldr   x28, [x29, #L_START]
    add   x28, x19, x28
Li_line:                                    // pass 2
    mov   x0, x28
    add   x1, x19, x20
    bl    line_end
    str   x0, [x29, #L_LEVEL]               // line end
    mov   x1, x0
    mov   x0, x28
    ldr   x2, [x29, #L_INDEX]
    bl    list_match
    cbz   x0, Li_add
    ldr   x1, [x29, #L_KEEP]
    cbnz  x1, Li_copy
    str   x0, [x29, #L_MARK]
    cmp   x24, #F_TODO
    b.ne  5f
    mov   x0, x28
    ldr   x1, [x29, #L_LEVEL]
    bl    open_box
    cbz   x0, 5f
    sub   x3, x0, x28                       // tick the box
    str   x3, [x29, #L_MARK]
    mov   x4, #0
    bl    list_shift
    mov   x1, x28
    ldr   x2, [x29, #L_LEVEL]
    sub   x2, x2, x28
    str   x27, [x29, #L_FROM]
    bl    put_text
    ldp   x1, x3, [x29, #L_LEVEL]
    ldr   x1, [x29, #L_FROM]
    mov   w2, #'x'
    strb  w2, [x1, x3]
    b     Li_next
5:  ldr   x3, [x29, #L_MARK]                // take the mark off
    neg   x4, x3
    bl    list_shift
    ldr   x3, [x29, #L_MARK]
    add   x1, x28, x3
    ldr   x2, [x29, #L_LEVEL]
    sub   x2, x2, x1
    bl    put_text
    b     Li_next
Li_copy:
    mov   x1, x28
    ldr   x2, [x29, #L_LEVEL]
    sub   x2, x2, x28
    bl    put_text
    b     Li_next
Li_add:
    ldr   x1, [x29, #L_LEVEL]
    cmp   x1, x28
    b.ne  6f
    ldr   x2, [x29, #L_LINES]
    cmp   x2, #1
    b.ne  Li_empty
6:  str   x27, [x29, #L_FROM]
    cmp   x24, #F_NUMBER
    b.eq  7f
    ldr   x2, [x29, #L_HINT]
    strb  w2, [x27], #1
    cmp   x24, #F_BULLET
    b.eq  8f
    mov   w2, #'-'                          // "- [ ]"
    strb  w2, [x27, #-1]
    mov   w2, #0x5b20
    movk  w2, #0x5d20, lsl #16
    str   w2, [x27], #4
    b     8f
7:  mov   x0, x27
    ldr   x1, [x29, #L_INDEX]
    bl    putdec
    mov   w2, #'.'
    strb  w2, [x0], #1
    mov   x27, x0
8:  mov   w2, #' '
    strb  w2, [x27], #1
    mov   x0, x28
    ldr   x1, [x29, #L_LEVEL]
    bl    drop_len
    str   x0, [x29, #L_MARK]
    ldr   x4, [x29, #L_FROM]
    sub   x4, x27, x4
    sub   x4, x4, x0
    bl    list_shift
    ldr   x0, [x29, #L_MARK]
    add   x1, x28, x0
    ldr   x2, [x29, #L_LEVEL]
    sub   x2, x2, x1
    bl    put_text
Li_next:
    ldr   x2, [x29, #L_INDEX]
    add   x2, x2, #1
    str   x2, [x29, #L_INDEX]
Li_empty:
    ldr   x28, [x29, #L_LEVEL]
    ldr   x2, [x29, #L_END]
    add   x2, x2, x19
    cmp   x28, x2
    b.hs  9f
    mov   w4, #10
    strb  w4, [x27], #1
    add   x28, x28, #1
    b     Li_line
9:  ldr   x6, [x29, #L_FIRST]
    mov   x7, #0x8000000000000000
    ldp   x2, x5, [x29, #L_START]
    ldr   x8, [x29, #L_DELTA]
    cmp   x6, x7
    b.eq  Li_same                           // only empty lines: MarkEdit throws
    ldr   x9, [x29, #L_LINES]
    cmp   x9, #1
    b.eq  10f
    mov   x0, x2                            // several lines: all of them are selected
    add   x1, x5, x8
    b     12f
10: adds  x0, x21, x6                       // one line: the selection moves with the text
    csel  x0, x0, xzr, pl
    cmp   x0, x2
    csel  x0, x0, x2, hi
    str   x0, [x29, #L_FROM]
    sub   x1, x22, x2
    adds  x1, x1, x8
    b.mi  11f
    add   x1, x1, x2
    b     12f
11: neg   x1, x1                            // head falls into the text before the line
    mov   x0, x2
    bl    utf16_back
    mov   x1, x0
    ldr   x0, [x29, #L_FROM]
    ldp   x2, x5, [x29, #L_START]
12: ldr   x3, [x29, #L_BUF]
    sub   x4, x27, x3
    bl    fmt_write
    LRET
Li_same:
    mov   x0, x21
    mov   x1, x22
    mov   x2, x20
    mov   x3, x19
    mov   x4, #0
    mov   x5, x20
    bl    fmt_write
    LRET

// list_shift(x4 shift of this line): add it up, remember the first. Kills x5, x6.
list_shift:
    ldr   x5, [x29, #L_DELTA]
    add   x5, x5, x4
    str   x5, [x29, #L_DELTA]
    ldr   x5, [x29, #L_FIRST]
    mov   x6, #0x8000000000000000
    cmp   x5, x6
    csel  x5, x4, x5, eq
    str   x5, [x29, #L_FIRST]
    ret

.section __TEXT,__const
.p2align 5
token_rows:                                 // 32 bytes each: tab, name, LF, zeros, length
    .ascii "\tDocument\n\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\012"
    .ascii "\tCodeBlock\n\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\013"
    .ascii "\tFencedCode\n\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\014"
    .ascii "\tBlockquote\n\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\014"
    .ascii "\tHorizontalRule\n\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\020"
    .ascii "\tBulletList\n\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\014"
    .ascii "\tOrderedList\n\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\015"
    .ascii "\tListItem\n\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\012"
    .ascii "\tATXHeading1\n\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\015"
    .ascii "\tATXHeading2\n\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\015"
    .ascii "\tATXHeading3\n\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\015"
    .ascii "\tATXHeading4\n\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\015"
    .ascii "\tATXHeading5\n\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\015"
    .ascii "\tATXHeading6\n\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\015"
    .ascii "\tSetextHeading1\n\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\020"
    .ascii "\tSetextHeading2\n\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\020"
    .ascii "\tHTMLBlock\n\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\013"
    .ascii "\tLinkReference\n\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\017"
    .ascii "\tParagraph\n\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\013"
    .ascii "\tCommentBlock\n\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\016"
    .ascii "\tProcessingInstructionBlock\n\0\0\0\034"
    .ascii "\tEscape\n\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\010"
    .ascii "\tEntity\n\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\010"
    .ascii "\tHardBreak\n\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\013"
    .ascii "\tEmphasis\n\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\012"
    .ascii "\tStrongEmphasis\n\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\020"
    .ascii "\tLink\n\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\006"
    .ascii "\tImage\n\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\007"
    .ascii "\tInlineCode\n\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\014"
    .ascii "\tHTMLTag\n\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\011"
    .ascii "\tComment\n\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\011"
    .ascii "\tProcessingInstruction\n\0\0\0\0\0\0\0\0\027"
    .ascii "\tAutolink\n\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\012"
    .ascii "\tHeaderMark\n\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\014"
    .ascii "\tQuoteMark\n\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\013"
    .ascii "\tListMark\n\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\012"
    .ascii "\tLinkMark\n\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\012"
    .ascii "\tEmphasisMark\n\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\016"
    .ascii "\tCodeMark\n\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\012"
    .ascii "\tCodeText\n\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\012"
    .ascii "\tCodeInfo\n\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\012"
    .ascii "\tLinkTitle\n\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\013"
    .ascii "\tLinkLabel\n\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\013"
    .ascii "\tURL\n\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\005"
    .ascii "\tTable\n\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\007"
    .ascii "\tTableHeader\n\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\015"
    .ascii "\tTableRow\n\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\012"
    .ascii "\tTableCell\n\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\013"
    .ascii "\tTableDelimiter\n\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\020"
    .ascii "\tTask\n\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\006"
    .ascii "\tTaskMarker\n\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\014"
    .ascii "\tStrikethrough\n\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\017"
    .ascii "\tStrikethroughMark\n\0\0\0\0\0\0\0\0\0\0\0\0\023"
    .ascii "\tSubscript\n\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\013"
    .ascii "\tSubscriptMark\n\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\017"
    .ascii "\tSuperscript\n\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\015"
    .ascii "\tSuperscriptMark\n\0\0\0\0\0\0\0\0\0\0\0\0\0\0\021"
    .ascii "\tEmoji\n\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\007"
.subsections_via_symbols
Leol_names:
    .ascii "none\n\0\0\005", "crlf\n\0\0\005", "cr\n\0\0\0\0\003", "lf\n\0\0\0\0\003"
