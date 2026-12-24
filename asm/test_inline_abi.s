// checked_inline(same arguments as md_inline) -> w0: 0 when x19-x28, d8-d15 and sp come back unchanged
.globl _checked_inline
.p2align 2
_checked_inline:
    stp   x29, x30, [sp, #-176]!
    mov   x29, sp
    stp   x19, x20, [sp, #16]
    stp   x21, x22, [sp, #32]
    stp   x23, x24, [sp, #48]
    stp   x25, x26, [sp, #64]
    stp   x27, x28, [sp, #80]
    stp   d8, d9, [sp, #96]
    stp   d10, d11, [sp, #112]
    stp   d12, d13, [sp, #128]
    stp   d14, d15, [sp, #144]
    .irp r, 19,20,21,22,23,24,25,26,27,28
    mov   x\r, #(\r * 1001)
    .endr
    .irp r, 8,9,10,11,12,13,14,15
    fmov  d\r, #\r
    .endr
    bl    _md_inline
    mov   w0, #0
    .irp r, 19,20,21,22,23,24,25,26,27,28
    mov   x1, #(\r * 1001)
    cmp   x\r, x1
    cinc  w0, w0, ne
    .endr
    .irp r, 8,9,10,11,12,13,14,15
    fmov  d0, #\r
    fcmp  d\r, d0
    cinc  w0, w0, ne
    .endr
    cmp   sp, x29
    cinc  w0, w0, ne
    mov   sp, x29
    ldp   x19, x20, [sp, #16]
    ldp   x21, x22, [sp, #32]
    ldp   x23, x24, [sp, #48]
    ldp   x25, x26, [sp, #64]
    ldp   x27, x28, [sp, #80]
    ldp   d8, d9, [sp, #96]
    ldp   d10, d11, [sp, #112]
    ldp   d12, d13, [sp, #128]
    ldp   d14, d15, [sp, #144]
    ldp   x29, x30, [sp], #176
    ret
