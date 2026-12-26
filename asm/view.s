// view.s: the reader views over the text: tidy JSON and XML, the CSV grid, the HTML page. Contract: FORMATS.md, "Window". Owner: view.
//   view_has(w0 kind) -> w0      view_show() -> w0      view_hide()      view_find()      view_error() -> x0 C string
// More than the contract asks:
//   view_next(w0 1 or -1)        next or previous match, for Cmd+G
//   view_shoot(x0 NSBitmapImageRep of the window content) draws the page, which cacheDisplayInRect leaves out
//
// One container covers G_SCROLL, which is hidden meanwhile. In it, from the top: find bar (grid, page), the view, a note line.
// Nothing here points into G_TEXT after view_show returns: text and page work on a result of their own, the grid on a copy.
// All memory of the arenas goes back at view_hide.
//
// The page: untrusted. Four walls, each enough for most of it: script is off; a content policy stands before the text;
// a rule list blocks each load that is no document (the policy lets <link rel=preconnect> open a connection); the
// navigation delegate allows our own load and jumps inside the page, nothing else.
.include "app_defs.inc"
.globl vns, inscroll, mkbar, seek, toolong, vclass, count, finder, view_buf, view_needle
.globl view_has, view_show, view_hide, view_find, view_error, view_next, view_shoot, view_jump, view_zoom, view_zoomed
.globl _view_G, _view_mode, _view_box, _view_main, _view_url, _view_board, _view_loaded, _view_count, _view_note, _view_field, _view_rules

.set MAX_TIDY, 64<<20                    // source bytes for tidy text and pages
.set MAX_RESULT, 256<<20                 // bytes of tidy text
.set MAX_GRID, 512<<20
.set MAX_COLS, 500                       // columns on screen
.set MAX_LINE, 100000                    // longer lines are shortened: AppKit lays out a line as a whole, 4 MB in a second
.set MAX_NEEDLE, 256
.include "view_defs.inc"
.set U_START, 0x80                       // first unit of a line
.set U_BLANK, 0x40                       // leading blank

.zerofill __DATA,__bss,_view_G,W_SIZE,4
.zerofill __DATA,__bss,view_buf,8192,4
.zerofill __DATA,__bss,view_needle,MAX_NEEDLE,4
.globl _view_want
.section __DATA,__data
_view_want: .byte 0, 0, 1, 1, 0, 0, 0, 0 // by kind: 1 = the tree, 0 = tidy text or page
.text
.zerofill __DATA,__bss,view_stat,16*MAX_COLS,4   // per column: u32 width in characters, u32 numbers, u32 filled cells, u32 0
.set _view_mode, _view_G + W_MODE
.set _view_box, _view_G + W_BOX
.set _view_main, _view_G + W_MAIN
.set _view_url, _view_G + W_URL
.set _view_board, _view_G + W_BOARD
.set _view_loaded, _view_G + W_LOADED
.set _view_count, _view_G + W_COUNT
.set _view_note, _view_G + W_NOTE
.set _view_field, _view_G + W_FIELD
.set _view_rules, _view_G + W_RULES
.section __DATA,__objc_imageinfo,regular,no_dead_strip
    .p2align 2
    .long 0, 0x40
.text

// ================================================================ text (leaf routines)

// fnext(x0 field, x1 end of the row, w2 separator) -> x0 end of the field: at the separator or the end of the row
    .p2align 4
fnext:
    cmp   x0, x1
    b.hs  9f
    ldrb  w9, [x0]
    cmp   w9, #'"'
    b.ne  3f
    add   x0, x0, #1
1:  cmp   x0, x1
    b.hs  9f
    ldrb  w9, [x0], #1
    cmp   w9, #'"'
    b.ne  1b
    cmp   x0, x1
    b.hs  9f
    ldrb  w9, [x0]
    cmp   w9, #'"'
    b.ne  3f
    add   x0, x0, #1
    b     1b
3:  cmp   x0, x1
    b.hs  9f
    ldrb  w9, [x0]
    cmp   w9, w2
    b.eq  9f
    add   x0, x0, #1
    b     3b
9:  ret

// rowspan(x0 row; x27) -> x0 first byte, x1 end without its LF
rowspan:
    ldr   x9, [x27, #W_ROWS]
    add   x9, x9, x0, lsl #2
    ldp   w10, w11, [x9]
    ldr   x9, [x27, #W_TEXT]
    add   x12, x9, x10
    add   x1, x9, x11
    cmp   x1, x12
    b.ls  1f
    ldurb w11, [x1, #-1]
    cmp   w11, #10
    cset  w11, eq
    sub   x1, x1, x11
1:  cbnz  w10, 2f                        // a BOM is no text
    ldr   w11, [x12]
    and   w11, w11, #0xffffff
    mov   w10, #0xbbef
    movk  w10, #0xbf, lsl #16
    cmp   w11, w10
    b.ne  2f
    add   x12, x12, #3
2:  mov   x0, x12
    cmp   x1, x0
    csel  x1, x1, x0, hs
    ret

// rowof(x0 byte offset; x27) -> x0 the row that holds it
rowof:
    ldr   x9, [x27, #W_ROWS]
    mov   x10, #0                        // starts at or before the offset
    ldr   x11, [x27, #W_NROWS]           // starts after it, or none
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

// isnum(x0 bytes, x1 len) -> w0: -?digits[.digits][e[+-]digits]
isnum:
    add   x1, x0, x1
    cmp   x0, x1
    b.hs  8f
    ldrb  w9, [x0]
    cmp   w9, #'-'
    cinc  x0, x0, eq
    mov   w12, #0                        // 0 whole part, 1 after the point, 2 exponent
1:  mov   x10, x0
2:  cmp   x0, x1
    b.hs  3f
    ldrb  w9, [x0]
    sub   w11, w9, #'0'
    cmp   w11, #9
    b.hi  3f
    add   x0, x0, #1
    b     2b
3:  cmp   x0, x10
    b.eq  8f
    cmp   x0, x1
    b.hs  7f
    add   x0, x0, #1
    cmp   w9, #'.'
    ccmp  w12, #0, #0, eq
    b.ne  4f
    mov   w12, #1
    b     1b
4:  orr   w9, w9, #0x20
    cmp   w9, #'e'
    ccmp  w12, #2, #4, eq
    b.eq  8f
    mov   w12, #2
    cmp   x0, x1
    b.hs  8f
    ldrb  w9, [x0]
    mov   w11, #'-'
    cmp   w9, #'+'
    ccmp  w9, w11, #4, ne
    cinc  x0, x0, eq
    b     1b
7:  mov   w0, #1
    ret
8:  mov   w0, #0
    ret

// chars(x0 bytes, x1 end) -> x0 characters, wide ones count twice, 70 at most
chars:
    mov   x9, x0
    mov   x0, #0
    mov   x12, #70
1:  cmp   x9, x1
    ccmp  x0, x12, #2, lo
    b.hs  2f
    ldrb  w10, [x9], #1
    and   w11, w10, #0xc0
    cmp   w11, #0x80
    cinc  x0, x0, ne
    cmp   w10, #0xe3
    cinc  x0, x0, hs
    b     1b
2:  ret

// seek(x0 from, x1 end, x2 needle in lower case, x3 its length > 0) -> x0 first place, or 0. A-Z = a-z.
    .p2align 4
seek:
    sub   x1, x1, x3                     // last place it can start
    ldrb  w4, [x2]
    sub   x9, x3, #1
    ldrb  w5, [x2, x9]
    dup   v4.16b, w4
    dup   v5.16b, w5
    sub   w10, w4, #'a'                  // the case bit counts for letters only
    cmp   w10, #26
    mov   w11, #0x20
    csel  w10, w11, wzr, lo
    dup   v6.16b, w10
    sub   w10, w5, #'a'
    cmp   w10, #26
    csel  w10, w11, wzr, lo
    dup   v7.16b, w10
1:  cmp   x0, x1
    b.gt  8f
    ldr   q0, [x0]
    ldr   q1, [x0, x9]
    orr   v0.16b, v0.16b, v6.16b
    orr   v1.16b, v1.16b, v7.16b
    cmeq  v0.16b, v0.16b, v4.16b
    cmeq  v1.16b, v1.16b, v5.16b
    and   v0.16b, v0.16b, v1.16b
    shrn  v0.8b, v0.8h, #4
    fmov  x12, d0
    cbnz  x12, 2f
    add   x0, x0, #16
    b     1b
2:  rbit  x13, x12
    clz   x13, x13
    lsr   x13, x13, #2
    add   x14, x0, x13                   // candidate
    cmp   x14, x1
    b.gt  8f
    mov   x15, #0
3:  ldrb  w10, [x14, x15]
    ldrb  w11, [x2, x15]
    sub   w16, w10, #'A'
    cmp   w16, #26
    add   w16, w10, #32
    csel  w10, w16, w10, lo
    cmp   w10, w11
    b.ne  4f
    add   x15, x15, #1
    cmp   x15, x3
    b.lo  3b
    mov   x0, x14
    ret
4:  lsl   x13, x13, #2
    mov   x10, #15
    lsl   x10, x10, x13
    bic   x12, x12, x10
    cbnz  x12, 2b
    add   x0, x0, #16
    b     1b
8:  mov   x0, #0
    ret

// units(x0 text, x1 len, x2 cls): one class per UTF-16 unit, in place, with U_START and U_BLANK -> x0 units
    .p2align 4
units:
    add   x1, x0, x1
    mov   x3, x2
    mov   w4, #(U_START | U_BLANK)       // flags of the next unit; U_BLANK stays while there are only blanks
1:  cmp   x0, x1
    b.hs  9f
    ldrb  w5, [x0], #1
    ldrb  w6, [x2], #1
    and   w7, w5, #0xc0
    cmp   w7, #0x80
    b.eq  1b
    cmp   w5, #' '
    and   w8, w4, #U_START
    csel  w4, w4, w8, eq
    orr   w6, w6, w4
    strb  w6, [x3], #1
    and   w4, w4, #U_BLANK
    cmp   w5, #10
    mov   w8, #(U_START | U_BLANK)
    csel  w4, w8, w4, eq
    cmp   w5, #0xf0
    b.lo  1b
    strb  w6, [x3], #1
    b     1b
9:  ldr   x2, [x27, #W_CLS]
    sub   x0, x3, x2
    ret

// ================================================================ small AppKit helpers

// vns(x0 bytes, x1 len) -> x0 +1 NSString or 0
vns:
    mov   x2, x1
    mov   x1, x0
    mov   x0, #0
    movz  w3, #0x0100
    movk  w3, #0x0800, lsl #16           // kCFStringEncodingUTF8
    mov   w4, #0
    b     _CFStringCreateWithBytes

// bigstr(x0 valid UTF-8, x1 len, w2 1 = the string has its own copy) -> x0 +1 NSString or 0; else it lives as long as W_SCR.
// CFStringCreateWithBytes takes a buffer that grows when the text is not ASCII, and malloc keeps each one: 23 MB for 13 MB of text.
WFN bigstr
    mov   x19, x0
    mov   x20, x1
    mov   w21, w2
    add   x3, x0, x1
    mov   x4, x0
1:  sub   x5, x3, x4                     // ASCII only?
    cmp   x5, #16
    b.lo  2f
    ldr   q0, [x4], #16
    umaxv b0, v0.16b
    umov  w5, v0.b[0]
    tbz   w5, #7, 1b
    b     4f
2:  cmp   x4, x3
    b.hs  3f
    ldrb  w5, [x4], #1
    tbz   w5, #7, 2b
    b     4f
3:  mov   x0, x19
    mov   x1, x20
    bl    vns
    RETN
4:  ldr   x9, [x27, #W_SCR]
    str   x9, [x27, #W_SCR + A_CUR]
    add   x0, x27, #W_SCR
    lsl   x1, x20, #1
    add   x1, x1, #64
    bl    _ar_alloc
    mov   x22, x0
    add   x3, x19, x20
    mov   x4, x0
5:  cmp   x19, x3
    b.hs  8f
    ldrb  w5, [x19], #1
    tbz   w5, #7, 7f
    ldrb  w6, [x19], #1
    and   w6, w6, #63
    cmp   w5, #0xe0
    b.hs  6f
    bfi   w6, w5, #6, #5
    mov   w5, w6
    b     7f
6:  ldrb  w7, [x19], #1
    and   w7, w7, #63
    bfi   w7, w6, #6, #6
    cmp   w5, #0xf0
    b.hs  61f
    bfi   w7, w5, #12, #4
    mov   w5, w7
    b     7f
61: ldrb  w8, [x19], #1
    and   w8, w8, #63
    bfi   w8, w7, #6, #12
    bfi   w8, w5, #18, #3
    sub   w8, w8, #0x10, lsl #12
    lsr   w5, w8, #10
    add   w5, w5, #0xd, lsl #12          // 0xd800
    add   w5, w5, #0x800
    strh  w5, [x4], #2
    and   w5, w8, #0x3ff
    add   w5, w5, #0xd, lsl #12          // 0xdc00
    add   w5, w5, #0xc00
7:  strh  w5, [x4], #2
    b     5b
8:  sub   x2, x4, x22
    lsr   x2, x2, #1
    mov   x1, x22
    mov   x0, #0
    cbnz  w21, 9f
    ext   x3, _kCFAllocatorNull
    bl    _CFStringCreateWithCharactersNoCopy
    RETN
9:  bl    _CFStringCreateWithCharacters
    RETN

// gstr(x0 bytes, x1 len, x2 most bytes < 8000, w3 1 = keep LF) -> x0 autoreleased string; control bytes are blanks, a cut ends in an ellipsis
WFN gstr
    mov   x19, x0
    mov   x20, x1
    LA    x21, view_buf
    mov   w22, #0
    cmp   x20, x2
    b.ls  2f
    mov   x20, x2
    mov   w22, #1
1:  cbz   x20, 2f                        // cut at a character
    ldrb  w9, [x19, x20]
    and   w9, w9, #0xc0
    cmp   w9, #0x80
    b.ne  2f
    sub   x20, x20, #1
    b     1b
2:  mov   x10, #0
    mov   w12, #32
3:  cmp   x10, x20
    b.hs  5f
    ldrb  w9, [x19, x10]
    cmp   w9, #32
    b.hs  4f
    cmp   w9, #10
    ccmp  w3, #0, #4, eq
    csel  w9, w9, w12, ne
4:  strb  w9, [x21, x10]
    add   x10, x10, #1
    b     3b
5:  cbz   w22, 6f
    mov   w9, #0x80e2                    // U+2026
    strh  w9, [x21, x10]
    add   x10, x10, #2
    mov   w9, #0xa6
    strb  w9, [x21, x10]
    add   x10, x10, #1
6:  mov   x0, x21
    mov   x1, x10
    bl    vns
    cbz   x0, 7f
    bl    _objc_autorelease
    RETN
7:  ns    x0, ""
    RETN

// The colours, the font and the paragraph style are those of the source view: color, attr and c_* of app.s.
// vbox(x0 parent or 0, x1 colour, x2 autoresizing, d0-d3 frame) -> x0 flat view; without a parent it is +1
WFN vbox, 32
    mov   x19, x0
    mov   x20, x1
    mov   x21, x2
    stp   d0, d1, [sp]
    stp   d2, d3, [sp, #16]
    cls   x0, NSBox
    bl    _objc_alloc
    ldp   d0, d1, [sp]
    ldp   d2, d3, [sp, #16]
    msg   "initWithFrame:"
    mov   x22, x0
    mov   x2, #4                         // NSBoxCustom
    msg   "setBoxType:"
    mov   x0, x22
    mov   x2, #0
    msg   "setTitlePosition:"
    mov   x0, x22
    fmov  d0, xzr
    msg   "setBorderWidth:"
    mov   x0, x22
    fmov  d0, xzr
    fmov  d1, xzr
    msg   "setContentViewMargins:"
    mov   x0, x20
    bl    color
    mov   x2, x0
    mov   x0, x22
    msg   "setFillColor:"
    mov   x0, x22
    mov   x2, x21
    msg   "setAutoresizingMask:"
    cbz   x19, 1f
    mov   x0, x19
    mov   x2, x22
    msg   "addSubview:"
    mov   x0, x22
    bl    _objc_release
1:  mov   x0, x22
    RETN

// vlabel(x0 parent, d0-d3 frame, x1 autoresizing) -> x0 small quiet label, owned by the parent
WFN vlabel, 32
    mov   x19, x0
    mov   x20, x1
    stp   d0, d1, [sp]
    stp   d2, d3, [sp, #16]
    cls   x0, NSTextField
    ns    x2, ""
    msg   "labelWithString:"
    mov   x21, x0
    ldp   d0, d1, [sp]
    ldp   d2, d3, [sp, #16]
    msg   "setFrame:"
    mov   x0, x21
    mov   x2, x20
    msg   "setAutoresizingMask:"
    mov   x0, x21
    mov   x2, #4                         // truncate the tail
    msg   "setLineBreakMode:"
    cls   x0, NSFont
    dbl   d0, 11.0
    fmov  d1, xzr
    msg   "monospacedDigitSystemFontOfSize:weight:"
    mov   x2, x0
    mov   x0, x21
    msg   "setFont:"
    LA    x0, c_status
    bl    color
    mov   x2, x0
    mov   x0, x21
    msg   "setTextColor:"
    mov   x0, x19
    mov   x2, x21
    msg   "addSubview:"
    mov   x0, x21
    RETN

// vbutton(x0 parent, x1 symbol or 0, x2 title, x3 action, d0-d3 frame)
WFN vbutton, 32
    mov   x19, x0
    mov   x20, x1
    mov   x21, x2
    mov   x22, x3
    stp   d0, d1, [sp]
    stp   d2, d3, [sp, #16]
    cbz   x20, 1f
    cls   x0, NSImage
    mov   x2, x20
    mov   x3, x21
    msg   "imageWithSystemSymbolName:accessibilityDescription:"
    cbz   x0, 1f
    mov   x2, x0
    cls   x0, NSButton
    ldr   x3, [x27, #W_CTL]
    mov   x4, x22
    msg   "buttonWithImage:target:action:"
    b     2f
1:  cls   x0, NSButton
    mov   x2, x21
    ldr   x3, [x27, #W_CTL]
    mov   x4, x22
    msg   "buttonWithTitle:target:action:"
2:  mov   x23, x0
    ldp   d0, d1, [sp]
    ldp   d2, d3, [sp, #16]
    msg   "setFrame:"
    mov   x0, x23
    mov   x2, #1                         // stays at the right edge
    msg   "setAutoresizingMask:"
    mov   x0, x23
    mov   x2, x21
    msg   "setToolTip:"
    mov   x0, x19
    mov   x2, x23
    msg   "addSubview:"
    RETN

// arrange(): bar on top, note at the bottom, the view gets the rest
WFN arrange, 32
    ldr   x0, [x27, #W_BOX]
    msg   "contentView"
    msg   "bounds"
    fmov  d0, xzr
    fmov  d1, xzr
    stp   d2, d3, [sp]
    str   d1, [sp, #16]                  // bottom of the view
    ldr   x19, [x27, #W_NOTE]
    cbz   x19, 1f
    dbl   d3, 24.0
    str   d3, [sp, #16]
    mov   x0, x19
    msg   "setFrame:"
1:  ldr   x19, [x27, #W_BAR]
    cbz   x19, 2f
    mov   x0, x19
    msg   "isHidden"
    tbnz  w0, #0, 2f
    ldp   d2, d3, [sp]
    dbl   d4, 40.0
    fsub  d1, d3, d4
    str   d1, [sp, #8]
    fmov  d0, xzr
    fmov  d3, d4
    mov   x0, x19
    msg   "setFrame:"
2:  fmov  d0, xzr
    ldr   d1, [sp, #16]
    ldp   d2, d3, [sp]
    fsub  d3, d3, d1
    ldr   x0, [x27, #W_BODY]
    msg   "setFrame:"
    RETN

// note(x0 NSString): one quiet line below the view
WFN note
    mov   x19, x0
    ldr   x0, [x27, #W_NOTELINE]
    cbnz  x0, 1f
    ldr   x0, [x27, #W_BOX]
    msg   "contentView"
    LA    x1, c_back
    mov   x2, #34
    rect  0, 0, 679, 24
    bl    vbox
    str   x0, [x27, #W_NOTE]
    msg   "contentView"
    mov   x20, x0
    LA    x1, c_line
    mov   x2, #10
    rect  0, 23, 679, 1
    bl    vbox
    mov   x0, x20
    mov   x1, #2
    rect  18, 5, 643, 14
    bl    vlabel
    str   x0, [x27, #W_NOTELINE]
1:  mov   x2, x19
    msg   "setStringValue:"
    RETN

// mkbar(): the find bar of the grid and the page, hidden
WFN mkbar
    ldr   x0, [x27, #W_BOX]
    msg   "contentView"
    LA    x1, c_side
    mov   x2, #10
    rect  0, 600, 679, 40
    bl    vbox
    str   x0, [x27, #W_BAR]
    mov   w2, #1
    msg   "setHidden:"
    ldr   x0, [x27, #W_BAR]
    msg   "contentView"
    mov   x20, x0
    cls   x0, NSSearchField
    bl    _objc_alloc
    rect  16, 8, 300, 24
    msg   "initWithFrame:"
    str   x0, [x27, #W_FIELD]
    mov   x21, x0
    ns    x2, "Find"
    msg   "setPlaceholderString:"
    mov   x0, x21
    ldr   x2, [x27, #W_CTL]
    msg   "setDelegate:"
    mov   x0, x21
    mov   x2, #2
    msg   "setAutoresizingMask:"
    mov   x0, x20
    mov   x2, x21
    msg   "addSubview:"
    mov   x0, x21
    bl    _objc_release
    mov   x0, x20
    mov   x1, #1
    rect  330, 13, 160, 14
    bl    vlabel
    str   x0, [x27, #W_COUNT]
    mov   x0, x20
    ns    x1, "chevron.left"
    ns    x2, "Previous match"
    selr  x3, "readerPrevious:"
    rect  506, 8, 34, 24
    bl    vbutton
    mov   x0, x20
    ns    x1, "chevron.right"
    ns    x2, "Next match"
    selr  x3, "readerNext:"
    rect  544, 8, 34, 24
    bl    vbutton
    mov   x0, x20
    mov   x1, #0
    ns    x2, "Done"
    selr  x3, "readerDone:"
    rect  594, 8, 68, 24
    bl    vbutton
    mov   x0, x20
    LA    x1, c_line
    mov   x2, #2
    rect  0, 0, 679, 1
    bl    vbox
    RETN

// ================================================================ classes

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
    .section __DATA,__const
    .p2align 3
v_methods:
METHOD "readerResized:", c_resized, "v@:@"
METHOD "readerClip:", c_clip, "v@:@"
METHOD "readerNext:", c_next, "v@:@"
METHOD "readerPrevious:", c_prev, "v@:@"
METHOD "readerDone:", c_done, "v@:@"
METHOD "controlTextDidChange:", c_typed, "v@:@"
METHOD "control:textView:doCommandBySelector:", c_key, "B@:@@:"
METHOD "layoutManager:shouldUseTemporaryAttributes:forDrawingToScreen:atCharacterIndex:effectiveRange:", c_attr, "@@:@@BQ^{_NSRange=QQ}"
METHOD "numberOfRowsInTableView:", c_rows, "q@:@"
METHOD "tableView:objectValueForTableColumn:row:", c_value, "@@:@@q"
METHOD "tableView:toolTipForCell:rect:tableColumn:row:mouseLocation:", c_tip, "@@:@@^{CGRect={CGPoint=dd}{CGSize=dd}}@q{CGPoint=dd}"
METHOD "webView:decidePolicyForNavigationAction:decisionHandler:", c_policy, "v@:@@@?"
METHOD "webView:didFinishNavigation:", c_loaded, "v@:@@"
METHOD "webViewWebContentProcessDidTerminate:", c_died, "v@:@"
    .quad 0
v_gridmethods:
METHOD "copy:", g_copy, "v@:@"
    .quad 0
v_webmethods:
METHOD "willOpenMenu:withEvent:", w_menu, "v@:@@"
    .quad 0
.text

WFN vclass                               // (x0 superclass, x1 name, x2 methods) -> x0 class
    mov   x20, x2
    mov   x2, #0
    bl    _objc_allocateClassPair
    mov   x19, x0
1:  ldr   x0, [x20]
    cbz   x0, 2f
    bl    _sel_registerName
    mov   x1, x0
    ldp   x2, x3, [x20, #8]
    mov   x0, x19
    bl    _class_addMethod
    add   x20, x20, #24
    b     1b
2:  mov   x0, x19
    bl    _objc_registerClassPair
    mov   x0, x19
    RETN

// ready(): once: arenas, controller, classes. WebKit stays out until a page is shown.
WFN ready
    ldr   x0, [x27, #W_CTL]
    cbnz  x0, 9f
    mov   x19, x27
    LA    x20, v_reserve
    mov   w21, #W_ARENAS
1:  mov   x0, x19
    ldr   x1, [x20], #8
    bl    _ar_init
    add   x19, x19, #A_SIZE
    subs  w21, w21, #1
    b.ne  1b
    cls   x0, NSObject
    cstr  x1, "MeditReader"
    LA    x2, v_methods
    bl    vclass
    bl    _objc_opt_new
    str   x0, [x27, #W_CTL]
    cls   x0, NSTableView
    cstr  x1, "MeditGrid"
    LA    x2, v_gridmethods
    bl    vclass
    str   x0, [x27, #W_GRIDCLASS]
    ldr   x0, [x28, #G_SCROLL]
    mov   w2, #1
    msg   "setPostsFrameChangedNotifications:"
    cls   x0, NSNotificationCenter
    msg   "defaultCenter"
    ldr   x2, [x27, #W_CTL]
    selr  x3, "readerResized:"
    ext   x4, _NSViewFrameDidChangeNotification
    ldr   x5, [x28, #G_SCROLL]
    msg   "addObserver:selector:name:object:"
9:  RETN
    .const
    .p2align 3
.set MB, 1<<20
// FORMATS.md: per text byte scratch 64, out 160, toc 160 bytes, plus 1 MB. Scan sees up to MAX_RESULT bytes. Address space only.
// W_OUT also takes rows for the clipboard: a row is at most its text and one LF.
v_reserve: .quad 160*MAX_TIDY + 2*MB, 64*MAX_RESULT + 2*MB, 160*MAX_RESULT + 2*MB, MAX_RESULT + MB, 4*MAX_GRID + MB, MAX_GRID + MB, 2*MAX_GRID + MB
.text

WFN c_resized                            // the text view moved: the find bar of the app, or the window
    ldr   x19, [x27, #W_BOX]
    cbz   x19, 9f
    ldr   x0, [x28, #G_SCROLL]
    msg   "frame"
    mov   x0, x19
    msg   "setFrame:"
9:  RETN

// ================================================================ show and hide

view_has:
    cmp   w0, #FT_JSON
    ccmp  w0, #FT_CSV, #2, hs
    cset  w0, ls
    ret

view_error:
    LA    x0, _view_G
    add   x0, x0, #W_ERR
    ret

// fail(x0 format, x1 x2 x3 arguments) -> w0 0
WFN fail, 32
    stp   x1, x2, [sp]
    str   x3, [sp, #16]
    mov   x2, x0
    add   x0, x27, #W_ERR
    mov   x1, #160
    bl    _snprintf
    mov   w0, #0
    RETN
toolong:                                 // (x1 limit in MB)
    FRAME 0
    cstr  x0, "The text is longer than %d MB, too long for this view."
    mov   x2, #0
    mov   x3, #0
    bl    fail
    UNFRAME
say:                                     // (x0 text) fail without arguments
    FRAME 0
    mov   x1, #0
    mov   x2, #0
    mov   x3, #0
    bl    fail
    UNFRAME

// view_show() -> w0 1, or 0 and view_error tells why
WFN view_show
    bl    _objc_autoreleasePoolPush
    mov   x19, x0
    bl    ready
    LA    x9, _view_want
    ldr   w10, [x28, #G_KIND]
    ldrb  w21, [x9, x10]
10: bl    drop
    strb  wzr, [x27, #W_ERR]
    mov   x0, #0
    LA    x1, c_back
    mov   x2, #18
    rect  0, 0, 679, 612
    bl    vbox
    str   x0, [x27, #W_BOX]
    ldr   x0, [x28, #G_SCROLL]           // its true size, before there is a text that would wrap twice
    msg   "frame"
    ldr   x0, [x27, #W_BOX]
    msg   "setFrame:"
    cbz   w21, 11f
    bl    tree
    tbz   w0, #31, 3f
    mov   w21, #0                        // no tree of this one: the other view, or its reason
    b     10b
11: ldr   w9, [x28, #G_KIND]
    cmp   w9, #FT_CSV
    b.ne  1f
    bl    grid
    b     3f
1:  cmp   w9, #FT_HTML
    b.ne  2f
    bl    page
    b     3f
2:  bl    tidy
3:  mov   w20, w0
    cbnz  w0, 4f
    bl    drop
    bl    uncover
    b     9f
4:  bl    arrange
    ldr   x0, [x28, #G_SCROLL]
    msg   "superview"
    ldr   x2, [x27, #W_BOX]
    mov   x3, #1                         // above
    ldr   x4, [x28, #G_SCROLL]
    msg   "addSubview:positioned:relativeTo:"
    ldr   x0, [x28, #G_SCROLL]           // else its cursor and its accessibility text show through
    mov   w2, #1
    msg   "setHidden:"
    ldr   x0, [x28, #G_WIN]
    ldr   x2, [x27, #W_MAIN]
    msg   "makeFirstResponder:"
9:  mov   x0, x19
    bl    _objc_autoreleasePoolPop
    mov   w0, w20
    RETN

// view_hide()
WFN view_hide
    ldr   w9, [x27, #W_MODE]
    cbz   w9, 9f
    bl    _objc_autoreleasePoolPush
    mov   x19, x0
    bl    drop
    bl    uncover
    mov   x0, x19
    bl    _objc_autoreleasePoolPop
9:  RETN

WFN uncover
    ldr   x0, [x28, #G_SCROLL]
    msg   "isHidden"
    tbz   w0, #0, 9f
    ldr   x0, [x28, #G_SCROLL]
    mov   w2, #0
    msg   "setHidden:"
    ldr   x0, [x28, #G_WIN]
    ldr   x2, [x28, #G_TV]
    msg   "makeFirstResponder:"
9:  RETN

// drop(): take the views away and give the memory back. AppKit can keep a view a little longer, so cut its ways to us first.
WFN drop
    str   wzr, [x27, #W_MODE]
    ldr   x19, [x27, #W_BOX]
    cbz   x19, 9f
    ldr   x0, [x27, #W_FIELD]
    mov   x2, #0
    msg   "setDelegate:"
    ldr   x20, [x27, #W_MAIN]
    cbz   x20, 3f
    mov   x0, x20
    cls   x2, NSTextView
    msg   "isKindOfClass:"
    tbz   w0, #0, 1f
    cls   x0, NSNotificationCenter
    msg   "defaultCenter"
    mov   x21, x0
    ldr   x0, [x27, #W_BODY]
    msg   "contentView"
    mov   x4, x0
    mov   x0, x21
    ldr   x2, [x27, #W_CTL]
    ext   x3, _NSViewFrameDidChangeNotification
    msg   "removeObserver:name:object:"
    mov   x0, x20
    msg   "layoutManager"
    mov   x21, x0
    mov   x2, #0
    msg   "setDelegate:"
    mov   x0, x21                        // storage, layout, container and view hold each other in a ring: open it
    msg   "textStorage"
    mov   x2, x21
    msg   "removeLayoutManager:"
    b     3f
1:  mov   x0, x20
    cls   x2, NSTableView
    msg   "isKindOfClass:"
    tbz   w0, #0, 2f
    mov   x0, x20
    mov   x2, #0
    msg   "setDelegate:"
    mov   x0, x20
    mov   x2, #0
    msg   "setDataSource:"
    ldr   x0, [x27, #W_BODY]             // W_KEPT
    mov   x2, #0
    msg   "setDocumentView:"
    b     3f
2:  mov   x0, x20
    mov   x2, #0
    msg   "setNavigationDelegate:"
    mov   x0, x20
    msg   "stopLoading"
3:  mov   x0, x19
    msg   "removeFromSuperview"
    mov   x0, x19
    bl    _objc_release
    ldr   x0, [x27, #W_PAGE]
    bl    _objc_release
    str   xzr, [x27, #W_PAGE]
    add   x9, x27, #W_BOX                // W_BOX to W_NOTELINE
    stp   xzr, xzr, [x9]
    stp   xzr, xzr, [x9, #16]
    stp   xzr, xzr, [x9, #32]
    stp   xzr, xzr, [x9, #48]
    stp   xzr, xzr, [x27, #W_LEN]        // and W_UNITS
    stp   xzr, xzr, [x27, #W_NROWS]
    str   xzr, [x27, #W_FIRST]           // and W_LOADED
    mov   x19, x27                       // fresh zero pages over each arena
    mov   w21, #W_ARENAS
4:  ldr   x0, [x19]
    str   x0, [x19, #A_CUR]
    ldr   x1, [x19, #A_LIMIT]
    sub   x1, x1, x0
    mov   w2, #3
    mov   w3, #0x1052                    // private | fixed | noreserve | anon
    mov   w4, #-1
    mov   x5, #0
    bl    _mmap
    cmn   x0, #1
    b.ne  5f
    bl    _ar_oom
5:  add   x19, x19, #A_SIZE
    subs  w21, w21, #1
    b.ne  4b
9:  RETN

// ================================================================ tidy text

// where(x0 offset in G_TEXT) -> x0 line, x1 column in characters, both from 1
where:
    ldr   x9, [x28, #G_TEXT]
    add   x10, x9, x0
    mov   x0, #1
    mov   x1, #1
    ldr   w11, [x9]                      // a BOM takes no column
    and   w11, w11, #0xffffff
    mov   w12, #0xbbef
    movk  w12, #0xbf, lsl #16
    cmp   w11, w12
    b.ne  1f
    add   x9, x9, #3
1:  cmp   x9, x10
    b.hs  2f
    ldrb  w11, [x9], #1
    and   w12, w11, #0xc0
    cmp   w12, #0x80
    cinc  x1, x1, ne
    cmp   w11, #10
    cinc  x0, x0, eq
    csinc x1, x1, xzr, ne
    b     1b
2:  ret

WFN tidy, 32
    ldr   x20, [x28, #G_LEN]
    mov   x1, #(MAX_TIDY >> 20)
    mov   x9, #MAX_TIDY
    cmp   x20, x9
    b.hi  Ltilong
    ldr   w0, [x28, #G_KIND]
    ldr   x1, [x28, #G_TEXT]
    mov   x2, x20
    add   x3, x27, #W_OUT
    add   x4, x27, #W_SCR
    bl    _f_tidy
    cmn   x0, #1
    b.eq  2f
    cmn   x0, #2
    b.ne  1f
    cstr  x0, "There is no reader view for this kind of file."
    bl    say
    RETN
1:  ldr   w9, [x28, #G_KIND]
    cmp   w9, #FT_JSON
    b.ne  11f
    ldr   x9, [x28, #G_TEXT]
    ldrh  w9, [x9, x0]
    mov   w10, #0x2f2f                   // two slashes, or slash and star
    mov   w11, #0x2a2f
    cmp   w9, w10
    ccmp  w9, w11, #4, ne
    b.ne  11f
    cstr  x0, "JSON with comments has no tidy view."
    bl    say
    RETN
11: bl    where
    mov   x2, x0
    mov   x3, x1
    ldr   w9, [x28, #G_KIND]
    cstr  x1, "JSON"
    cstr  x10, "XML"
    cmp   w9, #FT_JSON
    csel  x1, x1, x10, eq
    cstr  x0, "This %s is not well formed: line %ld, column %ld."
    bl    fail
    RETN
2:  add   x9, x27, #W_OUT
    ROOM  x9, #64, x10, x11
    movi  v0.2d, #0
    stp   q0, q0, [x10]
    stp   q0, q0, [x10, #32]
    ldr   x19, [x27, #W_OUT]
    sub   x20, x10, x19
    mov   x9, #MAX_RESULT
    cmp   x20, x9
    b.ls  21f
    mov   x1, #(MAX_RESULT >> 20)
    mov   x2, #0
    mov   x3, #0
    cstr  x0, "The tidy text would be longer than %d MB."
    bl    fail
    RETN
21:
    ldr   x9, [x27, #W_SCR]
    str   x9, [x27, #W_SCR + A_CUR]
    ldr   w0, [x28, #G_KIND]
    mov   x1, x19
    mov   x2, x20
    ldr   x3, [x27, #W_CLS]
    add   x4, x27, #W_TOC
    add   x5, x27, #W_SCR
    bl    _f_scan
    mov   x0, x19
    mov   x1, x20
    bl    shorten
    cmp   x0, x20
    mov   x20, x0
    b.eq  3f
    ns    x0, "Very long lines are shortened here. The source view shows them whole."
    bl    note
3:  mov   x0, x19
    mov   x1, x20
    ldr   x2, [x27, #W_CLS]
    bl    units
    mov   x21, x0
    mov   x0, x19
    mov   x1, x20
    mov   w2, #0
    bl    bigstr
    cbnz  x0, 4f
    cstr  x0, "The tidy text could not be shown."
    bl    say
    RETN
4:  mov   x22, x0
    bl    _CFStringGetLength
    cmp   x0, x21                        // offsets must agree, else rather no colours
    csel  x21, x21, xzr, eq
    str   x21, [x27, #W_UNITS]
    // attributes of all the text: font, colour, line spacing. The classes come at draw time, see c_attr.
    mov   w0, #X_NONE
    bl    attr
    mov   x23, x0
    ext   x2, _NSFontAttributeName
    msg   "objectForKey:"
    msg   "maximumAdvancement"
    str   d0, [x27, #W_CW]
    mov   x0, x23
    ext   x2, _NSParagraphStyleAttributeName
    msg   "objectForKey:"
    mov   x25, x0
    // storage -> layout manager -> container -> text view, which owns the storage in the end. The storage comes last: a
    // setter of a view that has its text already can lay out all of it.
    cls   x0, NSTextStorage
    bl    _objc_alloc
    mov   x2, x22
    mov   x3, x23
    msg   "initWithString:attributes:"
    mov   x24, x0
    mov   x1, x25
    bl    hang
    mov   x0, x22
    bl    _objc_release
    cls   x0, NSLayoutManager
    bl    _objc_opt_new
    mov   x25, x0
    mov   w2, #1
    msg   "setAllowsNonContiguousLayout:"
    mov   x0, x25
    ldr   x2, [x27, #W_CTL]
    msg   "setDelegate:"
    cls   x0, NSTextContainer
    bl    _objc_alloc
    dbl   d0, 643.0
    dbl   d1, 10000000.0
    msg   "initWithSize:"
    mov   x26, x0
    mov   w2, #1
    msg   "setWidthTracksTextView:"
    mov   x0, x25
    mov   x2, x26
    msg   "addTextContainer:"
    mov   x0, x26
    bl    _objc_release
    cls   x0, NSTextView
    bl    _objc_alloc
    rect  0, 0, 679, 612
    mov   x2, x26
    msg   "initWithFrame:textContainer:"
    mov   x21, x0
    mov   w2, #0
    msg   "setEditable:"
    mov   x0, x21
    mov   w2, #0                         // plain text on the clipboard
    msg   "setRichText:"
    mov   x0, x21
    mov   w2, #1
    msg   "setUsesFindBar:"
    mov   x0, x21
    mov   w2, #1
    msg   "setIncrementalSearchingEnabled:"
    mov   x0, x21
    mov   w2, #1
    msg   "setVerticallyResizable:"
    mov   x0, x21
    mov   w2, #0
    msg   "setHorizontallyResizable:"
    mov   x0, x21
    mov   x2, #2
    msg   "setAutoresizingMask:"
    mov   x0, x21
    fmov  d0, xzr
    fmov  d1, xzr
    msg   "setMinSize:"
    mov   x0, x21
    dbl   d0, 1000000000000.0
    fmov  d1, d0
    msg   "setMaxSize:"
    LA    x0, c_back
    bl    color
    mov   x2, x0
    mov   x0, x21
    msg   "setBackgroundColor:"
    mov   x0, x21
    ns    x2, "Tidy text"
    msg   "setAccessibilityLabel:"
    mov   x0, x21
    bl    inscroll
    bl    arrange
    bl    c_clip
    cls   x0, NSNotificationCenter
    msg   "defaultCenter"
    mov   x26, x0
    ldr   x0, [x27, #W_BODY]
    msg   "contentView"
    mov   x5, x0
    mov   x0, x26
    ldr   x2, [x27, #W_CTL]
    selr  x3, "readerClip:"
    ext   x4, _NSViewFrameDidChangeNotification
    msg   "addObserver:selector:name:object:"
    mov   x0, x24
    mov   x2, x25
    msg   "addLayoutManager:"
    mov   x0, x25
    bl    _objc_release
    mov   x0, x24
    bl    _objc_release
    mov   w9, #M_TEXT
    str   w9, [x27, #W_MODE]
    mov   w0, #1
    RETN
Ltilong:
    bl    toolong
    RETN

// readerClip: the text column stands where that of the source view does, see fit in app.s
WFN c_clip
    ldr   x0, [x27, #W_BODY]
    cbz   x0, 9f
    msg   "contentView"
    msg   "bounds"
    dbl   d0, 760.0
    fsub  d2, d2, d0
    fmov  d0, #0.5
    fmul  d2, d2, d0
    dbl   d0, 34.0
    fmaxnm d0, d2, d0
    frintm d0, d0
    fmov  x19, d0
    ldr   x0, [x27, #W_MAIN]
    msg   "textContainerInset"
    fmov  d2, x19
    fcmp  d0, d2
    b.eq  9f
    fmov  d0, d2
    dbl   d1, 26.0
    ldr   x0, [x27, #W_MAIN]
    msg   "setTextContainerInset:"
9:  RETN

// inscroll(x0 +1 view): scroll view around it, into the container; sets W_BODY and W_MAIN
WFN inscroll
    mov   x19, x0
    str   x0, [x27, #W_MAIN]
    ldr   w22, [x28, #G_KIND]
    ldr   x20, [x27, #W_KEPT]
    cmp   w22, #FT_CSV
    ccmp  x20, #0, #4, eq
    b.ne  1f
    cls   x0, NSScrollView
    bl    _objc_alloc
    rect  0, 0, 679, 612
    msg   "initWithFrame:"
    mov   x20, x0
    mov   w2, #1
    msg   "setHasVerticalScroller:"
    mov   x0, x20
    cmp   w22, #FT_CSV
    cset  w2, eq
    msg   "setHasHorizontalScroller:"
    mov   x0, x20
    mov   w2, #1
    msg   "setAutohidesScrollers:"
    mov   x0, x20
    mov   x2, #18
    msg   "setAutoresizingMask:"
    LA    x0, c_back
    bl    color
    mov   x2, x0
    mov   x0, x20
    msg   "setBackgroundColor:"
    cmp   w22, #FT_CSV
    b.ne  1f
    str   x20, [x27, #W_KEPT]
1:  cmp   w22, #FT_CSV                   // the kept one gets a reference like that of a new one
    b.ne  2f
    ldr   x0, [x27, #W_KEPT]
    bl    _objc_retain
    mov   x20, x0
2:  str   x20, [x27, #W_BODY]
    mov   x0, x20
    mov   x2, x19
    msg   "setDocumentView:"
    mov   x0, x19
    bl    _objc_release
    ldr   x0, [x27, #W_BOX]
    msg   "contentView"
    mov   x2, x20
    msg   "addSubview:"
    mov   x0, x20
    bl    _objc_release
    RETN

// shorten(x0 text, x1 len) -> x0 new length. Lines over MAX_LINE keep their start and end; W_CLS moves along.
.set KEEP, 2000
.set KEEPEND, 60
WFN shorten, 112
    mov   x19, x0                        // read
    add   x20, x0, x1
    mov   x21, x0                        // write
    mov   x26, x0
    ldr   x22, [x27, #W_CLS]
    sub   x22, x22, x0                   // class of byte p = [x22 + p]
1:  cmp   x19, x20
    b.hs  9f
    mov   x0, x19
    mov   w1, #10
    sub   x2, x20, x19
    bl    _memchr
    add   x9, x0, #1
    cmp   x0, #0
    csel  x23, x9, x20, ne               // end of the line
    sub   x24, x23, x19
    mov   w9, #MAX_LINE & 0xffff
    movk  w9, #MAX_LINE >> 16, lsl #16
    cmp   x24, x9
    b.hi  3f
    cmp   x19, x21
    b.eq  2f
    mov   x0, x21
    mov   x1, x19
    mov   x2, x24
    bl    _memmove
    add   x0, x22, x21
    add   x1, x22, x19
    mov   x2, x24
    bl    _memmove
2:  add   x21, x21, x24
    mov   x19, x23
    b     1b
3:  add   x25, x19, #KEEP                // cut at characters
4:  ldrb  w9, [x25]
    and   w9, w9, #0xc0
    cmp   w9, #0x80
    b.ne  5f
    sub   x25, x25, #1
    b     4b
5:  sub   x24, x25, x19
    mov   x0, x21
    mov   x1, x19
    mov   x2, x24
    bl    _memmove
    add   x0, x22, x21
    add   x1, x22, x19
    mov   x2, x24
    bl    _memmove
    add   x21, x21, x24
    sub   x24, x23, #KEEPEND
6:  ldrb  w9, [x24]
    and   w9, w9, #0xc0
    cmp   w9, #0x80
    b.ne  7f
    add   x24, x24, #1
    b     6b
7:  sub   x9, x24, x25
    str   x9, [sp]
    add   x0, sp, #16
    mov   x1, #96
    cstr  x2, " \342\200\246 %ld more bytes \342\200\246 "
    bl    _snprintf
    mov   w25, w0
    mov   x0, x21
    add   x1, sp, #16
    mov   x2, x25
    bl    _memcpy
    add   x0, x22, x21
    mov   w1, #X_COMMENT
    mov   x2, x25
    bl    _memset
    add   x21, x21, x25
    sub   x25, x23, x24
    mov   x0, x21
    mov   x1, x24
    mov   x2, x25
    bl    _memmove
    add   x0, x22, x21
    add   x1, x22, x24
    mov   x2, x25
    bl    _memmove
    add   x21, x21, x25
    mov   x19, x23
    b     1b
9:  sub   x0, x21, x26
    RETN

// layoutManager:shouldUseTemporaryAttributes:... Asked while a line is drawn: colours cost nothing until they are seen.
WFN c_attr
    mov   x20, x3
    mov   x21, x5
    mov   x22, x6
    ldr   x9, [x27, #W_UNITS]
    cmp   x21, x9
    b.hs  8f
    ldr   x10, [x27, #W_CLS]
    ldrb  w19, [x10, x21]
    and   w19, w19, #15
    cbz   x22, 3f
    ldp   x11, x12, [x22]
    add   x12, x11, x12
    cmp   x12, x9
    csel  x12, x12, x9, ls
    mov   x13, x21
1:  add   x13, x13, #1
    cmp   x13, x12
    b.hs  2f
    ldrb  w14, [x10, x13]
    and   w14, w14, #15
    cmp   w14, w19
    b.eq  1b
2:  sub   x13, x13, x21
    stp   x21, x13, [x22]
3:  cbz   w19, 8f
    cmp   w19, #X_COUNT
    b.hs  8f
    mov   w0, w19
    bl    attr
    RETN
8:  mov   x0, x20
    RETN

// hang(x0 storage without a layout manager, x1 its paragraph style): the rest of a wrapped line stands 2 characters deeper than
// its start. (A text container that does this at layout time costs the fast path: AppKit then lays out all of the text.)
// Only lines that may wrap, and only so many: the work must not grow with the text.
.set HANG_LINE, 60                       // units
.set HANG_MOST, 20000                    // lines
.set HANG_DEEP, 100                      // indent
WFN hang, 816
    mov   x19, x0
    mov   x20, x1
    mov   x0, sp                         // a style for each indent, made on first use
    mov   x1, #816
    bl    _bzero
    ldr   x22, [x27, #W_CLS]
    ldr   x23, [x27, #W_UNITS]
    mov   x9, #1<<24
    cmp   x23, x9
    csel  x23, x23, x9, lo
    mov   w24, #HANG_MOST
    mov   x25, #0                        // start of a line
1:  cmp   x25, x23
    b.hs  9f
    mov   x26, x25                       // its end
2:  add   x26, x26, #1
    cmp   x26, x23
    b.hs  3f
    ldrsb w9, [x22, x26]
    tbz   w9, #31, 2b
3:  sub   x9, x26, x25
    cmp   x9, #HANG_LINE
    b.lo  7f
    mov   x21, #0                        // its indent
4:  add   x9, x25, x21
    ldrb  w9, [x22, x9]
    tbz   w9, #6, 5f
    add   x21, x21, #1
    cmp   x21, #HANG_DEEP
    b.lo  4b
5:  ldr   x3, [sp, x21, lsl #3]
    cbnz  x3, 6f
    mov   x0, x20
    msg   "mutableCopy"
    bl    _objc_autorelease
    str   x0, [sp, x21, lsl #3]
    add   x9, x21, #2
    ucvtf d0, x9
    ldr   d1, [x27, #W_CW]
    fmul  d0, d0, d1
    msg   "setHeadIndent:"
    ldr   x3, [sp, x21, lsl #3]
6:  mov   x0, x19
    ext   x2, _NSParagraphStyleAttributeName
    mov   x4, x25
    sub   x5, x26, x25
    msg   "addAttribute:value:range:"
    subs  w24, w24, #1
    b.eq  9f
7:  mov   x25, x26
    b     1b
9:  RETN

// ================================================================ the grid

// survey(): how wide are the columns, which hold numbers. Looks at the heading and 200 rows.
WFN survey
    LA    x0, view_stat
    mov   x1, #16*MAX_COLS
    bl    _bzero
    mov   x19, #0
1:  ldr   x9, [x27, #W_NROWS]
    mov   x10, #201
    cmp   x9, x10
    csel  x9, x9, x10, lo
    cmp   x19, x9
    b.hs  9f
    mov   x0, x19
    bl    rowspan
    mov   x20, x0                        // field
    mov   x21, x1                        // end of the row
    LA    x22, view_stat
    mov   w23, #MAX_COLS
    cmp   x20, x21
    b.hs  5f
2:  mov   x0, x20
    mov   x1, x21
    ldr   w2, [x27, #W_SEP]
    bl    fnext
    mov   x24, x0
    cmp   x20, x24
    b.eq  4f
    mov   x0, x20
    mov   x1, x24
    bl    chars
    ldr   w9, [x22]
    cmp   w0, w9
    csel  w9, w0, w9, hi
    str   w9, [x22]
    cbz   x19, 4f                        // the heading says nothing about numbers
    mov   x0, x20
    sub   x1, x24, x20
    bl    isnum
    ldp   w9, w10, [x22, #4]
    add   w9, w9, w0
    add   w10, w10, #1
    stp   w9, w10, [x22, #4]
4:  cmp   x24, x21
    b.hs  5f
    add   x20, x24, #1
    add   x22, x22, #16
    subs  w23, w23, #1
    b.ne  2b
5:  add   x19, x19, #1
    b     1b
9:  RETN

// cell(x0 row in the file, x1 column) -> x0 bytes, x1 length, 0 if the row is shorter
WFN cell
    ldr   x9, [x27, #W_NROWS]
    cmp   x0, x9
    b.hs  1f
    ldr   x9, [x27, #W_CELL]
    str   x9, [x27, #W_CELL + A_CUR]
    ldr   x9, [x27, #W_ROWS]
    ldr   w2, [x9, x0, lsl #2]
    mov   x3, x1
    ldr   x0, [x27, #W_TEXT]
    ldr   x1, [x27, #W_LEN]
    ldr   w4, [x27, #W_SEP]
    add   x5, x27, #W_CELL
    bl    _c_cell
    cmn   x1, #1
    b.ne  2f
1:  mov   x1, #0
2:  RETN

// addcolumn(x0 identifier, x1 title, d0 width, w2 1 = right, w3 1 = row numbers)
WFN addcolumn, 16
    mov   x19, x0
    mov   x20, x1
    str   d0, [sp]
    mov   w21, w2
    mov   w22, w3
    cls   x0, NSTableColumn
    bl    _objc_alloc
    mov   x2, x19
    msg   "initWithIdentifier:"
    mov   x23, x0
    fmov  d0, #30.0
    msg   "setMinWidth:"
    mov   x0, x23
    dbl   d0, 4000.0
    msg   "setMaxWidth:"
    mov   x0, x23
    ldr   d0, [sp]
    msg   "setWidth:"
    mov   x0, x23
    mov   x2, x20
    msg   "setTitle:"
    mov   x0, x23
    mov   w2, #0
    msg   "setEditable:"
    mov   x0, x23
    mov   x2, #2                         // by the user
    eor   w9, w22, #1
    lsl   x2, x9, #1
    msg   "setResizingMask:"
    mov   x0, x23
    msg   "headerCell"
    lsl   w2, w21, #1                    // NSTextAlignmentRight = 2, left = 0
    msg   "setAlignment:"
    mov   x0, x23
    msg   "dataCell"
    mov   x24, x0
    lsl   w2, w21, #1
    msg   "setAlignment:"
    mov   x0, x24
    mov   x2, #4                         // truncate the tail
    msg   "setLineBreakMode:"
    cls   x0, NSFont
    dbl   d0, 12.5
    dbl   d1, 11.0
    cmp   w22, #0
    fcsel d0, d0, d1, eq
    fmov  d1, xzr
    msg   "monospacedDigitSystemFontOfSize:weight:"
    mov   x2, x0
    mov   x0, x24
    msg   "setFont:"
    cls   x0, NSColor
    cbz   w22, 1f
    msg   "tertiaryLabelColor"
    b     2f
1:  msg   "controlTextColor"
2:  mov   x2, x0
    mov   x0, x24
    msg   "setTextColor:"
    ldr   x0, [x27, #W_MAIN]
    mov   x2, x23
    msg   "addTableColumn:"
    mov   x0, x23
    bl    _objc_release
    RETN

WFN grid, 32
    ldr   x20, [x28, #G_LEN]
    mov   x1, #(MAX_GRID >> 20)
    mov   x9, #MAX_GRID
    cmp   x20, x9
    b.ls  1f
    bl    toolong
    RETN
1:  add   x0, x27, #W_TEXT
    add   x1, x20, #64
    bl    _ar_alloc                      // fresh pages: the 64 bytes behind the text are zero
    ldr   x1, [x28, #G_TEXT]
    mov   x2, x20
    bl    _memcpy
    str   x20, [x27, #W_LEN]
    mov   x1, x20
    add   x2, x27, #W_ROWS
    bl    _c_index
    mov   w2, w2                         // a result. lint: ok dead-reg
    str   x2, [x27, #W_SEP]
    mov   x9, #MAX_COLS
    cmp   x1, x9
    csel  x21, x1, x9, ls
    stp   x0, x1, [x27, #W_NROWS]
    str   x21, [x27, #W_SHOWN]
    b.ls  2f
    str   x1, [sp]
    LA    x0, view_buf
    mov   x1, #200
    cstr  x2, "The first 500 of %ld columns. Copied rows hold all of them."
    bl    _snprintf
    LA    x0, view_buf
    bl    _strlen
    mov   x1, x0
    LA    x0, view_buf
    bl    vns
    bl    _objc_autorelease
    bl    note
2:  bl    survey
    ldr   x0, [x27, #W_GRIDCLASS]
    bl    _objc_alloc
    rect  0, 0, 679, 612
    msg   "initWithFrame:"
    str   x0, [x27, #W_MAIN]
    mov   x22, x0
    mov   x2, #4                         // plain
    msg   "setStyle:"
    mov   x0, x22
    fmov  d0, #17.0                      // cells draw at their top: the gap makes 22 and centres them
    msg   "setRowHeight:"
    mov   x0, x22
    fmov  d0, #10.0
    fmov  d1, #5.0
    msg   "setIntercellSpacing:"
    mov   x0, x22
    mov   w2, #1
    msg   "setUsesAlternatingRowBackgroundColors:"
    mov   x0, x22
    mov   w2, #1
    msg   "setAllowsMultipleSelection:"
    mov   x0, x22
    mov   w2, #0
    msg   "setAllowsColumnReordering:"
    mov   x0, x22
    mov   w2, #0
    msg   "setAllowsTypeSelect:"
    mov   x0, x22
    mov   x2, #0
    msg   "setColumnAutoresizingStyle:"
    mov   x0, x22
    mov   x2, #1                         // no focus ring
    msg   "setFocusRingType:"
    mov   x0, x22
    ns    x2, "Table"
    msg   "setAccessibilityLabel:"
    // row numbers: as wide as the last one
    ldr   x9, [x27, #W_NROWS]
    mov   x10, #10
    mov   x11, #4
3:  udiv  x9, x9, x10
    cbz   x9, 4f
    add   x11, x11, #1
    b     3b
4:  ucvtf d0, x11
    dbl   d1, 7.0
    fmul  d0, d0, d1
    ns    x0, "0"
    ns    x1, ""
    mov   w2, #1
    mov   w3, #1
    bl    addcolumn
    mov   x23, #0
    LA    x24, view_stat
5:  cmp   x23, x21
    b.hs  7f
    mov   x0, #0
    mov   x1, x23
    bl    cell
    mov   x2, #400
    mov   w3, #0
    bl    gstr
    mov   x25, x0
    cls   x0, NSNumber
    add   x2, x23, #1
    msg   "numberWithInteger:"
    msg   "stringValue"
    ldp   w9, w10, [x24]
    ldr   w11, [x24, #8]
    ucvtf d0, w9
    dbl   d1, 7.2
    fmul  d0, d0, d1
    fmov  d1, #14.0
    fadd  d0, d0, d1
    dbl   d1, 60.0
    fmaxnm d0, d0, d1
    dbl   d1, 400.0
    fminnm d0, d0, d1
    cmp   w11, w10, lsl #1               // more than half of the filled cells are numbers
    cset  w2, lo
    mov   w3, #0
    mov   x1, x25
    bl    addcolumn
    add   x23, x23, #1
    add   x24, x24, #16
    b     5b
7:  mov   x0, x22
    ldr   x2, [x27, #W_CTL]
    msg   "setDelegate:"
    mov   x0, x22
    ldr   x2, [x27, #W_CTL]
    msg   "setDataSource:"
    mov   x0, x22
    bl    inscroll
    bl    mkbar
    mov   w9, #M_GRID
    str   w9, [x27, #W_MODE]
    mov   w0, #1
    RETN

c_rows:                                  // numberOfRowsInTableView:
    LA    x9, _view_G
    ldr   x0, [x9, #W_NROWS]
    cmp   x0, #0
    csetm x9, ne
    add   x0, x0, x9                     // without the heading
    ret

WFN c_value                              // tableView:objectValueForTableColumn:row:
    mov   x19, x4
    mov   x0, x3
    msg   "identifier"
    msg   "integerValue"
    cbz   x0, 1f
    sub   x1, x0, #1
    add   x0, x19, #1
    bl    cell
    mov   x2, #400                       // more than the widest column shows
    mov   w3, #0
    bl    gstr
    RETN
1:  cls   x0, NSNumber
    add   x2, x19, #1
    msg   "numberWithInteger:"
    msg   "stringValue"
    RETN

WFN c_tip, 32                            // tableView:toolTipForCell:rect:tableColumn:row:mouseLocation: only where the cell cuts text off
    mov   x19, x3
    mov   x20, x4
    mov   x21, x6
    mov   x0, x5
    msg   "identifier"
    msg   "integerValue"
    cbz   x0, 8f
    sub   x1, x0, #1
    add   x0, x21, #1
    bl    cell
    stp   x0, x1, [sp]
    mov   w1, #10
    ldr   x2, [sp, #8]
    cbz   x2, 8f
    bl    _memchr
    mov   x22, x0
    ldp   x0, x1, [sp]
    mov   x2, #4000
    mov   w3, #1
    bl    gstr
    mov   x23, x0
    cbnz  x22, 7f
    mov   x0, x19
    mov   x2, x23
    msg   "setStringValue:"
    mov   x0, x19
    msg   "cellSize"
    ldr   d1, [x20, #16]
    fcmp  d0, d1
    b.le  8f
7:  mov   x0, x23
    RETN
8:  mov   x0, #0
    RETN

// g_copy: Cmd+C: the selected rows, TAB between cells; TAB and LF in a cell become blanks. All rows: the titles come first
WFN g_copy
    bl    _objc_autoreleasePoolPush
    mov   x26, x0
    ldr   x0, [x27, #W_MAIN]
    cbz   x0, 9f
    msg   "selectedRowIndexes"
    mov   x19, x0
    msg   "firstIndex"
    mov   x20, x0
    mov   x9, #0x7fffffffffffffff
    cmp   x20, x9
    b.eq  9f
    ldr   x9, [x27, #W_OUT]
    str   x9, [x27, #W_OUT + A_CUR]
    mov   x0, x19
    msg   "count"
    ldr   x9, [x27, #W_NROWS]
    sub   x9, x9, #1
    cmp   x0, x9
    ccmp  x0, #1, #4, eq
    csinv x20, x20, xzr, eq
1:  add   x0, x20, #1
    ldr   x9, [x27, #W_NROWS]
    cmp   x0, x9
    b.hs  9f
    bl    rowspan
    mov   x21, x0
    mov   x22, x1
    cmp   x21, x22
    b.hs  6f
2:  mov   x0, x21
    mov   x1, x22
    ldr   w2, [x27, #W_SEP]
    bl    fnext
    mov   x23, x0
    cmp   x21, x23
    b.eq  5f
    ldr   x9, [x27, #W_CELL]
    str   x9, [x27, #W_CELL + A_CUR]
    ldr   x0, [x27, #W_TEXT]
    ldr   x1, [x27, #W_LEN]
    sub   x2, x21, x0
    mov   x3, #0
    ldr   w4, [x27, #W_SEP]
    add   x5, x27, #W_CELL
    bl    _c_cell
    cmn   x1, #1
    b.eq  5f
    add   x9, x27, #W_OUT
    ROOM  x9, x1, x10, x11
    add   x11, x10, x1
    str   x11, [x9, #A_CUR]
3:  cbz   x1, 5f
    ldrb  w12, [x0], #1
    cmp   w12, #9
    ccmp  w12, #10, #4, ne
    mov   w13, #32
    csel  w12, w13, w12, eq
    strb  w12, [x10], #1
    sub   x1, x1, #1
    b     3b
5:  cmp   x23, x22
    b.hs  6f
    mov   w12, #9
    bl    putbyte
    add   x21, x23, #1
    b     2b
6:  mov   x0, x19
    add   x2, x20, #1
    msg   "indexGreaterThanOrEqualToIndex:"
    mov   x20, x0
    mov   x9, #0x7fffffffffffffff
    cmp   x20, x9
    b.eq  7f
    mov   w12, #10
    bl    putbyte
    b     1b
7:  ldp   x0, x1, [x27, #W_OUT]
    sub   x1, x1, x0
    bl    vns
    cbz   x0, 9f
    bl    _objc_autorelease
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
    mov   x0, x22
    mov   x2, x21
    ext   x3, _NSPasteboardTypeTabularText
    msg   "setString:forType:"
9:  mov   x0, x26
    bl    _objc_autoreleasePoolPop
    RETN
putbyte:                                 // (w12; x27) one byte to W_OUT
    FRAME 0
    add   x9, x27, #W_OUT
    ROOM  x9, #1, x10, x11
    strb  w12, [x10], #1
    str   x10, [x9, #A_CUR]
    UNFRAME

// ================================================================ find

view_find:                               // Cmd+F
    b     findshow
WFN findshow
    ldr   w9, [x27, #W_MODE]
    cbz   w9, 9f
    cmp   w9, #M_TEXT
    b.ne  1f
    mov   x0, #1                         // NSTextFinderActionShowFindInterface
    bl    finder
    RETN
1:  ldr   x0, [x27, #W_BAR]
    mov   w2, #0
    msg   "setHidden:"
    bl    arrange
    ldr   x0, [x28, #G_WIN]
    ldr   x2, [x27, #W_FIELD]
    msg   "makeFirstResponder:"
    ldr   x0, [x27, #W_FIELD]
    mov   x2, #0
    msg   "selectText:"
9:  RETN

WFN finder                               // (x0 NSTextFinderAction): the text view reads it from the sender's tag
    mov   x19, x0
    cls   x0, NSMenuItem
    bl    _objc_opt_new
    bl    _objc_autorelease
    mov   x20, x0
    mov   x2, x19
    msg   "setTag:"
    ldr   x0, [x27, #W_MAIN]
    mov   x2, x20
    msg   "performTextFinderAction:"
    RETN

view_next:
    sxtw  x0, w0
    b     findgo

// findgo(x0 1 next, -1 previous, 0 typed)
WFN findgo
    mov   x19, x0
    ldr   w9, [x27, #W_MODE]
    cbz   w9, 9f
    cmp   w9, #M_TEXT
    b.ne  1f
    cmp   x19, #0
    mov   x0, #2                         // next match, 3 previous match
    cinc  x0, x0, lt
    bl    finder
    RETN
1:  ldr   x0, [x27, #W_FIELD]
    msg   "stringValue"
    mov   x20, x0
    msg   "length"
    cbnz  x0, 2f
    ns    x0, ""
    bl    count
    cbz   x19, 9f                        // Cmd+G without a text: ask for one
    bl    findshow
    RETN
2:  ldr   w9, [x27, #W_MODE]
    cmp   w9, #M_TREE
    b.ne  21f
    mov   x0, x20
    mov   x1, x19
    bl    tree_find
    RETN
21: cmp   w9, #M_GRID
    b.ne  3f
    mov   x0, x20
    mov   x1, x19
    bl    findrow
    RETN
3:  cls   x0, WKFindConfiguration
    bl    _objc_opt_new
    bl    _objc_autorelease
    mov   x21, x0
    lsr   x2, x19, #63
    msg   "setBackwards:"
    ldr   x0, [x27, #W_MAIN]
    mov   x2, x20
    mov   x3, x21
    LA    x4, b_found
    msg   "findString:withConfiguration:completionHandler:"
9:  RETN

WFN count                                // (x0 NSString) beside the find field
    mov   x2, x0
    ldr   x0, [x27, #W_COUNT]
    msg   "setStringValue:"
    RETN

.macro BLOCK name, code                  // a global block without captures
    .section __DATA,__const
    .p2align 3
\name: .quad __NSConcreteGlobalBlock
    .long 0x10000000, 0
    .quad \code, blockdesc0
    .text
.endm
    .section __DATA,__const
    .p2align 3
blockdesc0: .quad 0, 32
BLOCK b_found, k_found
BLOCK b_rules, k_rules
BLOCK b_snap, k_snap
BLOCK b_jump, k_jump

WFN k_found                              // (block, WKFindResult)
    mov   x0, x1
    msg   "matchFound"
    ns    x9, ""
    ns    x10, "Not found"
    tst   w0, #1
    csel  x0, x9, x10, ne
    bl    count
    RETN

// findrow(x0 NSString, x1 direction): select the next row that holds the text, around the end. A-Z = a-z.
WFN findrow, 32
    mov   x19, x1
    LA    x20, view_needle
    msg   "UTF8String"
    cbnz  x0, 1f
    cstr  x0, "\377"                     // half of a surrogate pair: in no text
1:  mov   x21, #0
1:  ldrb  w9, [x0, x21]
    cbz   w9, 2f
    sub   w10, w9, #'A'
    cmp   w10, #26
    add   w10, w9, #32
    csel  w9, w10, w9, lo
    strb  w9, [x20, x21]
    add   x21, x21, #1
    cmp   x21, #MAX_NEEDLE
    b.lo  1b
    b     Lfrno
2:  ldr   x9, [x27, #W_NROWS]
    cmp   x9, #2
    b.lo  Lfrno
    ldr   x0, [x27, #W_MAIN]
    msg   "selectedRow"
    ldr   x9, [x27, #W_ROWS]
    ldr   x22, [x27, #W_TEXT]
    ldr   x10, [x27, #W_LEN]
    add   x23, x22, x10                  // end of the text
    ldr   w10, [x9, #4]
    add   x24, x22, x10                  // first row
    ldr   x12, [x27, #W_NROWS]
    sub   x12, x12, #1
    cmp   x0, x12                        // table row -> its place in the index; next = the one after
    csel  x0, x0, xzr, lt
    cmp   x0, #0
    b.ge  3f
    mov   x25, x24                       // nothing selected: the whole table lies ahead, or behind
    b     4f
3:  cmp   x19, #0
    cinc  x0, x0, gt
    add   x9, x9, x0, lsl #2
    ldr   w10, [x9, #4]
    add   x25, x22, x10
4:  tbnz  x19, #63, 5f
    mov   x0, x25
    mov   x1, x23
    mov   x2, x20
    mov   x3, x21
    bl    seek
    cbnz  x0, Lfryes
    mov   x0, x24
    mov   x1, x23
    mov   x2, x20
    mov   x3, x21
    bl    seek
    cbnz  x0, Lfryes
    b     Lfrno
5:  mov   x0, x25
    bl    lastone
    cbnz  x0, Lfryes
    mov   x0, x23
    bl    lastone
    cbnz  x0, Lfryes
Lfrno:
    ns    x0, "Not found"
    bl    count
    RETN
Lfryes:
    mov   x23, x0
    sub   x0, x0, x22
    bl    rowof
    mov   x24, x0                        // row in the file, 1 or more
    bl    rowspan
    mov   x25, x1
    mov   x26, #1                        // its column in the table
6:  mov   x1, x25
    ldr   w2, [x27, #W_SEP]
    bl    fnext
    cmp   x0, x23
    b.hi  7f
    cmp   x0, x25
    b.hs  7f
    add   x0, x0, #1
    add   x26, x26, #1
    b     6b
7:  cls   x0, NSIndexSet
    sub   x2, x24, #1
    msg   "indexSetWithIndex:"
    mov   x2, x0
    mov   w3, #0
    ldr   x0, [x27, #W_MAIN]
    msg   "selectRowIndexes:byExtendingSelection:"
    ldr   x0, [x27, #W_MAIN]
    sub   x2, x24, #1
    msg   "scrollRowToVisible:"
    ldr   x9, [x27, #W_SHOWN]
    cmp   x26, x9
    b.hi  8f
    ldr   x0, [x27, #W_MAIN]
    mov   x2, x26
    msg   "scrollColumnToVisible:"
8:  sub   x9, x24, #1
    add   x9, x9, #1
    str   x9, [sp]
    LA    x0, view_buf
    mov   x1, #100
    cstr  x2, "Row %ld"
    bl    _snprintf
    LA    x0, view_buf
    bl    _strlen
    mov   x1, x0
    LA    x0, view_buf
    bl    vns
    bl    _objc_autorelease
    bl    count
    RETN

// lastone(x0 limit; of findrow: x20 needle, x21 length, x24 first row) -> x0 a hit in the last row before the limit that has one, or 0
WFN lastone
    mov   x19, x0
    mov   x23, #0
    ldr   x22, [x27, #W_TEXT]
1:  mov   x0, x24
    mov   x1, x19
    mov   x2, x20
    mov   x3, x21
    bl    seek
    cbz   x0, 9f
    mov   x23, x0
    sub   x0, x0, x22                    // go on in the next row
    bl    rowof
    ldr   x9, [x27, #W_ROWS]
    add   x9, x9, x0, lsl #2
    ldr   w10, [x9, #4]
    add   x24, x22, x10
    b     1b
9:  mov   x0, x23
    RETN

WFN c_next
    mov   x0, #1
    bl    findgo
    RETN
WFN c_prev
    mov   x0, #-1
    bl    findgo
    RETN
WFN c_typed                              // controlTextDidChange:
    mov   x0, #0
    bl    findgo
    RETN
WFN c_done
    ldr   x0, [x27, #W_BAR]
    cbz   x0, 9f
    mov   w2, #1
    msg   "setHidden:"
    bl    arrange
    ldr   x0, [x28, #G_WIN]
    ldr   x2, [x27, #W_MAIN]
    msg   "makeFirstResponder:"
9:  RETN
WFN c_key                                // control:textView:doCommandBySelector:
    mov   x19, x4
    selr  x9, "cancelOperation:"
    cmp   x19, x9
    b.ne  1f
    bl    c_done
    mov   w0, #1
    RETN
1:  selr  x9, "insertNewline:"
    cmp   x19, x9
    b.ne  3f
    ldr   x0, [x28, #G_APP]
    msg   "currentEvent"
    cbz   x0, 2f
    msg   "modifierFlags"
2:  tst   x0, #(1<<17)                   // Shift+Return goes back
    mov   x9, #1
    csinv x0, x9, xzr, eq
    bl    findgo
    mov   w0, #1
    RETN
3:  mov   w0, #0
    RETN

// ================================================================ the page

    .section __TEXT,__const
Lwall:                                   // stands before the text. The second line holds against a later "on".
    .ascii "<!DOCTYPE html><meta http-equiv=\"Content-Security-Policy\" content=\"default-src 'none'; style-src 'unsafe-inline'; img-src data:; font-src data:; media-src data:; form-action 'none'; base-uri 'none'\">"
    .ascii "<meta http-equiv=\"x-dns-prefetch-control\" content=\"off\">"
Lwallend:
rules:                                   // all but documents, which the delegate judges, and data: URLs
    .ascii "[{\"trigger\":{\"url-filter\":\".*\",\"resource-type\":[\"image\",\"style-sheet\",\"script\",\"font\",\"raw\",\"svg-document\",\"media\",\"popup\",\"ping\",\"fetch\",\"websocket\",\"other\"]},\"action\":{\"type\":\"block\"}},"
    .asciz "{\"trigger\":{\"url-filter\":\"^data:\"},\"action\":{\"type\":\"ignore-previous-rules\"}}]"
hints:                                   // length, then the text, lower case: things that the walls keep out
    .ascii "\007<script"
    .ascii "\005<link"
    .ascii "\007<iframe"
    .ascii "\007@import"
    .ascii "\007srcset="
    .ascii "\004src="
    .ascii "\004url("
    .byte 0
.text

// blocked(x0 text, x1 len) -> w0 1 if the page wants something that it does not get
WFN blocked
    mov   x19, x0
    add   x20, x0, x1
    LA    x21, hints
1:  ldrb  w22, [x21], #1
    cbz   w22, 8f
    mov   x23, x19
2:  mov   x0, x23
    mov   x1, x20
    mov   x2, x21
    mov   x3, x22
    bl    seek
    cbz   x0, 7f
    add   x23, x0, x22
    cmp   w22, #4                        // src= and url( may hold a data: URL
    b.ne  9f
    ldrb  w9, [x23]
    mov   w10, #39                       // or '
    cmp   w9, #'"'
    ccmp  w9, w10, #4, ne
    cinc  x9, x23, eq
    ldr   w10, [x9]
    orr   w10, w10, #0x20202020
    mov   w11, #0x6164                   // "data"
    movk  w11, #0x6174, lsl #16
    cmp   w10, w11
    b.eq  2b
9:  mov   w0, #1
    RETN
7:  add   x21, x21, x22
    b     1b
8:  mov   w0, #0
    RETN

WFN page, 16
    ldr   x20, [x28, #G_LEN]
    mov   x1, #(MAX_TIDY >> 20)
    mov   x9, #MAX_TIDY
    cmp   x20, x9
    b.ls  1f
    bl    toolong
    RETN
1:  ldr   x19, [x28, #G_TEXT]
    ldr   w9, [x19]
    and   w9, w9, #0xffffff
    mov   w10, #0xbbef
    movk  w10, #0xbf, lsl #16
    cmp   w9, w10
    b.ne  2f
    add   x19, x19, #3
    sub   x20, x20, #3
2:  add   x0, x27, #W_OUT
    LA    x1, Lwall
    mov   x2, #Lwallend - Lwall
    bl    _out_put
    add   x0, x27, #W_OUT
    mov   x1, x19
    mov   x2, x20
    bl    _out_put
    ldp   x0, x1, [x27, #W_OUT]
    sub   x1, x1, x0
    mov   w2, #1
    bl    bigstr
    str   x0, [x27, #W_PAGE]
    cbnz  x0, 3f
    cstr  x0, "The page could not be shown."
    bl    say
    RETN
3:  ldr   x0, [x27, #W_WEBCLASS]
    cbnz  x0, 4f
    cls   x0, WKWebView
    cstr  x1, "MeditPage"
    LA    x2, v_webmethods
    bl    vclass
    str   x0, [x27, #W_WEBCLASS]
4:  cls   x0, WKWebViewConfiguration
    bl    _objc_opt_new
    bl    _objc_autorelease
    mov   x21, x0
    cls   x0, WKWebsiteDataStore
    msg   "nonPersistentDataStore"
    mov   x2, x0
    mov   x0, x21
    msg   "setWebsiteDataStore:"
    mov   x0, x21
    msg   "defaultWebpagePreferences"
    mov   w2, #0
    msg   "setAllowsContentJavaScript:"
    mov   x0, x21
    msg   "preferences"
    mov   x22, x0
    mov   w2, #0
    msg   "setJavaScriptCanOpenWindowsAutomatically:"
    mov   x0, x22
    mov   w2, #0                         // no address goes to a safe-browsing service
    msg   "setFraudulentWebsiteWarningEnabled:"
    mov   x0, x21
    mov   w2, #0
    msg   "setAllowsAirPlayForMediaPlayback:"
    ldr   x0, [x27, #W_WEBCLASS]
    bl    _objc_alloc
    rect  0, 0, 679, 612
    mov   x2, x21
    msg   "initWithFrame:configuration:"
    mov   x23, x0
    str   x0, [x27, #W_MAIN]
    str   x0, [x27, #W_BODY]
    ldr   x2, [x27, #W_CTL]
    msg   "setNavigationDelegate:"
    bl    zoomed
    mov   x0, x23
    mov   w2, #0                         // a preview would load the address
    msg   "setAllowsLinkPreview:"
    mov   x0, x23
    mov   x2, #18
    msg   "setAutoresizingMask:"
    ldr   x0, [x27, #W_BOX]
    msg   "contentView"
    mov   x2, x23
    msg   "addSubview:"
    mov   x0, x23
    bl    _objc_release
    bl    mkbar
    mov   x0, x19
    mov   x1, x20
    bl    blocked
    cbz   w0, 5f
    ns    x0, "Scripts, remote content and linked files are not loaded in this view."
    bl    note
5:  mov   w9, #M_PAGE
    str   w9, [x27, #W_MODE]
    ldr   x0, [x27, #W_RULES]
    cbz   x0, 6f
    bl    load
    b     9f
6:  ldr   w9, [x27, #W_BUSY]
    cbnz  w9, 9f
    mov   w9, #1
    str   w9, [x27, #W_BUSY]
    bl    _NSTemporaryDirectory
    mov   x2, x0
    cls   x0, NSURL
    mov   w3, #1
    msg   "fileURLWithPath:isDirectory:"
    mov   x2, x0
    cls   x0, WKContentRuleListStore
    msg   "storeWithURL:"
    mov   x24, x0
    LA    x0, rules
    bl    _strlen
    mov   x1, x0
    LA    x0, rules
    bl    vns
    bl    _objc_autorelease
    mov   x3, x0
    mov   x0, x24
    ns    x2, "medit-reader"
    LA    x4, b_rules
    msg   "compileContentRuleListForIdentifier:encodedContentRuleList:completionHandler:"
9:  mov   w0, #1
    RETN

// load(): the rules first, then the text. Never without them.
WFN load
    ldr   x0, [x27, #W_MAIN]
    msg   "configuration"
    msg   "userContentController"
    ldr   x2, [x27, #W_RULES]
    msg   "addContentRuleList:"
    mov   w9, #1
    str   w9, [x27, #W_FIRST]
    ldr   x0, [x27, #W_MAIN]
    ldr   x2, [x27, #W_PAGE]
    mov   x3, #0
    msg   "loadHTMLString:baseURL:"
    ldr   x0, [x27, #W_PAGE]
    str   xzr, [x27, #W_PAGE]
    bl    _objc_release
    RETN

WFN k_rules                              // (block, WKContentRuleList, NSError)
    str   wzr, [x27, #W_BUSY]
    mov   x0, x1
    bl    _objc_retain
    str   x0, [x27, #W_RULES]
    ldr   w9, [x27, #W_MODE]
    cmp   w9, #M_PAGE
    b.ne  9f
    ldr   x9, [x27, #W_PAGE]
    cbz   x9, 9f
    cbz   x0, 1f
    bl    load
    RETN
1:  ns    x0, "The page is not shown: its network access could not be blocked."
    bl    note
    bl    arrange
9:  RETN

WFN c_policy                             // webView:decidePolicyForNavigationAction:decisionHandler:
    mov   x19, x3
    mov   x20, x4
    mov   w21, #0                        // cancel
    mov   x0, x19
    msg   "targetFrame"
    msg   "isMainFrame"                  // 0 for a new window too
    and   w22, w0, #1
    ldr   w9, [x27, #W_FIRST]
    and   w9, w9, w22
    cbz   w9, 1f
    str   wzr, [x27, #W_FIRST]
    mov   w21, #1
    b     9f
1:  mov   x0, x19
    msg   "navigationType"
    cbnz  x0, 9f                         // not a click on a link
    mov   x0, x19
    msg   "request"
    msg   "URL"
    mov   x23, x0
    msg   "scheme"
    cbz   x0, 9f
    msg   "lowercaseString"
    mov   x24, x0
    ns    x2, "about"
    msg   "isEqualToString:"
    tbz   w0, #0, 3f
    cbz   w22, 9f
    mov   x0, x23                        // about:blank#part is this page; NSURL writes %23
    msg   "absoluteString"
    mov   x25, x0
    ns    x2, "about:blank#"
    msg   "hasPrefix:"
    and   w21, w0, #1
    mov   x0, x25
    ns    x2, "about:blank%23"
    msg   "hasPrefix:"
    and   w0, w0, #1
    orr   w21, w21, w0
    b     9f
3:  mov   x0, x24
    ns    x2, "http"
    msg   "isEqualToString:"
    tbnz  w0, #0, 4f
    mov   x0, x24
    ns    x2, "https"
    msg   "isEqualToString:"
    tbnz  w0, #0, 4f
    mov   x0, x24
    ns    x2, "mailto"
    msg   "isEqualToString:"
    tbz   w0, #0, 9f
4:  ldr   w9, [x28, #G_TEST]
    cbz   w9, 5f
    mov   x0, x23
    bl    _objc_retain
    str   x0, [x27, #W_URL]
    b     9f
5:  cls   x0, NSWorkspace
    msg   "sharedWorkspace"
    mov   x2, x23
    msg   "openURL:"
9:  mov   x0, x20
    mov   w1, w21
    ldr   x9, [x20, #16]
    blr   x9
    RETN

// view_zoom(x0 1 bigger, -1 smaller, 0 as it is) -> w0 the new size of the page in tenths, -1 if there is no page or no other size
.set ZOOM_MIN, 5
.set ZOOM_MAX, 30
WFN view_zoom
    ldr   w9, [x27, #W_MODE]
    cmp   w9, #M_PAGE
    b.ne  8f
    mov   w10, #10
    ldr   w9, [x27, #W_ZOOM]
    cmp   w9, #0
    csel  w9, w10, w9, eq
    adds  w9, w9, w0
    cmp   x0, #0
    csel  w9, w10, w9, eq
    cmp   w9, #ZOOM_MIN
    b.lo  8f
    cmp   w9, #ZOOM_MAX
    b.hi  8f
    str   w9, [x27, #W_ZOOM]
    bl    zoomed
    ldr   w0, [x27, #W_ZOOM]
    RETN
8:  mov   w0, #-1
    RETN

// view_zoomed(x0 tenths): what the user chose the last time. Anything else counts as none.
WFN view_zoomed
    sub   x9, x0, #ZOOM_MIN
    cmp   x9, #ZOOM_MAX - ZOOM_MIN
    csel  w9, w0, wzr, ls
    str   w9, [x27, #W_ZOOM]
    RETN

WFN zoomed                               // the page gets its size
    ldr   w9, [x27, #W_ZOOM]
    cbz   w9, 9f
    ucvtf d0, w9
    fmov  d1, #10.0
    fdiv  d0, d0, d1
    ldr   x0, [x27, #W_MAIN]
    msg   "setPageZoom:"
9:  RETN

c_loaded:
    LA    x9, _view_G
    mov   w10, #1
    str   w10, [x9, #W_LOADED]
    ret

WFN c_died
    ns    x0, "The page stopped working. Switch the view off and on to see it again."
    bl    note
    bl    arrange
    RETN

// MeditPage willOpenMenu:withEvent: keep what only reads: copy, look up, translate. Not reload, download, open in a window.
WFN w_menu, 16
    mov   x19, x2
    cls   x9, WKWebView
    stp   x0, x9, [sp]                   // struct objc_super
    mov   x0, sp
    bl    _objc_msgSendSuper
    mov   x0, x19
    msg   "numberOfItems"
    mov   x20, x0
1:  subs  x20, x20, #1
    b.lt  9f
    mov   x0, x19
    mov   x2, x20
    msg   "itemAtIndex:"
    msg   "identifier"
    mov   x21, x0
    ns    x2, "Copy"
    msg   "containsString:"
    tbnz  w0, #0, 1b
    mov   x0, x21
    ns    x2, "LookUp"
    msg   "containsString:"
    tbnz  w0, #0, 1b
    mov   x0, x21
    ns    x2, "Translate"
    msg   "containsString:"
    tbnz  w0, #0, 1b
    mov   x0, x19
    mov   x2, x20
    msg   "removeItemAtIndex:"
    b     1b
9:  RETN

// ================================================================ the outline

// view_jump(x0 entry of the outline, from 0) -> w0 1 if the view went there. The outline of the tidy text has the same entries
// as that of the source, in the same order.
WFN view_jump, 32
    ldr   x9, [x28, #G_NTOC]
    cmp   x0, x9
    b.hs  8f
    mov   x19, x0
    ldr   w10, [x27, #W_MODE]
    cmp   w10, #M_PAGE
    b.ne  1f
    bl    pagejump
    RETN
1:  cmp   w10, #M_TREE
    b.ne  11f
    bl    tree_jump
    RETN
11: cmp   w10, #M_TEXT
    b.ne  8f
    ldp   x10, x11, [x27, #W_TOC]
    mov   x12, #0
    mov   x13, #0                        // line of the outline for the entry
2:  cmp   x10, x11
    b.hs  4f
    cmp   x12, x19
    csel  x13, x10, x13, eq
    add   x12, x12, #1
3:  ldrb  w14, [x10], #1
    cmp   w14, #10
    b.ne  3b
    b     2b
4:  cmp   x12, x9
    b.ne  8f
    mov   w12, #3                        // level, from, to; then the line. The bytes may have moved in shorten, lines do not.
5:  ldrb  w14, [x13], #1
    cmp   w14, #9
    b.ne  5b
    subs  w12, w12, #1
    b.ne  5b
    mov   x15, #0
    mov   w12, #10
6:  ldrb  w14, [x13], #1
    sub   w14, w14, #'0'
    cmp   w14, #9
    b.hi  7f
    madd  x15, x15, x12, x14
    b     6b
7:  ldr   x9, [x27, #W_CLS]
    ldr   x10, [x27, #W_UNITS]
    mov   x20, #0                        // its first unit
1:  cmp   x20, x10
    b.hs  8f
    ldrb  w11, [x9, x20]
    add   x20, x20, #1
    sub   x15, x15, x11, lsr #7
    cbnz  x15, 1b
    sub   x20, x20, #1
2:  ldrb  w11, [x9, x20]                 // without the indent
    tbz   w11, #6, 3f
    add   x20, x20, #1
    cmp   x20, x10
    b.lo  2b
    b     8f
3:  mov   x21, #1                        // to the end of the line, 200 units at most
4:  add   x12, x20, x21
    cmp   x12, x10
    b.hs  5f
    ldrsb w11, [x9, x12]
    tbnz  w11, #31, 5f
    add   x21, x21, #1
    cmp   x21, #200
    b.lo  4b
    b     6f
5:  sub   x21, x21, #1                   // not the LF
6:  ldr   x23, [x27, #W_MAIN]
    mov   x0, x23
    mov   x2, x20
    mov   x3, x21
    msg   "setSelectedRange:"
    mov   x0, x23
    mov   x2, x20
    mov   x3, #0
    msg   "scrollRangeToVisible:"
    mov   w24, #6                        // heights are guesses until a place is laid out: again until it stands still
    mov   x22, #-1
7:  mov   x0, x23
    msg   "layoutManager"
    mov   x25, x0
    mov   x2, x20
    mov   x3, #1
    mov   x4, #0
    msg   "glyphRangeForCharacterRange:actualCharacterRange:"
    stp   x0, x1, [sp]
    mov   x0, x23
    msg   "textContainer"
    mov   x4, x0
    ldp   x2, x3, [sp]
    mov   x0, x25
    msg   "boundingRectForGlyphRange:inTextContainer:"
    str   d1, [sp]
    mov   x0, x23
    msg   "textContainerOrigin"
    ldr   d0, [sp]
    fadd  d1, d1, d0
    dbl   d0, 18.0                       // as app_jump
    fsub  d1, d1, d0
    fmov  d0, xzr
    fmaxnm d1, d1, d0
    fmov  x9, d1
    cmp   x9, x22
    b.eq  9f
    mov   x22, x9
    mov   x0, x23
    msg   "scrollPoint:"
    mov   x0, x23
    msg   "textContainer"
    mov   x26, x0
    mov   x0, x23
    msg   "visibleRect"
    mov   x0, x25
    mov   x2, x26
    msg   "ensureLayoutForBoundingRect:inTextContainer:"
    subs  w24, w24, #1
    b.ne  7b
9:
    mov   w0, #1
    RETN
8:  mov   w0, #0
    RETN

// The code runs in a world of its own: the page has no scripts, and nothing that it names or changes reaches this one. Named
// elements do hide methods of document in each world, hence the call through the prototype.
    .section __TEXT,__const
jumper: // n entry, c number of entries, t title as in the source
    .ascii "const B=/[ \\t\\n\\r\\f]+/g,C=s=>s.replace(B,' ').replace(/^ | $/g,''),"
    .ascii "A=Array.from(Document.prototype.querySelectorAll.call(document,'h1,h2,h3,h4,h5,h6'),e=>[e,C(e.textContent)]).filter(p=>p[1]),"
    .ascii "T=C(new DOMParser().parseFromString(t,'text/html').documentElement.textContent);"
    .ascii "let b=-1;A.forEach((p,i)=>{if(p[1]===T&&(b<0||Math.abs(i-n)<Math.abs(b-n)))b=i});"
    .ascii "if(b<0&&A.length===c)b=n;"
    .ascii "if(b<0)return 0;"
    .ascii "const e=A[b][0];if(!e.getClientRects().length)return 0;"
    .ascii "e.scrollIntoView({block:'start',behavior:'instant'});"
    .ascii "e.animate([{backgroundColor:'rgba(255,216,77,.5)'},{}],1200);"
    .asciz "return 1"
.text
WFN pagejump                             // (x0 entry) -> w0. Waits for the page, 2 s at most.
    mov   x19, x0
    ldr   x20, [x27, #W_MAIN]
    mov   w21, #100
1:  ldr   w9, [x27, #W_LOADED]
    cbnz  w9, 2f
    bl    vspin
    ldr   x9, [x27, #W_MAIN]             // the run loop can end this view
    cmp   x9, x20
    b.ne  8f
    subs  w21, w21, #1
    b.ne  1b
    b     8f
2:  ldr   x9, [x28, #G_NTOC]
    cmp   x19, x9
    b.hs  8f
    cls   x0, NSMutableDictionary
    msg   "dictionary"
    mov   x22, x0
    cls   x0, NSNumber
    mov   x2, x19
    msg   "numberWithInteger:"
    mov   x2, x0
    mov   x0, x22
    ns    x3, "n"
    msg   "setObject:forKey:"
    cls   x0, NSNumber
    ldr   x2, [x28, #G_NTOC]
    msg   "numberWithInteger:"
    mov   x2, x0
    mov   x0, x22
    ns    x3, "c"
    msg   "setObject:forKey:"
    add   x9, x19, x19, lsl #1
    ldr   x10, [x28, #G_ENT]
    add   x9, x10, x9, lsl #3
    ldp   x0, x1, [x9, #8]
    bl    vns
    cbz   x0, 8f
    bl    _objc_autorelease
    mov   x2, x0
    mov   x0, x22
    ns    x3, "t"
    msg   "setObject:forKey:"
    cls   x0, WKContentWorld
    ns    x2, "medit"
    msg   "worldWithName:"
    mov   x23, x0
    LA    x0, jumper
    bl    _strlen
    mov   x1, x0
    LA    x0, jumper
    bl    vns
    bl    _objc_autorelease
    str   xzr, [x27, #W_JUMP]
    mov   x2, x0
    mov   x3, x22
    mov   x4, #0
    mov   x5, x23
    LA    x6, b_jump
    mov   x0, x20
    msg   "callAsyncJavaScript:arguments:inFrame:inContentWorld:completionHandler:"
3:  ldr   x0, [x27, #W_JUMP]
    cbnz  x0, 4f
    bl    vspin
    ldr   x9, [x27, #W_MAIN]
    cmp   x9, x20
    b.ne  8f
    subs  w21, w21, #1
    b.ne  3b
    b     8f
4:  sub   w0, w0, #1
    RETN
8:  mov   w0, #0
    RETN

WFN k_jump                               // (block, NSNumber, NSError)
    mov   x0, x1
    msg   "intValue"
    cmp   w0, #1
    mov   w9, #1
    cinc  x9, x9, eq
    str   x9, [x27, #W_JUMP]
    RETN

// ================================================================ pictures

WFN k_snap                               // (block, NSImage, NSError)
    mov   x0, x1
    bl    _objc_retain
    cmp   x0, #0
    csinv x0, x0, xzr, ne                // -1 = no picture
    str   x0, [x27, #W_SNAP]
    RETN

vspin:                                   // one turn of the run loop
    FRAME 0
    ext   x0, _kCFRunLoopDefaultMode
    dbl   d0, 0.02
    mov   w1, #0
    bl    _CFRunLoopRunInMode
    UNFRAME

// view_shoot(x0 rep) -> w0 1: draws the page into a picture of the window content. Waits for the page, 10 s at most.
WFN view_shoot, 32
    mov   x19, x0
    ldr   w9, [x27, #W_MODE]
    cmp   w9, #M_PAGE
    b.ne  8f
    mov   w20, #500
1:  bl    vspin
    ldr   w9, [x27, #W_LOADED]
    cbnz  w9, 2f
    subs  w20, w20, #1
    b.ne  1b
    b     8f
2:  str   xzr, [x27, #W_SNAP]
    ldr   x0, [x27, #W_MAIN]
    mov   x2, #0
    LA    x3, b_snap
    msg   "takeSnapshotWithConfiguration:completionHandler:"
    mov   w20, #500
3:  bl    vspin
    ldr   x21, [x27, #W_SNAP]
    cbnz  x21, 4f
    subs  w20, w20, #1
    b.ne  3b
    b     8f
4:  cmn   x21, #1
    b.eq  8f
    cls   x0, NSGraphicsContext
    msg   "saveGraphicsState"
    cls   x0, NSGraphicsContext
    mov   x2, x19
    msg   "graphicsContextWithBitmapImageRep:"
    mov   x2, x0
    cls   x0, NSGraphicsContext
    msg   "setCurrentContext:"
    ldr   x0, [x27, #W_MAIN]
    msg   "bounds"
    ldr   x0, [x27, #W_MAIN]
    mov   x2, #0                         // window coordinates, from the bottom like the picture
    msg   "convertRect:toView:"
    mov   x0, x21
    msg   "drawInRect:"
    cls   x0, NSGraphicsContext
    msg   "restoreGraphicsState"
    mov   x0, x21
    bl    _objc_release
    mov   w0, #1
    RETN
8:  mov   w0, #0
    RETN
