// nodes.s: the tree of a JSON, XML or HTML text. Contract: FORMATS.md, "Tree". Node layout: nodes.inc
//   _n_index(x0 text, x1 len, x2 cls, w3 kind, x4 nodes arena, x5 scratch) -> x0 nodes, or -1: more than NODES_MOST or than the arena holds
//   _n_list(x0 nodes, x1 count, x2 out)            "depth\tkind\tfrom\tval\tto\tchildren\n" for each, for the tests
//   _n_level(x0 nodes, x1 count, x2 rows) -> x0    how many levels may be open so that at most x2 rows show; 256 = all
//   _n_open(x0 nodes, x1 count, w2 levels)         opens the nodes above that depth, closes the others
//   _n_rows(x0 nodes, x1 count, x2 u32 array) -> x0 rows: the nodes that show
//   _n_at(x0 nodes, x1 count, w2 offset) -> x0     last node that starts at or before the offset, 0 if there is none
//
// The colours of _f_scan are the tokenizer: a "<" of class Punct starts a tag, a "<" in a string does not. JSON and XML must be
// well formed (scan gave -1). HTML may be anything: void elements, end tags that may be left out and wrong end tags are known here.
// No recursion: the way back up is D_UP. Each byte is read a fixed number of times.
.include "defs.inc"
.include "nodes.inc"
.section __TEXT,__text,regular,pure_instructions
.globl _n_index, _n_list, _n_level, _n_open, _n_rows, _n_at
// lint: global x10-x15, x19-x28

.set BUCKETS, 4096
.set CLIMB, 1000                            // an end tag looks this far up for its element
.set CLIMB_LATE, 16                         // and this far once MISSES of them found nothing: a hostile text
.set MISSES, 20000
// own bits of an HTML element, and what a start tag closes
.set H_P, 1
.set H_LI, 2
.set H_DT, 4
.set H_OPT, 8
.set H_OPTG, 16
.set H_CELL, 32
.set H_TR, 64
.set H_SEC, 128
.set H_HEAD, 256
.set H_COL, 512
.set H_TABLE, 1024
.set H_VOID, 0x8000

//   x10 place  x12 key start  x13 key end  w14 1 = a key waits
//   x19 text  x20 end  x21 cls - text  x22 nodes  x23 count  x24 open node or -1  x25 most nodes  x26 1 = HTML  x27 hash counts
//   markup: w15 end tags that may still miss

.macro ENTER
    stp   x29, x30, [sp, #-96]!
    mov   x29, sp
    stp   x19, x20, [sp, #16]
    stp   x21, x22, [sp, #32]
    stp   x23, x24, [sp, #48]
    stp   x25, x26, [sp, #64]
    stp   x27, x28, [sp, #80]
.endm
.macro LEAVE
    ldp   x19, x20, [sp, #16]
    ldp   x21, x22, [sp, #32]
    ldp   x23, x24, [sp, #48]
    ldp   x25, x26, [sp, #64]
    ldp   x27, x28, [sp, #80]
    ldp   x29, x30, [sp], #96
    ret
.endm

// new(w0 start, w1 kind and flags) -> x2 node. Kills x1-x7
.p2align 4
new:
    cmp   x23, x25
    b.hs  Lfull
    add   x2, x22, x23, lsl #D_SHIFT
    add   x23, x23, #1
    mov   w3, #0
    mov   w5, #0
    tbnz  w24, #31, 1f
    add   x4, x22, x24, lsl #D_SHIFT
    ldp   w5, w3, [x4, #D_COUNT]
    add   w6, w5, #1
    str   w6, [x4, #D_COUNT]
    and   w7, w3, #15
    cmp   w7, #DK_ARR
    orr   w6, w1, #DI_ITEM
    csel  w1, w6, w1, eq
    lsr   w3, w3, #24
    cmp   w3, #255
    cinc  w3, w3, lo
1:  orr   w1, w1, w3, lsl #24
    stp   w0, w0, [x2]
    stp   w0, w23, [x2, #D_TO]
    stp   w24, w5, [x2, #D_UP]
    stp   wzr, w1, [x2, #D_COUNT]
    ret

.p2align 4
_n_index:
    ENTER
    mov   x19, x0
    add   x20, x0, x1
    sub   x21, x2, x0
    mov   x28, x4
    ldr   x22, [x4]
    ldr   x25, [x4, #A_LIMIT]
    sub   x25, x25, x22
    lsr   x25, x25, #D_SHIFT
    mov   x9, #NODES_MOST
    cmp   x25, x9
    csel  x25, x25, x9, lo
    mov   x23, #0
    mov   w24, #-1
    mov   x10, x0
    mov   w14, #0
    ldr   w9, [x0]                          // BOM
    and   w9, w9, #0xffffff
    mov   w11, #0xbbef
    movk  w11, #0xbf, lsl #16
    cmp   w9, w11
    b.ne  1f
    add   x10, x10, #3
1:  cmp   w3, #FT_JSON
    b.ne  Lmarkup

// ---------------------------------------------------------------- JSON
.p2align 4
Lj: cmp   x10, x20
    b.hs  Ldone
    ldrb  w8, [x10, x21]
    cmp   w8, #X_PUNCT
    b.eq  Lj_punct
    b.lo  Lj_skip                           // a blank
    cmp   w8, #X_KEY
    b.eq  Lj_key
    cmp   w8, #X_STRING
    b.eq  Lj_string
    cmp   w8, #X_WORD
    b.hi  Lj_skip                           // a comment
    mov   w1, #DK_VAL                       // a number or a word: as far as its class goes
    bl    value
1:  add   x10, x10, #1
    cmp   x10, x20
    b.hs  2f
    ldrb  w9, [x10, x21]
    cmp   w9, w8
    b.eq  1b
2:  sub   x9, x10, x19
    str   w9, [x2, #D_TO]
    b     Lj
Lj_skip:
    add   x10, x10, #1
    b     Lj
Lj_punct:
    ldrb  w9, [x10]
    cmp   w9, #'{'
    b.eq  1f
    cmp   w9, #'['
    b.eq  2f
    cmp   w9, #'}'
    mov   w11, #']'
    ccmp  w9, w11, #4, ne
    b.ne  Lj_skip                           // "," and ":"
    add   x10, x10, #1
    tbnz  w24, #31, Lj
    sub   x9, x10, x19
    add   x2, x22, x24, lsl #D_SHIFT
    stp   w9, w23, [x2, #D_TO]
    ldr   w24, [x2, #D_UP]
    b     Lj
1:  mov   w1, #DK_OBJ
    b     3f
2:  mov   w1, #DK_ARR
3:  bl    value
    sub   w24, w23, #1
    b     Lj_skip
Lj_key:
    sub   x12, x10, x19
    bl    string
    sub   x13, x10, x19
    mov   w14, #1
    b     Lj
Lj_string:
    mov   w1, #DK_VAL
    bl    value
    bl    string
    sub   x9, x10, x19
    str   w9, [x2, #D_TO]
    b     Lj

value:                                      // (w1 kind; x10 place) -> x2 node, with the key that waits
    mov   x15, x30
    sub   x11, x10, x19
    cmp   w14, #0
    csel  w0, w12, w11, ne
    orr   w9, w1, #DI_KEY
    csel  w1, w9, w1, ne
    bl    new
    str   w11, [x2, #D_VAL]
    cbz   w14, 1f
    str   w13, [x2, #D_ORD]
    mov   w14, #0
1:  ret   x15

// string(x10 at the quote) -> x10 after the end quote. Keeps x2
.p2align 4
string:
    movi  v2.16b, #'"'
    movi  v3.16b, #92
    add   x10, x10, #1
1:  cmp   x10, x20
    b.hs  8f
    ldr   q0, [x10]
    cmeq  v1.16b, v0.16b, v2.16b
    cmeq  v0.16b, v0.16b, v3.16b
    orr   v0.16b, v0.16b, v1.16b
    shrn  v0.8b, v0.8h, #4
    fmov  x9, d0
    cbnz  x9, 2f
    add   x10, x10, #16
    b     1b
2:  rbit  x9, x9
    clz   x9, x9
    add   x10, x10, x9, lsr #2
    ldrb  w9, [x10], #1
    cmp   w9, #'"'
    b.eq  9f
    add   x10, x10, #1                      // the byte after a backslash
    b     1b
8:  mov   x10, x20
9:  ret

// ---------------------------------------------------------------- XML and HTML
Lmarkup:
    cmp   w3, #FT_HTML
    cset  w26, eq
    mov   x0, x5
    mov   x1, #4*BUCKETS
    bl    _ar_alloc
    mov   x27, x0
    mov   w1, #0
    mov   x2, #4*BUCKETS
    bl    _memset                           // x10 is a new cursor after this call
    mov   x10, x19
    ldr   w9, [x19]
    and   w9, w9, #0xffffff
    mov   w11, #0xbbef
    movk  w11, #0xbf, lsl #16
    cmp   w9, w11
    b.ne  1f
    add   x10, x10, #3
1:  mov   w15, #MISSES
    LA    x9, Lsets
    ldr   q6, [x9, x26, lsl #4]             // classes that a "<" outside text has
    ldr   q7, [x9, #32]                     // Punct alone
.p2align 4
Lm: cmp   x10, x20
    b.hs  Lm_end
    ldrb  w8, [x10, x21]
    ldrb  w9, [x10]
    cmp   w9, #'<'
    b.ne  Lm_text
    cmp   w8, #X_PUNCT
    b.eq  Lm_tag
    cmp   w8, #X_COMMENT
    ccmp  w8, #X_DECL, #4, ne
    b.eq  Lm_note
    cmp   w8, #X_RAW
    ccmp  w26, #0, #0, eq
    b.eq  Lm_note

Lm_text:
    mov   x11, x10                          // first byte
    add   x10, x10, #1
    mov   w0, #'<'
    mov   v5.16b, v6.16b
    bl    seek
    mov   x12, x10
1:  cmp   x11, x12
    b.hs  Lm
    ldrb  w9, [x11]
    cmp   w9, #32
    b.hi  2f
    add   x11, x11, #1
    b     1b
2:  ldurb w9, [x12, #-1]
    cmp   w9, #32
    b.hi  3f
    sub   x12, x12, #1
    b     2b
3:  sub   x0, x11, x19
    mov   w1, #DK_TEXT
    bl    new
    sub   x9, x12, x19
    str   w9, [x2, #D_TO]
    b     Lm

// comment, declaration, CDATA. The run of the class can hold more than one of them
Lm_note:
    sub   x0, x10, x19
    mov   w1, #DK_NOTE
    mov   w9, #DK_TEXT
    cmp   w8, #X_RAW
    csel  w1, w9, w1, eq
    bl    new
    ldr   w11, [x10]                        // how it starts
    add   x12, x10, #4                      // "-->" may share its "--" with "<!--"
    dup   v4.16b, w8
    movi  v3.16b, #'>'
    add   x10, x10, #1
1:  cmp   x10, x20
    b.hs  8f
    ldr   q0, [x10]
    ldr   q1, [x10, x21]
    cmeq  v0.16b, v0.16b, v3.16b
    cmeq  v1.16b, v1.16b, v4.16b
    orn   v0.16b, v0.16b, v1.16b            // a ">", or another class
    shrn  v0.8b, v0.8h, #4
    fmov  x9, d0
    cbnz  x9, 2f
    add   x10, x10, #16
    b     1b
2:  rbit  x9, x9
    clz   x9, x9
    add   x10, x10, x9, lsr #2
    cmp   x10, x20
    b.hs  8f
    ldrb  w9, [x10, x21]
    cmp   w9, w8
    b.ne  9f
    add   x10, x10, #1                      // after the ">": is it the end?
    ldurh w9, [x10, #-3]                    // the two bytes before it
    cmp   w8, #X_RAW
    b.eq  4f
    cmp   w8, #X_DECL
    b.eq  5f
    mov   w13, #0x213c                      // "<!--"
    movk  w13, #0x2d2d, lsl #16
    cmp   w11, w13
    b.ne  9f                                // <!x> ends at the first
    cmp   x10, x12
    b.ls  1b
    mov   w13, #0x2d2d
    cmp   w9, w13
    b.eq  9f
    mov   w13, #0x212d                      // "--!>"
    cmp   w9, w13
    b.ne  1b
    ldurb w9, [x10, #-4]
    cmp   w9, #'-'
    b.ne  1b
    b     9f
4:  mov   w13, #0x5d5d                      // "]]>"
    cmp   w9, w13
    b.ne  1b
    b     9f
5:  cbnz  w26, 9f
    ubfx  w13, w11, #8, #8
    cmp   w13, #'?'
    b.ne  Lm_doctype
    lsr   w9, w9, #8
    cmp   w9, #'?'
    b.ne  1b
    b     9f
8:  mov   x10, x20
9:  sub   x9, x10, x19
    str   w9, [x2, #D_TO]
    b     Lm

// a DOCTYPE of XML ends at the first ">" outside quotes, its [ ] and the comments and instructions in there
Lm_doctype:
    ldr   w9, [x2]
    add   x10, x19, x9
    add   x10, x10, #2
    mov   w6, #0                            // the quote that is open
    mov   w7, #0                            // 1 = between [ and ]
1:  cmp   x10, x20
    b.hs  8b
    ldrb  w9, [x10], #1
    cbz   w6, 2f
    cmp   w9, w6
    csel  w6, wzr, w6, eq
    b     1b
2:  cmp   w9, #'"'
    mov   w13, #39
    ccmp  w9, w13, #4, ne
    csel  w6, w9, w6, eq
    b.eq  1b
    cmp   w9, #'['
    csinc w7, w7, wzr, ne
    cmp   w9, #']'
    csel  w7, wzr, w7, eq
    cmp   w9, #'>'
    ccmp  w7, #0, #0, eq
    b.eq  9b
    cmp   w9, #'<'
    b.ne  1b
    ldr   w9, [x10]
    and   w9, w9, #0xffffff
    mov   w13, #0x2d21                      // "!--"
    movk  w13, #0x2d, lsl #16
    cmp   w9, w13
    b.eq  4f
    and   w9, w9, #0xff
    cmp   w9, #'?'
    b.ne  1b
3:  add   x10, x10, #1                      // to "?>"
    cmp   x10, x20
    b.hs  8b
    ldurh w9, [x10, #-1]
    mov   w13, #0x3e3f
    cmp   w9, w13
    b.ne  3b
    add   x10, x10, #1
    b     1b
4:  add   x10, x10, #3
5:  cmp   x10, x20                          // to "-->"
    b.hs  8b
    ldr   w9, [x10], #1
    and   w9, w9, #0xffffff
    mov   w13, #0x2d2d
    movk  w13, #0x3e, lsl #16
    cmp   w9, w13
    b.ne  5b
    add   x10, x10, #2
    b     1b

Lm_tag:
    mov   x11, x10
    add   x10, x10, #1
    mov   w0, #'>'
    mov   v5.16b, v7.16b
    bl    seek                              // x10 = the ">" of the tag
    cmp   x10, x20
    cinc  x10, x10, lo
    ldrb  w9, [x11, #1]
    cmp   w9, #'/'
    b.eq  Lm_close
    mov   w14, #0                           // own bits
    cbz   w26, 5f
    add   x0, x11, #1
    bl    name                              // w12 hash, x3 length
    bl    look
    cbz   w13, 5f
3:  tbnz  w24, #31, 5f                      // <li> ends an open <li>, and so on
    add   x2, x22, x24, lsl #D_SHIFT
    ldr   w9, [x2, #D_INFO]
    tst   w13, w9, lsr #8
    b.eq  5f
    sub   x0, x11, x19
    bl    shut
    b     3b
5:  sub   x0, x11, x19
    mov   w1, #DK_ELEM
    bl    new
    sub   x9, x10, x19
    stp   w9, w9, [x2, #D_VAL]
    str   w12, [x2, #D_ORD]
    ldr   w9, [x2, #D_INFO]
    and   w5, w14, #0x7fff
    orr   w9, w9, w5, lsl #8
    str   w9, [x2, #D_INFO]
    tbnz  w14, #15, Lm                      // void
    ldurb w9, [x10, #-2]                    // "/>"
    add   x5, x10, x21
    ldurb w5, [x5, #-2]
    cmp   w9, #'/'
    ccmp  w5, #X_PUNCT, #0, eq
    b.eq  Lm
    sub   w24, w23, #1
    cbz   w26, Lm
    and   w9, w12, #(BUCKETS - 1)
    ldr   w5, [x27, x9, lsl #2]
    add   w5, w5, #1
    str   w5, [x27, x9, lsl #2]
    b     Lm

Lm_close:
    tbnz  w24, #31, Lm
    cbz   w26, 4f                           // XML: it is the right one
    add   x0, x11, #2
    bl    name
    and   w9, w12, #(BUCKETS - 1)
    ldr   w9, [x27, x9, lsl #2]
    cbz   w9, Lm                            // nothing with that name is open
    add   x2, x22, x24, lsl #D_SHIFT
    ldr   w9, [x2, #D_ORD]
    cmp   w9, w12
    b.eq  4f                                // most of the time: the innermost one
    bl    look
    mov   w5, #H_CELL | H_TABLE
    lsl   w5, w5, #8                        // a table ends the search, and a cell too, but not for the tags of a table
    mov   w6, #H_TABLE << 8
    mov   w7, #H_CELL | H_TR | H_SEC | H_COL | H_TABLE
    tst   w14, w7
    csel  w5, w5, w6, eq
    mov   w4, #CLIMB
    mov   w7, #CLIMB_LATE
    cmp   w15, #0
    csel  w4, w4, w7, ne
    mov   w3, w24
1:  add   x2, x22, x3, lsl #D_SHIFT
    ldr   w9, [x2, #D_ORD]
    cmp   w9, w12
    b.eq  2f
    ldr   w9, [x2, #D_INFO]
    tst   w9, w5
    b.ne  11f
    ldr   w3, [x2, #D_UP]
    tbnz  w3, #31, 11f
    subs  w4, w4, #1
    b.ne  1b
11: cmp   w15, #0
    cset  w9, ne
    sub   w15, w15, w9
    b     Lm
2:  mov   w13, w3
3:  cmp   w24, w13
    b.eq  4f
    sub   x0, x11, x19                      // what is open in it ends where the end tag starts
    bl    shut
    b     3b
4:  sub   x0, x10, x19
    bl    shut
    b     Lm
Lm_end:
    tbnz  w24, #31, Ldone
    sub   x0, x20, x19
    bl    shut
    b     Lm_end

// shut(w0 end): the open node ends. An element that holds one text and nothing else takes it in: one row. Kills x2-x7, x9
shut:
    add   x2, x22, x24, lsl #D_SHIFT
    add   w3, w24, #2
    ldr   w4, [x2, #D_COUNT]
    cmp   w4, #1
    ccmp  w3, w23, #0, eq
    b.ne  1f
    ldr   w5, [x2, #(1 << D_SHIFT) + D_INFO]
    and   w5, w5, #15
    cmp   w5, #DK_TEXT
    b.ne  1f
    sub   x23, x23, #1
    str   wzr, [x2, #D_COUNT]
1:  stp   w0, w23, [x2, #D_TO]
    cbz   w26, 2f
    ldr   w5, [x2, #D_ORD]
    and   w5, w5, #(BUCKETS - 1)
    ldr   w6, [x27, x5, lsl #2]
    sub   w6, w6, #1
    str   w6, [x27, x5, lsl #2]
2:  ldr   w24, [x2, #D_UP]
    ret

// look(x0 name, x3 its length) -> w14 own bits, w13 what its start tag closes; both 0 if Lnames has it not. Kills x4-x7
look:
    ldr   x4, [x0]
    orr   x4, x4, #0x2020202020202020
    mov   x5, #8
    subs  x5, x5, x3
    b.ls  1f
    lsl   x5, x5, #3
    lsl   x4, x4, x5
    lsr   x4, x4, x5
1:  LA    x6, Lnames
    mov   w14, #0
    mov   w13, #0
2:  ldr   x7, [x6], #16
    cbz   x7, 9f
    cmp   x7, x4
    b.ne  2b
    ldurh w7, [x6, #-8]
    cmp   w7, w3
    b.ne  2b
    ldurh w14, [x6, #-6]
    ldurh w13, [x6, #-4]
9:  ret

// name(x0 its first byte) -> w12 hash of it in lower case, x3 length. Stops at a blank, "/", ">" or the end
name:
    mov   w12, #0x9dc5
    movk  w12, #0x811c, lsl #16
    mov   w7, #0x193
    movk  w7, #0x100, lsl #16
    mov   x3, #0
1:  add   x9, x0, x3
    cmp   x9, x20
    b.hs  9f
    ldrb  w9, [x9]
    cmp   w9, #32
    b.ls  9f
    cmp   w9, #'/'
    b.eq  9f
    cmp   w9, #'>'
    b.eq  9f
    sub   w5, w9, #'A'
    cmp   w5, #26
    add   w5, w9, #32
    csel  w9, w5, w9, lo
    eor   w12, w12, w9
    mul   w12, w12, w7
    add   x3, x3, #1
    b     1b
9:  ret

// seek(x10 from, w0 byte, v5 set of classes) -> x10 the next such byte in one of them, or the end. Keeps all but x9, v0-v3
.p2align 4
seek:
    dup   v3.16b, w0
1:  cmp   x10, x20
    b.hs  8f
    ldr   q0, [x10]
    ldr   q1, [x10, x21]
    cmeq  v0.16b, v0.16b, v3.16b
    tbl   v1.16b, {v5.16b}, v1.16b
    and   v0.16b, v0.16b, v1.16b
    shrn  v0.8b, v0.8h, #4
    fmov  x9, d0
    cbnz  x9, 2f
    add   x10, x10, #16
    b     1b
2:  rbit  x9, x9
    clz   x9, x9
    add   x10, x10, x9, lsr #2
    cmp   x10, x20
    b.lo  9f
8:  mov   x10, x20
9:  ret

Lfull:
    mov   x0, #-1
    LEAVE
Ldone:
    add   x9, x22, x23, lsl #D_SHIFT
    str   x9, [x28, #A_CUR]
    mov   x0, x23
    LEAVE

// ---------------------------------------------------------------- what shows
_n_level:
    sub   sp, sp, #1024                     // nodes of each depth
    mov   x3, #0
1:  add   x4, sp, x3
    stp   xzr, xzr, [x4]
    add   x3, x3, #16
    cmp   x3, #1024
    b.lo  1b
    mov   x3, #0
2:  cmp   x3, x1
    b.hs  3f
    add   x4, x0, x3, lsl #D_SHIFT
    ldrb  w4, [x4, #D_INFO + 3]
    ldr   w5, [sp, x4, lsl #2]
    add   w5, w5, #1
    str   w5, [sp, x4, lsl #2]
    add   x3, x3, #1
    b     2b
3:  mov   x0, #0                            // depths that fit
    mov   x4, #0
4:  ldr   w5, [sp, x0, lsl #2]
    add   x4, x4, x5
    cmp   x4, x2
    b.hi  5f
    add   x0, x0, #1
    cmp   x0, #256
    b.lo  4b
    b     6f
5:  ldr   w5, [sp]                          // one root is open in any case
    cmp   w5, #1
    cset  x5, eq
    cmp   x0, #0
    csetm x4, ne
    add   x0, x0, x4                        // the deepest of them shows, closed
    cmp   x0, x5
    csel  x0, x0, x5, hs
6:  add   sp, sp, #1024
    ret

_n_open:
1:  cbz   x1, 9f
    ldp   w3, w4, [x0, #D_COUNT]
    lsr   w5, w4, #24
    and   w4, w4, #~DI_OPEN
    orr   w6, w4, #DI_OPEN
    cmp   w3, #0
    ccmp  w5, w2, #2, ne
    csel  w4, w6, w4, lo
    str   w4, [x0, #D_INFO]
    add   x0, x0, #1 << D_SHIFT
    sub   x1, x1, #1
    b     1b
9:  ret

.p2align 4
_n_rows:
    mov   x3, #0
    mov   x4, x2
1:  cmp   x3, x1
    b.hs  2f
    str   w3, [x4], #4
    add   x5, x0, x3, lsl #D_SHIFT
    ldr   w6, [x5, #D_END]
    ldr   w7, [x5, #D_INFO]
    add   x3, x3, #1
    tst   w7, #DI_OPEN
    csel  x3, x3, x6, ne
    b     1b
2:  sub   x0, x4, x2
    lsr   x0, x0, #2
    ret

_n_at:
    mov   x3, #0
1:  add   x4, x3, #1
    cmp   x4, x1
    b.hs  2f
    add   x4, x3, x1
    lsr   x4, x4, #1
    lsl   x5, x4, #D_SHIFT
    ldr   w5, [x0, x5]
    cmp   w5, w2
    csel  x3, x4, x3, ls
    csel  x1, x1, x4, ls
    b     1b
2:  mov   x0, x3
    ret

_n_list:
    ENTER
    mov   x19, x0
    add   x20, x0, x1, lsl #D_SHIFT
    mov   x21, x2
1:  cmp   x19, x20
    b.hs  9f
    ldr   w9, [x19, #D_INFO]
    lsr   w1, w9, #24
    mov   w2, #9
    bl    number
    ldr   w9, [x19, #D_INFO]
    and   w1, w9, #15
    bl    number
    ldr   w1, [x19, #D_FROM]
    bl    number
    ldr   w1, [x19, #D_VAL]
    bl    number
    ldr   w1, [x19, #D_TO]
    bl    number
    ldr   w1, [x19, #D_COUNT]
    bl    number
    ldr   x9, [x21, #A_CUR]                 // the last TAB is a LF
    mov   w10, #10
    sturb w10, [x9, #-1]
    add   x19, x19, #1 << D_SHIFT
    b     1b
9:  LEAVE
number:                                     // (w1; x21 out) digits and a TAB
    stp   x29, x30, [sp, #-16]!
    mov   x29, sp
    mov   x0, x21
    bl    _out_dec
    mov   x0, x21
    adr   x1, Ltab
    mov   x2, #1
    bl    _out_put
    ldp   x29, x30, [sp], #16
    ret
Ltab: .byte 9, 0, 0, 0

.section __TEXT,__const
    .p2align 4
Lsets:                                      // by class. XML: Punct, Comment, Decl, Raw. HTML: a "<" of class Raw is text
    .byte 0, 255, 0, 0, 0, 0, 255, 0, 0, 0, 255, 255, 0, 0, 0, 0
    .byte 0, 255, 0, 0, 0, 0, 255, 0, 0, 0, 255, 0, 0, 0, 0, 0
    .byte 0, 255, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
.macro EL name, own, ends                   // first 8 bytes, length, own bits, bits of the open elements that it closes
1:  .ascii "\name"
2:  .space 8 - (2b - 1b)
    .short 2b - 1b, \own, \ends, 0
.endm
.macro ELONG name, len, own, ends
    .ascii "\name"
    .short \len, \own, \ends, 0
.endm
    .p2align 3
Lnames:
.irp n, "br", "img", "input", "meta", "link", "hr", "wbr", "source", "area", "base", "col", "embed", "track", "param"
    .ifc "\n","hr"
    EL "\n", H_VOID, H_P
    .else
    EL "\n", H_VOID, 0
    .endif
.endr
    EL "p", H_P, H_P
    EL "li", H_LI, H_P|H_LI
    EL "td", H_CELL, H_P|H_CELL
    EL "th", H_CELL, H_P|H_CELL
    EL "tr", H_TR, H_P|H_CELL|H_TR|H_COL
    EL "dt", H_DT, H_P|H_DT
    EL "dd", H_DT, H_P|H_DT
    EL "option", H_OPT, H_OPT
    EL "optgroup", H_OPTG, H_OPT|H_OPTG
    EL "thead", H_SEC, H_P|H_CELL|H_TR|H_SEC|H_COL
    EL "tbody", H_SEC, H_P|H_CELL|H_TR|H_SEC|H_COL
    EL "tfoot", H_SEC, H_P|H_CELL|H_TR|H_SEC|H_COL
    EL "table", H_TABLE, H_P
    EL "caption", H_COL, 0
    EL "colgroup", H_COL, H_COL
    EL "head", H_HEAD, 0
    EL "body", 0, H_HEAD
.irp n, "div", "ul", "ol", "dl", "h1", "h2", "h3", "h4", "h5", "h6", "pre", "form", "section", "article", "aside", "header", "footer", "nav", "main", "figure", "address", "fieldset", "details", "menu"
    EL "\n", 0, H_P
.endr
    ELONG "blockquo", 10, 0, H_P
    ELONG "figcapti", 10, 0, H_P
    .quad 0, 0
