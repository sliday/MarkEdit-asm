// markup.s: XML and HTML: colours, outline, tidy text. Contract: FORMATS.md. Owner: lane markup.
//   _x_scan(x0 text, x1 len, x2 cls, x3 toc, x4 scratch, w5 1 = HTML) -> x0 first X_ERROR offset or -1
//   _x_tidy(x0 text, x1 len, x2 out, x3 scratch) -> x0 -1, or the offset of the first error (XML only)
//
// One left-to-right walk. Painting stores 16 class bytes at a time and spills over the end of the token; the next
// token, or the zeros stored at the start of each text, paint over the spill. So `cls` is written in order only;
// marks set later on an older place (ERRX, strb) write exact bytes. The scan never reads `cls`.
// XML: X_ERROR is on each thing that makes the text not well formed, so tidy = scan + a pass that trusts the text.
//   Not checked: control bytes and other name characters, entity names, values of &#N;, `<?xml` attributes, DTD rules, namespaces.
//   A value stops at `<` (never legal there), an unfinished tag at the next `<`; it counts as a start tag.
// Worst cases per text byte: scratch 33 (stack 8 for `<a<a<a`, nodes 8, open-name table 8, attributes 4 + 4, tidy's cls 1),
//   out 25 (deep `<a></a>`: 169 bytes of text for 7), toc 1 + 5000 lines of at most 40 bytes.
.include "defs.inc"
.section __TEXT,__text,regular,pure_instructions
.globl _x_scan, _x_tidy

.set MAXLINES, 5000
.set BLANKX, 0x100002600        // bit c is set: c is a blank. HTML has form feed too
.set BLANKH, 0x100003600

// frame of both walks, below the saved registers
.set F_RECS,   0        // nodes for tidy, 16 bytes: u32 end of the start tag (0: copy the whole node), end, next node, flags
.set F_LIST,   8        // attributes of this tag, 16 bytes: u64 key, u32 from, u32 length
.set F_ATAB,   16       // table of u32 list index + 1, used from 17 attributes on
.set F_AMASK,  24
.set F_BUCK,   32       // table of u32 stack index + 1: the last open element with this hash
.set F_BSH,    40       // hash >> F_BSH = bucket
.set F_BSIZE,  48       // 0: no table yet
.set F_SEED,   56
.set F_LPOS,   64       // line F_LNO holds this place
.set F_LNO,    72
.set F_LINES,  80
.set F_START,  88
.set F_SAVE,   96       // 10 registers around a call
.set F_SIZE,   176

.set R_CHILD,  1        // node flags: has a child; its content must stay as it is
.set R_MIXED,  2

// ---------------------------------------------------------------- macros of the walks
//   x19 text  x20 end  x21 cls - text  x26 lowest place of an error
//   v16 '<'  v17 '&'  v18 '>'  v19 v22 v23 low nibble tables  v20 0x0f  v21 high nibble table  v24-v30 classes
.macro COMMON
    movi  v16.16b, #'<'
    movi  v17.16b, #'&'
    movi  v18.16b, #'>'
    movi  v20.16b, #0x0f
    movi  v24.16b, #X_PUNCT
    movi  v25.16b, #X_TAG
    movi  v26.16b, #X_ATTR
    movi  v27.16b, #X_STRING
    movi  v28.2d, #0
    movi  v29.16b, #X_ESCAPE
    movi  v30.16b, #X_ERROR
.endm
.macro CONSTX
    COMMON
    LA    x9, Lstops
    ldp   q21, q19, [x9]
    movi  v22.16b, #';'
    mov   x15, #BLANKX & 0xffff
    movk  x15, #BLANKX >> 32, lsl #32
.endm
.macro CONSTH
    COMMON
    LA    x9, Lstops
    ldr   q21, [x9]
    ldp   q19, q22, [x9, #32]
    ldr   q23, [x9, #64]
    mov   x15, #BLANKH & 0xffff
    movk  x15, #BLANKH >> 32, lsl #32
.endm
.macro PAINT from, to, q, t                 // stores at least 16 bytes
    mov   \t, \from
Lm\@_7:
    str   \q, [\t, x21]
    add   \t, \t, #16
    cmp   \t, \to
    b.lo  Lm\@_7
.endm
.macro FIRST p
    cmp   x26, \p
    csel  x26, \p, x26, hi
.endm
.macro ERRX from, to, t, u                  // exact bytes, from < to
    FIRST \from
    mov   \t, \from
    mov   \u, #X_ERROR
Lm\@_7:
    strb  \u, [\t, x21]
    add   \t, \t, #1
    cmp   \t, \to
    b.lo  Lm\@_7
.endm
.macro HIT v, x                             // compare mask -> 4 bits a byte
    shrn  \v\().8b, \v\().8h, #4
    fmov  \x, d1
.endm
.macro ADDHIT p, x
    rbit  \x, \x
    clz   \x, \x
    add   \p, \p, \x, lsr #2
.endm
.macro STOP p, tab, x                       // p -> first byte of the set `tab`. NUL is in each set, so the end of the text stops it
Lm\@_7:
    ldr   q0, [\p]
    and   v1.16b, v0.16b, v20.16b
    ushr  v2.16b, v0.16b, #4
    tbl   v1.16b, {\tab\().16b}, v1.16b
    tbl   v2.16b, {v21.16b}, v2.16b
    cmtst v1.16b, v1.16b, v2.16b
    HIT   v1, \x
    cbnz  \x, Lm\@_8
    add   \p, \p, #16
    b     Lm\@_7
Lm\@_8:
    ADDHIT \p, \x
.endm
.macro BLANKS p, w, wx, t                   // p -> first byte that is no blank, w = that byte. NUL is no blank
Lm\@_7:
    ldrb  \w, [\p]
    cmp   \w, #32
    b.hi  Lm\@_8
    lsr   \t, x15, \wx
    tbz   \t, #0, Lm\@_8
    add   \p, \p, #1
    b     Lm\@_7
Lm\@_8:
.endm
.macro FINDEND p, c, n                      // p -> next '>' after n - 1 bytes c, or p >= end. Kills v0-v4, x9
    movi  v4.16b, #\c
Lm\@_7:
    ldr   q1, [\p]
    ldur  q2, [\p, #-1]
    cmeq  v1.16b, v1.16b, v18.16b
    cmeq  v2.16b, v2.16b, v4.16b
    and   v1.16b, v1.16b, v2.16b
  .if \n == 3
    ldur  q3, [\p, #-2]
    cmeq  v3.16b, v3.16b, v4.16b
    and   v1.16b, v1.16b, v3.16b
  .endif
    HIT   v1, x9
    cbnz  x9, Lm\@_8
    add   \p, \p, #16
    cmp   \p, x20
    b.lo  Lm\@_7
    b     Lm\@_9
Lm\@_8:
    ADDHIT \p, x9
Lm\@_9:
.endm
// p at '&' -> flags eq: a whole reference and e at its ';'; ne: none, e where it broke off (e > p). s, t: temporaries
.macro REFX p, e, s, t, tx
    add   \e, \p, #1
    ldrb  \t, [\e]
    mov   \s, \e
    cmp   \t, #'#'
    b.ne  Lm\@_3
    ldrb  \t, [\p, #2]
    add   \e, \p, #2
    mov   \s, \e
    cmp   \t, #'x'
    b.eq  Lm\@_2
Lm\@_1:
    ldrb  \t, [\e]
    sub   \t, \t, #'0'
    cmp   \t, #9
    b.hi  Lm\@_5
    add   \e, \e, #1
    b     Lm\@_1
Lm\@_2:
    add   \e, \e, #1
    mov   \s, \e
Lm\@_4:
    ldrb  \t, [\e]
    sub   \t, \t, #'0'
    cmp   \t, #9
    b.ls  Lm\@_6
    add   \t, \t, #'0'
    orr   \t, \t, #0x20
    sub   \t, \t, #'a'
    cmp   \t, #5
    b.hi  Lm\@_5
Lm\@_6:
    add   \e, \e, #1
    b     Lm\@_4
Lm\@_3:
    ldr   q0, [\e]
    and   v1.16b, v0.16b, v20.16b
    ushr  v2.16b, v0.16b, #4
    tbl   v1.16b, {v19.16b}, v1.16b
    tbl   v2.16b, {v21.16b}, v2.16b
    cmeq  v0.16b, v0.16b, v22.16b
    cmtst v1.16b, v1.16b, v2.16b
    orr   v1.16b, v1.16b, v0.16b
    HIT   v1, \tx
    cbnz  \tx, Lm\@_7
    add   \e, \e, #16
    b     Lm\@_3
Lm\@_7:
    ADDHIT \e, \tx
Lm\@_5:
    ldrb  \t, [\e]
    sub   \t, \t, #';'
    cmp   \e, \s
    ccmp  \t, #0, #0, ne
.endm
.macro REFH p, e, s, t                      // the same for HTML: letters and digits only
    add   \e, \p, #1
    ldrb  \t, [\e]
    mov   \s, \e
    cmp   \t, #'#'
    b.ne  Lm\@_3
    ldrb  \t, [\p, #2]
    add   \e, \p, #2
    mov   \s, \e
    orr   \t, \t, #0x20
    cmp   \t, #'x'
    b.eq  Lm\@_2
Lm\@_1:
    ldrb  \t, [\e]
    sub   \t, \t, #'0'
    cmp   \t, #9
    b.hi  Lm\@_5
    add   \e, \e, #1
    b     Lm\@_1
Lm\@_2:
    add   \e, \e, #1
    mov   \s, \e
Lm\@_4:
    ldrb  \t, [\e]
    sub   \t, \t, #'0'
    cmp   \t, #9
    b.ls  Lm\@_6
    add   \t, \t, #'0'
    orr   \t, \t, #0x20
    sub   \t, \t, #'a'
    cmp   \t, #5
    b.hi  Lm\@_5
Lm\@_6:
    add   \e, \e, #1
    b     Lm\@_4
Lm\@_3:
    ldrb  \t, [\e]
    sub   \t, \t, #'0'
    cmp   \t, #9
    b.ls  Lm\@_7
    add   \t, \t, #'0'
    orr   \t, \t, #0x20
    sub   \t, \t, #'a'
    cmp   \t, #25
    b.hi  Lm\@_5
Lm\@_7:
    add   \e, \e, #1
    b     Lm\@_3
Lm\@_5:
    ldrb  \t, [\e]
    sub   \t, \t, #';'
    cmp   \e, \s
    ccmp  \t, #0, #0, ne
.endm
.macro KEY p, len, k, t                     // k = the first 8 bytes, zeros after a shorter name
    ldr   \k, [\p]
    neg   \t, \len, lsl #3
    cmp   \len, #8
    csel  \t, xzr, \t, hs
    lsl   \k, \k, \t
    lsr   \k, \k, \t
.endm
.macro ENTER
    stp   x29, x30, [sp, #-96]!
    mov   x29, sp
    stp   x19, x20, [sp, #16]
    stp   x21, x22, [sp, #32]
    stp   x23, x24, [sp, #48]
    stp   x25, x26, [sp, #64]
    stp   x27, x28, [sp, #80]
    sub   sp, sp, #F_SIZE
.endm
.macro LEAVE
    mov   sp, x29
    ldp   x19, x20, [sp, #16]
    ldp   x21, x22, [sp, #32]
    ldp   x23, x24, [sp, #48]
    ldp   x25, x26, [sp, #64]
    ldp   x27, x28, [sp, #80]
    ldp   x29, x30, [sp], #96
    ret
.endm
.macro SKIPBOM p, t, u
    ldr   \t, [\p]
    and   \t, \t, #0xffffff
    mov   \u, #0xbbef
    movk  \u, #0xbf, lsl #16
    cmp   \t, \u
.endm

.p2align 4
_x_scan:
    cbz   w5, Lx_core
    b     h_scan

// ---------------------------------------------------------------- XML
// x_core(as _x_scan, x3 toc or 0, w5 1 = keep the nodes for tidy) -> x0 error or -1, x1 nodes or 0 if there is no root
//   x22 toc arena or 0   x23 top of the stack, x24 its base; 16 bytes: u32 name, u32 length, u32 node or hash, u32 next in bucket
//   x25 next free node or 0   w27 bit 0 root seen, bit 1 DOCTYPE seen   x28 stack entries that are in the bucket table
.p2align 4
x_core:
Lx_core:
    ENTER
    mov   x19, x0
    add   x20, x0, x1
    sub   x21, x2, x0
    mov   x22, x3
    mov   w25, w5
    add   x1, x1, #15
    and   x1, x1, #~15
    str   x1, [sp, #F_SAVE]
    lsl   x1, x1, #5
    add   x1, x1, #4, lsl #12               // 32 n + 16 KB; memory that is not used is never touched
    mov   x0, x4
    bl    _ar_alloc
    ldr   x1, [sp, #F_SAVE]
    mov   x24, x0
    mov   x23, x0
    lsl   x2, x1, #3
    add   x3, x0, x2
    add   x3, x3, #64                       // nodes
    add   x4, x3, x2
    add   x4, x4, #64                       // attributes
    add   x5, x4, x1, lsl #2
    add   x5, x5, #64                       // attribute table
    add   x6, x5, x1, lsl #2
    add   x6, x6, #1024                     // open names
    stp   x3, x4, [sp, #F_RECS]
    stp   x5, xzr, [sp, #F_ATAB]
    stp   x6, xzr, [sp, #F_BUCK]
    str   xzr, [sp, #F_BSIZE]
    mrs   x9, cntvct_el0                    // nobody can prepare names that collide
    eor   x9, x9, x0, lsl #20
    str   x9, [sp, #F_SEED]
    mov   x9, #1
    stp   x19, x9, [sp, #F_LPOS]
    str   xzr, [sp, #F_LINES]
    cmp   w25, #0
    csel  x25, x3, xzr, ne
    mov   x26, #-1
    mov   w27, #0
    mov   x28, #0
    CONSTX
    mov   x0, x19
    SKIPBOM x0, w9, w10
    b.ne  1f
    add   x0, x0, #3
    str   q28, [x19, x21]
1:  str   x0, [sp, #F_START]

.p2align 5
Lx_text:                                    // x0 = place, outside of markup
    str   q28, [x0, x21]
    ldrb  w9, [x0]                          // tag after tag: a guessed branch is faster than the wait for the vector mask
    cmp   w9, #'<'
    b.eq  Lx_lt
    mov   x1, x0
1:  ldr   q0, [x0]
    cmeq  v1.16b, v0.16b, v16.16b
    cmeq  v2.16b, v0.16b, v17.16b
    cmeq  v3.16b, v0.16b, v18.16b
    orr   v1.16b, v1.16b, v2.16b
    orr   v1.16b, v1.16b, v3.16b
    HIT   v1, x9
    cbnz  x9, 2f
    add   x0, x0, #16
    cmp   x0, x20
    b.lo  1b
    mov   x0, x20
    b     3f
2:  ADDHIT x0, x9
3:  cbnz  x25, Lx_seg
    cmp   x23, x24
    b.eq  Lx_seg
Lx_disp:
    ldrb  w9, [x0]
    cmp   w9, #'<'
    b.eq  Lx_lt
    cmp   w9, #'&'
    b.eq  Lx_ref
    cmp   w9, #'>'
    b.ne  Lx_end                            // the zero after the text
    // '>' is text, but "]]>" is not allowed
    cmp   x23, x24
    b.ne  1f
    ERRX  x0, x0, x9, w10
1:  sub   x9, x0, x19
    cmp   x9, #2
    b.lo  2f
    ldurh w9, [x0, #-2]
    mov   w10, #0x5d5d
    cmp   w9, w10
    b.ne  2f
    sub   x9, x0, #2
    add   x10, x0, #1
    ERRX  x9, x10, x11, w12
2:  cbz   x25, 3f
    cmp   x23, x24
    b.eq  3f
    bl    x_mixed
3:  add   x0, x0, #1
    b     Lx_text

// text from x1 to x0, outside of the root or for tidy: anything but blanks?
Lx_seg:
    cmp   x1, x0
    b.hs  Lx_disp
    ldrb  w9, [x1]
    cmp   w9, #32
    b.hi  1f
    lsr   x10, x15, x9
    tbz   x10, #0, 1f
    add   x1, x1, #1
    b     Lx_seg
1:  cmp   x23, x24
    b.eq  2f
    bl    x_mixed
    b     Lx_disp
2:  mov   x2, x0                            // text outside of the root
3:  ldurb w9, [x2, #-1]
    cmp   w9, #32
    b.hi  4f
    lsr   x10, x15, x9
    tbz   x10, #0, 4f
    sub   x2, x2, #1
    b     3b
4:  FIRST x1
    PAINT x1, x2, q30, x9
    str   q28, [x2, x21]
    b     Lx_disp

x_mixed:                                    // the open element keeps its content. Kills x9-x11 only
    ldr   x9, [sp, #F_RECS]
    ldur  w10, [x23, #-8]
    add   x9, x9, x10, lsl #4
    ldr   w11, [x9, #12]
    orr   w11, w11, #R_MIXED
    str   w11, [x9, #12]
    ret

Lx_ref:
    REFX  x0, x2, x9, w10, x10
    b.ne  2f
    add   x2, x2, #1
    cmp   x23, x24
    b.eq  1f
    PAINT x0, x2, q29, x9
    mov   x0, x2
    cbz   x25, Lx_text
    bl    x_mixed
    b     Lx_text
1:  FIRST x0
    PAINT x0, x2, q30, x9
    mov   x0, x2
    b     Lx_text
2:  add   x2, x0, #1
    ERRX  x0, x2, x9, w10
    mov   x0, x2
    b     Lx_text

// ---- start tag: x1 '<'  x2 x3 name  x4 place  w5 bit 0 preserve, bit 1 '/>', bit 2 id found  x6 attributes
//      x7 x8 value for the outline  x10 x11 attribute name  x12 '='  x13 quote  x14 place in the value  x16 not painted yet
.p2align 5
Lx_lt:
    ldrb  w9, [x0, #1]
    cmp   w9, #'/'
    b.eq  Lx_close
    cmp   w9, #'!'
    b.eq  Lx_bang
    cmp   w9, #'?'
    b.eq  Lx_pi
    mov   x1, x0
    add   x2, x0, #1
    mov   x3, x2
    STOP  x3, v19, x9
    cmp   x3, x2
    b.eq  Lx_badlt
    str   q24, [x1, x21]
    PAINT x2, x3, q25, x9
    mov   x4, x3
    mov   w5, #0
    mov   x6, #0
    mov   x7, #0
    mov   x8, #0
Lx_attr:
    ldrb  w9, [x4]
    cmp   w9, #'>'
    b.eq  Lx_gtag
    mov   x10, x4
    BLANKS x10, w9, x9, x11
    PAINT x4, x10, q28, x11
    cmp   w9, #'>'
    b.eq  Lx_gtag0
    cmp   w9, #'/'
    b.eq  Lx_slash
    mov   x11, x10
    STOP  x11, v19, x9
    cmp   x11, x10
    b.eq  Lx_stray
    mov   x12, x11
    ldrb  w9, [x11]
    cmp   w9, #'='
    b.eq  1f
    BLANKS x12, w9, x9, x13
    cmp   w9, #'='
    b.ne  Lx_novalue
1:  cmp   x10, x4
    b.eq  Lx_glued
    PAINT x10, x11, q26, x9
Lx_named:
    cmp   x12, x11
    b.eq  3f
    PAINT x11, x12, q28, x9
3:  str   q24, [x12, x21]
    add   x13, x12, #1
    ldrb  w9, [x13]
    cmp   w9, #'"'
    b.eq  4f
    cmp   w9, #'\''
    b.eq  4f
    BLANKS x13, w9, x9, x14
    cmp   w9, #'"'
    b.eq  5f
    cmp   w9, #'\''
    b.ne  Lx_noquote
5:  add   x14, x12, #1
    PAINT x14, x13, q28, x16
4:  dup   v4.16b, w9
    mov   x16, x13
    add   x14, x13, #1
Lx_val:
    ldr   q0, [x14]
    cmeq  v1.16b, v0.16b, v4.16b
    cmeq  v2.16b, v0.16b, v16.16b
    cmeq  v3.16b, v0.16b, v17.16b
    orr   v1.16b, v1.16b, v2.16b
    orr   v1.16b, v1.16b, v3.16b
    HIT   v1, x9
    cbnz  x9, 1f
    add   x14, x14, #16
    cmp   x14, x20
    b.lo  Lx_val
    mov   x14, x20
    b     Lx_badval
1:  ADDHIT x14, x9
    ldrb  w9, [x14]
    cmp   w9, #'<'
    b.eq  Lx_badval
    cmp   w9, #'&'
    b.eq  Lx_valref
    add   x4, x14, #1
    PAINT x16, x4, q27, x9
    // the name: is it one that we want, was it here before?
    sub   x12, x11, x10
    KEY   x10, x12, x9, x17
    mov   w17, #0x6469                      // "id"
    cmp   x9, x17
    b.eq  Lx_id
    mov   w17, #0x616e                      // "name"
    movk  w17, #0x656d, lsl #16
    cmp   x9, x17
    b.eq  Lx_name
    cmp   x12, #9
    b.eq  Lx_space
Lx_dup:
    ldr   x0, [sp, #F_LIST]
    cmp   x6, #16
    b.hs  Lx_many
    add   x16, x0, x6, lsl #4
1:  cmp   x0, x16
    b.eq  2f
    ldr   x17, [x0], #16
    cmp   x17, x9
    b.ne  1b
    ldp   w17, w13, [x0, #-8]
    cmp   w13, w12
    b.ne  1b
    cmp   x12, #8
    b.ls  Lx_isdup
    add   x17, x19, x17                     // same first 8 bytes, same length
    mov   x13, x10
3:  ldrb  w14, [x17], #1
    ldrb  w15, [x13], #1
    cmp   w14, w15
    b.ne  4f
    cmp   x13, x11
    b.lo  3b
4:  mov   x15, #BLANKX & 0xffff
    movk  x15, #BLANKX >> 32, lsl #32
    b.eq  Lx_isdup
    b     1b
2:  sub   x17, x10, x19
    str   x9, [x16]
    stp   w17, w12, [x16, #8]
    add   x6, x6, #1
    b     Lx_attr
Lx_isdup:
    ERRX  x10, x11, x9, w12
    b     Lx_attr
Lx_many:
    stp   x1, x2, [sp, #F_SAVE]
    stp   x3, x4, [sp, #F_SAVE + 16]
    stp   x5, x6, [sp, #F_SAVE + 32]
    stp   x7, x8, [sp, #F_SAVE + 48]
    stp   x10, x11, [sp, #F_SAVE + 64]
    mov   x1, x6
    mov   x2, x10
    mov   x3, x12
    mov   x4, sp
    mov   x5, x19
    bl    dup_many
    ldp   x1, x2, [sp, #F_SAVE]
    ldp   x3, x4, [sp, #F_SAVE + 16]
    ldp   x5, x6, [sp, #F_SAVE + 32]
    ldp   x7, x8, [sp, #F_SAVE + 48]
    ldp   x10, x11, [sp, #F_SAVE + 64]
    CONSTX
    cbnz  w0, Lx_isdup
    add   x6, x6, #1
    b     Lx_attr
Lx_id:                                      // an id that is not empty wins over a name
    tbnz  w5, #2, Lx_dup
    add   x17, x13, #1
    subs  x16, x14, x17
    b.eq  Lx_dup
    mov   x7, x17
    mov   x8, x16
    orr   w5, w5, #4
    b     Lx_dup
Lx_name:
    cbnz  x8, Lx_dup
    add   x17, x13, #1
    subs  x16, x14, x17
    b.eq  Lx_dup
    mov   x7, x17
    mov   x8, x16
    b     Lx_dup
Lx_space:                                   // xml:space="preserve"
    ldr   x17, Lxmlspac
    cmp   x9, x17
    b.ne  Lx_dup
    ldrb  w17, [x10, #8]
    cmp   w17, #'e'
    b.ne  Lx_dup
    sub   x17, x14, x13
    cmp   x17, #9
    b.ne  Lx_dup
    ldur  x16, [x13, #1]
    ldr   x17, Lpreserve
    cmp   x16, x17
    b.ne  Lx_dup
    orr   w5, w5, #1
    b     Lx_dup
    .p2align 3
Lxmlspac:  .ascii "xml:spac"
Lpreserve: .ascii "preserve"

Lx_valref:
    PAINT x16, x14, q27, x9
    REFX  x14, x16, x9, w17, x17
    b.ne  1f
    add   x16, x16, #1
    PAINT x14, x16, q29, x9
    mov   x14, x16
    b     Lx_val
1:  add   x16, x14, #1
    ERRX  x14, x16, x9, w17
    mov   x14, x16
    b     Lx_val
Lx_badval:                                  // no end quote: the value stops at '<' or at the end
    PAINT x16, x14, q27, x9
    add   x9, x13, #1
    ERRX  x13, x9, x16, w17
    mov   x4, x14
    b     Lx_unfin
Lx_glued:                                   // no blank before the name
    FIRST x10
    PAINT x10, x11, q30, x9
    b     Lx_named
Lx_novalue:
    FIRST x10
    PAINT x10, x11, q30, x9
    mov   x4, x11
    b     Lx_attr
Lx_noquote:
    add   x4, x12, #1
    ERRX  x12, x4, x9, w13
    b     Lx_attr
Lx_stray:                                   // a byte that no attribute can start with
    cmp   x10, x20
    b.hs  1f
    ldrb  w9, [x10]
    cmp   w9, #'<'
    b.eq  1f
2:  FIRST x10
    str   q30, [x10, x21]
    add   x4, x10, #1
    b     Lx_attr
1:  mov   x4, x10
Lx_unfin:                                   // no '>'
    add   x9, x1, #1
    ERRX  x1, x9, x10, w11
    mov   x0, x4
    b     Lx_opened
Lx_slash:
    ldrb  w9, [x10, #1]
    cmp   w9, #'>'
    b.ne  2b
    str   q24, [x10, x21]
    orr   w5, w5, #2
    add   x0, x10, #2
    b     Lx_opened
Lx_badlt:
    add   x2, x0, #1
    ERRX  x0, x2, x9, w10
    mov   x0, x2
    b     Lx_text
Lx_gtag0:
    mov   x4, x10
Lx_gtag:
    str   q24, [x4, x21]
    add   x0, x4, #1
Lx_opened:                                  // x0 = after the tag
    subs  x12, x23, x24                     // depth * 16
    b.ne  1f
    tbz   w27, #0, 2f
    ERRX  x2, x3, x9, w10                   // a second root
2:  orr   w27, w27, #1
1:  mov   w11, #0
    cbz   x25, 4f
    ldr   x9, [sp, #F_RECS]
    cbz   x12, 3f
    ldur  w10, [x23, #-8]
    add   x10, x9, x10, lsl #4
    ldr   w13, [x10, #12]
    orr   w13, w13, #R_CHILD
    str   w13, [x10, #12]
3:  sub   x11, x25, x9
    lsr   x11, x11, #4                      // number of this node
    sub   x9, x0, x19
    tst   w5, #2
    csel  w10, wzr, w9, ne
    stp   w10, w9, [x25]
    add   w10, w11, #1
    and   w13, w5, #1
    lsl   w13, w13, #1                      // preserve = R_MIXED
    stp   w10, w13, [x25, #8]
    add   x25, x25, #16
4:  tbnz  w5, #1, 5f
    sub   x9, x2, x19
    sub   x10, x3, x2
    stp   w9, w10, [x23]
    stp   w11, wzr, [x23, #8]
    add   x23, x23, #16
5:  cbz   x22, Lx_text
    cmp   x12, #32
    b.hi  Lx_text
    // outline line
    stp   x0, x2, [sp, #F_SAVE]
    stp   x3, x7, [sp, #F_SAVE + 16]
    str   x8, [sp, #F_SAVE + 32]
    lsr   x9, x12, #4
    mov   x2, x1
    mov   x3, x0
    add   x1, x9, #1
    mov   x0, x22
    mov   x4, x19
    mov   x5, sp
    bl    toc_head
    ldr   x1, [sp, #F_SAVE + 8]
    ldr   x2, [sp, #F_SAVE + 16]
    sub   x2, x2, x1
    mov   x0, x22
    bl    _out_put
    ldr   x2, [sp, #F_SAVE + 32]
    cbz   x2, 8f
    mov   x0, x22
    adr   x1, Lsep
    mov   x2, #1
    bl    _out_put
    ldp   x1, x2, [sp, #F_SAVE + 24]
    mov   x0, x22
    bl    _out_put
    ldr   x0, [x22, #A_CUR]
    ldr   x2, [sp, #F_SAVE + 32]
    sub   x1, x0, x2
    mov   w4, #' '
6:  ldrb  w3, [x1]                          // TAB and LF become blanks
    cmp   w3, #9
    b.eq  7f
    cmp   w3, #10
    b.ne  9f
7:  strb  w4, [x1]
9:  add   x1, x1, #1
    cmp   x1, x0
    b.lo  6b
8:  mov   x0, x22
    adr   x1, Lsep + 1
    mov   x2, #1
    bl    _out_put
    ldr   x9, [sp, #F_LINES]
    mov   w10, #MAXLINES
    cmp   x9, x10
    csel  x22, xzr, x22, hs
    CONSTX
    ldr   x0, [sp, #F_SAVE]
    b     Lx_text
Lsep: .byte ' ', 10, 0, 0

// ---- end tag: x1 '<'  x2 x3 name  x4 place after the open element's name, if the text here starts with that name
.p2align 5
Lx_close:
    mov   x1, x0
    add   x2, x0, #2
    str   q24, [x1, x21]
    mov   x4, #0
    cmp   x23, x24
    b.eq  Lx_close_slow
    ldp   w9, w10, [x23, #-16]
    add   x9, x19, x9
    mov   x3, x2
    add   x5, x2, x10                       // the name should end here
1:  ldr   q0, [x9], #16
    ldr   q1, [x3]
    cmeq  v1.16b, v0.16b, v1.16b
    HIT   v1, x11
    mvn   x11, x11
    cbnz  x11, 2f
    add   x3, x3, #16
    cmp   x3, x5
    b.lo  1b
    b     3f
2:  ADDHIT x3, x11
    cmp   x3, x5
    b.lo  Lx_close_slow
3:  mov   x4, x5
    ldrb  w9, [x5]
    cmp   w9, #'>'
    b.ne  Lx_close_slow
    PAINT x2, x5, q25, x9
    str   q24, [x5, x21]
    add   x0, x5, #1
Lx_pop:                                     // the top element ends at x0
    sub   x23, x23, #16
    sub   x9, x23, x24
    cmp   x28, x9, lsr #4
    b.hi  Lx_unlink
Lx_popped:
    cbz   x25, Lx_text
    ldr   x9, [sp, #F_RECS]
    ldr   w10, [x23, #8]
    add   x10, x9, x10, lsl #4
    ldr   w11, [x10, #12]
    cmp   w11, #R_CHILD                     // children and nothing else: goes on lines of its own
    b.eq  1f
    str   wzr, [x10]
1:  sub   x11, x0, x19
    sub   x12, x25, x9
    lsr   x12, x12, #4
    stp   w11, w12, [x10, #4]
    b     Lx_text
Lx_unlink:
    lsr   x28, x9, #4
    ldp   w10, w11, [x23, #8]
    ldp   x12, x13, [sp, #F_BUCK]
    lsr   w10, w10, w13
    str   w11, [x12, x10, lsl #2]
    b     Lx_popped

Lx_close_slow:
    mov   x3, x2
    STOP  x3, v19, x9
    cmp   x3, x2
    b.eq  Lx_noname
    sub   x5, x23, x24
    lsr   x5, x5, #4
    sub   x5, x5, #1                        // number of the element that ends here
    cmp   x3, x4
    b.eq  1f
    stp   x1, x2, [sp, #F_SAVE]
    str   x3, [sp, #F_SAVE + 16]
    mov   x0, x2
    sub   x1, x3, x2
    mov   x2, x24
    mov   x3, x23
    mov   x4, x28
    mov   x5, sp
    mov   x6, x19
    bl    x_find
    mov   x5, x0
    mov   x28, x1
    mov   x25, #0                           // an error is sure now, and the node numbers in the stack are gone
    ldp   x1, x2, [sp, #F_SAVE]
    ldr   x3, [sp, #F_SAVE + 16]
    CONSTX
    tbz   x5, #63, 1f
    FIRST x2
    PAINT x2, x3, q30, x9
    b     2f
1:  PAINT x2, x3, q25, x9
2:  mov   x4, x3
    BLANKS x4, w9, x9, x10
    PAINT x3, x4, q28, x10
    cmp   w9, #'>'
    b.eq  4f
    mov   x6, x4                            // junk up to '>' or '<'
3:  ldr   q0, [x4]
    cmeq  v1.16b, v0.16b, v16.16b
    cmeq  v2.16b, v0.16b, v18.16b
    orr   v1.16b, v1.16b, v2.16b
    HIT   v1, x9
    cbnz  x9, 5f
    add   x4, x4, #16
    cmp   x4, x20
    b.lo  3b
    mov   x4, x20
    b     6f
5:  ADDHIT x4, x9
6:  cmp   x6, x4
    b.eq  7f
    FIRST x6
    PAINT x6, x4, q30, x9
7:  ldrb  w9, [x4]
    cmp   w9, #'>'
    b.eq  4f
    add   x9, x1, #1                        // no '>'
    ERRX  x1, x9, x10, w11
    mov   x0, x4
    b     8f
4:  str   q24, [x4, x21]
    add   x0, x4, #1
8:  tbnz  x5, #63, Lx_text
    add   x5, x24, x5, lsl #4
9:  sub   x9, x23, #16                      // the elements above it have no end tag
    cmp   x9, x5
    b.eq  Lx_pop
    mov   x23, x9
    sub   x9, x23, x24
    ldp   w10, w11, [x23]
    add   x10, x19, x10
    add   x11, x10, x11
    ERRX  x10, x11, x12, w13
    lsr   x9, x9, #4
    cmp   x28, x9
    b.ls  9b
    mov   x28, x9
    ldp   w10, w11, [x23, #8]
    ldp   x12, x13, [sp, #F_BUCK]
    lsr   w10, w10, w13
    str   w11, [x12, x10, lsl #2]
    b     9b
Lx_noname:                                  // "</" and no name: text
    ERRX  x1, x2, x9, w10
    mov   x0, x2
    b     Lx_text

// ---- <! and <?
Lx_bang:
    mov   x1, x0
    ldr   x9, [x0]
    mov   w10, #0x213c                      // "<!--"
    movk  w10, #0x2d2d, lsl #16
    cmp   w9, w10
    b.eq  Lx_comment
    ldrb  w11, [x0, #8]
    ldr   x10, Lcdat
    cmp   x9, x10
    b.ne  1f
    cmp   w11, #'['
    b.eq  Lx_cdata
1:  ldr   x10, Ldoctyp
    cmp   x9, x10
    b.ne  2f
    cmp   w11, #'E'
    b.eq  Lx_doctype
2:  add   x2, x0, #2
    ERRX  x0, x2, x9, w10
    mov   x0, x2
    b     Lx_text
    .p2align 3
Lcdat:   .ascii "<![CDATA"
Ldoctyp: .ascii "<!DOCTYP"

Lx_comment:                                 // the first "--" must be the end
    add   x0, x0, #4
    movi  v4.16b, #'-'
1:  ldr   q1, [x0]
    ldur  q2, [x0, #1]
    cmeq  v1.16b, v1.16b, v4.16b
    cmeq  v2.16b, v2.16b, v4.16b
    and   v1.16b, v1.16b, v2.16b
    HIT   v1, x9
    cbnz  x9, 2f
    add   x0, x0, #16
    cmp   x0, x20
    b.lo  1b
    b     Lx_nocomment
2:  ADDHIT x0, x9
    mov   x3, #0
    ldrb  w9, [x0, #2]
    cmp   w9, #'>'
    add   x0, x0, #2
    b.eq  3f
    sub   x3, x0, #2
    FINDEND x0, '-', 3
    cmp   x0, x20
    b.hs  Lx_nocomment
3:  add   x0, x0, #1
    movi  v5.16b, #X_COMMENT
    PAINT x1, x0, q5, x9
    cbz   x3, Lx_node
    add   x4, x3, #2
    ERRX  x3, x4, x9, w10
    b     Lx_node
Lx_nocomment:
    movi  v5.16b, #X_COMMENT
    PAINT x1, x20, q5, x9
    add   x2, x1, #4
    ERRX  x1, x2, x9, w10
    mov   x0, x20
    b     Lx_text

Lx_cdata:
    add   x0, x0, #11
    FINDEND x0, ']', 3
    movi  v5.16b, #X_RAW
    add   x2, x1, #9
    cmp   x0, x20
    b.hs  2f
    add   x0, x0, #1
    PAINT x1, x0, q5, x9
    cmp   x23, x24
    b.eq  1f
    cbz   x25, Lx_text
    bl    x_mixed
    b     Lx_text
1:  ERRX  x1, x2, x9, w10                   // outside of the root
    b     Lx_text
2:  mov   x0, x20
    PAINT x1, x0, q5, x9
    ERRX  x1, x2, x9, w10
    b     Lx_text

Lx_doctype:
    str   x1, [sp, #F_SAVE]
    add   x0, x0, #9
    mov   x1, x20
    bl    doctype                           // -> x0 end, w1 1 = whole
    mov   w3, w1
    ldr   x1, [sp, #F_SAVE]
    CONSTX
    movi  v5.16b, #X_DECL
    PAINT x1, x0, q5, x9
    cmp   x23, x24
    b.ne  1f
    tst   w27, #3                           // before the root, and only one
    b.ne  1f
    orr   w27, w27, #2
    cbnz  w3, Lx_node
1:  add   x2, x1, #2
    ERRX  x1, x2, x9, w10
    b     Lx_text

Lx_pi:
    mov   x1, x0
    add   x2, x0, #2
    add   x0, x0, #3
    FINDEND x0, '?', 2
    movi  v5.16b, #X_DECL
    add   x3, x0, #1
    cmp   x0, x20
    csel  x0, x20, x3, hs
    cset  w4, hs                            // 1: wrong
    PAINT x1, x0, q5, x9
    cbnz  w4, 5f
    mov   x3, x2                            // its name ends at a blank or at the '?' of the end
1:  ldrb  w9, [x3]
    cmp   w9, #'?'
    b.eq  3f
    cmp   w9, #32
    b.ls  2f
    cmp   w9, #'>'
    b.eq  5f
    cmp   w9, #'<'
    b.eq  5f
    cmp   w9, #'/'
    b.eq  5f
    cmp   w9, #'='
    b.eq  5f
    cmp   w9, #'&'
    b.eq  5f
    cmp   w9, #'"'
    b.eq  5f
    cmp   w9, #'\''
    b.eq  5f
    add   x3, x3, #1
    b     1b
2:  lsr   x10, x15, x9
    tbz   x10, #0, 5f
    b     4f
3:  ldrb  w9, [x3, #1]
    cmp   w9, #'>'
    b.ne  5f
4:  subs  x9, x3, x2
    b.eq  5f
    cmp   x9, #3
    b.ne  Lx_node
    ldr   w9, [x2]                          // "xml" only at the start, no other case
    and   w9, w9, #0xffffff
    orr   w10, w9, #0x20202020
    and   w10, w10, #0xffffff
    mov   w11, #0x6d78
    movk  w11, #0x6c, lsl #16
    cmp   w10, w11
    b.ne  Lx_node
    cmp   w9, w11
    b.ne  5f
    ldr   x9, [sp, #F_START]
    cmp   x1, x9
    b.eq  Lx_node
5:  ERRX  x1, x2, x9, w10
    b     Lx_text

Lx_node:                                    // a comment, DOCTYPE or <? ?> ends at x0
    cbz   x25, Lx_text
    ldr   x9, [sp, #F_RECS]
    cmp   x23, x24
    b.eq  1f
    ldur  w10, [x23, #-8]
    add   x10, x9, x10, lsl #4
    ldr   w11, [x10, #12]
    orr   w11, w11, #R_CHILD
    str   w11, [x10, #12]
1:  sub   x10, x25, x9
    lsr   x10, x10, #4
    add   w10, w10, #1
    sub   x11, x0, x19
    stp   wzr, w11, [x25]
    stp   w10, wzr, [x25, #8]
    add   x25, x25, #16
    b     Lx_text

Lx_end:                                     // what is still open has no end tag
    mov   x1, x24
1:  cmp   x1, x23
    b.hs  2f
    ldp   w2, w3, [x1], #16
    add   x2, x19, x2
    add   x3, x2, x3
    ERRX  x2, x3, x9, w10
    b     1b
2:  sub   x0, x26, x19
    cmn   x26, #1
    csinv x0, x0, xzr, ne
    ldr   x1, [sp, #F_RECS]
    tst   w27, #1
    csel  x1, xzr, x1, eq
    LEAVE

// ---------------------------------------------------------------- helpers of the XML walk
// doctype(x0 after "<!DOCTYPE", x1 end) -> x0 where it stops, w1 1 = with its '>'
.p2align 4
doctype:
    mov   w2, #0                            // 1 = in the internal subset
1:  cmp   x0, x1
    b.hs  9f
    ldrb  w3, [x0], #1
    cmp   w3, #'>'
    b.hi  5f
    b.eq  4f
    cmp   w3, #'"'
    b.eq  2f
    cmp   w3, #'\''
    b.eq  2f
    cmp   w3, #'<'
    b.ne  1b
    cbz   w2, 8f                            // '<' outside of the subset: unfinished
    ldrb  w3, [x0]
    cmp   w3, #'?'
    b.eq  6f
    ldr   w3, [x0]
    and   w3, w3, #0xffffff
    mov   w4, #0x2d21                       // "!--"
    movk  w4, #0x2d, lsl #16
    cmp   w3, w4
    b.ne  1b
    add   x0, x0, #5                        // on the first '>' of "-->"
3:  cmp   x0, x1
    b.hs  9f
    ldrb  w3, [x0], #1
    cmp   w3, #'>'
    b.ne  3b
    ldurh w3, [x0, #-3]
    mov   w4, #0x2d2d
    cmp   w3, w4
    b.ne  3b
    b     1b
6:  add   x0, x0, #2
7:  cmp   x0, x1
    b.hs  9f
    ldrb  w3, [x0], #1
    cmp   w3, #'>'
    b.ne  7b
    ldurb w3, [x0, #-2]
    cmp   w3, #'?'
    b.ne  7b
    b     1b
2:  cmp   x0, x1                            // quoted
    b.hs  9f
    ldrb  w4, [x0], #1
    cmp   w4, w3
    b.ne  2b
    b     1b
4:  cbnz  w2, 1b
    mov   w1, #1
    ret
5:  cmp   w3, #'['
    csinc w2, w2, wzr, ne
    cmp   w3, #']'
    csel  w2, wzr, w2, eq
    b     1b
8:  sub   x0, x0, #1
    mov   w1, #0
    ret
9:  mov   x0, x1
    mov   w1, #0
    ret

// hash(x0 name, x1 length, x2 seed) -> x0. Leaf, kills x1-x5
.p2align 4
hash:
    movz  x3, #0x7c15
    movk  x3, #0x7f4a, lsl #16
    movk  x3, #0x79b9, lsl #32
    movk  x3, #0x9e37, lsl #48
    madd  x2, x1, x3, x2
    subs  x1, x1, #8
    b.lo  2f
1:  ldr   x4, [x0], #8
    eor   x2, x2, x4
    mul   x2, x2, x3
    eor   x2, x2, x2, lsr #32
    subs  x1, x1, #8
    b.hs  1b
2:  adds  x1, x1, #8
    b.eq  3f
    ldr   x4, [x0]
    neg   x5, x1, lsl #3
    lsl   x4, x4, x5
    eor   x2, x2, x4
    mul   x2, x2, x3
    eor   x2, x2, x2, lsr #32
3:  mul   x0, x2, x3
    eor   x0, x0, x0, lsr #29
    ret

// same(x0, x1, x2 length > 0) -> w0 1 = the same bytes. Leaf, kills x1-x4, v0, v1
.p2align 4
same:
1:  ldr   q0, [x0], #16
    ldr   q1, [x1], #16
    cmeq  v1.16b, v0.16b, v1.16b
    HIT   v1, x3
    mvn   x3, x3
    cbnz  x3, 2f
    subs  x2, x2, #16
    b.hi  1b
    mov   w0, #1
    ret
2:  rbit  x3, x3
    clz   x3, x3
    cmp   x2, x3, lsr #2
    cset  w0, ls
    ret

// x_find(x0 name, x1 length, x2 stack base, x3 top, x4 entries in the table, x5 frame, x6 text)
//   -> x0 number of the last open element with this name or -1, x1 entries in the table now
.p2align 4
x_find:
    stp   x29, x30, [sp, #-96]!
    mov   x29, sp
    stp   x19, x20, [sp, #16]
    stp   x21, x22, [sp, #32]
    stp   x23, x24, [sp, #48]
    stp   x25, x26, [sp, #64]
    str   x27, [sp, #80]
    mov   x19, x0
    mov   x20, x1
    mov   x21, x2
    sub   x22, x3, x2
    lsr   x22, x22, #4                      // open elements
    mov   x23, x4
    mov   x24, x5
    mov   x25, x6
    ldr   x26, [x24, #F_BUCK]
    ldr   x9, [x24, #F_BSIZE]
    cbz   x9, 1f
    cmp   x22, x9
    b.ls  4f
1:  mov   x10, #1024                        // new table of at least 2 slots for each open element
    mov   w11, #22
2:  cmp   x10, x22, lsl #1
    b.hs  3f
    lsl   x10, x10, #1
    sub   w11, w11, #1
    b     2b
3:  stp   x11, x10, [x24, #F_BSH]
    movi  v0.2d, #0
    mov   x12, x26
    add   x13, x26, x10, lsl #2
5:  stp   q0, q0, [x12], #32
    cmp   x12, x13
    b.lo  5b
    mov   x12, #0                           // link again what was linked
6:  cmp   x12, x23
    b.hs  4f
    add   x13, x21, x12, lsl #4
    ldr   w14, [x13, #8]
    lsr   w14, w14, w11
    ldr   w9, [x26, x14, lsl #2]
    str   w9, [x13, #12]
    add   x12, x12, #1
    str   w12, [x26, x14, lsl #2]
    b     6b
4:  ldr   x27, [x24, #F_BSH]
7:  cmp   x23, x22                          // link the elements opened since the last call
    b.hs  8f
    add   x9, x21, x23, lsl #4
    ldp   w0, w1, [x9]
    add   x0, x25, x0
    ldr   x2, [x24, #F_SEED]
    bl    hash
    add   x9, x21, x23, lsl #4
    lsr   w10, w0, w27
    ldr   w11, [x26, x10, lsl #2]
    stp   w0, w11, [x9, #8]
    add   x23, x23, #1
    str   w23, [x26, x10, lsl #2]
    b     7b
8:  mov   x0, x19
    mov   x1, x20
    ldr   x2, [x24, #F_SEED]
    bl    hash
    mov   w24, w0
    lsr   w10, w0, w27
    ldr   w22, [x26, x10, lsl #2]
9:  cbz   w22, 2f
    sub   w22, w22, #1
    add   x9, x21, x22, lsl #4
    ldp   w10, w11, [x9, #8]
    cmp   w10, w24
    b.ne  1f
    ldp   w10, w12, [x9]
    cmp   x12, x20
    b.ne  1f
    mov   w26, w11
    add   x0, x25, x10
    mov   x1, x19
    mov   x2, x20
    bl    same
    mov   w11, w26
    cbnz  w0, 3f
1:  mov   w22, w11
    b     9b
2:  mov   x0, #-1
    b     4f
3:  mov   x0, x22
4:  mov   x1, x23
    ldp   x19, x20, [sp, #16]
    ldp   x21, x22, [sp, #32]
    ldp   x23, x24, [sp, #48]
    ldp   x25, x26, [sp, #64]
    ldr   x27, [sp, #80]
    ldp   x29, x30, [sp], #96
    ret

// dup_many(x0 list, x1 count >= 16, x2 name, x3 length, x4 frame, x5 text) -> w0 1 = the name is in the list; else it is added
//   from 16 on the keys in the list are hashes, and a table finds them
.p2align 4
dup_many:
    stp   x29, x30, [sp, #-96]!
    mov   x29, sp
    stp   x19, x20, [sp, #16]
    stp   x21, x22, [sp, #32]
    stp   x23, x24, [sp, #48]
    stp   x25, x26, [sp, #64]
    str   x27, [sp, #80]
    mov   x19, x0
    mov   x20, x1
    mov   x21, x2
    mov   x22, x3
    mov   x23, x4
    mov   x24, x5
    ldp   x25, x26, [x23, #F_ATAB]          // table, slots - 1
    cmp   x20, #16
    b.ne  2f
    mov   x27, #0
1:  add   x9, x19, x27, lsl #4
    ldp   w0, w1, [x9, #8]
    add   x0, x24, x0
    ldr   x2, [x23, #F_SEED]
    bl    hash
    add   x9, x19, x27, lsl #4
    str   x0, [x9]
    add   x27, x27, #1
    cmp   x27, #16
    b.lo  1b
    mov   x26, #31
    b     3f
2:  cmp   x26, x20, lsl #1
    b.hi  6f
3:  lsl   x26, x26, #1                      // twice as many slots; put all in again
    add   x26, x26, #1
    str   x26, [x23, #F_AMASK]
    movi  v0.2d, #0
    mov   x9, x25
    add   x10, x25, x26, lsl #2
4:  stp   q0, q0, [x9], #32
    cmp   x9, x10
    b.lo  4b
    mov   x9, #0
5:  lsl   x10, x9, #4
    ldr   x10, [x19, x10]
    add   x9, x9, #1
7:  and   x10, x10, x26
    ldr   w11, [x25, x10, lsl #2]
    cbz   w11, 8f
    add   x10, x10, #1
    b     7b
8:  str   w9, [x25, x10, lsl #2]
    cmp   x9, x20
    b.lo  5b
6:  mov   x0, x21
    mov   x1, x22
    ldr   x2, [x23, #F_SEED]
    bl    hash
    mov   x23, x0
    mov   x27, x0
1:  and   x27, x27, x26
    ldr   w9, [x25, x27, lsl #2]
    cbz   w9, 3f
    sub   w9, w9, #1
    add   x9, x19, x9, lsl #4
    ldr   x10, [x9]
    cmp   x10, x23
    b.ne  2f
    ldp   w0, w10, [x9, #8]
    cmp   x10, x22
    b.ne  2f
    add   x0, x24, x0
    mov   x1, x21
    mov   x2, x22
    bl    same
    cbnz  w0, 4f
2:  add   x27, x27, #1
    b     1b
3:  add   x9, x19, x20, lsl #4
    sub   x10, x21, x24
    str   x23, [x9]
    stp   w10, w22, [x9, #8]
    add   w10, w20, #1
    str   w10, [x25, x27, lsl #2]
    mov   w0, #0
4:  ldp   x19, x20, [sp, #16]
    ldp   x21, x22, [sp, #32]
    ldp   x23, x24, [sp, #48]
    ldp   x25, x26, [sp, #64]
    ldr   x27, [sp, #80]
    ldp   x29, x30, [sp], #96
    ret

// toc_head(x0 toc, x1 level, x2 from, x3 to, x4 text, x5 frame): "level TAB from TAB to TAB line TAB"; from and to are pointers
.p2align 4
toc_head:
    stp   x29, x30, [sp, #-64]!
    mov   x29, sp
    stp   x19, x20, [sp, #16]
    stp   x21, x22, [sp, #32]
    str   x23, [sp, #48]
    mov   x19, x0
    mov   x20, x5
    sub   x21, x2, x4
    sub   x22, x3, x4
    mov   x23, x1
    ldp   x9, x10, [x20, #F_LPOS]           // count the LF between the last line and this one
    str   x2, [x20, #F_LPOS]
    ldr   x11, [x20, #F_LINES]
    add   x11, x11, #1
    str   x11, [x20, #F_LINES]
    movi  v5.16b, #10
1:  sub   x11, x2, x9
    cmp   x11, #16
    b.lo  4f
    lsr   x11, x11, #4
    mov   x12, #255
    cmp   x11, x12
    csel  x11, x11, x12, lo
    movi  v1.2d, #0
2:  ldr   q0, [x9], #16
    cmeq  v0.16b, v0.16b, v5.16b
    sub   v1.16b, v1.16b, v0.16b
    subs  x11, x11, #1
    b.ne  2b
    uaddlv h1, v1.16b
    fmov  w11, s1
    add   x10, x10, x11
    b     1b
3:  ldrb  w11, [x9], #1
    cmp   w11, #10
    cinc  x10, x10, eq
4:  cmp   x9, x2
    b.lo  3b
    str   x10, [x20, #F_LNO]
    mov   x1, x23
    bl    dec_tab
    mov   x1, x21
    bl    dec_tab
    mov   x1, x22
    bl    dec_tab
    ldr   x1, [x20, #F_LNO]
    bl    dec_tab
    ldp   x19, x20, [sp, #16]
    ldp   x21, x22, [sp, #32]
    ldr   x23, [sp, #48]
    ldp   x29, x30, [sp], #64
    ret
dec_tab:                                    // x1 = number, x19 = arena
    stp   x29, x30, [sp, #-16]!
    mov   x29, sp
    mov   x0, x19
    bl    _out_dec
    mov   x0, x19
    adr   x1, Ltab
    mov   x2, #1
    bl    _out_put
    ldp   x29, x30, [sp], #16
    ret
Ltab: .byte 9, 0, 0, 0

// ---------------------------------------------------------------- tidy
// x19 text  x20 end  x21 nodes  x22 out arena  x23 level  x24 cls, then the number of the next node
.p2align 4
_x_tidy:
    ENTER
    mov   x19, x0
    mov   x20, x1
    mov   x22, x2
    mov   x23, x3
    mov   x0, x3
    add   x1, x1, #64
    bl    _ar_alloc
    mov   x2, x0
    mov   x0, x19
    mov   x1, x20
    mov   x3, #0
    mov   x4, x23
    mov   w5, #1
    bl    x_core
    cmn   x0, #1
    b.ne  9f
    cbnz  x1, 1f
    mov   x0, x20                           // no root
    b     9f
1:  mov   x21, x1
    add   x20, x19, x20
    mov   x23, #0
    mov   x24, #0
    movi  v16.16b, #'<'
    movi  v17.16b, #' '
    movi  v18.16b, #'>'
    ldp   x8, x7, [x22, #A_CUR]
    mov   x0, x19
Lt_next:                                    // between two nodes: only blanks up to the next '<'
    ldr   q0, [x0]
    cmeq  v1.16b, v0.16b, v16.16b
    HIT   v1, x9
    cbnz  x9, 1f
    add   x0, x0, #16
    cmp   x0, x20
    b.lo  Lt_next
    b     Lt_done
1:  ADDHIT x0, x9
    mov   x4, x23                           // level of this line
    ldrb  w9, [x0, #1]
    cmp   w9, #'/'
    b.eq  4f
    add   x9, x21, x24, lsl #4
    ldp   w10, w11, [x9]
    ldr   w12, [x9, #8]
    add   x13, x24, #1
    cmp   w10, #0
    csel  w1, w11, w10, eq
    csel  x24, x12, x13, eq
    cinc  x23, x23, ne
    add   x1, x19, x1
    b     5f
4:  sub   x23, x23, #1
    mov   x4, x23
    mov   x1, x0
6:  ldr   q0, [x1]
    cmeq  v1.16b, v0.16b, v18.16b
    HIT   v1, x9
    cbnz  x9, 7f
    add   x1, x1, #16
    b     6b
7:  ADDHIT x1, x9
    add   x1, x1, #1
5:  // copy x0 .. x1 with its indent
    mov   x9, #40
    cmp   x4, x9
    csel  x4, x4, x9, lo
    lsl   x4, x4, #1
    sub   x5, x1, x0
    add   x9, x4, x5
    add   x9, x9, #64                       // LF and the spill of both loops
    sub   x10, x7, x8
    cmp   x10, x9
    b.lo  Lt_full
    add   x9, x8, x4
2:  str   q17, [x8], #16
    cmp   x8, x9
    b.lo  2b
    mov   x8, x9
    add   x9, x9, x5
3:  ldr   q0, [x0], #16
    str   q0, [x8], #16
    cmp   x8, x9
    b.lo  3b
    mov   x0, x1
    mov   w10, #10
    strb  w10, [x9]
    add   x8, x9, #1
    b     Lt_next
Lt_full:
    bl    _ar_oom
    brk   #1
Lt_done:
    str   x8, [x22, #A_CUR]
    mov   x0, #-1
9:  LEAVE

// ---------------------------------------------------------------- HTML
//   x22 toc arena or 0   x23 level of the open heading or 0   x24 start of the text   x25 end of the title so far, x28 its start
//   x27 '<' of the open heading
.p2align 4
h_scan:
    ENTER
    mov   x19, x0
    add   x20, x0, x1
    sub   x21, x2, x0
    mov   x22, x3
    mov   x0, x4
    add   x1, x1, #64
    bl    _ar_alloc
    mov   x28, x0
    mov   x25, x0
    mov   x9, #1
    stp   x19, x9, [sp, #F_LPOS]
    str   xzr, [sp, #F_LINES]
    mov   x23, #0
    mov   x26, #-1
    mov   x27, x19
    CONSTH
    mov   x0, x19
    SKIPBOM x0, w9, w10
    b.ne  Lh_text
    str   q28, [x19, x21]
    add   x0, x0, #3
.p2align 5
Lh_text:
    mov   x24, x0
    ldrb  w9, [x0]
    cmp   w9, #'<'
    b.ne  Lh_more
    str   q28, [x0, x21]
    b     Lh_lt
Lh_more:
    str   q28, [x0, x21]
1:  ldr   q0, [x0]
    cmeq  v1.16b, v0.16b, v16.16b
    cmeq  v2.16b, v0.16b, v17.16b
    orr   v1.16b, v1.16b, v2.16b
    HIT   v1, x9
    cbnz  x9, 2f
    add   x0, x0, #16
    cmp   x0, x20
    b.lo  1b
    mov   x0, x20
    b     3f
2:  ADDHIT x0, x9
    ldrb  w9, [x0]
    cmp   w9, #'<'
    b.eq  3f
    REFH  x0, x2, x9, w10
    b.ne  4f
    add   x2, x2, #1
    PAINT x0, x2, q29, x9
4:  mov   x0, x2
    b     Lh_more
3:  cbz   x23, Lh_lt                        // in a heading: its text, each run of blanks as one, none at the start
1:  cmp   x24, x0
    b.hs  Lh_lt
    ldrb  w9, [x24], #1
    cmp   w9, #32
    b.hi  2f
    lsr   x10, x15, x9
    tbz   x10, #0, 2f
    cmp   x25, x28
    b.eq  1b
    ldurb w10, [x25, #-1]
    cmp   w10, #32
    b.eq  1b
    mov   w9, #32
2:  strb  w9, [x25], #1
    b     1b
Lh_lt:
    cmp   x0, x20
    b.hs  Lh_end
    mov   x24, x0
    mov   x1, x0
    ldrb  w9, [x0, #1]
    mov   w5, #0                            // 1 = end tag
    add   x2, x0, #1
    orr   w10, w9, #0x20
    sub   w10, w10, #'a'
    cmp   w10, #25
    b.ls  Lh_tag
    cmp   w9, #'!'
    b.eq  Lh_bang
    cmp   w9, #'?'
    b.eq  Lh_pi
    cmp   w9, #'/'
    b.ne  Lh_justlt
    add   x2, x0, #2
    cmp   x2, x20
    b.hs  Lh_justlt2
    ldrb  w9, [x2]
    mov   w5, #1
    orr   w10, w9, #0x20
    sub   w10, w10, #'a'
    cmp   w10, #25
    b.ls  Lh_tag
    cmp   w9, #'>'
    b.ne  Lh_bogus
    add   x0, x0, #3                        // "</>" is dropped
    ERRX  x1, x0, x9, w10
    b     Lh_text
Lh_justlt2:                                 // "</" at the end
    ERRX  x1, x20, x9, w10
    mov   x0, x20
    b     Lh_more
Lh_justlt:                                  // text
    ERRX  x1, x2, x9, w10
    mov   x0, x2
    b     Lh_more

// ---- tag: x1 '<'  x2 x3 name  x4 place  w5 1 = end tag  x6 length and x8 first 8 bytes of the name, lower case  others as in XML
Lh_tag:
    str   q24, [x1, x21]
    mov   x3, x2
1:  STOP  x3, v19, x9
    ldrb  w9, [x3]
    cbnz  w9, 2f
    cmp   x3, x20
    b.hs  2f
    add   x3, x3, #1                        // a NUL is a part of the name
    b     1b
2:  PAINT x2, x3, q25, x9
    sub   x6, x3, x2
    ldr   x8, [x2]
    orr   x8, x8, #0x2020202020202020
    neg   x9, x6, lsl #3
    cmp   x6, #8
    csel  x9, xzr, x9, hs
    lsl   x8, x8, x9
    lsr   x8, x8, x9
    mov   x4, x3
Lh_attr:
    ldrb  w9, [x4]
    cmp   w9, #'>'
    b.eq  Lh_gtag
    mov   x10, x4
    BLANKS x10, w9, x9, x11
    PAINT x4, x10, q28, x11
    mov   x4, x10
    cmp   w9, #'>'
    b.eq  Lh_gtag
    cmp   x10, x20
    b.hs  Lh_unfin
    cmp   w9, #'/'
    b.eq  Lh_slash
    add   x11, x10, #1                      // the first byte is always in the name, '=' and NUL too
1:  STOP  x11, v22, x9
    ldrb  w9, [x11]
    cbnz  w9, 2f
    cmp   x11, x20
    b.hs  2f
    add   x11, x11, #1
    b     1b
2:  PAINT x10, x11, q26, x9
    mov   x4, x11
    mov   x12, x11
    BLANKS x12, w9, x9, x13
    cmp   w9, #'='
    b.ne  Lh_attr
    PAINT x11, x12, q28, x9
    str   q24, [x12, x21]
    add   x4, x12, #1
    mov   x13, x4
    BLANKS x13, w9, x9, x14
    PAINT x4, x13, q28, x14
    mov   x4, x13
    mov   x16, x13
    cmp   w9, #'"'
    b.eq  Lh_quoted
    cmp   w9, #'\''
    b.eq  Lh_quoted
    cmp   w9, #'>'
    b.eq  5f
    cmp   x13, x20
    b.lo  Lh_bare
    b     Lh_unfin
5:  add   x9, x12, #1                       // "=" and no value
    ERRX  x12, x9, x10, w11
    b     Lh_gtag
Lh_bare:                                    // up to a blank or '>'
    mov   x14, x13
1:  STOP  x14, v23, x9
    ldrb  w9, [x14]
    cmp   w9, #'&'
    b.eq  3f
    cbnz  w9, 2f
    cmp   x14, x20
    b.hs  2f
    add   x14, x14, #1
    b     1b
2:  PAINT x16, x14, q27, x9
    mov   x4, x14
    b     Lh_attr
3:  REFH  x14, x12, x9, w10
    b.ne  4f
    add   x12, x12, #1
    PAINT x16, x14, q27, x9
    PAINT x14, x12, q29, x9
    mov   x16, x12
4:  mov   x14, x12
    b     1b
Lh_quoted:
    dup   v4.16b, w9
    add   x14, x13, #1
1:  ldr   q0, [x14]
    cmeq  v1.16b, v0.16b, v4.16b
    cmeq  v2.16b, v0.16b, v17.16b
    orr   v1.16b, v1.16b, v2.16b
    HIT   v1, x9
    cbnz  x9, 2f
    add   x14, x14, #16
    cmp   x14, x20
    b.lo  1b
    PAINT x16, x20, q27, x9                 // no end quote
    add   x9, x13, #1
    ERRX  x13, x9, x10, w11
    b     Lh_unfin
2:  ADDHIT x14, x9
    ldrb  w9, [x14]
    cmp   w9, #'&'
    b.eq  3f
    add   x4, x14, #1
    PAINT x16, x4, q27, x9
    b     Lh_attr
3:  REFH  x14, x12, x9, w10
    b.ne  4f
    add   x12, x12, #1
    PAINT x16, x14, q27, x9
    PAINT x14, x12, q29, x9
    mov   x16, x12
4:  mov   x14, x12
    b     1b
Lh_slash:
    ldrb  w9, [x10, #1]
    cmp   w9, #'>'
    b.ne  1f
    str   q24, [x10, x21]
    add   x0, x10, #2
    b     Lh_tagdone
1:  FIRST x10
    str   q30, [x10, x21]
    add   x4, x10, #1
    b     Lh_attr
Lh_unfin:                                   // the text ends in the tag: it is no tag
    add   x9, x1, #1
    ERRX  x1, x9, x10, w11
    mov   x0, x20
    b     Lh_text
Lh_gtag:
    str   q24, [x4, x21]
    add   x0, x4, #1
Lh_tagdone:
    cmp   x6, #2
    b.eq  Lh_heading
    cbnz  w5, Lh_text
    LA    x9, Lraws
    ldr   x10, [x9]                         // script
    cmp   x8, x10
    b.eq  Lh_script
    ldp   x10, x11, [x9, #8]                // style, title
    cmp   x8, x10
    b.eq  Lh_raw
    cmp   x8, x11
    b.eq  Lh_rcdata
    ldr   x10, [x9, #24]                    // textarea
    cmp   x8, x10
    ccmp  x6, #8, #0, eq
    b.eq  Lh_rcdata
    b     Lh_text

// ---- raw text from x0. x6 x8 = the name that ends it
.macro ISEND p, no                          // "</name" and a blank, '/' or '>' at p? Kills x9-x11
    ldrb  w9, [\p, #1]
    cmp   w9, #'/'
    b.ne  \no
    ldur  x9, [\p, #2]
    orr   x9, x9, #0x2020202020202020
    neg   x10, x6, lsl #3
    lsl   x9, x9, x10
    lsr   x9, x9, x10
    cmp   x9, x8
    b.ne  \no
    add   x9, \p, x6
    ldrb  w9, [x9, #2]
    cmp   w9, #'>'
    b.eq  Lm\@_9
    cmp   w9, #'/'
    b.eq  Lm\@_9
    cmp   w9, #32
    b.hi  \no
    lsr   x10, x15, x9
    tbz   x10, #0, \no
Lm\@_9:
.endm
Lh_raw:
Lh_rcdata:                                  // style and title, textarea; only the last two know '&'
    movi  v5.16b, #X_RAW
    mov   x16, x0
    ldr   x10, [x9, #8]
    cmp   x8, x10
    cset  w7, eq
1:  ldr   q0, [x0]
    cmeq  v1.16b, v0.16b, v16.16b
    cmeq  v2.16b, v0.16b, v17.16b
    orr   v1.16b, v1.16b, v2.16b
    HIT   v1, x9
    cbnz  x9, 2f
    add   x0, x0, #16
    cmp   x0, x20
    b.lo  1b
    mov   x0, x20
    b     Lh_rawend
2:  ADDHIT x0, x9
    ldrb  w9, [x0]
    cmp   w9, #'<'
    b.ne  4f
    ISEND x0, 3f
    b     Lh_rawend
3:  add   x0, x0, #1
    b     1b
4:  cbnz  w7, 3b
    REFH  x0, x12, x9, w10
    b.ne  5f
    add   x12, x12, #1
    PAINT x16, x0, q5, x9
    PAINT x0, x12, q29, x9
    mov   x16, x12
5:  mov   x0, x12
    b     1b
Lh_rawend:
    PAINT x16, x0, q5, x9
    b     Lh_text

// script: w7 0 plain, 1 after "<!--", 2 after "<script" in that: there "</script" only leads back to 1. "-->" leads to 0
Lh_script:
    movi  v5.16b, #X_RAW
    mov   x16, x0
    mov   w7, #0
1:  ldr   q0, [x0]
    cmeq  v1.16b, v0.16b, v16.16b
    cbz   w7, 2f
    cmeq  v2.16b, v0.16b, v18.16b
    orr   v1.16b, v1.16b, v2.16b
2:  HIT   v1, x9
    cbnz  x9, 3f
    add   x0, x0, #16
    cmp   x0, x20
    b.lo  1b
    mov   x0, x20
    b     Lh_rawend
3:  ADDHIT x0, x9
    ldrb  w9, [x0]
    cmp   w9, #'<'
    b.eq  4f
    ldurh w9, [x0, #-2]
    mov   w10, #0x2d2d
    cmp   w9, w10
    csel  w7, wzr, w7, eq
    b     Lh_step
4:  ISEND x0, 5f
    cmp   w7, #2
    b.ne  Lh_rawend
    mov   w7, #1
    b     Lh_step
5:  cbnz  w7, 6f
    ldr   w9, [x0]
    mov   w10, #0x213c                      // "<!--"
    movk  w10, #0x2d2d, lsl #16
    cmp   w9, w10
    b.ne  Lh_step
    mov   w7, #1
    add   x0, x0, #4
    b     1b
6:  cmp   w7, #1
    b.ne  Lh_step
    ldur  x9, [x0, #1]                      // "<script" and a blank, '/' or '>'
    lsr   x10, x9, #48
    orr   x9, x9, #0x2020202020202020
    and   x9, x9, #0xffffffffffff
    and   w10, w10, #0xff
    cmp   x9, x8
    b.ne  Lh_step
    cmp   w10, #'>'
    b.eq  7f
    cmp   w10, #'/'
    b.eq  7f
    cmp   w10, #32
    b.hi  Lh_step
    lsr   x9, x15, x10
    tbz   x9, #0, Lh_step
7:  mov   w7, #2
Lh_step:
    add   x0, x0, #1
    b     1b

// ---- <! <? </ and what is no tag
Lh_bang:
    ldr   x9, [x0]
    mov   w10, #0x213c                      // "<!--"
    movk  w10, #0x2d2d, lsl #16
    cmp   w9, w10
    b.eq  Lh_comment
    ldrb  w11, [x0, #8]
    orr   w11, w11, #0x20
    orr   x9, x9, #0x2020202020202020
    LA    x10, Lraws
    ldr   x10, [x10, #32]                   // "<!doctyp" with 0x20 in each byte
    cmp   x9, x10
    b.ne  Lh_bogus
    cmp   w11, #'e'
    b.ne  Lh_bogus
Lh_pi:
    movi  v5.16b, #X_DECL
    b     1f
Lh_bogus:                                   // up to the first '>'
    movi  v5.16b, #X_COMMENT
1:  add   x0, x1, #2
2:  ldr   q0, [x0]
    cmeq  v1.16b, v0.16b, v18.16b
    HIT   v1, x9
    cbnz  x9, 3f
    add   x0, x0, #16
    cmp   x0, x20
    b.lo  2b
    PAINT x1, x20, q5, x9
    add   x2, x1, #2
    ERRX  x1, x2, x9, w10
    mov   x0, x20
    b     Lh_text
3:  ADDHIT x0, x9
    add   x0, x0, #1
    PAINT x1, x0, q5, x9
    b     Lh_text

Lh_comment:                                 // ends: "-->", "--!>", and "<!-->" "<!--->"
    movi  v5.16b, #X_COMMENT
    add   x2, x0, #4
    ldrb  w9, [x2]
    cmp   w9, #'>'
    add   x0, x0, #5
    b.eq  4f
    ldrh  w9, [x2]
    mov   w10, #0x3e2d
    cmp   w9, w10
    add   x0, x0, #1
    b.eq  4f
    movi  v6.16b, #'-'
    movi  v7.16b, #'!'
1:  ldr   q0, [x0]                          // x0 = place of the '>'
    ldur  q1, [x0, #-1]
    ldur  q2, [x0, #-2]
    ldur  q3, [x0, #-3]
    cmeq  v0.16b, v0.16b, v18.16b
    cmeq  v4.16b, v1.16b, v7.16b
    cmeq  v1.16b, v1.16b, v6.16b
    cmeq  v2.16b, v2.16b, v6.16b
    cmeq  v3.16b, v3.16b, v6.16b
    and   v4.16b, v4.16b, v3.16b            // '-' '-' '!'
    orr   v1.16b, v1.16b, v4.16b
    and   v1.16b, v1.16b, v2.16b
    and   v1.16b, v1.16b, v0.16b
    HIT   v1, x9
    cbnz  x9, 2f
    add   x0, x0, #16
    cmp   x0, x20
    b.lo  1b
    mov   x0, x20
    PAINT x1, x0, q5, x9
    ERRX  x1, x2, x9, w10
    b     Lh_text
2:  ADDHIT x0, x9
    add   x9, x2, #2                        // "<!---!>": one of the two '-' is of the start mark
    cmp   x0, x9
    b.ne  3f
    ldurb w9, [x0, #-1]
    cmp   w9, #'!'
    b.ne  3f
    add   x0, x0, #1
    b     1b
3:  add   x0, x0, #1
4:  PAINT x1, x0, q5, x9
    b     Lh_text

// ---- headings. x0 = after the tag, x1 its '<', x2 its name of 2 bytes
Lh_heading:
    cbz   x22, Lh_text
    and   w9, w8, #0xff
    ldrb  w10, [x2, #1]
    sub   w10, w10, #'0'
    sub   w11, w10, #1
    cmp   w9, #'h'
    b.ne  Lh_text
    cmp   w11, #5
    b.hi  Lh_text
    str   x0, [sp, #F_SAVE]
    cbz   w5, 1f
    cmp   x10, x23
    b.ne  Lh_text
    bl    h_emit
    mov   x23, #0
    b     2f
1:  stp   x1, x10, [sp, #F_SAVE + 8]
    cbz   x23, 3f
    mov   x0, x1
    bl    h_emit
3:  ldp   x27, x23, [sp, #F_SAVE + 8]
    mov   x25, x28
2:  CONSTH
    ldr   x0, [sp, #F_SAVE]
    cbnz  x22, Lh_text
    mov   x23, #0
    b     Lh_text

// lint: returns x0, x22, x25
h_emit:                                     // the open heading ends at x0. Uses the walk's registers; x22 = 0 after the last line
    cmp   x25, x28
    b.eq  2f
    ldurb w9, [x25, #-1]
    cmp   w9, #32
    b.ne  1f
    sub   x25, x25, #1                      // no blank at the start, so the title is not empty now
1:  mov   x5, sp
    stp   x29, x30, [sp, #-16]!
    mov   x29, sp
    mov   x3, x0
    mov   x0, x22
    mov   x1, x23
    mov   x2, x27
    mov   x4, x19
    bl    toc_head
    mov   x0, x22
    mov   x1, x28
    sub   x2, x25, x28
    bl    _out_put
    mov   x0, x22
    adr   x1, Llf
    mov   x2, #1
    bl    _out_put
    ldp   x29, x30, [sp], #16
    ldr   x9, [sp, #F_LINES]
    mov   w10, #MAXLINES
    cmp   x9, x10
    csel  x22, xzr, x22, hs
2:  ret
Llf: .byte 10, 0, 0, 0

Lh_end:
    cbz   x23, 1f
    mov   x0, x20
    bl    h_emit
1:  sub   x0, x26, x19
    cmn   x26, #1
    csinv x0, x0, xzr, ne
    LEAVE

.section __TEXT,__const
// a byte is in the set if low[byte & 15] & high[byte >> 4] is not 0; the sets hold bytes 0x00-0x0f (1), 0x20-0x2f (2), 0x30-0x3f (4)
    .p2align 4
Lstops:
    .byte 1,0,2,4,0,0,0,0,0,0,0,0,0,0,0,0           // high nibble
    .byte 3,0,2,0,0,0,2,2,0,1,1,0,4,5,4,2           // XML name:       NUL TAB LF CR blank " & ' / < = >
    .byte 3,0,0,0,0,0,0,0,0,1,1,0,1,1,4,2           // HTML tag name:  NUL TAB LF FF CR blank / >
    .byte 3,0,0,0,0,0,0,0,0,1,1,0,1,5,4,2           // HTML attribute: the same and =
    .byte 3,0,0,0,0,0,2,0,0,1,1,0,1,1,4,0           // HTML bare value: NUL TAB LF FF CR blank & >
Lraws:
    .ascii "script\0\0style\0\0\0title\0\0\0textarea<!doctyp"
