// test_app_main.s: a small front door for the app module alone.
//   test_app app [FILE] | snapshot FILE OUT.png | selftest DIR | typebench FILE | live FILE | picture FILE OUT.png ROW [NEEDLE]
.include "app_defs.inc"
.globl _main
.text
FN _main
    mov   x19, x0
    mov   x20, x1
    cmp   x19, #2
    b.lt  8f
    ldr   x21, [x20, #8]
    ldp   x22, x23, [x20, #16]           // argv ends with 0, so a missing argument reads 0
    ldrb  w9, [x21]
    ldrb  w10, [x21, #1]
    cmp   w9, #'a'
    b.ne  1f
    mov   x0, x22
    bl    _app_main
    RETN
1:  cbz   x22, 8f
    mov   x0, x22
    cmp   w9, #'t'
    b.ne  2f
    bl    _app_typebench
    RETN
2:  cmp   w9, #'l'
    b.ne  3f
    bl    _app_live
    RETN
3:  cmp   w9, #'p'
    b.ne  31f
    cbz   x23, 8f
    ldr   x0, [x20, #32]
    cbz   x0, 8f
    bl    _atoi
    sxtw  x2, w0
    mov   x0, x22
    mov   x1, x23
    ldr   x3, [x20, #40]
    bl    _app_shot
    RETN
31: cmp   w10, #'e'
    b.ne  4f
    bl    _app_selftest
    RETN
4:  cbz   x23, 8f
    mov   x1, x23
    bl    _app_snapshot
    RETN
8:  cstr  x0, "test_app app [FILE] | snapshot FILE OUT.png | selftest DIR | typebench FILE | live FILE | picture FILE OUT.png ROW [NEEDLE]"
    bl    _puts
    mov   w0, #2
    RETN
