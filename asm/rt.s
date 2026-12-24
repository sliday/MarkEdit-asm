// rt.s: arena, fatal errors, output buffer, UTF-8 check, line-ending normalisation. Owner: main.
//   _ar_init(x0 arena, x1 reserve)            map address space; pages cost memory only when touched
//   _ar_alloc(x0 arena, x1 bytes) -> x0 ptr   16-byte aligned, NOT cleared after a reset
//   _ar_reset(x0 arena)                       cur = base
//   _ar_oom(), _die(x0 cstr)                  one line on stderr, exit 2, no return
//   _out_put(x0 out, x1 src, x2 len)          append bytes, any length
//   _out_dec(x0 out, x1 u64)                  append decimal
//   _utf8_ok(x0 ptr, x1 len) -> w0            never reads outside ptr..ptr+len beyond its page
//   _has_cr(x0 ptr, x1 len) -> w0 1/0         reads only ptr..ptr+len
//   _normalize(x0 src, x1 len, x2 dst) -> x0  each CRLF or CR -> LF. Reads only src..src+len; writes dst..dst+len+64
//   _to_cr(x0 src, x1 len, x2 dst) -> x0      the same, each CRLF or LF -> CR
.include "defs.inc"
.section __TEXT,__text,regular,pure_instructions

.globl _ar_init, _ar_alloc, _ar_reset, _ar_oom, _die, _out_put, _out_dec, _utf8_ok, _normalize, _to_cr, _has_cr

.p2align 4
_ar_init:
    stp   x29, x30, [sp, #-32]!
    mov   x29, sp
    stp   x19, x20, [sp, #16]
    mov   x19, x0
    mov   w20, #0x3fff
    add   x20, x1, x20
    and   x20, x20, #~0x3fff                // whole 16 KB pages
    mov   x0, #0
    mov   x1, x20
    mov   w2, #3                            // read | write
    mov   w3, #0x1042                       // private | anon | noreserve
    mov   w4, #-1
    mov   x5, #0
    bl    _mmap
    cmn   x0, #1
    b.eq  Lar_full
    add   x1, x0, x20
    stp   x0, x0, [x19]
    str   x1, [x19, #A_LIMIT]
    ldp   x19, x20, [sp, #16]
    ldp   x29, x30, [sp], #32
    ret

.p2align 4
_ar_alloc:
    ldp   x2, x3, [x0, #A_CUR]
    add   x2, x2, #15
    and   x2, x2, #~15
    subs  x4, x3, x2                        // free bytes after alignment
    b.lo  Lar_full
    cmp   x4, x1
    b.lo  Lar_full
    add   x3, x2, x1
    str   x3, [x0, #A_CUR]
    mov   x0, x2
    ret

_ar_reset:
    ldr   x1, [x0]
    str   x1, [x0, #A_CUR]
    ret

_ar_oom:
Lar_full:
    adr   x0, Lmsg_oom
_die:                                       // "medit: MSG\n" in one write, then exit 2
    stp   x29, x30, [sp, #-16]!
    mov   x29, sp
    sub   sp, sp, #256
    adr   x1, Lmsg_pre
    ldr   x2, [x1]
    str   x2, [sp]
    add   x3, sp, #7
    add   x4, sp, #250
1:  ldrb  w2, [x0], #1
    cbz   w2, 2f
    strb  w2, [x3], #1
    cmp   x3, x4
    b.lo  1b
2:  mov   w2, #10
    strb  w2, [x3], #1
    mov   w0, #2
    mov   x1, sp
    sub   x2, x3, x1
    bl    _write
    mov   w0, #2
    bl    __exit
    brk   #1
Lmsg_pre: .asciz "medit: "
Lmsg_oom: .asciz "out of memory"

// append bytes; memcpy does the copy
.p2align 4
_out_put:
    ROOM  x0, x2, x3, x4
    add   x4, x3, x2
    str   x4, [x0, #A_CUR]
    mov   x0, x3
    b     _memcpy

// append a u64 in decimal, written from the last digit down
.p2align 4
_out_dec:
    ROOM  x0, #32, x3, x4
    sub   sp, sp, #32
    add   x5, sp, #32
    mov   x6, #0xcccccccccccccccc
    movk  x6, #0xcccd
1:  umulh x7, x1, x6
    lsr   x7, x7, #3                        // q = n / 10
    add   x8, x7, x7, lsl #2
    sub   x8, x1, x8, lsl #1                // n - 10 q
    add   w8, w8, #'0'
    strb  w8, [x5, #-1]!
    mov   x1, x7
    cbnz  x7, 1b
    add   x6, sp, #32
    sub   x6, x6, x5                        // digits, 1..20
2:  ldrb  w8, [x5], #1
    strb  w8, [x3], #1
    subs  x6, x6, #1
    b.ne  2b
    str   x3, [x0, #A_CUR]
    add   sp, sp, #32
    ret

// ---------------------------------------------------------------- UTF-8
// Keiser and Lemire: three nibble tables whose AND names the error of each byte pair. ASCII runs take the short loop.
//   x0 s   x1 bytes left   x8 last 16 bytes of the input (n >= 16)   x9 tables
//   v16-v18 tables  v19 0x0f  v20 0x60  v21 0x70  v22 0x7f  v23 errors so far  v24 the 16 bytes before
.macro CHECK in, prv
    ext   v4.16b, \prv\().16b, \in\().16b, #15      // byte before
    ext   v7.16b, \prv\().16b, \in\().16b, #14      // two before
    ext   v25.16b, \prv\().16b, \in\().16b, #13     // three before
    ushr  v5.16b, v4.16b, #4
    and   v4.16b, v4.16b, v19.16b
    ushr  v6.16b, \in\().16b, #4
    tbl   v5.16b, {v16.16b}, v5.16b
    tbl   v4.16b, {v17.16b}, v4.16b
    tbl   v6.16b, {v18.16b}, v6.16b
    uqsub v7.16b, v7.16b, v20.16b                   // bit 7: a 3 or 4 byte lead sits two before
    uqsub v25.16b, v25.16b, v21.16b                 // bit 7: a 4 byte lead sits three before
    and   v5.16b, v5.16b, v4.16b
    orr   v7.16b, v7.16b, v25.16b
    and   v5.16b, v5.16b, v6.16b
    bcax  v5.16b, v5.16b, v7.16b, v22.16b           // must-continue == does-continue
    orr   v23.16b, v23.16b, v5.16b
.endm
.p2align 6
_utf8_ok:
    adr   x9, Lu8tab
    ldp   q16, q17, [x9]
    ldp   q18, q26, [x9, #32]                       // q26 = 0..15
    movi  v19.16b, #0x0f
    movi  v20.16b, #0x60
    movi  v21.16b, #0x70
    movi  v22.16b, #0x7f
    movi  v23.2d, #0
    movi  v24.2d, #0
    subs  x1, x1, #16
    b.lo  Lu_short
    add   x8, x0, x1                                // s + n - 16
    subs  x1, x1, #48
    b.lo  Lu_16s
Lu_ascii:                                           // the block before was ASCII, or there was none
    ldp   q0, q1, [x0], #64
    ldp   q2, q3, [x0, #-32]
    orr   v4.16b, v0.16b, v1.16b
    orr   v5.16b, v2.16b, v3.16b
    orr   v4.16b, v4.16b, v5.16b
    umaxv b4, v4.16b
    fmov  w10, s4
    tbnz  w10, #7, Lu_full
    subs  x1, x1, #64
    b.hs  Lu_ascii
    movi  v24.2d, #0
    b     Lu_16s
Lu_full:
    CHECK v0, v24
    CHECK v1, v0
    CHECK v2, v1
    CHECK v3, v2
    mov   v24.16b, v3.16b
    subs  x1, x1, #64
    b.lo  Lu_16s
    ldp   q0, q1, [x0], #64
    ldp   q2, q3, [x0, #-32]
    orr   v4.16b, v0.16b, v1.16b
    orr   v5.16b, v2.16b, v3.16b
    orr   v4.16b, v4.16b, v5.16b
    umaxv b4, v4.16b
    fmov  w10, s4
    tbnz  w10, #7, Lu_full
    CHECK v0, v24                                   // a cut sequence shows in the first 16
    movi  v24.2d, #0
    subs  x1, x1, #64
    b.hs  Lu_ascii
Lu_16s:                                             // x1 = left - 64
    adds  x1, x1, #48
    b.mi  Lu_last
1:  ldr   q0, [x0], #16
    CHECK v0, v24
    mov   v24.16b, v0.16b
    subs  x1, x1, #16
    b.pl  1b
Lu_last:                                            // x1 = left - 16: slide the last 16 bytes down, zeros above
    ldr   q0, [x8]
    add   x9, x9, #48
    sub   x9, x9, x1
    ldr   q1, [x9]
    tbl   v0.16b, {v0.16b}, v1.16b
Lu_finish:                                          // a zero at the end turns a cut sequence into an error
    CHECK v0, v24
    umaxv b0, v23.16b
    fmov  w0, s0
    cmp   w0, #0
    cset  w0, eq
    ret
Lu_short:                                           // n = 0..15, x1 = n - 16
    add   w11, w1, #16
    cbz   w11, Lu_empty
    and   x10, x0, #0xfff
    cmp   x10, #0xff0
    b.hi  1f
    ldr   q0, [x0]                                  // stays in the page
    dup   v1.16b, w11
    cmhi  v1.16b, v1.16b, v26.16b
    and   v0.16b, v0.16b, v1.16b
    b     Lu_finish
1:  add   x8, x0, x1
    b     Lu_last
Lu_empty:
    mov   w0, #1
    ret
.p2align 4
Lu8tab:
    .byte 0x02,0x02,0x02,0x02,0x02,0x02,0x02,0x02,0x80,0x80,0x80,0x80,0x21,0x01,0x15,0x49
    .byte 0xe7,0xa3,0x83,0x83,0x8b,0xcb,0xcb,0xcb,0xcb,0xcb,0xcb,0xcb,0xcb,0xdb,0xcb,0xcb
    .byte 0x01,0x01,0x01,0x01,0x01,0x01,0x01,0x01,0xe6,0xae,0xba,0xba,0x01,0x01,0x01,0x01
    .byte 0,1,2,3,4,5,6,7,8,9,10,11,12,13,14,15
    .byte 255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255

// ---------------------------------------------------------------- any CR?
.p2align 6
_has_cr:
    movi  v16.16b, #13
    subs  x1, x1, #64
    b.lo  2f
1:  ldp   q0, q1, [x0], #64
    ldp   q2, q3, [x0, #-32]
    cmeq  v0.16b, v0.16b, v16.16b
    cmeq  v1.16b, v1.16b, v16.16b
    cmeq  v2.16b, v2.16b, v16.16b
    cmeq  v3.16b, v3.16b, v16.16b
    orr   v0.16b, v0.16b, v1.16b
    orr   v2.16b, v2.16b, v3.16b
    orr   v0.16b, v0.16b, v2.16b
    umaxv b0, v0.16b
    fmov  w2, s0
    cbnz  w2, 4f
    subs  x1, x1, #64
    b.hs  1b
2:  adds  x1, x1, #64
    b.eq  5f
3:  ldrb  w2, [x0], #1                      // 1..63 bytes left
    cmp   w2, #13
    b.eq  4f
    subs  x1, x1, #1
    b.ne  3b
5:  mov   w0, #0
    ret
4:  mov   w0, #1
    ret

// ---------------------------------------------------------------- normalise
// Each line end becomes one byte (LF for _normalize, CR for _to_cr); each LF right after a CR is dropped.
// 64 bytes with no CR (and none in the 16 before): copy. Else each 8 bytes: drop mask -> index row -> tbl -> store.
//   x0 src  x1 left  x2 dst  x3 dst start  x4 pack table  v16 CR  v17 LF  v18 bit weights  v19 CR mask of the 16 before
.macro PACK in, cr                          // v19 = CR mask of the block before -> of this one
    cmeq  v4.16b, \in\().16b, v16.16b       // CR
    cmeq  v5.16b, \in\().16b, v17.16b       // LF
    ext   v6.16b, v19.16b, v4.16b, #15      // CR one byte before
    mov   v19.16b, v4.16b
  .if \cr
    mov   v4.16b, v5.16b
    bsl   v4.16b, v16.16b, \in\().16b       // LF -> CR
  .else
    bsl   v4.16b, v17.16b, \in\().16b       // CR -> LF
  .endif
    and   v5.16b, v5.16b, v6.16b            // drop
    and   v5.16b, v5.16b, v18.16b
    addp  v5.16b, v5.16b, v5.16b
    addp  v5.16b, v5.16b, v5.16b
    addp  v5.16b, v5.16b, v5.16b            // h0 = 16 drop bits
    fmov  w5, s5
    and   w6, w5, #0xff
    ubfx  w7, w5, #8, #8
    ldr   d6, [x4, w6, uxtw #3]
    ldr   d7, [x4, w7, uxtw #3]
    cnt   v20.8b, v5.8b
    ext   v5.16b, v4.16b, v4.16b, #8
    tbl   v6.8b, {v4.16b}, v6.8b
    tbl   v7.8b, {v5.16b}, v7.8b
    umov  w6, v20.b[0]
    umov  w7, v20.b[1]
    str   d6, [x2], #8
    sub   x2, x2, x6
    str   d7, [x2], #8
    sub   x2, x2, x7
.endm
.macro CONVERT cr
    mov   x3, x2
    movi  v16.16b, #13
    movi  v17.16b, #10
    movi  v19.2d, #0
    subs  x1, x1, #64
    b.lo  4f
    LA    x4, _rt_pack8
    LA    x5, _rt_bits
    ldr   q18, [x5]
1:  ldp   q0, q1, [x0], #64
    ldp   q2, q3, [x0, #-32]
    cmeq  v20.16b, v0.16b, v16.16b
    cmeq  v21.16b, v1.16b, v16.16b
    cmeq  v22.16b, v2.16b, v16.16b
    cmeq  v23.16b, v3.16b, v16.16b
    orr   v20.16b, v20.16b, v21.16b
    orr   v22.16b, v22.16b, v23.16b
    orr   v20.16b, v20.16b, v19.16b
    orr   v20.16b, v20.16b, v22.16b
    umaxv b20, v20.16b
    fmov  w5, s20
    cbnz  w5, 2f
  .if \cr
    cmeq  v4.16b, v0.16b, v17.16b
    cmeq  v5.16b, v1.16b, v17.16b
    cmeq  v6.16b, v2.16b, v17.16b
    cmeq  v7.16b, v3.16b, v17.16b
    bit   v0.16b, v16.16b, v4.16b
    bit   v1.16b, v16.16b, v5.16b
    bit   v2.16b, v16.16b, v6.16b
    bit   v3.16b, v16.16b, v7.16b
  .endif
    stp   q0, q1, [x2], #64
    stp   q2, q3, [x2, #-32]
    mov   v19.16b, v23.16b
    subs  x1, x1, #64
    b.hs  1b
    b     4f
2:  PACK  v0, \cr
    PACK  v1, \cr
    PACK  v2, \cr
    PACK  v3, \cr
    subs  x1, x1, #64
    b.hs  1b
4:  adds  x1, x1, #64                       // 0..63 bytes left: one byte per step
    umov  w5, v19.b[15]                     // 0xff: the byte before was a CR
    b.eq  6f
    mov   w8, #(10 + 3 * \cr)               // the line end to write
5:  ldrb  w6, [x0], #1
    cmp   w6, #13
    csetm w7, eq
    csel  w9, w8, w6, eq
    cmp   w6, #10
    csel  w9, w8, w9, eq
    ccmp  w5, #0, #4, eq                    // ne: LF after CR
    strb  w9, [x2]
    cinc  x2, x2, eq
    mov   w5, w7
    subs  x1, x1, #1
    b.ne  5b
6:  movi  v0.2d, #0
    stp   q0, q0, [x2]
    stp   q0, q0, [x2, #32]
    sub   x0, x2, x3
    ret
.endm
.p2align 6
_normalize:
    CONVERT 0
.p2align 6
_to_cr:
    CONVERT 1

.section __TEXT,__const
.globl _rt_pack8, _rt_bits
.p2align 4
_rt_bits: .byte 1,2,4,8,16,32,64,128,1,2,4,8,16,32,64,128
// row m: indices of the bytes that stay when mask bit i drops byte i
.p2align 6
_rt_pack8:
.set Lm, 0
.rept 256
  .set Ln, 0
  .irp b, 0,1,2,3,4,5,6,7
    .if ((Lm >> \b) & 1) == 0
      .byte \b
      .set Ln, Ln+1
    .endif
  .endr
  .rept 8-Ln
      .byte 255
  .endr
  .set Lm, Lm+1
.endr
.subsections_via_symbols
