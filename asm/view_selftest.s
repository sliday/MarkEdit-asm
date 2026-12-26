// view_selftest.s: drives the reader views of view.s in a window that is never shown.
//   _view_selftest(x0 writable folder) -> w0 number of failures     one line per check, pictures *.png in the folder
// For each FOLDER/case/N.csv, N from 0: shows it, selects all rows, copies them, writes N.out (compare with a CSV reader).
.include "app_defs.inc"
.globl _view_selftest
.zerofill __DATA,__bss,T_,160,3
.set T_BAD, 0
.set T_DIR, 8
.set T_TIME, 16
.set T_SOCK, 24
.set T_PORT, 32
.set T_WEAK, 40
.set T_WEAK2, 48
.set T_JS, 56                            // +1 answer of a script of ours
.set T_FOOT, 64
.set T_SUBS, 72
.section __DATA,__objc_imageinfo,regular,no_dead_strip
    .p2align 2
    .long 0, 0x40
.text

.macro CHECK name                        // w0 != 0 passes
    cstr  x1, "\name"
    bl    check
.endm
.macro TEXT kind, text                   // the document becomes this
    .section __TEXT,__const
Lby\@: .ascii "\text"
Lbe\@:
    .text
    mov   w0, #\kind
    LA    x1, Lby\@
    mov   x2, #Lbe\@ - Lby\@
    bl    settext
.endm
.macro VAR r, sym                        // value of an exported 8-byte variable
    LA    x9, \sym
    ldr   \r, [x9]
.endm

FN check, 16
    LA    x19, T_
    cstr  x9, "ok"
    cbnz  w0, 1f
    cstr  x9, "FAIL"
    ldr   x10, [x19]
    add   x10, x10, #1
    str   x10, [x19]
1:  stp   x9, x1, [sp]
    cstr  x0, "%-4s %s\n"
    bl    _printf
    mov   x0, #0
    bl    _fflush
    RETN

FN path, 32                              // (x0 name) -> "DIR/name", malloc'd
    LA    x9, T_
    ldr   x9, [x9, #T_DIR]
    stp   x9, x0, [sp]
    add   x0, sp, #16
    cstr  x1, "%s/%s"
    bl    _asprintf
    ldr   x0, [sp, #16]
    RETN

tnsc:                                    // C string -> autoreleased NSString
    FRAME 0
    mov   x2, x0
    cls   x0, NSString
    msg   "stringWithUTF8String:"
    UNFRAME

FN settext                               // (w0 kind, x1 bytes, x2 len)
    str   w0, [x28, #G_KIND]
    str   x2, [x28, #G_LEN]
    ldr   x19, [x28, #G_TEXT]
    mov   x20, x2
    mov   x0, x19
    bl    _memcpy
    b     Lpad
FN pad                                   // zeros behind G_LEN bytes that are in place already
    ldr   x19, [x28, #G_TEXT]
    ldr   x20, [x28, #G_LEN]
Lpad:
    movi  v0.2d, #0
    add   x9, x19, x20
    stp   q0, q0, [x9]
    stp   q0, q0, [x9, #32]
    RETN

FN is                                    // (x0 NSString or 0, x1 C string) -> w0 1 if equal
    cbz   x0, 8f
    mov   x19, x0
    mov   x0, x1
    bl    tnsc
    mov   x2, x0
    mov   x0, x19
    msg   "isEqualToString:"
    and   w0, w0, #1
    RETN
8:  mov   w0, #0
    RETN

FN tic
    mov   w0, #8                         // CLOCK_UPTIME_RAW
    bl    _clock_gettime_nsec_np
    LA    x9, T_
    str   x0, [x9, #T_TIME]
    RETN
FN toc, 16                               // (x0 what) prints and returns ms
    mov   x19, x0
    mov   w0, #8
    bl    _clock_gettime_nsec_np
    LA    x9, T_
    ldr   x9, [x9, #T_TIME]
    sub   x20, x0, x9
    movz  x9, #0x4240
    movk  x9, #0xf, lsl #16
    udiv  x20, x20, x9
    stp   x19, x20, [sp]
    cstr  x0, "     %s: %ld ms\n"
    bl    _printf
    mov   x0, x20
    RETN

FN spin                                  // (x0 turns of 20 ms)
    mov   x19, x0
1:  ext   x0, _kCFRunLoopDefaultMode
    dbl   d0, 0.02
    mov   w1, #0
    bl    _CFRunLoopRunInMode
    subs  x19, x19, #1
    b.ne  1b
    RETN
FN untilloaded                           // -> w0 1 if the page is there within 10 s
    mov   w19, #500
1:  mov   x0, #1
    bl    spin
    VAR   w0, _view_loaded
    cbnz  w0, 9f
    subs  w19, w19, #1
    b.ne  1b
    mov   w0, #0
9:  RETN

// picture(x0 file name or 0): the whole window content, with the page if there is one
FN picture, 48
    mov   x19, x0
    bl    _objc_autoreleasePoolPush
    mov   x22, x0
    ldr   x0, [x28, #G_SPLIT]
    msg   "layoutSubtreeIfNeeded"
    cls   x0, NSBitmapImageRep
    bl    _objc_alloc
    ext   x9, _NSCalibratedRGBColorSpace
    mov   x2, #0
    mov   x3, #1800
    mov   x4, #1280
    mov   x5, #8
    mov   x6, #4
    mov   w7, #1
    str   xzr, [sp]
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
    mov   x0, x20
    bl    view_shoot
    cbz   x19, 9f
    cls   x0, NSDictionary
    msg   "dictionary"
    mov   x3, x0
    mov   x2, #4
    mov   x0, x20
    msg   "representationUsingType:properties:"
    mov   x21, x0
    mov   x0, x19
    bl    path
    bl    tnsc
    mov   x2, x0
    mov   w3, #0
    mov   x0, x21
    msg   "writeToFile:atomically:"
9:  mov   x0, x20
    bl    _objc_release
    mov   x0, x22
    bl    _objc_autoreleasePoolPop
    RETN
.macro PICTURE name
    cstr  x0, "\name"
    bl    picture
.endm

FN dark                                  // (w0 1 dark, 0 light)
    ext   x2, _NSAppearanceNameAqua
    ext   x9, _NSAppearanceNameDarkAqua
    cmp   w0, #0
    csel  x2, x2, x9, eq
    cls   x0, NSAppearance
    msg   "appearanceNamed:"
    mov   x2, x0
    ldr   x0, [x28, #G_APP]
    msg   "setAppearance:"
    RETN

FN covers, 32                            // -> w0 1 if one reader view covers the text
    stp   d8, d9, [sp]
    stp   d10, d11, [sp, #16]
    VAR   x19, _view_box
    cbz   x19, 8f
    mov   x0, x19
    msg   "superview"
    mov   x20, x0
    ldr   x0, [x28, #G_SCROLL]
    msg   "superview"
    cmp   x0, x20
    b.ne  8f
    msg   "subviews"
    msg   "count"
    LA    x9, T_
    ldr   x9, [x9, #T_SUBS]
    add   x9, x9, #1
    cmp   x0, x9
    b.ne  8f
    mov   x0, x19
    msg   "frame"
    fmov  d8, d0
    fmov  d9, d1
    fmov  d10, d2
    fmov  d11, d3
    ldr   x0, [x28, #G_SCROLL]
    msg   "frame"
    fcmp  d0, d8
    fccmp d1, d9, #0, eq
    fccmp d2, d10, #0, eq
    fccmp d3, d11, #0, eq
    b.ne  8f
    ldr   x0, [x28, #G_SCROLL]
    msg   "isHidden"
    tbz   w0, #0, 8f
    ldr   x0, [x28, #G_WIN]
    msg   "firstResponder"
    VAR   x9, _view_main
    cmp   x0, x9
    cset  w0, eq
    b     9f
8:  mov   w0, #0
9:  ldp   d8, d9, [sp]
    ldp   d10, d11, [sp, #16]
    RETN
FN gone                                  // -> w0 1 if the text is back
    VAR   x19, _view_box
    cbnz  x19, 8f
    ldr   x0, [x28, #G_SCROLL]
    msg   "superview"
    msg   "subviews"
    msg   "count"
    LA    x9, T_
    ldr   x9, [x9, #T_SUBS]
    cmp   x0, x9
    b.ne  8f
    ldr   x0, [x28, #G_SCROLL]
    msg   "isHidden"
    tbnz  w0, #0, 8f
    ldr   x0, [x28, #G_WIN]
    msg   "firstResponder"
    ldr   x9, [x28, #G_TV]
    cmp   x0, x9
    cset  w0, eq
    RETN
8:  mov   w0, #0
    RETN

FN shows                                 // (x0 C string) -> w0 1 if the text view holds exactly that
    mov   x20, x0
    VAR   x0, _view_main
    cbz   x0, 9f
    msg   "string"
    mov   x1, x20
    bl    is
9:  RETN
FN cellis                                // (x0 column, x1 row, x2 C string) -> w0
    mov   x20, x2
    mov   x2, x0
    mov   x3, x1
    VAR   x0, _view_main
    msg   "preparedCellAtColumn:row:"
    msg   "stringValue"
    mov   x1, x20
    bl    is
    RETN
.macro CELL c, r, text
    mov   x0, #\c
    mov   x1, #\r
    cstr  x2, "\text"
    bl    cellis
.endm
FN needle                                // (x0 C string) into the find field
    bl    tnsc
    mov   x2, x0
    VAR   x0, _view_field
    msg   "setStringValue:"
    RETN
FN hits                                  // (w0 direction, x1 row, x2 C string of the count label) -> w0
    mov   x19, x1
    mov   x20, x2
    bl    view_next
    VAR   x0, _view_main
    msg   "selectedRow"
    cmp   x0, x19
    b.ne  8f
    VAR   x0, _view_count
    msg   "stringValue"
    mov   x1, x20
    bl    is
    RETN
8:  mov   w0, #0
    RETN
.macro HIT dir, row, text
    mov   w0, #\dir
    mov   x1, #\row
    cstr  x2, "\text"
    bl    hits
.endm
FN boardis                               // (x0 C string) -> w0
    mov   x19, x0
    VAR   x0, _view_board
    ext   x2, _NSPasteboardTypeString
    msg   "stringForType:"
    mov   x1, x19
    bl    is
    RETN
FN copyrows                              // (x0 first, x1 count): select and Cmd+C through the responder chain
    mov   x2, x0
    mov   x3, x1
    cls   x0, NSIndexSet
    msg   "indexSetWithIndexesInRange:"
    mov   x2, x0
    mov   w3, #0
    VAR   x0, _view_main
    msg   "selectRowIndexes:byExtendingSelection:"
    ldr   x0, [x28, #G_WIN]              // the find field would copy to the real clipboard
    VAR   x2, _view_main
    msg   "makeFirstResponder:"
    ldr   x0, [x28, #G_WIN]
    msg   "firstResponder"
    selr  x2, "copy:"
    mov   x3, #0
    msg   "tryToPerform:with:"
    RETN

FN footprint, 512                        // -> x0 bytes this process holds
    mov   w9, #93                        // TASK_VM_INFO_COUNT
    str   w9, [sp]
    adrp  x0, _mach_task_self_@GOTPAGE
    ldr   x0, [x0, _mach_task_self_@GOTPAGEOFF]
    ldr   w0, [x0]
    mov   w1, #22                        // TASK_VM_INFO
    add   x2, sp, #16
    mov   x3, sp
    bl    _task_info
    ldr   x0, [sp, #160]                 // phys_footprint, 144 bytes in
    RETN

// churn(w0 times, x1 what): show, show, hide. The views of each round must die, at the latest a second after the last one.
.zerofill __DATA,__bss,T_weak,16*256,3
FN weak                                  // (x0 slot, x1 object)
    LA    x9, T_weak
    add   x0, x9, x0, lsl #3
    bl    _objc_storeWeak
    RETN
FN churn, 32
    mov   w19, w0
    mov   x21, x1
    bl    footprint
    mov   x22, x0
    mov   w20, #0
    bl    tic
1:  bl    _objc_autoreleasePoolPush
    mov   x24, x0
    bl    view_show
    bl    view_show
    lsl   w0, w20, #1
    VAR   x1, _view_box
    bl    weak
    lsl   w0, w20, #1
    add   w0, w0, #1
    VAR   x1, _view_main
    bl    weak
    mov   x0, #0
    bl    picture                        // makes AppKit draw it
    bl    view_hide
    mov   x0, x24
    bl    _objc_autoreleasePoolPop
    mov   x0, #1
    bl    spin
    add   w20, w20, #1
    cmp   w20, w19
    b.lo  1b
    mov   x0, x21
    bl    toc
    mov   x0, #50
    bl    spin
    bl    _objc_autoreleasePoolPush
    mov   x24, x0
    lsl   w20, w19, #1
    mov   w23, #0
2:  sub   w20, w20, #1
    LA    x9, T_weak
    add   x0, x9, x20, lsl #3
    bl    _objc_loadWeak
    cmp   x0, #0
    cinc  w23, w23, ne
    mov   x0, x20
    mov   x1, #0
    bl    weak
    cbnz  w20, 2b
    mov   x0, x24
    bl    _objc_autoreleasePoolPop
    bl    footprint
    sub   x9, x0, x22
    asr   x9, x9, #10
    stp   x23, x9, [sp]
    cstr  x0, "     alive after hide %ld, memory grew %ld KB\n"
    bl    _printf
    cmp   w23, #0
    cset  w0, eq
    RETN

// ================================================================ the page and the network

FN listen_, 32                           // a socket on 127.0.0.1 that only listens: the kernel completes each connection into its backlog
    mov   w0, #2
    mov   w1, #1
    mov   w2, #0
    bl    _socket
    mov   w19, w0
    LA    x20, T_
    str   x19, [x20, #T_SOCK]
    mov   x9, #0x0210                    // length 16, AF_INET, port 0
    movk  x9, #0x007f, lsl #32
    movk  x9, #0x0100, lsl #48
    stp   x9, xzr, [sp]
    mov   x1, sp
    mov   w2, #16
    bl    _bind
    mov   w0, w19
    mov   w1, #128
    bl    _listen
    mov   w9, #16
    str   w9, [sp, #16]
    mov   w0, w19
    mov   x1, sp
    add   x2, sp, #16
    bl    _getsockname
    ldrh  w9, [sp, #2]
    rev16 w9, w9
    str   x9, [x20, #T_PORT]
    mov   x9, #4                         // O_NONBLOCK
    str   x9, [sp]
    mov   w0, w19
    mov   w1, #4                         // F_SETFL
    bl    _fcntl
    RETN
FN callers, 16                           // -> x0 connections since the last question
    mov   x19, #0
1:  LA    x9, T_
    ldr   x0, [x9, #T_SOCK]
    mov   x1, #0
    mov   x2, #0
    bl    _accept
    tbnz  w0, #31, 2f
    bl    _close
    add   x19, x19, #1
    b     1b
2:  str   x19, [sp]
    cstr  x0, "     connections: %ld\n"
    bl    _printf
    mov   x0, x19
    RETN
    .section __TEXT,__const
evil:                                    // @ becomes http://127.0.0.1:PORT
    .ascii "<!doctype html><html><head><title>t</title><base href='@/9/'>"
    .ascii "<link rel=preconnect href='@'><link rel=preconnect href='@' crossorigin><link rel=dns-prefetch href='@'>"
    .ascii "<link rel=stylesheet href='@/a.css'><link rel=prefetch href='@/b'><link rel=preload as=image href='@/c'><link rel=modulepreload href='@/d'><link rel=icon href='@/e'><link rel=manifest href='@/f'>"
    .ascii "<style>@import '@/g.css';body{background:url(@/h.png)}@font-face{font-family:q;src:url(@/i.woff)}p{font-family:q}</style>"
    .ascii "<meta http-equiv='Content-Security-Policy' content=\"default-src * 'unsafe-inline'\"><meta http-equiv='x-dns-prefetch-control' content=on>"
    .ascii "<script src='@/j.js'></script><script>fetch('@/k');new Image().src='@/l';location='@/m'</script></head>"
    .ascii "<body onload=\"location='@/n'\"><p>x<img src='@/o.png' srcset='@/p.png 2x' onerror=\"fetch('@/q')\"><picture><source srcset='@/r.webp'><img src=x></picture>"
    .ascii "<iframe src='@/s'></iframe><iframe srcdoc=\"<img src='@/t'>\"></iframe><object data='@/u'></object><embed src='@/v'><video src='@/w' poster='@/x' autoplay></video><audio src='@/y' autoplay></audio>"
    .ascii "<svg><image href='@/z'/><use href='@/1#a'/></svg><form id=f action='@/2'><input type=image src='@/3'><button id=b>go</button></form><a id=a ping='@/4' href='@/5'>link</a><a id=j href=\"javascript:location='@/6'\">j</a><a id=x href='file:///etc/hosts'>x</a><a id=k href='#a'>k</a>"
    .ascii "<div style='background:image-set(url(@/7) 1x);height:9px'></div>"
    .asciz "<meta http-equiv=refresh content='0;url=@/8'></body></html>"
.text
FN mkevil                            // the page above becomes the document
    bl    evilhost
    mov   x22, x0                        // host text
    LA    x19, evil
    ldr   x20, [x28, #G_TEXT]
1:  ldrb  w9, [x19], #1
    cbz   w9, 3f
    cmp   w9, #'@'
    b.ne  2f
    ldrb  w10, [x19]                     // "@import" stays
    cmp   w10, #'i'
    b.ne  4f
    ldrb  w10, [x19, #1]
    cmp   w10, #'m'
    b.eq  2f
    b     4f
2:  strb  w9, [x20], #1
    b     1b
4:  ldrb  w10, [x19]                     // "@font-face"
    cmp   w10, #'f'
    b.eq  2b
    mov   x11, x22
5:  ldrb  w10, [x11], #1
    cbz   w10, 1b
    strb  w10, [x20], #1
    b     5b
3:  ldr   x9, [x28, #G_TEXT]
    sub   x9, x20, x9
    str   x9, [x28, #G_LEN]
    mov   w9, #FT_HTML
    str   w9, [x28, #G_KIND]
    bl    pad
    RETN
FN evilhost, 32                          // -> x0 "http://127.0.0.1:PORT", malloc'd
    LA    x9, T_
    ldr   x9, [x9, #T_PORT]
    str   x9, [sp]
    add   x0, sp, #16
    cstr  x1, "http://127.0.0.1:%ld"
    bl    _asprintf
    ldr   x0, [sp, #16]
    RETN

    .section __DATA,__const
    .p2align 3
Lbd: .quad 0, 32
Lbj: .quad __NSConcreteGlobalBlock
    .long 0x10000000, 0
    .quad k_js, Lbd
.text
FN k_js                                  // (block, id answer, NSError)
    mov   x0, x1
    bl    _objc_retain
    LA    x9, T_
    str   x0, [x9, #T_JS]
    RETN
FN js                                    // (x0 C string) runs it in the page, on our behalf -> x0 answer
    bl    tnsc
    mov   x2, x0
    LA    x9, T_
    str   xzr, [x9, #T_JS]
    VAR   x0, _view_main
    LA    x3, Lbj
    msg   "evaluateJavaScript:completionHandler:"
    mov   x0, #20
    bl    spin
    LA    x9, T_
    ldr   x0, [x9, #T_JS]
    RETN
.macro JS text
    cstr  x0, "\text"
    bl    js
.endm
FN opened                                // (x0 C string or 0) -> w0 1 if exactly that link would have opened; forgets it
    mov   x19, x0
    LA    x9, _view_url
    ldr   x20, [x9]
    str   xzr, [x9]
    cbnz  x19, 1f
    cmp   x20, #0
    cset  w0, eq
    RETN
1:  mov   x0, x20
    msg   "absoluteString"
    mov   x1, x19
    bl    is
    RETN

FN may                                   // (x0 selector) -> w0 1 if a menu item with it is on
    mov   x19, x0
    cls   x0, NSMenuItem
    bl    _objc_opt_new
    bl    _objc_autorelease
    mov   x20, x0
    mov   x2, x19
    msg   "setAction:"
    ldr   x0, [x28, #G_CTL]
    mov   x2, x20
    msg   "validateMenuItem:"
    and   w0, w0, #1
    RETN

FN t_page
    bl    listen_
    bl    mkevil
    // control: the same page without the walls must call, else silence proves nothing
    cls   x0, WKWebView
    bl    _objc_alloc
    rect  0, 0, 600, 400
    msg   "initWithFrame:"
    mov   x19, x0
    ldr   x0, [x28, #G_TEXT]
    bl    tnsc
    mov   x2, x0
    mov   x0, x19
    mov   x3, #0
    msg   "loadHTMLString:baseURL:"
    mov   x0, #100
    bl    spin
    mov   x0, x19
    msg   "stopLoading"
    mov   x0, x19
    bl    _objc_release
    mov   x0, #10
    bl    spin
    bl    callers
    CHECK "control: an open page calls the test server"
    bl    tic
    bl    view_show
    CHECK "page shown"
    cstr  x0, "view_show of the first page"
    bl    toc
    bl    covers
    CHECK "page covers the text and has the focus"
    bl    untilloaded
    CHECK "page loads"
    cstr  x0, "first page loaded"
    bl    toc
    mov   x0, #150
    bl    spin
    bl    callers
    cmp   x0, #0
    cset  w0, eq
    CHECK "hostile page makes no connection"
    JS    "document.title"
    cstr  x1, "t"
    bl    is
    CHECK "hostile page is still on screen"
    VAR   x0, _view_note
    cmp   x0, #0
    cset  w0, ne
    CHECK "note about blocked content"
    mov   x0, #0
    bl    opened
    CHECK "nothing opened without a click"
    JS    "document.getElementById('a').click()"
    bl    callers                        // WebKit connects to the host of a clicked link before it asks the delegate
    cmp   x0, #1
    cset  w0, ls
    CHECK "a click connects to the host of its link at most"
    bl    evilhost
    cstr  x1, "/5"
    bl    glue
    bl    opened
    CHECK "clicked http link goes to the browser"
    JS    "document.getElementById('k').click()"
    mov   x0, #0
    bl    opened
    CHECK "a base address does not move a #fragment link"
    JS    "location.href+document.baseURI"
    cstr  x1, "about:blank#aabout:blank#a"
    bl    is
    CHECK "and that link jumps in the page"
    JS    "document.getElementById('b').click()"
    JS    "document.getElementById('x').click()"
    JS    "document.getElementById('j').click()"
    mov   x0, #0
    bl    opened
    CHECK "form, file: and javascript: links do nothing"
    mov   x0, #50
    bl    spin
    bl    callers
    cmp   x0, #0
    cset  w0, eq
    CHECK "clicks make no connection either"
    JS    "document.title"
    cstr  x1, "t"
    bl    is
    CHECK "hostile page survives the clicks"
    bl    view_hide
    bl    gone
    CHECK "page hidden"

    TEXT  FT_HTML, "<h1>Caf\303\251</h1><p><a id=a href='#z'>jump</a> <a id=m href='mailto:a@b.c'>mail</a> <a id=e href=''>empty</a><div style='height:3000px'></div><h2 id=z>End</h2><div style='height:900px'></div>"
    bl    view_show
    bl    untilloaded
    CHECK "second page loads"
    VAR   x0, _view_note
    cmp   x0, #0
    cset  w0, eq
    CHECK "no note on a plain page"
    JS    "document.querySelector('h1').textContent=='Caf\\u00e9' ? 'y' : 'n'"
    cstr  x1, "y"
    bl    is
    CHECK "accents arrive"
    JS    "document.getElementById('a').click();0"
    JS    "scrollY > 2500 ? 'y' : 'n'"
    cstr  x1, "y"
    bl    is
    CHECK "#fragment jumps"
    JS    "innerWidth"
    msg   "intValue"
    mov   w19, w0
    ldr   w9, [x28, #G_READER]           // view_show alone does not say so
    str   w9, [sp, #-16]!
    mov   w9, #1
    str   w9, [x28, #G_READER]
    selr  x0, "textBigger:"
    bl    may
    CHECK "Bigger Text can be chosen for a page"
    mov   w20, #5
1:  ldr   x0, [x28, #G_CTL]
    msg   "textBigger:"
    subs  w20, w20, #1
    b.ne  1b
    mov   x0, #10
    bl    spin
    VAR   x0, _view_main
    msg   "pageZoom"
    fmov  d1, #1.5
    fcmp  d0, d1
    cset  w20, eq
    JS    "innerWidth"
    msg   "intValue"
    add   w0, w0, w0, lsr #1
    sub   w0, w0, w19
    add   w0, w0, #3
    cmp   w0, #6
    csel  w0, w20, wzr, ls
    CHECK "five steps make a page 1.5 times as big"
    JS    "scrollY > 2500 ? 'y' : 'n'"
    cstr  x1, "y"
    bl    is
    CHECK "and it stays at its place"
    ldr   w9, [x28, #G_PT]
    cmp   w9, #PT_BODY
    cset  w0, eq
    CHECK "the source text keeps its size"
    ldr   w9, [sp], #16
    str   w9, [x28, #G_READER]
    mov   w20, #40
1:  mov   x0, #-1
    bl    view_zoom
    subs  w20, w20, #1
    b.ne  1b
    cmn   w0, #1
    cset  w20, eq
    VAR   x0, _view_main
    msg   "pageZoom"
    fmov  d1, #0.5
    fcmp  d0, d1
    csel  w0, w20, wzr, eq
    CHECK "half its size is the least"
    mov   x0, #0
    bl    view_zoom
    cmp   w0, #10
    cset  w0, eq
    CHECK "and Normal Text Size sets it back"
    JS    "document.getElementById('m').click()"
    cstr  x0, "mailto:a@b.c"
    bl    opened
    CHECK "mailto goes out"
    JS    "document.getElementById('e').click();0"
    JS    "document.querySelector('h2').textContent"
    cstr  x1, "End"
    bl    is
    CHECK "an empty link does not blank the page"
    JS    "scrollTo(0,0);matchMedia('(prefers-color-scheme: dark)').matches ? 'd' : 'l'"
    cstr  x0, "jump"
    bl    needle
    mov   w0, #1
    bl    view_next
    mov   x0, #20
    bl    spin
    VAR   x0, _view_count
    msg   "stringValue"
    cstr  x1, ""
    bl    is
    CHECK "find in the page"
    cstr  x0, "no such words"
    bl    needle
    mov   w0, #1
    bl    view_next
    mov   x0, #75
    bl    spin
    VAR   x0, _view_count
    msg   "stringValue"
    cstr  x1, "Not found"
    bl    is
    CHECK "find in the page says no"
    mov   x0, #15
    bl    view_zoomed
    bl    view_hide
    bl    view_show
    VAR   x0, _view_main
    msg   "pageZoom"
    fmov  d1, #1.5
    fcmp  d0, d1
    cset  w20, eq
    mov   x0, #99
    bl    view_zoomed
    bl    view_hide
    bl    view_show
    VAR   x0, _view_main
    msg   "pageZoom"
    fmov  d1, #1.0
    fcmp  d0, d1
    csel  w0, w20, wzr, eq
    CHECK "a new page has the remembered size, and its own if that is no size"
    mov   w0, #20
    cstr  x1, "20 rounds of a page"
    bl    churn
    CHECK "pages die at view_hide"
    bl    callers
    RETN
FN glue, 32                              // (x0 C string, x1 C string) -> both as one
    stp   x0, x1, [sp]
    add   x0, sp, #16
    cstr  x1, "%s%s"
    bl    _asprintf
    ldr   x0, [sp, #16]
    RETN

// ================================================================ text

FN fill                                  // (x0 text, x1 its length, x2 times, w3 kind, x4 +1 = into the document at this offset)
    mov   x19, x0
    mov   x20, x1
    mov   x21, x2
    str   w3, [x28, #G_KIND]
    ldr   x22, [x28, #G_TEXT]
    add   x22, x22, x4
1:  mov   x0, x22
    mov   x1, x19
    mov   x2, x20
    bl    _memcpy
    add   x22, x22, x20
    subs  x21, x21, #1
    b.ne  1b
    ldr   x9, [x28, #G_TEXT]
    sub   x9, x22, x9
    str   x9, [x28, #G_LEN]
    bl    pad
    RETN
.macro FILL kind, times, text, at=0
    .section __TEXT,__const
Lby\@: .ascii "\text"
Lbe\@:
    .text
    LA    x0, Lby\@
    mov   x1, #Lbe\@ - Lby\@
    movz  x2, #(\times) & 0xffff
    movk  x2, #(\times) >> 16, lsl #16
    mov   w3, #\kind
    mov   x4, #\at
    bl    fill
.endm

.macro APPEND times, text
    .section __TEXT,__const
Lby\@: .ascii "\text"
Lbe\@:
    .text
    LA    x0, Lby\@
    mov   x1, #Lbe\@ - Lby\@
    movz  x2, #(\times) & 0xffff
    movk  x2, #(\times) >> 16, lsl #16
    ldr   w3, [x28, #G_KIND]
    ldr   x4, [x28, #G_LEN]
    bl    fill
.endm
.macro SAYS text
    bl    view_error
    cstr  x1, "\text"
    bl    _strcmp
    cmp   w0, #0
    cset  w0, eq
.endm

FN place                                 // -> w0 1 if the text column stands where that of the source view does
    bl    _objc_autoreleasePoolPush
    mov   x19, x0
    ldr   x0, [x28, #G_TV]
    msg   "textContainerInset"
    fmov  x20, d0
    fmov  x21, d1
    ldr   x0, [x28, #G_TV]
    msg   "textContainer"
    msg   "size"
    fmov  x22, d0
    VAR   x0, _view_main
    msg   "textContainerInset"
    fmov  x9, d0
    fmov  x10, d1
    cmp   x9, x20
    ccmp  x10, x21, #0, eq
    cset  w23, eq
    VAR   x0, _view_main
    msg   "textContainer"
    msg   "size"
    fmov  x9, d0
    cmp   x9, x22
    csel  w23, w23, wzr, eq
    mov   x0, x19
    bl    _objc_autoreleasePoolPop
    mov   w0, w23
    RETN
FN wider, 32                             // (d0 points) the source view, and with it the reader view
    str   d0, [sp]
    ldr   x0, [x28, #G_SCROLL]
    msg   "frame"
    ldr   d4, [sp]
    fadd  d2, d2, d4
    ldr   x0, [x28, #G_SCROLL]
    msg   "setFrame:"
    RETN

FN t_text, 32
    TEXT  FT_JSON, "\357\273\277{\"a\":[1,{\"b\":null}],\"\303\251\":\"x\\n\"}"
    bl    view_show
    CHECK "json shown"
    bl    covers
    CHECK "json covers the text and has the focus"
    cstr  x0, "{\n  \"a\": [\n    1,\n    {\n      \"b\": null\n    }\n  ],\n  \"\303\251\": \"x\\n\"\n}\n"
    bl    shows
    CHECK "json text"
    VAR   x0, _view_main
    msg   "isEditable"
    eor   w0, w0, #1
    and   w0, w0, #1
    CHECK "json is read only"
    TEXT  FT_XML, "<a><b>1</b><c/></a>"
    bl    view_show
    bl    covers
    CHECK "second show replaces the first"
    cstr  x0, "<a>\n  <b>1</b>\n  <c/>\n</a>\n"
    bl    shows
    CHECK "xml text"
    bl    place
    CHECK "text stands where the source text does"
    dbl   d0, 333.0
    bl    wider
    bl    place
    CHECK "in a wide window too"
    dbl   d0, -433.0
    bl    wider
    bl    place
    CHECK "and in a narrow one"
    dbl   d0, 100.0
    bl    wider
    ldr   x0, [x28, #G_SCROLL]           // the find bar of the app takes 40 points
    msg   "frame"
    stp   d0, d1, [sp]
    stp   d2, d3, [sp, #16]
    dbl   d4, 40.0
    fsub  d3, d3, d4
    ldr   x0, [x28, #G_SCROLL]
    msg   "setFrame:"
    bl    covers
    CHECK "follows the size of the text view"
    ldp   d0, d1, [sp]
    ldp   d2, d3, [sp, #16]
    ldr   x0, [x28, #G_SCROLL]
    msg   "setFrame:"
    bl    covers
    CHECK "and back"
    bl    view_find
    mov   x0, #5
    bl    spin
    VAR   x0, _view_main
    msg   "enclosingScrollView"
    msg   "isFindBarVisible"
    and   w0, w0, #1
    CHECK "native find bar"
    bl    view_hide
    bl    gone
    CHECK "text is back"
    bl    view_hide
    bl    gone
    CHECK "second hide does nothing"
    TEXT  FT_JSON, "{\n \"\303\251\": 1,\n \"b\": \303\251 }"
    bl    view_show
    eor   w0, w0, #1
    CHECK "bad json refused"
    bl    gone
    CHECK "text stays"
    bl    view_error
    cstr  x1, "This JSON is not well formed: line 3, column 7."
    bl    _strcmp
    cmp   w0, #0
    cset  w0, eq
    CHECK "error place"
    bl    view_error
    bl    _puts
    TEXT  FT_JSON, "{\"a\": 1, // note\n \"b\": 2}"
    bl    view_show
    SAYS  "JSON with comments has no tidy view."
    CHECK "json with a line comment"
    TEXT  FT_JSON, "/* top */ {}"
    bl    view_show
    SAYS  "JSON with comments has no tidy view."
    CHECK "json with a block comment"
    TEXT  FT_JSON, "[1/2]"
    bl    view_show
    SAYS  "This JSON is not well formed: line 1, column 3."
    CHECK "a slash alone is no comment"
    TEXT  FT_JSON, ""
    APPEND 2000000, "["
    APPEND 2000000, "]"
    bl    view_show
    SAYS  "The tidy text would be longer than 256 MB."
    CHECK "4 MB of brackets"
    TEXT  FT_XML, "<a>"
    bl    view_show
    eor   w0, w0, #1
    CHECK "bad xml refused"
    bl    view_error
    bl    _puts
    TEXT  FT_JSON, "[1]"
    bl    view_show
    TEXT  FT_JSON, "[1"
    bl    view_show
    bl    gone
    CHECK "a refused text also ends the view before it"
    TEXT  FT_JSON, ""
    bl    view_show
    CHECK "empty json"
    TEXT  FT_JSON, "[\"\\u0000 \360\237\230\200\", \"b\"]"
    bl    view_show
    CHECK "emoji"
    mov   x0, #0
    bl    picture
    TEXT  FT_JSON, "{\"a\":[1,{\"b\":null}]}"
    mov   w0, #200
    cstr  x1, "200 rounds of json"
    bl    churn
    CHECK "text views die at view_hide"
    // a big one: 48 MB
    FILL  FT_JSON, 800000, "{\"id\":123456,\"name\":\"some value here\",\"tags\":[true,null]}\n"
    bl    tic
    bl    view_show
    CHECK "48 MB of json lines"
    mov   x0, #0
    bl    picture
    cstr  x0, "48 MB of json lines, shown and drawn"
    bl    toc
    bl    tic
    VAR   x0, _view_main
    mov   x2, #0
    msg   "scrollToEndOfDocument:"
    mov   x0, #0
    bl    picture
    cstr  x0, "its end, drawn"
    bl    toc
    bl    tic
    dbl   d0, 333.0
    bl    wider
    mov   x0, #0
    bl    picture
    cstr  x0, "a wider window, drawn"
    bl    toc
    dbl   d0, -333.0
    bl    wider
    // one string of 10 MB
    FILL  FT_JSON, 1, "{\"k\":\""
    FILL  FT_JSON, 1000000, "iVBORw0KGg", 6
    ldr   x9, [x28, #G_LEN]
    ldr   x10, [x28, #G_TEXT]
    add   x10, x10, x9
    mov   w11, #0x7d22                   // "}
    strh  w11, [x10]
    add   x9, x9, #2
    str   x9, [x28, #G_LEN]
    bl    pad
    bl    tic
    bl    view_show
    CHECK "a string of 10 MB"
    PICTURE "long.png"
    cstr  x0, "a string of 10 MB, shown and drawn"
    bl    toc
    VAR   x0, _view_note
    cmp   x0, #0
    cset  w0, ne
    CHECK "says that it is shortened"
    bl    view_hide
    FILL  FT_JSON, 13421773, "12345"
    bl    view_show
    eor   w0, w0, #1
    CHECK "more than 64 MB refused"
    bl    view_error
    bl    _puts
    // hostile: 60 MB of open brackets, closed or not
    FILL  FT_JSON, 60000000, "["
    bl    tic
    bl    view_show
    eor   w0, w0, #1
    CHECK "60 million [ refused"
    cstr  x0, "60 million ["
    bl    toc
    bl    view_error
    bl    _puts
    ldr   x0, [x28, #G_TEXT]
    movz  x9, #0xc380
    movk  x9, #0x1c9, lsl #16            // 30 million
    add   x0, x0, x9
    mov   w1, #']'
    mov   x2, x9
    bl    _memset
    bl    tic
    bl    view_show
    mov   x0, #0
    bl    picture
    cstr  x0, "30 million [ and ], shown or refused"
    bl    toc
    bl    view_error
    bl    _puts
    bl    view_hide
    RETN

// ================================================================ the grid

FN t_grid, 32
    TEXT  FT_CSV, "id,name,note\n1,Anna,\"a \"\"b\"\"\nc\"\n-2.5e3,Bob\n\n4,\303\211mile,\"x,y\",extra\n"
    bl    view_show
    CHECK "csv shown"
    bl    covers
    CHECK "grid covers the text and has the focus"
    VAR   x0, _view_main
    msg   "numberOfRows"
    cmp   x0, #4
    cset  w0, eq
    CHECK "rows without the heading"
    mov   x0, #1
    bl    view_zoom
    cmn   w0, #1
    cset  w0, eq
    CHECK "a table has no zoom"
    VAR   x0, _view_main
    msg   "numberOfColumns"
    cmp   x0, #5
    cset  w0, eq
    CHECK "columns of the widest row and the numbers"
    VAR   x0, _view_main
    msg   "tableColumns"
    mov   x2, #2
    msg   "objectAtIndex:"
    msg   "title"
    cstr  x1, "name"
    bl    is
    CHECK "heading"
    CELL  1, 0, "1"
    CHECK "cell"
    CELL  3, 0, "a \"b\" c"
    CHECK "quotes gone, LF is a blank"
    CELL  3, 1, ""
    CHECK "missing cell"
    CELL  1, 2, ""
    CHECK "empty row"
    CELL  4, 3, "extra"
    CHECK "cell beyond the heading"
    CELL  0, 3, "4"
    CHECK "row number"
    mov   x0, #0
    mov   x1, #4
    bl    copyrows
    cstr  x0, "id\tname\tnote\n1\tAnna\ta \"b\" c\n-2.5e3\tBob\n\n4\t\303\211mile\tx,y\textra"
    bl    boardis
    CHECK "Cmd+C on all rows copies them with tabs, and the titles"
    mov   x0, #1
    mov   x1, #3
    bl    copyrows
    cstr  x0, "-2.5e3\tBob\n\n4\t\303\211mile\tx,y\textra"
    bl    boardis
    CHECK "some rows go without the titles"
    mov   x0, #0
    mov   x1, #1
    bl    copyrows
    cstr  x0, "1\tAnna\ta \"b\" c"
    bl    boardis
    CHECK "the first row too"
    bl    view_find
    ldr   x0, [x28, #G_WIN]
    msg   "firstResponder"
    VAR   x9, _view_main
    cmp   x0, x9
    cset  w0, ne
    CHECK "find field has the focus"
    cstr  x0, "BOB"
    bl    needle
    HIT   1, 1, "Row 2"
    CHECK "find"
    HIT   1, 1, "Row 2"
    CHECK "find goes around"
    cstr  x0, "x"
    bl    needle
    HIT   1, 3, "Row 4"
    CHECK "find next"
    cstr  x0, "a"
    bl    needle
    HIT   1, 0, "Row 1"
    CHECK "find skips the heading"
    HIT   -1, 3, "Row 4"
    CHECK "find backwards around the start"
    HIT   -1, 0, "Row 1"
    CHECK "find backwards"
    cstr  x0, "nowhere"
    bl    needle
    HIT   1, 0, "Not found"
    CHECK "not found"
    // the document changes below: the grid has its own copy
    ldr   x0, [x28, #G_TEXT]
    mov   w1, #'z'
    mov   x2, #40
    bl    _memset
    CELL  2, 0, "Anna"
    CHECK "later edits do not reach the grid"
    TEXT  FT_CSV, ""
    bl    view_show
    CHECK "empty csv"
    mov   x0, #0
    bl    picture
    TEXT  FT_CSV, "a,b"
    bl    view_show
    mov   x0, #0
    bl    picture
    VAR   x0, _view_main
    msg   "numberOfRows"
    cmp   x0, #0
    cset  w0, eq
    CHECK "only a heading"
    TEXT  FT_CSV, "\357\273\277\"i,d\",name\n1,Anna\n2,id\n"
    bl    view_show
    VAR   x0, _view_main
    msg   "tableColumns"
    mov   x2, #1
    msg   "objectAtIndex:"
    msg   "title"
    cstr  x1, "i,d"
    bl    is
    CHECK "heading after a BOM"
    CELL  1, 0, "1"
    CHECK "first row after a BOM"
    cstr  x0, "id"
    bl    needle
    HIT   1, 1, "Row 2"
    CHECK "find after a BOM"
    mov   x0, #0
    mov   x1, #2
    bl    copyrows
    cstr  x0, "i,d\tname\n1\tAnna\n2\tid"
    bl    boardis
    CHECK "copy after a BOM"
    TEXT  FT_CSV, "\357\273\277"
    bl    view_show
    mov   x0, #0
    bl    picture
    VAR   x0, _view_main
    msg   "numberOfRows"
    cmp   x0, #0
    cset  w0, eq
    CHECK "only a BOM"
    TEXT  FT_CSV, "a,b\n1,2\n3,4\n"
    mov   w0, #200
    cstr  x1, "200 rounds of csv"
    bl    churn
    CHECK "grids die at view_hide"
    // 1 million rows, 72 MB
    FILL  FT_CSV, 1000000, "1234567,2026-01-02,\"Smith, John\",some words in a cell,12.50,true,x@y.org\n"
    bl    tic
    bl    view_show
    CHECK "1 million rows"
    mov   x0, #0
    bl    picture
    cstr  x0, "1 million rows, shown and drawn"
    bl    toc
    cmp   x0, #1000
    cset  w0, lo
    CHECK "in less than a second"
    bl    tic
    mov   x19, #0
1:  VAR   x0, _view_main
    add   x2, x19, #100
    msg   "scrollRowToVisible:"
    mov   x0, #0
    bl    picture
    movz  x9, #20000
    add   x19, x19, x9
    movz  x9, #0x4240
    movk  x9, #0xf, lsl #16
    cmp   x19, x9
    b.lo  1b
    cstr  x0, "50 jumps, each a drawing of the whole window"
    bl    toc
    bl    tic
    cstr  x0, "not in this text"
    bl    needle
    mov   w0, #1
    bl    view_next
    cstr  x0, "search of 72 MB"
    bl    toc
    bl    tic
    cstr  x0, "smith"
    bl    needle
    mov   w0, #-1
    bl    view_next
    VAR   x0, _view_main
    msg   "selectedRow"
    movz  x9, #0x423e                    // the selected row is the last one, which scrolling did not change
    movk  x9, #0xf, lsl #16
    cmp   x0, x9
    cset  w0, eq
    CHECK "last of a million hits"
    cstr  x0, "search back over a million hits"
    bl    toc
    bl    tic
    mov   x0, #0
    movz  x1, #0x423f
    movk  x1, #0xf, lsl #16
    bl    copyrows
    cstr  x0, "copy of a million rows"
    bl    toc
    VAR   x0, _view_board
    ext   x2, _NSPasteboardTypeString
    msg   "stringForType:"
    msg   "length"
    movz  x9, #71*1000000 & 0xffff       // a row is 73 bytes, 2 of them quotes; the titles are one too
    movk  x9, #71*1000000 >> 16, lsl #16
    sub   x9, x9, #1
    str   x0, [sp]
    cmp   x0, x9
    cset  w0, eq
    CHECK "all of them"
    VAR   x0, _view_main
    mov   x2, #7
    msg   "scrollColumnToVisible:"
    TEXT  FT_CSV, "a,b\n1,2\n"
    bl    view_show
    ldr   x0, [x28, #G_SPLIT]
    msg   "layoutSubtreeIfNeeded"
    VAR   x0, _view_main
    msg   "visibleRect"
    fcmp  d0, #0.0
    cset  w9, eq
    fcmp  d1, #0.0
    cset  w0, le                         // the header lies over the first points
    and   w0, w0, w9
    CHECK "the next table starts at its top"
    // 5000 columns
    FILL  FT_CSV, 5000, "abc,"
    ldr   x9, [x28, #G_TEXT]
    ldr   x10, [x28, #G_LEN]
    add   x9, x9, x10
    mov   w11, #10
    sturb w11, [x9, #-1]
    mov   x19, #300
2:  ldr   x1, [x28, #G_TEXT]
    ldr   x9, [x28, #G_LEN]
    add   x0, x1, x9
    mov   x2, #20000
    add   x9, x9, x2
    str   x9, [x28, #G_LEN]
    bl    _memcpy
    subs  x19, x19, #1
    b.ne  2b
    bl    pad
    bl    tic
    bl    view_show
    CHECK "5000 columns"
    PICTURE "wide.png"
    cstr  x0, "5000 columns, shown and drawn"
    bl    toc
    VAR   x0, _view_main
    msg   "numberOfColumns"
    cmp   x0, #501
    cset  w0, eq
    CHECK "500 of them"
    VAR   x0, _view_note
    cmp   x0, #0
    cset  w0, ne
    CHECK "and says so"
    // hostile: 50 million empty rows; one open quote over 50 MB
    FILL  FT_CSV, 50000000, "\n"
    bl    tic
    bl    view_show
    mov   x0, #0
    bl    picture
    cstr  x0, "50 million empty rows"
    bl    toc
    mov   w9, #'"'
    ldr   x10, [x28, #G_TEXT]
    strb  w9, [x10]
    bl    tic
    bl    view_show
    mov   x0, #0
    bl    picture
    cstr  x0, "one open quote"
    bl    toc
    bl    view_hide
    RETN

// cases(): see the head of the file
FN t_cases, 64
    mov   x19, #0
1:  bl    _objc_autoreleasePoolPush
    mov   x23, x0
    LA    x9, T_
    ldr   x9, [x9, #T_DIR]
    stp   x9, x19, [sp]
    add   x0, sp, #32
    cstr  x1, "%s/case/%ld.csv"
    bl    _asprintf
    ldr   x0, [sp, #32]
    cstr  x1, "r"
    bl    _fopen
    cbz   x0, 9f
    mov   x20, x0
    ldr   x0, [x28, #G_TEXT]
    mov   x1, #1
    mov   x2, #1<<24
    mov   x3, x20
    bl    _fread
    str   x0, [x28, #G_LEN]
    mov   x0, x20
    bl    _fclose
    bl    pad
    mov   w9, #FT_CSV
    str   w9, [x28, #G_KIND]
    bl    view_show
    VAR   x0, _view_board
    msg   "clearContents"
    VAR   x0, _view_main
    msg   "numberOfRows"
    mov   x1, x0
    mov   x0, #0
    bl    copyrows
    VAR   x0, _view_board
    ext   x2, _NSPasteboardTypeString
    msg   "stringForType:"
    mov   x2, #4                         // UTF-8
    msg   "dataUsingEncoding:"
    mov   x21, x0
    LA    x9, T_
    ldr   x9, [x9, #T_DIR]
    stp   x9, x19, [sp]
    add   x0, sp, #32
    cstr  x1, "%s/case/%ld.out"
    bl    _asprintf
    ldr   x0, [sp, #32]
    bl    tnsc
    mov   x2, x0
    mov   w3, #0
    mov   x0, x21
    msg   "writeToFile:atomically:"
    mov   x0, x23
    bl    _objc_autoreleasePoolPop
    add   x19, x19, #1
    b     1b
9:  str   x19, [sp]
    cstr  x0, "     %ld files of case/ copied\n"
    bl    _printf
    bl    view_hide
    RETN

// ================================================================ pictures

    .section __TEXT,__const
Ljson: .ascii "{\"name\":\"medit\",\"version\":\"1.4.0\",\"private\":true,\"description\":\"A small editor that opens Markdown, JSON, XML, HTML and CSV, and shows each of them in a form that is good to read. This text is long on purpose, to see how a wrapped line stands.\",\"files\":[\"bin/medit\",\"README.md\"],\"limits\":{\"json\":67108864,\"ratio\":-0.75e2,\"none\":null},\"authors\":[{\"name\":\"Zo\303\253\",\"url\":\"https://example.org/\\u007ezoe\",\"active\":false},{\"name\":\"Li\",\"tags\":[]}],\"scripts\":{\"build\":\"./build.sh && echo \\\"done\\\"\\n\",\"test\":\"./test.sh\"}}"
Ljsone:
Lxml: .ascii "<?xml version=\"1.0\"?><!-- a feed --><rss version=\"2.0\"><channel><title>News &amp; notes</title><link>https://example.org/</link><item id=\"1\" lang='en'><title>First entry of the feed</title><description><![CDATA[Some <b>bold</b> words]]></description></item><item id=\"2\"><title>Second</title><enclosure url=\"https://example.org/a.mp3\" length=\"1200\" type=\"audio/mpeg\"/></item></channel></rss>"
Lxmle:
Lcsv: .ascii "Name,City,Joined,Visits,Balance,Remark\nAnna Kowalska,Krak\303\263w,2021-03-14,128,1520.75,Prefers mail\nBen Ode,Lagos,2022-11-02,7,-80.00,\"Asked twice, then left\"\n\346\235\216\346\230\216,\345\214\227\344\272\254,2020-01-30,1042,99.10,\nCarla Souza,Recife,2023-06-21,33,0,\"Two lines:\nthe second one, and a longer remark that does not fit into the cell at all, so the end must go\"\nDmitri,Riga,2019-09-09,512,12800.5,ok\n"
Lcsve:
Lhtm: .ascii "<h1>Quarterly report</h1><p>This page sets no colours. It has a <a href='https://example.org'>link</a>, <b>bold</b> and <code>code</code>.</p><ul><li>One</li><li>Two</li></ul><table border=1 cellpadding=6><tr><th>Item<th>Count</tr><tr><td>Apples<td>12</tr></table><p><img src='https://example.org/x.png' alt='a remote picture' width=200 height=60>"
Lhtme:
.text
FN repeatrows                            // rows of the csv above until there are more than fit
    mov   w19, #12
    LA    x20, Lcsv
1:  ldr   x9, [x28, #G_LEN]
    ldr   x10, [x28, #G_TEXT]
    add   x0, x10, x9
    add   x1, x20, #39
    mov   x2, #Lcsve - Lcsv - 39
    add   x9, x9, x2
    str   x9, [x28, #G_LEN]
    bl    _memcpy
    subs  w19, w19, #1
    b.ne  1b
    bl    pad
    RETN
.macro SHOW kind, a, b
    mov   w0, #\kind
    LA    x1, \a
    mov   x2, #\b - \a
    bl    settext
.endm
FN t_pictures
    mov   w19, #0
1:  mov   w0, w19
    bl    dark
    mov   w0, #1
    bl    want
    SHOW  FT_HTML, Lhtm, Lhtme
    bl    view_show
    cstr  x0, "tree-light.png"
    cstr  x9, "tree-dark.png"
    cmp   w19, #0
    csel  x0, x0, x9, eq
    bl    picture
    mov   w0, #0
    bl    want
    SHOW  FT_JSON, Ljson, Ljsone
    bl    view_show
    cstr  x0, "json-light.png"
    cstr  x9, "json-dark.png"
    cmp   w19, #0
    csel  x0, x0, x9, eq
    bl    picture
    SHOW  FT_XML, Lxml, Lxmle
    bl    view_show
    cstr  x0, "xml-light.png"
    cstr  x9, "xml-dark.png"
    cmp   w19, #0
    csel  x0, x0, x9, eq
    bl    picture
    SHOW  FT_CSV, Lcsv, Lcsve
    bl    repeatrows
    bl    view_show
    bl    view_find
    cstr  x0, "riga"
    bl    needle
    mov   w0, #1
    bl    view_next
    cstr  x0, "csv-light.png"
    cstr  x9, "csv-dark.png"
    cmp   w19, #0
    csel  x0, x0, x9, eq
    bl    picture
    SHOW  FT_HTML, Lhtm, Lhtme
    bl    view_show
    bl    view_find
    cstr  x0, "html-light.png"
    cstr  x9, "html-dark.png"
    cmp   w19, #0
    csel  x0, x0, x9, eq
    bl    picture
    add   w19, w19, #1
    cmp   w19, #2
    b.lo  1b
    bl    view_hide
    mov   w0, #0
    bl    dark
    RETN

// open_(x0 file name): the document goes through a file into the app, which makes the outline; then the reader view
FN open_
    bl    path
    mov   x20, x0
    cstr  x1, "w"
    bl    _fopen
    mov   x19, x0
    mov   x3, x0
    ldr   x0, [x28, #G_TEXT]
    mov   x1, #1
    ldr   x2, [x28, #G_LEN]
    bl    _fwrite
    ldr   x9, [x28, #G_LEN]
    cmp   x0, x9
    cset  w0, eq
    CHECK "test file written"
    mov   x0, x19
    bl    _fclose
    mov   w9, #1                         // TEXT went round the text storage: the next sync must take over all of it
    str   w9, [x28, #G_SHORT]
    mov   x0, x20
    bl    app_load
    bl    app_reader
    RETN
FN picked, 32                            // (x0 C string, w1 1 = in the first four lines) -> w0 1 if that is selected and on screen
    mov   w23, w1
    mov   x19, x0
    VAR   x20, _view_main
    mov   x0, x20
    msg   "selectedRange"
    mov   x21, x0
    mov   x22, x1
    mov   x0, x20
    msg   "string"
    mov   x2, x21
    mov   x3, x22
    msg   "substringWithRange:"
    mov   x1, x19
    bl    is
    cbz   w0, 9f
    mov   x0, x20
    msg   "visibleRect"
    dbl   d2, 60.0
    fadd  d0, d0, d2
    dbl   d2, 26.0
    fadd  d1, d1, d2
    mov   x0, x20
    msg   "characterIndexForInsertionAtPoint:"
    mov   x24, x0
    mov   x0, x20
    msg   "visibleRect"
    dbl   d2, 90.0
    cmp   w23, #0
    fcsel d3, d3, d2, eq
    fadd  d1, d1, d3
    mov   x0, x20
    msg   "characterIndexForInsertionAtPoint:"
    add   x22, x21, x22
    cmp   x0, x21
    ccmp  x24, x22, #2, hs
    cset  w0, ls
9:  RETN
.macro JUMP n, want
    mov   x0, #\n
    bl    view_jump
    cmp   w0, #\want
    cset  w0, eq
.endm

FN t_jump
    TEXT  FT_JSON, "{\"first\":\""
    APPEND 12000, "iVBORw0KGg"
    APPEND 1, "\","
    APPEND 300, "\"k\303\251\360\237\230\200\":[1,2],"
    APPEND 1, "\"mid\":{\"\303\251\":[3]},"
    APPEND 300, "\"z\":0,"
    APPEND 1, "\"end\":1}"
    cstr  x0, "jump.json"
    bl    open_
    ldr   w0, [x28, #G_READER]
    CHECK "the app shows the reader view"
    JUMP  302, 1
    CHECK "json: jump"
    cstr  x0, "\"\303\251\": ["
    mov   w1, #1
    bl    picked
    CHECK "json: the entry is selected, at the top"
    JUMP  150, 1
    cstr  x0, "\"k\303\251\360\237\230\200\": ["
    mov   w1, #1
    bl    picked
    CHECK "json: jump back"
    JUMP  604, 0
    CHECK "no such entry"
    ldr   x9, [x28, #G_NTOC]
    sub   x9, x9, #1
    str   x9, [x28, #G_NTOC]
    JUMP  3, 0
    CHECK "outlines that differ: no jump"
    bl    app_unread
    JUMP  1, 0
    CHECK "no jump without a view"
    TEXT  FT_JSON, "{\"a\":["
    APPEND 10000000, "1,"
    APPEND 1, "1],\"z\":[2]}"
    cstr  x0, "jump.json"
    bl    open_
    bl    tic
    JUMP  1, 1
    CHECK "json: over 10 million lines"
    mov   x0, #0
    bl    picture
    cstr  x0, "jump over 10 million lines, drawn"
    bl    toc
    cmp   x0, #1000
    cset  w0, lo
    CHECK "and that is quick"
    cstr  x0, "\"z\": ["
    mov   w1, #0
    bl    picked
    CHECK "the entry is selected, on screen"
    TEXT  FT_XML, "<a>\r\n<b id=\"7\">x</b><c>1</c></a>"
    cstr  x0, "jump.xml"
    bl    open_
    JUMP  2, 1
    CHECK "xml: jump"
    cstr  x0, "<c>1</c>"
    mov   w1, #0
    bl    picked
    CHECK "xml: the element is selected"
    TEXT  FT_CSV, "a,b\n1,2\n"
    cstr  x0, "jump.csv"
    bl    open_
    JUMP  0, 0
    CHECK "csv: no jump"
    TEXT  FT_HTML, "<title>t</title><form name=querySelectorAll></form><script>document.title='bad'</script><style>*{scroll-behavior:smooth}</style><h1></h1><h2> <!--c--> </h2><h2>One</h2><div style='height:3000px'></div><h2>Caf&eacute; &amp;\n <b>tea</b></h2><h3>One</h3><div style='height:3000px'></div><h3 style='display:none'>Hid</h3><h4>a <script>x</script> b</h4><div style='height:900px'></div>"
    cstr  x0, "jump.html"
    bl    open_
    JUMP  1, 1
    CHECK "html: jump, right after the start"
    JS    "scrollY>2900&&scrollY<3300?'y':'n'"
    cstr  x1, "y"
    bl    is
    CHECK "html: the heading is at the top"
    JS    "document.title+Object.getOwnPropertyNames(window).filter(n=>n=='A'||n=='B'||n=='T').length+typeof b"
    cstr  x1, "t0undefined"
    bl    is
    CHECK "page scripts stay off, our names stay out"
    // the worst that a page could do if it had scripts: its world is not ours
    JS    "Document.prototype.querySelectorAll=()=>[];Element.prototype.scrollIntoView=()=>{};Array.from=()=>[];String.prototype.replace=()=>'';DOMParser=0;0"
    JUMP  0, 1
    JS    "scrollY<200?'y':'n'"
    cstr  x1, "y"
    bl    is
    CHECK "html: a page cannot change the jump"
    JUMP  2, 1
    JS    "scrollY>2900?'y':'n'"
    cstr  x1, "y"
    bl    is
    CHECK "html: the nearer of two equal titles"
    JUMP  3, 0
    CHECK "html: a heading that is not shown"
    JUMP  4, 1
    JS    "scrollY>5900?'y':'n'"
    cstr  x1, "y"
    bl    is
    CHECK "html: a title that reads otherwise, by number"
    bl    app_unread
    RETN


// ================================================================ the tree

FN rowis                                 // (x0 row, x1 C string) -> w0 1 if the row reads like that
    mov   x20, x1
    mov   x4, x0
    VAR   x0, _view_main
    mov   x2, x0
    mov   x3, #0
    msg   "tableView:objectValueForTableColumn:row:"
    mov   x1, x20
    bl    is
    RETN
.macro ROW n, text
    mov   x0, #\n
    cstr  x1, "\text"
    bl    rowis
.endm
FN rowsare                               // (x0 number) -> w0
    mov   x19, x0
    VAR   x0, _view_main
    msg   "numberOfRows"
    cmp   x0, x19
    cset  w0, eq
    RETN
.macro ROWS n
    mov   x0, #\n
    bl    rowsare
.endm
FN selected                              // (x0 row) -> w0
    mov   x19, x0
    VAR   x0, _view_main
    msg   "selectedRow"
    cmp   x0, x19
    cset  w0, eq
    RETN
.macro SELECTED n
    mov   x0, #\n
    bl    selected
.endm
FN press, 32                             // (w0 key code, w1 modifiers) a key for the view that has the focus
    mov   w19, w0
    mov   w20, w1
    ldr   x0, [x28, #G_WIN]
    msg   "windowNumber"
    mov   x4, x0
    cls   x0, NSEvent
    mov   x2, #10                        // key down
    mov   x3, x20
    fmov  d0, xzr
    fmov  d1, xzr
    fmov  d2, xzr
    mov   x5, #0
    ns    x6, " "
    ns    x7, " "
    stp   xzr, x19, [sp]                 // isARepeat (1 byte), keyCode (2 bytes at 2): packed on Darwin
    strh  w19, [sp, #2]
    msg   "keyEventWithType:location:modifierFlags:timestamp:windowNumber:context:characters:charactersIgnoringModifiers:isARepeat:keyCode:"
    mov   x21, x0
    ldr   x0, [x28, #G_WIN]
    msg   "firstResponder"
    mov   x2, x21
    msg   "keyDown:"
    RETN
.macro PRESS key, mods=0
    mov   w0, #\key
    mov   w1, #\mods
    bl    press
.endm
.set K_LEFT, 123
.set K_RIGHT, 124
.set K_RETURN, 36
.set K_SPACE, 49
.set OPTION, 1<<19
FN click, 32                             // (x0 row, x1 points from the left, x2 modifiers, x3 clicks) on the tree
    mov   x19, x1
    mov   x20, x2
    mov   x21, x3
    mov   x2, x0
    VAR   x0, _view_main
    msg   "rectOfRow:"
    ucvtf d0, x19
    fmov  d2, #4.0
    fadd  d1, d1, d2
    VAR   x0, _view_main
    mov   x2, #0
    msg   "convertPoint:toView:"
    stp   d0, d1, [sp]
    ldr   x0, [x28, #G_WIN]
    msg   "windowNumber"
    mov   x4, x0
    cls   x0, NSEvent
    mov   x2, #1                         // left button down
    ldp   d0, d1, [sp]
    mov   x3, x20
    fmov  d2, xzr
    mov   x5, #0
    mov   x6, #0
    mov   x7, x21
    fmov  s3, wzr
    msg   "mouseEventWithType:location:modifierFlags:timestamp:windowNumber:context:eventNumber:clickCount:pressure:"
    mov   x2, x0
    VAR   x0, _view_main
    msg   "mouseDown:"
    RETN
.macro CLICK row, x, mods=0, times=1
    mov   x0, #\row
    mov   x1, #\x
    mov   x2, #\mods
    mov   x3, #\times
    bl    click
.endm
FN want                                  // (w0 1 tree, 0 not) for all kinds that have one
    LA    x9, _view_want
    strb  w0, [x9, #FT_JSON]
    strb  w0, [x9, #FT_XML]
    strb  w0, [x9, #FT_HTML]
    RETN
FN treemode                              // -> w0 1 if the tree is on screen
    LA    x9, _view_mode
    ldr   w0, [x9]
    cmp   w0, #4
    cset  w0, eq
    RETN

FN t_tree, 32
    mov   w0, #1
    bl    want
    TEXT  FT_JSON, "\357\273\277{\"a\":[1,{\"b\":null, \"c\" : [ ]}],\"\303\251\\n\":\"x \\n  y\", \"o\":{\"p\":{\"q\":-1.5}}}"
    bl    view_show
    CHECK "tree: json shown"
    bl    covers
    CHECK "tree: covers the text and has the focus"
    ROWS  10
    CHECK "tree: a small text is open"
    ROW   0, "3 keys"
    CHECK "tree: root"
    ROW   1, "a: 2 items"
    CHECK "tree: array"
    ROW   2, "0: 1"
    CHECK "tree: item"
    ROW   5, "c: []"
    CHECK "tree: empty array"
    ROW   6, "\303\251\\n: \"x \\n y\""
    CHECK "tree: string, blanks in one"
    ROW   9, "q: -1.5"
    CHECK "tree: number"
    PRESS K_RIGHT
    SELECTED 0
    CHECK "tree: the first arrow key selects the first row"
    PRESS K_RIGHT
    SELECTED 1
    CHECK "tree: Right on an open row goes into it"
    PRESS K_LEFT
    ROWS  6
    CHECK "tree: Left closes"
    SELECTED 1
    CHECK "tree: and stays"
    ROW   1, "a: 2 items\342\200\202[1,{\"b\":null, \"c\" : [ ]}]"
    CHECK "tree: a closed row shows how it goes on"
    PICTURE "tree-closed.png"
    PRESS K_LEFT
    SELECTED 0
    CHECK "tree: Left on a closed row goes to its parent"
    PRESS K_SPACE
    ROWS  1
    CHECK "tree: Space closes"
    PRESS K_RETURN
    ROWS  6
    CHECK "tree: Return opens, what was closed inside stays closed"
    PRESS K_RIGHT, OPTION
    ROWS  10
    CHECK "tree: Option+Right opens all inside"
    PRESS K_LEFT, OPTION
    PRESS K_RIGHT
    ROWS  4
    CHECK "tree: Option+Left closes all inside"
    CLICK 3, 36
    ROWS  5
    CHECK "tree: click on a triangle"
    SELECTED 0
    CHECK "tree: a click on a triangle selects nothing"
    CLICK 3, 36, OPTION
    ROWS  4
    CLICK 3, 36, OPTION
    ROWS  6
    CHECK "tree: Option+click"
    CLICK 1, 300, 0, 2
    ROWS  8
    CHECK "tree: double click on a row"
    CLICK 1, 300, 0, 2
    ROWS  6
    CHECK "tree: and again"
    // find: opens what holds the hit
    bl    view_find
    cstr  x0, "B\":"
    bl    needle
    HIT   1, 4, "1 of 1"
    CHECK "tree: find opens a closed row"
    ROW   3, "1: 2 keys"
    CHECK "tree: and what is around it"
    cstr  x0, "1"
    bl    needle
    HIT   1, 9, "2 of 2"
    CHECK "tree: next"
    HIT   1, 2, "1 of 2"
    CHECK "tree: next, around the end"
    HIT   -1, 9, "2 of 2"
    CHECK "tree: previous, around the start"
    HIT   0, 9, "2 of 2"
    CHECK "tree: typing stays on a row that fits"
    cstr  x0, "nowhere"
    bl    needle
    HIT   1, 9, "Not found"
    CHECK "tree: not found"
    // copy
    mov   x0, #1
    mov   x1, #1
    bl    copyrows
    cstr  x0, "[1,{\"b\":null, \"c\" : [ ]}]"
    bl    boardis
    CHECK "tree: one row: its value, as in the source"
    mov   x0, #2
    mov   x1, #5
    bl    copyrows
    cstr  x0, "1\n{\"b\":null, \"c\" : [ ]}\n\"\303\251\\n\":\"x \\n  y\""
    bl    boardis
    CHECK "tree: more rows: each part once"
    TEXT  FT_XML, "<?xml version=\"1.0\"?><a x='1>2'>\n <b>1 &amp; 2</b>\n<c/>t<!-- n --><d><e><f>7</f></e></d></a>"
    bl    view_show
    ROWS  9
    CHECK "tree: xml"
    ROW   1, "<a x='1>2'>"
    CHECK "tree: xml element"
    ROW   2, "<b>1 &amp; 2</b>"
    CHECK "tree: xml element with text in one row"
    ROW   5, "<!-- n -->"
    CHECK "tree: xml comment"
    mov   x0, #6
    mov   x1, #1
    bl    copyrows
    cstr  x0, "<d><e><f>7</f></e></d>"
    bl    boardis
    CHECK "tree: xml copy"
    CLICK 6, 36
    ROW   6, "<d>\342\200\2021 part\342\200\202<e><f>7</f></e></d>"
    CHECK "tree: xml closed row"
    TEXT  FT_HTML, "<!doctype html><title>T</title><body><h1 id=a>One</h1><p>x<p>y<ul><li>1<li>2</ul><h2>Two</h2>"
    cstr  x0, "tree.html"
    bl    open_
    bl    treemode
    CHECK "tree: html when it is wanted"
    selr  x0, "textBigger:"
    bl    may
    eor   w0, w0, #1
    CHECK "tree: no text size in the menu"
    JUMP  1, 1
    ROW   9, "<h2>Two</h2>"
    CHECK "tree: html heading"
    SELECTED 9
    CHECK "tree: html jump"
    ROW   7, "<li>1"
    CHECK "tree: html without end tags"
    bl    m_tree
    bl    treemode
    eor   w0, w0, #1
    CHECK "tree: the menu item leads to the page"
    ldr   w0, [x28, #G_READER]
    CHECK "tree: which is the reader view"
    bl    m_tree
    bl    treemode
    CHECK "tree: and back"
    bl    m_treeclose
    ROWS  3
    CHECK "tree: Close All"
    JUMP  0, 1
    SELECTED 3
    CHECK "tree: a jump opens what is closed"
    ldr   x0, [x28, #G_SLEFT]
    msg   "stringValue"
    cstr  x1, "/body/h1"
    bl    is
    CHECK "tree: the status line tells where"
    bl    m_treepath
    cstr  x0, "/body/h1"
    bl    boardis
    CHECK "tree: Copy Path of Node"
    bl    app_unread
    bl    gone
    CHECK "tree: text is back"
    bl    t_paths
    bl    m_treeopen                     // nothing to open: no crash
    // refused texts, odd texts
    TEXT  FT_JSON, "{\"a\": 1, // note\n \"b\": 2}"
    bl    view_show
    ROWS  3
    CHECK "tree: json with comments"
    TEXT  FT_JSON, "[1"
    bl    view_show
    SAYS  "This JSON is not well formed: line 1, column 3."
    CHECK "tree: bad json refused, with the place"
    TEXT  FT_XML, "<a>"
    bl    view_show
    eor   w0, w0, #1
    CHECK "tree: bad xml refused"
    TEXT  FT_JSON, ""
    bl    view_show
    CHECK "tree: empty json"
    ROWS  0
    PRESS K_RIGHT
    cstr  x0, "a"
    bl    needle
    mov   w0, #1
    bl    view_next
    mov   x0, #0
    bl    picture
    TEXT  FT_JSON, "{\"k\":\""
    APPEND 1199, "\303\251"
    APPEND 1, "\"}"
    bl    view_show
    mov   x0, #0
    bl    picture                        // cut in the middle of a character
    VAR   x0, _view_main
    mov   x4, #1
    mov   x3, #0
    mov   x2, x0
    msg   "tableView:objectValueForTableColumn:row:"
    msg   "length"
    mov   x9, #603                       // "k: ", the quote, 598 letters, the dots
    cmp   x0, x9
    cset  w0, eq
    CHECK "tree: a long row is cut at a character"
    TEXT  FT_JSON, "[["
    APPEND 200, "1,"
    APPEND 1, "1],[2,3]]"
    bl    view_show
    PRESS K_RIGHT
    VAR   x0, _view_main
    mov   x2, #204
    msg   "scrollRowToVisible:"
    CLICK 202, 36
    VAR   x0, _view_main
    msg   "visibleRect"
    fcmp  d1, #0.0
    cset  w0, gt
    CHECK "tree: a click on a triangle does not scroll to the selected row"
    SELECTED 0
    CHECK "tree: which stays selected"
    TEXT  FT_JSON, "{\"a\":[1,{\"b\":null}]}"
    mov   w0, #100
    cstr  x1, "100 rounds of the tree"
    bl    churn
    mov   w0, #100
    cstr  x1, "100 more"
    bl    churn
    CHECK "trees die at view_hide"
    // big ones
    TEXT  FT_JSON, ""
    APPEND 2000000, "["
    APPEND 2000000, "]"
    bl    view_show
    CHECK "tree: 2 million levels"
    bl    tic
    PRESS K_RIGHT
    PRESS K_RIGHT, OPTION
    mov   x0, #0
    bl    picture
    cstr  x0, "2 million levels opened, drawn"
    bl    toc
    movz  x0, #0x8480
    movk  x0, #0x1e, lsl #16
    bl    rowsare
    CHECK "tree: all of them open"
    FILL  FT_JSON, 800000, "{\"id\":123456,\"name\":\"some value here\",\"tags\":[true,null]}\n"
    bl    tic
    bl    view_show
    CHECK "tree: 48 MB of json lines"
    mov   x0, #0
    bl    picture
    cstr  x0, "48 MB of json lines, shown as a tree and drawn"
    bl    toc
    bl    tic
    bl    m_all
    mov   x0, #0
    bl    picture
    cstr  x0, "all 4.8 million rows opened, drawn"
    bl    toc
    movz  x0, #0x3e00
    movk  x0, #0x49, lsl #16
    bl    rowsare
    CHECK "tree: all rows"
    bl    tic
    PRESS K_RIGHT
    PRESS K_LEFT
    mov   x0, #0
    bl    picture
    cstr  x0, "one row closed, drawn"
    bl    toc
    cmp   x0, #500
    cset  w0, lo
    CHECK "and that is quick"
    bl    view_find
    cstr  x0, "value"
    bl    needle
    bl    tic
    mov   w0, #-1
    bl    view_next
    cstr  x0, "find with 800,000 hits"
    bl    toc
    VAR   x0, _view_count
    msg   "stringValue"
    cstr  x1, "800000 of 800000"
    bl    is
    CHECK "tree: the last hit"
    bl    view_hide
    mov   w0, #0
    bl    want
    RETN
.macro PATH row, want                    // no row: it is in x0
.ifnb \row
    mov   x0, #\row
.endif
    mov   x1, #1
    bl    copyrows
    bl    tree_path
    cbz   x0, Lpa\@
    bl    vns
Lpa\@:
    mov   x20, x0
    cstr  x1, "\want"
    bl    is
    CHECK "path \want"
.endm
.macro NOPATH row
    mov   x0, #\row
    mov   x1, #1
    bl    copyrows
    bl    tree_path
    cmp   x0, #0
    cset  w0, eq
    CHECK "no path for what XPath does not know"
.endm
.macro FILE kind, name, text
    TEXT  \kind, "\text"
    cstr  x0, "\name"
    bl    open_
    bl    treemode
    cbnz  w0, Lfm\@
    bl    app_reader
Lfm\@:
    bl    m_treeopen
.endm
.macro VALUE row, want
    mov   x0, #\row
    mov   x1, #1
    bl    copyrows
    bl    m_treevalue
    cstr  x0, "\want"
    bl    boardis
    CHECK "value of row \row"
.endm
FN caret                                 // (x0 unit) in the source, which may be hidden
    mov   x2, x0
    mov   x3, #0
    ldr   x0, [x28, #G_TV]
    msg   "setSelectedRange:"
    RETN
FN caretis                               // (x0 unit) -> w0
    mov   x19, x0
    ldr   x0, [x28, #G_TV]
    msg   "selectedRange"
    cmp   x0, x19
    cset  w0, eq
    RETN
FN t_places                              // source and tree keep the place of each other
    FILE  FT_JSON, "s.json", "{\"a\":[1,{\"b\":null}],\n\"c\":[{\"d\":[7,8]}]}"
    bl    app_unread
    mov   x0, #0
    bl    caretis
    CHECK "nothing selected in the tree: the caret stays"
    mov   x0, #35                        // the 8
    bl    caret
    bl    app_reader
    bl    tree_path
    bl    vns
    cstr  x1, ".c[0].d[1]"
    bl    is
    CHECK "the tree opens at the caret"
    bl    app_unread
    mov   x0, #35
    bl    caretis
    CHECK "and back: the caret stays"
    bl    app_reader
    bl    m_treeopen
    mov   x0, #1
    mov   x1, #1
    bl    copyrows
    bl    app_unread
    mov   x0, #1
    bl    caretis
    CHECK "another row: the caret goes there"
    TEXT  FT_JSON, "["                   // rows that are closed at first, far down
    APPEND 3000, "{\"a\":1,\"b\":2},"
    APPEND 1, "3]"
    cstr  x0, "far.json"
    bl    open_
    bl    app_unread
    movz  x0, #37800                     // 14 bytes each: in item 2700
    bl    caret
    bl    app_reader
    VAR   x0, _view_main
    msg   "selectedRow"
    VAR   x9, _view_main
    mov   x2, x0
    mov   x0, x9
    msg   "rectOfRow:"
    fmov  x20, d1
    VAR   x0, _view_main
    msg   "visibleRect"
    fmov  d4, x20
    fadd  d5, d1, d3
    fcmp  d4, d1
    fccmp d4, d5, #0, ge
    cset  w20, lt
    fcmp  d1, #0.0
    cset  w0, gt
    and   w0, w0, w20
    CHECK "a row far down comes on screen"
    RETN
FN t_paths
    FILE  FT_JSON, "p.json", "{\"a\":[1,{\"b c\":null, \"_d1\" : [ [5] ]}],\"\303\251\":2,\"1x\":3,\"\":4}"
    PATH  0, "."
    PATH  1, ".a"
    PATH  2, ".a[0]"
    PATH  4, ".a[1][\"b c\"]"
    PATH  7, ".a[1]._d1[0][0]"
    PATH  8, ".[\"\303\251\"]"
    PATH  9, ".[\"1x\"]"
    PATH  10, ".[\"\"]"
    VALUE 1, "[1,{\"b c\":null, \"_d1\" : [ [5] ]}]"
    VALUE 2, "1"
    VALUE 8, "2"
    FILE  FT_JSON, "v.json", "{\"a\":\"x\\n\\\"\\u00e9\\\" /\",\"b\":\"\",\"c\":[\"d\",\"\\ud800\"]}"
    VALUE 1, "x\n\"\303\251\" /"
    VALUE 4, "d"
    VALUE 5, "\"\\ud800\""
    FILE  FT_XML, "v.xml", "<r><a x='1'>1 &lt; 2 &#233;</a><b>t<i/>&amp;</b ><c><![CDATA[x<y&amp;]]></c><d>p<i/><![CDATA[&lt;]]></d></r>"
    VALUE 1, "1 < 2 \303\251"
    VALUE 2, "t<i/>&amp;"
    VALUE 3, "t"
    FILE  FT_HTML, "v.html", "<ul><li><b>x</b><li>y</ul>"
    VALUE 1, "<b>x</b>"
    VALUE 2, "x"
    FILE  FT_HTML, "v2.html", "<p><3 my good dog <b>Rex</b></p>"
    VALUE 1, "<3 my good dog"
    FILE  FT_XML, "v2.xml", "<r><t><![CDATA[Tom & J]]></t></r>"
    VALUE 1, "Tom & J"
    bl    t_places
    FILE  FT_JSON, "p2.json", "{\"a\":1}\n[2]\n{\"k\":[3]}"
    PATH  0, ".[0]"
    PATH  1, ".[0].a"
    PATH  6, ".[2].k[0]"
    FILE  FT_XML, "p.xml", "<?xml version=\"1.0\"?><r><i/><I>1</I><i a='1'><x>t<y/>u</x></i><n:i/><!--c--></r>"
    NOPATH 0
    PATH  1, "/r"
    PATH  2, "/r/i[1]"
    PATH  3, "/r/I"
    PATH  4, "/r/i[2]"
    PATH  6, "/r/i[2]/x/text()[1]"
    PATH  7, "/r/i[2]/x/y"
    PATH  9, "/r/n:i"
    PATH  10, "/r/comment()[1]"
    FILE  FT_XML, "p4.xml", "<?xml-stylesheet a?><r><p>a<b/>c<![CDATA[d]]><b/> <b/>e<!--1--><?x y?><!--2--></p><q>z</q></r>"
    PATH  0, "/processing-instruction()[1]"
    PATH  3, "/r/p/text()[1]"
    PATH  5, "/r/p/text()[2]"
    PATH  6, "/r/p/text()[2]"
    PATH  9, "/r/p/text()[4]"
    PATH  10, "/r/p/comment()[1]"
    PATH  11, "/r/p/processing-instruction()[1]"
    PATH  12, "/r/p/comment()[2]"
    FILE  FT_XML, "p3.xml", "<r><it/><item/><it\n/><item>1</item></r>"
    PATH  1, "/r/it[1]"
    PATH  2, "/r/item[1]"
    PATH  3, "/r/it[2]"
    PATH  4, "/r/item[2]"
    FILE  FT_HTML, "p.html", "<ul><LI>1<li>2</ul><p>x"
    PATH  2, "/ul/li[2]"
    PATH  3, "/p"
    bl    app_unread
    TEXT  FT_XML, "<r>"
    APPEND 1000000, "<i/>"
    APPEND 1, "</r>"
    bl    view_show
    mov   w9, #1
    str   w9, [x28, #G_READER]
    movz  x0, #0x4240
    movk  x0, #0xf, lsl #16
    PATH  , "/r/i[1000000]"
    bl    tic
    bl    tree_path
    cstr  x0, "the path of the last of a million elements"
    bl    toc
    cmp   x0, #100
    cset  w0, lo
    CHECK "and that is quick"
    str   wzr, [x28, #G_READER]
    bl    view_hide
    RETN
FN m_all                                 // Open All without the app around it
    mov   w9, #1
    str   w9, [x28, #G_READER]
    bl    m_treeopen
    str   wzr, [x28, #G_READER]
    RETN

.zerofill __DATA,__bss,t_find,8,3
.zerofill __DATA,__bss,t_named,8,3
FN named                                 // +[NSPasteboard pasteboardWithName:]: the native find bar writes the find text that all apps share
    mov   x19, x0
    mov   x20, x1
    mov   x21, x2
    mov   x0, x2
    ext   x2, _NSPasteboardNameFind
    msg   "isEqualToString:"
    tbz   w0, #0, 1f
    VAR   x0, t_find
    RETN
1:  mov   x0, x19
    mov   x1, x20
    mov   x2, x21
    VAR   x9, t_named
    blr   x9
    RETN

.section __DATA,__const
.p2align 3
T_parts: .quad t_tree, t_cases, t_text, t_grid, t_page, t_jump, t_pictures   // t_tree sets _view_want back to 0 for the others
.text
.p2align 2
FN _view_selftest, 32
    mov   x21, x0
    mov   w0, #0
    bl    want
    mov   x0, x21
    LA    x19, T_
    str   x0, [x19, #T_DIR]
    bl    _objc_autoreleasePoolPush
    mov   x20, x0
    bl    app_setup
    mov   w9, #1
    str   w9, [x28, #G_TEST]
    cls   x0, NSPasteboard
    msg   "pasteboardWithUniqueName"
    bl    _objc_retain
    LA    x9, _view_board
    str   x0, [x9]
    cls   x0, NSPasteboard
    msg   "pasteboardWithUniqueName"
    bl    _objc_retain
    LA    x9, t_find
    str   x0, [x9]
    cls   x0, NSPasteboard
    selr  x1, "pasteboardWithName:"
    bl    _class_getClassMethod
    LA    x1, named
    bl    _method_setImplementation
    LA    x9, t_named
    str   x0, [x9]
    ldr   x0, [x28, #G_SCROLL]
    msg   "superview"
    msg   "subviews"
    msg   "count"
    str   x0, [x19, #T_SUBS]
    mov   w21, #0
    mov   w22, #0
1:  mov   w0, w21                        // kinds with a reader view: json xml html csv
    bl    view_has
    lsl   w0, w0, w21
    orr   w22, w22, w0
    add   w21, w21, #1
    cmp   w21, #8
    b.lo  1b
    cmp   w22, #0x3c
    cset  w0, eq
    CHECK "kinds"
    cstr  x0, "MEDIT_PARTS"              // bits: which parts to run (parts can run at the same time); default all
    bl    _getenv
    mov   w23, #-1
    cbz   x0, 3f
    bl    _atoi
    mov   w23, w0
3:  mov   w21, #0
4:  lsr   w9, w23, w21
    tbz   w9, #0, 5f
    LA    x9, T_parts
    ldr   x9, [x9, x21, lsl #3]
    blr   x9
5:  add   w21, w21, #1
    cmp   w21, #7
    b.lo  4b
    VAR   x0, _view_board
    msg   "releaseGlobally"
    LA    x9, _view_board
    ldr   x0, [x9]
    str   xzr, [x9]
    bl    _objc_release
    VAR   x0, t_find                     // stays in place: a find bar may still die in the pool below
    msg   "releaseGlobally"
    mov   x0, x20
    bl    _objc_autoreleasePoolPop
    ldr   x0, [x19]
    str   x0, [sp]
    cstr  x0, "%ld failed\n"
    bl    _printf
    mov   x0, #0
    bl    _fflush
    ldr   w0, [x19]
    RETN
