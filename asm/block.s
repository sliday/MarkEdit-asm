// block.s: Markdown block parser, a port of the block half of @lezer/markdown 1.8.3 + GFM.
//   _md_parse(x0 text, x1 len, x2 node arena, x3 scratch arena) -> x0 nodes, x1 count
//   _md_blocks: the same, but the inside of headings, paragraphs, tasks and cells stays empty (for the outline)
//
// Text: LF line ends, valid UTF-8, 64 readable zero bytes after it. The node array starts at the BASE of the node
// arena, so `end` indices are (address - base) / 16. scratch.cur is put back on return.
//
// How the tree is made. lezer builds a tree bottom-up. Here each node is written in pre-order when it opens, and `to`
// and `end` are patched when it closes. A line belongs to a stack of open containers (quote, list, item); the stack is
// an array in the scratch arena, so nesting depth costs no machine stack.
//
// Scratch, from low to high:
//   [frames 0..n)[quote marks of the open leaf)[quote marks of the current line)[copy of leaf text)[inline's own]
// Frames only grow while no mark is live. "Append the marks of this line to the leaf" is then one pointer move.
//
// Leaf text is passed to the inline parser as a pointer into the document. Only if quote marks lie inside it, it is
// copied and each mark becomes a space (lezer's "scrub": it also turns tabs of the prefix into spaces, which no rule
// can tell apart).
//
// Columns are lezer's: a tab goes to the next multiple of 4, any other UTF-16 unit is 1.
//
// Registers, live through the whole parse. Helpers use x0-x17 only, unless they say so.
TEXT  .req x19          // start of the document
LS    .req x20          // current line: start
LE    .req x21          // current line: end (at its LF or at the end of the text)
POS   .req x22          // first non-space byte after the container prefix; == LE on a blank line
IND   .req w23          // column of POS
BIND  .req w24          // column where the content of the innermost matched container starts (lezer baseIndent)
BPOS  .req x25          // position of that column (lezer basePos)
NODE  .req x26          // next free node
ST    .req x27          // state block on the machine stack
NEXT  .req w28          // byte at POS, or NONE

.include "defs.inc"
.section __TEXT,__text,regular,pure_instructions
.build_version macos, 14, 0
.globl _md_parse, _md_blocks

.set NONE, 0x100

// Container frame, 16 bytes. Frame 0 is the Document.
.set F_TYPE,  0         // u8  node kind
.set F_BLANK, 1         // u8  item: its first line is empty
.set F_VALUE, 4         // u32 item: content column relative to the parent; list: marker byte
.set F_TO,    8         // u32 end offset known so far
.set F_NODE,  12        // u32 node index

// State block
.set S_END,   0         // end of the text
.set S_FB,    8         // frame 0
.set S_FT,    16        // one past the last frame
.set S_FD,    24        // first frame that the current line did not match; == S_FT if all matched
.set S_MNEXT, 32        // where the next line stores its marks
.set S_MBASE, 40        // marks of the current line: start
.set S_MEND,  48        //                            end
.set S_NBASE, 56        // node 0
.set S_NLIM,  64        // end of node space
.set S_SLIM,  72        // end of scratch space
.set S_NAR,   80        // node arena
.set S_SAR,   88        // scratch arena
.set S_HRF,   96        // rule cache: a byte at this address stops a rule made of S_HRC
.set S_HRC,   104       // u32
.set S_BCOL,  108       // u32 true column of BPOS (BIND can point into the middle of a tab)
.set S_LAST,  112       // u32 end offset of the newest child of the open container
.set S_NBUL,  116       // u32 open bullet lists
.set S_NORD,  120       // u32 open ordered lists
.set S_ATEND, 124       // u32 1 after the last line
.set S_PIPE,  128       // u64 not 0: the line holds a '|'
.set S_LFS,   136       // open leaf: start
.set S_CEND,  144       //            end of its last accepted line
.set S_TB,    152       // u32 table: 0 no, 1 header seen, 2 failed, 3 a table
.set S_TASK,  156       // u32 leaf is a task
.set S_RSTG,  160       // s32 link reference: -1 no, 0 label, 1 URL, 2 URL done, 3 title done
.set S_RESC,  164       // u32 an unfinished scan: last byte was a backslash
.set S_RPOS,  168       // where the next part starts
.set S_RSCAN, 176       // unfinished label or title: where the scan stopped, 0 = none
.set S_RLEFT, 184       // u32 label: UTF-16 units left of 1000
.set S_RNWS,  188       // u32 label: a non-space was seen
.set S_RELT,  192       // up to 4 parts: {from, to} pointers: label, colon, URL, title
.set S_T0,    256       // short-lived locals
.set S_T1,    264
.set S_T2,    272
.set S_SAVE,  280       // scratch.cur of the caller
.set S_BKEY,  288       // blank-line cache: from this frame on (0 = no cache) ...
.set S_BSTOP, 296       // ... a blank rest of line matches up to this frame ...
.set S_BWID,  304       // ... and the base column grows by this (u32)
.set S_NOINL, 308       // u32 1: blocks only
.set S_SIZE,  320

// Start-of-line classes
.set C_FENCE, 1
.set C_QUOTE, 2
.set C_DASH,  3         // - *
.set C_UNDER, 4
.set C_PLUS,  5
.set C_DIGIT, 6
.set C_HASH,  7
.set C_HTML,  8

// CLASS out: class of NEXT
.macro CLASS out, tmp
    LA    \tmp, Lclass
    ldrb  \out, [\tmp, w28, uxtw]
.endm

// IFNSP reg, lab: branch to \lab if \reg is not a space or tab
.macro IFNSP reg, lab
    cmp   \reg, #32
    ccmp  \reg, #9, #4, ne
    b.ne  \lab
.endm

// ------------------------------------------------------------------ entry
.p2align 4
_md_blocks:
    mov   w4, #1
    b     Lparse
.p2align 4
_md_parse:
    mov   w4, #0
Lparse:
    stp   x29, x30, [sp, #-96]!
    mov   x29, sp
    stp   x19, x20, [sp, #16]
    stp   x21, x22, [sp, #32]
    stp   x23, x24, [sp, #48]
    stp   x25, x26, [sp, #64]
    stp   x27, x28, [sp, #80]
    sub   sp, sp, #S_SIZE
    mov   ST, sp
    mov   x9, sp
    mov   x10, #S_SIZE
1:  stp   xzr, xzr, [x9], #16
    subs  x10, x10, #16
    b.ne  1b
    str   w4, [ST, #S_NOINL]
    mov   TEXT, x0
    add   x9, x0, x1
    str   x9, [ST, #S_END]
    stp   x2, x3, [ST, #S_NAR]
    ldr   NODE, [x2, #A_BASE]
    ldr   x9, [x2, #A_LIMIT]
    sub   x9, x9, NODE
    and   x9, x9, #~15
    add   x9, x9, NODE
    stp   NODE, x9, [ST, #S_NBASE]
    ldp   x9, x10, [x3, #A_CUR]
    str   x10, [ST, #S_SLIM]
    add   x9, x9, #15
    and   x9, x9, #~15
    stp   x9, x9, [ST, #S_FB]
    mov   w0, #K_Document
    mov   w1, #0
    mov   x2, TEXT
    mov   LE, TEXT                      // end 0
    ldr   x3, [x3, #A_CUR]
    str   x3, [ST, #S_SAVE]
    bl    push_frame
    ldr   x9, [ST, #S_FT]
    str   x9, [ST, #S_MNEXT]
    bl    first_line

// One turn per block. First: containers that end here, with the quote marks that still belong to them.
Ladvance:
    ldp   x9, x10, [ST, #S_MBASE]
    ldp   x11, x12, [ST, #S_FT]
    cmp   x11, x12
    ccmp  x9, x10, #0, eq
    b.eq  Lprefix_done
Lclose:
    ldp   x11, x12, [ST, #S_FT]
    mov   w13, #-1
    cmp   x11, x12
    b.eq  1f
    ldr   w13, [x11, #(F_TO-16)]
1:  cmp   x9, x10
    b.hs  2f
    ldp   w0, w1, [x9]
    cmp   w0, w13
    b.hs  2f
    add   x9, x9, #16
    mov   w2, #K_QuoteMark
    bl    emit_off
    b     1b
2:  ldp   x11, x12, [ST, #S_FT]
    cmp   x11, x12
    b.eq  Lprefix_done
    bl    pop_frame
    b     Lclose
Lprefix_done:
    cmp   POS, LE
    b.lo  Lstart
    bl    next0
    cbnz  w0, Ladvance

Lfinish:
    ldr   x9, [ST, #S_FB]
    add   x9, x9, #16
    ldr   x10, [ST, #S_FT]
    cmp   x9, x10
    b.hs  1f
    bl    pop_frame
    b     Lfinish
1:  sub   w9, w20, w19
    str   w9, [ST, #S_LAST]
    bl    pop_frame                     // the Document
    ldr   x2, [ST, #S_NAR]
    str   NODE, [x2, #A_CUR]
    ldr   x3, [ST, #S_SAR]
    ldr   x9, [ST, #S_SAVE]
    str   x9, [x3, #A_CUR]
    ldr   x0, [ST, #S_NBASE]
    sub   x1, NODE, x0
    lsr   x1, x1, #4
    mov   sp, x29
    ldp   x19, x20, [sp, #16]
    ldp   x21, x22, [sp, #32]
    ldp   x23, x24, [sp, #48]
    ldp   x25, x26, [sp, #64]
    ldp   x27, x28, [sp, #80]
    ldp   x29, x30, [sp], #96
    ret

// ------------------------------------------------------------------ block starts
Lreline:                                // a container opened: look at the rest of the line
    bl    forward
Lstart:
    add   w9, BIND, #4
    cmp   IND, w9
    b.ge  Lindented
    CLASS w9, x10
    adr   x10, Lstart_jump
    add   x10, x10, w9, uxtw #2
    br    x10
Lstart_jump:
    b     Lleaf
    b     Lfence
    b     Lquote
    b     Ldash
    b     Lunder
    b     Lbullet
    b     Lordered
    b     Latx
    b     Lhtml

// > quote
Lquote:
    mov   w0, #K_Blockquote
    mov   w1, #0
    mov   x2, POS
    bl    push_frame
    mov   x0, POS
    add   x1, POS, #1
    mov   w2, #K_QuoteMark
    bl    emit
    add   BPOS, POS, #1
    add   BIND, IND, #1
    cmp   BPOS, LE
    b.hs  1f
    ldrb  w9, [BPOS]
    cmp   w9, #32                       // only a space here; a later line also takes a tab
    cinc  BPOS, BPOS, eq
    cinc  BIND, BIND, eq
1:  str   BIND, [ST, #S_BCOL]
    b     Lreline

Ldash:
    bl    is_rule
    cbz   w0, Lbullet
    b     Lrule
Lunder:
    bl    is_rule
    cbz   w0, Lleaf
Lrule:
    str   POS, [ST, #S_T0]
    bl    next0
    bl    prev_end
    mov   x1, x0
    ldr   x0, [ST, #S_T0]
    mov   w2, #K_HorizontalRule
    bl    emit
    b     Ladvance

Lbullet:
    add   x9, POS, #1
    cmp   x9, LE
    b.hs  1f
    ldrb  w10, [x9]
    IFNSP w10, Lleaf
1:  mov   w0, #1
    mov   w3, #K_BulletList
    b     Llist_item
Lordered:
    mov   w0, #0
    bl    is_ordered
    cbz   w0, Lleaf
    mov   w3, #K_OrderedList
// w0 = marker size, w3 = list kind
Llist_item:
    str   x0, [ST, #S_T0]
    ldr   x9, [ST, #S_FT]
    ldrb  w9, [x9, #(F_TYPE-16)]
    cmp   w9, w3
    b.eq  1f
    add   x9, POS, x0
    ldurb w1, [x9, #-1]                 // the marker byte names the list
    mov   w0, w3
    mov   x2, BPOS
    bl    push_frame
1:  ldr   x0, [ST, #S_T0]
    add   x9, POS, x0                   // after the marker
    add   w10, IND, w0                  // its column
    mov   x11, x9
    mov   w12, w10
2:  cmp   x11, LE
    b.hs  4f                            // nothing after the marker
    ldrb  w13, [x11]
    cmp   w13, #32
    b.eq  3f
    cmp   w13, #9
    b.ne  5f
    orr   w12, w12, #3
3:  add   w12, w12, #1
    add   x11, x11, #1
    b     2b
5:  add   w14, w10, #5
    cmp   w12, w14
    b.lt  6f
4:  mov   x11, x9                       // content starts one column after the marker
    add   w14, w10, #1
    cmp   x9, LE
    mov   w12, w10
    b.hs  7f
    ldrb  w13, [x11], #1
    orr   w12, w10, #3
    cmp   w13, #9
    csel  w12, w12, w10, eq
    add   w12, w12, #1
    b     7f
6:  mov   w14, w12
7:  // x11 = base position, w12 = its column, w14 = base column
    stp   x11, x12, [ST, #S_T1]
    str   x14, [ST, #S_RELT]  // S_RELT is free: no leaf is open
    sub   w1, w14, BIND
    mov   w0, #K_ListItem
    mov   x2, BPOS
    bl    push_frame
    mov   x0, POS
    ldr   x1, [ST, #S_T0]
    add   x1, POS, x1
    mov   w2, #K_ListMark
    bl    emit
    ldp   BPOS, x12, [ST, #S_T1]
    str   w12, [ST, #S_BCOL]
    ldr   w24, [ST, #S_RELT]
    ldr   x9, [ST, #S_FT]
    cmp   BPOS, LE
    cset  w10, eq
    sturb w10, [x9, #(F_BLANK-16)]
    b     Lreline

// # heading
Latx:
    bl    is_atx
    cbz   w0, Lleaf
    str   x0, [ST, #S_T0]               // level
    mov   x9, LE                        // end without trailing space
1:  cmp   x9, POS
    b.ls  2f
    ldurb w10, [x9, #-1]
    cmp   w10, #32
    ccmp  w10, #9, #4, ne
    b.ne  2f
    sub   x9, x9, #1
    b     1b
2:  mov   x10, x9                       // start of a closing run of #
3:  cmp   x10, POS
    b.ls  4f                            // the whole line is the run: no closing mark
    ldurb w11, [x10, #-1]
    cmp   w11, #'#'
    b.ne  5f
    sub   x10, x10, #1
    b     3b
5:  cmp   x10, x9
    b.eq  4f
    cmp   w11, #32
    ccmp  w11, #9, #4, ne
    b.eq  6f
4:  mov   x10, LE
6:  stp   x9, x10, [ST, #S_T1]
    str   NODE, [ST, #S_RELT]
    add   w2, w0, #(K_ATXHeading1-1)
    mov   x0, POS
    mov   x1, LE
    bl    emit
    ldr   x1, [ST, #S_T0]
    mov   x0, POS
    add   x1, POS, x1
    mov   w2, #K_HeaderMark
    bl    emit
    ldr   x9, [ST, #S_T0]
    ldr   x10, [ST, #S_T2]
    add   x0, POS, x9
    add   x0, x0, #1
    sub   x1, x10, x0
    mov   x2, x0
    mov   x5, #0
    mov   x6, #0
    ldr   x7, [ST, #S_FT]                // S_MEND is stale: frames may have grown over it
    bl    inline
    ldp   x1, x0, [ST, #S_T1]
    cmp   x0, LE
    b.hs  7f
    mov   w2, #K_HeaderMark
    bl    emit
7:  ldr   x0, [ST, #S_RELT]
    mov   x1, LE
    bl    close
    bl    next0
    b     Ladvance

// ``` fenced code
Lfence:
    bl    is_fence
    cbz   x0, Lleaf
    sub   x9, x0, POS
    stp   x9, NODE, [ST, #S_T0]         // fence length, node
    str   w28, [ST, #S_RELT]            // fence byte
    str   x0, [ST, #S_T2]
    mov   x0, POS
    mov   x1, LE
    mov   w2, #K_FencedCode
    bl    emit
    mov   x0, POS
    ldr   x1, [ST, #S_T2]
    mov   w2, #K_CodeMark
    bl    emit
    ldr   x0, [ST, #S_T2]
    bl    skip_space
    mov   x1, LE
1:  cmp   x1, x0
    b.ls  2f
    ldurb w9, [x1, #-1]
    IFNSP w9, 3f
    sub   x1, x1, #1
    b     1b
3:  mov   w2, #K_CodeInfo
    bl    emit
2:  mov   w9, #1                        // bit 0 first line, bit 1 text seen, bit 2 line seen
    str   w9, [ST, #S_RELT+4]
Lfence_line:
    bl    next0
    cbz   w0, Lfence_end
    ldp   x9, x10, [ST, #S_FT]
    cmp   x10, x9
    b.lo  Lfence_end
    ldr   w12, [ST, #S_RELT]
    mov   x0, POS
    sub   w9, IND, BIND
    cmp   w9, #4
    b.ge  2f
1:  cmp   x0, LE
    b.hs  2f
    ldrb  w9, [x0]
    cmp   w9, w12
    b.ne  2f
    add   x0, x0, #1
    b     1b
2:  ldr   x10, [ST, #S_T0]
    sub   x9, x0, POS
    cmp   x9, x10
    b.lo  Lfence_text
    str   x0, [ST, #S_T2]
    bl    skip_space
    cmp   x0, LE
    b.ne  Lfence_text
    bl    emit_line_marks               // the closing fence
    ldr   w9, [ST, #S_RELT+4]
    and   w9, w9, #6
    cmp   w9, #4                        // only empty lines before: their one LF is text
    b.ne  1f
    sub   x0, LS, #1
    mov   x1, LS
    bl    code_text
1:  mov   x0, POS
    ldr   x1, [ST, #S_T2]
    mov   w2, #K_CodeMark
    bl    emit
    bl    next0
    b     Lfence_end
Lfence_text:
    ldr   w9, [ST, #S_RELT+4]
    tbnz  w9, #0, 1f
    orr   w9, w9, #2
    str   w9, [ST, #S_RELT+4]
    sub   x0, LS, #1
    mov   x1, LS
    bl    code_text
1:  bl    emit_line_marks
    ldr   w9, [ST, #S_RELT+4]
    orr   w9, w9, #4
    and   w9, w9, #~1
    cmp   BPOS, LE
    b.hs  2f
    orr   w9, w9, #2
    str   w9, [ST, #S_RELT+4]
    mov   x0, BPOS
    mov   x1, LE
    bl    code_text
    b     Lfence_line
2:  str   w9, [ST, #S_RELT+4]
    b     Lfence_line
Lfence_end:
    bl    prev_end
    mov   x1, x0
    ldr   x0, [ST, #S_T1]
    bl    close
    b     Ladvance

// Indented code. Blank lines are written at once and taken back if no more code follows them.
//   T0 node  T1 end so far  T2 NODE before the first pending blank line, 0 = none
//   RELT u32 base column, u32 `to` of the last node before the pending lines  RELT+8 marks of the pending lines
Lindented:
    str   w9, [ST, #S_RELT]
    str   NODE, [ST, #S_T0]
    str   xzr, [ST, #S_T2]
    mov   w0, w9
    bl    find_column
    str   x0, [ST, #S_RELT+16]
    mov   x1, LE
    mov   w2, #K_CodeBlock
    bl    emit
    ldr   x0, [ST, #S_RELT+16]
    mov   x1, LE
    str   x1, [ST, #S_T1]
    mov   w2, #K_CodeText
    bl    emit
    ldr   x9, [ST, #S_FT]
    str   x9, [ST, #S_MNEXT]
Lind_line:
    bl    next_line
    cbz   w0, Lind_end
    ldp   x9, x10, [ST, #S_FT]
    cmp   x10, x9
    b.lo  Lind_end
    cmp   POS, LE
    b.lo  1f
    ldr   x9, [ST, #S_T2]
    cbnz  x9, 3f
    ldur  w10, [NODE, #(N_TO-16)]
    str   w10, [ST, #S_RELT+4]
    ldr   x10, [ST, #S_MBASE]
    str   x10, [ST, #S_RELT+8]
    str   NODE, [ST, #S_T2]
3:  sub   x0, LS, #1
    mov   x1, LS
    bl    code_text
    bl    emit_line_marks
    ldr   x9, [ST, #S_MEND]             // keep these marks
    str   x9, [ST, #S_MNEXT]
    b     Lind_line
1:  ldr   w9, [ST, #S_RELT]
    cmp   IND, w9
    b.lt  Lind_end
    str   xzr, [ST, #S_T2]
    sub   x0, LS, #1
    mov   x1, LS
    bl    code_text
    bl    emit_line_marks
    str   LE, [ST, #S_T1]
    add   w0, BIND, #4
    bl    find_column
    cmp   x0, LE
    b.hs  2f
    mov   x1, LE
    bl    code_text
2:  ldr   x9, [ST, #S_FT]
    str   x9, [ST, #S_MNEXT]
    b     Lind_line
Lind_end:
    ldr   x9, [ST, #S_T2]
    cbz   x9, 1f
    mov   NODE, x9
    ldp   w10, w11, [ST, #S_RELT]
    stur  w11, [NODE, #(N_TO-16)]
    ldr   x10, [ST, #S_RELT+8]
    str   x10, [ST, #S_MBASE]           // marks of the dropped lines join those of this line
1:  ldp   x0, x1, [ST, #S_T0]
    bl    close
    b     Ladvance

// HTML block
Lhtml:
    mov   w0, #0
    bl    is_html
    tbnz  w0, #31, Lleaf
    str   x0, [ST, #S_T0]
    str   NODE, [ST, #S_T1]
    mov   w2, #K_HTMLBlock
    mov   w9, #K_CommentBlock
    cmp   w0, #1
    csel  w2, w9, w2, eq
    mov   w9, #K_ProcessingInstructionBlock
    cmp   w0, #2
    csel  w2, w9, w2, eq
    mov   x0, POS
    mov   x1, LE
    bl    emit
1:  ldr   w0, [ST, #S_T0]
    bl    html_end
    cbnz  w0, 2f
    bl    next0
    cbz   w0, 2f
    ldp   x9, x10, [ST, #S_FT]
    cmp   x10, x9
    b.lo  3f                            // a container ended: this line is not ours
    bl    emit_line_marks
    b     1b
2:  ldr   w9, [ST, #S_T0]
    cmp   w9, #5                        // kinds 5 and 6 end before a blank line
    b.hs  3f
    bl    next0
3:  bl    prev_end
    mov   x1, x0
    ldr   x0, [ST, #S_T1]
    bl    close
    b     Ladvance

// ------------------------------------------------------------------ leaf blocks: paragraph and what grows out of it
Lleaf:
    cmp   POS, LE
    b.lo  1f
    bl    next0
    cbnz  w0, Ladvance
    b     Lfinish
1:  stp   POS, LE, [ST, #S_LFS]
    str   xzr, [ST, #S_TB]
    mov   w9, #-1
    str   w9, [ST, #S_RSTG]
    ldr   x9, [ST, #S_FT]
    str   x9, [ST, #S_MNEXT]
    ldr   x10, [ST, #S_PIPE]
    cbz   x10, 2f
    mov   x0, POS
    mov   x1, LE
    bl    has_pipe
    str   w0, [ST, #S_TB]
2:  cmp   NEXT, #'['
    b.ne  Lleaf_line
    ldr   x9, [ST, #S_FT]
    ldrb  w9, [x9, #(F_TYPE-16)]
    cmp   w9, #K_ListItem
    b.ne  3f
    sub   x9, LE, POS                   // [ ] [x] [X] and a space
    cmp   x9, #4
    b.lo  3f
    ldr   w9, [POS]
    ubfx  w10, w9, #8, #8
    orr   w11, w10, #32
    cmp   w10, #32
    mov   w12, #'x'
    ccmp  w11, w12, #4, ne
    b.ne  3f
    ubfx  w10, w9, #16, #8
    cmp   w10, #']'
    b.ne  3f
    lsr   w10, w9, #24
    IFNSP w10, 3f
    mov   w10, #1
    str   w10, [ST, #S_TASK]
3:  stp   wzr, wzr, [ST, #S_RSTG]
    str   xzr, [ST, #S_RSCAN]
    mov   x9, #1000
    str   x9, [ST, #S_RLEFT]            // and S_RNWS = 0
    str   POS, [ST, #S_RPOS]
    ldr   x0, [ST, #S_CEND]
    ldr   x1, [ST, #S_MNEXT]
    bl    ref_advance

Lleaf_line:
    bl    next_line
    cbz   w0, Lleaf_done
    cmp   POS, LE
    b.hs  Lleaf_done
    sub   w9, IND, BIND
    cmp   w9, #4
    b.ge  Lleaf_goes_on                 // too deep to start a block
    CLASS w9, x10
    adr   x10, Lstop_jump
    add   x10, x10, w9, uxtw #2
    br    x10
Lstop_jump:
    b     Lstop_table
    b     Lstop_fence
    b     Lleaf_done                    // quote
    b     Lstop_dash
    b     Lstop_rule
    b     Lstop_bullet
    b     Lstop_ordered
    b     Lstop_atx
    b     Lstop_html
Lstop_fence:
    bl    is_fence
    cbnz  x0, Lleaf_done
    b     Lstop_table
Lstop_dash:
Lstop_bullet:                           // needs content, or a list around it
    add   x9, POS, #1
    cmp   x9, LE
    b.hs  1f
    ldrb  w10, [x9]
    IFNSP w10, 2f
1:  ldr   w10, [ST, #S_NBUL]
    cbnz  w10, Lleaf_done
    add   x0, POS, #2
    bl    skip_space
    cmp   x0, LE
    b.lo  Lleaf_done
2:  cmp   NEXT, #'+'
    b.eq  Lstop_table
Lstop_rule:
    bl    is_rule
    cbz   w0, Lstop_table
    cmp   NEXT, #'-'
    b.ne  Lleaf_done
    ldp   x9, x10, [ST, #S_FT]
    cmp   x9, x10
    b.ne  Lleaf_done
    bl    is_underline                  // a setext underline wins
    cbz   x0, Lleaf_done
    b     Lstop_table
Lstop_ordered:
    mov   w0, #1
    bl    is_ordered
    cbnz  w0, Lleaf_done
    b     Lstop_table
Lstop_atx:
    bl    is_atx
    cbnz  w0, Lleaf_done
    b     Lstop_table
Lstop_html:
    mov   w0, #1
    bl    is_html
    tbz   w0, #31, Lleaf_done
Lstop_table:                            // this line is a table header if the next one is its delimiter
    ldr   w9, [ST, #S_TB]
    ldr   x10, [ST, #S_PIPE]
    cbnz  w9, Lleaf_goes_on
    cbz   x10, Lleaf_goes_on
    bl    table_follows
    cbnz  w0, Lleaf_done

Lleaf_goes_on:
    ldr   w9, [ST, #S_RSTG]
    tbnz  w9, #31, 1f
    mov   x0, LE
    ldr   x1, [ST, #S_MEND]
    bl    ref_advance
    cbz   x0, 1f
    cmp   x0, LE
    b.hs  1f
    bl    ref_emit                      // the reference ended before this line
    b     Ladvance
1:  ldr   w9, [ST, #S_TB]
    cmp   w9, #1
    b.ne  2f
    bl    table_second
2:  ldp   x9, x10, [ST, #S_FT]
    cmp   x10, x9
    b.lo  3f
    bl    is_underline
    cbnz  x0, Lsetext
3:  str   LE, [ST, #S_CEND]
    ldr   x9, [ST, #S_MEND]
    str   x9, [ST, #S_MNEXT]
    b     Lleaf_line

Lsetext:
    ldr   x9, [ST, #S_MEND]
    str   x9, [ST, #S_MNEXT]
    stp   POS, x0, [ST, #S_T0]
    str   x9, [ST, #S_T2]
    mov   w10, #K_SetextHeading1
    cmp   NEXT, #'='
    cinc  w10, w10, ne
    str   w10, [ST, #S_RELT]
    bl    next_line
    str   NODE, [ST, #S_RELT+8]
    ldp   x0, x1, [ST, #S_LFS]
    ldr   w2, [ST, #S_RELT]
    bl    emit
    ldr   x0, [ST, #S_LFS]
    ldr   x1, [ST, #S_T2]
    bl    leaf_inline
    ldp   x0, x1, [ST, #S_T0]
    mov   w2, #K_HeaderMark
    bl    emit
    bl    prev_end
    mov   x1, x0
    ldr   x0, [ST, #S_RELT+8]
    bl    close
    b     Ladvance

Lleaf_done:
    ldr   w9, [ST, #S_RSTG]
    cmp   w9, #2
    b.lt  1f
    ldr   x0, [ST, #S_RPOS]
    ldr   x1, [ST, #S_CEND]
    ldr   x2, [ST, #S_FT]
    ldr   x3, [ST, #S_MBASE]
    bl    skip_blank
    ldr   x9, [ST, #S_CEND]
    cmp   x0, x9
    b.ne  1f
    bl    ref_emit
    b     Ladvance
1:  ldp   w9, w10, [ST, #S_TB]
    cmp   w9, #3
    b.eq  Ltable
    str   NODE, [ST, #S_T0]
    ldp   x0, x1, [ST, #S_LFS]
    cbnz  w10, 2f
    mov   w2, #K_Paragraph
    bl    emit
    ldr   x0, [ST, #S_LFS]
    b     3f
2:  mov   w2, #K_Task
    bl    emit
    ldr   x0, [ST, #S_LFS]
    add   x1, x0, #3
    mov   w2, #K_TaskMarker
    bl    emit
    ldr   x0, [ST, #S_LFS]
    add   x0, x0, #3
3:  ldr   x1, [ST, #S_MBASE]
    bl    leaf_inline
    ldr   x0, [ST, #S_T0]
    ldr   x1, [ST, #S_CEND]
    bl    close
    b     Ladvance
Ltable:
    bl    table_emit
    b     Ladvance

// ------------------------------------------------------------------ nodes and containers
// emit(x0 from, x1 to, w2 kind): append a node without children. Pointers into the text. Kills x3-x5.
.p2align 4
emit:
    sub   w0, w0, w19
    sub   w1, w1, w19
emit_off:                               // the same with offsets
    ldp   x3, x4, [ST, #S_NBASE]
    cmp   NODE, x4
    b.hs  Loom
    stp   w0, w1, [NODE]
    str   w1, [ST, #S_LAST]
    add   x5, NODE, #16
    sub   x3, x5, x3
    lsr   x3, x3, #4
    stp   w2, w3, [NODE, #N_KIND]
    mov   NODE, x5
    ret
Loom:
    bl    _ar_oom
    brk   #1

// close(x0 node, x1 to): all nodes after it are its descendants. Kills x3.
close:
    sub   w1, w1, w19
    ldr   x3, [ST, #S_NBASE]
    sub   x3, NODE, x3
    lsr   x3, x3, #4
    str   w1, [x0, #N_TO]
    str   w3, [x0, #N_END]
    str   w1, [ST, #S_LAST]
    ret

// code_text(x0 from, x1 to): append CodeText, or lengthen the one that ends at x0
code_text:
    ldp   w3, w4, [NODE, #(N_TO-16)]
    sub   w5, w0, w19
    cmp   w4, #K_CodeText
    ccmp  w3, w5, #0, eq
    mov   w2, #K_CodeText
    b.ne  emit
    sub   w1, w1, w19
    stur  w1, [NODE, #(N_TO-16)]
    ret

// emit_line_marks(): the quote marks of the current line become nodes. Kills x0-x7.
emit_line_marks:
    ldp   x6, x7, [ST, #S_MBASE]
    cmp   x6, x7
    b.ne  1f
    ret
1:  mov   x8, x30
2:  ldp   w0, w1, [x6], #16
    mov   w2, #K_QuoteMark
    bl    emit_off
    cmp   x6, x7
    b.lo  2b
    ret   x8

// push_frame(w0 kind, w1 value, x2 from): open a container; its end is LE until more is known
push_frame:
    mov   x8, x30
    ldr   x6, [ST, #S_FT]
    ldr   x7, [ST, #S_SLIM]
    sub   x7, x7, x6
    cmp   x7, #16
    b.lt  Loom
    ldr   x7, [ST, #S_NBASE]
    sub   x7, NODE, x7
    lsr   x7, x7, #4
    sub   w5, w21, w19
    stp   w0, w1, [x6]                  // F_BLANK = 0
    stp   w5, w7, [x6, #F_TO]
    add   x6, x6, #16
    str   x6, [ST, #S_FT]
    str   x6, [ST, #S_FD]
    str   xzr, [ST, #S_BKEY]
    cmp   w0, #K_BulletList
    b.eq  2f
    cmp   w0, #K_OrderedList
    b.eq  3f
1:  mov   w5, w0
    mov   x0, x2
    mov   w2, w5
    mov   x1, LE
    bl    emit
    str   wzr, [ST, #S_LAST]
    ret   x8
2:  ldr   w6, [ST, #S_NBUL]
    add   w6, w6, #1
    str   w6, [ST, #S_NBUL]
    b     1b
3:  ldr   w6, [ST, #S_NORD]
    add   w6, w6, #1
    str   w6, [ST, #S_NORD]
    b     1b

// pop_frame(): close the innermost container. Kills x0-x7.
pop_frame:
    ldr   x6, [ST, #S_FT]
    ldrb  w0, [x6, #-16]!
    str   x6, [ST, #S_FT]
    str   xzr, [ST, #S_BKEY]
    ldp   w1, w2, [x6, #F_TO]
    ldr   w3, [ST, #S_LAST]
    cmp   w1, w3
    csel  w1, w1, w3, hi
    str   w1, [ST, #S_LAST]
    ldr   x3, [ST, #S_NBASE]
    sub   x4, NODE, x3
    lsr   x4, x4, #4
    add   x2, x3, w2, uxtw #4
    str   w1, [x2, #N_TO]
    str   w4, [x2, #N_END]
    cmp   w0, #K_BulletList
    b.eq  1f
    cmp   w0, #K_OrderedList
    b.eq  2f
    ret
1:  ldr   w4, [ST, #S_NBUL]
    sub   w4, w4, #1
    str   w4, [ST, #S_NBUL]
    ret
2:  ldr   w4, [ST, #S_NORD]
    sub   w4, w4, #1
    str   w4, [ST, #S_NORD]
    ret

// inline(x0 content, x1 len, x2 where it lies in the text, x5 marks, x6 count, x7 free scratch)
inline:
    mov   w8, #0
    b     Linline
inline_cell:                            // the same for a table cell: it lies two levels deeper, which lezer's depth limit sees
    mov   w8, #1
Linline:
    ldr   w9, [ST, #S_NOINL]
    cmp   x1, #0
    ccmp  w9, #0, #0, gt
    b.eq  1f
    ret
1:  stp   x29, x30, [sp, #-16]!
    mov   x29, sp
    sub   x2, x2, TEXT
    ldp   x3, x4, [ST, #S_NAR]
    str   NODE, [x3, #A_CUR]
    add   x7, x7, #15
    and   x7, x7, #~15
    str   x7, [x4, #A_CUR]
    cbnz  w8, 2f
    bl    _md_inline
    b     3f
2:  bl    _md_inline_cell
3:  ldr   x3, [ST, #S_NAR]
    ldr   NODE, [x3, #A_CUR]
    ldp   x29, x30, [sp], #16
    ret

// leaf_inline(x0 start, x1 end of the leaf's marks): inline content start..S_CEND
leaf_inline:
    ldr   w9, [ST, #S_NOINL]
    cbnz  w9, inline
    ldr   x5, [ST, #S_FT]
    sub   x6, x1, x5
    lsr   x6, x6, #4
    mov   x2, x0
    ldr   x7, [ST, #S_MEND]
    ldr   x1, [ST, #S_CEND]
    sub   x1, x1, x0
    cbz   x6, inline
    stp   x29, x30, [sp, #-48]!         // marks inside: copy, then blank them
    mov   x29, sp
    stp   x0, x1, [sp, #16]
    stp   x5, x6, [sp, #32]
    ldr   x9, [ST, #S_SLIM]
    sub   x9, x9, x7
    add   x10, x1, #96
    cmp   x9, x10
    b.lt  Loom
    mov   x1, x0
    mov   x0, x7
    ldr   x2, [sp, #24]
    bl    _memcpy
    ldp   x2, x1, [sp, #16]
    ldp   x5, x6, [sp, #32]
    sub   x9, x2, TEXT
    sub   x9, x0, x9                    // address = x9 + offset in the document
    mov   x10, x5
    mov   x11, x6
    mov   w12, #32
1:  ldr   w13, [x10], #16
    strb  w12, [x9, x13]
    subs  x11, x11, #1
    b.ne  1b
    add   x7, x0, x1
    strb  wzr, [x7]                     // a 0 after the text saves the inline parser its own copy
    add   x7, x7, #64
    bl    inline
    ldp   x29, x30, [sp], #48
    ret

// prev_end() -> x0: end of the line before the current one
prev_end:
    ldr   w0, [ST, #S_ATEND]
    eor   x0, x0, #1
    sub   x0, LS, x0
    ret

// ------------------------------------------------------------------ lines
// skip_space(x0 p) -> x0: first byte that is no space or tab, at most LE (p may lie past LE). Kills w9.
skip_space:
1:  cmp   x0, LE
    b.hs  2f
    ldrb  w9, [x0]
    cmp   w9, #32
    ccmp  w9, #9, #4, ne
    b.ne  2f
    add   x0, x0, #1
    b     1b
2:  ret

// find_nl(x0 p, x1 end) -> x0: address of the next LF, or end
.p2align 4
find_nl:
    movi  v16.16b, #10
1:  cmp   x0, x1
    b.hs  2f
    ldr   q0, [x0], #16
    cmeq  v0.16b, v0.16b, v16.16b
    shrn  v0.8b, v0.8h, #4
    fmov  x9, d0
    cbz   x9, 1b
    rbit  x9, x9
    clz   x9, x9
    sub   x0, x0, #16
    add   x0, x0, x9, lsr #2
    cmp   x0, x1
2:  csel  x0, x0, x1, lo
    ret

// find_column(w0 column) -> x0: first position of the line at or after that column. The column is not left of BPOS.
// Text can lie on the way, so units count: 4-byte characters are two, and the split point is their middle.
find_column:
    mov   x1, BPOS
    ldr   w2, [ST, #S_BCOL]
1:  cmp   x1, LE
    ccmp  w2, w0, #0, lo
    b.ge  3f
    ldrb  w3, [x1], #1
    cmp   w3, #9
    b.eq  2f
    add   w2, w2, #1
    cmp   w3, #0xc0
    b.lo  1b
    add   x1, x1, #1                    // 2 bytes
    cmp   w3, #0xe0
    b.lo  1b
    cmp   w3, #0xf0
    b.hs  4f
    add   x1, x1, #1                    // 3 bytes
    b     1b
4:  cmp   w2, w0
    b.ge  3f
    add   x1, x1, #2
    add   w2, w2, #1
    b     1b
2:  orr   w2, w2, #3
    add   w2, w2, #1
    b     1b
3:  mov   x0, x1
    ret

// forward(): after BPOS moved right, find the next non-space byte and its column. Kills x9-x11.
.p2align 4
forward:
    cmp   BPOS, POS
    b.ls  9f
1:  ldrb  w9, [POS], #1
    cmp   w9, #9
    b.ne  2f
    orr   IND, IND, #3
2:  add   IND, IND, #1
    cmp   POS, BPOS
    b.lo  1b
skip_indent:                            // the same from POS on
    mov   NEXT, #NONE
3:  cmp   POS, LE
    b.hs  9f
    ldrb  w9, [POS]
    cmp   w9, #32
    b.eq  4f
    cmp   w9, #9
    b.ne  5f
    orr   IND, IND, #3
4:  add   IND, IND, #1
    add   POS, POS, #1
    b     3b
5:  mov   NEXT, w9
9:  ret

// next0() / next_line() -> w0: go to the next line; 0 = there is none, and the current line is then empty.
// next0 drops the marks kept so far. The line is matched against the open containers: S_FD = first one that fails.
.p2align 4
next0:
    ldr   x9, [ST, #S_FT]
    str   x9, [ST, #S_MNEXT]
next_line:
    ldr   x9, [ST, #S_END]
    mov   LS, LE
    cmp   LE, x9
    b.hs  Lat_end
    add   LS, LE, #1
    b     Lread
Lat_end:
    mov   w10, #1
    str   w10, [ST, #S_ATEND]
    b     Lread
first_line:
    mov   LS, TEXT
Lread:
    stp   x29, x30, [sp, #-16]!
    mov   x29, sp
    ldr   x9, [ST, #S_END]
    movi  v16.16b, #10
    movi  v17.16b, #'|'
    movi  v18.2d, #0
    mov   x10, LS
    mov   x12, #0
1:  cmp   x10, x9
    b.hs  3f
    ldr   q0, [x10], #16
    cmeq  v1.16b, v0.16b, v16.16b
    cmeq  v2.16b, v0.16b, v17.16b
    shrn  v1.8b, v1.8h, #4
    fmov  x11, d1
    cbnz  x11, 2f
    orr   v18.16b, v18.16b, v2.16b
    b     1b
2:  rbit  x11, x11
    clz   x11, x11                      // 4 * index of the LF
    shrn  v2.8b, v2.8h, #4
    fmov  x12, d2
    mov   x13, #-1
    lsl   x13, x13, x11
    bic   x12, x12, x13                 // pipes before it
    sub   x10, x10, #16
    add   x10, x10, x11, lsr #2
3:  cmp   x10, x9
    csel  LE, x10, x9, lo
    shrn  v18.8b, v18.8h, #4
    fmov  x11, d18
    orr   x12, x12, x11
    str   x12, [ST, #S_PIPE]
    mov   BIND, #0
    str   wzr, [ST, #S_BCOL]
    mov   BPOS, LS
    mov   POS, LS
    mov   IND, #0
    bl    skip_indent
    ldr   x9, [ST, #S_MNEXT]
    stp   x9, x9, [ST, #S_MBASE]
    ldp   x13, x14, [ST, #S_FB]
    add   x13, x13, #16
Lmatch:                                 // x13 = frame, x14 = end of frames
    cmp   x13, x14
    b.hs  Lmatched
    cmp   POS, LE
    b.hs  Lmatch_blank
    ldrb  w9, [x13, #F_TYPE]
    cmp   w9, #K_ListItem
    b.eq  Lmatch_item
    cmp   w9, #K_Blockquote
    b.ne  Lmatch_list
    cmp   NEXT, #'>'
    b.ne  Lmatched
    ldr   x10, [ST, #S_MEND]
    ldr   x11, [ST, #S_SLIM]
    sub   x11, x11, x10
    cmp   x11, #16
    b.lt  Loom
    sub   w11, w22, w19
    add   w12, w11, #1
    stp   w11, w12, [x10], #8
    mov   w11, #K_QuoteMark
    stp   w11, wzr, [x10], #8
    str   x10, [ST, #S_MEND]
    sub   w11, w21, w19
    str   w11, [x13, #F_TO]
    add   BPOS, POS, #1
    add   BIND, IND, #1
    cmp   BPOS, LE
    b.hs  2f
    ldrb  w9, [BPOS]
    cmp   w9, #32
    b.eq  1f
    cmp   w9, #9
    b.ne  2f
    orr   BIND, BIND, #3
1:  add   BIND, BIND, #1
    add   BPOS, BPOS, #1
2:  str   BIND, [ST, #S_BCOL]
    bl    forward
    add   x13, x13, #16
    b     Lmatch
Lmatch_item:
    ldr   w10, [x13, #F_VALUE]
    add   w10, w10, BIND
    cmp   IND, w10
    b.lt  Lmatched
    strb  wzr, [x13, #F_BLANK]
    str   xzr, [ST, #S_BKEY]
    mov   BIND, w10
    ldr   w11, [ST, #S_BCOL]
3:  cmp   BPOS, LE
    ccmp  w11, w10, #0, lo
    b.ge  5f
    ldrb  w9, [BPOS], #1
    cmp   w9, #9
    b.ne  4f
    orr   w11, w11, #3
4:  add   w11, w11, #1
    b     3b
5:  str   w11, [ST, #S_BCOL]
    bl    forward
    add   x13, x13, #16
    b     Lmatch
Lmatch_list:                            // w9 = list kind
    add   x10, x13, #16
    cmp   x10, x14
    b.hs  1f
    ldr   w11, [x10, #F_VALUE]
    add   w11, w11, BIND
    cmp   IND, w11
    b.ge  Llist_ok                      // inside the open item
1:  add   w11, BIND, #4
    cmp   IND, w11
    b.ge  Lmatched
    cmp   w9, #K_OrderedList
    b.eq  2f
    ldr   w10, [x13, #F_VALUE]          // the next item of a bullet list: same marker, no rule
    cmp   NEXT, w10
    b.ne  Lmatched
    add   x10, POS, #1
    cmp   x10, LE
    b.hs  Llist_ok
    ldrb  w10, [x10]
    IFNSP w10, Lmatched
    cmp   NEXT, #'+'                    // + makes no rule
    b.eq  Llist_ok
    bl    is_rule
    cbnz  w0, Lmatched
    b     Llist_ok
2:  mov   w0, #0
    bl    is_ordered
    cbz   w0, Lmatched
    add   x10, POS, x0
    ldurb w10, [x10, #-1]
    ldr   w11, [x13, #F_VALUE]
    cmp   w10, w11
    b.ne  Lmatched
Llist_ok:
    add   x13, x13, #16
    b     Lmatch
// Nothing left on the line: lists and items match, a quote does not, nor does an item that began empty.
// The answer is kept while the frames stay, so many blank lines in a deep list cost O(1) each.
Lmatch_blank:
    ldr   x9, [ST, #S_BKEY]
    cmp   x9, x13
    b.eq  3f
    mov   x9, x13
    mov   w10, #0
1:  ldrb  w11, [x9, #F_TYPE]
    cmp   w11, #K_Blockquote
    b.eq  2f
    cmp   w11, #K_ListItem
    b.ne  4f
    ldrb  w11, [x9, #F_BLANK]
    cbnz  w11, 2f
    ldr   w11, [x9, #F_VALUE]
    add   w10, w10, w11
4:  add   x9, x9, #16
    cmp   x9, x14
    b.lo  1b
2:  stp   x13, x9, [ST, #S_BKEY]
    str   w10, [ST, #S_BWID]
3:  ldr   x13, [ST, #S_BSTOP]
    ldr   w10, [ST, #S_BWID]
    add   BIND, BIND, w10
    ldr   w11, [ST, #S_BCOL]
5:  cmp   BPOS, LE                      // base position: only space lies on the way
    ccmp  w11, BIND, #0, lo
    b.ge  7f
    ldrb  w9, [BPOS], #1
    cmp   w9, #9
    b.ne  6f
    orr   w11, w11, #3
6:  add   w11, w11, #1
    b     5b
7:  str   w11, [ST, #S_BCOL]
Lmatched:
    str   x13, [ST, #S_FD]
    ldr   w0, [ST, #S_ATEND]
    eor   w0, w0, #1
    ldp   x29, x30, [sp], #16
    ret

// ------------------------------------------------------------------ line tests. All leave x13, x14 alone.
// is_rule() -> w0: three or more of NEXT (one of - * _) and spaces only.
// A line like "- - - x" asks once per nested list; the byte that said no is remembered, so the line stays linear.
is_rule:
    ldr   x9, [ST, #S_HRF]
    ldr   w10, [ST, #S_HRC]
    cmp   x9, POS
    ccmp  w10, NEXT, #0, hi
    b.eq  4f
    mov   w0, #1
    add   x9, POS, #1
1:  cmp   x9, LE
    b.hs  3f
    ldrb  w10, [x9]
    cmp   w10, NEXT
    b.ne  2f
    add   w0, w0, #1
    add   x9, x9, #1
    b     1b
2:  add   x9, x9, #1
    cmp   w10, #32
    ccmp  w10, #9, #4, ne
    b.eq  1b
    sub   x9, x9, #1
    str   x9, [ST, #S_HRF]
    str   NEXT, [ST, #S_HRC]
4:  mov   w0, #0
    ret
3:  cmp   w0, #3
    cset  w0, hs
    ret

// is_ordered(w0: 1 = must it interrupt a paragraph) -> x0: marker size or 0
is_ordered:
    mov   x9, POS
1:  cmp   x9, LE
    b.hs  Lno
    ldrb  w10, [x9]
    sub   w11, w10, #'0'
    cmp   w11, #9
    b.hi  2f
    add   x9, x9, #1
    b     1b
2:  sub   x12, x9, POS                  // digits
    sub   x11, x12, #1
    cmp   x11, #8
    b.hi  Lno
    sub   w11, w10, #')'
    cmp   w11, #0
    ccmp  w11, #('.'-')'), #4, ne
    b.ne  Lno
    add   x9, x9, #1
    cmp   x9, LE
    b.hs  3f
    ldrb  w10, [x9]
    IFNSP w10, Lno
3:  cbz   w0, 4f
    ldr   w10, [ST, #S_NORD]
    cbnz  w10, 4f
    cmp   x12, #1                       // outside a list only "1." with content interrupts
    b.ne  Lno
    cmp   NEXT, #'1'
    b.ne  Lno
    mov   x11, x9
5:  cmp   x11, LE
    b.hs  Lno
    ldrb  w10, [x11], #1
    cmp   w10, #32
    ccmp  w10, #9, #4, ne
    b.eq  5b
4:  add   x0, x12, #1
    ret
Lno:
    mov   x0, #0
    ret

// is_atx() -> x0: 1..6 or 0
is_atx:
    add   x9, POS, #1
1:  cmp   x9, LE
    b.hs  2f
    ldrb  w10, [x9]
    cmp   w10, #'#'
    b.ne  3f
    add   x9, x9, #1
    b     1b
3:  IFNSP w10, Lno
2:  sub   x0, x9, POS
    cmp   x0, #6
    csel  x0, x0, xzr, ls
    ret

// is_fence() -> x0: end of the run of 3 or more ` or ~, or 0
is_fence:
    add   x0, POS, #1
1:  cmp   x0, LE
    b.hs  2f
    ldrb  w10, [x0]
    cmp   w10, NEXT
    b.ne  2f
    add   x0, x0, #1
    b     1b
2:  sub   x9, x0, POS
    cmp   x9, #3
    b.lo  Lno
    cmp   NEXT, #'`'
    b.ne  4f
    mov   x9, x0                        // no backtick may follow on the line
3:  cmp   x9, LE
    b.hs  4f
    ldrb  w10, [x9], #1
    cmp   w10, #'`'
    b.ne  3b
    b     Lno
4:  ret

// is_underline() -> x0: end of a setext run of - or =, or 0
is_underline:
    sub   w9, NEXT, #'-'
    cmp   w9, #0
    ccmp  w9, #('='-'-'), #4, ne
    b.ne  Lno
    add   w9, BIND, #4
    cmp   IND, w9
    b.ge  Lno
    add   x0, POS, #1
1:  cmp   x0, LE
    b.hs  3f
    ldrb  w10, [x0]
    cmp   w10, NEXT
    b.ne  2f
    add   x0, x0, #1
    b     1b
2:  mov   x9, x0
4:  ldrb  w10, [x9], #1
    IFNSP w10, Lno
    cmp   x9, LE
    b.lo  4b
3:  ret

// ------------------------------------------------------------------ HTML blocks
// space_len(x0 p, x1 end) -> w2: bytes of the JS \s character at p, or 0. Kills w3.
space_len:
    mov   w2, #0
    cmp   x0, x1
    b.hs  9f
    ldrb  w3, [x0]
    cmp   w3, #0x80
    b.hs  1f
    cmp   w3, #32
    b.eq  2f
    sub   w3, w3, #9
    cmp   w3, #4
    cset  w2, ls
    ret
2:  mov   w2, #1
9:  ret
1:  cmp   w3, #0xc2
    b.ne  3f
    ldrb  w3, [x0, #1]                  // U+00A0
    cmp   w3, #0xa0
    cset  w2, eq
    lsl   w2, w2, #1
    ret
3:  cmp   w3, #0xe1
    b.lo  9b
    ldrb  w2, [x0, #1]
    ldrb  w4, [x0, #2]
    orr   w3, w4, w3, lsl #16
    orr   w3, w3, w2, lsl #8
    mov   w2, #3
    movz  w4, #0xe2, lsl #16            // U+2000..200A
    movk  w4, #0x8080
    sub   w4, w3, w4
    cmp   w4, #10
    b.ls  9b
    adr   x4, Lspaces
4:  ldr   w5, [x4], #4
    cbz   w5, 5f
    cmp   w5, w3
    b.ne  4b
    ret
5:  mov   w2, #0
    ret
.p2align 2
Lspaces: .long 0xe19a80, 0xe280a8, 0xe280a9, 0xe280af, 0xe2819f, 0xe38080, 0xefbbbf, 0

// skip_js(x0 p, x1 end) -> x0: past all JS \s. Kills x2-x6.
skip_js:
    mov   x6, x30
1:  bl    space_len
    add   x0, x0, w2, uxtw
    cbnz  w2, 1b
    ret   x6

// tag_name(x0 p) -> x0 end of the run of ASCII letters and digits, x2 first 8 bytes in lower case, x3 the next ones.
// More than 15 bytes: x3 = -1. Kills x4, x5.
tag_name:
    mov   x2, #0
    mov   x3, #0
    mov   w5, #0
1:  cmp   x0, LE
    b.hs  5f
    ldrb  w4, [x0]
    sub   w1, w4, #'0'
    cmp   w1, #9
    b.ls  2f
    orr   w4, w4, #32
    sub   w1, w4, #'a'
    cmp   w1, #25
    b.hi  5f
2:  add   x0, x0, #1
    cmp   w5, #64
    b.hs  3f
    lsl   x4, x4, x5
    orr   x2, x2, x4
    add   w5, w5, #8
    b     1b
3:  cmp   w5, #120
    b.hs  4f
    sub   w1, w5, #64
    lsl   x4, x4, x1
    orr   x3, x3, x4
    add   w5, w5, #8
    b     1b
4:  mov   x3, #-1
    b     1b
5:  ret

// find_tag(x2, x3 name, x4 table) -> w5: 1 if it is in the table. Kills x1, x4, x6.
find_tag:
1:  ldp   x5, x6, [x4], #16
    cbz   x5, 2f
    cmp   x5, x2
    ccmp  x6, x3, #0, eq
    b.ne  1b
    mov   w5, #1
2:  ret

// is_html(w0: 1 = must it interrupt a paragraph) -> w0: kind 0..6 or -1
is_html:
    stp   x29, x30, [sp, #-32]!
    mov   x29, sp
    str   x0, [sp, #16]
    add   x0, POS, #1
    cmp   x0, LE
    b.hs  Lhtml_no
    ldrb  w9, [x0]
    cmp   w9, #'!'
    b.eq  Lhtml_bang
    cmp   w9, #'?'
    b.eq  Lhtml_2
    cmp   w9, #'/'
    b.eq  2f
    bl    tag_name
    LA    x4, Lraw_tags
    bl    find_tag
    cbz   w5, 1f
    cmp   x0, LE
    b.hs  Lhtml_0
    ldrb  w9, [x0]
    cmp   w9, #'>'
    b.eq  Lhtml_0
    mov   x1, LE
    bl    space_len
    cbnz  w2, Lhtml_0
    b     3f                            // these four names are not in the long list
1:  LA    x4, Lblock_tags
    bl    find_tag
    cbz   w5, 3f
    b     4f
2:  add   x0, x0, #1
    bl    tag_name
    LA    x4, Lblock_tags
    bl    find_tag
    cbz   w5, 3f
4:  cmp   x0, LE                        // name, then space, > or /> or the end
    b.hs  Lhtml_5
    ldrb  w9, [x0]
    cmp   w9, #'>'
    b.eq  Lhtml_5
    cmp   w9, #'/'
    b.ne  5f
    ldrb  w9, [x0, #1]                  // at LE this is LF or 0
    cmp   w9, #'>'
    b.eq  Lhtml_5
    b     3f
5:  mov   x1, LE
    bl    space_len
    cbnz  w2, Lhtml_5
3:  ldr   x0, [sp, #16]
    cbnz  w0, Lhtml_no
    bl    is_lone_tag
    cbz   w0, Lhtml_no
    mov   w0, #6
    b     Lhtml_ret
Lhtml_bang:
    ldrb  w9, [x0, #1]
    sub   w10, w9, #'A'
    cmp   w10, #25
    b.ls  Lhtml_3
    cmp   w9, #'['
    b.eq  1f
    cmp   w9, #'-'
    b.ne  Lhtml_no
    ldrb  w9, [x0, #2]
    cmp   w9, #'-'
    b.ne  Lhtml_no
    mov   w0, #1
    b     Lhtml_ret
1:  ldr   x9, [x0]                      // "![CDATA["
    ldr   x10, Lcdata
    cmp   x9, x10
    b.ne  Lhtml_no
    mov   w0, #4
    b     Lhtml_ret
Lhtml_0:
    mov   w0, #0
    b     Lhtml_ret
Lhtml_2:
    mov   w0, #2
    b     Lhtml_ret
Lhtml_3:
    mov   w0, #3
    b     Lhtml_ret
Lhtml_5:
    mov   w0, #5
    b     Lhtml_ret
Lhtml_no:
    mov   w0, #-1
Lhtml_ret:
    ldp   x29, x30, [sp], #32
    ret
.p2align 3
Lcdata: .ascii "![CDATA["

// WORDRUN: x0 past ASCII letters, digits, _ - (and . if \dot)
.macro WORDRUN dot
Lwr\@:
    cmp   x0, x1
    b.hs  Lwe\@
    ldrb  w9, [x0]
    sub   w10, w9, #'0'
    cmp   w10, #9
    b.ls  Lwn\@
    orr   w10, w9, #32
    sub   w10, w10, #'a'
    cmp   w10, #25
    b.ls  Lwn\@
    sub   w10, w9, #'-'
    cmp   w9, #'_'
    ccmp  w10, #0, #4, ne
    .if \dot
    ccmp  w10, #('.'-'-'), #4, ne
    .endif
    b.ne  Lwe\@
Lwn\@:
    add   x0, x0, #1
    b     Lwr\@
Lwe\@:
.endm

// is_lone_tag() -> w0: POS..LE is one complete open or closing tag and space
is_lone_tag:
    mov   x7, x30
    mov   x1, LE
    add   x0, POS, #1                   // not at LE: the caller looked
    ldrb  w8, [x0]
    cmp   w8, #'/'
    cinc  x0, x0, eq
    ldrb  w9, [x0]                      // LF or 0 at LE: no letter
    orr   w9, w9, #32
    sub   w9, w9, #'a'
    cmp   w9, #25
    b.hi  Ltag_no
    WORDRUN 0
    cmp   w8, #'/'
    b.eq  Ltag_close
Ltag_attr:
    mov   x8, x0
    bl    skip_js
    cmp   x0, x8
    b.eq  Ltag_gt
    cmp   x0, x1
    b.hs  Ltag_no
    ldrb  w9, [x0]
    orr   w10, w9, #32
    sub   w10, w10, #'a'
    cmp   w10, #25
    b.ls  1f
    mov   w10, #'_'
    cmp   w9, #':'
    ccmp  w9, w10, #4, ne
    b.ne  Ltag_gt
1:  add   x0, x0, #1
    WORDRUN 1
    mov   x8, x0
    bl    skip_js
    cmp   x0, x1
    b.hs  Ltag_no
    ldrb  w9, [x0]
    cmp   w9, #'='
    csel  x0, x0, x8, eq
    b.ne  Ltag_attr
    add   x0, x0, #1
    bl    skip_js
    cmp   x0, x1
    b.hs  Ltag_no
    ldrb  w9, [x0]
    sub   w10, w9, #'"'
    cmp   w10, #0
    ccmp  w10, #('\''-'"'), #4, ne
    b.eq  Ltag_quoted
    mov   x8, x0
2:  cmp   x0, x1
    b.hs  Ltag_no
    ldrb  w9, [x0]
    sub   w10, w9, #'"'
    cmp   w9, #'`'
    ccmp  w10, #0, #4, ne
    ccmp  w10, #('\''-'"'), #4, ne
    ccmp  w10, #('='-'"'), #4, ne
    ccmp  w10, #('<'-'"'), #4, ne
    ccmp  w10, #('>'-'"'), #4, ne
    b.eq  3f
    bl    space_len
    cbnz  w2, 3f
    add   x0, x0, #1
    b     2b
3:  cmp   x0, x8
    b.eq  Ltag_no
    b     Ltag_attr
Ltag_quoted:
    add   x0, x0, #1
4:  cmp   x0, x1
    b.hs  Ltag_no
    ldrb  w10, [x0], #1
    cmp   w10, w9
    b.ne  4b
    b     Ltag_attr
Ltag_close:
    bl    skip_js
Ltag_gt:
    cmp   x0, x1
    b.hs  Ltag_no
    ldrb  w9, [x0], #1
    cmp   w9, #'>'
    b.ne  Ltag_no
    bl    skip_js
    cmp   x0, x1
    cset  w0, eq
    ret   x7
Ltag_no:
    mov   w0, #0
    ret   x7

// html_end(w0 kind) -> w0: the current line ends an HTML block of this kind. The whole line counts, prefix too.
html_end:
    cmp   w0, #5
    b.lo  1f
    mov   x8, x30
    mov   x0, LS
    bl    skip_space
    cmp   x0, LE
    cset  w0, eq
    ret   x8
1:  cbz   w0, Lraw_end
    mov   x9, LS
2:  cmp   x9, LE
    b.hs  8f
    ldrb  w10, [x9], #1
    cmp   w10, #'>'
    b.ne  2b
    cmp   w0, #3
    b.eq  9f
    sub   x11, x9, LS                   // bytes up to and with the >
    cmp   x11, #2
    b.lo  2b
    ldurb w12, [x9, #-2]
    cmp   w0, #2
    b.ne  3f
    cmp   w12, #'?'
    b.eq  9f
    b     2b
3:  cmp   x11, #3
    b.lo  2b
    ldurb w10, [x9, #-3]
    mov   w1, #'-'
    mov   w2, #']'
    cmp   w0, #1
    csel  w1, w1, w2, eq
    cmp   w12, w1
    ccmp  w10, w1, #0, eq
    b.ne  2b
9:  mov   w0, #1
    ret
8:  mov   w0, #0
    ret
Lraw_end:                               // </script> </pre> </style> </textarea>
    mov   x8, x30
    mov   x9, LS
1:  cmp   x9, LE
    b.hs  2f
    ldrb  w10, [x9], #1
    cmp   w10, #'<'
    b.ne  1b
    ldrb  w10, [x9]
    cmp   w10, #'/'
    b.ne  1b
    add   x0, x9, #1
    bl    tag_name
    LA    x4, Lraw_tags
    bl    find_tag
    mov   x9, x0
    cbz   w5, 1b
    cmp   x0, LE
    b.hs  2f
    ldrb  w10, [x0]
    cmp   w10, #'>'
    b.ne  1b
    mov   w0, #1
    ret   x8
2:  mov   w0, #0
    ret   x8

// ------------------------------------------------------------------ link reference definitions
// skip_blank(x0 p, x1 end, x2 marks, x3 marks end) -> x0: past spaces, LF and quote marks. Kills x9-x11.
skip_blank:
1:  cmp   x0, x1
    b.hs  9f
    ldrb  w9, [x0]
    cmp   w9, #32
    ccmp  w9, #9, #4, ne
    ccmp  w9, #10, #4, ne
    b.eq  4f
    cmp   w9, #'>'
    b.ne  9f
    sub   w10, w0, w19
2:  cmp   x2, x3
    b.hs  9f
    ldr   w11, [x2]
    cmp   w11, w10
    b.hs  3f
    add   x2, x2, #16
    b     2b
3:  b.ne  9f
4:  add   x0, x0, #1
    b     1b
9:  ret

// line_end(x0 p, x1 end) -> x0: the LF after p or end if only spaces lie between, else 0. Kills w9.
line_end:
1:  cmp   x0, x1
    b.hs  2f
    ldrb  w9, [x0]
    cmp   w9, #10
    b.eq  2f
    IFNSP w9, 3f
    add   x0, x0, #1
    b     1b
3:  mov   x0, #0
2:  ret

// ref_advance(x0 end of the text so far, x1 end of its marks) -> x0: where the reference ends, if it ends for sure; or 0.
// lezer scans the leaf from its start on each line. Here an unfinished label or title goes on where it stopped, so a
// long paragraph that begins with [ stays linear.  x15 = text end, x16 = marks end, x14 = return address.
ref_advance:
    mov   x14, x30
    mov   x15, x0
    mov   x16, x1
    ldr   w9, [ST, #S_RSTG]
    cbz   w9, Lref_label
    cmp   w9, #2
    b.lt  Lref_url
    b.eq  Lref_link
    ldr   x0, [ST, #S_RPOS]             // title done
    mov   x1, x15
    bl    line_end
    ret   x14

Lref_label:
    ldr   x0, [ST, #S_RSCAN]
    ldr   x9, [ST, #S_LFS]
    add   x9, x9, #1
    cmp   x0, #0
    csel  x0, x9, x0, eq
    ldr   w1, [ST, #S_RESC]
    ldp   w2, w3, [ST, #S_RLEFT]        // units left, non-space seen
    ldr   x4, [ST, #S_FT]
1:  cmp   x0, x15
    b.hs  Llabel_pause
    ldrb  w9, [x0]
    and   w10, w9, #0xc0
    cmp   w10, #0x80
    b.eq  7f                            // continuation byte
    cmp   w2, #0
    b.le  Lref_fail                     // over 1000 units: no line can change that
    sub   w2, w2, #1
    cmp   w9, #0xf0
    cset  w10, hs
    sub   w2, w2, w10
    cbz   w1, 2f
    mov   w1, #0
    b     7f
2:  cmp   w9, #']'
    b.eq  Llabel_end
    cbnz  w3, 5f
    cmp   w9, #32
    ccmp  w9, #9, #4, ne
    ccmp  w9, #10, #4, ne
    b.eq  7f
    cmp   w9, #'>'
    b.ne  4f
    sub   w10, w0, w19                  // a quote mark is space
3:  cmp   x4, x16
    b.hs  4f
    ldr   w11, [x4], #16
    cmp   w11, w10
    b.lo  3b
    b.eq  7f
4:  mov   w3, #1
5:  cmp   w9, #'['
    b.eq  Lref_fail
    cmp   w9, #'\\'
    cset  w1, eq
7:  add   x0, x0, #1
    b     1b
Llabel_pause:
    str   x0, [ST, #S_RSCAN]
    str   w1, [ST, #S_RESC]
    stp   w2, w3, [ST, #S_RLEFT]
    b     Lref_wait
Llabel_end:
    cbz   w3, Lref_fail
    add   x0, x0, #1
    ldr   x9, [ST, #S_LFS]
    stp   x9, x0, [ST, #S_RELT]
    cmp   x0, x15
    b.hs  Lref_fail
    ldrb  w9, [x0]
    cmp   w9, #':'
    b.ne  Lref_fail
    add   x9, x0, #1
    stp   x0, x9, [ST, #S_RELT+16]
    str   x9, [ST, #S_RPOS]
    str   xzr, [ST, #S_RSCAN]
    str   wzr, [ST, #S_RESC]
    mov   w10, #1
    str   w10, [ST, #S_RSTG]

Lref_url:
    ldr   x0, [ST, #S_RPOS]
    mov   x1, x15
    ldr   x2, [ST, #S_FT]
    mov   x3, x16
    bl    skip_blank
    cmp   x0, x15
    b.hs  Lref_wait
    mov   x5, x0                        // URL start
    ldrb  w9, [x0]
    cmp   w9, #'<'
    b.eq  Lurl_angle
    mov   x6, #0                        // open parentheses
1:  cmp   x0, x15
    b.hs  4f
    ldrb  w9, [x0]
    cmp   w9, #32
    ccmp  w9, #9, #4, ne
    ccmp  w9, #10, #4, ne
    b.eq  4f
    cmp   w9, #'('
    b.eq  2f
    cmp   w9, #')'
    b.eq  3f
    add   x0, x0, #1
    cmp   w9, #'\\'
    b.ne  1b
    cmp   x0, x15                       // the byte after a backslash counts for nothing, unless it is space
    b.hs  4f
    ldrb  w9, [x0]
    cmp   w9, #32
    ccmp  w9, #9, #4, ne
    ccmp  w9, #10, #4, ne
    b.eq  4f
    add   x0, x0, #1
    b     1b
2:  add   x6, x6, #1
    add   x0, x0, #1
    b     1b
3:  cbz   x6, 4f
    sub   x6, x6, #1
    add   x0, x0, #1
    b     1b
4:  cmp   x0, x5
    b.eq  Lref_fail
    b     Lurl_done
Lurl_angle:
    mov   w6, #0                        // escaped
    add   x0, x0, #1
1:  cmp   x0, x15
    b.hs  Lref_wait
    ldrb  w9, [x0], #1
    cmp   w9, #10
    b.eq  Lref_fail
    cbnz  w6, 2f
    cmp   w9, #'>'
    b.eq  Lurl_done
    cmp   w9, #'<'
    b.eq  Lref_fail
    cmp   w9, #'\\'
    cset  w6, eq
    b     1b
2:  mov   w6, #0
    b     1b
Lurl_done:
    stp   x5, x0, [ST, #S_RELT+32]
    str   x0, [ST, #S_RPOS]
    mov   w9, #2
    str   w9, [ST, #S_RSTG]

Lref_link:                              // a title may follow, on this line or on the next
    ldr   x0, [ST, #S_RSCAN]
    cbnz  x0, Ltitle_more
    ldr   x0, [ST, #S_RPOS]
    mov   x1, x15
    ldr   x2, [ST, #S_FT]
    mov   x3, x16
    bl    skip_blank
    ldr   x9, [ST, #S_RPOS]
    cmp   x0, x9
    b.eq  Lref_no_title
    cmp   x0, x15
    b.hs  Lref_no_title
    ldrb  w9, [x0]
    sub   w10, w9, #'"'
    cmp   w10, #0
    ccmp  w10, #('\''-'"'), #4, ne
    ccmp  w10, #('('-'"'), #4, ne
    b.ne  Lref_no_title
    str   x0, [ST, #S_RELT+48]
    add   x0, x0, #1
    str   wzr, [ST, #S_RESC]
Ltitle_more:
    ldr   x9, [ST, #S_RELT+48]
    ldrb  w10, [x9]
    cmp   w10, #'('
    cinc  w10, w10, eq                  // ( ends with )
    ldr   w1, [ST, #S_RESC]
1:  cmp   x0, x15
    b.hs  Ltitle_open
    ldrb  w9, [x0], #1
    cbnz  w1, 2f
    cmp   w9, w10
    b.eq  3f
    cmp   w9, #'\\'
    cset  w1, eq
    b     1b
2:  mov   w1, #0
    b     1b
3:  mov   x5, x0
    mov   x1, x15
    bl    line_end
    cbz   x0, Lref_no_title
    str   x5, [ST, #S_RELT+56]
    str   x5, [ST, #S_RPOS]
    mov   w9, #3
    str   w9, [ST, #S_RSTG]
    b     Lref_sure
Ltitle_open:                            // the title is not closed yet
    str   x0, [ST, #S_RSCAN]
    str   w1, [ST, #S_RESC]
    ldr   x0, [ST, #S_RPOS]
    mov   x1, x15
    bl    line_end
    cbz   x0, Lref_wait                 // it began on the line of the URL: wait for its end
    b     Lref_sure
Lref_no_title:
    ldr   x0, [ST, #S_RPOS]
    mov   x1, x15
    bl    line_end
    cbz   x0, Lref_fail                 // other text after the URL
Lref_sure:
    cmp   x0, x15
    csel  x0, x0, xzr, lo
    ret   x14
Lref_fail:
    mov   w9, #-1
    str   w9, [ST, #S_RSTG]
Lref_wait:
    mov   x0, #0
    ret   x14

// ref_emit(x0 end): the LinkReference node; the leaf's quote marks go between or into its parts
ref_emit:
    stp   x29, x30, [sp, #-48]!
    mov   x29, sp
    stp   x0, NODE, [sp, #16]
    mov   x1, x0
    ldr   x0, [ST, #S_LFS]
    mov   w2, #K_LinkReference
    bl    emit
    add   x6, ST, #S_RELT               // part
    ldr   w7, [ST, #S_RSTG]
    add   w7, w7, #1                    // number of parts: 3, or 4 with a title
    ldr   x8, [ST, #S_FT]
    ldr   x9, [ST, #S_MBASE]
    adr   x10, Lref_kinds
1:  ldp   x11, x12, [x6], #16
    sub   w11, w11, w19
    sub   w12, w12, w19
2:  cmp   x8, x9                        // marks before the part
    b.hs  3f
    ldp   w0, w1, [x8]
    cmp   w0, w11
    b.hi  3f
    mov   w2, #K_QuoteMark
    bl    emit_off
    add   x8, x8, #16
    b     2b
3:  mov   x13, NODE
    mov   w0, w11
    mov   w1, w12
    ldrb  w2, [x10], #1
    bl    emit_off
4:  cmp   x8, x9                        // marks inside it
    b.hs  5f
    ldp   w0, w1, [x8]
    cmp   w1, w12
    b.hi  5f
    mov   w2, #K_QuoteMark
    bl    emit_off
    add   x8, x8, #16
    b     4b
5:  mov   x0, x13
    add   x1, TEXT, w12, uxtw
    bl    close
    subs  w7, w7, #1
    b.ne  1b
6:  cmp   x8, x9                        // marks after the last part
    b.hs  7f
    ldp   w0, w1, [x8], #16
    mov   w2, #K_QuoteMark
    bl    emit_off
    b     6b
7:  ldp   x1, x0, [sp, #16]
    bl    close
    ldp   x29, x30, [sp], #48
    ret
Lref_kinds: .byte K_LinkLabel, K_LinkMark, K_URL, K_LinkTitle

// ------------------------------------------------------------------ tables
// has_pipe(x0 p, x1 end) -> w0: a '|' that no backslash hides
has_pipe:
1:  cmp   x0, x1
    b.hs  2f
    ldrb  w9, [x0], #1
    cmp   w9, #'|'
    b.eq  3f
    cmp   w9, #'\\'
    cinc  x0, x0, eq
    b     1b
2:  mov   w0, #0
    ret
3:  mov   w0, #1
    ret

// row_cells(x0 p, x1 end) -> w0: number of cells
//   w2 count  w3 not first pipe  w4 in a cell  w5 escaped
row_cells:
    mov   w2, #0
    mov   w3, #0
    mov   w4, #0
    mov   w5, #0
1:  cmp   x0, x1
    b.hs  4f
    ldrb  w9, [x0], #1
    cbnz  w5, 3f
    cmp   w9, #'|'
    b.eq  2f
    cmp   w9, #32
    ccmp  w9, #9, #4, ne
    b.eq  1b
    mov   w4, #1
    cmp   w9, #'\\'
    cset  w5, eq
    b     1b
2:  orr   w9, w3, w4
    add   w2, w2, w9
    mov   w3, #1
    mov   w4, #0
    b     1b
3:  mov   w4, #1
    mov   w5, #0
    b     1b
4:  add   w0, w2, w4
    ret

// is_delimiter(x0 p, x1 end) -> w0: lezer's regex
//   ^(\s*>)*(\s*\|)?(\s*:?-+:?\s*\|)+(\s*:?-+:?\s*)?$       (so space after the last pipe is not allowed)
is_delimiter:
    mov   x8, x30
1:  mov   x7, x0
    bl    skip_js
    cmp   x0, x1
    b.hs  Ldel_no
    ldrb  w9, [x0]
    cmp   w9, #'>'
    b.ne  2f
    add   x0, x0, #1
    b     1b
2:  cmp   w9, #'|'
    cinc  x0, x0, eq
    mov   w7, #0                        // cells that end in a pipe
3:  cmp   x0, x1
    b.hs  Ldel_end
    bl    skip_js
    cmp   x0, x1
    b.hs  Ldel_no
    ldrb  w9, [x0]
    cmp   w9, #':'
    b.ne  4f
    ldrb  w9, [x0, #1]!
4:  cmp   x0, x1
    b.hs  Ldel_no
    cmp   w9, #'-'
    b.ne  Ldel_no
5:  add   x0, x0, #1
    cmp   x0, x1
    b.hs  Ldel_end
    ldrb  w9, [x0]
    cmp   w9, #'-'
    b.eq  5b
    cmp   w9, #':'
    cinc  x0, x0, eq
    bl    skip_js
    cmp   x0, x1
    b.hs  Ldel_end
    ldrb  w9, [x0], #1
    cmp   w9, #'|'
    b.ne  Ldel_no
    mov   w7, #1
    b     3b
Ldel_end:
    mov   w0, w7
    ret   x8
Ldel_no:
    mov   w0, #0
    ret   x8

// table_follows() -> w0: this line and the next are the head of a table
table_follows:
    stp   x29, x30, [sp, #-48]!
    mov   x29, sp
    ldr   x9, [ST, #S_END]
    cmp   LE, x9
    b.hs  Ltf_no
    mov   x0, BPOS
    mov   x1, LE
    bl    has_pipe
    cbz   w0, Ltf_no
    add   x0, LE, #1
    ldr   x1, [ST, #S_END]
    bl    find_nl
    str   x0, [sp, #16]
    mov   x1, x0
    add   x0, LE, #1
    bl    is_delimiter
    cbz   w0, Ltf_no
    mov   x0, BPOS
    mov   x1, LE
    bl    row_cells
    str   w0, [sp, #24]
    add   x0, LE, #1                    // skip as many characters as this line's prefix has
    ldr   x1, [sp, #16]
    sub   x2, BPOS, LS
1:  cbz   x2, 3f
    cmp   x0, x1
    b.hs  3f
    sub   x2, x2, #1
2:  ldrb  w9, [x0, #1]!
    and   w9, w9, #0xc0
    cmp   w9, #0x80
    b.eq  2b
    b     1b
3:  bl    row_cells
    ldr   w9, [sp, #24]
    cmp   w0, w9
    cset  w0, eq
    ldp   x29, x30, [sp], #48
    ret
Ltf_no:
    mov   w0, #0
    ldp   x29, x30, [sp], #48
    ret

// table_second(): second line of a leaf with a pipe in the first: S_TB becomes 3 (table) or 2 (not)
table_second:
    stp   x29, x30, [sp, #-32]!
    mov   x29, sp
    mov   w9, #2
    str   w9, [ST, #S_TB]
    sub   w9, NEXT, #'-'
    cmp   NEXT, #'|'
    ccmp  w9, #0, #4, ne
    ccmp  w9, #(':'-'-'), #4, ne
    b.ne  1f
    mov   x0, POS
    mov   x1, LE
    bl    is_delimiter
    cbz   w0, 1f
    ldp   x0, x1, [ST, #S_LFS]
    bl    row_cells
    str   w0, [sp, #16]
    mov   x0, POS
    mov   x1, LE
    bl    row_cells
    ldr   w9, [sp, #16]
    cmp   w0, w9
    b.ne  1f
    mov   w9, #3
    str   w9, [ST, #S_TB]
1:  ldp   x29, x30, [sp], #32
    ret

// table_emit(): the Table node of the finished leaf. The line registers are saved and serve as locals:
//   x20 p  x21 end of the row's line  x22 mark  x23 marks end  x24 Table node  x25 row node  w28 row number
table_emit:
    stp   x29, x30, [sp, #-80]!
    mov   x29, sp
    stp   x20, x21, [sp, #16]
    stp   x22, x23, [sp, #32]
    stp   x24, x25, [sp, #48]
    str   x28, [sp, #64]
    ldr   x20, [ST, #S_LFS]
    ldr   x22, [ST, #S_FT]
    ldr   x23, [ST, #S_MBASE]
    mov   x24, NODE
    ldp   x0, x1, [ST, #S_LFS]
    mov   w2, #K_Table
    bl    emit
    mov   w28, #0
1:  mov   x0, x20
    ldr   x1, [ST, #S_CEND]
    bl    find_nl
    mov   x21, x0
2:  ldrb  w9, [x20]                     // prefix: space and quote marks; a row is never blank
    cmp   w9, #32
    ccmp  w9, #9, #4, ne
    b.eq  3f
    cmp   w9, #'>'
    ccmp  x22, x23, #2, eq
    b.hs  4f
    ldp   w0, w1, [x22]
    sub   w10, w20, w19
    cmp   w0, w10
    b.ne  4f
    mov   w2, #K_QuoteMark
    bl    emit_off
    add   x22, x22, #16
3:  add   x20, x20, #1
    b     2b
4:  mov   x25, NODE
    mov   x0, x20
    mov   x1, x21
    mov   w2, #K_TableDelimiter
    cmp   w28, #1
    b.eq  5f
    mov   w2, #K_TableRow
    cmp   w28, #0
    mov   w9, #K_TableHeader
    csel  w2, w9, w2, eq
    bl    emit
    mov   x0, x20
    mov   x1, x21
    bl    row_emit
    mov   x0, x25
    mov   x1, x21
    bl    close
    b     6f
5:  bl    emit
6:  add   w28, w28, #1
    add   x20, x21, #1
    ldr   x9, [ST, #S_CEND]
    cmp   x21, x9
    b.lo  1b
    mov   x0, x24
    mov   x1, x9
    bl    close
    ldp   x20, x21, [sp, #16]
    ldp   x22, x23, [sp, #32]
    ldp   x24, x25, [sp, #48]
    ldr   x28, [sp, #64]
    ldp   x29, x30, [sp], #80
    ret

// row_emit(x0 p, x1 end): cells and pipes of one row
//   x20 p  x21 end  x22 cell start or 0  x23 cell end  w24 escaped  x25 cell node
row_emit:
    stp   x29, x30, [sp, #-64]!
    mov   x29, sp
    stp   x20, x21, [sp, #16]
    stp   x22, x23, [sp, #32]
    stp   x24, x25, [sp, #48]
    mov   x20, x0
    mov   x21, x1
    mov   x22, #0
    mov   x23, #0
    mov   w24, #0
1:  cmp   x20, x21
    b.hs  5f
    ldrb  w9, [x20], #1
    cbnz  w24, 3f
    cmp   w9, #'|'
    b.eq  2f
    cmp   w9, #32
    ccmp  w9, #9, #4, ne
    b.eq  1b
    cmp   w9, #'\\'
    cset  w24, eq
    b     4f
3:  mov   w24, #0
4:  sub   x10, x20, #1
    cmp   x22, #0
    csel  x22, x10, x22, eq
    mov   x23, x20
    b     1b
2:  cbz   x22, 6f
    bl    cell_emit
    mov   x22, #0
6:  sub   x0, x20, #1
    mov   x1, x20
    mov   w2, #K_TableDelimiter
    bl    emit
    b     1b
5:  cbz   x22, 7f
    bl    cell_emit
7:  ldp   x20, x21, [sp, #16]
    ldp   x22, x23, [sp, #32]
    ldp   x24, x25, [sp, #48]
    ldp   x29, x30, [sp], #64
    ret

// cell_emit(): TableCell x22..x23 with its inline content. Uses x25.
cell_emit:
    stp   x29, x30, [sp, #-16]!
    mov   x29, sp
    mov   x25, NODE
    mov   x0, x22
    mov   x1, x23
    mov   w2, #K_TableCell
    bl    emit
    mov   x0, x22
    sub   x1, x23, x22
    mov   x2, x22
    mov   x5, #0
    mov   x6, #0
    ldr   x7, [ST, #S_MEND]
    bl    inline_cell
    mov   x0, x25
    mov   x1, x23
    bl    close
    ldp   x29, x30, [sp], #16
    ret

// ------------------------------------------------------------------ tables of bytes
.section __TEXT,__const
Lclass:
.set Lc, 0
.rept 257
    .if Lc == '`' || Lc == '~'
    .byte C_FENCE
    .elseif Lc == '>'
    .byte C_QUOTE
    .elseif Lc == '-' || Lc == '*'
    .byte C_DASH
    .elseif Lc == '_'
    .byte C_UNDER
    .elseif Lc == '+'
    .byte C_PLUS
    .elseif Lc >= '0' && Lc <= '9'
    .byte C_DIGIT
    .elseif Lc == '#'
    .byte C_HASH
    .elseif Lc == '<'
    .byte C_HTML
    .else
    .byte 0
    .endif
    .set Lc, Lc+1
.endr
// Tag names, 16 bytes each, zero-padded; an empty row ends the list.
.macro TAG name
Ltag\@:
    .ascii "\name"
    .space 16 - (. - Ltag\@)
.endm
.p2align 4
Lraw_tags:
    .irp t, script,pre,style,textarea
    TAG \t
    .endr
    .quad 0, 0
Lblock_tags:
    .irp t, address,article,aside,base,basefont,blockquote,body,caption,center,col,colgroup,dd,details,dialog,dir,div
    TAG \t
    .endr
    .irp t, dl,dt,fieldset,figcaption,figure,footer,form,frame,frameset,h1,h2,h3,h4,h5,h6,head,header,hr,html,iframe
    TAG \t
    .endr
    .irp t, legend,li,link,main,menu,menuitem,nav,noframes,ol,optgroup,option,p,param,section,source,summary,table
    TAG \t
    .endr
    .irp t, tbody,td,tfoot,th,thead,title,tr,track,ul
    TAG \t
    .endr
    .quad 0, 0
