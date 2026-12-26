// app.s: the editor window. ARM64 assembly that calls AppKit through the Objective-C runtime.
// The OS supplies the text surface (NSTextView/NSTextStorage), controls and fonts. Syntax, outline, find, formatting
// and line endings come from our own modules: _md_parse, _t_toc, _t_find, _t_fmt, _t_eol.
//
// Text lives in the NSTextStorage (UTF-16, LF only). G_TEXT is its UTF-8 shadow, rebuilt by `sync`. Engine offsets are
// bytes in the shadow, AppKit offsets are UTF-16 units; b2u and u2b convert.
// Styling: every text byte gets one style byte (G_SB), squeezed to one per UTF-16 unit (G_WANT) and compared with what
// the storage has (G_CUR). Only differing runs reach AppKit, visible ones first.
// File kinds: markdown goes through parser and `paint`. For the others the scanner writes class bytes X_* into G_SB, and the
// class is the style byte. The reader view (view.s) lies over the text; while it is on, no edit reaches the storage.
.include "app_defs.inc"
.globl _app_main, _app_snapshot, _app_G
.globl app_setup, app_load, app_refresh, app_flush, app_save_to, app_find_text, app_jump, app_b2u, app_u2b, app_sync
.globl reveal, app_reader, app_unread, app_side, save_name, attr, m_find
.globl later, base, restyle, style_soon, fit, stamp, unchanged, edited_check, replace, nsutf, nsc, ask, complain, open_path, set_kind, paragraphs, find_paint, newlines
.globl caret, here, longest, unref, color, c_back, c_side, c_line, c_status, c_text, status, app_open

.zerofill __DATA,__bss,_app_G,G_SIZE,4
.section __DATA,__objc_imageinfo,regular,no_dead_strip
    .p2align 2
    .long 0, 0x40
.text

// ================================================================ text offsets (leaf routines)

// app_b2u(x0 utf8, x1 bytes) -> x0 UTF-16 units in that prefix
    .p2align 4
app_b2u:
    mov   x9, x0
    mov   x0, #0
    movi  v5.16b, #0xc0                  // signed: bytes below 0xC0 as s8 are 0x80..0xBF, continuations
    movi  v6.16b, #0xf0
    subs  x1, x1, #16
    b.lo  2f
1:  ldr   q0, [x9], #16
    cmgt  v1.16b, v5.16b, v0.16b         // -1 per continuation byte
    cmhs  v2.16b, v0.16b, v6.16b         // -1 per 4-byte lead, which is two units
    sub   v1.16b, v1.16b, v2.16b
    addv  b1, v1.16b
    smov  x10, v1.b[0]
    add   x0, x0, #16
    add   x0, x0, x10
    subs  x1, x1, #16
    b.hs  1b
2:  adds  x1, x1, #16
    b.eq  4f
3:  ldrb  w10, [x9], #1
    and   w11, w10, #0xc0
    cmp   w11, #0x80
    cinc  x0, x0, ne
    cmp   w10, #0xf0
    cinc  x0, x0, hs
    subs  x1, x1, #1
    b.ne  3b
4:  ret

// app_u2b(x0 utf8, x1 bytes, x2 units) -> x0 byte offset of that unit (inside a pair: end of the character)
    .p2align 4
app_u2b:
    mov   x9, x0
    add   x12, x0, x1
    mov   x3, #0                         // units passed
    movi  v5.16b, #0xc0
    movi  v6.16b, #0xf0
1:  add   x10, x9, #16
    cmp   x10, x12
    b.hi  2f
    ldr   q0, [x9]
    cmgt  v1.16b, v5.16b, v0.16b
    cmhs  v2.16b, v0.16b, v6.16b
    sub   v1.16b, v1.16b, v2.16b
    addv  b1, v1.16b
    smov  x11, v1.b[0]
    add   x11, x11, #16
    add   x11, x11, x3
    cmp   x11, x2
    b.hi  2f
    mov   x3, x11
    mov   x9, x10
    b     1b
2:  cmp   x9, x12
    b.hs  4f
    ldrb  w10, [x9]
    and   w11, w10, #0xc0
    cmp   w11, #0x80
    b.eq  3f
    cmp   x3, x2
    b.hs  4f
    add   x3, x3, #1
    cmp   w10, #0xf0
    cinc  x3, x3, hs
3:  add   x9, x9, #1
    b     2b
4:  sub   x0, x9, x0
    ret

// scalars(x0 utf8, x1 bytes) -> x0 Unicode scalars
    .p2align 4
scalars:
    mov   x9, x0
    mov   x0, #0
    movi  v5.16b, #0xc0
    subs  x1, x1, #16
    b.lo  2f
1:  ldr   q0, [x9], #16
    cmgt  v1.16b, v5.16b, v0.16b
    addv  b1, v1.16b
    smov  x10, v1.b[0]
    add   x0, x0, #16
    add   x0, x0, x10
    subs  x1, x1, #16
    b.hs  1b
2:  adds  x1, x1, #16
    b.eq  4f
3:  ldrb  w10, [x9], #1
    and   w10, w10, #0xc0
    cmp   w10, #0x80
    cinc  x0, x0, ne
    subs  x1, x1, #1
    b.ne  3b
4:  ret

// newlines(x0 utf8, x1 bytes) -> x0 count of LF
    .p2align 4
newlines:
    mov   x9, x0
    mov   x0, #0
    movi  v5.16b, #10
    subs  x1, x1, #16
    b.lo  2f
1:  ldr   q0, [x9], #16
    cmeq  v1.16b, v0.16b, v5.16b
    addv  b1, v1.16b
    smov  x10, v1.b[0]
    sub   x0, x0, x10
    subs  x1, x1, #16
    b.hs  1b
2:  adds  x1, x1, #16
    b.eq  4f
3:  ldrb  w10, [x9], #1
    cmp   w10, #10
    cinc  x0, x0, eq
    subs  x1, x1, #1
    b.ne  3b
4:  ret

// dec(x0 ptr) -> x0 value, x1 ptr past the digits and the one byte that ends them
dec:
    mov   x1, x0
    mov   x0, #0
    mov   x11, #10
1:  ldrb  w9, [x1], #1
    sub   w10, w9, #48
    cmp   w10, #9
    b.hi  2f
    madd  x0, x0, x11, x10
    b     1b
2:  ret

// ================================================================ small AppKit helpers

// nsutf(x0 bytes, x1 len) -> x0 +1 NSString with every character of the bytes, or 0
FN nsutf, 16
    mov   x19, x0
    mov   x20, x1
    bl    app_b2u
    mov   x21, x0                        // units it must have
    mov   x0, x19
    mov   x1, x20
    bl    utf
    mov   x22, x0
    cbz   x0, 9f
    bl    _CFStringGetLength
    cmp   x0, x21
    b.eq  9f
    mov   x0, x22                        // CoreFoundation drops a BOM at the start, but here it is text: add it by hand
    bl    _CFRelease
    mov   x0, #0
    mov   x1, #0
    bl    _CFStringCreateMutable
    mov   x22, x0
    cbz   x0, 9f
    mov   w9, #0xfeff
    str   x9, [sp]
1:  cmp   x20, #3
    b.lo  2f
    ldrh  w9, [x19]
    ldrb  w10, [x19, #2]
    orr   w9, w9, w10, lsl #16
    mov   w10, #0xbbef
    movk  w10, #0xbf, lsl #16
    cmp   w9, w10
    b.ne  2f
    mov   x0, x22
    mov   x1, sp
    mov   x2, #1
    bl    _CFStringAppendCharacters
    add   x19, x19, #3
    sub   x20, x20, #3
    b     1b
2:  mov   x0, x19
    mov   x1, x20
    bl    utf
    mov   x23, x0
    cbz   x0, 3f
    mov   x1, x0
    mov   x0, x22
    bl    _CFStringAppend
    mov   x0, x23
    bl    _CFRelease
3:  mov   x0, x22
    bl    _CFStringGetLength
    cmp   x0, x21
    b.eq  9f
    mov   x0, x22                        // still not all of it: better nothing than less
    bl    _CFRelease
    mov   x22, #0
9:  mov   x0, x22
    RETN
utf:
    mov   x2, x1
    mov   x1, x0
    mov   x0, #0
    movz  w3, #0x0100
    movk  w3, #0x0800, lsl #16           // kCFStringEncodingUTF8
    mov   w4, #0
    b     _CFStringCreateWithBytes

// nsc(x0 C string) -> x0 autoreleased NSString
// Needs a frame although it looks like a leaf: with -delay_framework the linker makes a call out of each `cls` and `ext`.
nsc:
    FRAME 0
    mov   x2, x0
    cls   x0, NSString
    msg   "stringWithUTF8String:"
    UNFRAME

// observe(x0 object, x1 name, x2 selector): notifications of that object go to the controller
FN observe
    mov   x19, x0
    mov   x20, x1
    mov   x21, x2
    cls   x0, NSNotificationCenter
    msg   "defaultCenter"
    ldr   x2, [x28, #G_CTL]
    mov   x3, x21
    mov   x4, x20
    mov   x5, x19
    msg   "addObserver:selector:name:object:"
    RETN

// later(x0 selector, d0 seconds): run it once from the run loop
FN later
    mov   x19, x0
    ldr   x0, [x28, #G_CTL]
    mov   x2, x19
    mov   x3, #0
    msg   "performSelector:withObject:afterDelay:"
    RETN

// ask(x0 title, x1 text, x2 x3 x4 button titles or 0) -> w0 index of the button. Self-test: answers itself.
FN ask
    mov   x19, x0
    mov   x20, x1
    mov   x21, x2
    mov   x22, x3
    mov   x23, x4
    ldr   w9, [x28, #G_ASKED]
    add   w9, w9, #1
    str   w9, [x28, #G_ASKED]
    ldr   w9, [x28, #G_TEST]
    cbz   w9, 1f
    ldr   w0, [x28, #G_ANSWER]
    RETN
1:  bl    _objc_autoreleasePoolPush
    mov   x25, x0
    cls   x0, NSAlert
    bl    _objc_opt_new
    mov   x24, x0
    mov   x2, x19
    msg   "setMessageText:"
    mov   x0, x24
    mov   x2, x20
    msg   "setInformativeText:"
    mov   x0, x24
    mov   x2, x21
    msg   "addButtonWithTitle:"
    cbz   x22, 2f
    mov   x0, x24
    mov   x2, x22
    msg   "addButtonWithTitle:"
2:  cbz   x23, 3f
    mov   x0, x24
    mov   x2, x23
    msg   "addButtonWithTitle:"
3:  mov   x0, x24
    msg   "runModal"
    sub   w19, w0, #1000                 // NSAlertFirstButtonReturn
    mov   x0, x24
    bl    _objc_release
    mov   x0, x25
    bl    _objc_autoreleasePoolPop
    mov   w0, w19
    RETN

// complain(x0 title NSString, x1 path C string, w2 errno, x3 tail C string)
FN complain, 48
    mov   x19, x0
    mov   x20, x1
    mov   x21, x3
    str   x3, [x28, #G_SAID]
    mov   w0, w2
    bl    _strerror
    stp   x20, x0, [sp]
    str   x21, [sp, #16]
    add   x0, sp, #32
    cstr  x1, "%s\n\n%s. %s"
    bl    _asprintf
    tbnz  w0, #31, 9f
    ldr   x0, [sp, #32]
    bl    nsc
    mov   x1, x0
    mov   x0, x19
    ns    x2, "OK"
    mov   x3, #0
    mov   x4, #0
    bl    ask
    ldr   x0, [sp, #32]
    bl    _free
9:  RETN

// ================================================================ colours: light and dark, chosen when drawn

.macro COLOR name, light, dark
    .section __DATA,__const
    .p2align 3
\name: .quad __NSConcreteGlobalBlock
    .long 0x10000000, 0                  // BLOCK_IS_GLOBAL
    .quad pick, blockdesc
    .long \light, \dark                  // 0xAARRGGBB
.endm
COLOR c_back,  0xffffffff, 0xff1d1e20
COLOR c_side,  0xfff6f6f7, 0xff252629
COLOR c_text,  0xff24272c, 0xffdadce0
COLOR c_head,  0xff0f1114, 0xfff3f4f6
COLOR c_dim,   0xff8b9099, 0xff868b95
COLOR c_link,  0xff0b62bf, 0xff74b4f4
COLOR c_quote, 0xff5c636e, 0xffa4aab4
COLOR c_code,  0xffa33a2b, 0xffe8a48c
COLOR c_codebg,0xfff2f2f4, 0xff2d2f33
COLOR c_block, 0xfff6f7f8, 0xff26282b
COLOR c_list,  0xffb0560f, 0xffdfa35c
COLOR c_match, 0x80ffd84d, 0x66c79a1e
COLOR c_select,0xffe6e7ea, 0xff35373b
COLOR c_divider,0xffe3e4e6, 0xff303236
COLOR c_line,  0x1a000000, 0x1fffffff
COLOR c_status,0xff6a7079, 0xff989da6
// source text of json, xml, html, csv: all at least 4.5 to 1 on c_back
COLOR x_punct, 0xff6a7079, 0xff989da6
COLOR x_string,0xff2c7440, 0xff98c995
COLOR x_word,  0xff7d46a3, 0xffc6a5e6
COLOR x_escape,0xff0c747c, 0xff72c4cb
COLOR x_error, 0xffc4221f, 0xffff8b80
    .p2align 3
blockdesc: .quad 0, 40
.text

// pick(x0 block, x1 appearance) -> NSColor. Called by AppKit each time the appearance matters.
FN pick
    mov   x19, x0
    mov   x0, x1
    ldr   x2, [x28, #G_NAMES]
    msg   "bestMatchFromAppearancesWithNames:"
    cbz   x0, 1f
    ext   x2, _NSAppearanceNameDarkAqua
    msg   "isEqualToString:"
1:  and   x0, x0, #1
    add   x19, x19, x0, lsl #2
    ldr   w9, [x19, #32]
    ubfx  w10, w9, #16, #8
    ubfx  w11, w9, #8, #8
    and   w12, w9, #255
    lsr   w13, w9, #24
    mov   w14, #255
    ucvtf d4, w14
    ucvtf d0, w10
    fdiv  d0, d0, d4
    ucvtf d1, w11
    fdiv  d1, d1, d4
    ucvtf d2, w12
    fdiv  d2, d2, d4
    ucvtf d3, w13
    fdiv  d3, d3, d4
    cls   x0, NSColor
    msg   "colorWithSRGBRed:green:blue:alpha:"
    RETN

// color(x0 colour block) -> autoreleased dynamic NSColor
color:
    FRAME 0
    mov   x3, x0
    mov   x2, #0
    cls   x0, NSColor
    msg   "colorWithName:dynamicProvider:"
    UNFRAME
.macro col name
    LA    x0, \name
    bl    color
.endm

// ================================================================ fonts, paragraphs, attributes

// font(w0 style & 31) -> x0 NSFont, made once
FN font
    and   w19, w0, #31
    add   x20, x28, #G_FONT
    ldr   x0, [x20, x19, lsl #3]
    cbnz  x0, 9f
    LA    x9, fontsize
    and   w10, w19, #3
    ldr   d0, [x9, x10, lsl #3]
    ldr   w9, [x28, #G_PT]
    ucvtf d1, w9
    fmul  d0, d0, d1
    mov   w9, #PT_BODY
    ucvtf d1, w9
    fdiv  d0, d0, d1
    fmov  d1, xzr                        // regular
    tbz   w19, #3, 1f
    dbl   d1, 0.3                        // semibold
1:  cls   x0, NSFont
    tbnz  w19, #2, 2f
    msg   "systemFontOfSize:weight:"
    b     3f
2:  dbl   d2, 0.9
    fmul  d0, d0, d2
    msg   "monospacedSystemFontOfSize:weight:"
3:  mov   x21, x0
    tbz   w19, #4, 4f
    cls   x0, NSFontManager
    msg   "sharedFontManager"
    mov   x2, x21
    mov   x3, #1                         // NSItalicFontMask
    msg   "convertFont:toHaveTrait:"
    mov   x21, x0
4:  mov   x0, x21
    bl    _objc_retain
    str   x0, [x20, x19, lsl #3]
9:  RETN
    .const
    .p2align 3
fontsize: .double 15.0, 25.0, 20.0, 17.0
.text

// paragraphs(): the three paragraph styles
FN paragraphs
    cls   x0, NSMutableParagraphStyle
    bl    _objc_opt_new
    str   x0, [x28, #G_PARA]
    mov   x19, x0
    dbl   d0, 6.0
    msg   "setLineSpacing:"
    mov   x0, x19
    msg   "mutableCopy"
    str   x0, [x28, #G_PARAHEAD]
    dbl   d0, 6.0
    msg   "setParagraphSpacingBefore:"
    mov   x0, x19
    msg   "mutableCopy"
    str   x0, [x28, #G_PARACODE]
    mov   x20, x0
    dbl   d0, 4.0
    msg   "setLineSpacing:"
    mov   x0, x20                        // code lines stand inside the box that l_back draws
    dbl   d0, 10.0
    msg   "setHeadIndent:"
    mov   x0, x20
    dbl   d0, 10.0
    msg   "setFirstLineHeadIndent:"
    mov   x0, x20
    dbl   d0, -10.0
    msg   "setTailIndent:"
    mov   x0, x19
    msg   "mutableCopy"
    str   x0, [x28, #G_PARASRC]
    mov   x20, x0
    dbl   d0, 4.0
    msg   "setLineSpacing:"
    cls   x0, NSArray
    msg   "array"
    mov   x2, x0
    mov   x0, x20                        // no fixed stops: a tab goes to the next multiple of four characters
    msg   "setTabStops:"
    mov   w0, #S_MONO
    bl    font
    msg   "maximumAdvancement"
    fmov  d1, #4.0
    fmul  d0, d0, d1
    mov   x0, x20
    msg   "setDefaultTabInterval:"
    RETN

// attr(w0 style) -> x0 attribute dictionary, made once. The style is a class X_* unless the document is markdown.
FN attr
    and   w19, w0, #255
    ldr   w9, [x28, #G_KIND]
    cbnz  w9, Lattrx
    add   x20, x28, #G_ATTR
    ldr   x0, [x20, x19, lsl #3]
    cbnz  x0, 9f
    bl    _objc_autoreleasePoolPush
    mov   x25, x0
    cls   x0, NSMutableDictionary
    bl    _objc_opt_new
    mov   x21, x0
    str   x0, [x20, x19, lsl #3]
    mov   w0, w19
    bl    font
    mov   x2, x0
    ext   x3, _NSFontAttributeName
    mov   x0, x21
    msg   "setObject:forKey:"
    lsr   w22, w19, #5                   // role
    LA    x9, rolecolor
    tbz   w19, #2, 1f
    add   x9, x9, #64                    // mono half of the table
1:  ldr   x0, [x9, x22, lsl #3]
    tst   w19, #3                        // plain text in a heading is darker
    b.eq  2f
    cbnz  w22, 2f
    LA    x0, c_head
2:  bl    color
    mov   x2, x0
    ext   x3, _NSForegroundColorAttributeName
    mov   x0, x21
    msg   "setObject:forKey:"
    ldr   x2, [x28, #G_PARA]             // paragraph: heading, code box or plain
    tst   w19, #3
    b.eq  3f
    ldr   x2, [x28, #G_PARAHEAD]
    b     4f
3:  tbz   w19, #2, 4f
    cmp   w22, #R_DIM                    // mono with role text or dim is a code block
    b.hi  4f
    ldr   x2, [x28, #G_PARACODE]
4:  ext   x3, _NSParagraphStyleAttributeName
    mov   x0, x21
    msg   "setObject:forKey:"
    cmp   w22, #R_CODE
    b.ne  5f
    ldr   x2, [x28, #G_CODEBG]           // one object: l_fill knows it by its address
    cbnz  x2, 51f
    col   c_codebg
    bl    _objc_retain
    str   x0, [x28, #G_CODEBG]
    mov   x2, x0
51: ext   x3, _NSBackgroundColorAttributeName
    mov   x0, x21
    msg   "setObject:forKey:"
5:  cmp   w22, #R_STRIKE
    b.ne  6f
    cls   x0, NSNumber
    mov   x2, #1
    msg   "numberWithInteger:"
    mov   x2, x0
    ext   x3, _NSStrikethroughStyleAttributeName
    mov   x0, x21
    msg   "setObject:forKey:"
6:  mov   x0, x25
    bl    _objc_autoreleasePoolPop
    mov   x0, x21
9:  RETN
Lattrx:
    cmp   w19, #X_COUNT
    csel  w19, w19, wzr, lo
    add   x20, x28, #G_ATTRX
    ldr   x0, [x20, x19, lsl #3]
    cbnz  x0, 9b
    bl    _objc_autoreleasePoolPush
    mov   x25, x0
    cls   x0, NSMutableDictionary
    bl    _objc_opt_new
    mov   x21, x0
    str   x0, [x20, x19, lsl #3]
    mov   w0, #S_MONO
    bl    font
    mov   x2, x0
    ext   x3, _NSFontAttributeName
    mov   x0, x21
    msg   "setObject:forKey:"
    LA    x9, classcolor
    ldr   x0, [x9, x19, lsl #3]
    bl    color
    mov   x2, x0
    ext   x3, _NSForegroundColorAttributeName
    mov   x0, x21
    msg   "setObject:forKey:"
    ldr   x2, [x28, #G_PARASRC]
    ext   x3, _NSParagraphStyleAttributeName
    mov   x0, x21
    msg   "setObject:forKey:"
    cmp   w19, #X_ERROR
    b.ne  6b
    cls   x0, NSNumber
    mov   x2, #1
    msg   "numberWithInteger:"
    mov   x2, x0
    ext   x3, _NSUnderlineStyleAttributeName
    mov   x0, x21
    msg   "setObject:forKey:"
    b     6b
    .section __DATA,__const
    .p2align 3
classcolor: .quad c_text, x_punct, c_link, x_string, c_list, x_word, c_status, x_escape, c_link, c_list, c_quote, c_quote, x_error
rolecolor: .quad c_text, c_dim, c_link, c_quote, c_code, c_list, c_dim, c_dim
           .quad c_text, c_dim, c_link, c_dim,   c_code, c_text, c_dim, c_dim
.text

// ================================================================ from nodes to style bytes

// What each node kind does to the style of its range
.set O_NONE, 0
.set O_H1, 1
.set O_H2, 2
.set O_H3, 3
.set O_BOLD, 4                           // strong, and headings 4 to 6
.set O_ITAL, 5
.set O_LINK, 6
.set O_QUOTE, 7
.set O_CODE, 8
.set O_BLOCK, 9
.set O_LIST, 10
.set O_MARK, 11
.set O_STRIKE, 12
.set O_HTML, 13
.set O_TABLE, 14
.set O_CMARK, 15
.set O_URL, 16
    .const
kindop:
    .byte O_NONE, O_BLOCK, O_BLOCK, O_QUOTE, O_MARK, O_NONE, O_NONE, O_NONE          // Document .. ListItem
    .byte O_H1, O_H2, O_H3, O_BOLD, O_BOLD, O_BOLD, O_H1, O_H2                       // ATX 1-6, Setext 1-2
    .byte O_HTML, O_MARK, O_NONE, O_HTML, O_HTML, O_NONE, O_NONE, O_NONE             // HTMLBlock .. HardBreak
    .byte O_ITAL, O_BOLD, O_LINK, O_LINK, O_CODE, O_HTML, O_HTML, O_HTML             // Emphasis .. ProcessingInstruction
    .byte O_NONE, O_MARK, O_MARK, O_LIST, O_MARK, O_MARK, O_CMARK, O_NONE            // Autolink .. CodeText
    .byte O_MARK, O_MARK, O_LINK, O_URL, O_TABLE, O_NONE, O_NONE, O_NONE             // CodeInfo .. TableCell
    .byte O_MARK, O_NONE, O_LIST, O_STRIKE, O_MARK, O_NONE, O_MARK, O_NONE           // TableDelimiter .. Superscript
    .byte O_MARK, O_NONE                                                             // SuperscriptMark, Emoji
    .p2align 2
.text

// paint(x0 nodes, x1 count): G_SB = one style byte per text byte.
// Pre-order means that a node's whole range has one value when the node comes up, so a node that changes nothing costs
// nothing, and deep nesting of the same kind stays linear.
FN paint
    mov   x19, x0
    add   x20, x0, x1, lsl #4
    ldr   x21, [x28, #G_SB]
    ldr   x22, [x28, #G_LEN]
    ldr   x23, [x28, #G_TEXT]
    LA    x24, kindop
    mov   x0, x21
    mov   w1, #0
    add   x2, x22, #TEXT_SLACK
    bl    _memset
Lnode:
    cmp   x19, x20
    b.hs  Lpdone
    ldp   w9, w10, [x19]                 // from, to
    ldr   w11, [x19, #N_KIND]
    add   x19, x19, #N_SIZE
    cmp   w11, #K_COUNT
    b.hs  Lnode
    ldrb  w11, [x24, x11]
    cbz   w11, Lnode
    cmp   x10, x22
    csel  x10, x10, x22, ls
    cmp   x9, x10
    b.hs  Lnode
    ldrb  w12, [x21, x9]                 // style now
    lsr   w13, w12, #5                   // role now
    and   w14, w12, #31                  // the rest
    adr   x15, Lops
    ldrsw x16, [x15, x11, lsl #2]
    add   x15, x15, x16
    br    x15
    .p2align 2
Lops: .long Lnode-Lops, Lh1-Lops, Lh2-Lops, Lh3-Lops, Lbold-Lops, Lital-Lops, Llink-Lops, Lquote-Lops, Lcode-Lops
    .long Lblock-Lops, Llist-Lops, Lmark-Lops, Lstrike-Lops, Lhtml-Lops, Ltable-Lops, Lcmark-Lops, Lurl-Lops
Lh1: orr  w12, w12, #S_BOLD
    orr   w12, w12, #1
    b     Lfill
Lh2: orr  w12, w12, #S_BOLD
    orr   w12, w12, #2
    b     Lfill
Lh3: orr  w12, w12, #S_BOLD
    orr   w12, w12, #3
    b     Lfill
Lbold: orr w12, w12, #S_BOLD
    b     Lfill
Lital: orr w12, w12, #S_ITAL
    b     Lfill
Llink: mov w15, #R_LINK
Lrole:                                   // set a role over plain, quoted or table text only: nesting cannot flip-flop
    mov   w16, #(1<<R_TEXT | 1<<R_QUOTE | 1<<R_LIST)
    lsr   w16, w16, w13
    tbz   w16, #0, Lnode
    orr   w12, w14, w15, lsl #5
    b     Lfill
Lstrike: mov w15, #R_STRIKE
    b     Lrole
Lquote: tbnz w12, #2, Lnode
    cbnz  w13, Lnode
    orr   w12, w14, #(R_QUOTE<<5)
    b     Lfill
Lcode: orr w12, w14, #S_MONO
    orr   w12, w12, #(R_CODE<<5)
    b     Lfill
Lblock: mov w12, #S_MONO                 // from the start of the line, so that the box has a straight edge
1:  cbz   x9, Lfill
    sub   x15, x9, #1
    ldrb  w16, [x23, x15]
    cmp   w16, #32
    ccmp  w16, #9, #4, ne
    b.ne  Lfill
    mov   x9, x15
    b     1b
Llist: tbnz w12, #2, Lmark
    mov   w15, #R_LIST
    orr   w12, w14, w15, lsl #5
    b     Lfill
Lhtml: tbnz w12, #2, Lmark
    orr   w12, w14, #(R_HTML<<5)
    b     Lfill
Ltable: mov w12, #(S_MONO | R_LIST<<5)
    b     Lfill
Lcmark: cmp w13, #R_CODE                 // backticks of inline code sit in its pill
    b.eq  Lnode
Lmark: mov w15, #R_DIM
    tbz   w12, #2, 1f
    cmp   w13, #R_DIM                    // mono: only a code block keeps the box role
    b.ls  1f
    mov   w15, #R_QUOTE
1:  orr   w12, w14, w15, lsl #5
    b     Lfill
Lurl: cmp w13, #R_LINK                   // address inside [text](address) is markup, a bare one is a link
    b.eq  Lmark
    cmp   w13, #R_DIM
    b.ne  Llink
    orr   w12, w14, #(R_LINK<<5)
Lfill:                                   // SB[x9, x10) = w12
    ldrb  w15, [x21, x9]
    cmp   w15, w12
    b.eq  Lnode
    add   x0, x21, x9
    sub   x2, x10, x9
    cmp   x2, #24
    b.hi  2f
1:  strb  w12, [x0], #1
    subs  x2, x2, #1
    b.ne  1b
    b     Lnode
2:  mov   w1, w12
    bl    _memset
    b     Lnode
Lpdone:
    RETN

// squeeze(): G_SB (per byte) -> G_WANT (per UTF-16 unit)
    .p2align 4
squeeze:
    LA    x8, _app_G
    ldr   x0, [x8, #G_TEXT]
    ldr   x1, [x8, #G_SB]
    ldr   x2, [x8, #G_WANT]
    ldr   x3, [x8, #G_LEN]
    mov   x4, x2
    add   x5, x0, x3
    LA    x6, unitsof
1:  cmp   x0, x5
    b.hs  4f
    ldr   q0, [x0]
    ldr   q1, [x1]
    umaxv b2, v0.16b
    fmov  w9, s2
    tbnz  w9, #7, 2f
    str   q1, [x4], #16                  // ASCII: one to one (may write 15 past the end, the arena has room)
    add   x0, x0, #16
    add   x1, x1, #16
    b     1b
2:  mov   w10, #16
3:  ldrb  w9, [x0], #1
    ldrb  w11, [x1], #1
    strb  w11, [x4]
    strb  w11, [x4, #1]
    lsr   w9, w9, #4
    ldrb  w9, [x6, x9]
    add   x4, x4, x9
    subs  w10, w10, #1
    b.ne  3b
    b     1b
4:  sub   x9, x4, x2                     // blocks may count zero bytes behind the text: clamp to the real length
    ldr   x10, [x8, #G_U16]
    cmp   x9, x10
    csel  x9, x10, xzr, hs               // fewer units than the storage: do not style at all
    str   x9, [x8, #G_WANTLEN]
    ret
    .const
unitsof: .byte 1,1,1,1,1,1,1,1, 0,0,0,0, 1,1,1,2
.text

.macro INBOX r                           // flags: ls = style byte \r is text of a code block, hi = not. Kills x9.
    lsr   w9, \r, #5
    tst   \r, #S_MONO
    ccmp  w9, #R_DIM, #2, ne             // no mono: flags say "higher"
.endm

// restyle(x0 from, x1 to, x2 budget) -> x0 where it stopped (= to when done).
// Gives the storage the wanted attributes wherever they differ, at most `budget` runs.
FN restyle, 16
    mov   x19, x0
    ldr   x9, [x28, #G_WANTLEN]
    ldr   x10, [x28, #G_CURLEN]
    cmp   x9, x10
    b.ne  Lrsall                         // text moved on: the next refresh does it
    cmp   x1, x9
    csel  x20, x1, x9, ls
    mov   x21, x2
    ldr   x22, [x28, #G_CUR]
    ldr   x23, [x28, #G_WANT]
    mov   w24, #0                        // beginEditing sent
    mov   w27, #0                        // a code box changed
Lrs1:
    add   x9, x19, #16                   // skip what is right already
    cmp   x9, x20
    b.hi  1f
    ldr   q0, [x22, x19]
    ldr   q1, [x23, x19]
    cmeq  v0.16b, v0.16b, v1.16b
    uminv b0, v0.16b
    fmov  w10, s0
    cbz   w10, 1f
    mov   x19, x9
    b     Lrs1
1:  cmp   x19, x20
    b.hs  Lrsend
    ldrb  w10, [x22, x19]
    ldrb  w11, [x23, x19]
    cmp   w10, w11
    b.ne  2f
    add   x19, x19, #1
    b     1b
2:  ldr   w9, [x28, #G_KIND]             // boxes are for markdown only
    cbnz  w9, 21f
    cmp   w10, #STYLE_UNKNOWN            // a code box comes, goes or grows: its edges lie outside the lines
    csel  w10, w11, w10, eq
    INBOX w10
    cset  w12, ls
    INBOX w11
    cset  w9, ls
    orr   w12, w12, w9
    orr   w27, w27, w12
21: mov   x25, x19                       // a run: one wanted value, all of it different from the storage
3:  strb  w11, [x22, x25]
    add   x25, x25, #1
    cmp   x25, x20
    b.hs  4f
    ldrb  w12, [x23, x25]
    cmp   w12, w11
    b.ne  4f
    ldrb  w12, [x22, x25]
    cmp   w12, w11
    b.ne  3b
4:  mov   w26, w11
    cbnz  w24, 5f
    ldr   x0, [x28, #G_ST]
    msg   "beginEditing"
    mov   w24, #1
    str   x19, [sp]                      // first changed unit
5:  mov   w0, w26
    bl    attr
    mov   x2, x0
    mov   x3, x19
    sub   x4, x25, x19
    ldr   x0, [x28, #G_ST]
    msg   "setAttributes:range:"
    str   x25, [sp, #8]                  // end of the last changed run
    mov   x19, x25
    subs  x21, x21, #1
    b.ne  Lrs1
Lrsend:
    cbz   w24, 6f
    ldr   x0, [x28, #G_ST]
    msg   "endEditing"
    ldp   x2, x3, [sp]                   // AppKit repairs attributes later, over all changes since then as one range: the
    sub   x3, x3, x2                     // next key press would pay for the whole document. Do it now, for this part only
    ldr   x0, [x28, #G_ST]
    msg   "ensureAttributesAreFixedInRange:"
    cbz   w27, 6f
    bl    redraw
6:  cmp   x19, x20
    b.lo  7f
Lrsall:
    mov   x0, #-1                        // done
    RETN
7:  mov   x0, x19
    RETN

// quiet() -> w0 not 0: the reader view covers the source text, or will in a moment. To measure that text would lay it out,
// and AppKit needs seconds for a line of some MB. reveal() catches up. Leaf, keeps all but w0, x8.
quiet:
    LA    x8, _app_G
    ldr   w0, [x8, #G_READER]
    ldr   w8, [x8, #G_HOLD]
    orr   w0, w0, w8
    ret

// redraw(): what is drawn, on screen or ready to scroll in. The whole view would make AppKit walk the whole text
FN redraw
    bl    quiet
    cbnz  w0, 9f
    ldr   x0, [x28, #G_TV]
    msg   "preparedContentRect"
    mov   w2, #1
    ldr   x0, [x28, #G_TV]
    msg   "setNeedsDisplayInRect:avoidAdditionalLayout:"
    ldr   x0, [x28, #G_TV]
    msg   "visibleRect"
    mov   w2, #1
    ldr   x0, [x28, #G_TV]
    msg   "setNeedsDisplayInRect:avoidAdditionalLayout:"
9:  RETN

// base(): the kind changed, or a new text came: no style in G_CUR counts any more. All kinds but markdown give the whole
// text its font and plain colour in one step, so that only coloured runs are left to do.
FN base
    ldr   x19, [x28, #G_CURLEN]
    cbz   x19, 9f
    ldr   w9, [x28, #G_KIND]
    mov   w20, #STYLE_UNKNOWN
    cbz   w9, 1f
    mov   w20, #X_NONE
    mov   w0, #X_NONE
    bl    attr
    mov   x2, x0
    mov   x3, #0
    mov   x4, x19
    ldr   x0, [x28, #G_ST]
    msg   "setAttributes:range:"
    ldr   x0, [x28, #G_ST]               // see restyle
    mov   x2, #0
    mov   x3, x19
    msg   "ensureAttributesAreFixedInRange:"
1:  ldr   x0, [x28, #G_CUR]
    mov   w1, w20
    mov   x2, x19
    bl    _memset
    bl    redraw
9:  RETN

// visible() -> x0 from, x1 to: characters on screen, with some margin
FN visible
    bl    seen
    add   x1, x1, #1024
    ldr   x9, [x28, #G_CURLEN]
    cmp   x1, x9
    csel  x1, x1, x9, ls
    subs  x0, x0, #1024
    csel  x0, x0, xzr, hs
    RETN

// seen() -> x0 first unit on the screen, x1 the one behind the last
FN seen, 32
    ldr   x0, [x28, #G_TV]
    msg   "visibleRect"
    stp   d0, d1, [sp]
    stp   d2, d3, [sp, #16]
    ldr   x0, [x28, #G_TV]
    msg   "textContainerOrigin"
    fmov  d4, d1
    ldp   d0, d1, [sp]
    ldp   d2, d3, [sp, #16]
    fsub  d1, d1, d4
    ldr   x0, [x28, #G_LM]
    ldr   x2, [x28, #G_TC]
    msg   "glyphRangeForBoundingRect:inTextContainer:"
    mov   x2, x0
    mov   x3, x1
    mov   x4, #0
    ldr   x0, [x28, #G_LM]
    msg   "characterRangeForGlyphRange:actualGlyphRange:"
    add   x1, x0, x1
    RETN

// style_soon(): visible text now, the rest within a budget, what remains from the run loop
// Source text of the other kinds has a run for each token, and AppKit walks a list of runs for each lookup: with 10 MB of
// JSON all coloured, a key press takes 24 ms, else 0.4. Their colours do not move a letter, so only the surroundings of
// the visible part are coloured; scrolling does the rest.
.set NEAR, 0x2000
FN style_soon
    bl    quiet
    cbnz  w0, 9f
    bl    visible
    mov   x19, x0
    mov   x20, x1
    mov   x2, #-1
    bl    restyle
    ldr   w9, [x28, #G_KIND]
    cbz   w9, 1f
    subs  x0, x19, #(NEAR >> 12), lsl #12
    csel  x0, x0, xzr, hs
    add   x1, x20, #(NEAR >> 12), lsl #12
    mov   x2, #1500
    bl    restyle
    b     2f
1:  ldr   x0, [x28, #G_STYLED]
    tbnz  x0, #63, 9f                    // all done. As an index it is the byte before the buffer: a fault at a page edge
    mov   x1, #-1
    mov   x2, #1500
    bl    restyle
    str   x0, [x28, #G_STYLED]
2:  adds  x0, x0, #1                     // -1 = all done
    b.eq  9f
    bl    style_later
9:  RETN

FN style_later
    ldr   w9, [x28, #G_MORE]
    cbnz  w9, 9f
    mov   w9, #1
    str   w9, [x28, #G_MORE]
    selr  x0, "styleMore:"
    fmov  d0, xzr
    bl    later
9:  RETN

FN m_more
    str   wzr, [x28, #G_MORE]
    bl    style_soon
    RETN

// app_flush(): style now what style_soon would do in the end
FN app_flush
    bl    quiet
    cbnz  w0, 9f
    mov   x0, #0
    mov   x1, #-1
    ldr   w9, [x28, #G_KIND]
    cbz   w9, 1f
    bl    visible
    subs  x0, x0, #(NEAR >> 12), lsl #12
    csel  x0, x0, xzr, hs
    add   x1, x1, #(NEAR >> 12), lsl #12
1:  mov   x2, #-1
    bl    restyle
9:  RETN

// ================================================================ storage -> shadow -> everything else

// toutf8(x0 CFString, x1 from, x2 to, x3 dst, x4 limit) -> x0 end of the bytes. Half a surrogate pair, which has no UTF-8,
// becomes U+FFFD: one unit as well, so offsets stay right. G_SHORT is set if the text did not fit.
FN toutf8, 32
    mov   x19, x0
    mov   x20, x2
    mov   x21, x1                        // units done
    mov   x22, x3                        // write pointer
    mov   x23, x4
1:  subs  x2, x20, x21
    b.ls  3f
    mov   x0, x19
    mov   x1, x21
    movz  w3, #0x0100
    movk  w3, #0x0800, lsl #16
    mov   w4, #0                         // stop at what cannot be converted
    mov   w5, #0
    mov   x6, x22
    sub   x7, x23, x22
    add   x9, sp, #16
    str   xzr, [x9]
    str   x9, [sp]
    bl    _CFStringGetBytes
    add   x21, x21, x0
    ldr   x9, [sp, #16]
    add   x22, x22, x9
    cmp   x21, x20
    b.hs  3f
    sub   x9, x23, x22
    cmp   x9, #4                         // a whole pair may have stopped for want of room
    b.lo  2f
    mov   x0, x19
    mov   x1, x21
    bl    _CFStringGetCharacterAtIndex
    and   w0, w0, #0xf800
    mov   w9, #0xd800
    cmp   w0, w9
    b.ne  2f
    mov   w9, #0xbfef
    strh  w9, [x22]
    mov   w9, #0xbd
    strb  w9, [x22, #2]
    add   x22, x22, #3
    add   x21, x21, #1
    b     1b
2:  mov   w9, #1
    str   w9, [x28, #G_SHORT]
3:  mov   x0, x22
    RETN

// app_sync(): G_TEXT = UTF-8 of the storage, if it changed. A small edit replaces only its own bytes.
.set SY_MOST, 0x10000                    // units in a small edit
.set SY_GAP,  0x40000                    // its bytes wait this far behind the text: more than 3 * SY_MOST
FN app_sync
    ldr   w9, [x28, #G_DIRTY]
    cbz   w9, 9f
    str   wzr, [x28, #G_DIRTY]
    ldr   w26, [x28, #G_SHORT]
    str   wzr, [x28, #G_SHORT]
    ldr   x0, [x28, #G_ST]
    msg   "string"
    mov   x19, x0
    bl    _CFStringGetLength
    mov   x20, x0
    ldr   x27, [x28, #G_U16]
    str   x0, [x28, #G_U16]
    cbnz  w26, 5f                        // the old bytes are not the whole text
    ldp   x21, x22, [x28, #G_EDAT]       // from, new end
    ldr   x23, [x28, #G_EDOLD]
    sub   x9, x22, x21
    cmp   x9, #(SY_MOST >> 12), lsl #12
    b.hi  5f
    sub   x9, x20, x22                   // the same number of units must follow the edit in both texts
    sub   x10, x27, x23
    cmp   x9, x10
    b.ne  5f
    cbz   x21, 1f                        // an edit can cut a surrogate pair or make one: convert all then
    mov   x0, x19
    sub   x1, x21, #1
    bl    _CFStringGetCharacterAtIndex
    and   w0, w0, #0xfc00
    mov   w9, #0xd800
    cmp   w0, w9
    b.eq  5f
1:  cmp   x22, x20
    b.hs  2f
    mov   x0, x19
    mov   x1, x22
    bl    _CFStringGetCharacterAtIndex
    and   w0, w0, #0xfc00
    mov   w9, #0xdc00
    cmp   w0, w9
    b.eq  5f
2:  ldr   x24, [x28, #G_TEXT]
    ldr   x25, [x28, #G_LEN]
    add   x3, x24, x25
    add   x3, x3, #(SY_GAP >> 12), lsl #12
    add   x9, x3, #(SY_GAP >> 12), lsl #12
    ldr   x10, [x28, #G_TEXT + A_LIMIT]
    cmp   x9, x10
    b.hs  5f
    mov   x26, x3                        // new bytes
    mov   x0, x19
    mov   x1, x21
    mov   x2, x22
    mov   x4, x9
    bl    toutf8
    sub   x27, x0, x26                   // their count
    mov   x0, x24
    mov   x1, x25
    mov   x2, x21
    bl    app_u2b
    sub   x23, x23, x21                  // old units
    add   x21, x24, x0                   // edit in the text
    sub   x1, x25, x0
    mov   x0, x21
    mov   x2, x23
    bl    app_u2b
    add   x1, x21, x0                    // old bytes behind it
    add   x9, x24, x25
    sub   x2, x9, x1
    sub   x20, x25, x0
    add   x20, x20, x27                  // new length
    add   x0, x21, x27
    bl    _memmove
    mov   x0, x21
    mov   x1, x26
    mov   x2, x27
    bl    _memcpy
    mov   x0, x24
    b     6f
5:  mov   x0, x19
    mov   x1, #0
    mov   x2, x20
    ldr   x3, [x28, #G_TEXT]
    ldr   x4, [x28, #G_TEXT + A_LIMIT]
    sub   x4, x4, #TEXT_SLACK
    bl    toutf8
    mov   x9, x0
    ldr   x0, [x28, #G_TEXT]
    sub   x20, x9, x0
6:  str   x20, [x28, #G_LEN]
    add   x9, x0, x20
    movi  v0.16b, #0
    stp   q0, q0, [x9]
    stp   q0, q0, [x9, #32]
    mov   x1, x20
    bl    scalars
    str   x0, [x28, #G_CHARS]
9:  RETN

// edited_check(): compare with the saved text, tell the window
FN edited_check
    ldr   x2, [x28, #G_LEN]
    ldr   x9, [x28, #G_SAVEDLEN]
    mov   w19, #1
    ldr   w10, [x28, #G_SHORT]
    cbnz  w10, 1f
    cmp   x2, x9
    b.ne  1f
    ldr   x0, [x28, #G_TEXT]
    ldr   x1, [x28, #G_SAVED]
    bl    _memcmp
    cmp   w0, #0
    cset  w19, ne
1:  mov   w0, w19
    bl    set_edited
    RETN

// set_edited(w0)
FN set_edited
    ldr   w9, [x28, #G_EDITED]
    str   w0, [x28, #G_EDITED]
    cmp   w9, w0
    b.eq  1f
    mov   w2, w0
    ldr   x0, [x28, #G_WIN]
    msg   "setDocumentEdited:"
1:  RETN

// app_refresh(): parse or scan, style, outline, find, status. The cost is kept to decide between "now" and "soon".
FN app_refresh
    bl    _objc_autoreleasePoolPush
    mov   x27, x0
    mov   w0, #8                         // CLOCK_UPTIME_RAW
    bl    _clock_gettime_nsec_np
    mov   x26, x0
    bl    app_sync
    add   x2, x28, #G_NODE
    add   x3, x28, #G_SCR
    ldr   x9, [x2]
    str   x9, [x2, #A_CUR]
    ldr   x9, [x3]
    str   x9, [x3, #A_CUR]
    ldr   x9, [x28, #G_TOC]
    str   x9, [x28, #G_TOC + A_CUR]
    ldr   w19, [x28, #G_KIND]
    cbnz  w19, Lrfscan
    ldr   x0, [x28, #G_NODE]             // too long for the engine: plain text, no outline
    ldr   x1, [x28, #G_LEN]
    ldr   x9, [x28, #G_MAX]
    cmp   x1, x9
    mov   x1, #0
    b.hi  2f
    ldr   x0, [x28, #G_TEXT]
    ldr   x1, [x28, #G_LEN]
    bl    _md_parse
2:  mov   x19, x0
    mov   x20, x1
    bl    paint
    ldr   x0, [x28, #G_TEXT]
    ldr   x1, [x28, #G_LEN]
    mov   x2, x19
    mov   x3, x20
    add   x4, x28, #G_TOC
    bl    _t_toc
    b     3f
Lrfscan:                                 // any other kind: the class bytes are the style bytes
    ldr   x20, [x28, #G_LEN]
    ldr   x0, [x28, #G_SB]
    mov   w1, #0
    add   x2, x20, #TEXT_SLACK
    bl    _memset
    cmp   w19, #FT_TEXT
    b.eq  3f
    ldr   x9, [x28, #G_MAX]
    cmp   x20, x9
    b.hi  3f
    mov   w0, w19
    ldr   x1, [x28, #G_TEXT]
    mov   x2, x20
    ldr   x3, [x28, #G_SB]
    add   x4, x28, #G_TOC
    add   x5, x28, #G_SCR
    bl    _f_scan
3:  bl    squeeze
    bl    outline
    str   xzr, [x28, #G_STYLED]
    bl    style_soon
    ldr   w9, [x28, #G_FINDON]
    cbz   w9, 1f
    bl    find_run
    bl    find_paint
1:  bl    edited_check
    bl    status
    mov   w0, #8
    bl    _clock_gettime_nsec_np
    sub   x0, x0, x26
    str   x0, [x28, #G_COST]
    mov   x0, x27
    bl    _objc_autoreleasePoolPop
    RETN

// changed(): after any edit. Small documents refresh at once, big ones when the typing pauses.
FN changed
    str   xzr, [x28, #G_RDERR]
    mov   w0, #1
    bl    set_edited
    ldr   x0, [x28, #G_TV]
    msg   "hasMarkedText"                // an input method is composing: leave its text alone
    tbnz  w0, #0, 9f
    ldr   x9, [x28, #G_COST]
    movz  x10, #0x0900
    movk  x10, #0x3d, lsl #16            // 4 ms
    cmp   x9, x10
    b.hi  1f
    bl    app_refresh
    RETN
1:  ldr   w9, [x28, #G_LATE]             // push the pending refresh back
    cbz   w9, 2f
    cls   x0, NSObject
    ldr   x2, [x28, #G_CTL]
    selr  x3, "refreshLate:"
    mov   x4, #0
    msg   "cancelPreviousPerformRequestsWithTarget:selector:object:"
2:  mov   w9, #1
    str   w9, [x28, #G_LATE]
    selr  x0, "refreshLate:"
    dbl   d0, 0.08
    bl    later
9:  RETN

FN m_late
    str   wzr, [x28, #G_LATE]
    bl    app_refresh
    RETN

FN m_changed                             // textDidChange:
    bl    changed
    RETN

// textStorage:didProcessEditing:range:changeInLength: keeps G_CUR in step with the characters
FN m_processed, 16
    tbz   w3, #1, 9f                     // attributes only
    mov   x19, x4                        // location
    mov   x20, x5                        // new length
    add   x9, x4, x5                     // new end
    sub   x10, x9, x6                    // old end
    mov   x11, #-1                       // the caret is where the edit put it, not where a jump did
    str   x11, [x28, #G_LANDED]
    add   x11, x9, #1
    str   x11, [x28, #G_EDITAT]
    ldr   w11, [x28, #G_EDITWAY]
    cbz   w11, 5f
    str   xzr, [x28, #G_BACK]
    str   wzr, [x28, #G_EDITWAY]
5:  ldr   x11, [x28, #G_BACK]            // the way back moves with its text; if that went away: to where it was
    cbz   x11, 4f
    sub   x12, x11, #1
    add   x13, x11, x6
    add   x14, x4, #1
    cmp   x12, x10
    csel  x13, x13, x14, hs
    cmp   x12, x4
    csel  x13, x13, x11, hs
    str   x13, [x28, #G_BACK]
4:
    ldr   w11, [x28, #G_DIRTY]
    cbz   w11, 3f
    ldp   x12, x13, [x28, #G_EDAT]       // join it with the edits before it
    ldr   x14, [x28, #G_EDOLD]
    cmp   x4, x12
    csel  x4, x4, x12, lo
    cmp   x10, x13
    csel  x9, x10, x13, hi               // the end of both, before this edit
    sub   x10, x9, x13
    add   x10, x10, x14
    add   x9, x9, x6
3:  stp   x4, x9, [x28, #G_EDAT]
    str   x10, [x28, #G_EDOLD]
    mov   x4, x19
    mov   w9, #1
    str   w9, [x28, #G_DIRTY]
    str   wzr, [x28, #G_DISCARD]         // "Don't Save" was said of the text before this edit
    ldr   x21, [x28, #G_CUR]
    ldr   x22, [x28, #G_CURLEN]
    add   x23, x22, x6
    str   x23, [x28, #G_CURLEN]
    add   x0, x21, x4
    add   x0, x0, x5                     // tail: new place
    sub   x9, x5, x6                     // old length
    add   x9, x4, x9
    add   x1, x21, x9
    subs  x2, x22, x9
    b.le  1f
    cbz   x6, 1f
    bl    _memmove
1:  mov   w22, #STYLE_UNKNOWN
    cbz   x20, 9f
    cbz   x19, 2f                        // typed text takes the look of the character before it: if so, say so, and the
    add   x9, x21, x19                   // refresh need not lay the paragraph out a second time
    ldurb w23, [x9, #-1]
    cmp   w23, #STYLE_UNKNOWN
    b.eq  2f
    ldr   x0, [x28, #G_ST]
    mov   x2, x19
    mov   x3, sp
    msg   "attributesAtIndex:effectiveRange:"
    mov   x24, x0
    ldp   x9, x10, [sp]
    add   x9, x9, x10
    add   x10, x19, x20
    cmp   x9, x10
    b.lo  2f
    mov   w0, w23
    bl    attr
    mov   x2, x0
    mov   x0, x24
    msg   "isEqualToDictionary:"
    tst   w0, #1
    csel  w22, w23, w22, ne
2:  add   x0, x21, x19
    mov   w1, w22
    mov   x2, x20
    bl    _memset
9:  RETN

// ================================================================ outline

// outline(): entries from the lines in G_TOC; the table reloads only when a title or level changed
FN outline
    ldr   x19, [x28, #G_TOC]
    ldr   x20, [x28, #G_TOC + A_CUR]
    ldr   x21, [x28, #G_ENT]
    mov   x22, #0                        // entries
    movz  x23, #0x2325                   // FNV-1a over levels and titles
    movk  x23, #0x8422, lsl #16
    movk  x23, #0x9ce4, lsl #32
    movk  x23, #0xcbf2, lsl #48
    movz  x24, #0x01b3
    movk  x24, #0x100, lsl #32
1:  cmp   x19, x20
    b.hs  5f
    mov   x0, x19
    bl    dec
    str   w0, [x21]
    eor   x23, x23, x0
    mul   x23, x23, x24
    mov   x0, x1
    bl    dec
    str   w0, [x21, #4]
    mov   x0, x1
    bl    dec                            // to
    mov   x0, x1
    bl    dec                            // line
    mov   x19, x1
    str   x19, [x21, #8]
2:  cmp   x19, x20
    b.hs  3f
    ldrb  w9, [x19]
    add   x19, x19, #1
    eor   x23, x23, x9
    mul   x23, x23, x24
    cmp   w9, #10
    b.ne  2b
    sub   x9, x19, #1
    b     4f
3:  mov   x9, x19
4:  ldr   x10, [x21, #8]
    sub   x9, x9, x10
    str   x9, [x21, #16]
    add   x21, x21, #24
    add   x22, x22, #1
    b     1b
5:  ldr   x9, [x28, #G_NTOC]
    ldr   x10, [x28, #G_TOCHASH]
    str   x22, [x28, #G_NTOC]
    str   x23, [x28, #G_TOCHASH]
    cmp   x9, x22
    ccmp  x10, x23, #0, eq
    b.eq  9f
    mov   w9, #1
    str   w9, [x28, #G_QUIET]
    ldr   x0, [x28, #G_TABLE]
    msg   "reloadData"
    str   wzr, [x28, #G_QUIET]
    ldr   x0, [x28, #G_NOHEAD]
    cmp   x22, #0
    cset  w2, ne
    msg   "setHidden:"
    ldr   x9, [x28, #G_PATH]             // no file yet: the window has the name that a save would suggest
    ldr   w10, [x28, #G_HOLD]
    orr   x9, x9, x10
    cbnz  x9, 9f
    bl    q_heading
    msg   "stringByDeletingPathExtension"
    mov   x2, x0
    ldr   x0, [x28, #G_WIN]
    msg   "setTitle:"
9:  RETN

// here(x0 caret byte) -> x0 index of the heading that holds it, or -1
here:
    LA    x8, _app_G
    ldr   x9, [x8, #G_ENT]
    ldr   x10, [x8, #G_NTOC]
    mov   x11, #0                        // first entry with from > caret, by halving
1:  cmp   x11, x10
    b.hs  3f
    add   x12, x11, x10
    lsr   x12, x12, #1
    add   x13, x12, x12, lsl #1
    add   x13, x9, x13, lsl #3
    ldr   w14, [x13, #4]
    cmp   x14, x0
    b.hi  2f
    add   x11, x12, #1
    b     1b
2:  mov   x10, x12
    b     1b
3:  sub   x0, x11, #1
    ret

FN m_rows                                // numberOfRowsInTableView:
    ldr   x0, [x28, #G_NTOC]
    RETN

// unref(x0 bytes, x1 len, x2 dst) -> x0 dst, x1 len: a title of HTML or XML with its character references decoded. The result
// is never longer. What is no reference stays as it is. Leaf.
unref:
    add   x1, x0, x1                     // end
    mov   x3, x2
1:  cmp   x0, x1
    b.hs  9f
    ldrb  w9, [x0], #1
    cmp   w9, #'&'
    b.eq  2f
11: strb  w9, [x3], #1
    b     1b
2:  mov   x4, x0                         // after the &
    cmp   x4, x1
    b.hs  11b
    ldrb  w10, [x4]
    cmp   w10, #'#'
    b.eq  4f
    mov   x11, #0                        // a name: up to 5 bytes with its semicolon
    mov   x12, #0
3:  cmp   x4, x1
    b.hs  11b
    ldrb  w10, [x4], #1
    lsl   x13, x10, x12
    orr   x11, x11, x13
    add   x12, x12, #8
    cmp   w10, #';'
    b.eq  31f
    cmp   x12, #40
    b.lo  3b
    b     11b
31: LA    x13, refnames
32: ldp   x14, x15, [x13], #16
    cbz   x14, 11b
    cmp   x14, x11
    b.ne  32b
    b     7f
4:  add   x4, x4, #1                     // a number
    mov   x15, #0
    mov   w11, #10
    cmp   x4, x1
    b.hs  11b
    ldrb  w10, [x4]
    orr   w10, w10, #0x20
    cmp   w10, #'x'
    b.ne  5f
    mov   w11, #16
    add   x4, x4, #1
5:  mov   x12, x4                        // first digit
6:  cmp   x4, x1
    b.hs  11b
    ldrb  w10, [x4], #1
    cmp   w10, #';'
    b.eq  61f
    sub   w13, w10, #'0'
    cmp   w13, #10
    b.lo  62f
    orr   w13, w10, #0x20
    sub   w13, w13, #'a' - 10
    cmp   w13, #10
    b.lo  11b
62: cmp   w13, w11
    b.hs  11b
    madd  x15, x15, x11, x13
    lsr   x13, x15, #21                  // past the last character: no reference
    cbnz  x13, 11b
    b     6b
61: sub   x13, x4, #1
    cmp   x13, x12                       // no digit
    b.eq  11b
    cbz   x15, 11b
    lsr   x13, x15, #11
    cmp   x13, #27                       // half of a surrogate pair
    b.eq  11b
    lsr   x13, x15, #16
    cmp   x13, #16
    b.hi  11b
    mov   w13, #' '
    cmp   x15, #0x20                     // a line end or a control character
    csel  x15, x13, x15, lo
    sub   x12, x15, #0x7f
    cmp   x12, #0x21
    csel  x15, x13, x15, lo
7:  mov   x0, x4
    cmp   x15, #0x80
    b.hs  71f
    strb  w15, [x3], #1
    b     1b
71: cmp   x15, #0x800
    b.hs  72f
    lsr   w9, w15, #6
    orr   w9, w9, #0xc0
    b     75f
72: lsr   w10, w15, #16
    cbnz  w10, 73f
    lsr   w9, w15, #12
    orr   w9, w9, #0xe0
    b     74f
73: lsr   w9, w15, #18
    orr   w9, w9, #0xf0
    strb  w9, [x3], #1
    ubfx  w9, w15, #12, #6
    orr   w9, w9, #0x80
74: strb  w9, [x3], #1
    ubfx  w9, w15, #6, #6
    orr   w9, w9, #0x80
75: strb  w9, [x3], #1
    and   w9, w15, #63
    orr   w9, w9, #0x80
    strb  w9, [x3], #1
    b     1b
9:  mov   x0, x2
    sub   x1, x3, x2
    ret
    .const
    .p2align 3
refnames: .quad 0x3b706d61, '&', 0x3b746c, '<', 0x3b7467, '>', 0x3b746f7571, '"', 0x3b736f7061, 39, 0x3b7073626e, 0xa0, 0, 0
.text

FN m_cell, 304                           // tableView:viewForTableColumn:row:
    mov   x19, x2
    mov   x20, x4
    mov   x21, x0
    ldr   x9, [x28, #G_NTOC]
    cmp   x20, x9
    b.hs  8f
    ns    x2, "heading"
    mov   x3, x21
    mov   x0, x19
    msg   "makeViewWithIdentifier:owner:"
    cbnz  x0, 1f
    cls   x0, NSTableCellView
    bl    _objc_alloc
    rect  0, 0, 180, 24
    msg   "initWithFrame:"
    bl    _objc_autorelease
    mov   x22, x0
    ns    x2, "heading"
    msg   "setIdentifier:"
    cls   x0, NSTextField
    ns    x2, ""
    msg   "labelWithString:"
    mov   x23, x0
    mov   x2, #4                         // truncate the tail
    msg   "setLineBreakMode:"
    mov   x0, x23
    mov   x2, #2                         // width follows
    msg   "setAutoresizingMask:"
    mov   x0, x22
    mov   x2, x23
    msg   "addSubview:"
    mov   x0, x22
    mov   x2, x23
    msg   "setTextField:"
    mov   x0, x22
1:  mov   x22, x0
    msg   "textField"
    mov   x23, x0
    add   x9, x20, x20, lsl #1
    ldr   x10, [x28, #G_ENT]
    add   x24, x10, x9, lsl #3           // entry
    ldp   x0, x1, [x24, #8]
    cmp   x1, #300                       // long titles: cut at a character boundary, the row truncates anyway
    b.ls  3f
    mov   x1, #300
2:  ldrb  w9, [x0, x1]
    and   w9, w9, #0xc0
    cmp   w9, #0x80
    b.ne  3f
    sub   x1, x1, #1
    b     2b
3:  ldr   w9, [x28, #G_KIND]
    cmp   w9, #FT_XML
    ccmp  w9, #FT_HTML, #4, ne
    b.ne  31f
    mov   x2, sp
    bl    unref
31: bl    nsutf
    cbz   x0, 4f
    bl    _objc_autorelease
    mov   x25, x0
    mov   x2, x0
    mov   x0, x23
    msg   "setStringValue:"
    mov   x0, x22
    mov   x2, x25
    msg   "setToolTip:"
4:  ldr   w26, [x24]                     // level
    cls   x0, NSFont
    dbl   d0, 12.5
    fmov  d1, xzr
    cmp   w26, #1
    b.ne  5f
    dbl   d1, 0.23                       // medium
5:  msg   "systemFontOfSize:weight:"
    mov   x2, x0
    mov   x0, x23
    msg   "setFont:"
    LA    x0, c_text
    LA    x9, c_quote
    cmp   w26, #2
    csel  x0, x0, x9, ls
    bl    color
    mov   x2, x0
    mov   x0, x23
    msg   "setTextColor:"
    mov   x0, x22
    msg   "bounds"
    sub   w9, w26, #1
    mov   w10, #12
    mul   w9, w9, w10
    scvtf d0, w9
    fsub  d2, d2, d0
    fmov  d1, #4.0
    fmov  d3, #16.0
    mov   x0, x23
    msg   "setFrame:"
    mov   x0, x22
    RETN
8:  mov   x0, #0
    RETN

FN m_side                                // tableViewSelectionDidChange:
    ldr   w9, [x28, #G_QUIET]
    cbnz  w9, 9f
    ldr   x0, [x28, #G_TABLE]
    msg   "selectedRow"
    bl    app_jump
9:  RETN

FN m_click                               // outlineClick:, also for a click on the selected row
    ldr   x0, [x28, #G_TABLE]
    msg   "clickedRow"
    tbnz  x0, #63, 9f
    bl    app_jump
    ldr   w9, [x28, #G_READER]
    cbnz  w9, 9f
    ldr   x0, [x28, #G_WIN]
    ldr   x2, [x28, #G_TV]
    msg   "makeFirstResponder:"
9:  RETN

// app_jump(x0 row): caret to that heading, heading near the top of the window. The reader view scrolls there itself, if it can.
FN app_jump
    ldr   w9, [x28, #G_DIRTY]            // offsets must be of the text on screen
    cbz   w9, 1f
    mov   x19, x0
    bl    app_refresh
    mov   x0, x19
1:  ldr   x9, [x28, #G_NTOC]
    cmp   x0, x9
    b.hs  9f
    mov   x19, x0
    ldr   w9, [x28, #G_READER]
    cbz   w9, 2f
    bl    view_jump
    cbnz  w0, 9f
    bl    app_unread                     // else back to the source first
2:
    mov   x0, x19
    add   x9, x0, x0, lsl #1
    ldr   x10, [x28, #G_ENT]
    add   x9, x10, x9, lsl #3
    ldr   w1, [x9, #4]
    ldr   x0, [x28, #G_TEXT]
    bl    app_b2u
    mov   x19, x0
    bl    r_note
    mov   x2, x19
    mov   x3, #0
    ldr   x0, [x28, #G_TV]
    msg   "setSelectedRange:"
    mov   x2, x19
    mov   x3, #0
    ldr   x0, [x28, #G_TV]
    msg   "scrollRangeToVisible:"
    bl    visible                        // give this part its real heights before measuring
    mov   x2, #-1
    bl    restyle
    mov   x2, x19
    mov   x3, #1
    ldr   x9, [x28, #G_CURLEN]
    cmp   x19, x9
    cset  x3, lo
    mov   x4, #0
    ldr   x0, [x28, #G_LM]
    msg   "glyphRangeForCharacterRange:actualCharacterRange:"
    mov   x2, x0
    mov   x3, x1
    ldr   x4, [x28, #G_TC]
    ldr   x0, [x28, #G_LM]
    msg   "boundingRectForGlyphRange:inTextContainer:"
    fmov  x20, d1
    ldr   x0, [x28, #G_TV]
    msg   "textContainerOrigin"
    fmov  d0, x20
    fadd  d1, d1, d0
    dbl   d0, 18.0
    fsub  d1, d1, d0
    fmov  d0, xzr
    fmaxnm d1, d1, d0
    ldr   x0, [x28, #G_TV]
    msg   "scrollPoint:"
    bl    visible
    mov   x2, #-1
    bl    restyle
9:  RETN

// ================================================================ status line

// caret() -> x0 byte offset of the selection start in G_TEXT, x1 selected units
FN caret
    ldr   x0, [x28, #G_TV]
    msg   "selectedRange"
    mov   x19, x1
    mov   x2, x0
    ldr   x0, [x28, #G_TEXT]
    ldr   x1, [x28, #G_LEN]
    bl    app_u2b
    mov   x1, x19
    RETN

.set PATH_SHOWN, 90
FN status, 256
    ldr   w9, [x28, #G_DIRTY]
    cbnz  w9, 9f                         // the delayed refresh calls again
    bl    caret
    mov   x19, x0
    mov   x20, x1
    ldr   x21, [x28, #G_TEXT]
    mov   x0, x21
    mov   x1, x19
    bl    newlines
    add   x22, x0, #1                    // line
    mov   x9, x19                        // back to the start of the line
1:  cbz   x9, 2f
    sub   x10, x9, #1
    ldrb  w11, [x21, x10]
    cmp   w11, #10
    b.eq  2f
    mov   x9, x10
    b     1b
2:  add   x0, x21, x9
    sub   x1, x19, x9
    bl    scalars
    add   x23, x0, #1                    // column
    stp   x22, x23, [sp]
    cbz   x20, 3f
    ldr   x0, [x28, #G_TV]               // selected characters
    msg   "selectedRange"
    add   x2, x0, x1
    mov   x0, x21
    ldr   x1, [x28, #G_LEN]
    bl    app_u2b
    sub   x24, x0, x19
    add   x0, x21, x19
    mov   x1, x24
    bl    scalars
    str   x0, [sp, #16]
    add   x0, x21, x19
    sub   x1, x24, #1                    // an LF at the end begins no line
    bl    newlines
    add   x9, x0, #1
    str   x9, [sp, #24]
    cstr  x2, "Line %llu, Column %llu  (%llu selected)"
    cstr  x9, "Line %llu, Column %llu  (%llu selected in %llu lines)"
    cmp   x0, #0
    csel  x2, x2, x9, eq
    add   x0, sp, #64
    mov   x1, #190
    bl    _snprintf
    b     4f
3:  add   x0, sp, #64
    mov   x1, #190
    cstr  x2, "Line %llu, Column %llu"
    bl    _snprintf
4:  ldr   w9, [x28, #G_KIND]             // plain text loses nothing
    cmp   w9, #FT_TEXT
    b.eq  41f
    ldr   x9, [x28, #G_LEN]
    ldr   x10, [x28, #G_MAX]
    cmp   x9, x10
    b.ls  41f
    add   x0, sp, #64
    cstr  x1, "   No highlighting, outline or format over 256 MiB"
    mov   x2, #190
    bl    _strlcat
41: ldr   w9, [x28, #G_LOCKED]
    ldr   x10, [x28, #G_PATH]            // a new document has none
    cbz   w9, 411f
    cbz   x10, 411f
    add   x0, sp, #64
    cstr  x1, "   Read-only file"
    mov   x2, #190
    bl    _strlcat
411: ldr  x9, [x28, #G_RDERR]
    cbz   x9, 42f
    str   x9, [sp]
    add   x0, sp, #64
    mov   x1, #190
    cstr  x2, "No reader view: %s"
    bl    _snprintf
42: ldr   w9, [x28, #G_READER]
    cbz   w9, 5f
    add   x0, sp, #64
    cstr  x1, "Reader view, read only"
    mov   x2, #190
    bl    _strlcpy
    bl    tree_path                      // the tree: where the selected row is, at least the end of it
    cbz   x0, 5f
    add   x10, x0, x1
    mov   x2, x1
    add   x9, sp, #64
    cmp   x1, #PATH_SHOWN
    b.ls  44f
    mov   x2, #PATH_SHOWN
    sub   x11, x10, #PATH_SHOWN
43: ldrb  w12, [x11]                     // not inside a character
    and   w12, w12, #0xc0
    cmp   w12, #0x80
    b.ne  431f
    add   x11, x11, #1
    sub   x2, x2, #1
    b     43b
431: mov  x0, x11
    mov   w12, #0x80e2                   // U+2026
    strh  w12, [x9], #2
    mov   w12, #0xa6
    strb  w12, [x9], #1
44: mov   x1, x0
    mov   x0, x9
    strb  wzr, [x0, x2]
    bl    _memcpy
5:  add   x0, sp, #64
    bl    nsc
    cbnz  x0, 51f                        // a reason cut inside a character is no UTF-8
    ns    x0, "No reader view"
51: mov   x20, x0
    mov   x2, x0
    ldr   x0, [x28, #G_SLEFT]
    msg   "setStringValue:"
    ldr   x9, [x28, #G_RDERR]            // a reason can be longer than the line
    cmp   x9, #0
    csel  x2, x20, xzr, ne
    ldr   x0, [x28, #G_SLEFT]
    msg   "setToolTip:"
    bl    foot
    ldr   w9, [x28, #G_READER]           // the caret is not to be seen: the row that was clicked stays
    cbnz  w9, 9f
    ldr   x9, [x28, #G_NTOC]             // the outline follows the caret
    cbz   x9, 9f
    mov   x0, x19
    bl    here
    mov   x20, x0
    ldr   x0, [x28, #G_TABLE]
    msg   "selectedRow"
    cmp   x0, x20
    b.eq  9f
    mov   w9, #1
    str   w9, [x28, #G_QUIET]
    tbnz  x20, #63, 5f
    cls   x0, NSIndexSet
    mov   x2, x20
    msg   "indexSetWithIndex:"
    mov   x2, x0
    mov   w3, #0
    ldr   x0, [x28, #G_TABLE]
    msg   "selectRowIndexes:byExtendingSelection:"
    ldr   x0, [x28, #G_TABLE]
    mov   x2, x20
    msg   "scrollRowToVisible:"
    b     6f
5:  ldr   x0, [x28, #G_TABLE]
    mov   x2, #0
    msg   "deselectAll:"
6:  str   wzr, [x28, #G_QUIET]
9:  RETN

// foot(): right end of the status line: kind, length, line ends, and the button if the kind has two views. In a narrow window
// the left text and the button come first: the length goes, then the line ends, then the kind.
.set FT_BTN, 90                          // width of the button
FN foot, 240
    ldr   x0, [x28, #G_SLEFT]
    msg   "intrinsicContentSize"
    fmov  d4, #5.0                       // AppKit cuts a text that has just the size it gives
    fadd  d0, d0, d4
    str   d0, [sp, #40]
    mov   w19, #0
Lftagain:
    ldr   w9, [x28, #G_KIND]
    LA    x10, kindnames
    ldr   x9, [x10, x9, lsl #3]
    ldr   x10, [x28, #G_CHARS]
    cstr  x11, "s"
    cstr  x12, ""
    cmp   x10, #1
    csel  x11, x12, x11, eq
    LA    x12, eolnames
    ldr   x13, [x28, #G_EOL]
    add   x12, x12, x13, lsl #3
    stp   x9, x10, [sp]
    stp   x11, x12, [sp, #16]
    add   x0, sp, #48
    mov   x1, #190
    cstr  x2, "%s     %llu character%s     %s"
    cbz   w19, 2f
    ldr   x9, [sp, #24]                  // the line ends
    str   x9, [sp, #8]
    cstr  x2, "%s     %s"
    cmp   w19, #2
    b.lo  2f
    cstr  x2, "%s"
    b.eq  2f
    cstr  x2, ""
2:  bl    _snprintf
    add   x0, sp, #48
    bl    nsc
    mov   x2, x0
    ldr   x0, [x28, #G_SRIGHT]
    msg   "setStringValue:"
    ldr   x0, [x28, #G_SRIGHT]           // the left text gets what the right end leaves, and is cut there
    msg   "intrinsicContentSize"
    frintp d0, d0
    fmov  d4, #5.0
    fadd  d0, d0, d4
    str   d0, [sp]
    ldr   x0, [x28, #G_SRIGHT]
    msg   "superview"
    msg   "bounds"
    fmov  d4, #18.0
    fsub  d2, d2, d4                     // right edge
    str   d2, [sp, #8]
    ldr   w9, [x28, #G_HASV]
    cbz   w9, 1f
    mov   w9, #FT_BTN
    ucvtf d3, w9
    fsub  d0, d2, d3
    fmov  d1, #4.0
    fmov  d2, d3
    fmov  d3, #20.0
    ldr   x0, [x28, #G_VBTN]
    msg   "setFrame:"
    ldr   d2, [sp, #8]
    mov   w9, #FT_BTN + 12
    ucvtf d3, w9
    fsub  d2, d2, d3
1:  ldr   d4, [sp]
    fsub  d0, d2, d4
    str   d0, [sp, #8]
    fmov  d1, #7.0
    fmov  d2, d4
    fmov  d3, #14.0
    ldr   x0, [x28, #G_SRIGHT]
    msg   "setFrame:"
    ldr   d2, [sp, #8]
    dbl   d4, 34.0                       // margin and gap
    fsub  d2, d2, d4
    ldr   d4, [sp, #40]
    fcmp  d2, d4
    b.ge  3f
    add   w19, w19, #1
    cmp   w19, #4
    b.lo  Lftagain
3:  fmov  d0, xzr
    fmaxnm d2, d2, d0
    fmov  d0, #18.0
    fmov  d1, #7.0
    fmov  d3, #14.0
    ldr   x0, [x28, #G_SLEFT]
    msg   "setFrame:"
    RETN

    .const
eolnames: .asciz "LF"
    .p2align 3
    .asciz "LF"
    .p2align 3
    .asciz "CRLF"
    .p2align 3
    .asciz "CR"
    .p2align 3
.macro CNAMES label, a, b, c, d, e, f    // C strings by file kind
    .section __TEXT,__cstring,cstring_literals
Lk0\@: .asciz "\a"
Lk1\@: .asciz "\b"
Lk2\@: .asciz "\c"
Lk3\@: .asciz "\d"
Lk4\@: .asciz "\e"
Lk5\@: .asciz "\f"
    .section __DATA,__const
    .p2align 3
\label: .quad Lk0\@, Lk1\@, Lk2\@, Lk3\@, Lk4\@, Lk5\@
.endm
CNAMES kindnames, "Markdown", "Plain text", "JSON", "XML", "HTML", "CSV"
CNAMES nohead, "No headings", "No outline for plain text", "No keys", "No elements", "No headings", "No outline for tables"
.text

FN m_selected                            // textViewDidChangeSelection:
    ldr   x9, [x28, #G_SRIGHT]
    cbz   x9, 9f
    str   xzr, [x28, #G_RDERR]
    bl    status
9:  RETN

// ================================================================ file kinds and the reader view

// set_kind(w0 FT_*): what the window shows around the text. The text itself: base, then app_refresh.
FN set_kind
    mov   w19, w0
    str   w0, [x28, #G_KIND]
    str   xzr, [x28, #G_RDERR]
    mov   w0, #0
    cbz   w19, 1f
    mov   w0, w19
    bl    view_has
    cmp   w0, #0
    cset  w0, ne
1:  str   w0, [x28, #G_HASV]
    LA    x9, nohead
    ldr   x0, [x9, x19, lsl #3]
    bl    nsc
    mov   x2, x0
    ldr   x0, [x28, #G_NOHEAD]
    msg   "setStringValue:"
    mov   w0, #0                         // the look of text typed into an empty document
    bl    attr
    mov   x2, x0
    ldr   x0, [x28, #G_TV]
    msg   "setTypingAttributes:"
    bl    has_outline
    ldr   w9, [x28, #G_NOSIDE]
    bic   w0, w0, w9
    bl    app_side
    bl    vbtn
    RETN

// has_outline() -> w0. Leaf.
has_outline:
    LA    x8, _app_G
    ldr   w9, [x8, #G_KIND]
    mov   w10, #(1<<FT_MD | 1<<FT_JSON | 1<<FT_XML | 1<<FT_HTML)
    lsr   w0, w10, w9
    and   w0, w0, #1
    ret

// app_side(w0 1 show, 0 hide): the outline pane
FN app_side
    eor   w19, w0, #1
    ldr   x0, [x28, #G_SIDE]
    msg   "isHidden"
    and   w0, w0, #1
    cmp   w0, w19
    b.eq  9f
    mov   w2, w19
    ldr   x0, [x28, #G_SIDE]
    msg   "setHidden:"
    ldr   x0, [x28, #G_SPLIT]
    msg   "adjustSubviews"
    ldr   w9, [x28, #G_DIRTY]
    cbnz  w9, 9f
    bl    foot                           // the pane has a new width
9:  RETN

// vbtn(): the button names the view that it leads to
FN vbtn
    ldr   w9, [x28, #G_HASV]
    eor   w2, w9, #1
    ldr   x0, [x28, #G_VBTN]
    msg   "setHidden:"
    ns    x2, "Show Reader"
    ns    x9, "Show Source"
    ldr   w10, [x28, #G_READER]
    cmp   w10, #0
    csel  x2, x2, x9, eq
    ldr   x0, [x28, #G_VBTN]
    msg   "setTitle:"
    RETN

// app_reader() -> w0 1 if the reader view is on now, 0 if the source stays; the status line says why
FN app_reader
    mov   w0, #1
    ldr   w9, [x28, #G_READER]
    cbnz  w9, 9f
    mov   w0, #0
    ldr   w9, [x28, #G_HASV]
    cbz   w9, 9f
    ldr   x0, [x28, #G_TV]
    msg   "hasMarkedText"                // an input method is composing: its text becomes part of the document
    tbz   w0, #0, 1f
    ldr   x0, [x28, #G_TV]
    msg   "unmarkText"
1:  ldr   w9, [x28, #G_DIRTY]            // a save may have synced the text without a new outline
    ldr   w10, [x28, #G_LATE]
    orr   w9, w9, w10
    cbz   w9, 2f
    bl    app_refresh
2:  bl    app_sync
    ldr   x0, [x28, #G_TV]
    msg   "breakUndoCoalescing"
    ldr   w9, [x28, #G_SHORT]
    cstr  x19, "the text is too long"
    cbnz  w9, 8f
    ldr   w20, [x28, #G_FINDON]          // the view covers the text, not the find bar
    cbz   w20, 3f
    ldr   w9, [x28, #G_REPON]
    add   w20, w20, w9                   // what `bar` takes to bring it back
    mov   w0, #0
    bl    bar
    bl    find_paint
3:  bl    view_show
    cbz   w0, 7f
    mov   w9, #1
    str   w9, [x28, #G_READER]
    str   xzr, [x28, #G_RDERR]
    ldr   x0, [x28, #G_TV]               // the hidden text takes no key, paste or drop
    mov   w2, #0
    msg   "setEditable:"
    bl    vbtn
    bl    tree_enter
    bl    status
    mov   w0, #1
9:  RETN
7:  bl    view_error
    mov   x19, x0
    cstr  x9, "it could not be built"
    cmp   x19, #0
    csel  x19, x19, x9, ne
    cbz   w20, 8f
    mov   w0, w20
    bl    bar
    bl    find_paint
8:  str   x19, [x28, #G_RDERR]
    bl    status
    mov   w0, #0
    RETN

.set LONG_LINE, 100 << 10                // a longer line makes AppKit slow: the reader view first, if there is one

// app_unread(): back to the source, if the reader view is on
FN app_unread
    ldr   w9, [x28, #G_READER]
    cbz   w9, 9f
    bl    tree_leave
    mov   x19, x0
    ldr   w9, [x28, #G_OWED]             // fonts first: the text view lays out as soon as it is seen
    cbz   w9, 1f
    bl    base
    mov   w9, #2
    str   w9, [x28, #G_OWED]
1:  str   wzr, [x28, #G_READER]
    ldr   x0, [x28, #G_TV]
    mov   w2, #1
    msg   "setEditable:"
    bl    view_hide
    bl    vbtn
    ldr   w9, [x28, #G_HOLD]             // app_load has a new text on the way
    cbnz  w9, 2f
    bl    reveal
    tbnz  x19, #63, 2f
    ldr   x0, [x28, #G_TEXT]             // the row that was selected in the tree
    mov   x1, x19
    bl    app_b2u
    mov   x19, x0
    mov   x1, #0
    bl    choose
    ldr   x0, [x28, #G_TEXT]
    ldr   x1, [x28, #G_LEN]
    bl    longest
    cmp   x0, #LONG_LINE                 // to scroll in such a line, AppKit needs seconds
    b.hi  2f
    ldr   x0, [x28, #G_TV]
    mov   x2, x19
    mov   x3, #0
    msg   "scrollRangeToVisible:"
2:  bl    status
9:  RETN

FN m_reader                              // readerView:
    ldr   w9, [x28, #G_READER]
    cbnz  w9, 1f
    bl    app_reader
    RETN
1:  bl    app_unread
    RETN

FN m_undoer                              // windowWillReturnUndoManager: undo must not change a text that nobody sees
    ldr   x0, [x28, #G_UNDO]
    ldr   x9, [x28, #G_UNDO0]
    ldr   w10, [x28, #G_READER]
    cmp   w10, #0
    csel  x0, x0, x9, eq
    RETN

FN m_valid                               // validateMenuItem:
    mov   x19, x2
    mov   x0, x2
    msg   "action"
    mov   x20, x0
    ldr   w21, [x28, #G_READER]
    selr  x9, "format:"
    cmp   x20, x9
    b.ne  1f
    ldr   w9, [x28, #G_KIND]
    cmp   w9, #FT_MD
    cset  w0, eq
    RETN
1:  selr  x9, "readerView:"
    cmp   x20, x9
    b.ne  2f
    mov   x0, x19
    mov   x2, x21
    msg   "setState:"
    ldr   w0, [x28, #G_HASV]
    RETN
2:  mov   x0, x19
    mov   x1, x20
    bl    tree_valid
    tbz   w0, #31, 3f
    mov   x0, x19
    mov   x1, x20
    bl    q_valid
3:  RETN

// ================================================================ formatting

// app_format(w0 kind): the engine writes the new text; the storage gets only the part that differs, as one undo step
.globl app_format
FN app_format, 32
    mov   w19, w0
    ldr   w9, [x28, #G_KIND]             // markdown only
    ldr   w10, [x28, #G_READER]
    orr   w9, w9, w10
    cbnz  w9, 11f
    ldr   x0, [x28, #G_TV]
    msg   "hasMarkedText"                // an input method is composing: its range must not move
    tbnz  w0, #0, 11f
    bl    app_sync
    ldr   x9, [x28, #G_LEN]
    ldr   x10, [x28, #G_MAX]
    cmp   x9, x10
    b.hi  11f
    ldr   x0, [x28, #G_TV]
    msg   "breakUndoCoalescing"
    ldr   x0, [x28, #G_TV]
    msg   "selectedRange"
    mov   x20, x0
    add   x21, x0, x1
    cmp   w19, #F_CODE
    ccmp  x1, #0, #0, ls
    b.ne  13f
    mov   w1, w19
    bl    q_word                         // caret inside a word: the word, not marks in the middle of it
    mov   x20, x0
    add   x21, x0, x1
    cbnz  x1, 13f
    mov   w1, w19
    bl    q_empty
    cbnz  w0, 10f
13: ldr   x0, [x28, #G_TEXT]
    ldr   x1, [x28, #G_LEN]
    mov   x2, x20
    bl    app_u2b
    mov   x20, x0
    ldr   x0, [x28, #G_TEXT]
    ldr   x1, [x28, #G_LEN]
    mov   x2, x21
    bl    app_u2b
    mov   x1, x0
    mov   x0, x20
    cmp   w19, #F_CODE
    b.hi  14f
    mov   w2, w19
    bl    q_trim                         // marks with a blank or a line end inside do not work
14: mov   x4, x1
    mov   x3, x0
    add   x5, x28, #G_OUT
    add   x6, x28, #G_NODE
    add   x7, x28, #G_SCR
    ldr   x9, [x5]
    str   x9, [x5, #A_CUR]
    ldr   x9, [x6]
    str   x9, [x6, #A_CUR]
    ldr   x9, [x7]
    str   x9, [x7, #A_CUR]
    ldr   x0, [x28, #G_TEXT]
    ldr   x1, [x28, #G_LEN]
    mov   w2, w19
    bl    _t_fmt
    cbz   w0, 1f
    bl    app_refresh                    // it parsed into G_NODE: those must be the nodes of the document again
11: ldr   w9, [x28, #G_TEST]
    cbnz  w9, 12f
    bl    _NSBeep
12: RETN
1:  ldr   x0, [x28, #G_OUT]
    bl    dec
    mov   x19, x0                        // anchor
    mov   x0, x1
    bl    dec
    mov   x20, x0                        // head
    mov   x21, x1                        // new text
    ldr   x9, [x28, #G_OUT + A_CUR]
    sub   x22, x9, x21                   // new length
    ldr   x23, [x28, #G_TEXT]
    ldr   x24, [x28, #G_LEN]
    mov   x0, x21                        // selection in units of the new text
    cmp   x19, x20
    csel  x1, x19, x20, ls
    csel  x20, x20, x19, ls
    bl    app_b2u
    mov   x19, x0
    mov   x0, x21
    mov   x1, x20
    bl    app_b2u
    sub   x20, x0, x19
    cmp   x22, x24
    csel  x9, x22, x24, ls               // shorter length
    mov   x25, #0                        // common prefix
21: add   x10, x25, #16
    cmp   x10, x9
    b.hi  2f
    ldr   q0, [x21, x25]
    ldr   q1, [x23, x25]
    cmeq  v0.16b, v0.16b, v1.16b
    uminv b0, v0.16b
    fmov  w11, s0
    cbz   w11, 2f
    mov   x25, x10
    b     21b
2:  cmp   x25, x9
    b.hs  3f
    ldrb  w10, [x21, x25]
    ldrb  w11, [x23, x25]
    cmp   w10, w11
    b.ne  3f
    add   x25, x25, #1
    b     2b
3:  cbz   x25, 5f                        // back to a character boundary in both
    ldrb  w10, [x21, x25]
    ldrb  w11, [x23, x25]
    cmp   x25, x22
    csel  w10, wzr, w10, hs              // the byte behind the new text is not text
    and   w10, w10, #0xc0
    and   w11, w11, #0xc0
    mov   w12, #0x80
    cmp   w10, w12
    ccmp  w11, w12, #4, ne
    b.ne  5f
    sub   x25, x25, #1
    b     3b
5:  sub   x9, x9, x25
    mov   x26, #0                        // common suffix
    add   x12, x21, x22
    add   x13, x23, x24
61: add   x10, x26, #16
    cmp   x10, x9
    b.hi  6f
    neg   x14, x10
    ldr   q0, [x12, x14]
    ldr   q1, [x13, x14]
    cmeq  v0.16b, v0.16b, v1.16b
    uminv b0, v0.16b
    fmov  w11, s0
    cbz   w11, 6f
    mov   x26, x10
    b     61b
6:  cmp   x26, x9
    b.hs  7f
    mvn   x14, x26
    ldrb  w10, [x12, x14]
    ldrb  w11, [x13, x14]
    cmp   w10, w11
    b.ne  7f
    add   x26, x26, #1
    b     6b
7:  cbz   x26, 8f                        // the suffix must start at a character
    neg   x14, x26
    ldrb  w10, [x13, x14]
    and   w10, w10, #0xc0
    cmp   w10, #0x80
    b.ne  8f
    sub   x26, x26, #1
    b     7b
8:  sub   x22, x22, x25
    sub   x22, x22, x26                  // new middle
    sub   x24, x24, x25
    sub   x24, x24, x26                  // old middle
    orr   x9, x22, x24
    cbz   x9, 15f
    mov   x0, x23
    mov   x1, x25
    bl    app_b2u
    mov   x27, x0
    add   x0, x23, x25
    mov   x1, x24
    bl    app_b2u
    mov   x24, x0
    add   x0, x21, x25
    mov   x1, x22
    bl    nsutf
    cbz   x0, 10f
    mov   x26, x0
    mov   x0, x27
    mov   x1, x24
    mov   x2, x26
    bl    replace
    mov   x0, x26
    bl    _CFRelease
    b     9f
15: bl    app_refresh                    // no change, so no other parse comes
9:  ldr   x0, [x28, #G_TV]
    mov   x2, x19
    mov   x3, x20
    msg   "setSelectedRange:"
    ldr   x0, [x28, #G_TV]
    mov   x2, x19
    mov   x3, x20
    msg   "scrollRangeToVisible:"
    ldr   x0, [x28, #G_TV]
    msg   "breakUndoCoalescing"
10: RETN

// replace(x0 location, x1 length, x2 NSString): an edit through the text view, so that undo knows it
FN replace
    mov   x19, x0
    mov   x20, x1
    mov   x21, x2
    mov   w9, #1
    str   w9, [x28, #G_OURS]
    mov   x2, x0
    mov   x3, x1
    mov   x4, x21
    ldr   x0, [x28, #G_TV]
    msg   "shouldChangeTextInRange:replacementString:"
    tbz   w0, #0, 9f
    ldr   x0, [x28, #G_ST]
    mov   x2, x19
    mov   x3, x20
    mov   x4, x21
    msg   "replaceCharactersInRange:withString:"
    ldr   x0, [x28, #G_TV]
    msg   "didChangeText"
9:  str   wzr, [x28, #G_OURS]
    RETN

FN m_format                              // format: the menu item's tag is the kind
    mov   x0, x2
    msg   "tag"
    bl    app_format
    RETN

// textView:shouldChangeTextInRange:replacementString: keeps CR out of the storage (pasted or dropped text)
FN m_should
    ldr   w9, [x28, #G_READER]           // nobody sees this text now
    cbnz  w9, 9f
    mov   x19, x3
    mov   x20, x4
    mov   x21, x5
    cbz   x21, 8f
    mov   x0, x19
    mov   x1, x20
    mov   x2, x21
    bl    q_surround
    cbnz  w0, 9f
    mov   x0, x19
    mov   x1, x20
    mov   x2, x21
    bl    q_nobreak
    cbnz  w0, 9f
    mov   x0, x21
    ns    x2, "\r"
    msg   "containsString:"
    tbz   w0, #0, 8f
    mov   x0, x21
    ns    x2, "\r\n"
    ns    x3, "\n"
    msg   "stringByReplacingOccurrencesOfString:withString:"
    ns    x2, "\r"
    ns    x3, "\n"
    msg   "stringByReplacingOccurrencesOfString:withString:"
    mov   x2, x0
    mov   x3, x19
    mov   x4, x20
    ldr   x0, [x28, #G_TV]
    msg   "insertText:replacementRange:"
    mov   w0, #0
    RETN
8:  mov   w0, #1
    RETN
9:  mov   w0, #0
    RETN

// ================================================================ find

// find_run(): matches of the field's text in G_TEXT, as UTF-16 ranges
FN find_run
    str   xzr, [x28, #G_NMAT]
    ldr   x0, [x28, #G_FFIELD]
    msg   "stringValue"
    msg   "UTF8String"
    cbz   x0, 9f
    mov   x19, x0
    bl    _strlen
    cbz   x0, 9f
    mov   x3, x0
    mov   x2, x19
    add   x4, x28, #G_FIND
    ldr   x9, [x4]
    str   x9, [x4, #A_CUR]
    ldr   x0, [x28, #G_TEXT]
    ldr   x1, [x28, #G_LEN]
    bl    _t_find
    ldr   x19, [x28, #G_FIND]
    ldr   x20, [x28, #G_FIND + A_CUR]
    ldr   x21, [x28, #G_MAT]
    ldr   x22, [x28, #G_TEXT]
    mov   x23, #0                        // byte reached
    mov   x24, #0                        // unit reached
1:  cmp   x19, x20
    b.hs  2f
    mov   x0, x19
    bl    dec
    mov   x19, x1
    sub   x1, x0, x23
    mov   x25, x0
    add   x0, x22, x23
    bl    app_b2u
    add   x24, x24, x0
    mov   x23, x25
    str   w24, [x21]
    mov   x0, x19
    bl    dec
    mov   x19, x1
    sub   x1, x0, x23
    mov   x25, x0
    add   x0, x22, x23
    bl    app_b2u
    add   x24, x24, x0
    mov   x23, x25
    str   w24, [x21, #4]
    add   x21, x21, #8
    b     1b
2:  ldr   x9, [x28, #G_MAT]
    sub   x9, x21, x9
    lsr   x9, x9, #3
    str   x9, [x28, #G_NMAT]
9:  RETN

// find_paint(): colour the matches that are on screen, and the count
FN find_paint, 96
    bl    quiet
    cbnz  w0, 9f
    ldr   w9, [x28, #G_MARKED]
    cbz   w9, 1f
    str   wzr, [x28, #G_MARKED]
    ext   x2, _NSBackgroundColorAttributeName
    mov   x3, #0
    ldr   x4, [x28, #G_CURLEN]
    ldr   x0, [x28, #G_LM]
    msg   "removeTemporaryAttribute:forCharacterRange:"
1:  ldr   w9, [x28, #G_FINDON]
    cbz   w9, 9f
    ldr   x19, [x28, #G_NMAT]
    ldr   x20, [x28, #G_MAT]
    cbz   x19, 5f
    bl    visible
    mov   x21, x1
    bl    first_from
    mov   x22, x0
    col   c_match
    mov   x23, x0
2:  cmp   x22, x19
    b.hs  5f
    add   x9, x20, x22, lsl #3
    ldp   w4, w5, [x9]
    cmp   x4, x21
    b.hs  5f
    ldr   x10, [x28, #G_CURLEN]          // matches of an older, longer text: AppKit throws on a range past the end
    cmp   x5, x10
    b.hi  5f
    sub   x5, x5, x4
    ext   x2, _NSBackgroundColorAttributeName
    mov   x3, x23
    ldr   x0, [x28, #G_LM]
    msg   "addTemporaryAttribute:value:forCharacterRange:"
    mov   w9, #1
    str   w9, [x28, #G_MARKED]
    add   x22, x22, #1
    b     2b
5:  ldr   x0, [x28, #G_FFIELD]           // the count
    msg   "stringValue"
    msg   "length"
    cbnz  x0, 6f
    ns    x2, ""
    b     8f
6:  cbnz  x19, 7f
    ns    x2, "No matches"
    b     8f
7:  ldr   x0, [x28, #G_TV]
    msg   "selectedRange"
    mov   x21, x0
    add   x22, x0, x1
    bl    first_from
    cmp   x0, x19
    b.hs  71f
    add   x9, x20, x0, lsl #3
    ldp   w10, w11, [x9]
    cmp   x10, x21
    ccmp  x11, x22, #0, eq
    b.ne  71f
    add   x0, x0, #1
    stp   x0, x19, [sp]
    add   x0, sp, #32
    mov   x1, #60
    cstr  x2, "%llu of %llu"
    cstr  x9, "\342\206\273 %llu of %llu"  // a round arrow: over the end
    ldr   w10, [x28, #G_WRAPPED]
    add   w11, w21, #1
    cmp   w10, w11
    ccmp  x19, #1, #4, eq                // one match has no other
    csel  x2, x9, x2, ne
    bl    _snprintf
    b     72f
71: str   x19, [sp]
    add   x0, sp, #32
    mov   x1, #60
    cstr  x2, "%llu found"
    bl    _snprintf
72: add   x0, sp, #32
    bl    nsc
    mov   x2, x0
8:  ldr   x0, [x28, #G_FCOUNT]
    msg   "setStringValue:"
9:  RETN

// first_from(x0 unit) -> x0 index of the first match that starts there or later. Leaf.
.globl find_run, first_from, bar
first_from:
    LA    x8, _app_G
    ldr   x9, [x8, #G_MAT]
    ldr   x10, [x8, #G_NMAT]
    mov   x11, #0
1:  cmp   x11, x10
    b.hs  3f
    add   x12, x11, x10
    lsr   x12, x12, #1
    add   x13, x9, x12, lsl #3
    ldr   w13, [x13]
    cmp   x13, x0
    b.hs  2f
    add   x11, x12, #1
    b     1b
2:  mov   x10, x12
    b     1b
3:  mov   x0, x11
    ret

// find_go(x0 how): 0 = first match at or after the selection start, 1 = next, -1 = previous, 2 = like 0, but from the top of the
// screen if the selection is not on it. Wraps.
.globl app_find_go
FN app_find_go, 16
    mov   x19, x0
    ldr   w9, [x28, #G_DIRTY]
    cbz   w9, 1f
    bl    app_refresh
1:  bl    find_run
    str   wzr, [x28, #G_WRAPPED]
    ldr   x20, [x28, #G_NMAT]
    cbz   x20, 8f
    ldr   x0, [x28, #G_TV]
    msg   "selectedRange"
    cmp   x19, #0
    b.lt  2f
    b.eq  3f
    cmp   x19, #2
    b.eq  5f
    add   x0, x0, x1                     // next: behind the selection
3:  bl    first_from
    cmp   x0, x20
    csel  x0, x0, xzr, lo
    cset  w9, hs
    str   w9, [x28, #G_WRAPPED]
    b     4f
2:  bl    first_from                     // previous: the one before the first at or after the selection
    cmp   x0, #0
    csel  x0, x0, x20, ne
    cset  w9, eq
    str   w9, [x28, #G_WRAPPED]
    sub   x0, x0, #1
    b     4f
5:  mov   x19, x0
    bl    seen
    ldr   x9, [x28, #G_CURLEN]
    cmp   x1, x9                         // the end of the text has no unit
    cinc  x1, x1, hs
    cmp   x19, x0
    ccmp  x19, x1, #2, hs
    csel  x0, x19, x0, lo
    b.lo  3b
    mov   x21, x0                        // a line that the edge cuts does not count: to show it would move the text
    bl    liney
    fmov  x22, d0
    ldr   x0, [x28, #G_TV]
    msg   "visibleRect"
    fmov  d0, x22
    fmov  d2, #1.0
    fadd  d0, d0, d2
    fcmp  d0, d1
    mov   x0, x21
    b.ge  3b
    ldr   x0, [x28, #G_LM]
    mov   x2, x21
    msg   "glyphIndexForCharacterAtIndex:"
    mov   x2, x0
    mov   x3, sp
    ldr   x0, [x28, #G_LM]
    msg   "lineFragmentRectForGlyphAtIndex:effectiveRange:"
    ldp   x2, x3, [sp]
    mov   x4, #0
    ldr   x0, [x28, #G_LM]
    msg   "characterRangeForGlyphRange:actualGlyphRange:"
    add   x0, x0, x1
    b     3b
4:  ldr   x9, [x28, #G_MAT]
    add   x9, x9, x0, lsl #3
    ldp   w19, w20, [x9]
    sub   x20, x20, x19
    ldr   w9, [x28, #G_WRAPPED]
    cmp   w9, #0
    csinc w9, wzr, w19, eq
    str   w9, [x28, #G_WRAPPED]
    mov   x0, x19
    bl    r_note
    mov   x0, x19
    mov   x1, x20
    bl    app_show
    ldr   w9, [x28, #G_TEST]
    cbnz  w9, 8f
    ldr   x0, [x28, #G_TV]
    mov   x2, x19
    mov   x3, x20
    msg   "showFindIndicatorForRange:"
8:  bl    find_paint
    RETN

// app_show(x0 unit, x1 length): select that. If it was off the screen, it comes to the middle.
.globl app_show
FN app_show
    mov   x19, x0
    mov   x20, x1
    ldr   x0, [x28, #G_TV]
    mov   x2, x19
    mov   x3, x20
    msg   "setSelectedRange:"
    ldr   x0, [x28, #G_CLIP]
    msg   "bounds"
    fmov  x21, d1
    ldr   x0, [x28, #G_TV]
    mov   x2, x19
    mov   x3, x20
    msg   "scrollRangeToVisible:"
    ldr   x0, [x28, #G_CLIP]
    msg   "bounds"
    fmov  d0, x21
    fcmp  d0, d1
    b.eq  5f
    bl    visible                        // it was off the screen: show it with the text around it
    mov   x2, #-1
    bl    restyle
    ldr   x0, [x28, #G_TV]
    mov   x2, #0
    msg   "centerSelectionInVisibleArea:"
5:  RETN

// app_find_text(x0 NSString): fill the field and find (what typing in the field does)
FN app_find_text
    mov   x2, x0
    ldr   x0, [x28, #G_FFIELD]
    msg   "setStringValue:"
    mov   x0, #0
    bl    app_find_go
    RETN

// bar(w0 0 none, 1 the find bar, 2 with the Replace row; 1 leaves an open row open): the text gives them the room
FN bar
    ldr   w9, [x28, #G_FINDON]
    ldr   w10, [x28, #G_REPON]
    cmp   w0, #1
    csel  w19, w10, wzr, eq
    csinc w19, w19, wzr, ls              // w19 the row, w20 the bar
    cset  w20, hs
    sub   w11, w9, w20
    sub   w12, w10, w19
    mov   w13, #40
    mul   w21, w11, w13
    mov   w13, #36
    madd  w21, w12, w13, w21
    cbz   w21, 9f
    str   w20, [x28, #G_FINDON]
    str   w19, [x28, #G_REPON]
    eor   w2, w20, #1
    ldr   x0, [x28, #G_BAR]
    msg   "setHidden:"
    eor   w2, w19, #1
    ldr   x0, [x28, #G_RBAR]
    msg   "setHidden:"
    ldr   x0, [x28, #G_SCROLL]
    msg   "frame"
    scvtf d4, w21
    fadd  d3, d3, d4
    ldr   x0, [x28, #G_SCROLL]
    msg   "setFrame:"
9:  RETN

.globl m_find
FN m_find                                // Cmd+F
    ldr   w9, [x28, #G_READER]
    cbz   w9, 1f
    bl    view_find
    RETN
1:  ldr   x0, [x28, #G_WIN]              // selected words of one line are what the user looks for
    msg   "firstResponder"
    ldr   x9, [x28, #G_TV]
    cmp   x0, x9
    b.ne  3f
    mov   x0, x9
    msg   "selectedRange"
    cbz   x1, 3f
    bl    words_of
    cbz   x0, 3f
    mov   x2, x0
    ldr   x0, [x28, #G_FFIELD]
    msg   "setStringValue:"
3:  mov   w0, #1
    bl    bar
    ldr   x0, [x28, #G_WIN]
    ldr   x2, [x28, #G_FFIELD]
    msg   "makeFirstResponder:"
    ldr   x0, [x28, #G_FFIELD]
    mov   x2, #0
    msg   "selectText:"
    ldr   w9, [x28, #G_DIRTY]            // find looks in the shadow and paints the storage: both must be the same text
    ldr   w10, [x28, #G_LATE]
    orr   w9, w9, w10
    cbz   w9, 2f
    bl    app_refresh
2:  bl    find_run
    str   wzr, [x28, #G_WRAPPED]
    bl    find_paint
    RETN
FN m_next
    ldr   w9, [x28, #G_READER]
    cbz   w9, 1f
    mov   w0, #1
    bl    view_next
    RETN
1:  mov   w0, #1
    bl    bar
    mov   x0, #1
    bl    app_find_go
    RETN
FN m_prev
    ldr   w9, [x28, #G_READER]
    cbz   w9, 1f
    mov   w0, #-1
    bl    view_next
    RETN
1:  mov   w0, #1
    bl    bar
    mov   x0, #-1
    bl    app_find_go
    RETN
.globl m_done
FN m_done
    mov   w0, #0
    bl    bar
    bl    find_paint
    ldr   x0, [x28, #G_WIN]
    ldr   x2, [x28, #G_TV]
    msg   "makeFirstResponder:"
    RETN
FN m_ftyped                              // controlTextDidChange: other words to find, not those that come in their place
    mov   x0, x2
    msg   "object"
    ldr   x9, [x28, #G_RFIELD]
    cmp   x0, x9
    b.eq  9f
    mov   x0, #2
    bl    app_find_go
9:  RETN
FN m_fkey                                // control:textView:doCommandBySelector:
    mov   x19, x4
    mov   x20, x2
    selr  x9, "cancelOperation:"
    cmp   x19, x9
    b.ne  1f
    bl    m_done
    mov   w0, #1
    RETN
1:  ldr   x21, [x28, #G_RFIELD]
    selr  x9, "insertNewline:"
    cmp   x19, x9
    b.ne  2f
    cmp   x20, x21
    b.ne  12f
    bl    r_one
    mov   w0, #1
    RETN
12: ldr   x0, [x28, #G_APP]
    msg   "currentEvent"
    cbz   x0, 11f
    msg   "modifierFlags"
11: tst   x0, #(1<<17)                   // Shift+Return goes back
    mov   x9, #1
    csinv x0, x9, xzr, eq
    bl    app_find_go
    mov   w0, #1
    RETN
2:  ldr   w9, [x28, #G_REPON]            // Tab: the other field
    cbz   w9, 3f
    selr  x9, "insertTab:"
    selr  x10, "insertBacktab:"
    cmp   x19, x9
    ccmp  x19, x10, #4, ne
    b.ne  3f
    ldr   x9, [x28, #G_FFIELD]
    cmp   x20, x21
    csel  x2, x9, x21, eq
    ldr   x0, [x28, #G_WIN]
    msg   "makeFirstResponder:"
    mov   w0, #1
    RETN
3:  mov   w0, #0
    RETN

// ================================================================ scrolling and size

FN m_scrolled                            // the clip view moved
    bl    quiet
    cbnz  w0, 9f
    bl    visible
    mov   x2, #-1
    bl    restyle
    ldr   w9, [x28, #G_KIND]
    cbz   w9, 1f
    bl    style_later
1:
    ldr   w9, [x28, #G_FINDON]
    cbz   w9, 9f
    ldr   w9, [x28, #G_DIRTY]
    cbnz  w9, 9f
    bl    find_paint
9:  RETN

FN m_resized                             // keep the text column at a readable width, centred
    bl    fit
    bl    foot                           // the status line has another width
    RETN
FN fit
    bl    quiet
    cbnz  w0, 9f
    ldr   x0, [x28, #G_CLIP]
    msg   "bounds"
    dbl   d0, 760.0                      // at the normal text size
    ldr   w9, [x28, #G_PT]
    ucvtf d1, w9
    fmul  d0, d0, d1
    mov   w9, #PT_BODY
    ucvtf d1, w9
    fdiv  d0, d0, d1
    fsub  d2, d2, d0
    fmov  d0, #0.5
    fmul  d2, d2, d0
    dbl   d0, 34.0
    fmaxnm d0, d2, d0
    frintm d0, d0
    fmov  x19, d0
    ldr   x0, [x28, #G_TV]
    msg   "textContainerInset"
    fmov  d2, x19
    fcmp  d0, d2
    b.eq  9f
    fmov  d0, d2
    dbl   d1, 26.0
    ldr   x0, [x28, #G_TV]
    msg   "setTextContainerInset:"
9:  RETN

// ================================================================ files

// stamp(x0 path, x1 48 bytes out) -> w0 0 or errno. mtime, size, inode and ctime tell whether someone else wrote the file.
FN stamp, 144
    mov   x19, x1
    mov   x1, sp
    bl    _stat
    cbz   w0, 1f
    stp   xzr, xzr, [x19]
    stp   xzr, xzr, [x19, #16]
    stp   xzr, xzr, [x19, #32]
    bl    ___error
    ldr   w0, [x0]
    RETN
1:  ldp   x9, x10, [sp, #48]             // st_mtimespec
    stp   x9, x10, [x19]
    ldr   x9, [sp, #96]                  // st_size
    ldr   x10, [sp, #8]                  // st_ino
    stp   x9, x10, [x19, #16]
    ldp   x9, x10, [sp, #64]             // st_ctimespec
    stp   x9, x10, [x19, #32]
    ldrh  w9, [sp, #4]
    and   w9, w9, #0xf000
    mov   w10, #0x8000                   // regular files only: a pipe or device would hang the window
    cmp   w9, w10
    mov   w0, #0
    mov   w11, #22                       // EINVAL
    csel  w0, w0, w11, eq
    RETN

// slurp(x0 path) -> w0 0 or errno, x1 length: the file's bytes in G_RAW, zero bytes behind them
FN slurp
    mov   w1, #0
    bl    _open
    mov   w20, w0
    tbnz  w0, #31, 8f
    ldr   x21, [x28, #G_RAW]
    mov   x22, #0
1:  mov   w0, w20
    add   x1, x21, x22
    mov   x2, #0x1000000
    ldr   x9, [x28, #G_RAW + A_LIMIT]
    sub   x9, x9, x1
    sub   x9, x9, #TEXT_SLACK
    cmp   x2, x9
    b.gt  7f
    bl    _read
    tbnz  x0, #63, 6f
    add   x22, x22, x0
    cbnz  x0, 1b
    mov   w0, w20
    bl    _close
    mov   w9, #0x40000000                // 1 GiB
    cmp   x22, x9
    b.hi  72f
    add   x9, x21, x22                   // zero slack: a shorter file must not end in the last one's bytes
    movi  v0.16b, #0
    stp   q0, q0, [x9]
    stp   q0, q0, [x9, #32]
    mov   w0, #0
    mov   x1, x22
    RETN
6:  bl    ___error
    ldr   w19, [x0]
    mov   w0, w20
    bl    _close
    mov   w0, w19
    RETN
7:  mov   w0, w20
    bl    _close
72: mov   w0, #27                        // EFBIG
    RETN
8:  bl    ___error
    ldr   w0, [x0]
    RETN

// unchanged(x0 path) -> w0 1 if the file still holds the text we last saw. For a file whose ctime alone moved: a change of
// its mode or tags does that too, and is no reason to ask.
FN unchanged
    bl    slurp
    cbnz  w0, 1f
    ldr   x0, [x28, #G_RAW]
    ldr   x2, [x28, #G_OUT]
    bl    _normalize
    ldr   x2, [x28, #G_SAVEDLEN]
    cmp   x0, x2
    b.ne  1f
    ldr   x0, [x28, #G_OUT]
    ldr   x1, [x28, #G_SAVED]
    bl    _memcmp
    cmp   w0, #0
    cset  w0, eq
    RETN
1:  mov   w0, #0
    RETN

// app_load(x0 path C string) -> w0 0, an errno, or -1 for text that is not UTF-8. On failure the open document stays.
FN app_load, 48
    mov   x19, x0
    mov   x1, sp
    bl    stamp
    cbnz  w0, 9f
    mov   x0, x19
    bl    slurp
    cbnz  w0, 9f
    ldr   x21, [x28, #G_RAW]
    mov   x22, x1
    mov   x0, x21
    bl    _utf8_ok
    cbnz  w0, 2f
8:  mov   w0, #-1
9:  RETN
2:  mov   x0, x21                        // line endings of the file
    mov   x1, x22
    mov   x2, #0
    add   x3, x28, #G_OUT
    ldr   x9, [x3]
    str   x9, [x3, #A_CUR]
    bl    _t_eol
    ldr   x9, [x28, #G_OUT]              // "none" "lf" "crlf" "cr"
    ldrh  w9, [x9]
    ldr   x10, [x28, #G_OUT]
    ldrb  w10, [x10, #2]
    mov   x11, #1
    mov   w12, #0x7263                   // "cr"
    cmp   w9, w12
    b.ne  3f
    mov   x11, #3
    mov   x13, #2
    cmp   w10, #'l'
    csel  x11, x13, x11, eq
3:  mov   x24, x11
    mov   x0, x21
    mov   x1, x22
    ldr   x2, [x28, #G_OUT]              // not in G_SAVED yet: if this fails, the open document keeps its state
    bl    _normalize
    mov   x20, x0
    mov   x1, x0
    ldr   x0, [x28, #G_OUT]
    bl    nsutf
    mov   x23, x0
    cbz   x0, 8b
    str   x24, [x28, #G_EOL]
    str   x20, [x28, #G_SAVEDLEN]
    ldr   x0, [x28, #G_SAVED]
    ldr   x1, [x28, #G_OUT]
    add   x2, x20, #TEXT_SLACK
    bl    _memcpy
    add   x3, x28, #G_OUT                // would a save give the same bytes?
    ldr   x9, [x3]
    str   x9, [x3, #A_CUR]
    ldr   x0, [x28, #G_SAVED]
    mov   x1, x20
    ldr   x2, [x28, #G_EOL]
    bl    _t_eol
    ldp   x0, x9, [x28, #G_OUT]
    sub   x2, x9, x0
    mov   w20, #1
    cmp   x2, x22
    b.ne  4f
    mov   x1, x21
    bl    _memcmp
    cmp   w0, #0
    cset  w20, ne
4:  str   w20, [x28, #G_MIXED]
    mov   w9, #1                         // nothing can fail from here on
    str   w9, [x28, #G_HOLD]
    ns    x2, ""                         // the old text goes first: views that come and go would lay it out again
    ldr   x0, [x28, #G_TV]
    msg   "setString:"
    bl    app_unread
    mov   x0, x19
    ldr   x1, [x28, #G_SAVED]
    ldr   x2, [x28, #G_SAVEDLEN]
    bl    _t_kind
    bl    set_kind
    bl    wants_reader
    mov   w24, w0
    str   w0, [x28, #G_HOLD]
    str   w0, [x28, #G_OWED]
    cbz   w0, 1f
    ldr   x0, [x28, #G_SCROLL]
    mov   w2, #1
    msg   "setHidden:"
1:  ldr   x0, [x28, #G_TV]
    mov   x2, x23
    msg   "setString:"
    mov   x0, x23
    bl    _CFRelease
    cbnz  w24, 5f
    bl    fit
    ldr   w9, [x28, #G_KIND]
    cbz   w9, 5f
    bl    base
5:
    ldp   q0, q1, [sp]
    ldr   q2, [sp, #32]
    add   x9, x28, #G_FSTAMP
    stp   q0, q1, [x9]
    str   q2, [x9, #32]
    mov   x0, x19
    bl    set_path
    ldr   x0, [x28, #G_TV]
    msg   "undoManager"
    msg   "removeAllActions"
    ldr   x0, [x28, #G_TV]
    mov   x2, #0
    mov   x3, #0
    msg   "setSelectedRange:"
    bl    app_refresh
    cbz   w24, 6f
    bl    app_reader
    str   wzr, [x28, #G_HOLD]
    cbnz  w0, 7f
    bl    reveal
    b     7f
6:  bl    top
7:  str   xzr, [x28, #G_BACK]
    str   xzr, [x28, #G_EDITAT]
    str   wzr, [x28, #G_PLACED]
    mov   w0, #0
    RETN

// wants_reader() -> w0 1 if the new text in G_SAVED opens in the reader view
FN wants_reader
    ldr   w0, [x28, #G_HASV]
    cbz   w0, 9f
    ldr   w9, [x28, #G_VIEWPREF]
    cmp   w9, #1
    cset  w0, hi
    b.hs  9f
    ldr   w9, [x28, #G_KIND]
    cmp   w9, #FT_HTML
    ccmp  w9, #FT_CSV, #4, ne
    cset  w0, eq
    b.eq  9f
    ldr   x0, [x28, #G_SAVED]
    ldr   x1, [x28, #G_SAVEDLEN]
    bl    longest
    cmp   x0, #LONG_LINE
    cset  w0, hi
9:  RETN

// longest(x0 bytes, x1 len) -> x0 length of the longest line, without its LF. Reads up to 15 bytes past the end. Leaf.
longest:
    movi  v1.16b, #10
    mov   x9, #0                         // start of this line
    mov   x10, #0                        // longest so far
    mov   x11, #0
1:  cmp   x11, x1
    b.hs  4f
    ldr   q0, [x0, x11]
    cmeq  v0.16b, v0.16b, v1.16b
    shrn  v0.8b, v0.8h, #4               // 4 bits for each byte
    fmov  x12, d0
    cbz   x12, 3f
2:  rbit  x13, x12
    clz   x13, x13
    add   x14, x11, x13, lsr #2          // the LF
    cmp   x14, x1
    b.hs  4f
    sub   x15, x14, x9
    cmp   x15, x10
    csel  x10, x15, x10, hi
    add   x9, x14, #1
    mov   x15, #15
    lsl   x15, x15, x13
    bics  x12, x12, x15
    b.ne  2b
3:  add   x11, x11, #16
    b     1b
4:  sub   x15, x1, x9                    // the last line
    cmp   x15, x10
    csel  x0, x15, x10, hi
    ret

// top(): the source text from its first line
FN top
    ldr   x0, [x28, #G_TV]
    fmov  d0, xzr
    fmov  d1, xzr
    msg   "scrollPoint:"
    RETN

// reveal(): the source text is on screen again: do what quiet() put off
FN reveal
    ldr   w19, [x28, #G_OWED]
    str   wzr, [x28, #G_OWED]
    cmp   w19, #1
    b.ne  1f
    bl    base
1:  ldr   x0, [x28, #G_SCROLL]           // the reader view did not even start
    msg   "isHidden"
    tbz   w0, #0, 2f
    ldr   x0, [x28, #G_SCROLL]
    mov   w2, #0
    msg   "setHidden:"
    ldr   x0, [x28, #G_WIN]
    ldr   x2, [x28, #G_TV]
    msg   "makeFirstResponder:"
2:  bl    fit
    cbz   w19, 3f
    bl    top
3:  str   xzr, [x28, #G_STYLED]
    bl    style_soon
    bl    redraw
    ldr   w9, [x28, #G_FINDON]
    cbz   w9, 9f
    bl    find_paint
9:  RETN

// set_path(x0 C string): copy it, name the window
FN set_path
    bl    _strdup
    mov   x19, x0
    ldr   x0, [x28, #G_PATH]
    str   x19, [x28, #G_PATH]
    bl    _free
    mov   x0, x19
    mov   w1, #2                         // W_OK
    bl    _access
    str   w0, [x28, #G_LOCKED]
    cls   x0, NSFileManager
    msg   "defaultManager"
    mov   x20, x0
    mov   x0, x19
    bl    _strlen
    mov   x3, x0
    mov   x2, x19
    mov   x0, x20
    msg   "stringWithFileSystemRepresentation:length:"
    mov   x21, x0
    cbz   x0, 9f
    mov   x2, x0
    ldr   x0, [x28, #G_WIN]
    msg   "setRepresentedFilename:"
    mov   x0, x21
    msg   "lastPathComponent"
    mov   x2, x0
    ldr   x0, [x28, #G_WIN]
    msg   "setTitle:"
9:  RETN

// app_save_to(x0 path C string) -> w0 1 saved, 0 not saved (the user knows why)
// Writes a hidden temporary file next to the target, flushes it, then renames it over the target.
.set SV_TMP, 16
.set SV_REAL, 24
.set SV_STAMP, 32
.set SV_LIST, 80                         // struct attrlist, 24 bytes
.set SV_BORN, 104                        // u32 length, struct timespec
FN app_save_to, 128
    mov   x19, x0
    stp   xzr, xzr, [sp, #SV_TMP]
    mov   w20, #-1                       // descriptor
    bl    app_sync
    ldr   w9, [x28, #G_SHORT]
    mov   w0, #27                        // EFBIG
    cbnz  w9, Lsverr
    mov   x0, x19
    add   x1, sp, #SV_STAMP
    bl    stamp
    mov   w21, w0                        // 0 = the target exists and is a regular file
    cmp   w0, #2                         // ENOENT: a new file
    b.eq  2f
    cbnz  w0, Lsverr
    mov   x0, x19                        // rename would replace a read-only file: respect it
    mov   w1, #2                         // W_OK
    bl    _access
    cbnz  w0, Lsverrno
    ldr   x1, [x28, #G_PATH]             // did someone else write our file?
    cbz   x1, 1f
    mov   x0, x19
    bl    _strcmp
    cbnz  w0, 1f
    add   x0, sp, #SV_STAMP
    add   x1, x28, #G_FSTAMP
    mov   x2, #48
    bl    _memcmp
    cbz   w0, 1f
    add   x0, sp, #SV_STAMP
    add   x1, x28, #G_FSTAMP
    mov   x2, #32                        // all but ctime
    bl    _memcmp
    cbnz  w0, 7f
    mov   x0, x19
    bl    unchanged
    cbnz  w0, 1f
7:  ns    x0, "Another program changed this file."
    ns    x1, "If you save, your text replaces the version on disk."
    ns    x2, "Cancel"
    ns    x3, "Save Anyway"
    mov   x4, #0
    bl    ask
    cmp   w0, #1
    b.ne  Lsvno
1:  mov   x0, x19                        // write through a symbolic link, do not replace it
    mov   x1, #0
    bl    _realpath$DARWIN_EXTSN
    b     3f
2:  mov   x0, x19
    bl    _strdup
3:  str   x0, [sp, #SV_REAL]
    cbz   x0, Lsverrno
    mov   x22, x0
    ldr   w9, [x28, #G_MIXED]
    cbz   w9, 7f
    ns    x0, "This file has mixed line endings."
    ns    x1, "Saving gives every line the ending that most of its lines have now."
    ns    x2, "Save"
    ns    x3, "Cancel"
    mov   x4, #0
    bl    ask
    cbnz  w0, Lsvno
    str   wzr, [x28, #G_MIXED]
7:  mov   x0, x22
    mov   w1, #'/'                       // folder of the target
    bl    _strrchr
    mov   x9, #0
    cbz   x0, 4f
    sub   x9, x0, x22
    add   x9, x9, #1
4:  stp   x9, x22, [sp, #-16]!           // asprintf("%.*s.medit-XXXXXX", folder, path)
    add   x0, sp, #16 + SV_TMP
    cstr  x1, "%.*s.medit-XXXXXX"
    bl    _asprintf
    add   sp, sp, #16
    tbz   w0, #31, 5f
    str   xzr, [sp, #SV_TMP]
    mov   w0, #12                        // ENOMEM
    b     Lsverr
5:  ldr   x0, [sp, #SV_TMP]
    bl    _mkstemp
    mov   w20, w0
    tbz   w0, #31, 6f
    bl    ___error
    ldr   w21, [x0]
    ldr   x0, [sp, #SV_TMP]              // nothing was made: nothing to remove
    bl    _free
    str   xzr, [sp, #SV_TMP]
    mov   w0, w21
    cmp   w21, #13                       // EACCES, EPERM
    ccmp  w21, #1, #4, ne
    b.ne  Lsverr
    mov   w2, w21
    ns    x0, "The document could not be saved."
    mov   x1, x19
    cstr  x3, "medit saves through a new file beside the old one, and this folder does not allow new files. Use File > Save As to pick another folder. The file on disk is unchanged and your text is still in this window."
    bl    complain
    b     Lsvno
6:  cbnz  w21, 8f
    mov   x0, x22                        // keep permissions, ACL and extended attributes
    mov   w1, #0
    bl    _open
    tbnz  w0, #31, Lsverrno
    mov   w23, w0
    mov   w1, w20
    mov   x2, #0
    mov   w3, #7                         // COPYFILE_METADATA
    bl    _fcopyfile
    mov   w24, w0
    mov   x9, #5                         // the creation date is not part of that. No date is no reason not to save
    movk  x9, #0x200, lsl #32            // u16 bit map count, u16 0, u32 ATTR_CMN_CRTIME, then four empty maps
    stp   x9, xzr, [sp, #SV_LIST]
    str   xzr, [sp, #SV_LIST + 16]
    mov   w0, w23
    add   x1, sp, #SV_LIST
    add   x2, sp, #SV_BORN
    mov   x3, #20
    mov   w4, #0
    bl    _fgetattrlist
    cbnz  w0, 14f
    mov   w0, w20
    add   x1, sp, #SV_LIST
    add   x2, sp, #SV_BORN + 4
    mov   x3, #16
    mov   w4, #0
    bl    _fsetattrlist
14: mov   w0, w23
    bl    _close
    cbz   w24, 9f
    b     Lsverrno
8:  mov   w0, #0                         // new file: 0666 less the umask
    bl    _umask
    mov   w23, w0
    bl    _umask
    mov   w1, #0666
    bic   w1, w1, w23
    mov   w0, w20
    bl    _fchmod
9:  ldr   x0, [x28, #G_TEXT]
    ldr   x1, [x28, #G_LEN]
    ldr   x2, [x28, #G_EOL]
    add   x3, x28, #G_OUT
    ldr   x9, [x3]
    str   x9, [x3, #A_CUR]
    bl    _t_eol
    ldr   x23, [x28, #G_OUT]
    ldr   x24, [x28, #G_OUT + A_CUR]
10: subs  x2, x24, x23
    b.ls  12f
    mov   x9, #0x10000000                // one write takes less than 2 GiB
    cmp   x2, x9
    csel  x2, x2, x9, ls
    mov   w0, w20
    mov   x1, x23
    bl    _write
    tbnz  x0, #63, 11f
    add   x23, x23, x0
    b     10b
11: bl    ___error
    ldr   w0, [x0]
    cmp   w0, #4                         // EINTR
    b.eq  10b
    b     Lsverr
12: mov   w0, w20
    bl    _fsync
    cbnz  w0, Lsverrno
    mov   w0, w20
    mov   w20, #-1
    bl    _close
    cbnz  w0, Lsverrno
    ldr   x0, [sp, #SV_TMP]
    mov   x1, x22
    bl    _rename
    cbnz  w0, Lsverrno
    ldr   x0, [sp, #SV_TMP]              // the name is gone now, only the string is ours
    bl    _free
    str   xzr, [sp, #SV_TMP]
    mov   x0, x19
    add   x1, x28, #G_FSTAMP
    bl    stamp
    ldr   x0, [x28, #G_SAVED]
    ldr   x1, [x28, #G_TEXT]
    ldr   x2, [x28, #G_LEN]
    str   x2, [x28, #G_SAVEDLEN]
    bl    _memcpy
    mov   w0, #0
    bl    set_edited
    mov   x0, x19
    bl    set_path
    mov   x0, x19                        // a new name can mean a new kind
    ldr   x1, [x28, #G_TEXT]
    ldr   x2, [x28, #G_LEN]
    bl    _t_kind
    mov   w23, w0
    ldr   w9, [x28, #G_KIND]
    cmp   w9, w0
    b.eq  13f
    bl    app_unread
    mov   w0, w23
    bl    set_kind
    bl    base
    bl    app_refresh
13: bl    status                         // it may have said Read-only
    ldr   x0, [sp, #SV_REAL]
    bl    _free
    mov   w0, #1
    RETN
Lsverrno:
    bl    ___error
    ldr   w0, [x0]
Lsverr:                                  // w0 errno
    mov   w2, w0
    ns    x0, "The document could not be saved."
    mov   x1, x19
    cstr  x3, "The file on disk is unchanged and your text is still in this window."
    bl    complain
Lsvno:
    tbnz  w20, #31, 1f
    mov   w0, w20
    bl    _close
1:  ldr   x0, [sp, #SV_TMP]
    cbz   x0, 2f
    bl    _unlink
    ldr   x0, [sp, #SV_TMP]
    bl    _free
2:  ldr   x0, [sp, #SV_REAL]
    bl    _free
    mov   w0, #0
    RETN

// app_save() -> w0 1 saved or nothing to do, 0 not saved
.globl app_save
FN app_save
    ldr   x19, [x28, #G_PATH]
    cbz   x19, 2f
    bl    app_sync
    bl    edited_check
    ldr   w9, [x28, #G_EDITED]
    cbnz  w9, 1f
    mov   x0, x19                        // unchanged: touch the file only if it is gone
    mov   w1, #0
    bl    _access
    cbz   w0, 8f
1:  mov   x0, x19
    bl    _strdup                        // set_path frees the old one
    mov   x20, x0
    bl    app_save_to
    mov   w19, w0
    mov   x0, x20
    bl    _free
    mov   w0, w19
    RETN
2:  bl    save_as
    RETN
8:  mov   w0, #1
    RETN

// save_name() -> x0 the name that Save As suggests: the one that the document has, or its first heading
FN save_name
    ldr   x9, [x28, #G_PATH]
    cbz   x9, 1f
    ldr   x0, [x28, #G_WIN]
    msg   "title"
    RETN
1:  bl    q_name
    RETN

// save_as() -> w0 like app_save
FN save_as
    ldr   w9, [x28, #G_TEST]
    cbnz  w9, 8f
    cls   x0, NSSavePanel
    msg   "savePanel"
    mov   x19, x0
    bl    save_name
    mov   x2, x0
    mov   x0, x19
    msg   "setNameFieldStringValue:"
    mov   x0, x19
    mov   w2, #1
    msg   "setCanCreateDirectories:"
    mov   x0, x19
    bl    q_folder
    mov   x0, x19
    msg   "runModal"
    cmp   x0, #1                         // NSModalResponseOK
    b.ne  8f
    mov   x0, x19
    msg   "URL"
    msg   "fileSystemRepresentation"
    cbz   x0, 8f
    bl    _strdup
    mov   x20, x0
    bl    app_save_to
    mov   w19, w0
    mov   x0, x20
    bl    _free
    cbz   w19, 1f
    bl    q_note
1:  mov   w0, w19
    RETN
8:  mov   w0, #0
    RETN

FN m_save
    bl    app_save
    RETN
FN m_saveas
    bl    save_as
    RETN

// app_may_close() -> w0 1 if the document may go away. Asks when there are unsaved edits.
.globl app_may_close
FN app_may_close
    ldr   w9, [x28, #G_DISCARD]
    cbnz  w9, 1f
    bl    app_sync
    bl    edited_check
    ldr   w9, [x28, #G_EDITED]
    cbz   w9, 1f
    bl    q_asks
    ns    x1, "Your changes will be lost if you do not save them."
    ns    x2, "Save"
    ns    x3, "Cancel"
    ns    x4, "Don't Save"
    bl    ask
    cmp   w0, #1
    b.eq  2f
    b.hi  1f
    bl    app_save
    cbz   w0, 2f
1:  bl    q_leave
    mov   w0, #1
    RETN
2:  mov   w0, #0
    RETN

FN m_shouldclose                         // windowShouldClose:
    bl    app_may_close
    str   w0, [x28, #G_DISCARD]          // the app quits with its window: do not ask twice
    RETN
FN m_shouldquit                          // applicationShouldTerminate: 1 now, 0 cancel
    bl    app_may_close
    and   x0, x0, #1
    RETN
m_yes:
    mov   w0, #1
    ret

FN m_open                                // Cmd+O: replaces the document in the one window. The question about unsaved text comes when a file was chosen
    cls   x0, NSOpenPanel
    msg   "openPanel"
    mov   x19, x0
    bl    q_folder
    mov   x0, x19
    msg   "runModal"
    cmp   x0, #1
    b.ne  9f
    mov   x0, x19
    msg   "URL"
    msg   "fileSystemRepresentation"
    bl    app_open
9:  RETN

FN m_openfile                            // application:openFile: a file from Finder or the Dock. Always yes: open_path told the user of a failure
    mov   x0, x3
    msg   "fileSystemRepresentation"
    bl    app_open
    mov   w0, #1
    RETN

FN app_open                              // app_open(x0 path or 0): the user wants this file. If it is the one in the window, its edits and its undo history stay
    cbz   x0, 9f
    bl    _strdup                        // the question can run the event loop
    mov   x19, x0
    bl    q_same
    cbnz  w0, 8f
    bl    app_may_close
    cbz   w0, 8f
    mov   x0, x19
    bl    open_path
8:  mov   x0, x19
    bl    _free
9:  RETN

FN open_path                             // open_path(x0 path): replaces the document, or tells why not
    bl    _strdup
    mov   x20, x0
    bl    app_load
    cbnz  w0, 1f
    bl    q_note
    bl    q_return
    b     8f
1:  mov   w2, w0
    mov   x1, x20
    ns    x0, "The document could not be opened."
    cstr  x3, "The file is not a readable UTF-8 text file."
    cmp   w2, #0
    mov   w9, #92                        // EILSEQ
    csel  w2, w9, w2, lt
    bl    complain
8:  mov   x0, x20
    bl    _free
    RETN

FN m_side_toggle, 32                     // Show or hide the outline. The text gets another width: the reading place stays
    ldr   x0, [x28, #G_SIDE]
    msg   "isHidden"
    and   w19, w0, #1
    bl    has_outline                    // the choice counts for the next files, but not where the outline is empty anyway
    cbz   w0, 1f
    eor   w9, w19, #1
    str   w9, [x28, #G_NOSIDE]
    ldr   w10, [x28, #G_TEST]
    cbnz  w10, 1f
    mov   x2, x9
    ns    x3, "OutlineHidden"
    bl    remember
1:  mov   x0, sp
    bl    q_keep
    mov   w0, w19
    bl    app_side
    mov   x0, sp
    bl    place
    cbz   w19, 9f                        // it opens at the row of the caret
    ldr   x0, [x28, #G_TABLE]
    msg   "selectedRow"
    tbnz  x0, #63, 9f
    mov   x2, x0
    ldr   x0, [x28, #G_TABLE]
    msg   "scrollRowToVisible:"
9:  RETN

// Split view delegate: the outline stays between 140 and 360 points and keeps its width when the window grows
m_smin:
    dbl   d0, 140.0
    ret
m_smax:
    dbl   d0, 360.0
    ret
m_sgrab:                                 // splitView:effectiveRect:forDrawnRect:ofDividerAtIndex: 4 points more on each side for the mouse
    fmov  d0, #4.0
    fsub  d0, d4, d0
    fmov  d1, d5
    fmov  d2, #8.0
    fadd  d2, d6, d2
    fmov  d3, d7
    ret
FN m_sresize                             // splitView:shouldAdjustSizeOfSubview:
    ldr   x9, [x28, #G_SIDE]
    cmp   x3, x9
    cset  w0, ne
    RETN

FN m_snoline                             // splitView:shouldHideDividerAtIndex: no line at the window's edge
    ldr   x0, [x28, #G_SIDE]
    msg   "isHidden"
    RETN

// ================================================================ building the window

// mkbox(x0 parent, x1 colour block, x2 autoresizing mask, d0-d3 frame) -> x0 flat coloured view, owned by the parent
FN mkbox, 32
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
    mov   x0, x19
    mov   x2, x22
    msg   "addSubview:"
    mov   x0, x22
    bl    _objc_release                  // the parent holds it
    mov   x0, x22
    RETN

// mklabel(x0 parent, x1 NSString, x2 mask, x3 alignment, d0-d3 frame) -> x0 label, owned by the parent
FN mklabel, 32
    mov   x19, x0
    mov   x20, x1
    mov   x21, x2
    mov   x22, x3
    stp   d0, d1, [sp]
    stp   d2, d3, [sp, #16]
    cls   x0, NSTextField
    mov   x2, x20
    msg   "labelWithString:"
    mov   x23, x0
    ldp   d0, d1, [sp]
    ldp   d2, d3, [sp, #16]
    msg   "setFrame:"
    mov   x0, x23
    mov   x2, x21
    msg   "setAutoresizingMask:"
    mov   x0, x23
    mov   x2, x22
    msg   "setAlignment:"
    cls   x0, NSFont
    dbl   d0, 11.0
    fmov  d1, xzr
    msg   "monospacedDigitSystemFontOfSize:weight:"
    mov   x2, x0
    mov   x0, x23
    msg   "setFont:"
    col   c_status
    mov   x2, x0
    mov   x0, x23
    msg   "setTextColor:"
    mov   x0, x19
    mov   x2, x23
    msg   "addSubview:"
    mov   x0, x23
    RETN

// mkbutton(x0 parent, x1 symbol name or 0, x2 title, x3 action, d0-d3 frame) -> x0 button, owned by the parent
FN mkbutton, 32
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
    ldr   x3, [x28, #G_CTL]
    mov   x4, x22
    msg   "buttonWithImage:target:action:"
    b     2f
1:  cls   x0, NSButton
    mov   x2, x21
    ldr   x3, [x28, #G_CTL]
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
    mov   x0, x23
    RETN

// outline pane, 220 x 640
FN mkside
    rect  0, 0, 220, 640
    ldr   x0, [x28, #G_SPLIT]
    LA    x1, c_side
    mov   x2, #18
    bl    mkbox
    str   x0, [x28, #G_SIDE]
    msg   "contentView"
    mov   x19, x0
    rect  18, 612, 180, 14
    ns    x1, "Outline"
    mov   x2, #10
    mov   x3, #0
    bl    mklabel
    mov   x0, x19
    rect  18, 584, 180, 16
    ns    x1, "No headings"
    mov   x2, #10
    mov   x3, #0
    bl    mklabel
    str   x0, [x28, #G_NOHEAD]
    cls   x0, NSScrollView
    bl    _objc_alloc
    rect  0, 8, 220, 602
    msg   "initWithFrame:"
    mov   x20, x0
    mov   w2, #0
    msg   "setDrawsBackground:"
    mov   x0, x20
    mov   w2, #1
    msg   "setHasVerticalScroller:"
    mov   x0, x20
    mov   w2, #1
    msg   "setAutohidesScrollers:"
    mov   x0, x20
    mov   x2, #18
    msg   "setAutoresizingMask:"
    cls   x0, NSTableView
    bl    _objc_alloc
    rect  0, 0, 220, 594
    msg   "initWithFrame:"
    mov   x21, x0
    str   x0, [x28, #G_TABLE]
    cls   x0, NSTableColumn
    bl    _objc_alloc
    ns    x2, "heading"
    msg   "initWithIdentifier:"
    mov   x22, x0
    dbl   d0, 200.0
    msg   "setWidth:"
    mov   x0, x21
    mov   x2, x22
    msg   "addTableColumn:"
    mov   x0, x22
    bl    _objc_release
    mov   x0, x21
    mov   x2, #0
    msg   "setHeaderView:"
    mov   x0, x21
    mov   x2, #2                         // inset rows with rounded selection
    msg   "setStyle:"
    mov   x0, x21
    dbl   d0, 24.0
    msg   "setRowHeight:"
    mov   x0, x21
    fmov  d0, xzr
    fmov  d1, xzr
    msg   "setIntercellSpacing:"
    mov   x0, x21
    mov   x2, #1                         // no focus ring
    msg   "setFocusRingType:"
    cls   x0, NSColor
    msg   "clearColor"
    mov   x2, x0
    mov   x0, x21
    msg   "setBackgroundColor:"
    mov   x0, x21
    ns    x2, "Outline"
    msg   "setAccessibilityLabel:"
    mov   x0, x20
    mov   x2, x21
    msg   "setDocumentView:"
    mov   x0, x21
    msg   "sizeLastColumnToFit"
    mov   x0, x21
    ldr   x2, [x28, #G_CTL]
    msg   "setDataSource:"
    mov   x0, x21
    ldr   x2, [x28, #G_CTL]
    msg   "setDelegate:"
    mov   x0, x21
    ldr   x2, [x28, #G_CTL]
    msg   "setTarget:"
    mov   x0, x21
    selr  x2, "outlineClick:"
    msg   "setAction:"
    mov   x0, x19
    mov   x2, x20
    msg   "addSubview:"
    mov   x0, x20
    bl    _objc_release
    RETN

// editor pane, 679 x 640: find bar (hidden), text, status line
FN mkpane
    rect  221, 0, 679, 640
    ldr   x0, [x28, #G_SPLIT]
    LA    x1, c_back
    mov   x2, #18
    bl    mkbox
    str   x0, [x28, #G_PANE]
    msg   "contentView"
    mov   x19, x0
    // status line
    rect  18, 7, 440, 14                 // wide enough for the line about long texts
    ns    x1, ""
    mov   x2, #2
    mov   x3, #0
    bl    mklabel
    str   x0, [x28, #G_SLEFT]
    mov   x2, #4                         // truncate the tail
    msg   "setLineBreakMode:"
    cls   x0, NSClickGestureRecognizer
    bl    _objc_alloc
    ldr   x2, [x28, #G_CTL]
    selr  x3, "statusClick:"
    msg   "initWithTarget:action:"
    mov   x20, x0
    mov   x2, x0
    ldr   x0, [x28, #G_SLEFT]
    msg   "addGestureRecognizer:"
    mov   x0, x20
    bl    _objc_release
    mov   x0, x19
    rect  401, 7, 260, 14
    ns    x1, ""
    mov   x2, #1
    mov   x3, #2                         // right
    bl    mklabel
    str   x0, [x28, #G_SRIGHT]
    mov   x0, x19
    mov   x1, #0
    ns    x2, "Show Reader"
    selr  x3, "readerView:"
    rect  571, 4, 90, 20
    bl    mkbutton
    str   x0, [x28, #G_VBTN]
    mov   x20, x0
    mov   x2, #12                        // accessory bar action
    msg   "setBezelStyle:"
    mov   x0, x20
    mov   x2, #1                         // small
    msg   "setControlSize:"
    cls   x0, NSFont
    dbl   d0, 11.0
    msg   "systemFontOfSize:"
    mov   x2, x0
    mov   x0, x20
    msg   "setFont:"
    mov   x0, x20
    ns    x2, "Switch between source and reader view (Shift+Cmd+V)"
    msg   "setToolTip:"
    mov   x0, x20
    mov   w2, #1                         // the keyboard stays with the text
    msg   "setRefusesFirstResponder:"
    mov   x0, x20
    mov   w2, #1
    msg   "setHidden:"
    mov   x0, x19
    LA    x1, c_line
    mov   x2, #2
    rect  0, 27, 679, 1
    bl    mkbox
    // find bar
    mov   x0, x19
    LA    x1, c_side
    mov   x2, #10
    rect  0, 600, 679, 40
    bl    mkbox
    str   x0, [x28, #G_BAR]
    mov   w2, #1
    msg   "setHidden:"
    ldr   x0, [x28, #G_BAR]
    msg   "contentView"
    mov   x20, x0
    cls   x0, NSSearchField
    bl    _objc_alloc
    rect  16, 8, 300, 24
    msg   "initWithFrame:"
    str   x0, [x28, #G_FFIELD]
    mov   x21, x0
    mov   x2, #2
    msg   "setAutoresizingMask:"
    mov   x0, x21
    ns    x2, "Find"
    msg   "setPlaceholderString:"
    mov   x0, x21
    ldr   x2, [x28, #G_CTL]
    msg   "setDelegate:"
    mov   x0, x20
    mov   x2, x21
    msg   "addSubview:"
    mov   x0, x21
    bl    _objc_release
    mov   x0, x20
    ns    x1, ""
    mov   x2, #1
    mov   x3, #0
    rect  330, 13, 140, 14
    bl    mklabel
    str   x0, [x28, #G_FCOUNT]
    mov   x0, x20
    ns    x1, "chevron.left"
    ns    x2, "Previous match"
    selr  x3, "findPrevious:"
    rect  506, 8, 34, 24
    bl    mkbutton
    mov   x0, x20
    ns    x1, "chevron.right"
    ns    x2, "Next match"
    selr  x3, "findNext:"
    rect  544, 8, 34, 24
    bl    mkbutton
    mov   x0, x20
    mov   x1, #0
    ns    x2, "Done"
    selr  x3, "findDone:"
    rect  594, 8, 68, 24
    bl    mkbutton
    mov   x0, x20
    LA    x1, c_line
    mov   x2, #2
    rect  0, 0, 679, 1
    bl    mkbox
    // the Replace row. It covers the line under the find bar.
    mov   x0, x19
    LA    x1, c_side
    mov   x2, #10
    rect  0, 564, 679, 37
    bl    mkbox
    str   x0, [x28, #G_RBAR]
    mov   w2, #1
    msg   "setHidden:"
    ldr   x0, [x28, #G_RBAR]
    msg   "contentView"
    mov   x20, x0
    cls   x0, NSTextField
    bl    _objc_alloc
    rect  16, 8, 300, 24
    msg   "initWithFrame:"
    str   x0, [x28, #G_RFIELD]
    mov   x21, x0
    mov   x2, #1                         // NSTextFieldRoundedBezel
    msg   "setBezelStyle:"
    mov   x0, x21
    mov   x2, #2
    msg   "setAutoresizingMask:"
    mov   x0, x21
    msg   "cell"
    mov   w2, #1
    msg   "setUsesSingleLineMode:"
    mov   x0, x21
    ns    x2, "Replace with"
    msg   "setPlaceholderString:"
    mov   x0, x21
    ldr   x2, [x28, #G_CTL]
    msg   "setDelegate:"
    mov   x0, x20
    mov   x2, x21
    msg   "addSubview:"
    mov   x0, x21
    bl    _objc_release
    mov   x0, x20
    mov   x1, #0
    ns    x2, "Replace"
    selr  x3, "replaceOne:"
    rect  498, 8, 80, 24
    bl    mkbutton
    mov   x0, x20
    mov   x1, #0
    ns    x2, "All"
    selr  x3, "replaceAll:"
    rect  594, 8, 68, 24
    bl    mkbutton
    ns    x2, "Replace all matches"
    msg   "setToolTip:"
    mov   x0, x20
    LA    x1, c_line
    mov   x2, #2
    rect  0, 0, 679, 1
    bl    mkbox
    // text system: storage -> layout manager -> container -> text view
    cls   x0, NSTextStorage
    bl    _objc_opt_new
    str   x0, [x28, #G_ST]
    ldr   x0, [x28, #G_LAYCLASS]
    bl    _objc_opt_new
    str   x0, [x28, #G_LM]
    mov   w2, #1
    msg   "setAllowsNonContiguousLayout:"
    ldr   x0, [x28, #G_ST]
    ldr   x2, [x28, #G_LM]
    msg   "addLayoutManager:"
    cls   x0, NSTextContainer
    bl    _objc_alloc
    dbl   d0, 679.0
    dbl   d1, 10000000.0
    msg   "initWithSize:"
    str   x0, [x28, #G_TC]
    mov   w2, #1
    msg   "setWidthTracksTextView:"
    ldr   x0, [x28, #G_LM]
    ldr   x2, [x28, #G_TC]
    msg   "addTextContainer:"
    ldr   x0, [x28, #G_TEXTCLASS]
    bl    _objc_alloc
    rect  0, 0, 679, 612
    ldr   x2, [x28, #G_TC]
    msg   "initWithFrame:textContainer:"
    str   x0, [x28, #G_TV]
    mov   x21, x0
    LA    x22, tvswitches                // plain text, no surprises
1:  ldr   x0, [x22], #8
    cbz   x0, 2f
    ldr   x23, [x22], #8
    bl    _sel_registerName
    mov   x1, x0
    mov   x0, x21
    mov   w2, w23
    bl    _objc_msgSend
    b     1b
2:  mov   x0, x21
    mov   x2, #2
    msg   "setAutoresizingMask:"
    mov   x0, x21
    fmov  d0, xzr
    dbl   d1, 612.0
    msg   "setMinSize:"
    mov   x0, x21
    dbl   d0, 10000000.0
    fmov  d1, d0
    msg   "setMaxSize:"
    col   c_back
    mov   x2, x0
    mov   x0, x21
    msg   "setBackgroundColor:"
    mov   x0, x21
    ldr   x2, [x28, #G_PARA]
    msg   "setDefaultParagraphStyle:"
    mov   w0, #0
    bl    attr
    mov   x2, x0
    mov   x0, x21
    msg   "setTypingAttributes:"
    mov   x0, x21
    ns    x2, "Document"
    msg   "setAccessibilityLabel:"
    cls   x0, NSScrollView
    bl    _objc_alloc
    rect  0, 28, 679, 612
    msg   "initWithFrame:"
    str   x0, [x28, #G_SCROLL]
    mov   x22, x0
    mov   w2, #1
    msg   "setHasVerticalScroller:"
    mov   x0, x22
    mov   w2, #1
    msg   "setAutohidesScrollers:"
    mov   x0, x22
    mov   x2, #18
    msg   "setAutoresizingMask:"
    col   c_back
    mov   x2, x0
    mov   x0, x22
    msg   "setBackgroundColor:"
    mov   x0, x22
    mov   x2, x21
    msg   "setDocumentView:"
    mov   x0, x19
    mov   x2, x22
    msg   "addSubview:"
    mov   x0, x22
    msg   "contentView"
    str   x0, [x28, #G_CLIP]
    mov   x23, x0
    mov   w2, #1
    msg   "setPostsBoundsChangedNotifications:"
    mov   x0, x23
    mov   w2, #1
    msg   "setPostsFrameChangedNotifications:"
    ext   x1, _NSViewBoundsDidChangeNotification
    selr  x2, "clipScrolled:"
    mov   x0, x23
    bl    observe
    ext   x1, _NSViewFrameDidChangeNotification
    selr  x2, "clipResized:"
    mov   x0, x23
    bl    observe
    ldr   x0, [x28, #G_ST]
    ldr   x2, [x28, #G_CTL]
    msg   "setDelegate:"
    mov   x0, x21
    ldr   x2, [x28, #G_CTL]
    msg   "setDelegate:"
    RETN
.macro SWITCH name, on
    .section __TEXT,__cstring,cstring_literals
Lsw\@: .asciz "\name"
    .section __DATA,__const
    .quad Lsw\@, \on
.endm
    .section __DATA,__const
    .p2align 3
tvswitches:
SWITCH "setRichText:", 0
SWITCH "setImportsGraphics:", 0
SWITCH "setUsesFontPanel:", 0
SWITCH "setAllowsUndo:", 1
SWITCH "setVerticallyResizable:", 1
SWITCH "setHorizontallyResizable:", 0
SWITCH "setAutomaticQuoteSubstitutionEnabled:", 0
SWITCH "setAutomaticDashSubstitutionEnabled:", 0
SWITCH "setAutomaticTextReplacementEnabled:", 0
SWITCH "setAutomaticSpellingCorrectionEnabled:", 0
SWITCH "setAutomaticLinkDetectionEnabled:", 0
SWITCH "setAutomaticDataDetectionEnabled:", 0
SWITCH "setContinuousSpellCheckingEnabled:", 0
SWITCH "setGrammarCheckingEnabled:", 0
SWITCH "setSmartInsertDeleteEnabled:", 0
    .quad 0
.text

// ---- menus, from a table
.macro MSTR label, text
    .section __TEXT,__cstring,cstring_literals
\label: .asciz "\text"
    .section __DATA,__const
.endm
.set MI_SIZE, 48
.macro MENU title                        // starts a menu
    MSTR  Lma\@, "\title"
    .quad 1, Lma\@, 0, 0, 0, 0
.endm
.macro ITEM title, sel, key, mods, mine=0, tag=0
    MSTR  Lia\@, "\title"
    MSTR  Lib\@, "\sel"
    MSTR  Lic\@, "\key"
    .quad 2, Lia\@, Lib\@, Lic\@, \mods, \mine | \tag << 8
.endm
.macro SEPA
    .quad 3, 0, 0, 0, 0, 0
.endm
.set CMD, 1<<20
.set OPT, 1<<19
.set CTRL, 1<<18
.set SHIFT, 1<<17
    .section __DATA,__const
    .p2align 3
menus:
MENU "MarkEdit-asm"
ITEM "About MarkEdit-asm", "orderFrontStandardAboutPanel:", "", 0
SEPA
ITEM "Hide MarkEdit-asm", "hide:", "h", CMD
ITEM "Hide Others", "hideOtherApplications:", "h", CMD|OPT
SEPA
ITEM "Quit MarkEdit-asm", "terminate:", "q", CMD
MENU "File"
ITEM "New", "newDocument:", "n", CMD, 1
ITEM "Open...", "openDocument:", "o", CMD, 1
ITEM "Reopen Last File", "reopenLast:", "t", CMD|SHIFT, 1
SEPA
ITEM "Close", "performClose:", "w", CMD
ITEM "Save", "saveDocument:", "s", CMD, 1
ITEM "Save As...", "saveDocumentAs:", "s", CMD|SHIFT, 1
ITEM "Revert to Saved", "revertToSaved:", "", 0, 1
SEPA
ITEM "Reveal in Finder", "revealFile:", "r", CMD|OPT, 1
ITEM "Copy File Path", "copyPath:", "c", CMD|OPT, 1
MENU "Edit"
ITEM "Undo", "undo:", "z", CMD
ITEM "Redo", "redo:", "z", CMD|SHIFT
SEPA
ITEM "Cut", "cut:", "x", CMD
ITEM "Copy", "copy:", "c", CMD
ITEM "Paste", "paste:", "v", CMD
ITEM "Paste and Match Style", "pasteAsPlainText:", "v", CMD|OPT|SHIFT
ITEM "Delete", "delete:", "", 0
ITEM "Select All", "selectAll:", "a", CMD
ITEM "Select Line", "selectParagraph:", "l", CMD|SHIFT
SEPA
ITEM "Find...", "findShow:", "f", CMD, 1
ITEM "Find and Replace...", "replaceShow:", "f", CMD|OPT, 1
ITEM "Find Next", "findNext:", "g", CMD, 1
ITEM "Find Previous", "findPrevious:", "g", CMD|SHIFT, 1
ITEM "Jump to Selection", "centerSelectionInVisibleArea:", "j", CMD
SEPA
ITEM "Go to Line...", "goToLine:", "l", CMD, 1
ITEM "Go Back", "goBack:", "[", CMD, 1
ITEM "Delete Line", "deleteLine:", "k", CMD|SHIFT, 1
ITEM "Join Lines", "joinLines:", "j", CTRL, 1
ITEM "Duplicate Line", "duplicateLine:", "d", CMD|SHIFT, 1
ITEM "Move Line Up", "moveLineUp:", "\357\234\200", CMD|CTRL, 1
ITEM "Move Line Down", "moveLineDown:", "\357\234\201", CMD|CTRL, 1
SEPA
ITEM "Check Spelling While Typing", "toggleContinuousSpellChecking:", "", 0
MENU "Format"
ITEM "Bold", "format:", "b", CMD, 1, F_BOLD
ITEM "Italic", "format:", "i", CMD, 1, F_ITALIC
ITEM "Strikethrough", "format:", "x", CMD|SHIFT, 1, F_STRIKE
ITEM "Inline Code", "format:", "e", CMD, 1, F_CODE
ITEM "Code Block", "codeBlock:", "e", CMD|OPT, 1
ITEM "Link", "insertLink:", "k", CMD, 1
ITEM "Image", "insertImage:", "i", CMD|SHIFT, 1
ITEM "Horizontal Line", "insertRule:", "", 0, 1
SEPA
ITEM "Heading 1", "format:", "1", CMD, 1, F_H1
ITEM "Heading 2", "format:", "2", CMD, 1, F_H1+1
ITEM "Heading 3", "format:", "3", CMD, 1, F_H1+2
ITEM "Heading 4", "format:", "4", CMD, 1, F_H1+3
ITEM "Heading 5", "format:", "5", CMD, 1, F_H1+4
ITEM "Heading 6", "format:", "6", CMD, 1, F_H1+5
SEPA
ITEM "Quote", "format:", "'", CMD, 1, F_QUOTE
ITEM "Bullet List", "format:", "8", CMD|SHIFT, 1, F_BULLET
ITEM "Numbered List", "format:", "7", CMD|SHIFT, 1, F_NUMBER
ITEM "To-do List", "format:", "9", CMD|SHIFT, 1, F_TODO
ITEM "Mark To-do as Done", "toggleTask:", "\r", CMD, 1
MENU "View"
ITEM "Reader View", "readerView:", "v", CMD|SHIFT, 1
ITEM "Structure", "treeView:", "v", CMD|OPT, 1
ITEM "Open All", "treeOpen:", "\357\234\203", CMD|OPT, 1
ITEM "Close All", "treeClose:", "\357\234\202", CMD|OPT, 1
ITEM "Copy Path of Node", "copyNode:", "c", CMD|SHIFT, 1
ITEM "Copy Value of Node", "copyValue:", "c", CMD|OPT|SHIFT, 1
ITEM "Outline", "toggleOutline:", "s", CMD|CTRL, 1
ITEM "Previous Heading", "previousHeading:", "\357\234\200", CMD|OPT, 1
ITEM "Next Heading", "nextHeading:", "\357\234\201", CMD|OPT, 1
SEPA
ITEM "Bigger Text", "textBigger:", "+", CMD, 1
ITEM "Bigger Text", "textBigger:", "=", CMD, 3
ITEM "Smaller Text", "textSmaller:", "-", CMD, 1
ITEM "Normal Text Size", "textActual:", "0", CMD, 1
SEPA
ITEM "Enter Full Screen", "toggleFullScreen:", "f", CMD|CTRL
MENU "Window"
ITEM "Minimize", "performMiniaturize:", "m", CMD
ITEM "Zoom", "performZoom:", "", 0
ITEM "Keep on Top", "keepOnTop:", "", 0, 1
MENU "Help"                              // macOS puts its menu search there
    .quad 0
.text

.globl mkmenus, visible
FN mkmenus
    cls   x0, NSMenu
    bl    _objc_opt_new
    mov   x19, x0
    LA    x20, menus
    mov   x21, #0                        // menu being filled
1:  ldr   x9, [x20]
    cbz   x9, 9f
    cmp   x9, #2
    b.eq  2f
    b.hi  3f
    ldr   x0, [x20, #8]                  // a new menu and its item in the bar
    bl    nsc
    mov   x22, x0
    cls   x0, NSMenu
    bl    _objc_alloc
    mov   x2, x22
    msg   "initWithTitle:"
    mov   x21, x0
    cls   x0, NSMenuItem
    bl    _objc_opt_new
    mov   x23, x0
    mov   x2, x21
    msg   "setSubmenu:"
    mov   x0, x19
    mov   x2, x23
    msg   "addItem:"
    mov   x0, x23
    bl    _objc_release
    mov   x0, x21
    bl    _objc_release                  // the item holds it
    b     8f
2:  ldr   x0, [x20, #8]
    bl    nsc
    mov   x22, x0
    ldr   x0, [x20, #24]
    bl    nsc
    mov   x23, x0
    ldr   x0, [x20, #16]
    bl    _sel_registerName
    mov   x3, x0
    mov   x2, x22
    mov   x4, x23
    mov   x0, x21
    msg   "addItemWithTitle:action:keyEquivalent:"
    mov   x24, x0
    ldr   x2, [x20, #32]
    msg   "setKeyEquivalentModifierMask:"
    ldr   x25, [x20, #40]
    tbz   x25, #0, 8f
    mov   x0, x24
    ldr   x2, [x28, #G_CTL]
    msg   "setTarget:"
    mov   x0, x24
    lsr   x2, x25, #8
    msg   "setTag:"
    tbz   x25, #1, 8f                    // a second key for the item before it
    mov   x0, x24
    mov   w2, #1
    msg   "setHidden:"
    mov   x0, x24
    mov   w2, #1
    msg   "setAllowsKeyEquivalentWhenHidden:"
    b     8f
3:  cls   x0, NSMenuItem
    msg   "separatorItem"
    mov   x2, x0
    mov   x0, x21
    msg   "addItem:"
8:  add   x20, x20, #MI_SIZE
    b     1b
9:  ldr   x0, [x28, #G_APP]
    mov   x2, x19
    msg   "setMainMenu:"
    mov   x0, x19
    bl    q_setup
    mov   x0, x19
    bl    _objc_release
    RETN

// ---- the controller class: every delegate method and action of the window
.macro METHOD sel, imp, types
    MSTR  Lme\@, "\sel"
    MSTR  Lmt\@, "\types"
    .quad Lme\@, \imp, Lmt\@
.endm
    .section __DATA,__const
    .p2align 3
methods:
METHOD "textDidChange:", m_changed, "v@:@"
METHOD "textViewDidChangeSelection:", m_selected, "v@:@"
METHOD "textView:shouldChangeTextInRange:replacementString:", m_should, "B@:@{_NSRange=QQ}@"
METHOD "textStorage:didProcessEditing:range:changeInLength:", m_processed, "v@:@Q{_NSRange=QQ}q"
METHOD "refreshLate:", m_late, "v@:@"
METHOD "styleMore:", m_more, "v@:@"
METHOD "clipScrolled:", m_scrolled, "v@:@"
METHOD "clipResized:", m_resized, "v@:@"
METHOD "numberOfRowsInTableView:", m_rows, "q@:@"
METHOD "tableView:viewForTableColumn:row:", m_cell, "@@:@@q"
METHOD "tableViewSelectionDidChange:", m_side, "v@:@"
METHOD "outlineClick:", m_click, "v@:@"
METHOD "format:", m_format, "v@:@"
METHOD "openDocument:", m_open, "v@:@"
METHOD "application:openFile:", m_openfile, "B@:@@"
METHOD "saveDocument:", m_save, "v@:@"
METHOD "saveDocumentAs:", m_saveas, "v@:@"
METHOD "findShow:", m_find, "v@:@"
METHOD "findNext:", m_next, "v@:@"
METHOD "findPrevious:", m_prev, "v@:@"
METHOD "findDone:", m_done, "v@:@"
METHOD "controlTextDidChange:", m_ftyped, "v@:@"
METHOD "control:textView:doCommandBySelector:", m_fkey, "B@:@@:"
METHOD "replaceShow:", r_show, "v@:@"
METHOD "replaceOne:", r_one, "v@:@"
METHOD "replaceAll:", r_all, "v@:@"
METHOD "goBack:", r_back, "v@:@"
METHOD "placeBack:", r_place, "v@:@"
METHOD "reopenLast:", q_last, "v@:@"
METHOD "windowWillStartLiveResize:", r_hold, "v@:@"
METHOD "windowDidEndLiveResize:", r_release, "v@:@"
METHOD "windowWillEnterFullScreen:", r_hold, "v@:@"
METHOD "windowDidEnterFullScreen:", r_release, "v@:@"
METHOD "windowWillExitFullScreen:", r_hold, "v@:@"
METHOD "windowDidExitFullScreen:", r_release, "v@:@"
METHOD "toggleOutline:", m_side_toggle, "v@:@"
METHOD "readerView:", m_reader, "v@:@"
METHOD "treeView:", m_tree, "v@:@"
METHOD "treeOpen:", m_treeopen, "v@:@"
METHOD "treeClose:", m_treeclose, "v@:@"
METHOD "copyNode:", m_treepath, "v@:@"
METHOD "copyValue:", m_treevalue, "v@:@"
METHOD "validateMenuItem:", m_valid, "B@:@"
METHOD "windowWillReturnUndoManager:", m_undoer, "@@:@"
METHOD "splitView:constrainMinCoordinate:ofSubviewAt:", m_smin, "d@:@dq"
METHOD "splitView:constrainMaxCoordinate:ofSubviewAt:", m_smax, "d@:@dq"
METHOD "splitView:effectiveRect:forDrawnRect:ofDividerAtIndex:", m_sgrab, "{CGRect={CGPoint=dd}{CGSize=dd}}@:@{CGRect={CGPoint=dd}{CGSize=dd}}{CGRect={CGPoint=dd}{CGSize=dd}}q"
METHOD "splitView:shouldAdjustSizeOfSubview:", m_sresize, "B@:@@"
METHOD "splitView:shouldHideDividerAtIndex:", m_snoline, "B@:@q"
METHOD "windowShouldClose:", m_shouldclose, "B@:@"
METHOD "applicationShouldTerminate:", m_shouldquit, "Q@:@"
METHOD "applicationShouldTerminateAfterLastWindowClosed:", m_yes, "B@:@"
METHOD "applicationSupportsSecureRestorableState:", m_yes, "B@:@"
METHOD "tableView:rowViewForRow:", m_row, "@@:@q"
METHOD "textView:shouldSetSpellingState:range:", q_spelled, "q@:@q{_NSRange=QQ}"
METHOD "textView:doCommandBySelector:", q_command, "B@:@:"
METHOD "newDocument:", q_new, "v@:@"
METHOD "openRecent:", q_recent, "v@:@"
METHOD "clearRecent:", q_clear, "v@:@"
METHOD "noteRecent:", q_noted, "v@:@"
METHOD "menuNeedsUpdate:", q_recents, "v@:@"
METHOD "menuHasKeyEquivalent:forEvent:target:action:", q_nokeys, "B@:@@^@^:"
METHOD "revertToSaved:", q_revert, "v@:@"
METHOD "revealFile:", q_reveal, "v@:@"
METHOD "copyPath:", q_copypath, "v@:@"
METHOD "statusClick:", q_ruler, "v@:@"
METHOD "insertLink:", q_link, "v@:@"
METHOD "insertImage:", q_link, "v@:@"
METHOD "insertRule:", l_rule, "v@:@"
METHOD "joinLines:", l_join, "v@:@"
METHOD "toggleTask:", q_task, "v@:@"
METHOD "goToLine:", l_goto, "v@:@"
METHOD "deleteLine:", l_delete, "v@:@"
METHOD "duplicateLine:", l_double, "v@:@"
METHOD "moveLineUp:", l_up, "v@:@"
METHOD "moveLineDown:", l_down, "v@:@"
METHOD "codeBlock:", l_fence, "v@:@"
METHOD "previousHeading:", l_previous, "v@:@"
METHOD "nextHeading:", l_next, "v@:@"
METHOD "keepOnTop:", l_ontop, "v@:@"
METHOD "splitViewDidResizeSubviews:", q_split, "v@:@"
METHOD "textBigger:", q_bigger, "v@:@"
METHOD "textSmaller:", q_smaller, "v@:@"
METHOD "textActual:", q_actual, "v@:@"
METHOD "applicationDidBecomeActive:", q_active, "v@:@"
METHOD "windowDidBecomeKey:", q_active, "v@:@"
METHOD "view:stringForToolTip:point:userData:", q_tip, "@@:@q{CGPoint=dd}^v"
    .quad 0
rowmethods:
METHOD "drawSelectionInRect:", r_select, "v@:{CGRect={CGPoint=dd}{CGSize=dd}}"
METHOD "isEmphasized", r_no, "B@:"
    .quad 0
layoutmethods:
METHOD "drawBackgroundForGlyphRange:atPoint:", l_back, "v@:{_NSRange=QQ}{CGPoint=dd}"
METHOD "fillBackgroundRectArray:count:forCharacterRange:color:", l_fill, "v@:^{CGRect={CGPoint=dd}{CGSize=dd}}Q{_NSRange=QQ}@"
    .quad 0
textmethods:
METHOD "paste:", q_paste, "v@:@"
METHOD "pasteAsPlainText:", q_read, "v@:@"
METHOD "mouseDown:", k_mouse, "v@:@"
METHOD "magnifyWithEvent:", q_pinch, "v@:@"
METHOD "readSelectionFromPasteboard:", q_read, "B@:@"
METHOD "toggleContinuousSpellChecking:", q_spell, "v@:@"
METHOD "selectParagraph:", q_line, "v@:@"
    .quad 0
splitmethods:
METHOD "dividerColor", d_color, "@@:"
METHOD "drawRect:", d_draw, "v@:{CGRect={CGPoint=dd}{CGSize=dd}}"
    .quad 0
.text

// mkclass(x0 superclass, x1 name, x2 method table) -> x0 class
FN mkclass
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

FN mkcontroller
    cls   x0, NSObject
    cstr  x1, "MeditController"
    LA    x2, methods
    bl    mkclass
    bl    _objc_opt_new
    str   x0, [x28, #G_CTL]              // delegates are weak: this reference lives as long as the process
    cls   x0, NSUndoManager
    bl    _objc_opt_new
    str   x0, [x28, #G_UNDO]
    cls   x0, NSUndoManager
    bl    _objc_opt_new
    str   x0, [x28, #G_UNDO0]
    cls   x0, NSTableRowView
    cstr  x1, "MeditRow"
    LA    x2, rowmethods
    bl    mkclass
    str   x0, [x28, #G_ROWCLASS]
    cls   x0, NSLayoutManager
    cstr  x1, "MeditLayout"
    LA    x2, layoutmethods
    bl    mkclass
    str   x0, [x28, #G_LAYCLASS]
    cls   x0, NSSplitView
    cstr  x1, "MeditSplit"
    LA    x2, splitmethods
    bl    mkclass
    str   x0, [x28, #G_SPLITCLASS]
    cls   x0, NSTextView
    cstr  x1, "MeditText"
    LA    x2, textmethods
    bl    mkclass
    str   x0, [x28, #G_TEXTCLASS]
    RETN

// ---- small overrides: a link from a pasted address, a quiet outline selection, rounded inline code, the divider colour
FN r_select                              // MeditRow drawSelectionInRect:
    msg   "bounds"
    fmov  d4, #8.0
    fadd  d0, d0, d4
    fsub  d2, d2, d4
    fsub  d2, d2, d4
    fmov  d4, #1.0
    fadd  d1, d1, d4
    fsub  d3, d3, d4
    fsub  d3, d3, d4
    LA    x0, c_select
    bl    fillround
    RETN
r_no:                                    // MeditRow isEmphasized: titles keep their colour
    mov   w0, #0
    ret
FN d_color                               // MeditSplit dividerColor
    col   c_divider
    RETN
FN d_draw, 32                            // MeditSplit drawRect: a hidden window has no divider layer
    stp   d0, d1, [sp]
    stp   d2, d3, [sp, #16]
    col   c_divider
    msg   "setFill"
    ldp   d0, d1, [sp]
    ldp   d2, d3, [sp, #16]
    bl    _NSRectFill
    RETN

// fillround(x0 colour block, d0-d3 rectangle): radius 5
FN fillround, 32
    stp   d0, d1, [sp]
    stp   d2, d3, [sp, #16]
    bl    color
    msg   "setFill"
    ldp   d0, d1, [sp]
    ldp   d2, d3, [sp, #16]
    fmov  d4, #5.0
    fmov  d5, #5.0
    cls   x0, NSBezierPath
    msg   "bezierPathWithRoundedRect:xRadius:yRadius:"
    msg   "fill"
    RETN

// MeditLayout fillBackgroundRectArray:count:forCharacterRange:color: inline code gets a pill without the line spacing
FN l_fill, 16
    mov   x19, x0
    mov   x20, x1
    mov   x21, x2
    mov   x22, x3
    mov   x23, x4
    mov   x24, x5
    mov   x25, x6
    ldr   w9, [x28, #G_KIND]
    cbnz  w9, 2f
    ldr   x9, [x28, #G_CODEBG]
    cmp   x6, x9
    b.ne  2f
1:  cbz   x22, 9f
    ldp   d0, d1, [x21]
    ldp   d2, d3, [x21, #16]
    fmov  d4, #5.0
    fsub  d3, d3, d4
    LA    x0, c_codebg
    bl    fillround
    add   x21, x21, #32
    sub   x22, x22, #1
    b     1b
2:  cls   x9, NSLayoutManager
    stp   x19, x9, [sp]                  // struct objc_super
    mov   x0, sp
    mov   x1, x20
    mov   x2, x21
    mov   x3, x22
    mov   x4, x23
    mov   x5, x24
    mov   x6, x25
    bl    _objc_msgSendSuper
9:  RETN


// MeditLayout drawBackgroundForGlyphRange:atPoint: one rounded box behind each code block, over the full text width.
// (An NSTextBlock would do the same and costs 6 ms more for each key press.)
FN l_back, 80
    mov   x19, x0
    mov   x20, x1
    mov   x21, x2
    mov   x22, x3
    stp   d0, d1, [sp]
    ldr   w9, [x28, #G_KIND]             // boxes are for markdown only
    cbnz  w9, 8f
    mov   x4, #0
    msg   "characterRangeForGlyphRange:actualGlyphRange:"
    mov   x23, x0                        // unit
    add   x24, x0, x1                    // end
    ldr   x9, [x28, #G_CURLEN]
    cmp   x24, x9
    csel  x24, x24, x9, ls
    ldr   x25, [x28, #G_CUR]
1:  cmp   x23, x24                       // first unit of a box
    b.hs  8f
    ldrb  w10, [x25, x23]
    INBOX w10
    b.ls  2f
    add   x23, x23, #1
    b     1b
2:  mov   x26, x23
3:  add   x26, x26, #1
    cmp   x26, x24
    b.hs  4f
    ldrb  w10, [x25, x26]
    INBOX w10
    b.ls  3b
4:  mov   x0, x23                        // box = units x23 to x26
    bl    lineof
    fmov  d4, #3.0                       // a little air above; far more if the block began further up
    cbz   x23, 5f
    add   x9, x25, x23
    ldurb w10, [x9, #-1]
    INBOX w10
    b.hi  5f
    fmov  d4, #24.0
5:  fsub  d1, d1, d4
    str   d1, [sp, #16]
    sub   x0, x26, #1
    bl    lineof
    fadd  d1, d1, d3
    fmov  d4, #1.0
    ldr   x9, [x28, #G_CURLEN]
    cmp   x26, x9
    b.hs  6f
    ldrb  w10, [x25, x26]
    INBOX w10
    b.hi  6f
    fmov  d4, #24.0
6:  fadd  d1, d1, d4
    str   d1, [sp, #24]
    ldr   x0, [x28, #G_TC]
    msg   "size"
    fmov  d2, d0
    ldp   d0, d1, [sp]
    ldp   d4, d5, [sp, #16]
    fsub  d3, d5, d4
    fadd  d1, d1, d4
    LA    x0, c_block
    bl    fillround
    mov   x23, x26
    b     1b
8:  cls   x9, NSLayoutManager
    stp   x19, x9, [sp, #48]             // struct objc_super
    add   x0, sp, #48
    mov   x1, x20
    mov   x2, x21
    mov   x3, x22
    ldp   d0, d1, [sp]
    bl    _objc_msgSendSuper
    RETN

// lineof(x0 unit) -> d0-d3 rectangle of its line
FN lineof
    mov   x2, x0
    ldr   x0, [x28, #G_LM]
    msg   "glyphIndexForCharacterAtIndex:"
    mov   x2, x0
    mov   x3, #0
    ldr   x0, [x28, #G_LM]
    msg   "lineFragmentRectForGlyphAtIndex:effectiveRange:"
    RETN

FN m_row                                 // tableView:rowViewForRow:
    ldr   x0, [x28, #G_ROWCLASS]
    bl    _objc_opt_new
    bl    _objc_autorelease
    RETN

.set MAX_PARSE, 1<<28                    // 256 MiB; see reserve
// app_setup(): everything but showing the window. Call once, inside an autorelease pool.
FN app_setup, 32
    LA    x19, _app_G                    // arenas: address space only, pages come with use
    mov   w20, #G_ARENAS
    LA    x21, reserve
1:  mov   x0, x19
    ldr   x1, [x21], #8
    bl    _ar_init
    add   x19, x19, #A_SIZE
    subs  w20, w20, #1
    b.ne  1b
    mov   x9, #1
    str   x9, [x28, #G_EOL]
    mov   x9, #MAX_PARSE
    str   x9, [x28, #G_MAX]
    mov   w9, #PT_BODY
    str   w9, [x28, #G_PT]
    cls   x0, NSApplication
    msg   "sharedApplication"
    str   x0, [x28, #G_APP]
    ext   x9, _NSAppearanceNameAqua
    ext   x10, _NSAppearanceNameDarkAqua
    stp   x9, x10, [sp]
    cls   x0, NSArray
    mov   x2, sp
    mov   x3, #2
    msg   "arrayWithObjects:count:"
    bl    _objc_retain
    str   x0, [x28, #G_NAMES]
    cstr  x0, "MEDIT_APPEARANCE"         // light or dark, else the system decides
    bl    _getenv
    cbz   x0, 3f
    ldrb  w9, [x0]
    ldp   x2, x10, [sp]
    cmp   w9, #'l'
    b.eq  2f
    cmp   w9, #'d'
    b.ne  3f
    mov   x2, x10
2:  cls   x0, NSAppearance
    msg   "appearanceNamed:"
    mov   x2, x0
    ldr   x0, [x28, #G_APP]
    msg   "setAppearance:"
3:  cstr  x0, "MEDIT_VIEW"               // source or reader, else the kind of file decides
    bl    _getenv
    cbz   x0, 5f
    ldrb  w9, [x0]
    mov   w10, #1
    cmp   w9, #'s'
    b.eq  4f
    mov   w10, #2
    cmp   w9, #'r'
    b.ne  5f
4:  str   w10, [x28, #G_VIEWPREF]
5:  bl    mkcontroller
    bl    paragraphs
    cls   x0, NSWindow
    bl    _objc_alloc
    rect  0, 0, 900, 640
    mov   x2, #15                        // titled, closable, miniaturizable, resizable
    mov   x3, #2                         // buffered
    mov   w4, #0
    msg   "initWithContentRect:styleMask:backing:defer:"
    str   x0, [x28, #G_WIN]
    mov   x19, x0
    mov   w2, #0
    msg   "setReleasedWhenClosed:"
    mov   x0, x19
    ns    x2, "Untitled"
    msg   "setTitle:"
    mov   x0, x19
    dbl   d0, 520.0
    dbl   d1, 320.0
    msg   "setContentMinSize:"
    mov   x0, x19
    mov   x2, #2                         // one window, no tabs
    msg   "setTabbingMode:"
    mov   x0, x19
    ldr   x2, [x28, #G_CTL]
    msg   "setDelegate:"
    ldr   x0, [x28, #G_SPLITCLASS]
    bl    _objc_alloc
    rect  0, 0, 900, 640
    msg   "initWithFrame:"
    str   x0, [x28, #G_SPLIT]
    mov   x20, x0
    mov   w2, #1
    msg   "setVertical:"
    mov   x0, x20
    mov   x2, #2                         // thin divider
    msg   "setDividerStyle:"
    bl    mkside
    bl    mkpane
    mov   x0, x20
    ldr   x2, [x28, #G_CTL]
    msg   "setDelegate:"
    mov   x0, x19
    mov   x2, x20
    msg   "setContentView:"
    mov   x0, x20
    msg   "adjustSubviews"
    bl    fit
    mov   x0, x19
    ldr   x2, [x28, #G_TV]
    msg   "makeFirstResponder:"
    bl    app_refresh
    RETN
    .const
    .p2align 3
.set GB, 1<<30
// An arena that fills up ends the process, and the unsaved text with it. So: at most MAX_PARSE bytes go to the parser, and
// per byte of that it gets 256 bytes for nodes (it needs 32), 256 for scratch (the command line gives 96), 256 for the
// outline text (18: "#\n" makes a line of 36). Find takes any text: at most 32 bytes per byte of 4 GB, matches 8.
reserve: .quad 4*GB, 64*GB, 64*GB, 64*GB, 64*GB, 24*GB, 160*GB, 40*GB, 5*GB, 5*GB, 5*GB, 5*GB, 2*GB
.text

// ================================================================ entry points

// load_or_say(x0 path) -> w0 0, or 2 after one line on stderr
FN load_or_say, 16
    mov   x19, x0
    bl    app_load
    cbz   w0, 9f
    cstr  x20, "not valid UTF-8"
    tbnz  w0, #31, 1f
    bl    _strerror
    mov   x20, x0
1:  stp   x19, x20, [sp]
    adrp  x9, ___stderrp@GOTPAGE
    ldr   x9, [x9, ___stderrp@GOTPAGEOFF]
    ldr   x0, [x9]
    cstr  x1, "medit: %s: %s\n"
    bl    _fprintf
    mov   w0, #2
9:  RETN

// _app_main(x0 path or 0) -> w0
FN _app_main
    mov   x19, x0
    bl    _objc_autoreleasePoolPush
    mov   x20, x0
    bl    app_setup
    bl    q_start
    cbz   x19, 1f
    mov   x0, x19
    bl    load_or_say
    cbnz  w0, 9f
1:  ldr   x0, [x28, #G_APP]
    mov   x2, #0                         // a normal app, although there is no bundle
    msg   "setActivationPolicy:"
    bl    mkmenus
    ldr   x0, [x28, #G_APP]
    ldr   x2, [x28, #G_CTL]
    msg   "setDelegate:"
    cbz   x19, 2f
    bl    q_note
2:  ldr   x0, [x28, #G_WIN]
    msg   "center"
    ldr   x0, [x28, #G_WIN]              // the last size and place, if there is one
    ns    x2, "main"
    msg   "setFrameAutosaveName:"
    ldr   x0, [x28, #G_WIN]
    mov   x2, #0
    msg   "makeKeyAndOrderFront:"
    cbz   x19, 3f
    bl    q_return
3:  ldr   x0, [x28, #G_APP]
    mov   w2, #1
    msg   "activateIgnoringOtherApps:"
    mov   x0, x20
    bl    _objc_autoreleasePoolPop
    ldr   x0, [x28, #G_APP]
    msg   "run"
    mov   w0, #0
9:  RETN

// _app_snapshot(x0 md path, x1 png path) -> w0. The real window content, never shown, drawn at 2 pixels per point.
FN _app_snapshot
    mov   x19, x0
    mov   x20, x1
    bl    _objc_autoreleasePoolPush
    mov   x21, x0
    bl    app_setup
    mov   x0, x19
    bl    load_or_say
    mov   w22, w0
    cbnz  w0, 9f
    mov   x0, x20
    bl    app_shoot
    mov   w22, w0
9:  mov   x0, x21
    bl    _objc_autoreleasePoolPop
    mov   w0, w22
    RETN

// app_shoot(x0 png path) -> w0 0 or 2
.globl app_shoot
FN app_shoot, 48
    mov   x19, x0
    bl    app_flush
    ldr   x0, [x28, #G_SPLIT]
    msg   "layoutSubtreeIfNeeded"
    cls   x0, NSBitmapImageRep
    bl    _objc_alloc
    ext   x9, _NSCalibratedRGBColorSpace
    mov   x2, #0                         // planes
    mov   x3, #1800
    mov   x4, #1280
    mov   x5, #8
    mov   x6, #4
    mov   w7, #1                         // alpha
    str   xzr, [sp]                      // planar NO (one byte), then 8-byte slots
    str   x9, [sp, #8]
    str   xzr, [sp, #16]
    str   xzr, [sp, #24]
    msg   "initWithBitmapDataPlanes:pixelsWide:pixelsHigh:bitsPerSample:samplesPerPixel:hasAlpha:isPlanar:colorSpaceName:bytesPerRow:bitsPerPixel:"
    mov   x20, x0
    dbl   d0, 900.0
    dbl   d1, 640.0
    msg   "setSize:"
    ldr   x0, [x28, #G_SPLIT]
    msg   "bounds"
    mov   x2, x20
    ldr   x0, [x28, #G_SPLIT]
    msg   "cacheDisplayInRect:toBitmapImageRep:"
    ldr   w9, [x28, #G_READER]           // a page draws in another process: the picture lacks it
    cbz   w9, 2f
    mov   x0, x20
    bl    view_shoot
2:
    cls   x0, NSDictionary
    msg   "dictionary"
    mov   x3, x0
    mov   x2, #4                         // PNG
    mov   x0, x20
    msg   "representationUsingType:properties:"
    mov   x21, x0
    mov   x0, x19
    bl    nsc
    mov   x2, x0
    mov   w3, #1
    mov   x0, x21
    msg   "writeToFile:atomically:"
    and   w22, w0, #1
    mov   x0, x20
    bl    _objc_release
    cbnz  w22, 1f
    str   x19, [sp]
    adrp  x9, ___stderrp@GOTPAGE
    ldr   x9, [x9, ___stderrp@GOTPAGEOFF]
    ldr   x0, [x9]
    cstr  x1, "medit: %s: could not write the picture\n"
    bl    _fprintf
    mov   w0, #2
    RETN
1:  mov   w0, #0
    RETN
