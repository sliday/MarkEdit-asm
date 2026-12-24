// inline.s: inline half of the Markdown parser (@lezer/markdown 1.8.3 + GFM, Subscript, Superscript, Emoji).
//   _md_inline(x0 content, x1 len, x2 base, x3 node arena, x4 scratch arena, x5 marks, x6 markCount)
//   _md_inline_cell(same)   the same for a table cell, which sits two levels deeper in lezer's tree (see Lw_deep)
//
// Shape of the work
//   1. A NEON classifier turns 64 bytes into a 64-bit event mask. Plain text costs nothing more. Events are the bytes
//      that can start or finish a token:  \ & ` < * _ ~ [ ] ^ : @  plus "space before newline" and "ww".
//      The reference tries every parser at every position; a token that starts on a plain letter (www. http: mailto:
//      xmpp: a@b.c) or on '!' or on a run of spaces is found here from a rarer byte inside it, by looking back,
//      never before x21, the end of the last token.
//   2. Tokens become 16-byte records P (from, to, kind, n) in document order. Emphasis runs become records D that
//      point into P's order; closing and opening matches are groups G. Nothing is ever inserted in the middle.
//   3. One pass over P writes the nodes in pre-order, fills `end`, and merges the block marks.
// Memory: P grows up from scratch.cur, D+G grow down from scratch.limit; scratch.cur itself is not moved.
//   P record  16: u32 from, to, kind, n        n = nodes in this token when it is written (parent first)
//      kind K_*: written as is.  PK_DELIM: n = D id.  PK_CLOSE: from = to = end of link, n = P id of its opener.
//      PK_LINK / PK_IMAGE: opener without a partner: to = S depth, n = previous opener. +2 when matched: to = end.
//   D record  48: +0 u32 from, to (what is left)  +8 u8 type, side, size mod 3  +12 u32 first group as opener
//      +16 u32 first group as closer, +20 u32 how many  +24 u32 S slot
//      +32 G: u32 m (characters used), next group of the same opener, node index of its outermost node
//   D ids count from 1; record = Dtop - id*48. S (stack of pending D ids) lives in the slot fields: S[k] in record k+1.
// Registers in the token loop
//   x19 text  x20 len  x21 end of last token  x22 event mask  x23 offset of the mask  x24 P cursor
//   x25 Dtop  x26 lowest D record  x27 S depth  x28 Lcls  x9 offset of this event  v16-v21 classifier constants
//   Above Dtop: two tables of TAB u32 that only odd input touches (last run of n backticks; unpaired "(" by depth).
//   text[len] is 0 here, so forward scans stop there; a 0 inside the text is told apart by its offset.
.include "defs.inc"

.set PK_DELIM, 64
.set PK_CLOSE, 65
.set PK_LINK,  66
.set PK_IMAGE, 67
.set DS, 48
.set TAB, 16384

// class bits of Lcls
.set C_WORD, 0              // [A-Za-z0-9_]
.set C_LOC, 1               // [\w.+-]
.set C_ALNUM, 2
.set C_ALPHA, 3
.set C_PUNCT, 4             // ASCII punctuation = escapable
.set C_WS, 5                // ASCII \s
.set C_MAIL, 6              // local part of <a@b>
.set C_DOM, 7               // [\w-]
.set C_ATTR, 8              // [\w-.:]
.set C_ATTR0, 9             // [A-Za-z:_]
.set C_DOT, 10              // [\w.-]
.set C_VSTOP, 11            // may end an unquoted attribute value
.set C_USTOP, 12            // may end a URL: \s < > 0
.set C_SP4, 13              // space tab lf cr
.set C_ULEAD, 14            // may start a non-ASCII \s
.set C_LSTOP, 15            // SP4 ( ) \ 0

// frame
.set F_BASE, 0
.set F_NODES, 8
.set F_MARKS, 16
.set F_NMARKS, 24
.set F_PBASE, 32
.set F_DCNT, 40             // u32
.set F_GCNT, 44             // u32
.set F_LTOP, 48             // u32 P id of the last pending link or image opener
.set F_LDEAD, 52            // u32 link openers with a lower id are invalid (no link in a link)
.set F_FLAGS, 56            // u32
.set F_RUN, 64              // [\w.+-] run known to reach here
.set F_BADDOM, 72           // a URL whose host starts at or before this fails
.set F_UMEMO, 80            // u64 s, e: from s..e the next \s or > is at e
.set F_PMEMO, 96            // u64 s, e: from s..e the next \s or < is at e
.set F_DMEMO, 112           // u64 s, e: a bare link destination from s ran to e with no unpaired )
.set F_BOT, 128             // 18 x u32 openers_bottom
.set F_LINK, 208            // the opener's id and record while its content resolves
.set F_DOPEN, 224           // u32 cursor and end in the table of unpaired ( of s..e; end = 0: no ) at all
.set F_DEPTH, 232           // u32 first level whose long nodes lose their inner structure
.set F_TEXT, 240
.set F_SIZE, 256

.set NO_GT, 0               // flag bits: "not in the rest of the text"
.set NO_COMMENT, 1
.set NO_PI, 2
.set NO_CDATA, 3
.set NO_TPAREN, 4
.set TICKS, 5                // the table of backtick runs is filled

.section __TEXT,__const
.include "inline_tab.s"
.set O_STAR, 512
.set O_UNDER, 528
.set O_PAGE, 544
.set O_MASK, 1568
.p2align 4
Lnib:                       // special byte = Lnib_hi[high nibble] & Lnib_lo[low nibble]
    .byte 0,0,1,2,4,8,16,32, 0,0,0,0,0,0,0,0
    .byte 20,0,0,0,0,0,1,0, 0,0,3,8,10,8,40,8

.section __TEXT,__text,regular,pure_instructions
.build_version macos, 14, 0
.globl _md_inline, _md_inline_cell

// class bits of text[\off] -> w\n
.macro CLS n, off
    ldrb  w\n, [x19, \off]
    ldrh  w\n, [x28, x\n, lsl #1]
.endm
// advance \p over the bytes that have class bit \bit; kills x16
.macro RUN p, bit
    sub   \p, \p, #1
Lrun\@:
    add   \p, \p, #1
    CLS   16, \p
    tbnz  w16, #\bit, Lrun\@
.endm
// advance \p over JavaScript \s; kills x0 x16 x17
.macro RUNWS p
    b     Lws\@
Lwn\@:
    add   \p, \p, #1
Lws\@:
    CLS   16, \p
    tbnz  w16, #C_WS, Lwn\@
    tbz   w16, #C_ULEAD, Lwe\@
    mov   x0, \p
    bl    Luws
    add   \p, \p, x0
    cbnz  x0, Lws\@
Lwe\@:
.endm
// P record from two w registers
.macro PUT f, t, kind, n, tmp1, tmp2
    mov   \tmp1, #\kind
    mov   \tmp2, #\n
    stp   \f, \t, [x24]
    stp   \tmp1, \tmp2, [x24, #8]
    add   x24, x24, #16
.endm
// address of D record / S slot record
.macro DREC p, id, tmp
    add   \tmp, \id, \id, lsl #1
    sub   \p, x25, \tmp, lsl #4
.endm
.macro SLOT p, k, tmp
    add   \tmp, \k, \k, lsl #1
    sub   \p, x25, \tmp, lsl #4
    sub   \p, \p, #DS
.endm

// one vector of the classifier: a = 16 bytes, n = the 16 bytes one further; result in a (non-zero = event)
.macro CLASS1 a, n
    ushr  v25.16b, \a\().16b, #4
    and   v26.16b, \a\().16b, v16.16b
    tbl   v25.16b, {v17.16b}, v25.16b
    tbl   v26.16b, {v18.16b}, v26.16b
    and   v25.16b, v25.16b, v26.16b
    cmeq  v26.16b, \a\().16b, v19.16b
    cmeq  v27.16b, \n\().16b, v20.16b
    and   v26.16b, v26.16b, v27.16b
    cmeq  v27.16b, \a\().16b, v21.16b
    cmeq  v28.16b, \n\().16b, v21.16b
    and   v27.16b, v27.16b, v28.16b
    orr   v25.16b, v25.16b, v26.16b
    orr   v25.16b, v25.16b, v27.16b
    cmtst \a\().16b, v25.16b, v25.16b
    and   \a\().16b, \a\().16b, v22.16b
.endm
// events of text[off .. off+64) below len -> mask; kills x16 x17
.macro EVENTS text, off, len, mask
    add   x16, \text, \off
    ldp   q0, q1, [x16]
    ldp   q2, q3, [x16, #32]
    ldur  q4, [x16, #1]
    ldur  q5, [x16, #17]
    ldur  q6, [x16, #33]
    ldur  q7, [x16, #49]
    CLASS1 v0, v4
    CLASS1 v1, v5
    CLASS1 v2, v6
    CLASS1 v3, v7
    addp  v0.16b, v0.16b, v1.16b
    addp  v2.16b, v2.16b, v3.16b
    addp  v0.16b, v0.16b, v2.16b
    addp  v0.16b, v0.16b, v0.16b
    fmov  \mask, d0
    sub   x16, \len, \off
    cmp   x16, #64
    b.hs  Lev\@
    mov   x17, #-1
    lsl   x17, x17, x16
    bic   \mask, \mask, x17
Lev\@:
.endm

// ---------------------------------------------------------------------------------------------------------------------
.p2align 5
_md_inline_cell:
    mov   w7, #2499
    b     Lentry
_md_inline:
    mov   w7, #2501
Lentry:
    adrp  x8, Lnib@PAGE
    add   x8, x8, Lnib@PAGEOFF
    ldp   q17, q18, [x8]
    movi  v16.16b, #15
    movi  v19.16b, #32
    movi  v20.16b, #10
    movi  v21.16b, #119
    mov   x8, #0x0201
    movk  x8, #0x0804, lsl #16
    movk  x8, #0x2010, lsl #32
    movk  x8, #0x8040, lsl #48
    dup   v22.2d, x8
    mov   x9, #0
Lscan:                                      // plain text: no frame, no copy, no records
    cmp   x9, x1
    b.hs  Lplain
    EVENTS x0, x9, x1, x10
    cbnz  x10, Lfull
    add   x9, x9, #64
    b     Lscan

Lplain:                                     // no event at all: only the block marks
    cbz   x6, Lplain_ret
    ldp   x8, x9, [x3]
    ldr   x10, [x3, #A_LIMIT]
    sub   x10, x10, x9
    cmp   x10, x6, lsl #4
    b.lo  Loom0
    sub   x8, x9, x8
    lsr   x8, x8, #4
1:  ldr   q0, [x5], #16
    add   w8, w8, #1
    str   q0, [x9], #16
    stur  w8, [x9, #-4]
    subs  x6, x6, #1
    b.ne  1b
    str   x9, [x3, #A_CUR]
Lplain_ret:
    ret
Loom0:
    stp   x29, x30, [sp, #-16]!
    mov   x29, sp
    bl    _ar_oom
    brk   #1

Lfull:
    stp   x29, x30, [sp, #-96]!
    mov   x29, sp
    stp   x19, x20, [sp, #16]
    stp   x21, x22, [sp, #32]
    stp   x23, x24, [sp, #48]
    stp   x25, x26, [sp, #64]
    stp   x27, x28, [sp, #80]
    sub   sp, sp, #F_SIZE
    mov   x19, x0
    mov   x20, x1
    mov   x21, #0
    mov   x22, x10
    mov   x23, x9
    mov   x27, #0
    adrp  x28, Lcls@PAGE
    add   x28, x28, Lcls@PAGEOFF
    stp   x2, x3, [sp, #F_BASE]
    stp   x5, x6, [sp, #F_MARKS]
    str   w7, [sp, #F_DEPTH]
    ldp   x24, x25, [x4, #A_CUR]
    add   x24, x24, #15
    and   x24, x24, #~15
    and   x25, x25, #~15
    sub   x25, x25, #TAB * 8
    ldrb  w8, [x19, x20]
    cbz   w8, Lready
    // the byte after the text is not 0 (a table cell, a line of a longer text): work on a copy that ends in 0
    add   x8, x24, x20
    add   x8, x8, #1024
    cmp   x8, x25
    b.hi  Loom
    mov   x8, #0
2:  add   x10, x19, x8
    ldp   q0, q1, [x10]
    add   x11, x24, x8
    stp   q0, q1, [x11]
    add   x8, x8, #32
    cmp   x8, x20
    b.lo  2b
    mov   x19, x24
    movi  v0.2d, #0
    add   x8, x24, x20
    stp   q0, q0, [x8]
    stp   q0, q0, [x8, #32]
    str   q0, [x8, #64]
    add   x24, x8, #95
    and   x24, x24, #~15
Lready:
    str   x24, [sp, #F_PBASE]
    mov   x26, x25
    str   xzr, [sp, #F_DCNT]
    str   xzr, [sp, #F_LTOP]
    str   xzr, [sp, #F_FLAGS]
    stp   xzr, xzr, [sp, #F_RUN]
    mov   x8, #-1
    stp   x8, xzr, [sp, #F_UMEMO]
    stp   x8, xzr, [sp, #F_PMEMO]
    stp   x8, xzr, [sp, #F_DMEMO]
    b     Lnext

// ------------------------------------------------------------------------------------------------ token loop
Lgo:                                        // a token ended at x0: go on from there
    mov   x21, x0
    sub   x1, x0, x23
    cmp   x1, #64
    b.hs  Lgo_far
    mov   x2, #-1
    lsl   x2, x2, x1
    and   x22, x22, x2
Lnext:
    cbz   x22, Lblock
    rbit  x9, x22
    clz   x9, x9
    sub   x1, x22, #1
    and   x22, x22, x1
    add   x9, x9, x23
    sub   x2, x26, x24                      // each token fits in 1 KB of records (escapes in ^..^ check again)
    cmp   x2, #1024
    b.lt  Loom
    ldrb  w10, [x19, x9]
    adr   x2, Ljump
    ldrsw x3, [x2, x10, lsl #2]
    add   x2, x2, x3
    br    x2
Lblock:
    add   x23, x23, #64
    b     Lrefill
Lgo_far:
    mov   x23, x0
Lrefill:
    cmp   x23, x20
    b.hs  Lfinish
    EVENTS x19, x23, x20, x22
    b     Lnext
Loom:
    bl    _ar_oom
    brk   #1

.p2align 2
.macro J l
    .long \l - Ljump
.endm
.macro JN n
    .rept \n
    .long Lnext - Ljump
    .endr
.endm
Ljump:
    JN    32
    J     Lh_space
    JN    5
    J     Lh_amp                            // 38
    JN    3
    J     Lh_star                           // 42
    JN    15
    J     Lh_colon                          // 58
    JN    1
    J     Lh_lt                             // 60
    JN    3
    J     Lh_at                             // 64
    JN    26
    J     Lh_open                           // 91
    J     Lh_bslash
    J     Lh_close
    J     Lh_caret
    J     Lh_under
    J     Lh_tick                           // 96
    JN    22
    J     Lh_w                              // 119
    JN    6
    J     Lh_tilde                          // 126
    JN    1

// ------------------------------------------------------------------------------------------------ small tokens
Lh_bslash:
    add   x1, x9, #1
    cmp   x1, x20
    b.hs  Lnext
    CLS   2, x1
    add   x0, x9, #2
    tbz   w2, #C_PUNCT, 1f
    PUT   w9, w0, K_Escape, 1, w3, w4
    b     Lgo
1:  ldrb  w2, [x19, x1]
    cmp   w2, #10
    b.ne  Lnext
    PUT   w9, w0, K_HardBreak, 1, w3, w4
    b     Lgo

Lh_space:                                   // the last space before a newline: two or more make a hard break
    add   x1, x9, #1
    cmp   x1, x20
    b.hs  Lnext
    ldrb  w2, [x19, x1]
    cmp   w2, #10
    b.ne  Lnext
    mov   x3, x9
1:  cmp   x3, x21
    b.ls  2f
    sub   x4, x3, #1
    ldrb  w2, [x19, x4]
    cmp   w2, #32
    b.ne  2f
    mov   x3, x4
    b     1b
2:  cmp   x3, x9
    b.eq  Lnext
    add   x0, x9, #2
    PUT   w3, w0, K_HardBreak, 1, w4, w5
    b     Lgo

Lh_amp:                                     // &name; &#12; &#x1f;   the ; is at most 30 bytes on
    add   x1, x9, #1
    ldrb  w2, [x19, x1]
    cmp   w2, #35
    b.eq  1f
    mov   x3, x1
    RUN   x3, C_WORD
    b     5f
1:  add   x1, x9, #2
    ldrb  w2, [x19, x1]
    orr   w2, w2, #32
    cmp   w2, #120
    b.eq  3f
    sub   x3, x1, #1
2:  add   x3, x3, #1
    ldrb  w2, [x19, x3]
    sub   w2, w2, #48
    cmp   w2, #10
    b.lo  2b
    b     5f
3:  add   x1, x9, #3
    sub   x3, x1, #1
4:  add   x3, x3, #1
    ldrb  w2, [x19, x3]
    sub   w4, w2, #48
    cmp   w4, #10
    b.lo  4b
    orr   w2, w2, #32
    sub   w2, w2, #97
    cmp   w2, #6
    b.lo  4b
5:  cmp   x3, x1                            // one digit or letter at least
    b.eq  Lnext
    ldrb  w2, [x19, x3]
    cmp   w2, #59
    b.ne  Lnext
    sub   x4, x3, x9
    cmp   x4, #30
    b.hi  Lnext
    add   x0, x3, #1
    PUT   w9, w0, K_Entity, 1, w3, w4
    b     Lgo

Lh_tick:                                    // `code`: closed by a run of the same length
    cbz   x9, 1f
    sub   x1, x9, #1
    ldrb  w1, [x19, x1]
    cmp   w1, #96
    b.ne  1f
    sub   x4, x9, #1                        // follows a backtick (an escaped one): no code starts in this run
2:  add   x4, x4, #1
    ldrb  w1, [x19, x4]
    cmp   w1, #96
    b.eq  2b
    mov   x0, x4
    b     Lgo
1:  mov   x4, x9
3:  add   x4, x4, #1
    ldrb  w1, [x19, x4]
    cmp   w1, #96
    b.eq  3b
    sub   x5, x4, x9                        // x5 = size
    mov   x6, x4                            // x6 = end of the opening run
    mov   x0, x4
    ldr   w3, [sp, #F_FLAGS]
    tbz   w3, #TICKS, 4f
    cmp   x5, #TAB
    b.hs  4f
    // An earlier code start had no end, so the last run of each size is known. The table is never cleared: an entry
    // counts only when the text there is such a run.
    ldr   w8, [x25, x5, lsl #2]
    add   x2, x8, x5
    cmp   x8, x4
    ccmp  x2, x20, #2, hs
    b.hi  6f
    ldrb  w1, [x19, x2]
    cmp   w1, #96
    b.eq  6f
41: sub   x2, x2, #1
    ldrb  w1, [x19, x2]
    cmp   w1, #96
    b.ne  6f
    cmp   x2, x8
    b.hi  41b
4:  mov   w1, #96
    bl    Lfind
    cmp   x0, x20
    b.hs  6f
    mov   x7, x0
5:  add   x0, x0, #1
    ldrb  w1, [x19, x0]
    cmp   w1, #96
    b.eq  5b
    sub   x7, x0, x7
    cmp   x7, x5
    b.ne  4b
    sub   w7, w0, w5
    PUT   w9, w0, K_InlineCode, 3, w3, w4
    PUT   w9, w6, K_CodeMark, 1, w3, w4
    PUT   w7, w0, K_CodeMark, 1, w3, w4
    b     Lgo
6:  ldr   w3, [sp, #F_FLAGS]
    tbnz  w3, #TICKS, 9f
    orr   w3, w3, #1 << TICKS
    str   w3, [sp, #F_FLAGS]
    mov   x0, x6
    mov   w1, #96
7:  bl    Lfind
    cmp   x0, x20
    b.hs  9f
    mov   x7, x0
8:  add   x0, x0, #1
    ldrb  w3, [x19, x0]
    cmp   w3, #96
    b.eq  8b
    sub   x3, x0, x7
    cmp   x3, #TAB
    b.hs  7b
    str   w7, [x25, x3, lsl #2]
    b     7b
9:  mov   x0, x6
    b     Lgo

// ------------------------------------------------------------------------------------------------ emphasis delimiters
Lh_under:
    cmp   x9, x21                           // an address like a_b@c.d starts before this underscore
    b.ls  1f
    sub   x1, x9, #1
    CLS   2, x1
    tbz   w2, #C_LOC, 1f
    bl    Lemail
    cbnz  x1, Lurl_put
1:  mov   x1, x9
2:  add   x1, x1, #1
    ldrb  w2, [x19, x1]
    cmp   w2, #95
    b.eq  2b
    bl    Lflank
    add   x2, x28, #O_UNDER
    ldrb  w3, [x2, x0]
    mov   w2, #0
    b     Ldelim

Lh_star:
    mov   x1, x9
1:  add   x1, x1, #1
    ldrb  w2, [x19, x1]
    cmp   w2, #42
    b.eq  1b
    bl    Lflank
    add   x2, x28, #O_STAR
    ldrb  w3, [x2, x0]
    mov   w2, #1
Ldelim:                                     // x9..x1, w2 type, w3 side
    cbz   w3, 1f
    ldr   w4, [sp, #F_DCNT]
    add   w4, w4, #1
    str   w4, [sp, #F_DCNT]
    sub   x26, x26, #DS
    sub   w5, w1, w9
    mov   w6, #0xaaab
    movk  w6, #0xaaaa, lsl #16
    umull x6, w5, w6
    lsr   x6, x6, #33
    add   w6, w6, w6, lsl #1
    sub   w5, w5, w6                        // size mod 3
    orr   w2, w2, w3, lsl #8
    orr   w2, w2, w5, lsl #16
    stp   w9, w1, [x26]
    stp   w2, wzr, [x26, #8]
    str   xzr, [x26, #16]
    SLOT  x5, x27, x6
    str   w4, [x5, #24]
    add   x27, x27, #1
    mov   w5, #PK_DELIM
    stp   w9, w1, [x24]
    stp   w5, w4, [x24, #8]
    add   x24, x24, #16
1:  mov   x0, x1
    b     Lgo

Lh_tilde:                                   // ~~ at the end of a run of two or more, else subscript
    mov   x1, x9
1:  add   x1, x1, #1
    ldrb  w2, [x19, x1]
    cmp   w2, #126
    b.eq  1b
    sub   x2, x1, x9
    cmp   x2, #1
    b.eq  2f
    sub   x9, x1, #2
    bl    Lflank
    add   x2, x28, #O_STAR
    ldrb  w3, [x2, x0]
    mov   w2, #2
    b     Ldelim
2:  mov   w10, #126
    mov   w11, #K_Subscript
    mov   w12, #K_SubscriptMark
    b     Lsubsup
Lh_caret:                                   // only the last ^ of a run can open
    mov   x1, x9
1:  add   x1, x1, #1
    ldrb  w2, [x19, x1]
    cmp   w2, #94
    b.eq  1b
    sub   x9, x1, #1
    mov   w10, #94
    mov   w11, #K_Superscript
    mov   w12, #K_SuperscriptMark
Lsubsup:                                    // x9 mark, x1 = x9 + 1, w10 character, w11 node, w12 mark
    mov   x7, x24                           // the node's own record
    mov   w5, #1
    stp   w9, w1, [x24, #16]
    stp   w12, w5, [x24, #24]
    add   x24, x24, #32
    mov   x3, x1
1:  ldrb  w4, [x19, x3]
    cmp   w4, w10
    b.eq  4f
    ldrh  w6, [x28, x4, lsl #1]
    tbnz  w6, #C_LSTOP, 2f
    add   x3, x3, #1
    b     1b
2:  tbnz  w6, #C_SP4, 5f
    cbz   w4, 3f
    cmp   w4, #92
    add   x3, x3, #1
    b.ne  1b
    // backslash: an Escape over it and one UTF-16 unit; half of a four-byte character counts as two bytes
    cmp   x3, x20
    b.hs  5f
    ldrb  w4, [x19, x3]
    cmp   w4, #0xe0
    cset  w6, hs
    cmp   w4, #0xc0
    cinc  w6, w6, hs
    cmp   w4, #0xf0
    csel  w6, w5, w6, hs                    // 1, 2 or 3 bytes, less one
    sub   w8, w3, #1
    add   x3, x3, #1
    add   x3, x3, x6
    PUT   w8, w3, K_Escape, 1, w4, w6
    sub   x4, x26, x24
    cmp   x4, #256
    b.lt  Loom
    b     1b
3:  cmp   x3, x20                           // a 0 byte in the text, or the end
    b.hs  5f
    add   x3, x3, #1
    b     1b
4:  add   x0, x3, #1
    stp   w3, w0, [x24]
    stp   w12, w5, [x24, #8]
    add   x24, x24, #16
    sub   x4, x24, x7
    lsr   x4, x4, #4
    stp   w9, w0, [x7]
    stp   w11, w4, [x7, #8]
    b     Lgo
5:  mov   x24, x7
    mov   x0, x1
    b     Lgo

// Flanking index of the run x9..x1 -> x0: punct before | space before << 1 | punct after << 2 | space after << 3
// A four-byte character is a surrogate pair for the reference and so neither. Kills x2-x7.
Lflank:
    mov   w0, #2
    cbz   x9, 1f
    sub   x2, x9, #1
    ldrb  w3, [x19, x2]
    tbnz  w3, #7, 3f
    ldrh  w3, [x28, x3, lsl #1]
    ubfx  w0, w3, #C_PUNCT, #2
1:  cmp   x1, x20
    b.hs  2f
    ldrb  w3, [x19, x1]
    tbnz  w3, #7, 5f
    ldrh  w3, [x28, x3, lsl #1]
    ubfx  w3, w3, #C_PUNCT, #2
    orr   w0, w0, w3, lsl #2
    ret
2:  orr   w0, w0, #8
    ret
3:  add   x4, x19, x2
    and   w5, w3, #63
    ldurb w3, [x4, #-1]
    tbz   w3, #6, 4f
    bfi   w5, w3, #6, #5                    // two bytes
    b     6f
4:  ldurb w6, [x4, #-2]
    mov   w0, #0
    tbz   w6, #6, 1b                        // four bytes
    bfi   w5, w3, #6, #6
    bfi   w5, w6, #12, #4
6:  add   x7, x28, #O_PAGE
    lsr   w6, w5, #6
    ldrb  w6, [x7, x6]
    add   x7, x28, #O_MASK
    add   x7, x7, x6, lsl #4
    ldp   x6, x7, [x7]
    lsr   x6, x6, x5
    lsr   x7, x7, x5
    and   w0, w6, #1
    bfi   w0, w7, #1, #1
    b     1b
5:  cmp   w3, #0xf0
    b.hs  8f
    add   x4, x19, x1
    ldrb  w5, [x4, #1]
    and   w5, w5, #63
    cmp   w3, #0xe0
    b.hs  7f
    bfi   w5, w3, #6, #5
    b     9f
7:  ldrb  w6, [x4, #2]
    lsl   w5, w5, #6
    bfxil w5, w6, #0, #6
    bfi   w5, w3, #12, #4
9:  add   x7, x28, #O_PAGE
    lsr   w6, w5, #6
    ldrb  w6, [x7, x6]
    add   x7, x28, #O_MASK
    add   x7, x7, x6, lsl #4
    ldp   x6, x7, [x7]
    lsr   x6, x6, x5
    lsr   x7, x7, x5
    bfi   w0, w6, #2, #1
    bfi   w0, w7, #3, #1
8:  ret

// Match the pending delimiters S[w0 .. S depth) as the reference does, but without its rescans: a closer that found
// no opener leaves a floor for later closers of the same type, "can open" bit and size mod 3. S is reused in place as
// the stack of openers. Kills x1-x8, x10-x17.
Lresolve:
    cmp   w0, w27
    b.hs  Lr_ret
    movi  v0.2d, #0
    stp   q0, q0, [sp, #F_BOT]
    stp   q0, q0, [sp, #F_BOT + 32]
    str   xzr, [sp, #F_BOT + 64]
    mov   w1, w0                            // read index
    mov   w2, w0                            // openers end here
Lr_next:
    SLOT  x3, x1, x4
    ldr   w3, [x3, #24]
    DREC  x4, x3, x5
    ldrb  w5, [x4, #8]
    ldrb  w6, [x4, #9]
    ldrb  w7, [x4, #10]
    and   w10, w6, #1
    tbz   w6, #1, Lr_opener
    add   w8, w5, w5, lsl #1                // key = (type*2 + open)*3 + size mod 3
    lsl   w8, w8, #1
    add   w8, w8, w10
    add   w8, w8, w10, lsl #1
    add   w8, w8, w7
    add   x11, sp, #F_BOT
    add   x8, x11, x8, lsl #2
Lr_again:
    ldr   w11, [x8]
    mov   w12, w2
Lr_look:
    cmp   w12, w0
    b.ls  Lr_none
    sub   w12, w12, #1
    SLOT  x13, x12, x14
    ldr   w13, [x13, #24]
    cmp   w13, w11
    b.lo  Lr_none
    DREC  x14, x13, x15
    ldrb  w15, [x14, #8]
    cmp   w15, w5
    b.ne  Lr_look
    ldrb  w15, [x14, #9]
    ldrb  w16, [x14, #10]
    orr   w15, w10, w15, lsr #1             // one of the two can both open and close,
    add   w16, w16, w7                      // the sizes add up to a multiple of 3 and are not both one: no match
    cmp   w16, #3
    ccmp  w15, #0, #4, eq
    b.ne  Lr_look
    ldp   w15, w16, [x14]
    sub   w15, w16, w15                     // left in the opener
    ldp   w17, w13, [x4]
    sub   w13, w13, w17                     // left in the closer
    cmp   w15, w13
    csel  w11, w15, w13, lo                 // used by both
    sub   w16, w16, w11
    str   w16, [x14, #4]
    add   w17, w17, w11
    str   w17, [x4]
    cmp   w15, w11
    cinc  w2, w12, ne                       // the opener stays when characters are left; all above it is dropped
    ldr   w16, [sp, #F_GCNT]
    add   w16, w16, #1
    str   w16, [sp, #F_GCNT]
    ldr   w17, [x14, #12]
    str   w16, [x14, #12]
    DREC  x15, x16, x14
    stp   w11, w17, [x15, #32]
    ldp   w17, w14, [x4, #16]
    cmp   w17, #0
    csel  w17, w16, w17, eq
    add   w14, w14, #1
    stp   w17, w14, [x4, #16]
    cmp   w13, w11
    b.ne  Lr_again
    b     Lr_step
Lr_none:
    str   w3, [x8]
Lr_opener:
    cbz   w10, Lr_step
    SLOT  x13, x2, x14
    str   w3, [x13, #24]
    add   w2, w2, #1
Lr_step:
    add   w1, w1, #1
    cmp   w1, w27
    b.lo  Lr_next
Lr_ret:
    ret

// ------------------------------------------------------------------------------------------------ autolinks
Lh_at:
    bl    Lemail                            // lint: ok unreachable
    cbz   x1, Lnext
Lurl_put:                                   // URL x0..x1
    PUT   w0, w1, K_URL, 1, w3, w4
    mov   x0, x1
    b     Lgo

// An address whose first character lies in x21..x9-1 -> x0 start, x1 end or 0. text[x9] is @ or inside the run.
Lemail:
    ldr   x2, [sp, #F_RUN]
    cmp   x9, x2
    b.lo  1f
    mov   x2, x9
    RUN   x2, C_LOC
    str   x2, [sp, #F_RUN]
1:  ldrb  w3, [x19, x2]
    cmp   w3, #64
    b.ne  Lem_no
    sub   x3, x2, #100                      // the reference looks for the @ at most 100 characters on
    cmp   x3, x21
    csel  x3, x3, x21, gt
    mov   x0, #-1
    mov   x4, x9
2:  cmp   x4, x3
    b.le  4f
    sub   x4, x4, #1
    CLS   5, x4
    tbz   w5, #C_LOC, 4f
    cbz   x4, 3f
    sub   x6, x4, #1
    CLS   6, x6
    tbnz  w6, #C_WORD, 2b
3:  mov   x0, x4
    b     2b
4:  tbnz  x0, #63, Lem_no
Lem_host:                                   // x2 = offset of the @ -> x1 end or 0
    add   x5, x2, #1
    mov   x6, x5
    RUN   x6, C_DOM
    cmp   x6, x5
    b.eq  Lem_no
    ldrb  w7, [x19, x6]
    cmp   w7, #46
    b.ne  Lem_no
    add   x5, x6, #1
    mov   x1, x5
    RUN   x1, C_DOT
    cmp   x1, x5
    b.eq  Lem_no
    sub   x6, x1, #1
    ldrb  w7, [x19, x6]
    cmp   w7, #95
    b.eq  Lem_no
    cmp   w7, #45
    b.eq  Lem_no
    cmp   w7, #46
    csel  x1, x6, x1, eq
    ret
Lem_no:
    mov   x1, #0
    ret

Lh_w:                                       // "ww": www. at a word start
    cbz   x9, 1f                            // lint: ok unreachable
    sub   x1, x9, #1
    CLS   2, x1
    tbnz  w2, #C_WORD, Lnext
1:  ldr   w3, [x19, x9]
    mov   w4, #0x7777
    movk  w4, #0x2e77, lsl #16
    cmp   w3, w4
    b.ne  Lnext
    cmp   x9, x21                           // a.www.b@c.d is an address from its a
    b.ls  2f
    tbz   w2, #C_LOC, 2f
    bl    Lemail
    cbnz  x1, Lurl_put
2:  add   x0, x9, #4
    bl    Lurl_end
    cbz   x1, 3f
    mov   x0, x9
    b     Lurl_put
3:  add   x0, x9, #4
    b     Lgo

Lh_colon:                                   // http:// https:// mailto: xmpp: end here, :emoji: starts here
    add   x1, x9, #1
    CLS   2, x1
    ldrb  w3, [x19, x1]
    cmp   w3, #47
    b.eq  Lco_http
    tbz   w2, #C_LOC, Lnext
    sub   x4, x9, #4
    cmp   x4, x21
    b.lt  Lemoji
    ldr   w5, [x19, x4]
    mov   w6, #0x6d78                       // "xmpp"
    movk  w6, #0x7070, lsl #16
    cmp   w5, w6
    b.eq  Lco_mail
    mov   w6, #0x6c69                       // "ilto"
    movk  w6, #0x6f74, lsl #16
    cmp   w5, w6
    b.ne  Lemoji
    sub   x4, x9, #6
    cmp   x4, x21
    b.lt  Lemoji
    ldrh  w5, [x19, x4]
    mov   w6, #0x616d                       // "ma"
    cmp   w5, w6
    b.ne  Lemoji
Lco_mail:                                   // x4 = start of the word, x1 = after the colon
    cbz   x4, 1f
    sub   x5, x4, #1
    CLS   5, x5
    tbnz  w5, #C_WORD, Lemoji
1:  mov   x2, x1
    RUN   x2, C_LOC
    cmp   x2, x1
    b.eq  Lemoji
    ldrb  w3, [x19, x2]
    cmp   w3, #64
    b.ne  Lemoji
    bl    Lem_host
    cbz   x1, Lemoji
    mov   x0, x4
    sub   x5, x9, x4
    cmp   x5, #4
    b.ne  Lurl_put
    ldrb  w3, [x19, x1]                     // xmpp: may end in /resource
    cmp   w3, #47
    b.ne  Lurl_put
    add   x5, x1, #1
    mov   x2, x5
    b     3f
2:  add   x2, x2, #1
3:  CLS   3, x2
    tbnz  w3, #C_ALNUM, 2b
    ldrb  w3, [x19, x2]
    cmp   w3, #64
    b.eq  2b
    cmp   w3, #46
    b.eq  2b
    cmp   x2, x5
    csel  x1, x1, x2, eq
    b     Lurl_put
Lemoji:
    add   x1, x9, #1
    mov   x2, x1
    RUN   x2, C_WORD
    cmp   x2, x1
    b.eq  Lnext
    ldrb  w3, [x19, x2]
    cmp   w3, #58
    b.ne  Lnext
    add   x0, x2, #1
    PUT   w9, w0, K_Emoji, 1, w3, w4
    b     Lgo
Lco_http:
    add   x2, x9, #2
    ldrb  w3, [x19, x2]
    cmp   w3, #47
    b.ne  Lnext
    sub   x4, x9, #4
    cmp   x4, x21
    b.lt  Lnext
    ldr   w5, [x19, x4]
    mov   w6, #0x7468                       // "http"
    movk  w6, #0x7074, lsl #16
    cmp   w5, w6
    b.eq  1f
    mov   w6, #0x7474                       // "ttps"
    movk  w6, #0x7370, lsl #16
    cmp   w5, w6
    b.ne  Lnext
    sub   x4, x9, #5
    cmp   x4, x21
    b.lt  Lnext
    ldrb  w5, [x19, x4]
    cmp   w5, #104
    b.ne  Lnext
1:  cbz   x4, 2f
    sub   x5, x4, #1
    CLS   5, x5
    tbnz  w5, #C_WORD, Lnext
2:  mov   x9, x4
    add   x0, x2, #1
    bl    Lurl_end
    cbz   x1, Lnext
    mov   x0, x9
    b     Lurl_put

// x9 start of the link, x0 start of its host -> x1 end or 0. Kills x0, x2-x8, x10-x17.
Lurl_end:
    mov   x15, x30
    ldr   x2, [sp, #F_BADDOM]
    cmp   x0, x2
    b.lo  Lu_no
    mov   x1, x0
    RUN   x1, C_DOM
    cmp   x1, x0
    b.eq  Lu_no
    mov   x2, x0                            // last label but one
    mov   x3, x0                            // last label
1:  ldrb  w5, [x19, x1]
    cmp   w5, #46
    b.ne  2f
    add   x5, x1, #1
    mov   x6, x5
    RUN   x6, C_DOM
    cmp   x6, x5
    b.eq  2f
    mov   x2, x3
    mov   x3, x5
    mov   x1, x6
    b     1b
2:  cmp   x3, x0
    b.eq  Lu_no
    mov   x5, x2
3:  ldrb  w6, [x19, x5]
    cmp   w6, #95
    b.eq  Lu_bad
    add   x5, x5, #1
    cmp   x5, x1
    b.lo  3b
    ldrb  w5, [x19, x1]
    cmp   w5, #58
    b.ne  5f
    mov   x5, x1                            // port
4:  add   x5, x5, #1
    ldrb  w6, [x19, x5]
    sub   w6, w6, #48
    cmp   w6, #10
    b.lo  4b
    sub   x6, x5, x1
    cmp   x6, #1
    csel  x1, x1, x5, eq
    ldrb  w5, [x19, x1]
5:  cmp   w5, #47
    b.ne  Lu_trim0
    ldp   x5, x6, [sp, #F_PMEMO]            // path: up to \s or <
    cmp   x1, x5
    ccmp  x1, x6, #2, hs
    b.ls  8f
    mov   x5, x0
    mov   x6, x1
6:  CLS   16, x6
    tbnz  w16, #C_USTOP, 7f
    add   x6, x6, #1
    b     6b
7:  tbnz  w16, #C_WS, 71f
    tbnz  w16, #C_ULEAD, 72f
    ldrb  w7, [x19, x6]
    cmp   w7, #60
    b.eq  71f
    cbnz  w7, 73f
    cmp   x6, x20
    b.hs  71f
73: add   x6, x6, #1
    b     6b
72: mov   x0, x6
    bl    Luws
    cbnz  x0, 71f
    add   x6, x6, #1
    b     6b
71: mov   x0, x5
    stp   x1, x6, [sp, #F_PMEMO]
8:  mov   x1, x6
Lu_trim0:
    mov   w10, #-1                          // ")" less "(" in x0..x1 once counted, as w10 - w11
    mov   w11, #0
    mov   w12, #0x5402                      // ! * , . : ?  from 32 on
    movk  w12, #0x8400, lsl #16
Lu_trim:
    sub   x5, x1, #1
    ldrb  w6, [x19, x5]
    sub   w7, w6, #32
    cmp   w7, #32
    b.hs  1f
    lsr   w7, w12, w7
    tbnz  w7, #0, 2f
    cmp   w6, #41
    b.eq  3f
    cmp   w6, #59
    b.eq  6f
    b     Lu_cut
1:  cmp   w6, #95
    b.eq  2f
    cmp   w6, #126
    b.ne  Lu_cut
2:  mov   x1, x5
    b     Lu_trim
3:  tbz   w10, #31, 5f
    mov   w10, #0
    mov   x2, x0
4:  ldrb  w3, [x19, x2]
    cmp   w3, #41
    cinc  w10, w10, eq
    cmp   w3, #40
    cinc  w11, w11, eq
    add   x2, x2, #1
    cmp   x2, x1
    b.lo  4b
5:  cmp   w10, w11
    b.ls  Lu_cut
    sub   w10, w10, #1
    b     2b
6:  mov   x2, x5                            // &name; at the end is not part of the link
7:  sub   x2, x2, #1
    CLS   3, x2
    tbnz  w3, #C_WORD, 7b
    sub   x4, x5, #1
    cmp   x2, x4
    b.eq  Lu_cut                            // nothing between
    ldrb  w3, [x19, x2]
    cmp   w3, #38
    b.eq  9f
    cmp   w3, #35
    b.ne  Lu_cut
    add   x3, x2, #1
    sub   x2, x2, #1
    ldrb  w4, [x19, x2]
    cmp   w4, #38
    b.ne  Lu_cut
    ldrb  w4, [x19, x3]
    cmp   w4, #120
    b.eq  81f
80: ldrb  w4, [x19, x3]                     // &#123;
    sub   w4, w4, #48
    cmp   w4, #10
    b.hs  Lu_cut
    add   x3, x3, #1
    cmp   x3, x5
    b.lo  80b
    b     9f
81: add   x3, x3, #1                        // &#x1f; lower case only here
    cmp   x3, x5
    b.hs  Lu_cut
82: ldrb  w4, [x19, x3]
    sub   w6, w4, #48
    sub   w4, w4, #97
    cmp   w6, #10
    ccmp  w4, #6, #0, hs
    b.hs  Lu_cut
    add   x3, x3, #1
    cmp   x3, x5
    b.lo  82b
9:  mov   x1, x2
    b     Lu_trim
Lu_cut:                                     // inside an open [ the link stops before an unpaired bracket
    ldr   w2, [sp, #F_LTOP]
    cbz   w2, 4f
    mov   x2, x9
1:  cmp   x2, x1
    b.hs  4f
    ldrb  w3, [x19, x2]
    cmp   w3, #93
    b.eq  3f
    cmp   w3, #91
    b.eq  2f
    add   x2, x2, #1
    b     1b
2:  mov   x3, x2
21: add   x3, x3, #1
    cmp   x3, x1
    b.hs  3f
    ldrb  w4, [x19, x3]
    cmp   w4, #93
    b.ne  21b
    add   x2, x3, #1
    b     1b
3:  mov   x1, x2
4:  ret   x15
Lu_bad:                                     // later hosts up to here end in the same two labels
    add   x2, x2, #1
    str   x2, [sp, #F_BADDOM]
Lu_no:
    mov   x1, #0
    ret   x15

// Length of the non-ASCII \s character at offset x0, else 0 -> x0. Kills x16 x17.
Luws:
    add   x17, x19, x0
    ldrb  w16, [x17]
    ldrb  w0, [x17, #1]
    ldrb  w17, [x17, #2]
    cmp   w16, #0xc2
    b.eq  2f
    orr   w17, w17, w0, lsl #8
    orr   w17, w17, w16, lsl #16
    mov   w16, #0x8080
    movk  w16, #0xe2, lsl #16
    sub   w0, w17, w16
    cmp   w0, #10                           // U+2000..200A
    b.ls  1f
    and   w16, w0, #~1                      // U+2028, 2029
    cmp   w16, #0x28
    b.eq  1f
    cmp   w0, #0x2f                         // U+202F
    b.eq  1f
    cmp   w0, #0x11f                        // U+205F
    b.eq  1f
    mov   w16, #0x9a80                      // U+1680
    movk  w16, #0xe1, lsl #16
    cmp   w17, w16
    b.eq  1f
    mov   w16, #0x8080                      // U+3000
    movk  w16, #0xe3, lsl #16
    cmp   w17, w16
    b.eq  1f
    mov   w16, #0xbbbf                      // U+FEFF
    movk  w16, #0xef, lsl #16
    cmp   w17, w16
    b.eq  1f
    mov   x0, #0
    ret
1:  mov   x0, #3
    ret
2:  cmp   w0, #0xa0
    cset  w0, eq
    lsl   w0, w0, #1
    ret

// First byte w1 at or after offset x0 -> x0, len if none. Kills x2 v0 v1.
Lfind:
    dup   v0.16b, w1
1:  cmp   x0, x20
    b.hs  3f
    ldr   q1, [x19, x0]
    cmeq  v1.16b, v1.16b, v0.16b
    shrn  v1.8b, v1.8h, #4
    fmov  x2, d1
    cbnz  x2, 2f
    add   x0, x0, #16
    b     1b
2:  rbit  x2, x2
    clz   x2, x2
    add   x0, x0, x2, lsr #2
3:  cmp   x0, x20
    csel  x0, x0, x20, lo
    ret

// ------------------------------------------------------------------------------------------------ <...>
Lh_lt:
    ldr   w0, [sp, #F_FLAGS]                // lint: ok unreachable
    tbnz  w0, #NO_GT, Lnext                 // each form ends in >
    add   x1, x9, #1
    CLS   2, x1
    tbz   w2, #C_ALPHA, Llt_mail
    add   x3, x9, #2                        // <scheme:...>
    mov   x4, x3
    RUN   x4, C_LOC
    cmp   x4, x3
    b.eq  Llt_mail
    ldrb  w5, [x19, x4]
    cmp   w5, #58
    b.ne  Llt_mail
    add   x5, x4, #1
    ldp   x6, x7, [sp, #F_UMEMO]
    cmp   x5, x6
    ccmp  x5, x7, #2, hs
    b.ls  5f
    mov   x7, x5
1:  CLS   16, x7
    tbnz  w16, #C_USTOP, 2f
    add   x7, x7, #1
    b     1b
2:  tbnz  w16, #C_WS, 4f
    tbnz  w16, #C_ULEAD, 3f
    ldrb  w6, [x19, x7]
    cmp   w6, #62
    b.eq  4f
    cbnz  w6, 21f
    cmp   x7, x20
    b.hs  4f
21: add   x7, x7, #1
    b     1b
3:  mov   x0, x7
    bl    Luws
    cbnz  x0, 4f
    add   x7, x7, #1
    b     1b
4:  stp   x5, x7, [sp, #F_UMEMO]
5:  cmp   x7, x5
    b.eq  Llt_mail
    ldrb  w6, [x19, x7]
    cmp   w6, #62
    b.ne  Llt_mail
    add   x0, x7, #1
Llt_auto:                                   // <...> x9..x0 is a link
    sub   w7, w0, #1
    PUT   w9, w0, K_Autolink, 4, w3, w4
    PUT   w9, w1, K_LinkMark, 1, w3, w4
    PUT   w1, w7, K_URL, 1, w3, w4
    PUT   w7, w0, K_LinkMark, 1, w3, w4
    b     Lgo
Llt_mail:                                   // <local@label.label>
    mov   x3, x1
    RUN   x3, C_MAIL
    cmp   x3, x1
    b.eq  Llt_other
    ldrb  w4, [x19, x3]
    cmp   w4, #64
    b.ne  Llt_other
1:  add   x3, x3, #1                        // a label: 1 to 63 of [a-z0-9-], no - at either side
    CLS   4, x3
    tbz   w4, #C_ALNUM, Llt_other
    mov   x5, x3
2:  add   x5, x5, #1
    CLS   4, x5
    tbz   w4, #C_DOM, 3f
    ldrb  w4, [x19, x5]
    cmp   w4, #95
    b.ne  2b
3:  sub   x6, x5, x3
    cmp   x6, #63
    b.hi  Llt_other
    sub   x6, x5, #1
    ldrb  w6, [x19, x6]
    cmp   w6, #45
    b.eq  Llt_other
    mov   x3, x5
    ldrb  w4, [x19, x5]
    cmp   w4, #46
    b.eq  1b
    add   x0, x5, #1
    cmp   w4, #62
    b.eq  Llt_auto
Llt_other:
    ldrb  w3, [x19, x1]
    cmp   w3, #33
    b.eq  Llt_bang
    cmp   w3, #63
    b.eq  Llt_pi
    cmp   w3, #47
    b.eq  Llt_end
    tbz   w2, #C_ALPHA, Lnext

    add   x3, x9, #2                        // <name attr="..." ... />
    RUN   x3, C_DOM
Ltag_attr:
    mov   x4, x3
    RUNWS x4
    ldrb  w5, [x19, x4]
    add   x0, x4, #1
    cmp   w5, #62
    b.eq  Ltag_ok
    cmp   w5, #47
    b.eq  Ltag_slash
    cmp   x4, x3
    b.eq  Lnext                             // an attribute needs space before it
    CLS   5, x4
    tbz   w5, #C_ATTR0, Lnext
    add   x3, x4, #1
    RUN   x3, C_ATTR
    mov   x4, x3
    RUNWS x4
    ldrb  w5, [x19, x4]
    cmp   w5, #61
    b.ne  Ltag_attr
    add   x4, x4, #1
    RUNWS x4
    ldrb  w1, [x19, x4]
    cmp   w1, #34
    b.eq  4f
    cmp   w1, #39
    b.eq  4f
    mov   x3, x4                            // unquoted value
1:  CLS   16, x3
    tbnz  w16, #C_VSTOP, 2f
    add   x3, x3, #1
    b     1b
2:  tbnz  w16, #C_WS, 3f
    tbnz  w16, #C_ULEAD, 21f
    ldrb  w5, [x19, x3]
    cbnz  w5, 3f
    cmp   x3, x20
    b.hs  3f
22: add   x3, x3, #1
    b     1b
21: mov   x0, x3
    bl    Luws
    cbz   x0, 22b
3:  cmp   x3, x4
    b.eq  Lnext
    b     Ltag_attr
4:  add   x0, x4, #1                        // quoted value
    bl    Lfind
    cmp   x0, x20
    b.hs  Lnext
    add   x3, x0, #1
    b     Ltag_attr
Ltag_slash:
    ldrb  w5, [x19, x0]
    cmp   w5, #62
    b.ne  Lnext
    add   x0, x4, #2
Ltag_ok:
    PUT   w9, w0, K_HTMLTag, 1, w3, w4
    b     Lgo

Llt_end:                                    // </name >
    add   x3, x9, #2
    CLS   4, x3
    tbz   w4, #C_ALPHA, Lnext
    RUN   x3, C_DOM
    RUNWS x3
    ldrb  w4, [x19, x3]
    cmp   w4, #62
    b.ne  Lnext
    add   x0, x3, #1
    b     Ltag_ok

Llt_bang:
    add   x3, x9, #2
    ldrb  w4, [x19, x3]
    cmp   w4, #45
    b.eq  1f
    cmp   w4, #91
    b.eq  5f
    sub   w4, w4, #65                       // <!X ... >
    cmp   w4, #26
    b.hs  Lnext
    add   x0, x9, #3
    mov   w1, #62
    bl    Lfind
    cmp   x0, x20
    b.hs  9f
    add   x0, x0, #1
    b     Ltag_ok
1:  add   x3, x9, #3                        // <!-- ... -->, also <!--> and <!--->
    ldrb  w4, [x19, x3]
    cmp   w4, #45
    b.ne  Lnext
    add   x5, x9, #4
    ldrb  w4, [x19, x5]
    add   x0, x5, #1
    cmp   w4, #62
    b.eq  4f
    cmp   w4, #45
    b.ne  2f
    ldrb  w4, [x19, x0]
    cmp   w4, #62
    b.ne  2f
    add   x0, x5, #2
    b     4f
2:  ldr   w4, [sp, #F_FLAGS]
    tbnz  w4, #NO_COMMENT, Lnext
    add   x5, x5, #2                        // the > is here or later
    mov   x0, x5
    mov   w1, #62
3:  bl    Lfind
    cmp   x0, x20
    b.hs  8f
    add   x3, x19, x0
    ldurh w4, [x3, #-2]
    add   x0, x0, #1
    mov   w3, #0x2d2d
    cmp   w4, w3
    b.ne  3b
4:  PUT   w9, w0, K_Comment, 1, w3, w4
    b     Lgo
5:  ldr   x4, [x19, x3]                     // <![CDATA[ ... ]]>
    mov   x5, #0x435b
    movk  x5, #0x4144, lsl #16
    movk  x5, #0x4154, lsl #32
    movk  x5, #0x005b, lsl #48
    and   x4, x4, #0x00ffffffffffffff
    cmp   x4, x5
    b.ne  Lnext
    ldr   w4, [sp, #F_FLAGS]
    tbnz  w4, #NO_CDATA, Lnext
    add   x0, x9, #11
    mov   w1, #62
6:  bl    Lfind
    cmp   x0, x20
    b.hs  7f
    add   x3, x19, x0
    ldurh w4, [x3, #-2]
    add   x0, x0, #1
    mov   w3, #0x5d5d
    cmp   w4, w3
    b.ne  6b
    b     Ltag_ok
7:  mov   w5, #1 << NO_CDATA
    b     Lflag
8:  mov   w5, #1 << NO_COMMENT
    b     Lflag
9:  mov   w5, #1 << NO_GT
Lflag:
    ldr   w4, [sp, #F_FLAGS]
    orr   w4, w4, w5
    str   w4, [sp, #F_FLAGS]
    b     Lnext

Llt_pi:                                     // <? ... ?>
    ldr   w4, [sp, #F_FLAGS]
    tbnz  w4, #NO_PI, Lnext
    add   x0, x9, #3
    mov   w1, #62
1:  bl    Lfind
    cmp   x0, x20
    b.hs  2f
    add   x3, x19, x0
    ldurb w4, [x3, #-1]
    add   x0, x0, #1
    cmp   w4, #63
    b.ne  1b
    PUT   w9, w0, K_ProcessingInstruction, 1, w3, w4
    b     Lgo
2:  mov   w5, #1 << NO_PI
    b     Lflag

// ------------------------------------------------------------------------------------------------ links and images
Lh_open:                                    // [ or ![
    mov   x3, x9
    mov   w4, #PK_LINK
    cmp   x9, x21
    b.ls  1f
    sub   x5, x9, #1
    ldrb  w6, [x19, x5]
    cmp   w6, #33
    b.ne  1f
    mov   x3, x5
    mov   w4, #PK_IMAGE
1:  ldr   w5, [sp, #F_LTOP]
    stp   w3, w27, [x24]
    stp   w4, w5, [x24, #8]
    add   x24, x24, #16
    ldr   x5, [sp, #F_PBASE]
    sub   x5, x24, x5
    lsr   x5, x5, #4                        // id: 1 for the first record
    str   w5, [sp, #F_LTOP]
    add   x0, x9, #1
    b     Lgo

Lh_close:
    ldr   w7, [sp, #F_LTOP]
    cbz   w7, Lnext
    ldr   x8, [sp, #F_PBASE]
    add   x8, x8, x7, lsl #4
    sub   x8, x8, #16                       // x8 = the opener's record
    ldp   w2, w0, [x8]
    ldp   w4, w5, [x8, #8]
    str   w5, [sp, #F_LTOP]
    cmp   w4, #PK_LINK
    b.ne  1f
    ldr   w6, [sp, #F_LDEAD]
    cmp   w7, w6
    b.lo  Lnext                             // a link ended after this [ : it is text now
1:  sub   w6, w4, #PK_LINK - 1
    add   w6, w6, w2                        // after the [
    RUN   x6, C_SP4
    cmp   x6, x9
    b.ne  2f
    add   x6, x9, #1                        // [] needs ( or [ after it
    ldrb  w6, [x19, x6]
    cmp   w6, #40
    b.eq  2f
    cmp   w6, #91
    b.ne  Lnext
2:  cmp   w4, #PK_LINK
    b.ne  3f
    str   w7, [sp, #F_LDEAD]
3:  add   w4, w4, #2
    str   w4, [x8, #8]
    stp   x7, x8, [sp, #F_LINK]
    bl    Lresolve
    mov   w27, w0
    // the part after the ]
    add   x10, x9, #1                       // x10 = end of the link
    PUT   w9, w10, K_LinkMark, 1, w3, w4
    ldrb  w1, [x19, x10]
    cmp   w1, #91
    b.eq  Llabel
    cmp   w1, #40
    b.ne  Llink_end
    add   x0, x9, #2
    RUN   x0, C_SP4                         // x0 = start of the destination
    mov   x4, #0                            // x4 = its end, 0 for none
    mov   x12, #0                           // x11..x12 = title
    ldrb  w1, [x19, x0]
    cmp   w1, #60
    b.ne  Ldest
    mov   x1, x0                            // <destination>
1:  add   x1, x1, #1
    ldrb  w2, [x19, x1]
    cmp   w2, #62
    b.eq  3f
    cmp   w2, #60
    ccmp  w2, #10, #4, ne
    b.eq  Ldest_done
    cbz   w2, 2f
    cmp   w2, #92
    b.ne  1b
    add   x1, x1, #1
    ldrb  w2, [x19, x1]
    cmp   w2, #10
    b.eq  Ldest_done
    cbnz  w2, 1b
2:  cmp   x1, x20
    b.lo  1b
    b     Ldest_done
3:  add   x4, x1, #1
    b     Ltitle
Ldest:                                      // bare destination: to a space or an unpaired )
    add   x14, x25, #TAB * 4                // x14[k] = where the depth last rose to k
    mov   w15, #1                           // 1: fill x14
    ldp   x5, x6, [sp, #F_DMEMO]
    cmp   x0, x5
    ccmp  x0, x6, #2, hs
    b.hi  Ldest_scan
    // Inside a destination that was read before and ran to e: the ( at x0 - 1 is unpaired and this one ends at e too,
    // or it is paired and the scan stops at its ).
    ldp   w7, w8, [sp, #F_DOPEN]
    mov   x1, x6
    cbz   w8, 7f
    sub   w13, w0, #1
1:  cmp   w7, w8
    b.hs  2f
    ldr   w2, [x14, x7, lsl #2]
    cmp   w2, w13
    b.hs  3f
    add   w7, w7, #1
    b     1b
2:  str   w7, [sp, #F_DOPEN]
    cmp   w8, #TAB
    cset  w15, eq                           // past a full table: read it again from here
    b     Ldest_scan
3:  str   w7, [sp, #F_DOPEN]
    b.eq  7f
    mov   w15, #0
Ldest_scan:
    mov   x1, x0
    mov   w5, #0                            // depth
    mov   w6, #0                            // saw a )
1:  CLS   16, x1
    tbnz  w16, #C_LSTOP, 2f
    add   x1, x1, #1
    b     1b
2:  tbnz  w16, #C_SP4, 6f
    ldrb  w2, [x19, x1]
    cmp   w2, #40
    b.eq  3f
    cmp   w2, #41
    b.eq  4f
    cmp   w2, #92
    b.eq  5f
    cmp   x1, x20
    b.hs  6f
    add   x1, x1, #1
    b     1b
3:  add   w5, w5, #1
    cmp   w5, #TAB
    ccmp  w15, #0, #4, lo
    b.eq  31f
    str   w1, [x14, x5, lsl #2]
31: add   x1, x1, #1
    b     1b
4:  mov   w6, #1
    cbz   w5, 7f
    sub   w5, w5, #1
    add   x1, x1, #1
    b     1b
5:  add   x1, x1, #1
    cmp   x1, x20
    b.hs  6f
    CLS   16, x1
    tbnz  w16, #C_SP4, 6f
    add   x1, x1, #1
    b     1b
6:  cbz   w15, 7f
    stp   x0, x1, [sp, #F_DMEMO]
    mov   w2, #TAB - 1
    cmp   w5, w2
    csel  w5, w5, w2, lo
    cmp   w6, #0
    csinc w5, wzr, w5, eq
    mov   w2, #1
    stp   w2, w5, [sp, #F_DOPEN]
7:  cmp   x1, x0
    csel  x4, x4, x1, eq
    cbz   x4, Ldest_done
Ltitle:
    mov   x3, x4
    RUN   x3, C_SP4                         // x3 = where the ) must be
    cmp   x3, x4
    b.eq  Ldest_end
    ldrb  w1, [x19, x3]
    mov   w2, #41
    cmp   w1, #40
    b.eq  1f
    mov   w2, w1
    cmp   w1, #34
    b.eq  2f
    cmp   w1, #39
    b.ne  Ldest_end
    b     2f
1:  ldr   w5, [sp, #F_FLAGS]
    tbnz  w5, #NO_TPAREN, Ldest_end
2:  mov   x5, x3
3:  add   x5, x5, #1
    ldrb  w6, [x19, x5]
    cmp   w6, w2
    b.eq  6f
    cmp   w6, #92
    b.eq  4f
    cbnz  w6, 3b
    cmp   x5, x20
    b.lo  3b
    b     5f
4:  add   x5, x5, #1
    cmp   x5, x20
    b.lo  3b
5:  cmp   w2, #41
    b.ne  Ldest_end
    ldr   w5, [sp, #F_FLAGS]
    orr   w5, w5, #1 << NO_TPAREN
    str   w5, [sp, #F_FLAGS]
    b     Ldest_end
6:  mov   x11, x3
    add   x12, x5, #1
    mov   x3, x12
    RUN   x3, C_SP4
    b     Ldest_end
Ldest_done:
    mov   x3, x0
Ldest_end:
    ldrb  w1, [x19, x3]
    cmp   w1, #41
    b.ne  Llink_end
    add   w5, w10, #1
    PUT   w10, w5, K_LinkMark, 1, w1, w2
    cbz   x4, 1f
    PUT   w0, w4, K_URL, 1, w1, w2
1:  cbz   x12, 2f
    PUT   w11, w12, K_LinkTitle, 1, w1, w2
2:  add   x10, x3, #1
    PUT   w3, w10, K_LinkMark, 1, w1, w2
    b     Llink_end

Llabel:                                     // [label]: at most 999 UTF-16 units before the ]
    add   x0, x10, #1
    mov   w5, #0                            // units
1:  ldrb  w1, [x19, x0]
    cmp   w5, #1000
    b.hs  Llink_end
    cmp   w1, #93
    b.eq  4f
    cmp   w1, #91
    b.eq  Llink_end
    cmp   w1, #92
    b.eq  3f
    cbnz  w1, 2f
    cmp   x0, x20
    b.hs  Llink_end
2:  add   x0, x0, #1                        // a continuation byte adds no unit, the start of four bytes adds two
    and   w2, w1, #0xc0
    cmp   w2, #0x80
    cinc  w5, w5, ne
    cmp   w1, #0xf0
    cinc  w5, w5, hs
    b     1b
3:  add   w5, w5, #1
    add   x0, x0, #1
    cmp   x0, x20
    b.hs  Llink_end
    ldrb  w1, [x19, x0]
    b     2b
4:  add   x0, x0, #1
    PUT   w10, w0, K_LinkLabel, 1, w1, w2
    mov   x10, x0
Llink_end:
    ldp   x7, x8, [sp, #F_LINK]
    str   w10, [x8, #4]
    mov   w1, #PK_CLOSE
    stp   w10, w10, [x24]
    stp   w1, w7, [x24, #8]
    add   x24, x24, #16
    mov   x0, x10
    b     Lgo

// ------------------------------------------------------------------------------------------------ write the nodes
// x9 P  x24 P end  x10 node array  x11 out  w12 index of out  w13 base  x8 last safe out
// next block mark: w15 from, w14 to (relative, ~0 when none are left), x16 its record, x17 end of the marks
Lfinish:
    str   x19, [sp, #F_TEXT]
    mov   w0, #0
    bl    Lresolve
    ldr   x9, [sp, #F_PBASE]
    ldp   x13, x0, [sp, #F_BASE]
    ldp   x10, x11, [x0]
    ldr   x8, [x0, #A_LIMIT]
    sub   x8, x8, #64
    sub   x12, x11, x10
    lsr   x12, x12, #4
    ldp   x16, x17, [sp, #F_MARKS]
    add   x17, x16, x17, lsl #4
    mov   w14, #-1
    mov   w15, #-1
    cmp   x16, x17
    b.eq  Lw_next
    ldp   w15, w14, [x16]
    sub   w15, w15, w13
    sub   w14, w14, w13
Lw_next:
    cmp   x9, x24
    b.hs  Lw_done
    cmp   x11, x8                           // lint: ok dead-reg
    b.hi  Loom
    ldp   w0, w1, [x9]
    ldp   w2, w3, [x9, #8]
    add   x9, x9, #16
    cmp   w2, #PK_DELIM
    b.hs  Lw_special
    cmp   w1, w14                           // lint: ok dead-reg
    b.hs  Lw_marked
Lw_copy:
    add   w0, w0, w13
    add   w1, w1, w13
    add   w3, w3, w12                       // lint: ok dead-reg
    stp   w0, w1, [x11]                     // lint: ok dead-reg
    stp   w2, w3, [x11, #8]
    add   x11, x11, #16
    add   w12, w12, #1
    b     Lw_next

Lw_special:
    cmp   w2, #PK_CLOSE
    b.lo  Lw_delim
    b.eq  Lw_close
    cmp   w2, #PK_IMAGE
    b.ls  Lw_next                           // an opener that stayed text
    cmp   w1, w14                           // Link or Image: its end comes with PK_CLOSE
    b.lo  1f
    bl    Lw_before                         // lint: ok dead-reg
1:  stur  w12, [x9, #-4]                    // lint: ok dead-reg
    sub   w3, w2, #PK_LINK + 1              // mark is 1 or 2 bytes
    sub   w2, w2, #PK_LINK + 2 - K_Link
    add   w0, w0, w13
    add   w1, w1, w13
    stp   w0, w1, [x11]                     // lint: ok dead-reg
    str   w2, [x11, #8]
    add   w1, w0, w3
    mov   w2, #K_LinkMark
    add   w12, w12, #2
    stp   w0, w1, [x11, #16]
    stp   w2, w12, [x11, #24]
    add   x11, x11, #32
    b     Lw_next
Lw_close:
    cmp   w14, w0
    b.hi  1f
    bl    Lw_mark
    b     Lw_close
1:  ldr   x1, [sp, #F_PBASE]
    add   x1, x1, x3, lsl #4
    ldur  w1, [x1, #-4]                     // node of the opener
    add   x1, x10, x1, lsl #4
    str   w12, [x1, #N_END]
    b     Lw_next

Lw_delim:                                   // first what this run closes, inside out, then what it opens, outside in
    cmp   w1, w14
    b.lo  1f
    bl    Lw_before
1:  DREC  x4, x3, x5
    ldrb  w5, [x4, #8]                      // 2: strikethrough
    mov   w6, #K_StrongEmphasis
    mov   w7, #K_EmphasisMark
    cmp   w5, #2
    b.ne  2f
    mov   w6, #K_Strikethrough
    mov   w7, #K_StrikethroughMark
2:  add   w0, w0, w13                       // position, absolute
    ldp   w2, w3, [x4, #16]                 // first group, count
    cbz   w3, Lw_opens
Lw_cgroup:
    DREC  x5, x2, x1
    ldr   w1, [x5, #32]
    ldr   w5, [x5, #40]
    add   x5, x10, x5, lsl #4               // outermost node of the group
    add   x5, x5, x1, lsl #4
    and   x19, x1, #1
    add   x5, x5, x19, lsl #4
    sub   x5, x5, #32                       // innermost node: outermost + 2 * (levels - 1)
3:  cmp   x11, x8
    b.hi  Loom
    cmp   w1, #2
    mov   w19, #2
    csel  w19, w1, w19, lo                  // 2 characters, or the odd one at last
    add   w20, w0, w19
    add   w12, w12, #1
    stp   w0, w20, [x11]
    stp   w7, w12, [x11, #8]
    add   x11, x11, #16
    str   w20, [x5, #N_TO]
    str   w12, [x5, #N_END]
    sub   x5, x5, #32
    mov   w0, w20
    subs  w1, w1, w19
    b.ne  3b
    add   w2, w2, #1
    subs  w3, w3, #1
    b.ne  Lw_cgroup
Lw_opens:
    ldr   w2, [x4, #12]
    cbz   w2, Lw_next
    ldr   w0, [x4, #4]
    add   w0, w0, w13
Lw_ogroup:
    DREC  x5, x2, x1
    ldp   w1, w2, [x5, #32]
    str   w12, [x5, #40]
    tbz   w1, #0, 1f
    mov   w19, #1
    mov   w20, #K_Emphasis
    b     2f
1:  mov   w19, #2
    mov   w20, w6
2:  cmp   x11, x8
    b.hi  Loom
    add   w3, w0, w19
    str   w0, [x11]
    str   w20, [x11, #8]
    add   w12, w12, #2
    stp   w0, w3, [x11, #16]
    stp   w7, w12, [x11, #24]
    add   x11, x11, #32
    mov   w0, w3
    subs  w1, w1, w19
    b.ne  1b
    cbnz  w2, Lw_ogroup
    b     Lw_next

// Lw_mark, Lw_before and Lw_one share x8-x17 with the loop above on purpose: x11, x12, x14-x16 are their results.
// Block marks. A mark goes before the first node that ends at or after it and does not start before it; into the
// node when that one starts before it.
Lw_mark:                                    // write one mark, load the next
    cmp   x11, x8
    b.hi  Loom
    ldr   q0, [x16], #16
    add   w12, w12, #1
    str   q0, [x11], #16
    stur  w12, [x11, #-4]
    mov   w14, #-1
    mov   w15, #-1
    cmp   x16, x17
    b.eq  1f
    ldp   w15, w14, [x16]
    sub   w15, w15, w13
    sub   w14, w14, w13
1:  ret
Lw_before:                                  // marks that go before the node w0..w1; keeps x0-x7
    mov   x19, x30
1:  cmp   w15, w0
    b.hi  2f
    cmp   w14, w1
    b.hi  2f
    bl    Lw_mark
    b     1b
2:  ret   x19                               // lint: ok callee-saved

Lw_marked:                                  // a plain token that ends at or after the next mark
    bl    Lw_before
    cmp   w1, w14
    b.lo  Lw_copy
    mov   x4, x11                           // the token holds a mark
    mov   w5, w1
    mov   w6, w3
    bl    Lw_one
1:  subs  w6, w6, #1
    b.eq  4f
    cmp   x11, x8
    b.hi  Loom
    ldp   w0, w1, [x9]
    ldr   w2, [x9, #8]
    add   x9, x9, #16
    bl    Lw_before
    mov   x7, x11
    bl    Lw_one
2:  cmp   w14, w1
    b.hi  3f
    bl    Lw_mark
    b     2b
3:  str   w12, [x7, #N_END]
    b     1b
4:  cmp   w14, w5
    b.hi  5f
    bl    Lw_mark
    b     4b
5:  str   w12, [x4, #N_END]
    b     Lw_next
Lw_one:                                     // node w0..w1 kind w2, end still open
    add   w3, w0, w13
    str   w3, [x11]
    add   w3, w1, w13
    stp   w3, w2, [x11, #4]
    add   x11, x11, #16
    add   w12, w12, #1
    ret

Lw_done:
    cmp   x16, x17                          // lint: ok dead-reg
    b.eq  1f
    bl    Lw_mark                           // lint: ok dead-reg
    b     Lw_done
1:  ldr   x0, [sp, #F_NODES]
    ldr   x4, [x0, #A_CUR]                  // first node of this leaf
    sub   x3, x11, x4
    lsr   x3, x3, #4
    mov   w1, #4990
    cmp   x3, x1
    b.hi  Lw_deep                           // enough nodes for 2500 levels
Lw_ret:
    ldr   x0, [sp, #F_NODES]
    str   x11, [x0, #A_CUR]
    mov   sp, x29
    ldp   x19, x20, [sp, #16]
    ldp   x21, x22, [sp, #32]
    ldp   x23, x24, [sp, #48]
    ldp   x25, x26, [sp, #64]
    ldp   x27, x28, [sp, #80]
    ldp   x29, x30, [sp], #96
    ret

// lezer's Tree.build stops at 2500 levels: below a node of level F_DEPTH that is longer than 1024 UTF-16 units it keeps
// only the leaves (takeFlatNode in @lezer/common). Shorter ones go to a flat buffer whole. Same result here:
// pass 1 marks the lost nodes and numbers the others, pass 2 closes the gaps.
// x4 first node  x3 count  x11 end  w5 index of x4  x6 stack of open `end`s, depth x14  x7 new index of each node
Lw_deep:
    ldr   x6, [sp, #F_PBASE]                // P and D are done with: their memory is free
    add   x7, x6, x3, lsl #2
    add   x1, x7, x3, lsl #2
    add   x1, x1, #4
    cmp   x1, x25
    b.hi  Loom
    ldr   w13, [sp, #F_DEPTH]
    ldr   w12, [sp, #F_BASE]
    ldr   x19, [sp, #F_TEXT]
    sub   x5, x4, x10
    lsr   x5, x5, #4
    mov   x0, x4
    mov   w1, w5                            // index
    mov   x14, #0
    mov   w15, w5                           // new index
    mov   w16, #0                           // nodes before this index lose their inner structure
    mov   w17, #0                           // something was lost
    mov   x9, x7
1:  cbz   x14, 2f
    sub   x2, x14, #1
    ldr   w2, [x6, x2, lsl #2]
    cmp   w2, w1
    b.hi  2f
    sub   x14, x14, #1
    b     1b
2:  str   w15, [x9], #4
    ldr   w3, [x0, #N_END]
    add   w8, w1, #1
    cmp   w3, w8
    b.eq  5f                                // a leaf stays
    mov   x2, x14
    str   w3, [x6, x14, lsl #2]
    add   x14, x14, #1
    cmp   w1, w16
    b.hs  3f
    ldr   w2, [x0, #N_KIND]
    orr   w2, w2, #0x80000000
    str   w2, [x0, #N_KIND]
    mov   w17, #1
    b     6f
3:  cmp   w2, w13
    b.ne  5f
    ldp   w20, w21, [x0]                    // more than 1024 UTF-16 units?
    sub   w20, w20, w12
    sub   w21, w21, w12
    mov   w22, #0
4:  cmp   w20, w21
    b.hs  5f
    ldrb  w2, [x19, x20]
    add   w20, w20, #1
    and   w23, w2, #0xc0
    cmp   w23, #0x80
    cinc  w22, w22, ne
    cmp   w2, #0xf0
    cinc  w22, w22, hs
    cmp   w22, #1024
    b.ls  4b
    mov   w16, w3
5:  add   w15, w15, #1
6:  add   x0, x0, #16
    mov   w1, w8
    cmp   x0, x11
    b.lo  1b
    str   w15, [x9]
    cbz   w17, Lw_ret
    mov   x0, x4
7:  ldp   w1, w2, [x4]
    ldp   w3, w8, [x4, #8]
    add   x4, x4, #16
    tbnz  w3, #31, 8f
    sub   w8, w8, w5
    ldr   w8, [x7, x8, lsl #2]
    stp   w1, w2, [x0]
    stp   w3, w8, [x0, #8]
    add   x0, x0, #16
8:  cmp   x4, x11
    b.lo  7b
    mov   x11, x0
    b     Lw_ret
