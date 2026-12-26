// links.s: Cmd+click in the Markdown source: on the box of a to-do, which it marks, or on a link. Web and mail addresses go to the browser, a heading of this document is
// jumped to, a text file next to it opens here. Any other file is only shown in Finder: a click must not start a program.
.include "app_defs.inc"
.globl k_mouse, k_link, k_follow, k_address, _k_url
.zerofill __DATA,__bss,_k_url,8,3           // self-test: the address that would have opened
.text

// k_mouse: MeditText mouseDown:
FN k_mouse, 48
    mov   x19, x0
    mov   x20, x1
    mov   x21, x2
    ldr   w9, [x28, #G_KIND]
    ldr   w10, [x28, #G_READER]
    orr   w9, w9, w10
    cbnz  w9, 8f
    mov   x0, x2
    msg   "modifierFlags"
    ubfx  x0, x0, #17, #4                // Shift Control Option Command
    cmp   x0, #8
    b.ne  8f
    mov   x0, x21
    msg   "clickCount"
    cmp   x0, #1
    b.ne  8f
    mov   x0, x21
    msg   "locationInWindow"
    mov   x0, x19
    mov   x2, #0
    msg   "convertPoint:fromView:"
    stp   d0, d1, [sp, #16]
    mov   x0, x19
    msg   "textContainerOrigin"
    ldp   d2, d3, [sp, #16]
    fsub  d0, d2, d0
    fsub  d1, d3, d1
    stp   d0, d1, [sp, #16]
    ldr   x0, [x28, #G_LM]
    ldr   x2, [x28, #G_TC]
    msg   "glyphIndexForPoint:inTextContainer:"
    mov   x22, x0
    ldr   x0, [x28, #G_LM]
    msg   "numberOfGlyphs"
    cmp   x22, x0
    b.hs  8f
    mov   x2, x22
    mov   x3, #1
    ldr   x4, [x28, #G_TC]
    ldr   x0, [x28, #G_LM]
    msg   "boundingRectForGlyphRange:inTextContainer:"
    ldp   d4, d5, [sp, #16]              // the nearest character may be far: behind the end of a line, for one
    fsub  d4, d4, d0
    fsub  d5, d5, d1
    fcmp  d4, #0.0
    fccmp d5, d3, #8, ge
    b.ge  8f
    fcmp  d5, #0.0
    fccmp d4, d2, #8, ge
    b.ge  8f
    fcmp  d4, #0.0
    b.lt  8f
    fcmp  d5, #0.0
    b.lt  8f
    ldr   x0, [x28, #G_LM]
    mov   x2, x22
    msg   "characterIndexForGlyphAtIndex:"
    mov   x22, x0
    bl    box
    cbnz  w0, 9f
    mov   x0, x22
    bl    k_link
    cbz   x0, 8f
    bl    k_follow
9:  RETN
8:  mov   x0, x19
    mov   x1, x20
    mov   x2, x21
    cls   x9, NSTextView
    stp   x0, x9, [sp]
    mov   x0, sp
    bl    _objc_msgSendSuper
    RETN

// box(x0 unit) -> w0 1 if that is the [ ] of a to-do, which is now done, or open again. The selection stays.
FN box
    mov   x19, x0
    bl    editable
    cbz   w0, 8f
    ldr   w9, [x28, #G_DIRTY]
    ldr   w10, [x28, #G_LATE]
    orr   w9, w9, w10
    cbz   w9, 1f
    bl    app_refresh
1:  ldr   x20, [x28, #G_TEXT]
    ldr   x1, [x28, #G_LEN]
    ldr   x9, [x28, #G_MAX]
    cmp   x1, x9
    b.hi  8f
    mov   x0, x20
    mov   x2, x19
    bl    app_u2b
    mov   x21, x0
    mov   x2, x0
    mov   x0, x20
    ldr   x1, [x28, #G_LEN]
    bl    lineends
    mov   x22, x0
    mov   x23, x1
    ldr   x9, [x28, #G_SB]
    ldrb  w0, [x9, x22]
    bl    incode
    cbnz  w0, 8f
    mov   x0, x20
    mov   x1, x22
    mov   x2, x23
    bl    item
    tbnz  x1, #63, 8f
    tbnz  x3, #63, 8f
    sub   x9, x21, x3
    add   x9, x9, #1
    cmp   x9, #2
    b.hi  8f
    ldr   x0, [x28, #G_TV]
    msg   "selectedRange"
    mov   x2, x0
    mov   x3, x1
    mov   x0, x19
    mov   x1, #0
    bl    q_tasks
    mov   w0, #1
    RETN
8:  mov   w0, #0
    RETN

// k_link(x0 unit) -> x0 address of the link there, x1 its bytes, w2 1 if it stands bare in the text; x0 0 = no link. Walks the
// nodes of the last parse once or twice.
FN k_link, 16
    mov   x19, x0
    ldr   w9, [x28, #G_DIRTY]            // a parse may still be due
    ldr   w10, [x28, #G_LATE]
    orr   w9, w9, w10
    cbz   w9, 1f
    bl    app_refresh
1:  ldr   x9, [x28, #G_LEN]
    ldr   x10, [x28, #G_MAX]
    cmp   x9, x10
    b.hi  8f
    ldr   x0, [x28, #G_TEXT]
    mov   x20, x0
    mov   x1, x9
    mov   x2, x19
    bl    app_u2b
    ldr   x21, [x28, #G_NODE]
    ldr   w22, [x21, #N_END]             // all nodes: the end of the document node
    mov   x23, #-1                       // innermost link
    mov   x24, #-1                       // address under the pointer
    mov   w25, #1                        // and it is not that of a [label]: line
    mov   x9, #0
2:  cmp   x9, x22
    b.hs  4f
    add   x10, x21, x9, lsl #4
    ldp   w11, w12, [x10]
    cmp   w11, w0
    b.hi  4f
    ldp   w13, w14, [x10, #N_KIND]
    cmp   w12, w0
    b.hi  3f
    mov   w9, w14                        // it ends before: past all that is in it
    b     2b
3:  cmp   w13, #K_LinkReference
    csel  w25, wzr, w25, eq
    cmp   w13, #K_URL
    csel  x24, x9, x24, eq
    cmp   w13, #K_Link
    ccmp  w13, #K_Image, #4, ne
    csel  x23, x9, x23, eq
    add   x9, x9, #1
    b     2b
4:  stp   x24, x25, [sp]
    tbnz  x23, #63, 7f
    add   x10, x21, x23, lsl #4
    ldr   w14, [x10, #N_END]
    ldr   w16, [x10, #N_FROM]            // label of a link without one: its words
    ldr   w17, [x10, #N_TO]
    ldr   w13, [x10, #N_KIND]
    cmp   w13, #K_Image
    cinc  w16, w16, eq
    mov   w15, #0                        // marks seen
    add   x9, x23, #1
5:  cmp   x9, x14
    b.hs  6f
    add   x10, x21, x9, lsl #4
    ldp   w11, w12, [x10]
    ldp   w13, w9, [x10, #N_KIND]        // children only
    cmp   w13, #K_URL
    ccmp  w15, #2, #0, eq                // the words can be an address too: the target comes behind [ and ]
    mov   w2, #0
    b.hs  71f
    cmp   w13, #K_LinkMark
    b.ne  51f
    add   w15, w15, #1
    cmp   w15, #2
    csel  w17, w12, w17, eq
    b     5b
51: cmp   w13, #K_LinkLabel
    b.ne  5b
    sub   w13, w12, w11
    cmp   w13, #2                        // []
    b.ls  5b
    mov   w16, w11
    mov   w17, w12
    b     5b
6:  add   x23, x20, x16                  // [label]: look for the line that defines it
    sub   x24, x17, x16
    mov   x19, #0
61: cmp   x19, x22
    b.hs  7f
    add   x10, x21, x19, lsl #4
    ldp   w13, w25, [x10, #N_KIND]
    add   x9, x19, #1
    cmp   w13, #K_LinkReference
    b.eq  62f
    mov   x19, x9
    b     61b
62: add   x10, x21, x9, lsl #4
    ldp   w11, w12, [x10]
    ldr   w13, [x10, #N_KIND]
    sub   w12, w12, w11
    mov   x26, x9
    mov   x19, x25
    cmp   w13, #K_LinkLabel
    ccmp  w12, w24, #0, eq
    b.ne  61b
    add   x0, x20, x11
    mov   x1, x23
    mov   x2, x24
    bl    _strncasecmp
    cbnz  w0, 61b
63: add   x26, x26, #1
    cmp   x26, x25
    b.hs  7f
    add   x10, x21, x26, lsl #4
    ldp   w11, w12, [x10]
    ldr   w13, [x10, #N_KIND]
    cmp   w13, #K_URL
    b.ne  63b
    mov   w2, #0
    b     71f
7:  ldp   x24, x2, [sp]                  // no link around it, or one without a target
    tbnz  x24, #63, 8f
    add   x10, x21, x24, lsl #4
    ldp   w11, w12, [x10]
71: add   x0, x20, x11
    sub   x1, x12, x11
    cmp   x1, #2
    b.ls  9f
    ldrb  w9, [x0]
    cmp   w9, #'<'
    b.ne  9f
    add   x0, x0, #1
    sub   x1, x1, #2
9:  cbz   x1, 8f
    RETN
8:  mov   x0, #0
    RETN

// k_address(x0 unit, x1 units) -> w2 0 if no link is there, 1 if x0 and x1 are where its address stands and how long it is, in
// units, 2 if the address stands elsewhere: [words][label]. At the edge of a link the caret is outside.
FN k_address
    mov   x19, x0
    mov   x27, x0
    add   x20, x0, x1
    mov   w26, w1
    mov   w25, #0                        // 1 = in a [label]: line
    ldr   w9, [x28, #G_DIRTY]            // a parse may still be due
    ldr   w10, [x28, #G_LATE]
    orr   w9, w9, w10
    cbz   w9, 1f
    bl    app_refresh
1:  ldr   x9, [x28, #G_LEN]
    ldr   x10, [x28, #G_MAX]
    cmp   x9, x10
    b.hi  8f
    ldr   x0, [x28, #G_TEXT]
    mov   x1, x9
    mov   x2, x19
    bl    app_u2b
    mov   x19, x0
    ldr   x0, [x28, #G_TEXT]
    ldr   x1, [x28, #G_LEN]
    mov   x2, x20
    bl    app_u2b
    mov   x20, x0
    ldr   x21, [x28, #G_NODE]
    ldr   w22, [x21, #N_END]
    mov   x23, #-1                       // innermost link
    mov   x24, #-1                       // address in the text
    mov   x9, #0
2:  cmp   x9, x22
    b.hs  4f
    add   x10, x21, x9, lsl #4
    ldp   w11, w12, [x10]
    cmp   w11, w19
    b.hi  4f
    ldp   w13, w14, [x10, #N_KIND]
    cmp   w12, w20
    b.hs  3f
    mov   w9, w14
    b     2b
3:  mov   x15, x9
    add   x9, x9, #1
    cmp   w13, #K_LinkReference
    csinc w25, w25, wzr, ne
    cbnz  w26, 31f
    cmp   w11, w19
    ccmp  w12, w20, #4, ne
    b.eq  2b
31: cmp   w13, #K_URL
    b.ne  32f
    cmp   w11, w19                       // a bare address that is selected in full gets words
    ccmp  w12, w20, #0, eq
    ccmp  w25, #0, #0, eq
    csel  x24, x24, x15, eq
    b     2b
32:
    cmp   w13, #K_Link
    ccmp  w13, #K_Image, #4, ne
    csel  x23, x15, x23, eq
    b     2b
4:  tbnz  x23, #63, 7f
    add   x10, x21, x23, lsl #4
    ldp   w16, w17, [x10]
    ldr   w14, [x10, #N_END]
    mov   w15, #0                        // marks seen
    add   x9, x23, #1
5:  cmp   x9, x14
    b.hs  6f
    add   x10, x21, x9, lsl #4
    ldp   w11, w12, [x10]
    ldp   w13, w9, [x10, #N_KIND]        // children only
    cmp   w13, #K_URL
    ccmp  w15, #2, #0, eq
    b.hs  71f
    cmp   w13, #K_LinkMark
    cinc  w15, w15, eq
    b     5b
6:  cmp   w15, #4                        // [words]() has a place for one: between its last two marks
    b.ne  61f
    sub   w11, w17, #1
    mov   w12, w11
    b     72f
61: tbz   x24, #63, 7f                   // [words] in brackets are a link only if a line defines them
    mov   x0, x27
    bl    k_link
    cbz   x0, 8f
62: mov   w2, #2
    RETN
7:  tbz   x24, #63, 73f
    cbnz  w25, 62b
    b     8f
73:
    add   x10, x21, x24, lsl #4
    ldp   w11, w12, [x10]
71: ldr   x9, [x28, #G_TEXT]
    ldrb  w10, [x9, x11]
    cmp   w10, #'<'
    b.ne  72f
    add   w11, w11, #1
    sub   w12, w12, #1
72: mov   x20, x11
    mov   x21, x12
    ldr   x0, [x28, #G_TEXT]
    mov   x1, x20
    bl    app_b2u
    mov   x19, x0
    ldr   x0, [x28, #G_TEXT]
    mov   x1, x21
    bl    app_b2u
    sub   x1, x0, x19
    mov   x0, x19
    mov   w2, #1
9:  RETN
8:  mov   w2, #0
    RETN

// k_follow(x0 address, x1 bytes, w2 1 = it stands bare)
FN k_follow
    mov   x19, x0
    mov   x20, x1
    mov   w25, w2
    bl    _objc_autoreleasePoolPush
    mov   x27, x0
    ldrb  w9, [x19]
    cmp   w9, #'#'
    b.ne  1f
    add   x0, x19, #1
    sub   x1, x20, #1
    bl    heading
    tbnz  x0, #63, 8f
    bl    app_jump
    b     9f
1:  mov   x0, x19
    mov   x1, x20
    mov   w2, w25
    bl    plainly
    cbz   x0, 8f
    mov   x21, x0
    mov   w9, #0                         // GFM links www.x.io and a@x.io with no scheme
    mov   x10, #0
2:  ldrb  w11, [x19, x10]
    cmp   w11, #':'
    b.eq  4f
    cmp   w11, #'/'
    b.eq  3f
    cmp   w11, #'@'
    csinc w9, w9, wzr, ne
    add   x10, x10, #1
    cmp   x10, x20
    b.lo  2b
    ns    x0, "mailto:"
    tst   w9, w25                        // in [a](b@2x.png) it is a file name
    b.ne  31f
3:  cmp   x20, #4
    b.ls  4f
    mov   x0, x19
    cstr  x1, "www."
    mov   x2, #4
    bl    _strncasecmp
    cbnz  w0, 4f
    ns    x0, "https://"
31: mov   x2, x21
    msg   "stringByAppendingString:"
    mov   x21, x0
4:  ldr   x0, [x28, #G_WIN]              // a relative path starts at the folder of the document
    msg   "representedURL"
    mov   x3, x0
    cls   x0, NSURL
    mov   x2, x21
    msg   "URLWithString:relativeToURL:"
    cbz   x0, 8f
    msg   "absoluteURL"
    mov   x22, x0
    msg   "isFileURL"
    tbnz  w0, #0, 6f
    mov   x0, x22
    msg   "scheme"
    msg   "lowercaseString"
    cbz   x0, 8f
    mov   x23, x0
    cls   x0, NSArray
    ns    x2, "http https mailto"
    mov   x0, x2
    ns    x2, " "
    msg   "componentsSeparatedByString:"
    mov   x2, x23
    msg   "containsObject:"
    tbz   w0, #0, 8f
    mov   x0, x22
    bl    seen
    cbnz  w0, 9f
    cls   x0, NSWorkspace
    msg   "sharedWorkspace"
    mov   x2, x22
    msg   "openURL:"
    b     9f
6:  mov   x0, x22
    msg   "path"
    mov   x23, x0
    cbz   x0, 8f
    cls   x0, NSFileManager
    msg   "defaultManager"
    mov   x2, x23
    msg   "fileExistsAtPath:"
    tbz   w0, #0, 8f
    mov   x0, x22
    bl    seen
    cbnz  w0, 9f
    mov   x0, x22
    bl    ours
    cbz   w0, 7f
    mov   x0, x23
    msg   "fileSystemRepresentation"
    bl    app_open
    b     9f
7:  cls   x0, NSArray
    mov   x2, x22
    msg   "arrayWithObject:"
    mov   x23, x0
    cls   x0, NSWorkspace
    msg   "sharedWorkspace"
    mov   x2, x23
    msg   "activateFileViewerSelectingURLs:"
    b     9f
8:  ldr   w9, [x28, #G_TEST]
    cbnz  w9, 9f
    bl    _NSBeep
9:  mov   x0, x27
    bl    _objc_autoreleasePoolPop
    RETN

// plainly(x0 address, x1 bytes, w2 1 = bare) -> x0 NSString. In a link, \( means ( and &amp; means &.
FN plainly
    mov   x19, x0
    mov   x20, x1
    cbnz  w2, 5f
    add   x0, x1, #1
    bl    _malloc
    cbz   x0, 8f
    mov   x21, x0
    mov   x9, #0
    mov   x10, x0
1:  cmp   x9, x20
    b.hs  4f
    ldrb  w11, [x19, x9]
    add   x9, x9, #1
    cmp   w11, #'\\'
    b.ne  3f
    cmp   x9, x20
    b.hs  3f
    ldrb  w12, [x19, x9]
    sub   w13, w12, #'!'                 // ASCII, but no letter, digit or blank
    cmp   w13, #'~' - '!'
    b.hi  3f
    sub   w13, w12, #'0'
    cmp   w13, #10
    b.lo  3f
    orr   w13, w12, #0x20
    sub   w13, w13, #'a'
    cmp   w13, #26
    b.lo  3f
    mov   w11, w12
    add   x9, x9, #1
3:  strb  w11, [x10], #1
    b     1b
4:  mov   x0, x21
    sub   x1, x10, x21
    bl    nsutf
    mov   x22, x0
    mov   x0, x21
    bl    _free
    cbz   x22, 8f
    mov   x0, #0
    mov   x1, x22
    mov   x2, #0
    bl    _CFXMLCreateStringByUnescapingEntities
    mov   x23, x0
    mov   x0, x22
    bl    _objc_autorelease
    mov   x0, x22
    cbz   x23, 9f
    mov   x0, x23
    b     6f
5:  bl    nsutf
    cbz   x0, 9f
6:  bl    _objc_autorelease
9:  RETN
8:  mov   x0, #0
    RETN

FN seen                                  // (x0 NSURL) -> w0 1 in the self-test, which keeps the address and opens nothing
    ldr   w9, [x28, #G_TEST]
    cbz   w9, 8f
    msg   "absoluteString"
    bl    _objc_retain
    LA    x9, _k_url
    str   x0, [x9]
    mov   w0, #1
    RETN
8:  mov   w0, #0
    RETN

FN ours                                  // (x0 file NSURL) -> w0 1 if its name says that it is a text file which this app opens
    mov   x19, x0
    msg   "hasDirectoryPath"
    tbnz  w0, #0, 8f
    mov   x0, x19
    msg   "pathExtension"
    msg   "lowercaseString"
    ns    x2, "txt"
    msg   "isEqualToString:"
    tbnz  w0, #0, 7f
    mov   x0, x19
    msg   "fileSystemRepresentation"
    cstr  x1, ""
    mov   x2, #0
    bl    _t_kind
    cmp   w0, #FT_TEXT                   // what every other name gets
    cset  w0, ne
    RETN
7:  mov   w0, #1
    RETN
8:  mov   w0, #0
    RETN

// heading(x0 name as in #name, x1 bytes) -> x0 entry of the outline, -1 = none. Names as GitHub makes them: lower case, a hyphen for
// a blank, no other marks.
FN heading
    bl    nsutf
    cbz   x0, 8f
    bl    _objc_autorelease
    msg   "stringByRemovingPercentEncoding"
    cbz   x0, 8f
    msg   "lowercaseString"
    msg   "UTF8String"
    cbz   x0, 8f
    mov   x19, x0
    mov   x20, #0
    ldr   x21, [x28, #G_ENT]
1:  ldr   x9, [x28, #G_NTOC]
    cmp   x20, x9
    b.hs  8f
    ldp   x0, x1, [x21, #8]              // title, length
    bl    nsutf
    cbz   x0, 6f
    bl    _objc_autorelease
    msg   "lowercaseString"
    msg   "UTF8String"
    mov   x10, x0
    cbz   x0, 6f
    mov   x12, x19
2:  ldrb  w13, [x10], #1
    cbz   w13, 5f
    cmp   w13, #' '
    mov   w14, #'-'
    csel  w13, w14, w13, eq
    tbnz  w13, #7, 4f
    cmp   w13, #'-'
    b.eq  4f
    cmp   w13, #'_'
    b.eq  4f
    sub   w14, w13, #'0'
    cmp   w14, #10
    b.lo  4f
    sub   w14, w13, #'a'
    cmp   w14, #26
    b.hs  2b
4:  ldrb  w14, [x12], #1
    cmp   w14, w13
    b.eq  2b
    b     6f
5:  ldrb  w14, [x12]
    cbz   w14, 7f
6:  add   x20, x20, #1
    add   x21, x21, #24
    b     1b
7:  mov   x0, x20
    RETN
8:  mov   x0, #-1
    RETN
