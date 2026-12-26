// tree.s: the tree view of JSON, XML and HTML: one row for each part, rows with parts in them open and close. Owner: view.
//   tree() -> w0                 for view_show: 1 shown, 0 not possible, -1 not as a tree: take the other view
//   tree_find(x0 NSString, x1 1 next, -1 previous, 0 typed)     tree_jump(x0 entry of the outline) -> w0
//   m_tree, m_treeopen, m_treeclose, tree_valid                 the menu items
// The nodes are those of nodes.s, over a copy of the text and its colours. The table asks for the rows on screen only, and
// drawRow: draws them: no cell, no view and no object lives per node. Opening a node lists the rows anew: 6 ms for 6 million.
.include "app_defs.inc"
.include "view_defs.inc"
.include "nodes.inc"
.globl tree, tree_find, tree_jump, tree_valid, m_tree, m_treeopen, m_treeclose, tree_start, tree_path, m_treepath, m_treevalue, tree_enter, tree_leave

.set MAX_TREE, 64<<20                    // bytes of text, as for the tidy text
.set FIRST_ROWS, 300                     // the first view opens as many levels as fit in that
.set LIMIT, 1200                         // bytes of a row: more than a wide screen shows
.set LEFT, 14                            // points: the first triangle, then one step for each level
.set STEP, 18
.set MAX_STEPS, 40

.zerofill __DATA,__bss,row_b,LIMIT+64,4  // text and class bytes of the row at work
.zerofill __DATA,__bss,row_c,LIMIT+64,4
.zerofill __DATA,__bss,row_n,32,3
.set PATH_MOST, 4096
.set PATH_DEEP, 1024
.zerofill __DATA,__bss,path_b,PATH_MOST+8,4
.zerofill __DATA,__bss,path_n,4*PATH_DEEP,4
.section __DATA,__objc_imageinfo,regular,no_dead_strip
    .p2align 2
    .long 0, 0x40
.text

// ================================================================ the text of a row

// put(x0 from, x1 to, w2 class, -1 = as scanned): adds to the row; each run of blanks is one. Leaf, kills x9-x12
//   x19 bytes so far  x20 row_b  x21 row_c  w22 1 = cut  x23 classes - text
put:
    mov   x9, #4*LIMIT                   // reads no more than that, whatever stands there
1:  cmp   x0, x1
    b.hs  9f
    cbnz  w22, 9f
    cmp   x19, #LIMIT
    b.hs  5f
    subs  x9, x9, #1
    b.eq  5f
    ldrb  w10, [x0]
    mov   w11, w2
    tbz   w2, #31, 2f
    ldrb  w11, [x0, x23]
2:  add   x0, x0, #1
    cmp   w10, #32
    b.hi  3f
    cbz   x19, 1b
    add   x12, x20, x19
    ldurb w12, [x12, #-1]
    cmp   w12, #32
    b.eq  1b
    mov   w10, #32
3:  strb  w10, [x20, x19]
    strb  w11, [x21, x19]
    add   x19, x19, #1
    b     1b
5:  mov   w22, #1
    ldrb  w10, [x0]                      // in the middle of a character?
    and   w10, w10, #0xc0
    cmp   w10, #0x80
    b.ne  9f
6:  sub   x19, x19, #1
    ldrb  w10, [x20, x19]
    and   w10, w10, #0xc0
    cmp   w10, #0x80
    b.eq  6b
9:  ret
.macro PUT text, class
    .section __TEXT,__const
Lbeg\@: .ascii "\text"
Lend\@:
    .text
    LA    x0, Lbeg\@
    add   x1, x0, #(Lend\@ - Lbeg\@)
    mov   w2, #\class
    bl    put
.endm

// count_of(w1 number, x0 name of one, x2 name of more): "3 items"
WFN count_of, 32
    cmp   w1, #1
    csel  x9, x0, x2, eq
    mov   w1, w1
    stp   x1, x9, [sp]
    LA    x0, row_n
    mov   x1, #32
    cstr  x2, "%ld %s"
    bl    _snprintf
    RETN

// row(x0 node index) -> x0 bytes in row_b and row_c
WFN row, 16
    ldr   x24, [x27, #W_ROWS]
    add   x24, x24, x0, lsl #D_SHIFT
    mov   x19, #0
    LA    x20, row_b
    LA    x21, row_c
    mov   w22, #0
    ldr   x25, [x27, #W_TEXT]
    ldr   x23, [x27, #W_CLS]
    sub   x23, x23, x25
    ldr   w26, [x24, #D_INFO]
    and   w9, w26, #15
    cmp   w9, #DK_ELEM
    b.eq  Lr_elem
    b.hi  Lr_whole
    tbz   w26, #5, 1f                    // "key": without its quotes
    ldr   w0, [x24, #D_FROM]
    ldr   w1, [x24, #D_ORD]
    add   x0, x25, x0
    add   x0, x0, #1
    add   x1, x25, x1
    sub   x1, x1, #1
    mov   w2, #-1
    bl    put
    b     2f
1:  tbz   w26, #6, 3f                    // place in the array
    ldr   w9, [x24, #D_ORD]
    str   x9, [sp]
    LA    x0, row_n
    mov   x1, #32
    cstr  x2, "%ld"
    bl    _snprintf
    sxtw  x1, w0
    LA    x0, row_n
    add   x1, x0, x1
    mov   w2, #X_PUNCT
    bl    put
2:  PUT   ": ", X_PUNCT
3:  and   w9, w26, #15
    cmp   w9, #DK_VAL
    b.eq  Lr_value
    ldr   w1, [x24, #D_COUNT]
    cbnz  w1, 4f
    cmp   w9, #DK_OBJ
    b.eq  31f
    PUT   "[]", X_PUNCT
    b     Lr_end
31: PUT   "{}", X_PUNCT
    b     Lr_end
4:  cstr  x0, "key"
    cstr  x2, "keys"
    cmp   w9, #DK_OBJ
    b.eq  5f
    cstr  x0, "item"
    cstr  x2, "items"
5:  bl    count_of
    b     Lr_count
Lr_elem:
    ldr   w1, [x24, #D_COUNT]
    cbz   w1, Lr_whole
    ldp   w0, w1, [x24, #D_FROM]
    add   x0, x25, x0
    add   x1, x25, x1
    mov   w2, #-1
    bl    put
    tbnz  w26, #4, Lr_end                // open: its parts stand below
    PUT   "\342\200\202", X_PUNCT
    ldr   w1, [x24, #D_COUNT]
    cstr  x0, "part"
    cstr  x2, "parts"
    bl    count_of
Lr_count:
    LA    x0, row_n
    bl    _strlen
    mov   x1, x0
    LA    x0, row_n
    add   x1, x0, x1
    mov   w2, #X_COMMENT
    bl    put
    tbnz  w26, #4, Lr_end
    PUT   "\342\200\202", X_PUNCT        // closed: how it goes on, in one quiet colour
    ldp   w0, w1, [x24, #D_VAL]
    add   x0, x25, x0
    add   x1, x25, x1
    mov   w2, #X_PUNCT
    bl    put
    b     Lr_end
Lr_value:
    ldr   w0, [x24, #D_VAL]
    b     1f
Lr_whole:
    ldr   w0, [x24, #D_FROM]
1:  ldr   w1, [x24, #D_TO]
    add   x0, x25, x0
    add   x1, x25, x1
    mov   w2, #-1
    bl    put
Lr_end:
    cbz   w22, 1f
    mov   w9, #0x80e2                    // U+2026
    mov   w10, #0xa6
    add   x11, x20, x19
    strh  w9, [x11]
    strb  w10, [x11, #2]
    mov   w9, #X_PUNCT
    add   x11, x21, x19
    strb  w9, [x11]
    strb  w9, [x11, #1]
    strb  w9, [x11, #2]
    add   x19, x19, #3
1:  mov   x0, x19
    RETN

// styled(x0 node index) -> x0 autoreleased attributed string of its row
WFN styled
    bl    row
    mov   x19, x0
    cls   x0, NSMutableAttributedString
    bl    _objc_opt_new
    bl    _objc_autorelease
    mov   x20, x0
    LA    x21, row_b
    LA    x22, row_c
    mov   x23, #0
1:  cmp   x23, x19
    b.hs  5f
    ldrb  w24, [x22, x23]
    mov   x25, x23
2:  add   x25, x25, #1
    cmp   x25, x19
    b.hs  3f
    ldrb  w9, [x22, x25]
    cmp   w9, w24
    b.eq  2b
3:  add   x0, x21, x23
    sub   x1, x25, x23
    mov   x23, x25
    bl    vns
    cbz   x0, 1b
    mov   x25, x0
    mov   w0, w24
    bl    attr
    mov   x24, x0
    cls   x0, NSAttributedString
    bl    _objc_alloc
    mov   x2, x25
    mov   x3, x24
    msg   "initWithString:attributes:"
    mov   x24, x0
    mov   x0, x25
    bl    _objc_release
    mov   x0, x20
    mov   x2, x24
    msg   "appendAttributedString:"
    mov   x0, x24
    bl    _objc_release
    b     1b
5:  mov   x0, x20
    msg   "length"
    mov   x5, x0
    mov   x0, x20
    ext   x2, _NSParagraphStyleAttributeName
    ldr   x3, [x27, #W_CUT]
    mov   x4, #0
    msg   "addAttribute:value:range:"
    mov   x0, x20
    RETN

// ================================================================ rows and nodes

node_at:                                 // (x0 row; x27) -> x0 node index, x1 the node; x0 -1 = no such row. Leaf, kills x9
    ldr   x9, [x27, #W_NROWS]
    cmp   x0, x9
    b.hs  1f
    ldr   x9, [x27, #W_CELL]
    ldr   w0, [x9, x0, lsl #2]
    ldr   x1, [x27, #W_ROWS]
    add   x1, x1, x0, lsl #D_SHIFT
    ret
1:  mov   x0, #-1
    ret
row_of:                                  // (x0 node index; x27) -> x0 its row, or that of the closed one that holds it. Leaf
    ldr   x9, [x27, #W_CELL]
    mov   x10, #0
    ldr   x11, [x27, #W_NROWS]
1:  add   x12, x10, #1
    cmp   x12, x11
    b.hs  2f
    add   x12, x10, x11
    lsr   x12, x12, #1
    ldr   w13, [x9, x12, lsl #2]
    cmp   x13, x0
    csel  x10, x12, x10, ls
    csel  x11, x11, x12, ls
    b     1b
2:  mov   x0, x10
    ret
left_of:                                 // (x1 node) -> d0 left end of its triangle, x9 its level. Leaf
    ldrb  w9, [x1, #D_INFO + 3]
    mov   w10, #MAX_STEPS
    cmp   w9, w10
    csel  w9, w9, w10, lo
    mov   w10, #STEP
    mov   w11, #LEFT
    madd  w10, w9, w10, w11
    ucvtf d0, w10
    ret

WFN relist                               // which rows show
    ldr   x0, [x27, #W_ROWS]
    ldr   x1, [x27, #W_NODES]
    ldr   x2, [x27, #W_CELL]
    bl    _n_rows
    str   x0, [x27, #W_NROWS]
    RETN

WFN pick                                 // (x0 row) selects it and brings it on screen
    mov   x19, x0
    bl    mark
    ldr   x0, [x27, #W_MAIN]
    mov   x2, x19
    msg   "scrollRowToVisible:"
    RETN
WFN mark                                 // (x0 row) selects it
    mov   x19, x0
    cls   x0, NSIndexSet
    mov   x2, x19
    msg   "indexSetWithIndex:"
    mov   x2, x0
    mov   w3, #0
    ldr   x0, [x27, #W_MAIN]
    msg   "selectRowIndexes:byExtendingSelection:"
    RETN

WFN current                              // -> x0 node index of the selected row, -1 = none
    ldr   x0, [x27, #W_MAIN]
    msg   "selectedRow"
    tbnz  x0, #63, 1f
    bl    node_at
1:  RETN

WFN again                                // (x0 node index or -1): the flags have changed. That node, or the one that hides it, is selected
    mov   x19, x0
    bl    relist
    ldr   x0, [x27, #W_MAIN]
    msg   "reloadData"
    tbnz  x19, #63, 9f
    mov   x0, x19
    bl    row_of
    bl    mark
9:  RETN

// fold(x0 node index, w1 1 open, 0 close, w2 1 = all that is in it too) -> w0 0 if there is nothing in it
WFN fold
    ldr   x9, [x27, #W_ROWS]
    add   x19, x9, x0, lsl #D_SHIFT
    mov   x20, x0
    ldr   w9, [x19, #D_COUNT]
    cbz   w9, 8f
    mov   x22, x1
    mov   x23, x2
    bl    current
    mov   x21, x0                        // the selection stays, if it still shows
    ldr   w10, [x19, #D_END]
    ldr   x9, [x27, #W_ROWS]
    add   x10, x9, x10, lsl #D_SHIFT
    add   x9, x19, #1 << D_SHIFT
    cmp   w23, #0
    csel  x10, x10, x9, ne
1:  ldp   w11, w12, [x19, #D_COUNT]
    and   w12, w12, #~DI_OPEN
    orr   w13, w12, #DI_OPEN
    cmp   w11, #0
    ccmp  w22, #0, #4, ne
    csel  w12, w13, w12, ne
    str   w12, [x19, #D_INFO]
    add   x19, x19, #1 << D_SHIFT
    cmp   x19, x10
    b.lo  1b
    mov   x0, x21
    bl    again
    mov   w0, #1
    RETN
8:  mov   w0, #0
    RETN

// show(x0 node index): opens what holds it, selects its row
WFN show
    mov   x19, x0
    ldr   x20, [x27, #W_ROWS]
    add   x9, x20, x0, lsl #D_SHIFT
    mov   w21, #0
1:  ldr   w9, [x9, #D_UP]
    tbnz  w9, #31, 2f
    add   x9, x20, x9, lsl #D_SHIFT
    ldr   w10, [x9, #D_INFO]
    tbnz  w10, #4, 1b
    orr   w10, w10, #DI_OPEN
    str   w10, [x9, #D_INFO]
    mov   w21, #1
    b     1b
2:  mov   x0, x19
    cbz   w21, 3f
    bl    again
    mov   x0, x19
3:  bl    row_of
    bl    pick
    RETN

// ================================================================ the table

    .section __DATA,__const
    .p2align 3
.macro MSTR label, text
    .section __TEXT,__cstring,cstring_literals
\label: .asciz "\text"
    .section __DATA,__const
.endm
.macro METHOD sel, imp, types
    MSTR  Lme\@, "\sel"
    MSTR  Lmt\@, "\types"
    .quad Lme\@, \imp, Lmt\@
.endm
t_methods:
METHOD "numberOfRowsInTableView:", t_rows, "q@:@"
METHOD "tableView:objectValueForTableColumn:row:", t_value, "@@:@@q"
METHOD "tableView:toolTipForCell:rect:tableColumn:row:mouseLocation:", t_tip, "@@:@@^{CGRect={CGPoint=dd}{CGSize=dd}}@q{CGPoint=dd}"
METHOD "drawRow:clipRect:", t_draw, "v@:q{CGRect={CGPoint=dd}{CGSize=dd}}"
METHOD "highlightSelectionInClipRect:", t_nothing, "v@:{CGRect={CGPoint=dd}{CGSize=dd}}"
METHOD "mouseDown:", t_mouse, "v@:@"
METHOD "keyDown:", t_key, "v@:@"
METHOD "copy:", t_copy, "v@:@"
METHOD "tableViewSelectionDidChange:", t_select, "v@:@"
    .quad 0
.text

t_nothing:                               // drawRow: paints the selection, in a colour that keeps the text readable
    ret
t_rows:
    LA    x9, _view_G
    ldr   x0, [x9, #W_NROWS]
    ret

WFN t_value                              // for VoiceOver; drawRow: does not ask
    mov   x0, x4
    bl    node_at
    tbnz  x0, #63, 9f
    bl    row
    mov   x1, x0
    LA    x0, row_b
    bl    vns
    bl    _objc_autorelease
    RETN
9:  mov   x0, #0
    RETN

WFN t_tip                                // only where the window cuts the row off
    mov   x0, x6
    bl    node_at
    tbnz  x0, #63, 9f
    mov   x20, x1
    bl    styled
    mov   x19, x0
    msg   "size"
    fmov  x21, d0
    ldr   x0, [x27, #W_MAIN]
    msg   "bounds"
    mov   x1, x20
    fmov  d3, d2
    bl    left_of
    fmov  d1, x21
    fadd  d0, d0, d1
    fmov  d1, #28.0                      // the triangle, and the right end
    fadd  d0, d0, d1
    fcmp  d0, d3
    b.le  9f
    mov   x0, x19
    msg   "string"
    RETN
9:  mov   x0, #0
    RETN

fill:                                    // (d0-d3 rect) with the colour that is set, over what is there
    mov   x0, #2
    b     _NSRectFillUsingOperation

WFN t_draw, 64                           // drawRow:clipRect:
    mov   x19, x0
    mov   x20, x2
    bl    _objc_autoreleasePoolPush
    mov   x26, x0
    mov   x0, x20
    bl    node_at
    tbnz  x0, #63, 9f
    mov   x21, x0
    mov   x22, x1
    mov   x0, x19
    mov   x2, x20
    msg   "rectOfRow:"
    stp   d0, d1, [sp]
    stp   d2, d3, [sp, #16]
    mov   x0, x19
    mov   x2, x20
    msg   "isRowSelected:"
    and   w0, w0, #1
    str   w0, [sp, #40]
    cbz   w0, 1f
    cls   x0, NSColor
    msg   "selectedTextBackgroundColor"
    msg   "set"
    ldp   d0, d1, [sp]
    ldp   d2, d3, [sp, #16]
    bl    fill
1:  mov   x1, x22
    bl    left_of
    str   d0, [sp, #32]
    mov   x23, x9                        // a thin line below the triangle of each parent
    cbz   x23, 3f
    LA    x0, c_line
    bl    color
    msg   "set"
2:  sub   x23, x23, #1
    mov   w9, #STEP
    mov   w10, #LEFT + 5
    madd  w9, w23, w9, w10
    ucvtf d0, w9
    ldr   d1, [sp, #8]
    fmov  d2, #1.0
    ldr   d3, [sp, #24]
    bl    fill
    cbnz  x23, 2b
3:  ldr   w9, [x22, #D_COUNT]
    cbz   w9, 6f
    LA    x0, c_status                       // the triangle: a chevron of two lines
    bl    color
    msg   "set"
    cls   x0, NSBezierPath
    msg   "bezierPath"
    mov   x23, x0
    dbl   d0, 1.5
    msg   "setLineWidth:"
    mov   x0, x23
    mov   x2, #1                         // round ends
    msg   "setLineCapStyle:"
    mov   x0, x23
    mov   x2, #1
    msg   "setLineJoinStyle:"
    LA    x24, Lclosed
    LA    x9, Lopened
    ldr   w10, [x22, #D_INFO]
    tst   w10, #DI_OPEN
    csel  x24, x24, x9, eq
    mov   w25, #0
4:  ldp   d0, d1, [x24], #16
    ldr   d2, [sp, #32]
    ldr   d3, [sp, #8]
    ldr   d4, [sp, #24]
    fmov  d5, #0.5
    fmadd d3, d4, d5, d3
    fadd  d0, d0, d2
    fadd  d1, d1, d3
    mov   x0, x23
    cbnz  w25, 5f
    msg   "moveToPoint:"
    b     51f
5:  msg   "lineToPoint:"
51: add   w25, w25, #1
    cmp   w25, #3
    b.lo  4b
    mov   x0, x23
    msg   "stroke"
6:  mov   x0, x21
    bl    styled
    mov   x21, x0
    ldr   w9, [sp, #40]
    cbz   w9, 7f
    LA    x0, c_text                     // grey is hard to read on the colour of the selection
    bl    color
    mov   x23, x0
    mov   x0, x21
    msg   "length"
    mov   x5, x0
    mov   x0, x21
    ext   x2, _NSForegroundColorAttributeName
    mov   x3, x23
    mov   x4, #0
    msg   "addAttribute:value:range:"
7:  mov   x0, x21
    ldp   d0, d1, [sp]
    ldp   d2, d3, [sp, #16]
    ldr   d4, [sp, #32]
    fmov  d5, #18.0
    fadd  d0, d4, d5
    fsub  d2, d2, d0
    fmov  d5, #10.0
    fsub  d2, d2, d5
    fmov  d5, #3.0                       // half of what a row has over its text
    fadd  d1, d1, d5
    fsub  d3, d3, d5
    fmov  d5, #10.0
    fcmp  d2, d5
    b.lt  9f
    msg   "drawInRect:"
9:  mov   x0, x26
    bl    _objc_autoreleasePoolPop
    RETN
    .const
    .p2align 3
Lclosed: .double 3.5, -4, 7.5, 0, 3.5, 4
Lopened: .double 1, -2, 5, 2, 9, -2
.text

WFN super, 16                            // (x0 self, x1 SEL, x2 event) the method of NSTableView
    cls   x9, NSTableView
    stp   x0, x9, [sp]
    mov   x0, sp
    bl    _objc_msgSendSuper
    RETN

WFN t_mouse, 16
    mov   x19, x0
    mov   x20, x1
    mov   x21, x2
    mov   x0, x2
    msg   "locationInWindow"
    mov   x0, x19
    mov   x2, #0
    msg   "convertPoint:fromView:"
    str   d0, [sp]
    mov   x0, x19
    msg   "rowAtPoint:"
    tbnz  x0, #63, 8f
    bl    node_at
    tbnz  x0, #63, 8f
    mov   x22, x0
    mov   x23, x1
    ldr   w9, [x23, #D_COUNT]
    cbz   w9, 8f
    mov   x0, x21
    msg   "clickCount"
    cmp   x0, #2
    b.eq  1f
    mov   x1, x23
    bl    left_of
    fmov  d1, #17.0
    fadd  d0, d0, d1
    ldr   d1, [sp]
    fcmp  d1, d0
    b.gt  8f
1:  mov   x0, x19
    msg   "window"
    mov   x2, x19
    msg   "makeFirstResponder:"
    mov   x0, x21
    msg   "modifierFlags"
    ubfx  x2, x0, #19, #1                // Option: with all that is in it
    ldr   w1, [x23, #D_INFO]
    ubfx  w1, w1, #4, #1
    eor   w1, w1, #1
    mov   x0, x22
    bl    fold
    RETN
8:  mov   x0, x19
    mov   x1, x20
    mov   x2, x21
    bl    super
    RETN

WFN t_key                                // Right opens, Left closes or goes to the parent, Return and Space do either
    mov   x19, x0
    mov   x20, x1
    mov   x21, x2
    mov   x0, x2
    msg   "modifierFlags"
    tbnz  x0, #20, 8f                    // Command
    ubfx  x23, x0, #19, #1               // Option
    mov   x0, x21
    msg   "keyCode"
    and   w22, w0, #0xffff
    sub   w9, w22, #123                  // Left 123, Right 124, Return 36, Space 49
    cmp   w9, #1
    b.ls  1f
    cmp   w22, #36
    mov   w9, #49
    ccmp  w22, w9, #4, ne
    b.ne  8f
1:  bl    current
    tbz   x0, #63, 2f
    ldr   x9, [x27, #W_NROWS]
    cbz   x9, 9f
    mov   x0, #0
    bl    pick
    RETN
2:  mov   x24, x0
    ldr   x9, [x27, #W_ROWS]
    add   x25, x9, x0, lsl #D_SHIFT
    ldp   w9, w10, [x25, #D_COUNT]
    ubfx  w10, w10, #4, #1               // open now
    cmp   w22, #124
    b.eq  4f
    cmp   w22, #123
    b.eq  5f
    cbz   w9, 9f
    eor   w1, w10, #1
    b     7f
4:  cbz   w9, 9f
    mov   w1, #1
    cmp   w10, #1                        // open already: into it
    ccmp  w23, #0, #0, eq
    b.ne  7f
    add   x0, x24, #1
    bl    row_of
    bl    pick
    RETN
5:  mov   w1, #0
    cbnz  w10, 7f
    ldr   w0, [x25, #D_UP]
    tbnz  w0, #31, 9f
    bl    row_of
    bl    pick
    RETN
7:  mov   x0, x24
    mov   w2, w23
    bl    fold
9:  RETN
8:  mov   x0, x19
    mov   x1, x20
    mov   x2, x21
    bl    super
    RETN

// Cmd+C: the source text of the selected rows. One member of an object: its value. A row inside another one is in that already.
WFN t_copy
    bl    _objc_autoreleasePoolPush
    mov   x26, x0
    ldr   x0, [x27, #W_MAIN]
    cbz   x0, 9f
    msg   "selectedRowIndexes"
    mov   x19, x0
    msg   "count"
    mov   x25, x0
    cbz   x0, 9f
    ldr   x9, [x27, #W_OUT]
    str   x9, [x27, #W_OUT + A_CUR]
    mov   x24, #0                        // nodes below this one are copied
    mov   x0, x19
    msg   "firstIndex"
1:  mov   x20, x0
    mov   x9, #0x7fffffffffffffff
    cmp   x20, x9
    b.eq  7f
    bl    node_at
    tbnz  x0, #63, 7f
    cmp   x0, x24
    b.lo  6f
    ldr   w24, [x1, #D_END]
    ldp   w21, w10, [x1, #D_FROM]
    ldp   w22, w9, [x1, #D_TO]
    ldr   w9, [x1, #D_INFO]
    and   w9, w9, #15
    cmp   w9, #DK_VAL
    ccmp  x25, #1, #0, ls
    csel  w21, w10, w21, eq
    add   x0, x27, #W_OUT
    ldp   x9, x10, [x0]
    cmp   x9, x10
    b.eq  5f
    adr   x1, Llf
    mov   x2, #1
    bl    _out_put
5:  add   x0, x27, #W_OUT
    ldr   x1, [x27, #W_TEXT]
    add   x1, x1, x21
    sub   x2, x22, x21
    bl    _out_put
6:  mov   x0, x19
    mov   x2, x20
    msg   "indexGreaterThanIndex:"
    b     1b
7:  ldp   x0, x1, [x27, #W_OUT]
    sub   x1, x1, x0
    bl    vns
    cbz   x0, 9f
    bl    _objc_autorelease
    bl    toboard
9:  mov   x0, x26
    bl    _objc_autoreleasePoolPop
    RETN
Llf: .byte 10, 0, 0, 0

WFN toboard                              // (x0 NSString)
    mov   x21, x0
    ldr   x22, [x27, #W_BOARD]
    cbnz  x22, 8f
    cls   x0, NSPasteboard
    msg   "generalPasteboard"
    mov   x22, x0
8:  mov   x0, x22
    msg   "clearContents"
    mov   x0, x22
    mov   x2, x21
    ext   x3, _NSPasteboardTypeString
    msg   "setString:forType:"
    RETN

// ================================================================ the way to a node

// tree_path() -> x0 where the selected node is, x1 bytes; x0 0 if there is none. JSON: as jq reads it, .list[2].name; a file of
// more values starts with .[n], as with jq -s. XML, HTML: as XPath has it, /rss/channel/item[2]/title; the number only if
// more than one has that name.
WFN tree_path, 16
    bl    on
    cbz   w0, 8f
    bl    current
    tbnz  x0, #63, 8f
    LA    x24, path_n
    mov   x25, #0
    ldr   x20, [x27, #W_ROWS]
1:  cmp   x25, #PATH_DEEP
    b.hs  8f
    str   w0, [x24, x25, lsl #2]
    add   x25, x25, #1
    add   x19, x20, w0, uxtw #4
    add   x19, x19, w0, uxtw #4
    ldr   w0, [x19, #D_UP]
    tbz   w0, #31, 1b
    LA    x22, path_b
    mov   x23, #0
    ldr   w9, [x19, #D_INFO]
    and   w9, w9, #15
    cmp   w9, #DK_ELEM
    b.hs  Lx
    mov   w0, #'.'                       // JSON
    bl    letter
    ldr   w9, [x20, #D_END]
    ldr   x10, [x27, #W_NODES]
    cmp   x9, x10
    b.eq  2f
    sub   x9, x25, #1
    ldr   w9, [x24, x9, lsl #2]
    mov   x10, #0                        // the values before it
    mov   x11, #0
11: cmp   x11, x9
    b.hs  12f
    add   x11, x20, x11, lsl #D_SHIFT
    ldr   w11, [x11, #D_END]
    add   x10, x10, #1
    b     11b
12: mov   x0, x10
    bl    place
2:  sub   x25, x25, #1                   // the first one has no name
3:  cbz   x25, 7f
    sub   x25, x25, #1
    ldr   w9, [x24, x25, lsl #2]
    add   x19, x20, x9, lsl #D_SHIFT
    ldr   w9, [x19, #D_INFO]
    ldr   w0, [x19, #D_ORD]
    tbnz  w9, #5, 4f
    bl    place
    b     3b
4:  ldr   x21, [x27, #W_TEXT]
    add   x26, x21, x0                   // behind the key
    ldr   w9, [x19, #D_FROM]
    add   x21, x21, x9
    add   x0, x21, #1
    sub   x1, x26, #1
    bl    plain
    cbz   w0, 5f
    cmp   x23, #1
    b.eq  41f
    mov   w0, #'.'
    bl    letter
41: add   x0, x21, #1
    sub   x1, x26, #1
    bl    append
    b     3b
5:  mov   w0, #'['
    bl    letter
    mov   x0, x21
    mov   x1, x26
    bl    append
    mov   w0, #']'
    bl    letter
    b     3b
Lx: cbz   x25, 7f                        // XML, HTML
    sub   x25, x25, #1
    ldr   w26, [x24, x25, lsl #2]
    add   x19, x20, x26, lsl #D_SHIFT
    mov   w0, #'/'
    bl    letter
    ldr   x21, [x27, #W_TEXT]
    ldr   w9, [x19, #D_FROM]
    add   x21, x21, x9
    ldr   w9, [x19, #D_INFO]
    and   w9, w9, #15
    cstr  x0, "text()"
    mov   x13, #1
    cmp   w9, #DK_TEXT
    b.eq  6f
    b.lo  2f
    mov   x14, x21
    bl    notekind
    cbz   x13, 8f                        // XPath has no DOCTYPE and no XML declaration
    cstr  x0, "processing-instruction()"
    cstr  x1, "comment()"
    cmp   x13, #2
    csel  x0, x0, x1, eq
6:  str   x13, [sp, #8]
    mov   x21, x0
    bl    _strlen
    add   x1, x21, x0
    mov   x0, x21
    bl    append
    ldr   w9, [x19, #D_UP]               // its number, if it is not the only child
    mov   x10, #0
    ldr   x11, [x27, #W_NODES]
    mov   w16, #0                        // end of the part before
    tbnz  w9, #31, 60f
    add   x10, x9, #1
    add   x9, x20, x9, lsl #D_SHIFT
    ldr   w11, [x9, #D_END]
    ldr   w16, [x9, #D_VAL]
60: ldr   w9, [x19, #D_END]
    cmp   x9, x11
    ccmp  x10, x26, #0, eq
    b.eq  Lx
    ldr   x15, [sp, #8]
    mov   x0, #0                         // that kind so far
    mov   w17, #0                        // the part before is text
61: add   x9, x20, x10, lsl #D_SHIFT
    ldr   w12, [x9, #D_INFO]
    and   w12, w12, #15
    ldr   w14, [x9, #D_FROM]
    cmp   x15, #1
    b.ne  63f
    cmp   w12, #DK_TEXT                  // text next to CDATA is one text for XPath; blanks between two tags are one too
    cset  w1, eq
    cmp   w14, w16
    csinc w2, w1, wzr, ls
    bic   w2, w2, w17
    add   x0, x0, w2, uxtw
    mov   w17, w1
    b     65f
63: cmp   w12, #DK_NOTE
    b.ne  65f
    ldr   x13, [x27, #W_TEXT]
    add   x14, x13, x14
    bl    notekind
    cmp   x13, x15
    cinc  x0, x0, eq
65: ldr   w16, [x9, #D_TO]
    cmp   x10, x26
    ldr   w10, [x9, #D_END]
    b.ne  61b
    bl    place
    b     Lx
2:  add   x0, x21, #1
    bl    nameend
    mov   x1, x0
    add   x0, x21, #1
    sub   x9, x1, x0
    str   x9, [sp]                       // length of the name
    bl    append
    ldr   w9, [x19, #D_UP]
    mov   x10, #0
    ldr   x11, [x27, #W_NODES]
    tbnz  w9, #31, 3f
    add   x10, x9, #1
    add   x9, x20, x9, lsl #D_SHIFT
    ldr   w11, [x9, #D_END]
3:  mov   x12, x10
    mov   x13, #0                        // that name so far
    mov   x14, #0                        // the number, once it is known
4:  cmp   x12, x11
    b.hs  5f
    add   x9, x20, x12, lsl #D_SHIFT
    mov   x15, x12
    ldr   w12, [x9, #D_END]
    ldr   w10, [x9, #D_INFO]
    and   w10, w10, #15
    cmp   w10, #DK_ELEM
    b.ne  4b
    ldr   w16, [x28, #G_KIND]
    cmp   w16, #FT_HTML
    b.ne  40f
    ldr   w10, [x9, #D_ORD]              // only HTML has the hash of the name, in lower case
    ldr   w16, [x19, #D_ORD]
    cmp   w10, w16
    b.ne  4b
    b     42f
40: ldr   w10, [x9, #D_FROM]             // XML: Item is not item, and items is not item
    ldr   x16, [x27, #W_TEXT]
    add   x10, x16, x10
    ldr   x16, [sp]
    mov   x17, #1
41: ldrb  w9, [x10, x17]
    ldrb  w0, [x21, x17]
    cmp   x17, x16
    b.hi  43f
    add   x17, x17, #1
    cmp   w9, w0
    b.eq  41b
    b     4b
43: cmp   w9, #' '                       // the name ends here too
    b.ls  42f
    cmp   w9, #'/'
    b.eq  42f
    cmp   w9, #'>'
    b.ne  4b
42: add   x13, x13, #1
    cmp   x15, x26
    csel  x14, x13, x14, eq
    b.lo  4b
    cmp   x13, #1                        // it is there and another one too: that is enough
    b.ls  4b
5:  cmp   x13, #1
    b.ls  Lx
    mov   x0, x14
    bl    place
    b     Lx
7:  cmp   x23, #PATH_MOST
    b.hi  8f
    mov   x0, x22
    mov   x1, x23
    RETN
8:  mov   x0, #0
    RETN

notekind:                                // (x14 its "<") -> x13 2 processing instruction, 3 comment, 0 neither. Kills x12. Leaf
    ldrb  w13, [x14, #1]
    cmp   w13, #'?'
    b.eq  1f
    ldrb  w13, [x14, #2]
    cmp   w13, #'-'
    mov   x13, #3
    csel  x13, x13, xzr, eq
    ret
1:  ldur  w13, [x14, #2]                 // <?xml and a blank
    and   w13, w13, #0xffffff
    mov   w12, #0x6d78
    movk  w12, #0x6c, lsl #16
    eor   w12, w13, w12
    mov   x13, #2
    cbnz  w12, 2f
    ldrb  w12, [x14, #5]
    cmp   w12, #' '
    csel  x13, xzr, x13, ls
2:  ret
letter:                                  // (w0 byte) -> the path in x22, x23. x23 > PATH_MOST = too long. Leaf, as the next ones
    cmp   x23, #PATH_MOST
    b.hs  1f
    strb  w0, [x22, x23]
1:  add   x23, x23, #1
    ret
append:                                  // (x0 from, x1 to)
    cmp   x0, x1
    b.hs  2f
    cmp   x23, #PATH_MOST
    b.hs  1f
    ldrb  w9, [x0], #1
    strb  w9, [x22, x23]
    add   x23, x23, #1
    b     append
1:  add   x23, x23, #1
2:  ret
place:                                   // (x0 number): [number]
    mov   x9, #10
    mov   w10, #']'
    LA    x11, row_n + 31
    mov   x1, x11
    strb  w10, [x11]
1:  udiv  x12, x0, x9
    msub  x10, x12, x9, x0
    add   w10, w10, #'0'
    strb  w10, [x11, #-1]!
    mov   x0, x12
    cbnz  x0, 1b
    mov   w10, #'['
    strb  w10, [x11, #-1]!
    mov   x0, x11
    add   x1, x1, #1
    b     append
plain:                                   // (x0 from, x1 to) -> w0 1 if a key can stand behind a dot: letters, digits and _
    mov   x9, x0
    cmp   x9, x1
    b.hs  2f
    ldrb  w10, [x9]
    sub   w10, w10, #'0'
    cmp   w10, #10
    b.lo  2f
1:  cmp   x9, x1
    cset  w0, hs
    b.hs  3f
    ldrb  w10, [x9], #1
    cmp   w10, #'_'
    b.eq  1b
    sub   w11, w10, #'0'
    cmp   w11, #10
    b.lo  1b
    orr   w11, w10, #0x20
    sub   w11, w11, #'a'
    cmp   w11, #26
    b.lo  1b
2:  mov   w0, #0
3:  ret
nameend:                                 // (x0 first byte of a name) -> x0 behind it
    ldrb  w9, [x0]
    cmp   w9, #32
    b.ls  1f
    cmp   w9, #'/'
    b.eq  1f
    cmp   w9, #'>'
    b.eq  1f
    add   x0, x0, #1
    b     nameend
1:  ret

FN m_treepath                            // copyNode:
    bl    _objc_autoreleasePoolPush
    mov   x20, x0
    bl    tree_path
    cbz   x0, 8f
    bl    vns
    cbz   x0, 8f
    bl    _objc_autorelease
    bl    toboard
    b     9f
8:  ldr   w9, [x28, #G_TEST]
    cbnz  w9, 9f
    bl    _NSBeep
9:  mov   x0, x20
    bl    _objc_autoreleasePoolPop
    RETN

FN m_treevalue                           // copyValue: a string without quotes and escapes, the text of an element
    bl    _objc_autoreleasePoolPush
    mov   x20, x0
    bl    value
    cbz   x0, 8f
    bl    toboard
    b     9f
8:  ldr   w9, [x28, #G_TEST]
    cbnz  w9, 9f
    bl    _NSBeep
9:  mov   x0, x20
    bl    _objc_autoreleasePoolPop
    RETN

WFN value                                // -> x0 NSString, 0 if there is none
    bl    on
    cbz   w0, 8f
    bl    current
    tbnz  x0, #63, 8f
    ldr   x19, [x27, #W_ROWS]
    add   x19, x19, x0, lsl #D_SHIFT
    ldr   x20, [x27, #W_TEXT]
    ldp   w21, w10, [x19, #D_FROM]
    ldr   w22, [x19, #D_TO]
    ldr   w23, [x19, #D_INFO]
    and   w23, w23, #15
    cmp   w23, #DK_ELEM
    b.hi  4f
    mov   w21, w10
    b.eq  2f
    ldrb  w9, [x20, x21]                 // JSON
    cmp   w9, #'"'
    b.ne  7f
    cls   x0, NSData
    add   x2, x20, x21
    sub   x3, x22, x21
    msg   "dataWithBytes:length:"
    mov   x2, x0
    cls   x0, NSJSONSerialization
    mov   x3, #4                         // a value alone
    mov   x4, #0
    msg   "JSONObjectWithData:options:error:"
    cbz   x0, 7f                         // half a surrogate pair, for one: as it stands
    RETN
2:  mov   x24, x22                       // an element: up to its own end tag, if it has one
3:  cmp   x24, x21
    b.ls  7f
    sub   x24, x24, #1
    ldrb  w9, [x20, x24]
    cmp   w9, #'<'
    b.ne  3b
    add   x25, x20, x24
    ldrb  w9, [x25, #1]
    cmp   w9, #'/'
    b.ne  7f
    ldr   w26, [x19, #D_FROM]
    add   x26, x20, x26
    add   x0, x26, #1
    bl    nameend
    sub   x2, x0, x26
    sub   x2, x2, #1
    add   x9, x25, #2
    ldrb  w9, [x9, x2]
    cmp   w9, #'>'
    b.eq  31f
    cmp   w9, #' '
    b.hi  7f
31: add   x0, x26, #1
    add   x1, x25, #2
    bl    _strncasecmp
    cmp   w0, #0
    csel  x22, x24, x22, eq
    b     7f
4:  cmp   w23, #DK_TEXT
    b.ne  72f
7:  cmp   w23, #DK_ELEM
    b.lo  72f
    ldr   w9, [x19, #D_COUNT]            // text, or an element with one text: if that is CDATA, it has no entities
    cbnz  w9, 72f
    sub   x9, x22, x21
    cmp   x9, #12
    b.lt  72f
    add   x0, x20, x21
    cstr  x1, "<![CDATA["
    mov   x2, #9
    bl    _memcmp
    cbnz  w0, 72f
    add   x21, x21, #9
    sub   x22, x22, #3                   // ]]>
    mov   w23, #0
72: subs  x1, x22, x21
    b.ls  8f
    add   x0, x20, x21
    mov   x24, x1
    bl    vns
    cbz   x0, 8f
    bl    _objc_autorelease
    cmp   w23, #DK_ELEM
    ccmp  w23, #DK_TEXT, #4, ne
    b.ne  9f
    mov   x25, x0
    add   x0, x20, x21
    mov   w1, #'<'
    mov   x2, x24
    bl    _memchr
    cbnz  x0, 71f                        // elements in it: the source
    mov   x1, x25
    mov   x2, #0
    bl    _CFXMLCreateStringByUnescapingEntities
    cbz   x0, 71f
    bl    _objc_autorelease
9:  RETN
71: mov   x0, x25
    RETN
8:  mov   x0, #0
    RETN

WFN tree_enter                           // the tree came on screen: it opens at the caret of the source
    bl    on
    cbz   w0, 9f
    ldr   x0, [x28, #G_TV]
    msg   "selectedRange"
    cbz   x0, 1f
    mov   x2, x0
    ldr   x0, [x28, #G_TEXT]
    ldr   x1, [x28, #G_LEN]
    bl    app_u2b
    mov   x2, x0
    ldr   x0, [x27, #W_ROWS]
    ldr   x1, [x27, #W_NODES]
    cbz   x1, 1f
    bl    _n_at
    bl    show
1:  bl    current
    str   x0, [x27, #W_ENTER]
9:  RETN

WFN tree_leave                           // -> x0 place of the selected row in the text, -1 if it is the one from the start
    bl    on
    cbz   w0, 8f
    bl    current
    ldr   x9, [x27, #W_ENTER]
    cmp   x0, x9
    b.eq  8f
    tbnz  x0, #63, 8f
    ldr   x9, [x27, #W_ROWS]
    add   x9, x9, x0, lsl #D_SHIFT
    ldr   w0, [x9, #D_FROM]
    RETN
8:  mov   x0, #-1
    RETN

WFN t_select                             // the status line tells where it is
    bl    on
    cbz   w0, 9f
    bl    status
9:  RETN

// ================================================================ show

WFN tree, 16
    ldr   x20, [x28, #G_LEN]
    mov   x1, #(MAX_TREE >> 20)
    mov   x9, #MAX_TREE
    cmp   x20, x9
    b.ls  1f
    bl    toolong
    RETN
1:  add   x0, x27, #W_TEXT
    add   x1, x20, #64
    bl    _ar_alloc                      // fresh pages: the 64 bytes behind the text are zero
    mov   x19, x0
    ldr   x1, [x28, #G_TEXT]
    mov   x2, x20
    bl    _memcpy
    str   x20, [x27, #W_LEN]
    add   x0, x27, #W_CLS
    add   x1, x20, #64
    bl    _ar_alloc
    mov   x21, x0
    ldr   w0, [x28, #G_KIND]
    mov   x1, x19
    mov   x2, x20
    mov   x3, x21
    add   x4, x27, #W_TOC
    add   x5, x27, #W_SCR
    bl    _f_scan
    ldr   w3, [x28, #G_KIND]
    cmp   w3, #FT_HTML                   // HTML has no errors
    ccmn  x0, #1, #4, ne
    b.ne  8f
    ldr   x9, [x27, #W_SCR]
    str   x9, [x27, #W_SCR + A_CUR]
    mov   x0, x19
    mov   x1, x20
    mov   x2, x21
    add   x4, x27, #W_ROWS
    add   x5, x27, #W_SCR
    bl    _n_index
    cmn   x0, #1
    b.eq  8f
    str   x0, [x27, #W_NODES]
    mov   x1, x0
    ldr   x0, [x27, #W_ROWS]
    mov   x2, #FIRST_ROWS
    bl    _n_level
    mov   w2, w0
    ldr   x0, [x27, #W_ROWS]
    ldr   x1, [x27, #W_NODES]
    bl    _n_open
    bl    relist
    mov   w9, #M_TREE
    str   w9, [x27, #W_MODE]
    ldr   x0, [x27, #W_CUT]              // once
    cbnz  x0, 2f
    cls   x0, NSMutableParagraphStyle
    bl    _objc_opt_new
    str   x0, [x27, #W_CUT]
    mov   x2, #4                         // truncate the tail
    msg   "setLineBreakMode:"
    cls   x0, NSTableView
    cstr  x1, "MeditTree"
    LA    x2, t_methods
    bl    vclass
    str   x0, [x27, #W_TREECLASS]
2:  ldr   x0, [x27, #W_TREECLASS]
    bl    _objc_alloc
    rect  0, 0, 679, 612
    msg   "initWithFrame:"
    str   x0, [x27, #W_MAIN]
    mov   x22, x0
    mov   x2, #4                         // plain
    msg   "setStyle:"
    mov   x0, x22
    mov   x2, #0
    msg   "setHeaderView:"
    mov   w0, #X_NONE
    bl    attr
    ext   x2, _NSFontAttributeName
    msg   "objectForKey:"
    mov   x23, x0
    msg   "ascender"
    str   d0, [sp]
    mov   x0, x23
    msg   "descender"
    ldr   d1, [sp]
    fsub  d0, d1, d0
    fmov  d1, #6.0
    fadd  d0, d0, d1
    frintp d0, d0
    mov   x0, x22
    msg   "setRowHeight:"
    mov   x0, x22
    fmov  d0, xzr
    fmov  d1, xzr
    msg   "setIntercellSpacing:"
    mov   x0, x22
    mov   w2, #1
    msg   "setAllowsMultipleSelection:"
    mov   x0, x22
    mov   w2, #0
    msg   "setAllowsTypeSelect:"
    mov   x0, x22
    mov   x2, #1                         // the one column is as wide as the view
    msg   "setColumnAutoresizingStyle:"
    mov   x0, x22
    mov   x2, #1                         // no focus ring
    msg   "setFocusRingType:"
    LA    x0, c_back
    bl    color
    mov   x2, x0
    mov   x0, x22
    msg   "setBackgroundColor:"
    mov   x0, x22
    ns    x2, "Structure"
    msg   "setAccessibilityLabel:"
    cls   x0, NSTableColumn
    bl    _objc_alloc
    ns    x2, "0"
    msg   "initWithIdentifier:"
    mov   x23, x0
    mov   w2, #0
    msg   "setEditable:"
    mov   x0, x23
    dbl   d0, 100000.0
    msg   "setMaxWidth:"
    mov   x0, x22
    mov   x2, x23
    msg   "addTableColumn:"
    mov   x0, x23
    bl    _objc_release
    mov   x0, x22
    mov   x2, x22
    msg   "setDelegate:"
    mov   x0, x22
    mov   x2, x22
    msg   "setDataSource:"
    mov   x0, x22
    bl    inscroll
    ldr   x0, [x27, #W_BODY]             // air above the first row
    mov   w2, #0
    msg   "setAutomaticallyAdjustsContentInsets:"
    ldr   x0, [x27, #W_BODY]
    rect  10, 0, 10, 0
    msg   "setContentInsets:"
    mov   x0, x22
    msg   "sizeLastColumnToFit"
    bl    mkbar
    mov   w0, #1
    RETN
8:  mov   w0, #-1
    RETN

// tree_jump(x0 entry): the outline of our scan has the entries of that of the source, in the same order
WFN tree_jump, 16
    ldp   x9, x10, [x27, #W_TOC]
1:  cmp   x9, x10
    b.hs  8f
    cbz   x0, 3f
2:  ldrb  w11, [x9], #1
    cmp   w11, #10
    b.ne  2b
    sub   x0, x0, #1
    b     1b
3:  ldrb  w11, [x9], #1                  // level, then the place
    cmp   w11, #9
    b.ne  3b
    mov   x2, #0
    mov   w12, #10
4:  ldrb  w11, [x9], #1
    sub   w11, w11, #'0'
    cmp   w11, #9
    b.hi  5f
    madd  x2, x2, x12, x11
    b     4b
5:  ldr   x0, [x27, #W_ROWS]
    ldr   x1, [x27, #W_NODES]
    cbz   x1, 8f
    bl    _n_at
    bl    show
    ldr   x0, [x27, #W_MAIN]             // two rows from the top
    msg   "selectedRow"
    mov   x2, x0
    ldr   x0, [x27, #W_MAIN]
    msg   "rectOfRow:"
    fadd  d3, d3, d3
    fsub  d1, d1, d3
    fmov  d0, xzr
    fmaxnm d1, d1, d0
    ldr   x0, [x27, #W_MAIN]
    msg   "scrollPoint:"
    mov   w0, #1
    RETN
8:  mov   w0, #0
    RETN

// ================================================================ find

.set P_CUR, 0                            // node of the selected row, -1 = none
.set P_TOTAL, 8                          // rows that hold the text
.set P_FIRST, 16
.set P_LAST, 24
.set P_PREV, 32                          // the last one before the current, and its number; 0 = none
.set P_PREVN, 40
.set P_HERE, 48                          // number of the current one
.set P_NEXT, 56
.set P_NEXTN, 64
.set P_DIR, 72
// tree_find(x0 NSString, x1 direction): selects the next row that holds the text, around the end. A-Z = a-z. One pass finds the
// row before, the row after and the count. Rows that are closed away open.
WFN tree_find, 96
    str   x1, [sp, #P_DIR]
    LA    x20, view_needle
    msg   "UTF8String"
    cbz   x0, Lno                        // half of a surrogate pair
    mov   x21, #0
1:  ldrb  w9, [x0, x21]
    cbz   w9, 2f
    sub   w10, w9, #'A'
    cmp   w10, #26
    add   w10, w9, #32
    csel  w9, w10, w9, lo
    strb  w9, [x20, x21]
    add   x21, x21, #1
    cmp   x21, #256
    b.lo  1b
    b     Lno
2:  bl    current
    stp   x0, xzr, [sp]
    stp   xzr, xzr, [sp, #P_FIRST]
    stp   xzr, xzr, [sp, #P_PREV]
    stp   xzr, xzr, [sp, #P_HERE]
    str   xzr, [sp, #P_NEXTN]
    ldr   x26, [x27, #W_NODES]
    cbz   x26, Lno
    ldr   x25, [x27, #W_ROWS]
    ldr   x22, [x27, #W_TEXT]
    ldr   x23, [x27, #W_LEN]
    add   x23, x22, x23
    mov   x24, #0                        // node at work
    mov   x19, x22
3:  mov   x0, x19
    mov   x1, x23
    mov   x2, x20
    mov   x3, x21
    bl    seek
    cbz   x0, 7f
    sub   x9, x0, x22
    mov   x10, #1                        // forward to the last node that starts at or before it: steps that double, then halve
4:  add   x11, x24, x10
    cmp   x11, x26
    b.hs  5f
    lsl   x12, x11, #D_SHIFT
    ldr   w12, [x25, x12]
    cmp   x12, x9
    b.hi  5f
    mov   x24, x11
    lsl   x10, x10, #1
    b     4b
5:  lsr   x10, x10, #1
    cbz   x10, 6f
    add   x11, x24, x10
    cmp   x11, x26
    b.hs  5b
    lsl   x12, x11, #D_SHIFT
    ldr   w12, [x25, x12]
    cmp   x12, x9
    csel  x24, x11, x24, ls
    b     5b
6:  add   x10, x25, x24, lsl #D_SHIFT    // a row shows its own part only: not the end tag, not what stands between two rows
    ldp   w12, w13, [x10, #D_VAL]
    ldr   w14, [x10, #D_COUNT]
    cmp   w14, #0
    csel  w12, w12, w13, ne
    ldr   w13, [x10]
    add   x19, x0, #1
    cmp   x9, x12
    b.hs  3b
    cmp   x9, x13
    b.lo  3b
    ldr   x9, [sp, #P_TOTAL]
    add   x9, x9, #1
    str   x9, [sp, #P_TOTAL]
    cmp   x9, #1
    b.ne  61f
    str   x24, [sp, #P_FIRST]
61: str   x24, [sp, #P_LAST]
    ldr   x11, [sp, #P_CUR]
    cmp   x24, x11
    b.gt  62f
    b.eq  63f
    stp   x24, x9, [sp, #P_PREV]
    b     64f
63: str   x9, [sp, #P_HERE]
    b     64f
62: ldr   x12, [sp, #P_NEXTN]
    cbnz  x12, 64f
    stp   x24, x9, [sp, #P_NEXT]
64: add   x11, x24, #1                   // go on in the next row
    cmp   x11, x26
    b.hs  7f
    ldr   w11, [x10, #1 << D_SHIFT]
    add   x19, x22, x11
    b     3b
7:  ldr   x9, [sp, #P_TOTAL]
    cbz   x9, Lno
    ldr   x10, [sp, #P_DIR]
    tbnz  x10, #63, 8f
    ldr   x0, [sp, #P_CUR]
    ldr   x1, [sp, #P_HERE]
    cmp   x10, #0
    ccmp  x1, #0, #4, eq
    b.ne  9f                             // still typing, and the row fits
    ldp   x0, x1, [sp, #P_NEXT]
    cbnz  x1, 9f
    ldr   x0, [sp, #P_FIRST]
    mov   x1, #1
    b     9f
8:  ldp   x0, x1, [sp, #P_PREV]
    cbnz  x1, 9f
    ldr   x0, [sp, #P_LAST]
    mov   x1, x9
9:  mov   x19, x1
    bl    show
    ldr   x9, [sp, #P_TOTAL]
    stp   x19, x9, [sp]
    LA    x0, row_b
    mov   x1, #100
    cstr  x2, "%ld of %ld"
    bl    _snprintf
    sxtw  x1, w0
    LA    x0, row_b
    bl    vns
    bl    _objc_autorelease
    bl    count
    RETN
Lno:
    ns    x0, "Not found"
    bl    count
    RETN

// ================================================================ the menu

on:                                      // (x27, x28) -> w0 1 if the tree is on screen, w9 kind, x10 _view_want. Leaf
    ldr   w9, [x28, #G_READER]
    ldr   w0, [x27, #W_MODE]
    cmp   w0, #M_TREE
    csel  w0, w9, wzr, eq
    ldr   w9, [x28, #G_KIND]
    LA    x10, _view_want
    ret

WFN m_tree                               // treeView: the source or the other view becomes the tree, the tree becomes the other view
    bl    on
    sub   w11, w9, #FT_JSON              // json, xml, html
    cmp   w11, #2
    b.hi  9f
    eor   w0, w0, #1
    strb  w0, [x10, x9]
    ldr   w9, [x28, #G_TEST]
    cbnz  w9, 1f
    ldrb  w2, [x10, #FT_JSON]
    ldrb  w11, [x10, #FT_XML]
    ldrb  w12, [x10, #FT_HTML]
    orr   w2, w2, w11, lsl #1
    orr   w2, w2, w12, lsl #2
    orr   w2, w2, #8                     // 0 = never chosen
    ns    x3, "Structure"
    bl    remember
1:  mov   w9, #1
    str   w9, [x28, #G_HOLD]
    bl    app_unread
    bl    app_reader
    str   wzr, [x28, #G_HOLD]
    cbnz  w0, 9f
    bl    reveal
9:  RETN

WFN tree_start                           // what the user chose last time
    ns    x2, "Structure"
    bl    remembered
    cbz   x0, 9f
    LA    x10, _view_want
    ubfx  w9, w0, #0, #1
    strb  w9, [x10, #FT_JSON]
    ubfx  w9, w0, #1, #1
    strb  w9, [x10, #FT_XML]
    ubfx  w9, w0, #2, #1
    strb  w9, [x10, #FT_HTML]
9:  RETN

WFN all                                  // (w0 levels to open)
    mov   w19, w0
    bl    on
    cbz   w0, 9f
    bl    current
    mov   x20, x0
    mov   w2, w19
    ldr   x0, [x27, #W_ROWS]
    ldr   x1, [x27, #W_NODES]
    bl    _n_open
    mov   x0, x20
    bl    again
9:  RETN
m_treeopen:
    mov   w0, #256
    b     all
m_treeclose:
    mov   w0, #0
    b     all

// tree_valid(x0 menu item, x1 action) -> w0 1 or 0, -1 = not ours
WFN tree_valid
    mov   x19, x0
    mov   x20, x1
    bl    on
    mov   w21, w0
    sub   w22, w9, #FT_JSON
    selr  x9, "treeView:"
    cmp   x20, x9
    b.ne  1f
    mov   x0, x19
    mov   x2, x21
    msg   "setState:"
    cmp   w22, #2
    cset  w0, ls
    RETN
1:  mov   w0, w21
    selr  x9, "treeOpen:"
    selr  x10, "treeClose:"
    selr  x11, "copyNode:"
    cmp   x20, x9
    ccmp  x20, x10, #4, ne
    ccmp  x20, x11, #4, ne
    selr  x9, "copyValue:"
    ccmp  x20, x9, #4, ne
    b.eq  9f
    mov   w0, #-1
9:  RETN
