// app_selftest.s: drives the real controller, text view, undo manager and menus of app.s without a user.
//   _app_selftest(x0 writable folder) -> w0 0 or 1     one line per check
//   _app_typebench(x0 file) -> w0                       cost of a key press in that file, window hidden
//   _app_live(x0 file) -> w0                            the same through real key events in a visible window, then quits
.include "app_defs.inc"
.globl _app_shot, _app_selftest, _app_typebench, _app_live
.zerofill __DATA,__bss,T_,96,3
.set T_BAD, 0                            // failed checks
.set T_DIR, 8
.set T_A, 16                             // paths
.set T_RO, 24
.set T_ROF, 32
.set T_LINK, 40
.set T_BADF, 48
.set T_EMPTY, 56
.set T_BORN, 64                          // creation date of T_A
.set T_K, 80                             // file of hard_kinds
.text

.macro CHECK name                        // w0 != 0 passes
    cstr  x1, "\name"
    bl    check
.endm
.macro BYTES r, rl, text                 // constant bytes and their length
    .section __TEXT,__const
Lby\@: .ascii "\text"
Lbe\@:
    .text
    LA    \r, Lby\@
    mov   \rl, #Lbe\@ - Lby\@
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
    RETN

// path(x0 name) -> x0 "DIR/name"
FN path, 32
    LA    x9, T_
    ldr   x9, [x9, #T_DIR]
    stp   x9, x0, [sp]
    add   x0, sp, #16
    cstr  x1, "%s/%s"
    bl    _asprintf
    ldr   x0, [sp, #16]
    RETN

// put(x0 path, x1 bytes, x2 len, w3 mode): fresh file
FN put, 16
    mov   x19, x0
    mov   x20, x1
    mov   x21, x2
    mov   w22, w3
    bl    _unlink
    mov   w9, #0600
    str   x9, [sp]
    mov   x0, x19
    mov   w1, #0x601                     // O_WRONLY | O_CREAT | O_TRUNC
    bl    _open
    mov   w23, w0
    mov   x1, x20
    mov   x2, x21
    bl    _write
    mov   w0, w23
    mov   w1, w22
    bl    _fchmod
    mov   w0, w23
    bl    _close
    RETN

// same(x0 path, x1 bytes, x2 len) -> w0 1 if the file holds exactly that
FN same, 1024
    mov   x20, x1
    mov   x21, x2
    mov   w1, #0
    bl    _open
    tbnz  w0, #31, 8f
    mov   w22, w0
    mov   x1, sp
    mov   x2, #1024
    bl    _read
    mov   x23, x0
    mov   w0, w22
    bl    _close
    cmp   x23, x21
    b.ne  8f
    mov   x0, sp
    mov   x1, x20
    mov   x2, x21
    bl    _memcmp
    cmp   w0, #0
    cset  w0, eq
    RETN
8:  mov   w0, #0
    RETN

// text_is(x0 bytes, x1 len) -> w0 1 if the document is exactly that
FN text_is
    mov   x19, x0
    mov   x20, x1
    bl    app_sync
    ldr   x9, [x28, #G_LEN]
    cmp   x9, x20
    b.ne  1f
    ldr   x0, [x28, #G_TEXT]
    mov   x1, x19
    mov   x2, x20
    bl    _memcmp
    cmp   w0, #0
    cset  w0, eq
    RETN
1:  mov   w0, #0
    RETN

// select(x0 location, x1 length)
FN select
    mov   x2, x0
    mov   x3, x1
    ldr   x0, [x28, #G_TV]
    msg   "setSelectedRange:"
    RETN

// at(x0 location, x1 length) -> w0 1 if that is the selection
FN at
    mov   x19, x0
    mov   x20, x1
    ldr   x0, [x28, #G_TV]
    msg   "selectedRange"
    cmp   x0, x19
    ccmp  x1, x20, #0, eq
    cset  w0, eq
    RETN

// type(x0 C string): one insertion per byte, ASCII, then one turn of the run loop (closes the undo group)
FN type, 16
    mov   x19, x0
1:  ldrb  w9, [x19], #1
    cbz   w9, 2f
    str   x9, [sp]
    mov   x10, sp
11: ldrb  w9, [x19]                      // the rest of a character of more bytes
    and   w11, w9, #0xc0
    cmp   w11, #0x80
    b.ne  12f
    strb  w9, [x10, #1]!
    add   x19, x19, #1
    b     11b
12: mov   x0, sp
    bl    insert
    b     1b
2:  bl    turn
    RETN
// insert(x0 C string): as one insertion at the selection
FN insert
    mov   x2, x0
    cls   x0, NSString
    msg   "stringWithUTF8String:"
    mov   x2, x0
    mov   x3, #-1                        // NSNotFound = "at the selection"
    lsr   x3, x3, #1
    mov   x4, #0
    ldr   x0, [x28, #G_TV]
    msg   "insertText:replacementRange:"
    RETN

// turn(): one short pass of the run loop; a slow (delayed) refresh is not waited for but done
FN turn
    cls   x0, NSDate
    dbl   d0, 0.02
    msg   "dateWithTimeIntervalSinceNow:"
    mov   x19, x0
    cls   x0, NSRunLoop
    msg   "currentRunLoop"
    mov   x2, x19
    msg   "runUntilDate:"
    ldr   w9, [x28, #G_DIRTY]
    cbz   w9, 1f
    bl    app_refresh
1:  RETN

// key(x0 NSString, x1 modifier flags, w2 key code) -> x0 key-down event for the window
FN key, 16
    mov   x19, x0
    mov   x20, x1
    mov   w21, w2
    ldr   x0, [x28, #G_WIN]
    msg   "windowNumber"
    mov   x4, x0
    str   xzr, [sp]                      // isARepeat: one byte at sp+0
    strh  w21, [sp, #2]                  // keyCode: two bytes at sp+2
    cls   x0, NSEvent
    mov   x2, #10
    fmov  d0, xzr
    fmov  d1, xzr
    fmov  d2, xzr
    mov   x3, x20
    mov   x5, #0
    mov   x6, x19
    mov   x7, x19
    msg   "keyEventWithType:location:modifierFlags:timestamp:windowNumber:context:characters:charactersIgnoringModifiers:isARepeat:keyCode:"
    RETN

// command(x0 NSString): Cmd + that key through the main menu -> w0 1 if a menu item took it
FN command
    mov   x1, #(1<<20)
    mov   w2, #0
    bl    key
    mov   x2, x0
    ldr   x0, [x28, #G_APP]
    msg   "mainMenu"
    msg   "performKeyEquivalent:"
    and   w19, w0, #1
    bl    turn
    mov   w0, w19
    RETN

.macro UNDO what
    ldr   x0, [x28, #G_TV]
    msg   "undoManager"
    msg   "\what"
    bl    turn
.endm

FN start
    bl    app_setup
    bl    mkmenus
    mov   w9, #1
    str   w9, [x28, #G_TEST]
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
    RETN

.zerofill __DATA,__bss,t_find,8,3
.zerofill __DATA,__bss,t_named,8,3
FN named                                 // +[NSPasteboard pasteboardWithName:]: AppKit's find writes the text that all apps share
    mov   x19, x0
    mov   x20, x1
    mov   x21, x2
    mov   x0, x2
    ext   x2, _NSPasteboardNameFind
    msg   "isEqualToString:"
    tbz   w0, #0, 1f
    LA    x9, t_find
    ldr   x0, [x9]
    RETN
1:  mov   x0, x19
    mov   x1, x20
    mov   x2, x21
    LA    x9, t_named
    ldr   x9, [x9]
    blr   x9
    RETN

FN _app_selftest, 160
    mov   x19, x0
    bl    _objc_autoreleasePoolPush
    mov   x27, x0
    LA    x26, T_
    str   x19, [x26, #T_DIR]
    bl    start
    cstr  x0, "a.md"
    bl    path
    str   x0, [x26, #T_A]
    cstr  x0, "ro"
    bl    path
    str   x0, [x26, #T_RO]
    cstr  x0, "ro/b.md"
    bl    path
    str   x0, [x26, #T_ROF]
    cstr  x0, "link.md"
    bl    path
    str   x0, [x26, #T_LINK]
    cstr  x0, "bad.md"
    bl    path
    str   x0, [x26, #T_BADF]
    cstr  x0, "empty.md"
    bl    path
    str   x0, [x26, #T_EMPTY]

    str   wzr, [x28, #G_VIEWPREF]        // whatever MEDIT_VIEW says
    ldr   w20, [x28, #G_KIND]
    bl    save_name
    ns    x2, "Untitled.md"
    msg   "isEqualToString:"
    and   w0, w0, #1
    cmp   w20, #FT_MD
    csel  w0, w0, wzr, eq
    CHECK "an untitled document is markdown and Save As suggests Untitled.md"

    // ---- load a CRLF file with characters of 2 and 4 bytes. Units: heading 0-5, "text" 7-11, "end" 16-19, Two 21
    ldr   x0, [x26, #T_A]
    BYTES x1, x2, "# One\r\n\r\ntext \303\251\360\237\230\200 end\r\n\r\n## Two\r\nlast line\r\n"
    mov   w3, #0640
    bl    put
    ldr   x0, [x26, #T_A]
    bl    app_load
    cmp   w0, #0
    cset  w0, eq
    CHECK "load a CRLF file"
    ldr   x0, [x26, #T_A]
    mov   x1, sp
    bl    _stat
    ldp   x9, x10, [sp, #80]             // st_birthtimespec
    stp   x9, x10, [x26, #T_BORN]
    BYTES x0, x1, "# One\n\ntext \303\251\360\237\230\200 end\n\n## Two\nlast line\n"
    bl    text_is
    ldr   x9, [x28, #G_EOL]
    cmp   x9, #2
    csel  w0, w0, wzr, eq
    ldr   w9, [x28, #G_EDITED]
    cmp   w9, #0
    csel  w0, w0, wzr, eq
    CHECK "text is LF inside, CRLF remembered, not edited"
    ldr   x9, [x28, #G_NTOC]
    cmp   x9, #2
    cset  w0, eq
    CHECK "outline has two headings"
    ldr   x0, [x28, #G_TEXT]
    ldr   x1, [x28, #G_LEN]
    mov   x2, #16
    bl    app_u2b
    mov   x20, x0
    ldr   x0, [x28, #G_TEXT]
    mov   x1, x20
    bl    app_b2u
    cmp   x0, #16
    ccmp  x20, #19, #0, eq
    cset  w0, eq
    CHECK "UTF-16 and byte offsets agree behind an emoji"
    // characters of 1, 2, 3 and 4 bytes: ten bytes a group, so each kind meets the vector and the scalar path
    BYTES x23, x24, "a\303\251\342\202\254\360\237\230\200b\303\251\342\202\254\360\237\230\200c\303\251\342\202\254\360\237\230\200d\303\251\342\202\254\360\237\230\200e\303\251\342\202\254\360\237\230\200"
    mov   x20, #0                        // unit
    mov   w21, #1
    mov   x22, #0                        // its byte, counted one character at a time
1:  mov   x0, x23
    mov   x1, x24
    mov   x2, x20
    bl    app_u2b
    cmp   x0, x22
    csel  w21, w21, wzr, eq
    mov   x0, x23
    mov   x1, x22
    bl    app_b2u
    cmp   x0, x20
    csel  w21, w21, wzr, eq
    cmp   x22, x24
    b.hs  3f
    ldrb  w9, [x23, x22]
    mov   x10, #1
    mov   x11, #1
    cmp   w9, #0xc0
    b.lo  2f
    mov   x10, #2
    cmp   w9, #0xe0
    b.lo  2f
    mov   x10, #3
    cmp   w9, #0xf0
    b.lo  2f
    mov   x10, #4
    mov   x11, #2
2:  add   x22, x22, x10
    add   x20, x20, x11
    b     1b
3:  mov   w0, w21
    cmp   x20, #25
    csel  w0, w0, wzr, eq
    CHECK "both conversions agree with a plain count at every character"
    bl    app_flush
    mov   x2, #2                         // the heading's font in the storage is the heading font
    bl    fontat
    mov   x20, x0
    mov   x2, #8
    bl    fontat
    cmp   x0, x20
    cset  w0, ne
    ldr   x9, [x28, #G_CUR]
    ldrb  w10, [x9, #2]
    cmp   w10, #(S_BOLD | 1)
    csel  w0, w0, wzr, eq
    ldrb  w10, [x9, #8]
    cmp   w10, #0
    csel  w0, w0, wzr, eq
    CHECK "heading and body have their own fonts"

    // ---- type, undo, redo
    mov   x0, #39
    mov   x1, #0
    bl    select
    cstr  x0, "# Three"
    bl    type
    BYTES x0, x1, "# One\n\ntext \303\251\360\237\230\200 end\n\n## Two\nlast line\n# Three"
    bl    text_is
    ldr   w9, [x28, #G_EDITED]
    and   w0, w0, w9
    ldr   x9, [x28, #G_NTOC]
    cmp   x9, #3
    csel  w0, w0, wzr, eq
    CHECK "typing changes text, edited mark and outline"
    UNDO  "undo"
    BYTES x0, x1, "# One\n\ntext \303\251\360\237\230\200 end\n\n## Two\nlast line\n"
    bl    text_is
    ldr   w9, [x28, #G_EDITED]
    cmp   w9, #0
    csel  w0, w0, wzr, eq
    CHECK "undo brings the text back and clears the edited mark"
    UNDO  "redo"
    ldr   x9, [x28, #G_NTOC]
    cmp   x9, #3
    cset  w0, eq
    CHECK "redo"
    UNDO  "undo"
    ldr   x0, [x28, #G_TV]
    mov   x2, #0
    msg   "deleteBackward:"
    bl    turn
    BYTES x0, x1, "# One\n\ntext \303\251\360\237\230\200 end\n\n## Two\nlast line"
    bl    text_is
    CHECK "delete backward"
    UNDO  "undo"

    // ---- formatting through the menu's key equivalents
    mov   x0, #7
    mov   x1, #4
    bl    select
    ns    x0, "b"
    bl    command
    mov   w20, w0
    BYTES x0, x1, "# One\n\n**text** \303\251\360\237\230\200 end\n\n## Two\nlast line\n"
    bl    text_is
    and   w20, w20, w0
    mov   x0, #9
    mov   x1, #4
    bl    at
    and   w0, w0, w20
    CHECK "Cmd+B makes the selection bold and keeps it selected"
    UNDO  "undo"
    BYTES x0, x1, "# One\n\ntext \303\251\360\237\230\200 end\n\n## Two\nlast line\n"
    bl    text_is
    CHECK "one undo removes the bold"
    mov   x0, #16
    mov   x1, #3
    bl    select
    ns    x0, "i"
    bl    command
    BYTES x0, x1, "# One\n\ntext \303\251\360\237\230\200 *end*\n\n## Two\nlast line\n"
    bl    text_is
    CHECK "Cmd+I behind an emoji"
    UNDO  "undo"
    mov   x0, #30
    mov   x1, #0
    bl    select
    ns    x0, "3"
    bl    command
    BYTES x0, x1, "# One\n\ntext \303\251\360\237\230\200 end\n\n## Two\n### last line\n"
    bl    text_is
    CHECK "Cmd+3 makes a heading"
    UNDO  "undo"

    // ---- find
    mov   x0, #0
    mov   x1, #0
    bl    select
    ns    x0, "f"
    bl    command
    ldr   w9, [x28, #G_FINDON]
    and   w0, w0, w9
    CHECK "Cmd+F opens the find bar"
    ns    x0, "END"
    bl    app_find_text
    mov   x0, #16
    mov   x1, #3
    bl    at
    ldr   x9, [x28, #G_NMAT]
    cmp   x9, #1
    csel  w0, w0, wzr, eq
    CHECK "find ignores case and selects behind an emoji"
    ns    x0, "t"                        // t e x t, Two, last
    bl    app_find_text
    ldr   x20, [x28, #G_NMAT]            // now on Two
    mov   x0, #1
    bl    app_find_go                    // last
    mov   x0, #1
    bl    app_find_go                    // wraps to text
    mov   x0, #7
    mov   x1, #1
    bl    at
    mov   w21, w0
    mov   x0, #-1
    bl    app_find_go
    mov   x0, #31                        // and back
    mov   x1, #1
    bl    at
    and   w0, w0, w21
    cmp   x20, #4
    csel  w0, w0, wzr, eq
    CHECK "next and previous walk the matches"
    ns    x0, "nothing here"
    bl    app_find_text
    ldr   x9, [x28, #G_NMAT]
    cmp   x9, #0
    cset  w0, eq
    CHECK "no match, no crash"
    mov   x0, #0
    bl    m_done

    // ---- outline
    mov   x0, #1
    bl    app_jump
    mov   x0, #21
    mov   x1, #0
    bl    at
    mov   w20, w0
    ldr   x0, [x28, #G_TABLE]
    msg   "selectedRow"
    cmp   x0, #1
    csel  w0, w20, wzr, eq
    CHECK "outline jump puts the caret at the heading"

    // ---- pasted line ends
    mov   x0, #39
    mov   x1, #0
    bl    select
    cstr  x0, "a\r\nb\rc"
    bl    insert
    bl    turn
    BYTES x0, x1, "# One\n\ntext \303\251\360\237\230\200 end\n\n## Two\nlast line\na\nb\nc"
    bl    text_is
    CHECK "inserted CRLF and CR become LF"

    // ---- save
    ns    x0, "s"
    bl    command
    mov   w20, w0
    ldr   x0, [x26, #T_A]
    BYTES x1, x2, "# One\r\n\r\ntext \303\251\360\237\230\200 end\r\n\r\n## Two\r\nlast line\r\na\r\nb\r\nc"
    bl    same
    and   w0, w0, w20
    ldr   w9, [x28, #G_EDITED]
    cmp   w9, #0
    csel  w0, w0, wzr, eq
    CHECK "Cmd+S writes CRLF back and clears the edited mark"
    ldr   x0, [x26, #T_A]
    mov   x1, sp
    bl    _stat
    ldrh  w9, [sp, #4]
    and   w9, w9, #0777
    cmp   w9, #0640
    cset  w0, eq
    CHECK "file mode kept"
    ldp   x9, x10, [sp, #80]
    ldp   x11, x12, [x26, #T_BORN]
    cmp   x9, x11
    ccmp  x10, x12, #0, eq
    cset  w0, eq
    CHECK "creation date kept"
    bl    litter
    cmp   w0, #0
    cset  w0, eq
    CHECK "no temporary file left"

    // ---- someone else writes the file
    ldr   x0, [x26, #T_A]
    BYTES x1, x2, "theirs\n"
    mov   w3, #0644
    bl    put
    cstr  x0, "x"
    bl    type
    str   wzr, [x28, #G_ASKED]
    str   wzr, [x28, #G_ANSWER]          // Cancel
    bl    app_save
    mov   w20, w0
    ldr   x0, [x26, #T_A]
    BYTES x1, x2, "theirs\n"
    bl    same
    cmp   w20, #0
    csel  w0, w0, wzr, eq
    ldr   w9, [x28, #G_ASKED]
    cmp   w9, #1
    csel  w0, w0, wzr, eq
    CHECK "a file changed by others is not overwritten without a yes"
    mov   w9, #1
    str   w9, [x28, #G_ANSWER]           // Save Anyway
    bl    app_save
    CHECK "with a yes it is"

    // ---- closing
    cstr  x0, "y"
    bl    type
    mov   w9, #1
    str   w9, [x28, #G_ANSWER]           // Cancel
    bl    app_may_close
    mov   w20, w0
    mov   w9, #2
    str   w9, [x28, #G_ANSWER]           // Don't Save
    bl    app_may_close
    mov   w21, w0
    str   wzr, [x28, #G_ANSWER]          // Save
    bl    app_may_close
    mov   w22, w0
    ldr   w9, [x28, #G_EDITED]
    cmp   w20, #0
    ccmp  w21, #1, #0, eq
    ccmp  w22, #1, #0, eq
    ccmp  w9, #0, #0, eq
    cset  w0, eq
    CHECK "closing with edits asks: cancel, discard, save"
    cstr  x0, "y"
    bl    type
    mov   w9, #2
    str   w9, [x28, #G_ANSWER]           // Don't Save, through the window's own delegate call
    ldr   x0, [x28, #G_CTL]
    ldr   x2, [x28, #G_WIN]
    msg   "windowShouldClose:"
    and   w20, w0, #1
    str   wzr, [x28, #G_ASKED]
    mov   w9, #1
    str   w9, [x28, #G_ANSWER]           // Cancel
    ldr   x0, [x28, #G_CTL]
    ldr   x2, [x28, #G_APP]
    msg   "applicationShouldTerminate:"
    mov   x21, x0                        // the quit that follows the close does not ask twice
    ldr   w22, [x28, #G_ASKED]
    cstr  x0, "w"
    bl    type
    ldr   x0, [x28, #G_CTL]
    ldr   x2, [x28, #G_WIN]
    msg   "windowShouldClose:"
    and   w23, w0, #1
    ldr   x0, [x28, #G_CTL]
    ldr   x2, [x28, #G_APP]
    msg   "applicationShouldTerminate:"
    ldr   w9, [x28, #G_ASKED]
    cmp   w20, #1
    ccmp  x21, #1, #0, eq
    ccmp  w22, #0, #0, eq
    ccmp  w23, #0, #0, eq
    ccmp  x0, #0, #0, eq
    ccmp  w9, #2, #0, eq
    cset  w0, eq
    CHECK "after Don't Save, a new edit makes close and quit ask again"
    str   wzr, [x28, #G_DISCARD]
    str   wzr, [x28, #G_ANSWER]
    bl    app_save

    // ---- a symbolic link stays a link
    ldr   x0, [x26, #T_LINK]
    bl    _unlink
    cstr  x0, "a.md"
    ldr   x1, [x26, #T_LINK]
    bl    _symlink
    ldr   x0, [x26, #T_LINK]
    bl    app_load
    cstr  x0, "z"
    bl    type
    bl    app_save
    mov   w20, w0
    ldr   x0, [x26, #T_LINK]
    mov   x1, sp
    bl    _lstat
    ldrh  w9, [sp, #4]
    and   w9, w9, #0xf000
    mov   w10, #0xa000
    cmp   w9, w10
    csel  w0, w20, wzr, eq
    CHECK "saving through a symbolic link keeps the link"

    // ---- a folder that does not let us write
    ldr   x0, [x26, #T_RO]
    mov   w1, #0755
    bl    _mkdir
    ldr   x0, [x26, #T_RO]
    mov   w1, #0755
    bl    _chmod
    ldr   x0, [x26, #T_ROF]
    BYTES x1, x2, "keep\n"
    mov   w3, #0644
    bl    put
    ldr   x0, [x26, #T_RO]
    mov   w1, #0555
    bl    _chmod
    ldr   x0, [x26, #T_ROF]
    bl    app_load
    cstr  x0, "mine "
    bl    type
    str   wzr, [x28, #G_ASKED]
    bl    app_save
    mov   w20, w0
    ldr   x0, [x26, #T_ROF]
    BYTES x1, x2, "keep\n"
    bl    same
    mov   w21, w0
    BYTES x0, x1, "mine keep\n"
    bl    text_is
    and   w21, w21, w0
    ldr   w9, [x28, #G_EDITED]
    and   w21, w21, w9
    ldr   w9, [x28, #G_ASKED]
    cmp   w20, #0
    ccmp  w9, #1, #0, eq
    csel  w0, w21, wzr, eq
    CHECK "failed save: the user is told, file and text are both intact"
    ldr   x0, [x28, #G_SAID]
    cbz   x0, 1f
    cstr  x1, "folder"
    bl    _strstr
1:  cmp   x0, #0
    cset  w0, ne
    CHECK "a folder that refuses new files is named as the reason"
    ldr   x0, [x26, #T_RO]
    mov   w1, #0755
    bl    _chmod
    ldr   x0, [x26, #T_ROF]
    mov   w1, #0444
    bl    _chmod
    bl    app_save
    cmp   w0, #0
    cset  w0, eq
    CHECK "a read-only file is not replaced"
    ldr   x0, [x26, #T_ROF]
    mov   w1, #0644
    bl    _chmod
    bl    app_save
    mov   w20, w0
    ldr   x0, [x26, #T_ROF]
    BYTES x1, x2, "mine keep\n"
    bl    same
    and   w0, w0, w20
    CHECK "the same save works once it may"

    // ---- not UTF-8, missing, empty
    ldr   x0, [x26, #T_BADF]
    BYTES x1, x2, "ab\377cd"
    mov   w3, #0644
    bl    put
    ldr   x0, [x26, #T_BADF]
    bl    app_load
    cmn   w0, #1
    cset  w20, eq
    cstr  x0, "missing.md"
    bl    path
    bl    app_load
    cmp   w0, #2
    csel  w20, w20, wzr, eq
    BYTES x0, x1, "mine keep\n"
    bl    text_is
    and   w0, w0, w20
    CHECK "bad files are refused, the open document stays"
    ldr   x0, [x26, #T_EMPTY]
    BYTES x1, x2, ""
    mov   w3, #0644
    bl    put
    ldr   x0, [x26, #T_EMPTY]
    bl    app_load
    mov   w20, w0
    mov   w0, #F_BOLD                    // toggles and jumps in an empty document
    bl    app_format
    mov   x0, #0
    bl    app_jump
    bl    turn
    ldr   x0, [x28, #G_TV]
    mov   x2, #0
    msg   "selectAll:"
    cstr  x0, "# hi\n"
    bl    type
    bl    app_save
    ldr   x0, [x26, #T_EMPTY]
    BYTES x1, x2, "# hi\n"
    bl    same
    cmp   w20, #0
    csel  w0, w0, wzr, eq
    CHECK "empty file: format, type, save"
    bl    hard_text
    bl    hard_files
    cstr  x0, "MEDIT_NO_KINDS"           // test_app.sh sets it when a module of the other kinds is missing
    bl    _getenv
    cbz   x0, 1f
    cstr  x0, "skip: file kinds and the reader view, their modules are missing\n"
    bl    _printf
    b     2f
1:  bl    kinds
    bl    reader
    bl    reader_safe
    bl    long_lines
    bl    outline_rows
    bl    titles
    bl    narrow
2:  bl    comforts
    bl    failed_open
    bl    composing
    bl    late_find                      // last: AppKit ends the process if it fails

    LA    x26, T_
    ldr   x19, [x26]
    str   x19, [sp]
    cstr  x0, "%llu failed\n"
    bl    _printf
    mov   x0, #0
    bl    _fflush
    mov   x0, x27
    bl    _objc_autoreleasePoolPop
    cmp   x19, #0
    cset  w0, ne
    RETN

// ---- comforts(): qol.s
// after(x0 text, x1 length, x2 caret, x3 selected, x4 method, x5 wanted text, x6 length, x7 caret, x8 selected) -> w0 1
// Opens the text, selects, sends the method to the text view (a key command) or, with x4 = 0, types what t_type holds.
.zerofill __DATA,__bss,t_type,8,3
FN after, 48
    stp   x2, x3, [sp]
    stp   x5, x6, [sp, #16]
    stp   x7, x8, [sp, #32]
    mov   x19, x4
    bl    load
    bl    app_flush
    ldp   x0, x1, [sp]
    bl    select
    cbz   x19, 1f
    ldr   x0, [x28, #G_TV]
    mov   x2, x19
    msg   "doCommandBySelector:"
    bl    turn
    b     2f
1:  LA    x9, t_type
    ldr   x0, [x9]
    bl    type
2:  ldp   x0, x1, [sp, #16]
    bl    text_is
    mov   w20, w0
    ldp   x0, x1, [sp, #32]
    bl    at
    and   w0, w0, w20
    cbnz  w0, 3f
    ldr   x0, [x28, #G_TEXT]             // what came instead
    str   x0, [sp]
    cstr  x0, "     got: %s\n"
    bl    _printf
    mov   w0, #0
3:  RETN
.macro RETURN from, caret, want, now, name
    BYTES x0, x1, "\from"
    mov   x2, #\caret
    mov   x3, #0
    selr  x4, "insertNewline:"
    BYTES x5, x6, "\want"
    mov   x7, #\now
    mov   x8, #0
    bl    after
    CHECK "\name"
.endm
.macro TYPED keys, from, at, len, want, now, nowlen, name
    cstr  x0, "\keys"
    LA    x9, t_type
    str   x0, [x9]
    BYTES x0, x1, "\from"
    mov   x2, #\at
    mov   x3, #\len
    mov   x4, #0
    BYTES x5, x6, "\want"
    mov   x7, #\now
    mov   x8, #\nowlen
    bl    after
    CHECK "\name"
.endm
// act(x0 bytes, x1 length, x2 from, x3 selected, x4 action of the controller)
FN act
    mov   x19, x2
    mov   x20, x3
    mov   x21, x4
    bl    load
    bl    app_flush
    mov   x0, x19
    mov   x1, x20
    bl    select
    ldr   x0, [x28, #G_CTL]
    mov   x1, x21
    mov   x2, #0
    bl    _objc_msgSend
    bl    turn
    RETN
.macro ACT action, from, at, len, want, now, nowlen, name
    BYTES x0, x1, "\from"
    mov   x2, #\at
    mov   x3, #\len
    selr  x4, "\action"
    bl    act
    BYTES x0, x1, "\want"
    bl    text_is
    mov   w20, w0
    mov   x0, #\now
    mov   x1, #\nowlen
    bl    at
    and   w0, w0, w20
    CHECK "\name"
.endm
// clip(x0 NSString): the private clipboard holds it; then the paste that makes a link -> w0
FN clip
    mov   x19, x0
    ldr   x0, [x28, #G_BOARD]
    msg   "clearContents"
    ldr   x0, [x28, #G_BOARD]
    mov   x2, x19
    ext   x3, _NSPasteboardTypeString
    msg   "setString:forType:"
    ldr   x0, [x28, #G_BOARD]
    bl    q_paste_link
    mov   w19, w0
    bl    turn
    mov   w0, w19
    RETN
.macro PASTE address, from, at, len, did, want, now, name
    BYTES x0, x1, "\from"
    bl    load
    bl    app_flush
    mov   x0, #\at
    mov   x1, #\len
    bl    select
    ns    x0, "\address"
    bl    clip
    cmp   w0, #\did
    cset  w20, eq
    BYTES x0, x1, "\want"
    bl    text_is
    and   w20, w20, w0
    .if \did
    mov   x0, #\now
    mov   x1, #0
    .else
    mov   x0, #\at
    mov   x1, #\len
    .endif
    bl    at
    and   w0, w0, w20
    CHECK "\name"
.endm
.macro NAME from, want, name
    ldr   x0, [x28, #G_CTL]
    msg   "newDocument:"
    cstr  x0, "\from"
    bl    insert
    bl    turn
    bl    save_name
    mov   x20, x0
    msg   "UTF8String"
    cstr  x1, "\want"
    bl    _strcmp
    cmp   w0, #0
    cset  w0, eq
    CHECK "\name"
.endm
.macro WORDS text, n
    BYTES x0, x1, "\text"
    bl    q_words
    cmp   x0, #\n
    csel  w20, w20, wzr, eq
.endm
// tipped(x0 C string) -> w0 1 if the hover text is that
FN tipped
    mov   x19, x0
    bl    q_tip
    msg   "UTF8String"
    mov   x1, x19
    bl    _strcmp
    cmp   w0, #0
    cset  w0, eq
    RETN
// samelines(x0 what q_keep wrote) -> w0 1 if the same line is on top now, within 2 points
FN samelines, 32
    mov   x19, x0
    mov   x0, sp
    bl    q_keep
    ldp   x9, x10, [sp, #16]
    ldp   x11, x12, [x19, #16]
    fmov  d0, x10
    fmov  d1, x12
    fabd  d0, d0, d1
    fmov  d1, #2.0
    fcmp  d0, d1
    cset  w0, ls
    cmp   x9, x11
    csel  w0, w0, wzr, eq
    cmp   x9, #100                       // and it is not the top of the text
    csel  w0, w0, wzr, hs
    RETN

.macro KEYED sel, from, at, len, want, now, nowlen, name
    BYTES x0, x1, "\from"
    mov   x2, #\at
    mov   x3, #\len
    selr  x4, "\sel"
    BYTES x5, x6, "\want"
    mov   x7, #\now
    mov   x8, #\nowlen
    bl    after
    CHECK "\name"
.endm
.macro LINE n, want, name
    mov   x0, #\n
    bl    l_line
    mov   x0, #\want
    mov   x1, #0
    bl    at
    CHECK "\name"
.endm

FN readtime                              // 481 words -> w0
    mov   x0, #1000
    bl    _malloc
    mov   x19, x0
    mov   x9, #0
    mov   w10, #0x2061                   // "a "
1:  strh  w10, [x19, x9]
    add   x9, x9, #2
    cmp   x9, #962
    b.lo  1b
    mov   x0, x19
    mov   x1, #962
    bl    load
    mov   x0, x19
    bl    _free
    cstr  x0, "481 words, 1 line, 2 minutes to read"
    bl    tipped
    RETN

FN badplaces                             // (x0 object): kept as the places; nobody may fall over it. Then the good ones come back
    mov   x19, x0
    ldr   x0, [x28, #G_STORE]
    ns    x2, "Places"
    msg   "objectForKey:"
    bl    _objc_retain
    mov   x20, x0
    ldr   x0, [x28, #G_STORE]
    mov   x2, x19
    ns    x3, "Places"
    msg   "setObject:forKey:"
    bl    q_return
    bl    q_leave
    ldr   x0, [x28, #G_STORE]
    mov   x2, x20
    ns    x3, "Places"
    msg   "setObject:forKey:"
    mov   x0, x20
    bl    _objc_release
    RETN
.macro GOTO text, at, want, name          // Cmd+click on that unit would open: the end of the address
    BYTES x0, x1, "\text"
    mov   x2, #\at
    cstr  x3, "\want"
    bl    goto
    CHECK "\name"
.endm
FN goto                                  // -> w0. want "" = no link, or nothing that opens
    mov   x20, x2
    mov   x21, x3
    LA    x9, _k_url
    str   xzr, [x9]
    bl    load
    bl    app_flush
    mov   x0, x20
    bl    k_link
    cbz   x0, 1f
    bl    k_follow
1:  ldrb  w9, [x21]
    LA    x10, _k_url
    ldr   x19, [x10]
    cbnz  w9, 2f
    cmp   x19, #0
    cset  w0, eq
    RETN
2:  cbz   x19, 8f
    mov   x0, x21
    bl    nsc
    mov   x2, x0
    mov   x0, x19
    msg   "hasSuffix:"
    and   w0, w0, #1
    RETN
8:  mov   w0, #0
    RETN
FN clicked, 16                           // (x0 unit) Cmd+click in the middle of that character, through the real method
    mov   x19, x0
    ldr   x0, [x28, #G_LM]               // else places are estimates
    ldr   x2, [x28, #G_TC]
    msg   "ensureLayoutForTextContainer:"
    mov   x2, x19
    mov   x3, #1
    mov   x4, #0
    ldr   x0, [x28, #G_LM]
    msg   "glyphRangeForCharacterRange:actualCharacterRange:"
    mov   x2, x0
    mov   x3, x1
    ldr   x4, [x28, #G_TC]
    ldr   x0, [x28, #G_LM]
    msg   "boundingRectForGlyphRange:inTextContainer:"
    fmov  d4, #0.5
    fmadd d0, d2, d4, d0
    fmadd d1, d3, d4, d1
    stp   d0, d1, [sp]
    ldr   x0, [x28, #G_TV]
    msg   "textContainerOrigin"
    ldp   d2, d3, [sp]
    fadd  d0, d0, d2
    fadd  d1, d1, d3
    ldr   x0, [x28, #G_TV]
    mov   x2, #0
    msg   "convertPoint:toView:"
    stp   d0, d1, [sp]
    ldr   x0, [x28, #G_WIN]
    msg   "windowNumber"
    mov   x5, x0
    ldp   d0, d1, [sp]
    fmov  d2, xzr
    cls   x0, NSEvent
    mov   x2, #1                         // left mouse down
    mov   x3, #1 << 20
    mov   x4, x5
    mov   x5, #0
    mov   x6, #0
    mov   x7, #1
    fmov  s3, #1.0
    msg   "mouseEventWithType:location:modifierFlags:timestamp:windowNumber:context:eventNumber:clickCount:pressure:"
    mov   x20, x0
    ldr   x0, [x28, #G_WIN]              // the button goes up: NSTextView waits for that if it is no link
    msg   "windowNumber"
    mov   x4, x0
    cls   x0, NSEvent
    mov   x2, #2
    mov   x3, #0
    mov   x5, #0
    mov   x6, #0
    mov   x7, #1
    ldp   d0, d1, [sp]
    fmov  d2, xzr
    fmov  s3, #1.0
    msg   "mouseEventWithType:location:modifierFlags:timestamp:windowNumber:context:eventNumber:clickCount:pressure:"
    mov   x2, x0
    mov   w3, #0
    ldr   x0, [x28, #G_APP]
    msg   "postEvent:atStart:"
    ldr   x0, [x28, #G_TV]
    mov   x2, x20
    msg   "mouseDown:"
    ldr   x0, [x28, #G_APP]              // a click that we handle leaves the mouse-up in the queue
    mov   x2, #1 << 2
    mov   x3, #0
    msg   "discardEventsMatchingMask:beforeEvent:"
    RETN
FN links
    bl    fresh
    bl    round6
    bl    round7
    bl    round8
    bl    round9
    bl    round10
    bl    round11
    bl    round12
    bl    round13
    GOTO  "a [w **b**](http://a.b/c \"t\") d", 6, "http://a.b/c", "Cmd+click on the words of a link"
    GOTO  "a [w **b**](http://a.b/c \"t\") d", 14, "http://a.b/c", "on its address"
    GOTO  "a [w](http://a.b) d", 0, "", "beside it: no link"
    GOTO  "a [w](http://a.b) d", 17, "", "right behind it: no link"
    GOTO  "x <https://c.d/e>", 6, "https://c.d/e", "on <address>"
    GOTO  "x https://e.f/x", 6, "https://e.f/x", "on a bare address"
    GOTO  "x www.e.f/x", 6, "https://www.e.f/x", "on www"
    GOTO  "x me@e.io", 4, "mailto:me@e.io", "on a mail address"
    GOTO  "[![i](a.png)](https://e.f)", 3, "", "on an image in a link: a file that is not there"
    GOTO  "[![i](a.png)](https://e.f)", 16, "https://e.f", "on the address around the image"
    GOTO  "[r][Ref] x\n\n[ref]: https://r.s 'T'\n", 1, "https://r.s", "on a link with a label"
    GOTO  "[ref][] [q]\n\n[ref]: <https://r.s>\n[q]: https://q.s\n", 9, "https://q.s", "on [q]"
    GOTO  "[ref][] [q]\n\n[ref]: <https://r.s>\n[q]: https://q.s\n", 2, "https://r.s", "on [ref][]"
    GOTO  "[ref]\n\n[ref]: https://r.s\n", 16, "https://r.s", "on the line that defines it"
    GOTO  "[a](javascript:alert) [b](x-app://y)", 1, "", "a script does not open"
    GOTO  "[a](javascript:alert) [b](x-app://y)", 23, "", "another app does not open"
    GOTO  "`[a](http://a.b)`", 3, "", "code is no link"
    GOTO  "![logo](logo@2x.png)", 3, "", "a file name with @ is no mail address"
    GOTO  "[https://a.com/x](https://b.c)", 5, "https://b.c", "words that are an address: the target counts"
    GOTO  "[https://a.com/x][no]", 5, "https://a.com/x", "with no target, the words"
    GOTO  "[w](https://e.org/F_\\(b\\)?a=1&amp;b=2)", 1, "https://e.org/F_(b)?a=1&b=2", "escapes in the address"
    GOTO  "https://e.org/a\\_b", 3, "a%5C_b", "a bare address has none"
    GOTO  "[a](.)", 1, "/", "a folder is a file"
    BYTES x0, x1, "[a](#two--b-2)\n\n# One\n\ntext\n\n## Two & `B` 2\n"
    bl    load
    bl    app_flush
    mov   x0, #1
    bl    k_link
    bl    k_follow
    mov   x0, #29
    mov   x1, #0
    bl    at
    CHECK "#name goes to the heading"
    BYTES x0, x1, "[x](#\320\277\321\200)\n\n# \320\237\321\200\n"
    bl    load
    bl    app_flush
    mov   x0, #1
    bl    k_link
    bl    k_follow
    mov   x0, #10
    mov   x1, #0
    bl    at
    CHECK "#name in Cyrillic"
    LA    x9, _k_url
    str   xzr, [x9]
    BYTES x0, x1, "abc\n\nsee [w](https://z.z) d\n"
    bl    load
    bl    app_flush
    mov   x0, #10
    bl    clicked
    LA    x9, _k_url
    ldr   x0, [x9]
    ns    x2, "https://z.z"
    msg   "isEqualToString:"
    CHECK "a real Cmd+click opens the link"
    RETN
FN remembers, 64                         // -> w0
    cls   x0, NSMutableDictionary
    bl    _objc_opt_new
    str   x0, [x28, #G_STORE]
    mov   x0, #40000                     // 20,000 lines
    bl    _malloc
    mov   x19, x0
    mov   x9, #0
    mov   w10, #0x0a61
1:  strh  w10, [x19, x9]
    add   x9, x9, #2
    mov   x11, #40000
    cmp   x9, x11
    b.lo  1b
    mov   x0, x19
    mov   x1, #40000
    bl    load
    bl    app_flush
    mov   x0, #30000
    mov   x1, #3
    bl    select
    ldr   x0, [x28, #G_TV]
    mov   x2, #30000
    mov   x3, #0
    msg   "scrollRangeToVisible:"
    bl    turn
    mov   x0, sp
    bl    q_keep
    bl    app_may_close
    mov   w20, w0
    mov   x0, x19                        // opened again: from the start of the text, then back
    mov   x1, #40000
    bl    load
    bl    app_flush
    bl    q_return
    bl    turn
    mov   x0, #30000
    mov   x1, #3
    bl    at
    and   w20, w20, w0
    mov   x0, sp
    bl    samelines
    and   w20, w20, w0
    cstr  x0, "1\n2"                      // another program wrote there
    bl    nsc
    bl    badplaces
    cls   x0, NSArray
    ns    x2, "a"
    msg   "arrayWithObject:"
    mov   x2, x0
    cls   x0, NSArray
    msg   "arrayWithObject:"
    bl    badplaces
    BYTES x0, x1, "ab"                   // the file is short now
    bl    load
    bl    q_return
    mov   x0, #2
    mov   x1, #0
    bl    at
    and   w20, w20, w0
    mov   x0, x19
    bl    _free
    mov   w0, w20
    RETN
FN forgets                               // -> w0
    ldr   x0, [x28, #G_STORE]
    msg   "count"
    mov   x19, x0
    bl    q_clear
    ldr   x0, [x28, #G_STORE]
    msg   "count"
    cmp   x19, #1
    ccmp  x0, #0, #0, eq
    cset  w19, eq
    ldr   x0, [x28, #G_STORE]
    str   xzr, [x28, #G_STORE]
    bl    _objc_release
    mov   w0, w19
    RETN

// lines(): commands of lines.s
FN lines
    // Tab
    KEYED "insertTab:", "- a\n- b", 7, 0, "- a\n  - b", 9, 0, "Tab puts an item under the one above"
    KEYED "insertTab:", "1. a\n2. b", 9, 0, "1. a\n   1. b", 12, 0, "Tab under a number goes three spaces in and starts at 1"
    KEYED "insertTab:", "1. a\n   1. b\n2. c", 17, 0, "1. a\n   1. b\n   2. c", 20, 0, "Tab behind a nested number goes on"
    KEYED "insertTab:", "1. a\n   - b\n2. c", 16, 0, "1. a\n   - b\n   1. c", 19, 0, "Tab behind a nested bullet starts at 1"
    KEYED "insertTab:", "1. a\n1000. b", 12, 0, "1. a\n   1. b", 12, 0, "Tab on a long number"
    KEYED "insertTab:", "- a\n\t- b\n\t- c", 13, 0, "- a\n\t- b\n\t  - c", 15, 0, "Tab behind a margin with a tab"
    KEYED "insertBacktab:", "- a\n\t- b\n\t  - c", 15, 0, "- a\n\t- b\n\t- c", 13, 0, "and back"
    KEYED "insertTab:", "-   a\n-   b", 11, 0, "-   a\n    -   b", 15, 0, "Tab goes under the text of the item above"
    KEYED "insertTab:", "-\ta\n- b", 7, 0, "-\ta\n    - b", 11, 0, "with a tab behind the marker"
    KEYED "insertTab:", "-      a\n- b", 12, 0, "-      a\n  - b", 14, 0, "with code in the item"
    KEYED "insertTab:", "- \n- b", 6, 0, "- \n  - b", 8, 0, "Tab under an empty item"
    KEYED "insertTab:", "- [ ] a\n- [ ] b", 14, 0, "- [ ] a\n  - [ ] b", 16, 0, "Tab on a to-do"
    KEYED "insertTab:", "- a\n  - b\n- c", 12, 0, "- a\n  - b\n  - c", 14, 0, "Tab behind a nested item: beside it"
    KEYED "insertTab:", "- a\n  - b", 9, 0, "- a\n  - b", 9, 0, "Tab goes no deeper than Markdown allows"
    KEYED "insertTab:", "- a", 3, 0, "- a", 3, 0, "Tab on the first item: nothing to go under"
    KEYED "insertTab:", "> - a\n> - b", 11, 0, "> - a\n>   - b", 13, 0, "Tab in a quote"
    KEYED "insertTab:", "- a\n- b\n\n- c\n- d", 4, 9, "- a\n  - b\n\n  - c\n- d", 4, 12, "Tab on more items, the empty line stays empty"
    UNDO  "undo"
    BYTES x0, x1, "- a\n- b\n\n- c\n- d"
    bl    text_is
    CHECK "one undo takes Tab back"
    KEYED "insertTab:", "- \303\251\360\237\230\200\n- b", 9, 0, "- \303\251\360\237\230\200\n  - b", 11, 0, "Tab behind an emoji"
    KEYED "insertTab:", "a b", 1, 0, "a\t b", 2, 0, "Tab in a paragraph is a tab"
    KEYED "insertTab:", "a\nb", 0, 3, "  a\n  b", 0, 7, "Tab on two lines moves them, it does not replace them"
    KEYED "insertTab:", "```\n- a\n- b\n```\n", 11, 0, "```\n- a\n- b\t\n```\n", 12, 0, "Tab in a code block is a tab"
    KEYED "insertBacktab:", "- a\n  - b", 9, 0, "- a\n- b", 7, 0, "Shift+Tab brings an item out"
    KEYED "insertBacktab:", "1. a\n   - b", 5, 0, "1. a\n- b", 5, 0, "Shift+Tab with the caret in the margin"
    KEYED "insertBacktab:", "- a\n  - b\n    - c", 17, 0, "- a\n  - b\n  - c", 15, 0, "Shift+Tab goes one level"
    KEYED "insertBacktab:", "- a\n\t- b", 8, 0, "- a\n- b", 7, 0, "Shift+Tab on a tab"
    KEYED "insertBacktab:", "1. a\n   2. ", 11, 0, "1. a\n2. ", 8, 0, "Shift+Tab on an empty item"
    KEYED "insertBacktab:", "a", 1, 0, "a", 1, 0, "Shift+Tab with no margin does nothing"
    KEYED "insertBacktab:", "  a\n b\nc", 0, 8, "a\nb\nc", 0, 5, "Shift+Tab on lines with less margin"
    // Return on an empty nested item
    RETURN "- a\n  - b\n  - ", 14, "- a\n  - b\n- ", 12, "Return on an empty nested item goes one level out"
    UNDO  "undo"
    BYTES x0, x1, "- a\n  - b\n  - "
    bl    text_is
    CHECK "one undo takes that back"
    RETURN "3. a\n   - ", 10, "3. a\n4. ", 8, "and goes on with the number there"
    RETURN "- [x] a\n  - ", 12, "- [x] a\n- [ ] ", 14, "or with an open to-do"
    RETURN "  - a\n  - ", 10, "  - a\n", 6, "with nothing around it the list ends"
    // what is no list
    RETURN "I was born in\n1986. ", 20, "I was born in\n1986. \n", 21, "Return behind a year in a paragraph deletes nothing"
    RETURN "The year was\n1986. A great year", 31, "The year was\n1986. A great year\n", 32, "and adds no number"
    RETURN "<!--\n- a\n-->", 8, "<!--\n- a\n\n-->", 9, "Return in an HTML comment is a plain one"
    RETURN "999999999. a", 12, "999999999. a\n", 13, "no number of ten digits"
    RETURN "- [ ]\ta", 7, "- [ ]\ta\n- [ ] ", 14, "a to-do with a tab"
    // links in links
    PASTE "https://x.io", "[foo bar](http://a.b)", 1, 3, 0, "[foo bar](http://a.b)", 0, "no link goes into the words of a link"
    PASTE "https://x.io", "[a](http://a.b/c)", 11, 3, 0, "[a](http://a.b/c)", 0, "nor into its address"
    PASTE "https://x.io", "a **b** c", 2, 5, 1, "a [**b**](https://x.io) c", 23, "bold words with their marks can be a link"
    ACT "insertLink:", "x]y", 0, 3, "[x\\]y]()", 7, 0, "Link: a bracket in the words"
    ACT "insertLink:", "https://x.io/a(b", 0, 16, "[](<https://x.io/a(b>)", 1, 0, "Link: a parenthesis in the address"
    ACT "insertLink:", "[foo](http://a.b)", 1, 3, "[foo](http://a.b)", 6, 10, "Link in a link selects its address"
    ACT "insertLink:", "[foo](http://a.b)", 6, 10, "[foo](http://a.b)", 6, 10, "and leaves it selected"
    // a pasted mark
    BYTES x0, x1, "a word b"
    bl    load
    bl    app_flush
    mov   x0, #2
    mov   x1, #4
    bl    select
    ldr   x0, [x28, #G_BOARD]
    msg   "clearContents"
    ldr   x0, [x28, #G_BOARD]
    ns    x2, "*"
    ext   x3, _NSPasteboardTypeString
    msg   "setString:forType:"
    ldr   x0, [x28, #G_TV]
    ldr   x2, [x28, #G_BOARD]
    msg   "readSelectionFromPasteboard:"
    bl    turn
    BYTES x0, x1, "a * b"
    bl    text_is
    ldr   w9, [x28, #G_OURS]
    cmp   w9, #0
    csel  w0, w0, wzr, eq
    CHECK "a pasted * replaces the words"
    // Delete Line
    ACT "deleteLine:", "a\nbb\nc", 3, 0, "a\nc", 3, 0, "Delete Line"
    ACT "deleteLine:", "a\nbb\nc", 0, 3, "c", 0, 0, "Delete Line on a selection over two"
    ACT "deleteLine:", "a\nbb", 3, 0, "a", 1, 0, "Delete Line on the last one"
    ACT "deleteLine:", "", 0, 0, "", 0, 0, "Delete Line in an empty text"
    ACT "deleteLine:", "a", 0, 0, "", 0, 0, "Delete Line on the only one"
    // what is nested moves along
    KEYED "insertTab:", "- a\n- b\n  - c\n\n    d\n- e", 7, 0, "- a\n  - b\n    - c\n\n      d\n- e", 9, 0, "Tab takes the nested items along"
    KEYED "insertBacktab:", "- a\n  - b\n    - c\n  - d", 9, 0, "- a\n- b\n  - c\n  - d", 7, 0, "Shift+Tab too, but not the next one"
    KEYED "insertTab:", "> - a\n> - b\n>   - c\n- d", 11, 0, "> - a\n>   - b\n>     - c\n- d", 13, 0, "in a quote, up to its end"
    // Move Line, Duplicate Line
    ACT "moveLineUp:", "a\nbb\nc", 3, 0, "bb\na\nc", 1, 0, "Move Line Up"
    UNDO  "undo"
    BYTES x0, x1, "a\nbb\nc"
    bl    text_is
    CHECK "one undo takes it back"
    ACT "moveLineDown:", "a\nbb\nc", 3, 1, "a\nc\nbb", 5, 1, "Move Line Down"
    ACT "moveLineUp:", "\360\237\230\200\303\251\nb\nc", 4, 3, "b\nc\n\360\237\230\200\303\251", 0, 3, "two lines go over an emoji"
    ACT "moveLineDown:", "a\nb", 0, 2, "b\na", 2, 1, "a selection up to the next line, moved to the end"
    ACT "moveLineUp:", "a\nb", 0, 0, "a\nb", 0, 0, "the first line stays"
    ACT "moveLineDown:", "a\nb", 2, 0, "a\nb", 2, 0, "the last line stays"
    ACT "duplicateLine:", "a\n\303\251b\nc", 3, 1, "a\n\303\251b\n\303\251b\nc", 6, 1, "Duplicate Line"
    ACT "duplicateLine:", "", 0, 0, "\n", 1, 0, "Duplicate Line in an empty text"
    // Code Block
    ACT "insertImage:", "a word b", 2, 4, "a ![word]() b", 10, 0, "Image: the caret waits for the address"
    ACT "insertImage:", "a  b", 2, 0, "a ![]() b", 4, 0, "Image with nothing selected"
    ACT "insertImage:", "https://x.io/a.png", 0, 18, "![](https://x.io/a.png)", 2, 0, "Image on an address"
    ACT "insertRule:", "a\nb", 1, 0, "a\n\n---\nb", 7, 0, "Horizontal Line below a line"
    ACT "insertRule:", "a", 1, 0, "a\n\n---\n", 7, 0, "Horizontal Line at the end"
    ACT "insertRule:", "a\n", 2, 0, "a\n\n---\n", 7, 0, "Horizontal Line on an empty line below text"
    ACT "insertRule:", "a\n\n  \nb", 3, 0, "a\n\n---\nb", 7, 0, "Horizontal Line takes the place of an empty line"
    ACT "insertRule:", "", 0, 0, "---\n", 4, 0, "Horizontal Line in an empty text"
    ACT "joinLines:", "a  \n   b\nc", 0, 0, "a b\nc", 1, 0, "Join Lines"
    ACT "joinLines:", "a\nb\n\nc\nd", 0, 6, "a b c\nd", 3, 0, "Join Lines on more lines"
    ACT "joinLines:", "> a\n> b", 2, 0, "> a b", 3, 0, "Join Lines in a quote"
    ACT "joinLines:", "\303\251\n\360\237\230\200", 0, 0, "\303\251 \360\237\230\200", 1, 0, "Join Lines with wide characters"
    ACT "joinLines:", "a\n", 0, 0, "a", 1, 0, "Join Lines with an empty line"
    ACT "joinLines:", "a", 0, 0, "a", 0, 0, "Join Lines on the last line does nothing"
    bl    links
    ACT "codeBlock:", "a\nb\nc", 2, 0, "a\n```\nb\n```\nc", 5, 0, "Code Block"
    ACT "codeBlock:", "a\n\nc", 2, 0, "a\n```\n\n```\nc", 6, 0, "Code Block on an empty line"
    ACT "codeBlock:", "  x ````\n  y", 0, 13, "  `````\n  x ````\n  y\n  `````", 7, 0, "Code Block with backticks and a margin"
    ACT "codeBlock:", "    x\n    y", 0, 11, "```\n    x\n    y\n```", 3, 0, "Code Block on a wide margin: fences at the edge"
    ACT "codeBlock:", "\tx", 1, 0, "```\n\tx\n```", 3, 0, "Code Block on a tab"
    ACT "codeBlock:", "- a\n\n  x", 7, 0, "- a\n\n  ```\n  x\n  ```", 10, 0, "Code Block in a list item"
    ACT "codeBlock:", "- a\n\n      x", 11, 0, "- a\n\n  ```\n      x\n  ```", 10, 0, "Code Block on a wide margin in a list item"
    bl    remembers
    CHECK "the caret and the first line come back with the file"
    bl    forgets
    CHECK "Clear Menu forgets them"
    // Go to Line
    BYTES x0, x1, "\303\251\360\237\230\200\nb\n\nd"
    bl    load
    LINE  1, 0, "line 1"
    LINE  2, 4, "line 2, behind an emoji"
    LINE  4, 7, "line 4"
    LINE  99, 7, "a number past the end goes to the last line"
    // headings
    BYTES x0, x1, "a\n\n# B\n\nc\n\n# D\n"
    bl    load
    bl    app_flush
    mov   x0, #0
    mov   x1, #0
    bl    select
    mov   w20, #1
    .irp  way, next, next, next, previous, previous
    ldr   x0, [x28, #G_CTL]
    msg   "\way\()Heading:"
    ldr   x0, [x28, #G_TV]
    msg   "selectedRange"
    add   w20, w0, w20, lsl #4
    .endr
    movz  w9, #0xbb33                    // 3, 11, 11 (the last), 3, 3 (the first)
    movk  w9, #0x13, lsl #16
    cmp   w20, w9
    cset  w0, eq
    mov   w21, w0
    cbnz  w0, 1f
    str   x20, [sp, #-16]!
    cstr  x0, "     places %llx\n"
    bl    _printf
    add   sp, sp, #16
1:  mov   x0, #8
    mov   x1, #0
    bl    select
    ldr   x0, [x28, #G_CTL]
    msg   "previousHeading:"
    mov   x0, #3
    mov   x1, #0
    bl    at
    and   w0, w0, w21
    CHECK "next and previous heading"
    // window
    ldr   x0, [x28, #G_CTL]
    msg   "keepOnTop:"
    ldr   x0, [x28, #G_WIN]
    msg   "level"
    mov   x20, x0
    ldr   x0, [x28, #G_CTL]
    msg   "keepOnTop:"
    ldr   x0, [x28, #G_WIN]
    msg   "level"
    cmp   x20, #3
    ccmp  x0, #0, #0, eq
    cset  w0, eq
    CHECK "Keep on Top, on and off"
    ldr   x0, [x28, #G_APP]
    msg   "windowsMenu"
    mov   x20, x0
    ldr   x0, [x28, #G_APP]
    msg   "servicesMenu"
    cmp   x20, #0
    ccmp  x0, #0, #4, ne
    cset  w0, ne
    CHECK "Window and Services menus are known to macOS"
    BYTES x0, x1, "one two"
    bl    load
    mov   x0, #0
    mov   x1, #3
    bl    select
    ldr   x0, [x28, #G_TV]
    mov   x2, #0
    msg   "uppercaseWord:"
    bl    turn
    BYTES x0, x1, "ONE two"
    bl    text_is
    CHECK "Make Upper Case"
    RETN

FN comforts, 64
    cls   x0, NSPasteboard
    msg   "pasteboardWithUniqueName"
    bl    _objc_retain
    str   x0, [x28, #G_BOARD]
    // Return
    RETURN "- one", 5, "- one\n- ", 8, "Return: the next bullet"
    RETURN "  * one two", 7, "  * one\n  *  two", 12, "Return: a nested bullet, in the middle of its text"
    RETURN "9. nine", 7, "9. nine\n10. ", 12, "Return: the next number"
    RETURN "1) a", 4, "1) a\n2) ", 8, "Return: numbers with a parenthesis"
    RETURN "- [x] done", 10, "- [x] done\n- [ ] ", 17, "Return: the next to-do is open"
    RETURN "> said", 6, "> said\n> ", 9, "Return: a quote goes on"
    RETURN "> - a", 5, "> - a\n> - ", 10, "Return: a list in a quote"
    RETURN "- a\n- ", 6, "- a\n", 4, "Return on an empty item ends the list"
    RETURN "- [ ] ", 6, "", 0, "Return on an empty to-do ends the list"
    RETURN "> a\n> ", 6, "> a\n", 4, "Return on an empty quote line ends the quote"
    RETURN "> - a\n> - ", 10, "> - a\n> ", 8, "Return on an empty item in a quote keeps the quote"
    RETURN "- one", 0, "\n- one", 1, "Return in front of an item is a plain one"
    RETURN "- - -", 5, "- - -\n", 6, "Return behind a rule is a plain one"
    RETURN "a - b", 5, "a - b\n", 6, "Return in plain text is a plain one"
    RETURN "```\n- a\n```\n", 7, "```\n- a\n\n```\n", 8, "Return in a code block is a plain one"
    RETURN "- \303\251\360\237\230\200", 5, "- \303\251\360\237\230\200\n- ", 8, "Return behind an emoji"
    RETURN "1234567890. a", 13, "1234567890. a\n", 14, "Return behind a number of ten digits is a plain one"
    RETURN "- one", 5, "- one\n- ", 8, "one more list for undo"
    UNDO  "undo"
    BYTES x0, x1, "- one"
    bl    text_is
    CHECK "one undo takes the new item away"
    // marks round the selection
    TYPED "*", "a word b", 2, 4, "a *word* b", 3, 4, "* goes round the selected word"
    UNDO  "undo"
    BYTES x0, x1, "a word b"
    bl    text_is
    CHECK "one undo takes the marks away"
    UNDO  "redo"
    BYTES x0, x1, "a *word* b"
    bl    text_is
    CHECK "redo puts them back once"
    TYPED "**", "a word b", 2, 4, "a **word** b", 4, 4, "* twice makes it bold"
    TYPED "(", "a word b", 2, 4, "a (word) b", 3, 4, "( closes itself"
    TYPED "x", "a word b", 2, 4, "a x b", 3, 0, "a letter replaces the selection"
    TYPED "*", "a\nb", 0, 3, "*", 1, 0, "* over two lines replaces them"
    TYPED "*", "`a word b`", 3, 4, "`a * b`", 4, 0, "* in code is a character"
    TYPED "*", "a word b", 2, 0, "a *word b", 3, 0, "* with no selection is a character"
    // links
    ACT "insertLink:", "a word b", 2, 4, "a [word]() b", 9, 0, "Link: the caret waits for the address"
    ACT "insertLink:", "a  b", 2, 0, "a []() b", 3, 0, "Link with nothing selected: the caret waits for the words"
    ACT "insertLink:", "https://x.io", 0, 12, "[](https://x.io)", 1, 0, "Link on an address"
    PASTE " https://x.io/a \n", "a word b", 2, 4, 1, "a [word](https://x.io/a) b", 24, "a pasted address makes a link"
    PASTE "https://x.io/a_(b)", "a word b", 2, 4, 1, "a [word](<https://x.io/a_(b)>) b", 30, "an address with parentheses"
    PASTE "plain words", "a word b", 2, 4, 0, "a word b", 0, "other text is a plain paste"
    PASTE "https://x.io and more", "a word b", 2, 4, 0, "a word b", 0, "an address in a sentence is a plain paste"
    PASTE "https://", "a word b", 2, 4, 0, "a word b", 0, "a scheme alone is a plain paste"
    PASTE "https://x.io", "https://y.io", 0, 12, 0, "https://y.io", 0, "address over address is a plain paste"
    PASTE "https://x.io", "`a word b`", 3, 4, 0, "`a word b`", 0, "in code it is a plain paste"
    // to-dos
    ACT "toggleTask:", "- [ ] a", 7, 0, "- [x] a", 7, 0, "a to-do is done"
    ACT "toggleTask:", "- [X] a", 3, 0, "- [ ] a", 3, 0, "and open again"
    ACT "toggleTask:", "- [x] a\n- b\n- [ ] c\n- [ ] d", 0, 20, "- [x] a\n- b\n- [x] c\n- [ ] d", 0, 20, "mixed ones all get done, the line behind the selection stays"
    ACT "toggleTask:", "a", 0, 0, "a", 0, 0, "no to-do, no change"
    // size
    BYTES x0, x1, "# T\n\nbody\n"
    bl    load
    bl    app_flush
    mov   x2, #6
    bl    fontat
    msg   "pointSize"
    fcvtzs x20, d0
    ldr   x0, [x28, #G_CTL]
    msg   "textBigger:"
    bl    app_flush
    mov   x2, #6
    bl    fontat
    msg   "pointSize"
    fcvtzs x21, d0
    mov   x2, #2
    bl    fontat
    msg   "pointSize"
    fcvtzs x22, d0
    cmp   x20, #15
    ccmp  x21, #16, #0, eq
    ccmp  x22, #26, #0, eq
    cset  w0, eq
    CHECK "Bigger Text: body 15 to 16, heading with it"
    mov   w23, #40
1:  ldr   x0, [x28, #G_CTL]
    msg   "textBigger:"
    subs  w23, w23, #1
    b.ne  1b
    ldr   w20, [x28, #G_PT]
    mov   w23, #40
2:  ldr   x0, [x28, #G_CTL]
    msg   "textSmaller:"
    subs  w23, w23, #1
    b.ne  2b
    ldr   w21, [x28, #G_PT]
    ldr   x0, [x28, #G_CTL]
    msg   "textActual:"
    ldr   w9, [x28, #G_PT]
    cmp   w20, #31
    ccmp  w21, #10, #0, hi
    ccmp  w9, #15, #0, eq
    cset  w0, eq
    CHECK "the size stops at 32 and 10 and comes back to 15"
    // words
    mov   w20, #1
    WORDS "", 0
    WORDS "one", 1
    WORDS "# One, two - three\n\n---\n* four-five 6", 5
    WORDS "caf\303\251 \303\251t\303\251 \342\200\224 \320\264\320\260", 3
    WORDS "\344\275\240\345\245\275 ok \360\237\230\200", 3
    WORDS "don\342\200\231t", 1
    mov   w0, w20
    CHECK "words are counted"
    BYTES x0, x1, "one two\nthree"
    bl    load
    cstr  x0, "3 words, 2 lines"
    bl    tipped
    mov   w20, w0
    mov   x0, #4
    mov   x1, #3
    bl    select
    cstr  x0, "1 word in 1 line selected, 3 words in the document"
    bl    tipped
    and   w0, w0, w20
    CHECK "the hover text counts document and selection"
    bl    readtime
    CHECK "and tells the reading time of a long one"
    // find with the selection, Escape
    BYTES x0, x1, "one two one"
    bl    load
    ldr   x0, [x28, #G_WIN]
    ldr   x2, [x28, #G_TV]
    msg   "makeFirstResponder:"
    mov   x0, #0
    mov   x1, #3
    bl    select
    ns    x0, "f"
    bl    command
    ldr   x20, [x28, #G_NMAT]
    ldr   x0, [x28, #G_TV]
    selr  x2, "cancelOperation:"
    msg   "doCommandBySelector:"
    ldr   w9, [x28, #G_FINDON]
    cmp   x20, #2
    ccmp  w9, #0, #0, eq
    cset  w0, eq
    CHECK "Cmd+F looks for the selected word, Escape in the text closes the bar"
    // the file changes
    bl    changes
    bl    lines
    // new document
    BYTES x0, x1, "{\"a\": 1}"
    bl    load
    mov   w9, #1                         // Cancel
    str   w9, [x28, #G_ANSWER]
    cstr  x0, "zz"
    bl    insert
    bl    turn
    ldr   x0, [x28, #G_CTL]
    msg   "newDocument:"
    ldr   x9, [x28, #G_PATH]
    cmp   x9, #0
    cset  w20, ne
    mov   w9, #2                         // Don't Save
    str   w9, [x28, #G_ANSWER]
    ldr   x0, [x28, #G_CTL]
    msg   "newDocument:"
    BYTES x0, x1, ""
    bl    text_is
    and   w20, w20, w0
    ldr   x9, [x28, #G_PATH]
    ldr   w10, [x28, #G_EDITED]
    orr   x9, x9, x10
    cmp   x9, #0
    csel  w20, w20, wzr, eq
    ldr   x0, [x28, #G_WIN]
    msg   "title"
    ns    x2, "Untitled"
    msg   "isEqualToString:"
    and   w0, w0, w20
    CHECK "New asks first, then gives an empty document with no file"
    NAME "# Plan: *A/B* [test](http://x)\n\nz", "Plan- A-B test.md", "Save As suggests the first heading"
    NAME "no heading", "Untitled.md", "Save As without a heading"
    NAME "# ...\n", "Untitled.md", "a heading of dots is no name"
    NAME "# aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa\303\251b\n", "aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa.md", "a long name is cut between characters"
    // menus
    selr  x0, "revealFile:"
    bl    enabled
    mov   w20, w0
    selr  x0, "revertToSaved:"
    bl    enabled
    orr   w20, w20, w0
    BYTES x0, x1, "a"
    bl    load
    selr  x0, "revealFile:"
    bl    enabled
    eor   w0, w0, w20
    CHECK "Reveal and Revert need a file"
    ldr   x0, [x28, #G_CTL]
    msg   "copyPath:"
    ldr   x0, [x28, #G_BOARD]
    ext   x2, _NSPasteboardTypeString
    msg   "stringForType:"
    ns    x2, "/a.md"
    msg   "hasSuffix:"
    and   w0, w0, #1
    CHECK "Copy File Path"
    cls   x0, NSMenu                     // fills a menu as AppKit does when it opens
    bl    _objc_opt_new
    mov   x20, x0
    mov   x2, x0
    ldr   x0, [x28, #G_CTL]
    msg   "menuNeedsUpdate:"
    mov   x0, x20
    msg   "numberOfItems"
    cmp   x0, #1
    cset  w0, hs
    CHECK "Open Recent has at least Clear Menu"
    str   wzr, [x28, #G_ANSWER]
    RETN

// changes(): another program writes the file of the window
FN changes, 32
    mov   x0, #60000                     // 3000 lines "line of a long text\n"
    bl    _malloc
    mov   x24, x0
    mov   x9, #0
    BYTES x10, x11, "line of a long text\n"
1:  ldr   q0, [x10]
    ldr   w12, [x10, #16]
    add   x13, x24, x9
    str   q0, [x13]
    str   w12, [x13, #16]
    add   x9, x9, #20
    mov   x12, #60000
    cmp   x9, x12
    b.lo  1b
    mov   x0, x24
    mov   x1, #60000
    bl    load
    bl    app_flush
    mov   x0, #1000
    mov   x1, #3
    bl    select
    ldr   x0, [x28, #G_TV]
    fmov  d0, xzr
    dbl   d1, 9000.0
    msg   "scrollPoint:"
    bl    turn
    mov   x0, sp
    bl    q_keep
    mov   w20, #1
    mov   w25, #5                        // up five steps and down again
2:  ldr   x0, [x28, #G_CTL]
    msg   "textBigger:"
    bl    turn
    mov   x0, sp
    bl    samelines
    and   w20, w20, w0
    subs  w25, w25, #1
    b.ne  2b
    ldr   x0, [x28, #G_CTL]
    msg   "textActual:"
    bl    turn
    mov   x0, sp
    bl    samelines
    and   w0, w0, w20
    CHECK "another text size keeps the line on top"
    mov   w9, #'L'
    strb  w9, [x24]
    LA    x26, T_
    ldr   x0, [x26, #T_A]
    mov   x1, x24
    mov   x2, #50000
    mov   w3, #0644
    bl    put
    bl    q_reload
    mov   w20, w0
    mov   x0, x24
    mov   x1, #50000
    bl    text_is
    and   w20, w20, w0
    mov   x0, #1000
    mov   x1, #3
    bl    at
    and   w20, w20, w0
    ldr   w9, [x28, #G_EDITED]
    cmp   w9, #0
    csel  w20, w20, wzr, eq
    mov   x0, sp
    bl    samelines
    and   w0, w0, w20
    CHECK "a file changed by others shows its new text, at the same place"
    bl    q_reload
    cmp   w0, #0
    cset  w20, eq
    mov   x0, #3
    mov   x1, #0
    bl    select
    cstr  x0, "mine"
    bl    type
    LA    x26, T_
    ldr   x0, [x26, #T_A]
    BYTES x1, x2, "theirs"
    mov   w3, #0644
    bl    put
    bl    q_reload
    cmp   w0, #0
    csel  w20, w20, wzr, eq
    ldr   x9, [x28, #G_LEN]
    mov   x10, #50004
    cmp   x9, x10
    csel  w0, w20, wzr, eq
    CHECK "unsaved edits are never replaced"
    str   wzr, [x28, #G_ANSWER]          // Revert
    ldr   x0, [x28, #G_CTL]
    msg   "revertToSaved:"
    BYTES x0, x1, "theirs"
    bl    text_is
    ldr   w9, [x28, #G_EDITED]
    cmp   w9, #0
    csel  w20, w0, wzr, eq
    cstr  x0, "x"
    bl    insert
    bl    turn
    mov   w9, #1                         // Cancel
    str   w9, [x28, #G_ANSWER]
    ldr   x0, [x28, #G_CTL]
    msg   "revertToSaved:"
    ldr   w9, [x28, #G_EDITED]
    and   w0, w20, w9
    CHECK "Revert to Saved asks, then reads the file"
    UNDO  "undo"
    LA    x26, T_
    ldr   x0, [x26, #T_A]
    BYTES x1, x2, ""
    mov   w3, #0644
    bl    put
    bl    q_reload
    mov   w20, w0
    BYTES x0, x1, "theirs"
    bl    text_is
    cmp   w20, #0
    csel  w0, w0, wzr, eq
    CHECK "a file that is empty all at once does not empty the window"
    LA    x26, T_
    ldr   x0, [x26, #T_A]
    BYTES x1, x2, "\377bad"
    mov   w3, #0644
    bl    put
    bl    q_reload
    mov   w20, w0
    LA    x26, T_
    ldr   x0, [x26, #T_A]
    bl    _unlink
    bl    q_reload
    orr   w20, w20, w0
    BYTES x0, x1, "theirs"
    bl    text_is
    cmp   w20, #0
    csel  w0, w0, wzr, eq
    CHECK "a broken or missing file leaves the text alone"
    mov   x0, x24
    bl    _free
    RETN

// units(x0 UTF-16 units, x1 count): one insertion of exactly these
FN units
    mov   x2, x0
    mov   x3, x1
    cls   x0, NSString
    msg   "stringWithCharacters:length:"
    mov   x2, x0
    mov   x3, #-1
    lsr   x3, x3, #1
    mov   x4, #0
    ldr   x0, [x28, #G_TV]
    msg   "insertText:replacementRange:"
    bl    turn
    RETN

// load(x0 bytes, x1 len): put them into a.md and open it
FN load
    mov   x2, x1
    mov   x1, x0
    LA    x26, T_
    ldr   x0, [x26, #T_A]
    mov   w3, #0644
    bl    put
    ldr   x0, [x26, #T_A]
    bl    app_load
    str   wzr, [x28, #G_ASKED]
    str   wzr, [x28, #G_ANSWER]
    RETN

    .section __TEXT,__const
    .p2align 1
halves: .short 0xd83d, 0xd83d, 0xde00, 0xde00  // half, pair, half
    .text

// hard_text(): characters that Foundation's converters drop
FN hard_text
    LA    x26, T_
    BYTES x0, x1, "first line\nsecond line\nthird line\n"
    bl    load
    mov   x0, #11
    mov   x1, #0
    bl    select
    LA    x0, halves
    mov   x1, #1
    bl    units
    bl    app_save
    mov   w20, w0
    ldr   x0, [x26, #T_A]
    BYTES x1, x2, "first line\n\357\277\275second line\nthird line\n"
    bl    same
    and   w0, w0, w20
    CHECK "half a surrogate pair is saved as U+FFFD, the rest of the text stays"

    BYTES x0, x1, "ab"
    bl    load
    mov   x0, #1
    mov   x1, #0
    bl    select
    LA    x0, halves
    mov   x1, #4
    bl    units
    bl    app_save
    mov   w20, w0
    ldr   x0, [x26, #T_A]
    BYTES x1, x2, "a\357\277\275\360\237\230\200\357\277\275b"
    bl    same
    and   w20, w20, w0
    mov   x19, #40                       // far into a long text: 40 times 200 units with a half behind each
1:  sub   sp, sp, #400
    mov   x9, #0
    mov   w10, #0xe9
2:  strh  w10, [sp, x9, lsl #1]
    add   x9, x9, #1
    cmp   x9, #199
    b.ne  2b
    mov   w10, #0xdead
    strh  w10, [sp, x9, lsl #1]
    mov   x0, sp
    mov   x1, #200
    bl    units
    add   sp, sp, #400
    subs  x19, x19, #1
    b.ne  1b
    bl    app_sync
    ldr   x9, [x28, #G_LEN]
    mov   x10, #40 * (199 * 2 + 3) + 12
    cmp   x9, x10
    csel  w20, w20, wzr, eq
    ldr   x0, [x28, #G_TEXT]
    ldr   x1, [x28, #G_LEN]
    bl    app_b2u
    ldr   x9, [x28, #G_U16]
    cmp   x0, x9
    csel  w0, w20, wzr, eq
    CHECK "halves next to a pair and in a long text: nothing lost, offsets agree"

    BYTES x0, x1, "\357\273\277# t\r\nbody\r\n"
    bl    load
    ldr   w9, [x28, #G_EDITED]
    ldr   x10, [x28, #G_U16]
    cmp   w9, #0
    ccmp  x10, #10, #0, eq
    cset  w20, eq
    BYTES x0, x1, "\357\273\277# t\nbody\n"
    bl    text_is
    and   w0, w0, w20
    CHECK "a BOM is loaded as text and does not count as an edit"
    mov   x0, #10
    mov   x1, #0
    bl    select
    cstr  x0, "e"
    bl    type
    bl    app_save
    mov   w20, w0
    ldr   x0, [x26, #T_A]
    BYTES x1, x2, "\357\273\277# t\r\nbody\r\ne"
    bl    same
    and   w20, w20, w0
    BYTES x0, x1, "\357\273\277\357\273\277a\357\273\277b\n"
    bl    load
    mov   x0, #6
    mov   x1, #0
    bl    select
    cstr  x0, "e"
    bl    type
    bl    app_save
    ldr   x0, [x26, #T_A]
    BYTES x1, x2, "\357\273\277\357\273\277a\357\273\277b\ne"
    bl    same
    and   w0, w0, w20
    CHECK "a BOM at the start, twice, or inside is saved again"
    RETN

// hard_files(): texts that are too big, writers that hide, mixed line endings
FN hard_files, 160
    LA    x26, T_
    BYTES x0, x1, "disk"
    bl    load
    ldr   x20, [x28, #G_TEXT + A_LIMIT]
    ldr   x9, [x28, #G_TEXT]
    add   x9, x9, #TEXT_SLACK + 6
    str   x9, [x28, #G_TEXT + A_LIMIT]
    cstr  x0, "more"
    bl    type
    bl    app_save
    mov   w21, w0
    str   x20, [x28, #G_TEXT + A_LIMIT]
    ldr   x0, [x26, #T_A]
    BYTES x1, x2, "disk"
    bl    same
    ldr   w9, [x28, #G_EDITED]
    cmp   w21, #0
    ccmp  w9, #1, #0, eq
    ldr   w9, [x28, #G_ASKED]
    ccmp  w9, #1, #0, eq
    csel  w20, w0, wzr, eq
    cstr  x0, "!"
    bl    type
    bl    app_save
    mov   w21, w0
    ldr   x0, [x26, #T_A]
    BYTES x1, x2, "more!disk"
    bl    same
    and   w0, w0, w21
    and   w0, w0, w20
    CHECK "text that does not fit the UTF-8 copy is not saved in part"

    ldr   x20, [x28, #G_MAX]
    mov   x9, #8
    str   x9, [x28, #G_MAX]
    BYTES x0, x1, "# One\n\n# Two\n"
    bl    load
    ldr   x21, [x28, #G_NTOC]
    mov   w0, #F_BOLD
    bl    app_format
    cstr  x0, "x"
    bl    type
    bl    app_save
    mov   w22, w0
    ldr   x0, [x28, #G_SLEFT]
    msg   "stringValue"
    ns    x2, "No highlighting, outline or format over 256 MiB"
    msg   "containsString:"
    and   w22, w22, w0
    str   x20, [x28, #G_MAX]
    ldr   x0, [x26, #T_A]
    BYTES x1, x2, "x# One\n\n# Two\n"
    bl    same
    cmp   x21, #0
    csel  w0, w0, wzr, eq
    and   w0, w0, w22
    CHECK "a text beyond the engine's limit is edited and saved without the engine, the status line says why"

    BYTES x0, x1, "mine\n"
    bl    load
    cstr  x0, "Z"
    bl    type
    ldr   x0, [x26, #T_A]
    mov   x1, sp
    bl    _stat
    ldr   x0, [x26, #T_A]
    mov   w1, #1                         // O_WRONLY
    bl    _open
    mov   w21, w0
    BYTES x1, x2, "THEM\n"
    bl    _write
    mov   w0, w21
    add   x1, sp, #32                    // atime and mtime as they were
    bl    _futimens
    mov   w0, w21
    bl    _close
    bl    app_save
    mov   w21, w0
    ldr   x0, [x26, #T_A]
    BYTES x1, x2, "THEM\n"
    bl    same
    ldr   w9, [x28, #G_ASKED]
    cmp   w21, #0
    ccmp  w9, #1, #0, eq
    csel  w0, w0, wzr, eq
    CHECK "a rewrite with the same size and time is noticed"

    BYTES x0, x1, "a\r\nb\r\nc\nd"
    bl    load
    ldr   w20, [x28, #G_EDITED]
    cstr  x0, "x"
    bl    type
    mov   w9, #1
    str   w9, [x28, #G_ANSWER]           // Cancel
    bl    app_save
    orr   w20, w20, w0
    ldr   x0, [x26, #T_A]
    BYTES x1, x2, "a\r\nb\r\nc\nd"
    bl    same
    mov   w21, w0
    str   wzr, [x28, #G_ANSWER]          // Save
    bl    app_save
    and   w21, w21, w0
    cstr  x0, "y"
    bl    type
    bl    app_save
    and   w21, w21, w0
    ldr   x0, [x26, #T_A]
    BYTES x1, x2, "xya\r\nb\r\nc\r\nd"
    bl    same
    and   w21, w21, w0
    ldr   w9, [x28, #G_ASKED]
    cmp   w9, #2                         // the cancelled one and the accepted one, not the third save
    ccmp  w20, #0, #0, eq
    csel  w0, w21, wzr, eq
    CHECK "mixed line endings: told before the save changes them, then not again"
    RETN

// ================================================================ file kinds and the reader view

// open_as(x0 name, x1 bytes, x2 len) -> w0 from app_load: a fresh file of that name, opened. Its path stays in T_K.
FN open_as
    mov   x19, x1
    mov   x20, x2
    bl    path
    LA    x9, T_
    str   x0, [x9, #T_K]
    mov   x21, x0
    mov   x1, x19
    mov   x2, x20
    mov   w3, #0644
    bl    put
    str   wzr, [x28, #G_ASKED]
    str   wzr, [x28, #G_ANSWER]
    mov   x0, x21
    bl    app_load
    RETN
.macro OPEN name, text
    BYTES x1, x2, "\text"
    cstr  x0, "\name"
    bl    open_as
.endm

// kind_is(w0 FT_*) -> w0 1 if the open document is that
kind_is:
    LA    x8, _app_G
    ldr   w9, [x8, #G_KIND]
    cmp   w9, w0
    cset  w0, eq
    ret
.macro KIND k                            // w20 &= the kind is k
    mov   w0, #\k
    bl    kind_is
    and   w20, w20, w0
.endm

// boxed(x0 unit) Cmd+click there with 1 unit selected at 9; -> w0 1 if that stays
FN boxed
    mov   x19, x0
    mov   x0, #9
    mov   x1, #1
    bl    select
    mov   x0, x19
    bl    clicked
    bl    turn
    mov   x0, #9
    mov   x1, #1
    bl    at
    RETN
.macro BOX unit, want, name
    mov   x0, #\unit
    bl    boxed
    mov   w20, w0
    BYTES x0, x1, "\want"
    bl    text_is
    and   w0, w0, w20
    CHECK "\name"
.endm
.macro PRESS sel, at, len, want, now, name // a key command in the source of the open file, whatever its kind
    bl    app_unread
    mov   x0, #\at
    mov   x1, #\len
    bl    select
    ldr   x0, [x28, #G_TV]
    selr  x2, "\sel"
    msg   "doCommandBySelector:"
    bl    turn
    BYTES x0, x1, "\want"
    bl    text_is
    mov   w20, w0
    mov   x0, #\now
    mov   x1, #0
    bl    at
    and   w0, w0, w20
    CHECK "\name"
.endm
// spelled(x0 unit) -> w0 what the delegate makes of a red line there
FN spelled
    mov   x4, x0
    mov   x5, #1
    ldr   x0, [x28, #G_CTL]
    ldr   x2, [x28, #G_TV]
    mov   x3, #1
    msg   "textView:shouldSetSpellingState:range:"
    RETN
.macro RED unit, want                    // w20 &= that
    mov   x0, #\unit
    bl    spelled
    cmp   x0, #\want
    csel  w20, w20, wzr, eq
.endm
.macro WRAP kind, from, at, want, now, len, name // a format command with the caret at that unit
    BYTES x0, x1, "\from"
    bl    load
    bl    app_flush
    mov   x0, #\at
    mov   x1, #0
    bl    select
    mov   w0, #\kind
    bl    app_format
    bl    turn
    BYTES x0, x1, "\want"
    bl    text_is
    mov   w20, w0
    mov   x0, #\now
    mov   x1, #\len
    bl    at
    and   w0, w0, w20
    CHECK "\name"
.endm
FN round6
    KEYED "deleteBackward:", "- a\n- b", 6, 0, "- a\nb", 4, 0, "Backspace behind a marker takes it away"
    UNDO  "undo"
    BYTES x0, x1, "- a\n- b"
    bl    text_is
    CHECK "undo brings it back"
    KEYED "deleteBackward:", "> 1. a\n>    1. [x] b", 19, 0, "> 1. a\n>    b", 12, 0, "with number and box, margin and quote stay"
    KEYED "deleteBackward:", "- a\n- ", 6, 0, "- a\n", 4, 0, "of an empty item"
    KEYED "deleteBackward:", "- a", 3, 0, "- ", 2, 0, "elsewhere it takes a character"
    KEYED "deleteBackward:", "- a b", 4, 0, "- ab", 3, 0, "also a blank"
    KEYED "deleteBackward:", "```\n- a\n```", 6, 0, "```\n-a\n```", 5, 0, "and in code"
    KEYED "deleteBackward:", "x\n1986. a", 8, 0, "x\n1986.a", 7, 0, "a year is no marker"
    KEYED "deleteBackward:", "- a", 2, 1, "- ", 2, 0, "a selection is deleted alone"

    WRAP  F_BOLD, "one word two", 6, "one **word** two", 6, 4, "Bold with the caret in a word"
    mov   w0, #F_BOLD
    bl    app_format
    BYTES x0, x1, "one word two"
    bl    text_is
    CHECK "and off again"
    WRAP  F_BOLD, "one **word** two", 8, "one word two", 4, 4, "Bold off with the caret in the word"
    WRAP  F_ITALIC, "\303\251t\303\251 b", 1, "*\303\251t\303\251* b", 1, 3, "Italic on an accented word"
    WRAP  F_CODE, "one word", 6, "one `word`", 5, 4, "Inline Code"
    WRAP  F_STRIKE, "one word", 6, "one ~~word~~", 6, 4, "Strikethrough"
    WRAP  F_BOLD, "# one word", 8, "# one **word**", 8, 4, "in a heading"
    WRAP  F_ITALIC, "a **_one_** x", 6, "a **one** x", 4, 3, "Italic off inside bold"
    WRAP  F_BOLD, "a _one two_ x", 4, "a _**one** two_ x", 5, 3, "Bold in an italic part"
    WRAP  F_ITALIC, "a __one two__ x", 9, "a __one *two*__ x", 9, 3, "Italic in a bold part"
    WRAP  F_BOLD, "a snake_case x", 4, "a **snake_case** x", 4, 10, "a name with _"
    WRAP  F_BOLD, "one two", 3, "one**** two", 5, 0, "behind a word: marks to type in"

    BYTES x0, x1, "ab `cd` [ef](gh.ij) <b>k</b>\n\n```\nlm\n```\n\n| no |\n|--|\n"
    bl    load
    bl    app_flush
    mov   w20, #1
    RED   0, 1
    RED   4, 0
    RED   9, 1
    RED   13, 0
    RED   21, 0
    RED   23, 1
    RED   34, 0
    RED   44, 1
    mov   w0, w20
    CHECK "spelling: words, link words and tables, not code, address and HTML"

    ldr   x0, [x28, #G_APP]
    msg   "helpMenu"
    mov   x19, x0
    msg   "title"
    ns    x2, "Help"
    msg   "isEqualToString:"
    and   w0, w0, #1
    CHECK "a Help menu"

    LA    x9, T_
    ldr   x0, [x9, #T_A]
    mov   w1, #0444
    bl    _chmod
    LA    x9, T_
    ldr   x0, [x9, #T_A]
    bl    app_load
    ldr   x0, [x28, #G_SLEFT]
    ns    x1, "Read-only file"
    bl    says
    mov   w20, w0
    cstr  x0, "copy.md"
    bl    path
    bl    app_save_to
    ldr   x0, [x28, #G_SLEFT]
    ns    x1, "Read-only"
    bl    says
    cmp   w0, #0
    csel  w20, w20, wzr, eq
    LA    x9, T_
    ldr   x0, [x9, #T_A]
    bl    app_load
    LA    x9, T_
    ldr   x0, [x9, #T_A]
    mov   w1, #0644
    bl    _chmod
    ldr   x0, [x28, #G_CTL]
    mov   x2, #0
    msg   "applicationDidBecomeActive:"
    ldr   x0, [x28, #G_SLEFT]
    ns    x1, "Read-only"
    bl    says
    cmp   w0, #0
    csel  w0, w20, wzr, eq
    CHECK "the status line tells of a read-only file, until Save As or new rights"

    mov   x0, #40000                     // a match far down stands in the middle part of the window
    bl    _malloc
    mov   x19, x0
    mov   x9, #0
    mov   w10, #0x0a61
1:  strh  w10, [x19, x9]
    add   x9, x9, #2
    mov   x11, #40000
    cmp   x9, x11
    b.lo  1b
    mov   w10, #'q'
    mov   x9, #20000
    strb  w10, [x19, x9]
    mov   x0, x19
    mov   x1, #40000
    bl    load
    bl    app_flush
    mov   x0, x19
    bl    _free
    ns    x0, "q"
    bl    app_find_text
    bl    middle
    CHECK "a match that was off the screen comes to the middle"
    RETN

FN middle                                // -> w0 1 if the selection is in the middle half of what is seen
    ldr   x0, [x28, #G_TV]
    msg   "selectedRange"
    mov   x2, x0
    mov   x3, #1
    mov   x4, #0
    ldr   x0, [x28, #G_LM]
    msg   "glyphRangeForCharacterRange:actualCharacterRange:"
    mov   x2, x0
    mov   x3, x1
    ldr   x4, [x28, #G_TC]
    ldr   x0, [x28, #G_LM]
    msg   "boundingRectForGlyphRange:inTextContainer:"
    fmov  x20, d1
    ldr   x0, [x28, #G_CLIP]
    msg   "bounds"
    fmov  d0, x20
    fsub  d0, d0, d1
    fdiv  d0, d0, d3
    fmov  d1, #0.25
    fmov  d2, #0.75
    fcmp  d0, d1
    fccmp d0, d2, #0, ge
    cset  w0, lt
    fcmp  d0, d1
    csel  w0, w0, wzr, ge
    RETN

FN returned                              // (x0 modifier flags) Return through the event queue
    mov   x1, x0
    ns    x0, "\r"
    mov   w2, #36
    bl    key
    mov   x2, x0
    mov   w3, #1
    ldr   x0, [x28, #G_APP]
    msg   "postEvent:atStart:"
    ldr   x0, [x28, #G_APP]
    mov   x2, #1 << 10
    mov   x3, #0
    ext   x4, _NSDefaultRunLoopMode
    mov   w5, #1
    msg   "nextEventMatchingMask:untilDate:inMode:dequeue:"
    ldr   x0, [x28, #G_TV]
    selr  x2, "insertNewline:"
    msg   "doCommandBySelector:"
    bl    turn
    RETN
FN fresh
    KEYED "insertLineBreak:", "- ab", 3, 0, "- a\n  b", 6, 0, "Control+Return: a new line in the item"
    UNDO  "undo"
    BYTES x0, x1, "- ab"
    bl    text_is
    CHECK "undo takes it back"
    KEYED "insertLineBreak:", "10. [x] a", 9, 0, "10. [x] a\n    ", 14, 0, "in a numbered to-do"
    KEYED "insertLineBreak:", "> - a\n>   - b", 13, 0, "> - a\n>   - b\n>     ", 20, 0, "in a nested item of a quote"
    KEYED "insertLineBreak:", "- a\n  b", 7, 0, "- a\n  b\n  ", 10, 0, "in the second line of an item"
    KEYED "insertLineBreak:", "-\ta", 3, 0, "-\ta\n \t", 6, 0, "behind a tab"
    KEYED "insertLineBreak:", "a b", 1, 1, "a\nb", 2, 0, "in a paragraph, over a selection"
    KEYED "insertLineBreak:", "- a", 0, 0, "\n- a", 1, 0, "in front of the marker"
    KEYED "insertLineBreak:", "x\n1986. a", 9, 0, "x\n1986. a\n", 10, 0, "a year is no list"
    KEYED "insertLineBreak:", "", 0, 0, "\n", 1, 0, "in an empty text"
    KEYED "insertLineBreak:", "> \303\251\360\237\230\200", 5, 0, "> \303\251\360\237\230\200\n> ", 8, 0, "behind an emoji"
    KEYED "insertNewline:", "```\n  a\n```\n", 7, 0, "```\n  a\n  \n```\n", 10, 0, "Return in code keeps the margin"
    KEYED "insertNewline:", "```\n  a\n  \n```\n", 10, 0, "```\n  a\n\n  \n```\n", 11, 0, "and leaves no blanks in an empty line"
    UNDO  "undo"
    BYTES x0, x1, "```\n  a\n  \n```\n"
    bl    text_is
    CHECK "undo brings them back"
    KEYED "insertNewline:", "```\n\ta b\n```\n", 6, 1, "```\n\ta\n\tb\n```\n", 8, 0, "Return over a selection in code"
    KEYED "insertNewline:", "```\n  a\n```\n", 5, 0, "```\n \n  a\n```\n", 7, 0, "Return inside the margin"
    KEYED "insertNewline:", "- a\n\n  ```\n  b\n  ```\n", 14, 0, "- a\n\n  ```\n  b\n  \n  ```\n", 17, 0, "Return in code in a list"
    KEYED "insertNewline:", "```\n  a\n  ", 10, 0, "```\n  a\n\n  ", 11, 0, "Return at the end of a block that is still open"
    KEYED "insertNewline:", "    a\n    \nb", 10, 0, "    a\n\n    \nb", 11, 0, "Return behind indented code"
    KEYED "insertNewline:", "> ```\n>   a\n> ```", 11, 0, "> ```\n>   a\n>   \n> ```", 16, 0, "Return in code in a quote keeps the quote"
    KEYED "insertNewline:", "> ```\n> a\n> ```", 9, 0, "> ```\n> a\n> \n> ```", 12, 0, "with no margin too"
    KEYED "insertLineBreak:", "> ```\n>   a\n> ```", 11, 0, "> ```\n>   a\n>   \n> ```", 16, 0, "and Control+Return"
    KEYED "insertNewline:", "```\n  > a\n```", 9, 0, "```\n  > a\n  \n```", 12, 0, "a > of the code is no quote"
    KEYED "insertNewline:", "```\n                        a\n```", 29, 0, "```\n                        a\n                        \n```", 54, 0, "a margin of 24"
    KEYED "insertNewline:", "a\n  b", 5, 0, "a\n  b\n", 6, 0, "Return in a paragraph takes no margin"
    OPEN  "soft.json", "{\n  \"a\": 1\n}\n"
    PRESS "insertNewline:", 10, 0, "{\n  \"a\": 1\n  \n}\n", 13, "Return in JSON keeps the margin"
    PRESS "insertLineBreak:", 1, 0, "{\n\n  \"a\": 1\n  \n}\n", 2, "Control+Return in JSON is a plain line end"
    OPEN  "soft.xml", "<a>\n\t<b/>\n</a>\n"
    PRESS "insertNewline:", 9, 0, "<a>\n\t<b/>\n\t\n</a>\n", 11, "Return in XML"
    OPEN  "soft.csv", "a,b\n  c,d\n"
    PRESS "insertLineBreak:", 9, 0, "a,b\n  c,d\n\n", 10, "Control+Return in CSV"
    OPEN  "soft.txt", "  a"
    PRESS "insertLineBreak:", 3, 0, "  a\n", 4, "and in plain text"
    PRESS "insertNewline:", 3, 0, "  a\n\n", 4, "Return there too"

    TYPED "#\302\240a", "", 0, 0, "# a", 3, 0, "Option+Space behind # is a space"
    TYPED "\302\240a", "- [ ]", 5, 0, "- [ ] a", 7, 0, "behind a to-do"
    TYPED "\302\240a", "x\n  1.", 6, 0, "x\n  1. a", 8, 0, "behind a number"
    TYPED "\302\240", "10", 2, 0, "10\302\240", 3, 0, "a no-break space behind 10 stays"
    TYPED "\302\240", "a #", 3, 0, "a #\302\240", 4, 0, "and in the middle of a line"
    TYPED "\302\240", "", 0, 0, "\302\240", 1, 0, "and at its start"

    BYTES x0, x1, "- a"                  // the event that the app works on has Shift in it
    bl    load
    bl    app_flush
    mov   x0, #3
    mov   x1, #0
    bl    select
    mov   x0, #1 << 17
    bl    returned
    BYTES x0, x1, "- a\n  "
    bl    text_is
    CHECK "Shift+Return: a new line in the item"
    mov   x0, #0
    bl    returned
    BYTES x0, x1, "- a\n  \n"
    bl    text_is
    CHECK "Return without Shift is Return"
    ns    x0, "j"
    bl    command
    CHECK "Cmd+J: Jump to Selection"

    BYTES x0, x1, "- [ ] a\n  - [x] b\n\n```\n- [ ] c\n```\n"
    bl    load
    bl    app_flush
    BOX   3, "- [x] a\n  - [x] b\n\n```\n- [ ] c\n```\n", "Cmd+click on the box of a to-do: done"
    BOX   2, "- [ ] a\n  - [x] b\n\n```\n- [ ] c\n```\n", "again: open"
    BOX   14, "- [ ] a\n  - [ ] b\n\n```\n- [ ] c\n```\n", "a nested one"
    UNDO  "undo"
    BYTES x0, x1, "- [ ] a\n  - [x] b\n\n```\n- [ ] c\n```\n"
    bl    text_is
    CHECK "undo opens it"
    mov   x0, #26
    bl    clicked
    BYTES x0, x1, "- [ ] a\n  - [x] b\n\n```\n- [ ] c\n```\n"
    bl    text_is
    CHECK "not in code"
    mov   x0, #6
    bl    clicked
    BYTES x0, x1, "- [ ] a\n  - [x] b\n\n```\n- [ ] c\n```\n"
    bl    text_is
    CHECK "not on the words"
    BYTES x0, x1, "ab\ncd\n"
    bl    load
    bl    app_flush
    mov   x0, #1
    mov   x1, #0
    bl    select
    ldr   x0, [x28, #G_TV]
    mov   x2, #0
    msg   "selectParagraph:"
    mov   x0, #0
    mov   x1, #3
    bl    at
    CHECK "Select Line"
    RETN

// looks() -> w0 1 if each unit has the wanted style and the storage has exactly the attributes of that style
FN looks, 16
    bl    app_flush
    mov   w20, #1
    mov   x19, #0
    ldr   x21, [x28, #G_WANTLEN]
    ldr   x9, [x28, #G_CURLEN]
    cmp   x9, x21
    csel  w20, w20, wzr, eq
1:  cmp   x19, x21
    b.hs  2f
    ldr   x9, [x28, #G_WANT]
    ldrb  w22, [x9, x19]
    ldr   x9, [x28, #G_CUR]
    ldrb  w10, [x9, x19]
    cmp   w10, w22
    csel  w20, w20, wzr, eq
    mov   w0, w22
    bl    attr
    mov   x23, x0
    ldr   x0, [x28, #G_ST]
    mov   x2, x19
    mov   x3, sp
    msg   "attributesAtIndex:effectiveRange:"
    mov   x24, x0
    ldr   x0, [x28, #G_ST]
    msg   "string"
    mov   x1, x19
    bl    _CFStringGetCharacterAtIndex
    cmp   w0, #10
    b.ne  3f
    mov   x0, x23                        // AppKit gives a line end the paragraph style of its line: compare the fonts only
    ext   x2, _NSFontAttributeName
    msg   "objectForKey:"
    mov   x23, x0
    mov   x0, x24
    ext   x2, _NSFontAttributeName
    msg   "objectForKey:"
    cmp   x0, x23
    cset  w0, eq
    b     4f
3:  mov   x0, x24
    mov   x2, x23
    msg   "isEqualToDictionary:"
4:
    and   w20, w20, w0
    add   x19, x19, #1
    b     1b
2:  mov   w0, w20
    RETN

// hue(x2 index) -> w0 0xRRGGBB in the light look: fixed numbers, because looks() trusts the app's own table
FN hue, 16
    mov   x20, x2
    cls   x0, NSAppearance
    ext   x2, _NSAppearanceNameAqua
    msg   "appearanceNamed:"
    mov   x2, x0
    cls   x0, NSAppearance
    msg   "setCurrentAppearance:"
    ldr   x0, [x28, #G_ST]
    ext   x2, _NSForegroundColorAttributeName
    mov   x3, x20
    mov   x4, #0
    msg   "attribute:atIndex:effectiveRange:"
    mov   x19, x0
    cls   x0, NSColorSpace
    msg   "sRGBColorSpace"
    mov   x2, x0
    mov   x0, x19
    msg   "colorUsingColorSpace:"
    mov   x19, x0
    msg   "redComponent"
    str   d0, [sp]
    mov   x0, x19
    msg   "greenComponent"
    str   d0, [sp, #8]
    mov   x0, x19
    msg   "blueComponent"
    mov   w9, #255
    ucvtf d1, w9
    ldp   d2, d3, [sp]
    fmul  d2, d2, d1
    fmul  d3, d3, d1
    fmul  d0, d0, d1
    fcvtau w9, d2
    fcvtau w10, d3
    fcvtau w0, d0
    orr   w0, w0, w10, lsl #8
    orr   w0, w0, w9, lsl #16
    RETN

.macro HUE at, rgb                       // w20 &= the letter has that colour
    mov   x2, #\at
    bl    hue
    ldr   w9, =\rgb
    cmp   w0, w9
    csel  w20, w20, wzr, eq
.endm

// styles_are(x0 bytes, x1 len) -> w0 1 if G_CUR starts with them
FN styles_are
    mov   x2, x1
    ldr   x1, [x28, #G_CUR]
    bl    _memcmp
    cmp   w0, #0
    cset  w0, eq
    RETN

// side() -> w0 1 if the outline pane is on
FN side
    ldr   x0, [x28, #G_SIDE]
    msg   "isHidden"
    and   w0, w0, #1
    eor   w0, w0, #1
    RETN

// says(x0 label, x1 NSString) -> w0 1 if the label has that in it
FN says
    mov   x19, x1
    msg   "stringValue"
    mov   x2, x19
    msg   "containsString:"
    and   w0, w0, #1
    RETN

.macro FILE_IS text                      // w20 &= the file T_K holds text
    LA    x9, T_
    ldr   x0, [x9, #T_K]
    BYTES x1, x2, "\text"
    bl    same
    and   w20, w20, w0
.endm
.macro TEXT_IS text                      // w20 &= the document is text
    BYTES x0, x1, "\text"
    bl    text_is
    and   w20, w20, w0
.endm

// chord(): Cmd+Shift+V through the menu -> w0 1 if an item took it
FN chord
    mov   x0, #0                         // made like a real one: AppKit does not match Shift in the events of `key`
    mov   w1, #9
    mov   w2, #1
    bl    _CGEventCreateKeyboardEvent
    mov   x20, x0
    mov   x1, #(1<<20 | 1<<17)
    bl    _CGEventSetFlags
    cls   x0, NSEvent
    mov   x2, x20
    msg   "eventWithCGEvent:"
    mov   x21, x0
    mov   x0, x20
    bl    _CFRelease
    mov   x2, x21
    ldr   x0, [x28, #G_APP]
    msg   "mainMenu"
    msg   "performKeyEquivalent:"
    and   w19, w0, #1
    bl    turn
    mov   w0, w19
    RETN

.macro IS off, val                       // w20 &= the 32-bit state word is val
    ldr   w9, [x28, #\off]
    cmp   w9, #\val
    csel  w20, w20, wzr, eq
.endm

.macro WRAPS kind, from, at, sel, want, now, len, name // the same on a selection
    BYTES x0, x1, "\from"
    bl    load
    bl    app_flush
    mov   x0, #\at
    mov   x1, #\sel
    bl    select
    mov   w0, #\kind
    bl    app_format
    bl    turn
    BYTES x0, x1, "\want"
    bl    text_is
    mov   w20, w0
    mov   x0, #\now
    mov   x1, #\len
    bl    at
    and   w0, w0, w20
    CHECK "\name"
.endm
.zerofill __DATA,__bss,f_mag,8,3
.zerofill __DATA,__bss,f_phase,8,3
f_getmag:
    LA    x9, f_mag
    ldr   d0, [x9]
    ret
f_getphase:
    LA    x9, f_phase
    ldr   x0, [x9]
    ret
// pinched(x0 event, x1 phase, d0 magnification) through the real method -> w0 points
FN pinched
    LA    x9, f_mag
    str   d0, [x9]
    LA    x9, f_phase
    str   x1, [x9]
    mov   x2, x0
    ldr   x0, [x28, #G_TV]
    msg   "magnifyWithEvent:"
    ldr   w0, [x28, #G_PT]
    RETN
.macro PINCH phase, mag, want
    mov   x0, x19
    mov   x1, #\phase
    dbl   d0, \mag
    bl    pinched
    cmp   w0, #\want
    csel  w20, w20, wzr, eq
.endm
// fileurl(x0 C string) -> x0 file NSURL
FN fileurl
    bl    nsc
    mov   x2, x0
    cls   x0, NSURL
    msg   "fileURLWithPath:"
    RETN
.macro TITLED n, want
    mov   x0, x19
    mov   x2, #\n
    msg   "itemAtIndex:"
    msg   "title"
    ns    x2, "\want"
    msg   "isEqualToString:"
    and   w0, w0, #1
    and   w20, w20, w0
.endm

FN round7, 64
    WRAPS F_BOLD, "one two three", 4, 4, "one **two** three", 6, 3, "Bold: a blank at the end of the selection stays outside"
    WRAPS F_ITALIC, "one\t two\n\nthree", 3, 7, "one\t *two*\n\nthree", 6, 3, "Italic: blanks and line ends at both ends"
    WRAPS F_BOLD, "- foo\n- b", 0, 6, "- **foo**\n- b", 4, 3, "Bold on a whole item: the marker stays outside"
    WRAPS F_BOLD, "- **foo**\n- b", 0, 10, "- foo\n- b", 2, 3, "and off again"
    WRAPS F_ITALIC, "a _foo_ b", 2, 5, "a foo b", 2, 3, "Italic off with the marks selected"
    WRAPS F_CODE, "a `foo` b", 1, 7, "a foo b", 2, 3, "Inline Code too"
    WRAPS F_STRIKE, "a ~~foo~~ b", 2, 7, "a foo b", 2, 3, "Strikethrough too"
    WRAPS F_ITALIC, "a **foo** b", 2, 7, "a ***foo*** b", 3, 7, "Italic on bold words with their marks"
    WRAPS F_BOLD, "*a* b *c*", 0, 9, "***a* b *c***", 2, 9, "Bold on two italic words"
    WRAPS F_ITALIC, "*a* b *c*", 0, 9, "**a* b *c**", 1, 9, "Italic there: not one pair, as before"
    WRAPS F_BOLD, "**a *b* c**", 0, 11, "a *b* c", 0, 7, "Bold off round an italic word"
    WRAPS F_BOLD, "**a\nb**\n", 0, 8, "a\nb\n", 0, 3, "Bold off over two lines"
    WRAPS F_BOLD, "* item", 0, 1, "***** item", 2, 1, "a marker alone, at the start of the text"
    WRAPS F_STRIKE, "~5 km", 0, 1, "~~~~~5 km", 2, 1, "a sign alone"
    WRAPS F_ITALIC, "5 * 3 * 2", 2, 5, "5 ** 3 ** 2", 3, 5, "signs of a sum are no marks"
    WRAPS F_ITALIC, "\\*foo\\* x", 1, 6, "\\**foo\\** x", 2, 6, "escaped marks are none"
    WRAPS F_ITALIC, "`x*y*`", 2, 3, "`x**y**`", 3, 3, "nor are those in code"
    WRAPS F_CODE, "``a``", 0, 5, "```a```", 1, 5, "longer marks of code stay"
    WRAPS F_STRIKE, "> 1. [ ] foo\n", 0, 13, "> 1. [ ] ~~foo~~\n", 11, 3, "quote, number and box too"
    WRAPS F_ITALIC, "> foo\n", 0, 6, "> *foo*\n", 3, 3, "a quote"
    WRAPS F_BOLD, "## foo\n", 0, 7, "## **foo**\n", 5, 3, "the marks of a heading"
    WRAPS F_BOLD, "#tag x\n", 0, 7, "**#tag x**\n", 2, 6, "a # with no blank is a word"
    WRAPS F_BOLD, "x\n1986. a\n", 2, 8, "x\n**1986. a**\n", 4, 7, "a year is no marker"
    WRAPS F_BOLD, "- foo bar", 6, 3, "- foo **bar**", 8, 3, "words further on in an item"
    WRAPS F_BOLD, "a\nb\n", 0, 4, "**a\nb**\n", 2, 3, "two lines of a paragraph"
    WRAPS F_BOLD, "a   b", 1, 3, "a**   **b", 3, 3, "nothing but blanks: as before"
    WRAPS F_H1, "foo \n", 0, 4, "# foo \n", 2, 4, "a heading takes the line as it is"

    ACT "insertLink:", "a [foo](http://a.b) c", 4, 0, "a [foo](http://a.b) c", 8, 10, "Cmd+K in a link selects its address"
    ACT "insertLink:", "[foo](<a b.md> \"t\")", 2, 0, "[foo](<a b.md> \"t\")", 7, 6, "without the < > and the title"
    ACT "insertLink:", "[foo]()", 2, 0, "[foo]()", 6, 0, "no address yet: the caret goes to its place"
    ACT "insertLink:", "[f](a) [foo](b)", 9, 0, "[f](a) [foo](b)", 13, 1, "the second link of a line"
    ACT "insertLink:", "[foo][b]\n\n[b]: http://a.b", 2, 0, "[foo][b]\n\n[b]: http://a.b", 2, 0, "an address in another line: no change"
    ACT "insertLink:", "[foo][b]\n\n[b]: http://a.b", 17, 0, "[foo][b]\n\n[b]: http://a.b", 15, 10, "there it is selected"
    ACT "insertLink:", "[b]: http://a.b", 5, 10, "[b]: http://a.b", 5, 10, "and stays so"
    ACT "insertLink:", "[b]: http://a.b", 1, 0, "[b]: http://a.b", 1, 0, "its label gets no link"
    ACT "insertLink:", "[see http://a.b now]", 9, 0, "[see http://a.b now]", 5, 10, "an address in plain brackets"
    ACT "insertLink:", "- [x y] foo", 5, 0, "- [x []()y] foo", 6, 0, "plain brackets are no link"
    ACT "insertLink:", "see http://a.b now", 11, 3, "see http://a.b now", 4, 10, "a part of an address"
    ACT "insertLink:", "see http://a.b now", 8, 0, "see http://a.b now", 4, 10, "in a bare address: all of it"
    ACT "insertImage:", "![i](p.png)", 3, 0, "![i](p.png)", 5, 5, "in an image"
    ACT "insertLink:", "\303\251[\303\251](\303\251.md)", 2, 0, "\303\251[\303\251](\303\251.md)", 5, 4, "with accents"
    ACT "insertLink:", "[foo](a)", 8, 0, "[foo](a)[]()", 9, 0, "behind a link: a new one"
    ACT "insertLink:", "[foo](a)", 0, 0, "[]()[foo](a)", 1, 0, "in front of a link too"

    cls   x0, NSObject                   // an event that says what we want
    cstr  x1, "FakePinch"
    mov   x2, #0
    bl    _objc_allocateClassPair
    mov   x19, x0
    selr  x1, "magnification"
    LA    x2, f_getmag
    cstr  x3, "d@:"
    bl    _class_addMethod
    mov   x0, x19
    selr  x1, "phase"
    LA    x2, f_getphase
    cstr  x3, "Q@:"
    bl    _class_addMethod
    mov   x0, x19
    bl    _objc_registerClassPair
    mov   x0, x19
    bl    _objc_opt_new
    mov   x19, x0
    BYTES x0, x1, "# a\n\nb\n"
    bl    load
    bl    app_flush
    mov   w20, #1
    PINCH 1, 0.0, 15
    PINCH 4, 0.03, 15
    PINCH 4, 0.17, 18
    PINCH 4, -0.1, 17
    PINCH 8, 0.0, 17
    IS    G_PINCHPT, 0
    PINCH 1, -0.95, 10
    PINCH 16, 0.0, 10
    PINCH 1, 9.0, 32
    PINCH 8, 0.0, 32
    mov   w0, #PT_BODY
    bl    q_zoom
    mov   w0, w20
    CHECK "a pinch changes the text size in steps, between 10 and 32"

    OPEN  "hosts", "x"                   // Open Recent
    LA    x9, T_
    ldr   x0, [x9, #T_K]
    bl    fileurl
    mov   x21, x0
    str   x0, [sp]
    cstr  x0, "/nowhere/gone.md"
    bl    fileurl
    str   x0, [sp, #8]
    cstr  x0, "/etc/hosts"
    bl    fileurl
    str   x0, [sp, #16]
    cstr  x0, "/etc/shells"
    bl    fileurl
    str   x0, [sp, #24]
    cls   x0, NSArray
    mov   x2, sp
    mov   x3, #4
    msg   "arrayWithObjects:count:"
    mov   x22, x0
    cls   x0, NSMenu
    bl    _objc_opt_new
    mov   x19, x0
    mov   x1, x22
    bl    q_fill
    mov   x0, x19
    msg   "numberOfItems"
    cmp   x0, #5
    cset  w20, eq
    cbz   w20, 1f
    TITLED 1, "hosts (etc)"
    TITLED 2, "shells"
    TITLED 4, "Clear Menu"
    mov   x0, x19
    mov   x2, #0
    msg   "itemAtIndex:"
    msg   "representedObject"
    cmp   x0, x21
    csel  w20, w20, wzr, eq
1:  mov   w0, w20
    CHECK "Open Recent: the folder with a name that is there twice, no file that is gone"
    cls   x0, NSArray
    add   x2, sp, #8
    mov   x3, #1
    msg   "arrayWithObjects:count:"
    mov   x1, x0
    mov   x0, x19
    bl    q_fill
    mov   x0, x19
    msg   "numberOfItems"
    cmp   x0, #1
    cset  w0, eq
    CHECK "all gone: only Clear Menu is left"

    OPEN  "s.md", "abc"                  // the file that is open already
    mov   x0, #3
    mov   x1, #0
    bl    select
    cstr  x0, "d"
    bl    type
    mov   w20, #1
    mov   w9, #1                         // Cancel
    str   w9, [x28, #G_ANSWER]
    LA    x9, T_
    ldr   x0, [x9, #T_K]
    bl    nsc
    mov   x3, x0
    ldr   x0, [x28, #G_CTL]
    ldr   x2, [x28, #G_APP]
    msg   "application:openFile:"
    IS    G_ASKED, 0
    TEXT_IS "abcd"
    UNDO  "undo"
    TEXT_IS "abc"
    UNDO  "redo"
    mov   w0, w20
    CHECK "the open file is opened again: no question, edits and undo stay"
    cstr  x0, "/etc/hosts"
    bl    app_open
    IS    G_ASKED, 1
    TEXT_IS "abcd"
    bl    q_asks
    mov   x19, x0
    cstr  x0, "changes you made to \342\200\234s.md\342\200\235?"
    bl    nsc
    mov   x2, x0
    mov   x0, x19
    msg   "hasSuffix:"
    and   w0, w0, w20
    CHECK "another file: the question names this one, Cancel keeps it"
    str   wzr, [x28, #G_ANSWER]
    mov   w20, #1
    bl    app_save
    LA    x9, T_
    ldr   x0, [x9, #T_K]
    BYTES x1, x2, "newer text"
    mov   w3, #0644
    bl    put
    LA    x9, T_
    ldr   x0, [x9, #T_K]
    bl    app_open
    TEXT_IS "newer text"
    cstr  x0, "s2.md"
    bl    path
    mov   x21, x0
    bl    _unlink
    LA    x9, T_
    ldr   x0, [x9, #T_K]
    mov   x1, x21
    bl    _link
    mov   x0, x21
    bl    app_open
    ldr   x0, [x28, #G_PATH]
    mov   x1, x21
    bl    _strcmp
    cmp   w0, #0
    csel  w0, w20, wzr, eq
    CHECK "a newer text on the disk is read, a second name of the file is another document"
    ldr   x0, [x28, #G_CTL]
    msg   "newDocument:"
    bl    q_asks
    ns    x2, "changes you made?"
    msg   "hasSuffix:"
    and   w0, w0, #1
    CHECK "a new document has no name to ask with"
    RETN

// field(x0 field, x1 C string): the user typed that there. The delegate hears of it.
FN field
    mov   x19, x0
    mov   x0, x1
    bl    nsc
    mov   x2, x0
    mov   x0, x19
    msg   "setStringValue:"
    cls   x0, NSNotification
    ns    x2, "NSControlTextDidChangeNotification"
    mov   x3, x19
    msg   "notificationWithName:object:"
    mov   x2, x0
    ldr   x0, [x28, #G_CTL]
    msg   "controlTextDidChange:"
    RETN
// press(x0 field, x1 selector) -> w0 1 if the bar took that key
FN press
    mov   x2, x0
    mov   x4, x1
    mov   x3, #0
    ldr   x0, [x28, #G_CTL]
    msg   "control:textView:doCommandBySelector:"
    and   w0, w0, #1
    RETN
.macro FIELD which, text
    ldr   x0, [x28, #\which]
    cstr  x1, "\text"
    bl    field
.endm
.macro DO action                         // through the controller, as a menu does
    ldr   x0, [x28, #G_CTL]
    mov   x2, #0
    msg   "\action"
    bl    turn
.endm
.macro AT_ reg, len                      // the same with a register
    mov   x0, \reg
    mov   x1, #\len
    bl    at
    and   w20, w20, w0
.endm
.macro AT from, len                      // w20 &= the selection
    mov   x0, #\from
    mov   x1, #\len
    bl    at
    and   w20, w20, w0
.endm
.macro SAYS text                         // w20 &= the count label
    ldr   x0, [x28, #G_FCOUNT]
    msg   "stringValue"
    ns    x2, "\text"
    msg   "isEqualToString:"
    and   w0, w0, #1
    and   w20, w20, w0
.endm
.macro START text, from, len             // a new text, the bar closed
    BYTES x0, x1, "\text"
    bl    load
    bl    app_flush
    mov   x0, #\from
    mov   x1, #\len
    bl    select
    mov   w20, #1
.endm
.macro ALL from, find, with, want, says, name
    START "\from", 0, 0
    DO    "replaceShow:"
    FIELD G_FFIELD, "\find"
    FIELD G_RFIELD, "\with"
    DO    "replaceAll:"
    TEXT_IS "\want"
    SAYS  "\says"
    bl    app_refresh                    // the styles belong to the new text
    ldr   x9, [x28, #G_CURLEN]
    str   x9, [sp]
    ldr   x0, [x28, #G_ST]
    msg   "length"
    ldr   x9, [sp]
    cmp   x0, x9
    csel  w20, w20, wzr, eq
    UNDO  "undo"
    TEXT_IS "\from"
    mov   w0, w20
    CHECK "\name"
.endm
// topline() -> x0 the paragraph of longdoc on top: another width breaks its lines at other places
FN topline, 32
    mov   x0, sp
    bl    q_keep
    ldr   x0, [sp, #16]
    mov   x9, #120
    udiv  x0, x0, x9
    RETN
// long(): 400 lines that wrap, with a heading in each tenth
.zerofill __DATA,__bss,longtext,60000,3
FN longdoc
    LA    x19, longtext
    mov   x20, #0
1:  adr   x9, 7f
    mov   x10, #0
2:  ldrb  w11, [x9, x10]
    strb  w11, [x19], #1
    add   x10, x10, #1
    cmp   x10, #120
    b.lo  2b
    add   x20, x20, #1
    cmp   x20, #400
    b.lo  1b
    LA    x0, longtext
    mov   x1, #48000
    bl    load
    bl    app_flush
    RETN
7:  .ascii "Some words that go on for more than one line of the window, so that another width gives other breaks in the lines, yes.\n\n"
    .p2align 2

FN round8, 64
    ALL   "one two one", "one", "1", "1 two 1", "2 replaced", "Replace All, one undo step"
    ALL   "a.a.a", "a", "a.a", "a.a.a.a.a.a", "3 replaced", "new words that hold the old ones"
    ALL   "xaxbx", "x", "", "ab", "3 replaced", "with nothing: they go away"
    ALL   "aaaa", "aa", "b", "bb", "2 replaced", "matches side by side"
    ALL   "\303\251 \360\237\230\200 foo \360\237\230\200\n", "\360\237\230\200", "\303\251\303\251", "\303\251 \303\251\303\251 foo \303\251\303\251\n", "2 replaced", "signs of two units"
    ALL   "# a\n\n**b** b\n", "b", "*", "# a\n\n***** *\n", "2 replaced", "a mark is a word like others here"
    ALL   "Foo foo", "FOO", "bar", "bar bar", "2 replaced", "big and small letters are the same, as in Find"
    ALL   "abc", "x", "y", "abc", "No matches", "nothing found: no change"

    START "one two one two one", 9, 0    // the caret in the middle of the second
    DO    "replaceShow:"
    ldr   x0, [x28, #G_FFIELD]
    ns    x2, "one"
    msg   "setStringValue:"
    ldr   x0, [x28, #G_RFIELD]
    ns    x2, "three"
    msg   "setStringValue:"
    DO    "replaceAll:"
    TEXT_IS "three two three two three"
    AT    15, 0
    mov   w0, w20
    CHECK "Replace All: a caret in a match comes behind the new word"
    START "one two one two one", 12, 2
    DO    "replaceAll:"
    AT    16, 0
    mov   w0, w20
    CHECK "a caret in other words stays in them"

    START "one two one two one", 4, 0
    FIELD G_FFIELD, "one"
    AT    8, 3
    ldr   x0, [x28, #G_RFIELD]
    selr  x1, "insertNewline:"
    bl    press
    and   w20, w20, w0
    bl    turn
    TEXT_IS "one two three two one"
    AT    18, 3
    DO    "replaceOne:"
    TEXT_IS "one two three two three"
    AT    0, 3
    DO    "goBack:"
    AT    4, 0
    UNDO  "undo"
    TEXT_IS "one two three two one"
    UNDO  "undo"
    TEXT_IS "one two one two one"
    mov   w0, w20
    CHECK "Return in the Replace field: this one, then the next; each is one undo step; Go Back leads to the start"
    START "one two one", 5, 0
    DO    "replaceOne:"
    TEXT_IS "one two one"
    AT    8, 3
    mov   w0, w20
    CHECK "Replace with no match selected only goes to the next"
    START "one", 0, 0
    FIELD G_FFIELD, "one"
    DO    "replaceOne:"
    TEXT_IS "three"
    SAYS  "No matches"
    mov   w0, w20
    CHECK "the last match is replaced"
    START "one two", 5, 0
    FIELD G_RFIELD, "one"
    AT    5, 0
    mov   w0, w20
    CHECK "words typed in the Replace field are not looked for"

    ldr   x0, [x28, #G_SCROLL]           // the row and its room
    msg   "frame"
    str   d3, [sp]
    ldr   x0, [x28, #G_FFIELD]
    selr  x1, "insertTab:"
    bl    press
    and   w20, w20, w0
    ldr   x0, [x28, #G_RFIELD]
    msg   "currentEditor"
    cmp   x0, #0
    csel  w20, w20, wzr, ne
    ldr   x0, [x28, #G_RFIELD]
    selr  x1, "insertBacktab:"
    bl    press
    and   w20, w20, w0
    ldr   x0, [x28, #G_FFIELD]
    msg   "currentEditor"
    cmp   x0, #0
    csel  w20, w20, wzr, ne
    mov   w0, w20
    CHECK "Tab goes from field to field"
    DO    "findShow:"
    IS    G_REPON, 1
    ldr   x0, [x28, #G_RFIELD]
    selr  x1, "cancelOperation:"
    bl    press
    and   w20, w20, w0
    IS    G_REPON, 0
    IS    G_FINDON, 0
    ldr   x0, [x28, #G_SCROLL]
    msg   "frame"
    ldr   d0, [sp]
    dbl   d1, 76.0
    fadd  d0, d0, d1
    fcmp  d0, d3
    csel  w20, w20, wzr, eq
    DO    "findShow:"
    IS    G_REPON, 0
    ldr   x0, [x28, #G_FFIELD]
    selr  x1, "insertTab:"
    bl    press
    bic   w20, w20, w0
    ldr   x0, [x28, #G_SCROLL]
    msg   "frame"
    ldr   d0, [sp]
    dbl   d1, 36.0
    fadd  d0, d0, d1
    fcmp  d0, d3
    csel  w20, w20, wzr, eq
    DO    "findDone:"
    mov   w0, w20
    CHECK "Escape closes both rows and the text gets their room back; Cmd+F alone has one row"
    START "one two one", 8, 3
    DO    "replaceShow:"
    ldr   x0, [x28, #G_RFIELD]
    msg   "currentEditor"
    cmp   x0, #0
    csel  w20, w20, wzr, ne
    SAYS  "2 of 2"
    ldr   x0, [x28, #G_FFIELD]
    ns    x2, ""
    msg   "setStringValue:"
    ldr   x0, [x28, #G_WIN]
    ldr   x2, [x28, #G_TV]
    msg   "makeFirstResponder:"
    mov   x0, #0
    mov   x1, #0
    bl    select
    DO    "replaceShow:"
    ldr   x0, [x28, #G_FFIELD]
    msg   "currentEditor"
    cmp   x0, #0
    csel  w20, w20, wzr, ne
    DO    "replaceAll:"
    DO    "replaceOne:"
    TEXT_IS "one two one"
    DO    "findDone:"
    mov   w0, w20
    CHECK "Cmd+Option+F: selected words go to Find and the caret to Replace; with nothing to find it stays in Find"

    START "# a\n\ntext\n\n# b\n\nmore\n\n# c\n", 7, 0 // the way back
    str   xzr, [x28, #G_BACK]
    selr  x0, "goBack:"
    bl    enabled
    bic   w20, w20, w0
    mov   x0, #1
    bl    app_jump
    AT    11, 0
    mov   x0, #2
    bl    app_jump
    selr  x0, "goBack:"
    bl    enabled
    and   w20, w20, w0
    DO    "goBack:"
    AT    7, 0
    DO    "goBack:"
    AT    22, 0
    DO    "goBack:"
    AT    7, 0
    mov   w0, w20
    CHECK "Go Back after two jumps: to where the caret was before them, and there again"
    mov   w20, #1
    mov   x0, #5
    bl    l_line
    AT    11, 0
    mov   x0, #0
    mov   x1, #0
    bl    select
    cstr  x0, "xyz"
    bl    type
    DO    "goBack:"
    AT    10, 0
    mov   w0, w20
    CHECK "after Go to Line, with new text in front of the place"
    mov   w20, #1
    mov   x0, #1
    bl    l_line
    mov   x0, #7
    mov   x1, #6
    bl    select
    cstr  x0, "z"
    bl    type
    DO    "goBack:"
    AT    7, 0
    mov   w0, w20
    CHECK "the place itself was deleted: to where it was"
    START "# a\n\ntext\n\n# b\n\nmore\n\n# c\n", 7, 0
    str   xzr, [x28, #G_BACK]
    mov   x0, #1
    bl    app_jump
    cstr  x0, "xyz"
    bl    type
    mov   x0, #11
    mov   x1, #0
    bl    select
    mov   x0, #1
    bl    app_jump
    DO    "goBack:"
    AT    11, 0
    mov   w0, w20
    CHECK "an edit where the jump landed: the next jump starts there"
    OPEN  "b.md", "new"
    ldr   x9, [x28, #G_BACK]
    cmp   x9, #0
    cset  w0, eq
    CHECK "another file has no way back"

    OPEN  "k.json", "{\"a\": 1}\n"       // Save As
    mov   x0, #3
    mov   x1, #1
    bl    select
    cstr  x0, "k2.md"
    bl    path
    bl    app_save_to
    mov   w20, #1
    KIND  FT_MD
    AT    3, 1
    mov   w0, w20
    CHECK "Save As under another name: new kind, same caret"

    rect  0, 0, 1, 1
    dbl   d4, 220.0
    fmov  d5, xzr
    fmov  d6, #1.0
    dbl   d7, 640.0
    ldr   x0, [x28, #G_CTL]
    mov   x2, #0
    mov   x3, #0
    msg   "splitView:effectiveRect:forDrawnRect:ofDividerAtIndex:"
    dbl   d4, 216.0
    fcmp  d0, d4
    fmov  d4, #9.0
    fccmp d2, d4, #0, eq
    dbl   d4, 640.0
    fccmp d3, d4, #0, eq
    cset  w0, eq
    CHECK "the divider takes the mouse 4 points beside its line"

    bl    longdoc                        // another width
    mov   x0, #200
    bl    l_line
    AT    23880, 0
    ldr   x0, [x28, #G_TV]
    msg   "visibleRect"
    fmov  x21, d1
    fmov  x22, d3
    mov   x0, #23880
    bl    liney
    fmov  d1, x21
    fmov  d3, x22
    fsub  d0, d0, d1
    fdiv  d0, d0, d3
    fmov  d1, #0.25
    fcmp  d0, d1
    csel  w20, w20, wzr, gt
    fmov  d1, #0.75
    fcmp  d0, d1
    csel  w0, w20, wzr, lt
    CHECK "Go to Line puts it in the middle"
    mov   x0, #24000
    mov   x1, #0
    bl    app_show
    bl    turn
    bl    topline
    mov   x21, x0
    mov   w20, #1
    cmp   x21, #100
    csel  w20, w20, wzr, hi
    ldr   x0, [x28, #G_SIDE]
    msg   "isHidden"
    and   w22, w0, #1
    DO    "toggleOutline:"
    bl    topline
    cmp   x0, x21
    csel  w20, w20, wzr, eq
    DO    "toggleOutline:"
    bl    topline
    cmp   x0, x21
    csel  w20, w20, wzr, eq
    ldr   x0, [x28, #G_SIDE]
    msg   "isHidden"
    and   w0, w0, #1
    cmp   w0, w22
    csel  w0, w20, wzr, eq
    CHECK "the outline comes and goes: the same line stays on top"
    mov   w20, #1
    ldr   x0, [x28, #G_WIN]
    msg   "frame"
    stp   d0, d1, [sp]
    stp   d2, d3, [sp, #16]
    DO    "windowWillStartLiveResize:"
    ldp   d0, d1, [sp]
    ldp   d2, d3, [sp, #16]
    dbl   d4, 260.0
    fsub  d2, d2, d4
    ldr   x0, [x28, #G_WIN]
    mov   w2, #1
    msg   "setFrame:display:"
    mov   x0, #24500
    mov   x1, #3
    bl    select
    DO    "windowDidEndLiveResize:"
    bl    topline
    cmp   x0, x21
    csel  w20, w20, wzr, eq
    AT    24500, 3
    IS    G_PLACED, 0
    DO    "windowWillEnterFullScreen:"
    ldp   d0, d1, [sp]
    ldp   d2, d3, [sp, #16]
    ldr   x0, [x28, #G_WIN]
    mov   w2, #1
    msg   "setFrame:display:"
    DO    "windowDidEnterFullScreen:"
    bl    topline
    cmp   x0, x21
    csel  w0, w20, wzr, eq
    CHECK "a window with another width: the same line stays on top"

    DO    "windowWillEnterFullScreen:"   // another place while the window changes
    mov   x0, #300
    bl    l_line
    bl    topline
    mov   x22, x0
    DO    "windowDidEnterFullScreen:"
    bl    topline
    cmp   x0, x22
    cset  w20, eq
    DO    "windowWillEnterFullScreen:"
    OPEN  "b.md", "new"
    IS    G_PLACED, 0
    DO    "windowDidEnterFullScreen:"
    AT    0, 0
    mov   w0, w20
    CHECK "a jump or another file while the window changes: its place counts"
    bl    longdoc
    mov   x0, #24000
    mov   x1, #0
    bl    app_show
    bl    turn
    ldr   x0, [x28, #G_CTL]              // Replace All, undo, redo: each has its place
    mov   x2, #0
    msg   "replaceShow:"
    ldr   x0, [x28, #G_FFIELD]
    ns    x2, "words"
    msg   "setStringValue:"
    ldr   x0, [x28, #G_RFIELD]
    ns    x2, "w"
    msg   "setStringValue:"
    bl    topline
    mov   x21, x0
    mov   x9, #9
    str   x9, [x28, #G_BACK]
    mov   w20, #1
    DO    "replaceAll:"
    AT    23200, 0
    DO    "windowWillStartLiveResize:"   // its undo sets no other place
    DO    "windowDidEndLiveResize:"
    UNDO  "undo"
    AT    24000, 0
    bl    topline
    cmp   x0, x21
    csel  w20, w20, wzr, eq
    IS    G_BACK, 9
    UNDO  "redo"
    AT    23200, 0
    IS    G_BACK, 7
    UNDO  "undo"
    AT    24000, 0
    IS    G_BACK, 9
    ldr   x0, [x28, #G_CURLEN]
    mov   w9, #48000
    cmp   x0, x9
    csel  w20, w20, wzr, eq
    DO    "findDone:"
    mov   w0, w20
    CHECK "Replace All: undo and redo go to the place of their text"
    cls   x0, NSArray                    // two selections
    msg   "array"
    mov   x19, x0
    mov   x2, #10
    mov   x3, #4
    cls   x0, NSValue
    msg   "valueWithRange:"
    mov   x2, x0
    mov   x0, x19
    msg   "arrayByAddingObject:"
    mov   x19, x0
    mov   x2, #30
    mov   x3, #4
    cls   x0, NSValue
    msg   "valueWithRange:"
    mov   x2, x0
    mov   x0, x19
    msg   "arrayByAddingObject:"
    mov   x2, x0
    ldr   x0, [x28, #G_TV]
    msg   "setSelectedRanges:"
    DO    "windowWillStartLiveResize:"
    DO    "windowDidEndLiveResize:"
    DO    "toggleOutline:"
    DO    "toggleOutline:"
    ldr   x0, [x28, #G_TV]
    msg   "selectedRanges"
    msg   "count"
    cmp   x0, #2
    cset  w0, eq
    CHECK "two selections stay two"

    cstr  x0, "/nowhere/gone.md"         // Reopen Last File
    bl    fileurl
    str   x0, [sp]
    OPEN  "hosts", "x"
    LA    x9, T_
    ldr   x0, [x9, #T_K]
    bl    fileurl
    str   x0, [sp, #8]
    cstr  x0, "/etc/hosts"
    bl    fileurl
    str   x0, [sp, #16]
    cls   x0, NSArray
    mov   x2, sp
    mov   x3, #3
    msg   "arrayWithObjects:count:"
    mov   x19, x0
    bl    q_pick
    mov   w20, #1
    cbz   x0, 5f
    cstr  x1, "/etc/hosts"
    bl    _strcmp
    cmp   w0, #0
    csel  w20, w20, wzr, eq
    DO    "newDocument:"
    mov   x0, x19
    bl    q_pick
    cbz   x0, 5f
    LA    x9, T_
    ldr   x1, [x9, #T_K]
    bl    _strcmp
    cmp   w0, #0
    csel  w20, w20, wzr, eq
    cls   x0, NSArray
    msg   "array"
    bl    q_pick
    cmp   x0, #0
    csel  w0, w20, wzr, eq
    b     6f
5:  mov   w0, #0
6:  CHECK "Reopen Last File: the first that is there and not in the window"
    RETN

.macro GOES text, line, col               // w20 &= what Go to Line reads from that, with the caret in line 7
    cstr  x0, "\text"
    mov   x1, #7
    bl    where
    mov   x9, #\line
    cmp   x0, x9
    mov   x9, #\col
    ccmp  x1, x9, #0, eq
    csel  w20, w20, wzr, eq
.endm
.macro REFUSES text
    cstr  x0, "\text"
    mov   x1, #7
    bl    where
    cmp   x0, #0
    csel  w20, w20, wzr, eq
.endm
.macro FMT kind, text, from, len, want, now, nowlen, name
    START "\text", \from, \len
    mov   w0, #\kind
    bl    app_format
    bl    turn
    TEXT_IS "\want"
    AT    \now, \nowlen
    mov   w0, w20
    CHECK "\name"
.endm
FN round9, 64
    TYPED "*", "one two  x", 4, 5, "one *two*  x", 5, 3, "a typed mark leaves blanks at the end outside" // blanks at the ends
    TYPED "_", "one two x", 3, 5, "one _two_ x", 5, 3, "and those in front"
    TYPED "`", "one\ttwo\tx", 3, 5, "one\t`two`\tx", 5, 3, "and tabs, round code"
    TYPED "(", "one two x", 4, 4, "one (two )x", 5, 4, "a bracket goes round just what is selected"
    TYPED "*", "a   b", 1, 3, "a*   *b", 2, 3, "nothing but blanks: as before"
    PASTE "https://a.b", "one two  x", 4, 5, 1, "one [two](https://a.b)  x", 22, "a pasted address too"
    START "one two  x", 3, 6
    DO    "insertLink:"
    TEXT_IS "one [two]()  x"
    AT    10, 0
    UNDO  "undo"
    TEXT_IS "one two  x"
    mov   w0, w20
    CHECK "Cmd+K too, one undo step"

    mov   w20, #1                        // Go to Line
    GOES  "12", 12, 1
    GOES  " 12 ", 12, 1
    GOES  "12:5", 12, 5
    GOES  "12:", 12, 1
    GOES  "12:0", 12, 1
    GOES  "+5", 12, 1
    GOES  "-5", 2, 1
    GOES  "-7", 1, 1
    GOES  "-99:3", 1, 3
    GOES  "+0", 7, 1
    GOES  "+2:4 ", 9, 4
    REFUSES ""
    REFUSES "0"
    REFUSES ":5"
    REFUSES "x"
    REFUSES "12x"
    REFUSES "12:5:1"
    REFUSES "+"
    REFUSES "--5"
    mov   w0, w20
    CHECK "Go to Line reads 12, 12:5, +5 and -5"
    cstr  x0, "99999999999999999999999999"
    mov   x1, #7
    bl    where
    cmp   x0, #1 << 20
    cset  w0, hi
    CHECK "a number with 26 digits is a big one"
    START "ab\n\303\251\360\237\230\200cd\n\nlast", 0, 0
    str   xzr, [x28, #G_BACK]
    cstr  x0, "2:3"
    bl    l_to
    and   w20, w20, w0
    AT    6, 0
    cstr  x0, "2:99"
    bl    l_to
    AT    8, 0
    cstr  x0, "3:4"
    bl    l_to
    AT    9, 0
    cstr  x0, "+1:2"
    bl    l_to
    AT    11, 0
    cstr  x0, "99:99"
    bl    l_to
    AT    14, 0
    cstr  x0, "-3"
    bl    l_to
    AT    0, 0
    cstr  x0, "9y"
    bl    l_to
    eor   w0, w0, #1
    and   w20, w20, w0
    AT    0, 0
    mov   x0, #4
    mov   x1, #0
    bl    select
    bl    l_hint
    ns    x2, "The caret is in line 2 of 4.\n12:5 is line 12, column 5. +5 and -5 count from the caret."
    msg   "isEqualToString:"
    and   w0, w0, #1
    and   w0, w0, w20
    CHECK "the column counts characters and stops at the end of the line; the panel says where the caret is"

    bl    longdoc                        // Find from the place on screen
    mov   w20, #1
    str   xzr, [x28, #G_BACK]
    mov   x0, #10
    mov   x1, #0
    bl    select
    ldr   x0, [x28, #G_TV]
    fmov  d0, xzr
    dbl   d1, 9000.0
    msg   "scrollPoint:"
    bl    turn
    bl    topline
    mov   x21, x0
    cmp   x21, #50
    csel  w20, w20, wzr, hi
    FIELD G_FFIELD, "wor"
    ldr   x0, [x28, #G_TV]
    msg   "selectedRange"
    mov   x22, x0
    mov   x9, #120
    udiv  x0, x0, x9
    sub   x0, x0, x21
    cmp   x0, #2
    csel  w20, w20, wzr, ls
    bl    topline
    cmp   x0, x21
    csel  w20, w20, wzr, eq
    FIELD G_FFIELD, "words"
    AT_   x22, 5
    ldr   x0, [x28, #G_TV]               // a match in a line that the top edge cuts
    msg   "visibleRect"
    fmov  x23, d1
    mov   x0, x22
    bl    liney
    fmov  d1, #6.0
    fadd  d1, d0, d1
    fmov  x24, d1
    mov   x0, #10
    mov   x1, #0
    bl    select
    fmov  d0, xzr
    fmov  d1, x24
    ldr   x0, [x28, #G_TV]
    msg   "scrollPoint:"
    bl    turn
    FIELD G_FFIELD, "word"
    ldr   x0, [x28, #G_TV]
    msg   "selectedRange"
    cmp   x0, x22
    csel  w20, w20, wzr, hi
    ldr   x0, [x28, #G_TV]
    msg   "visibleRect"
    fmov  d0, x24
    fcmp  d0, d1
    csel  w20, w20, wzr, eq
    FIELD G_FFIELD, "nowhere"
    DO    "goBack:"
    AT    10, 0
    mov   w0, w20
    CHECK "words typed in Find: the first match on the screen, not the one at a caret far above; Go Back leads to the caret"
    mov   w20, #1
    mov   x0, #130
    mov   x1, #0
    bl    select
    ldr   x0, [x28, #G_TV]
    fmov  d0, xzr
    fmov  d1, xzr
    msg   "scrollPoint:"
    bl    turn
    FIELD G_FFIELD, "words"
    AT    245, 5
    ldr   x0, [x28, #G_U16]
    mov   x1, #0
    bl    app_show
    bl    turn
    FIELD G_FFIELD, "some"
    AT    0, 4
    DO    "findDone:"
    mov   w0, w20
    CHECK "a caret on the screen counts, also the one at the end of the text"

    START "one\n\ntwo\n\nthree", 0, 0     // back to the last edit
    selr  x0, "goBack:"
    bl    enabled
    bic   w20, w20, w0
    mov   x0, #5
    mov   x1, #0
    bl    select
    cstr  x0, "xy"
    bl    type
    selr  x0, "goBack:"
    bl    enabled
    bic   w20, w20, w0
    mov   x0, #14
    mov   x1, #0
    bl    select
    selr  x0, "goBack:"
    bl    enabled
    and   w20, w20, w0
    DO    "goBack:"
    AT    7, 0
    DO    "goBack:"
    AT    14, 0
    mov   w0, w20
    CHECK "Go Back with no jump before: to the last edit, and there again"
    mov   w20, #1
    str   xzr, [x28, #G_BACK]
    mov   x0, #1
    bl    l_line
    DO    "goBack:"
    AT    14, 0
    mov   w0, w20
    CHECK "a jump comes before an edit"
    OPEN  "c.md", "new"
    ldr   x9, [x28, #G_EDITAT]
    cmp   x9, #0
    cset  w0, eq
    CHECK "another file has no last edit"

    .irp  k, F_BOLD, F_ITALIC, F_STRIKE, F_CODE   // the key once more
    START "a  b", 2, 0
    mov   w0, #\k
    bl    app_format
    bl    turn
    TEXT_IS "a  b"
    eor   w22, w20, #1
    mov   w20, #1
    mov   w0, #\k
    bl    app_format
    bl    turn
    TEXT_IS "a  b"
    AT    2, 0
    and   w23, w20, w22
    mov   w20, #1
    UNDO  "undo"
    TEXT_IS "a  b"                       // the marks are there again
    bic   w0, w23, w20
    CHECK "\k and again with nothing typed: the marks go, one undo step"
    .endr
    FMT   F_ITALIC, "a ****** b", 5, 0, "a **** b", 4, 0, "Italic off inside of empty bold and italic"
    FMT   F_BOLD, "a ****** b", 5, 0, "a ** b", 3, 0, "Bold off there"
    FMT   F_BOLD, "****", 2, 0, "", 0, 0, "Bold off in a text of nothing else"
    FMT   F_CODE, "``", 1, 0, "", 0, 0, "Inline Code off there"

    FMT   F_BOLD, "a ______ b", 5, 0, "a ___****___ b", 7, 0, "a row of _ is no empty mark"
    START "***a******b***", 7, 0
    mov   x0, #7
    mov   w1, #F_ITALIC
    bl    q_empty
    eor   w0, w0, #1
    and   w20, w20, w0
    TEXT_IS "***a******b***"
    mov   w0, w20
    CHECK "nor are the marks of two words side by side"

    START "one\n\ntwo\n\nthree", 5, 0   // the last edit, again and again
    str   xzr, [x28, #G_BACK]
    cstr  x0, "x"
    bl    type
    mov   x0, #0
    mov   x1, #0
    bl    select
    DO    "goBack:"
    AT    6, 0
    cstr  x0, "y"
    bl    type
    mov   x0, #14
    mov   x1, #0
    bl    select
    DO    "goBack:"
    AT    7, 0
    mov   x0, #0
    mov   x1, #3
    bl    select
    cstr  x0, "*"
    bl    type
    AT    1, 3
    selr  x0, "goBack:"
    bl    enabled
    bic   w0, w20, w0
    CHECK "each edit starts the way anew; right at the edit there is none"
    mov   x0, #1
    str   x0, [x28, #G_EDITAT]
    str   wzr, [x28, #G_EDITED]
    DO    "newDocument:"
    ldr   x9, [x28, #G_EDITAT]
    cmp   x9, #0
    cset  w0, eq
    CHECK "a new document has no last edit"

    bl    longdoc                        // undo far away
    mov   w20, #1
    mov   x0, #10
    mov   x1, #0
    bl    select
    cstr  x0, "x"
    bl    type
    mov   x0, #24000
    mov   x1, #0
    bl    app_show
    bl    turn
    UNDO  "undo"
    bl    topline
    cmp   x0, #3
    cset  w0, ls
    CHECK "undo scrolls to the place that changed"

    bl    longdoc                        // the same text as HTML: reader view and back
    cstr  x0, "long.html"
    LA    x1, longtext
    mov   x2, #48000
    bl    open_as
    bl    app_unread
    bl    turn
    ldr   x0, [x28, #G_TV]
    fmov  d0, xzr
    dbl   d1, 5000.0
    msg   "scrollPoint:"
    bl    turn
    mov   x0, #20
    mov   x1, #4
    bl    select
    bl    topline
    mov   x21, x0
    cmp   x0, #20
    cset  w20, hi
    bl    app_reader
    and   w20, w20, w0
    bl    turn
    bl    app_unread
    bl    turn
    bl    topline
    cmp   x0, x21
    csel  w20, w20, wzr, eq
    AT    20, 4
    mov   w0, w20
    CHECK "the source keeps its place on screen and its selection behind the reader view"
    RETN

.macro SAYSU text                        // SAYS with other signs than ASCII
    cstr  x0, "\text"
    bl    nsc
    mov   x21, x0
    ldr   x0, [x28, #G_FCOUNT]
    msg   "stringValue"
    mov   x2, x21
    msg   "isEqualToString:"
    and   w0, w0, #1
    and   w20, w20, w0
.endm
.macro TITLE text                         // w20 &= the title of the window
    ldr   x0, [x28, #G_WIN]
    msg   "title"
    ns    x2, "\text"
    msg   "isEqualToString:"
    and   w0, w0, #1
    and   w20, w20, w0
.endm
.macro MAIL text, want
    cstr  x0, "\text"
    bl    mail
    cmp   w0, #\want
    csel  w20, w20, wzr, eq
.endm
.macro RUBS text, at, want, now, name     // Backspace
    START "\text", \at, 0
    ldr   x0, [x28, #G_TV]
    selr  x2, "deleteBackward:"
    msg   "doCommandBySelector:"
    bl    turn
    TEXT_IS "\want"
    AT    \now, 0
    mov   w0, w20
    CHECK "\name"
.endm
FN round10, 64
    TYPED "~~", "a word b", 2, 4, "a ~~word~~ b", 4, 4, "~ typed twice strikes the selected words through"
    TYPED "~", "`a word b`", 3, 4, "`a ~ b`", 4, 0, "~ in code is a character"
    TYPED "~", "a b", 2, 0, "a ~b", 3, 0, "~ with no selection is one too"

    mov   w20, #1
    MAIL  "a@b.c", 1
    MAIL  "Jo.Do+x_y-z@mail.b-c.co.uk", 1
    MAIL  "", 0
    MAIL  "a", 0
    MAIL  "a@b", 0
    MAIL  "@b.c", 0
    MAIL  "a@.c", 0
    MAIL  "a@b.", 0
    MAIL  "a@b..c", 0
    MAIL  ".a@b.c", 0
    MAIL  "a.@b.c", 0
    MAIL  "a@b@c.d", 0
    MAIL  "a b@c.d", 0
    MAIL  "a@b_c.d", 0
    MAIL  "a@b.c, d@e.f", 0
    MAIL  "\303\251@b.c", 0
    MAIL  "a@", 0
    MAIL  "a@1", 0
    MAIL  "react@18.2.0", 0
    MAIL  "icon@2x.png", 0
    MAIL  "me@2xy.com", 1
    MAIL  "me@x2.com", 1
    mov   w0, w20
    CHECK "what a mail address is"
    PASTE " a@b.co\n", "ask me now", 4, 2, 1, "ask [me](mailto:a@b.co) now", 23, "a pasted mail address makes a link"
    PASTE "https://x.io", "ask a@b.co now", 4, 6, 0, "ask a@b.co now", 0, "one address over another is a plain paste"
    ACT   "insertLink:", "a@b.co", 0, 6, "[](mailto:a@b.co)", 1, 0, "Cmd+K on a mail address puts it in its place"

    PASTE "b@c.de", "ask a@b.co now", 4, 6, 0, "ask a@b.co now", 0, "nor does a mail address go round another"
    ACT   "insertImage:", "a@b.co", 0, 6, "a@b.co", 0, 6, "a mail address is no picture"

    RUBS  "**bold** x", 7, "**bold* x", 6, "Backspace in the end mark of a bold word takes one character"
    RUBS  "**bold**", 7, "**bold*", 6, "also at the end of the text"
    RUBS  "x **bold**", 3, "x *bold**", 2, "and in its start mark"
    RUBS  "word****", 6, "word", 4, "empty marks right behind a word go"
    RUBS  "a **** b", 4, "a  b", 2, "Backspace in empty bold takes both sides"
    RUBS  "a ** b", 3, "a  b", 2, "in empty italic"
    RUBS  "a ~~~~ b", 4, "a  b", 2, "in empty strikethrough"
    RUBS  "a `` b", 3, "a  b", 2, "in empty code"
    RUBS  "a **b** c", 4, "a *b** c", 3, "with a word inside it takes one character"
    RUBS  "a ** b", 4, "a * b", 3, "and behind the marks"
    RUBS  "**a****b**", 5, "**a***b**", 4, "and between the marks of two words"
    RUBS  "**", 1, "", 0, "nothing else in the text"
    UNDO  "undo"
    mov   w20, #1
    TEXT_IS "**"
    mov   w0, w20
    CHECK "undo brings them back"
    START "", 0, 0
    cstr  x0, "ab "
    bl    type
    mov   w0, #F_BOLD
    bl    app_format
    bl    turn
    TEXT_IS "ab ****"
    ldr   x0, [x28, #G_TV]
    selr  x2, "deleteBackward:"
    msg   "doCommandBySelector:"
    bl    turn
    TEXT_IS "ab "
    UNDO  "undo"
    TEXT_IS "ab ****"
    UNDO  "undo"
    TEXT_IS "ab "
    mov   w0, w20
    CHECK "each a step of its own"

    START "one two one", 5, 0            // over the end
    DO    "findShow:"
    FIELD G_FFIELD, "one"
    AT    8, 3
    SAYS  "2 of 2"
    DO    "findNext:"
    AT    0, 3
    SAYSU "\342\206\273 1 of 2"
    DO    "findNext:"
    SAYS  "2 of 2"
    DO    "findPrevious:"
    SAYS  "1 of 2"
    DO    "findPrevious:"
    AT    8, 3
    SAYSU "\342\206\273 2 of 2"
    mov   x0, #0
    mov   x1, #3
    bl    select
    bl    find_paint
    SAYS  "1 of 2"
    FIELD G_FFIELD, "two"
    AT    4, 3
    SAYS  "1 of 1"
    mov   w0, w20
    CHECK "a match behind the end has a round arrow"

    START "- [ ] one\n- [ ] two", 0, 0   // Cmd+Return in the find bar
    DO    "findShow:"
    FIELD G_FFIELD, "two"
    selr  x0, "toggleTask:"
    bl    enabled
    and   w20, w20, w0
    DO    "toggleTask:"
    IS    G_FINDON, 0
    AT    16, 3
    TEXT_IS "- [ ] one\n- [ ] two"
    DO    "toggleTask:"
    TEXT_IS "- [ ] one\n- [x] two"
    mov   w0, w20
    CHECK "Cmd+Return in the find field closes the bar and leaves the to-do alone; in the text it marks it"
    OPEN  "f.json", "{\"a\": 1}\n"
    bl    app_unread
    mov   w20, #1
    selr  x0, "toggleTask:"
    bl    enabled
    bic   w20, w20, w0
    DO    "findShow:"
    selr  x0, "toggleTask:"
    bl    enabled
    and   w20, w20, w0
    DO    "toggleTask:"
    IS    G_FINDON, 0
    mov   w0, w20
    CHECK "in JSON too"

    mov   w20, #1                        // the title of a text with no file
    TITLE "f.json"
    DO    "newDocument:"
    TITLE "Untitled"
    cstr  x0, "words"
    bl    type
    TITLE "Untitled"
    cstr  x0, "\n\n# My *plan*: v1.2"
    bl    type
    TITLE "My plan- v1.2"
    mov   x0, #0
    mov   x1, #5
    bl    select
    cstr  x0, "# First"
    bl    type
    TITLE "First"
    UNDO  "undo"
    TITLE "My plan- v1.2"
    ldr   x0, [x28, #G_U16]
    mov   x1, x0
    mov   x0, #0
    bl    select
    cstr  x0, "x"
    bl    type
    TITLE "Untitled"
    cstr  x0, "\n# Two"
    bl    type
    cstr  x0, "named.md"
    bl    path
    bl    app_save_to
    TITLE "named.md"
    cstr  x0, "\n# Three\n"
    bl    type
    mov   x0, #0
    mov   x1, #0
    bl    select
    cstr  x0, "# Zero\n"
    bl    type
    TITLE "named.md"
    mov   w0, w20
    CHECK "a new document has its first heading as title, a saved one its name"
    RETN

FN round11, 64
    RUBS  "# Title", 2, "Title", 0, "Backspace behind the marks of a heading makes it plain"
    RUBS  "a\n\n###  Title\nb", 8, "a\n\nTitle\nb", 3, "with two blanks, in the middle of the text"
    RUBS  "# ", 2, "#", 1, "an empty heading loses one character"
    RUBS  "## \na", 3, "##\na", 2, "also with a line below"
    RUBS  "#  Title", 2, "# Title", 1, "a blank in front of a blank goes alone"
    RUBS  "# Title", 1, " Title", 0, "in front of the blank it is a plain key"
    RUBS  "# a b", 4, "# ab", 3, "and between the words"
    RUBS  "####### a", 8, "#######a", 7, "seven marks are no heading"
    RUBS  "a # b", 4, "a #b", 3, "nor is a # behind a word"
    RUBS  "```\n# a\n```", 6, "```\n#a\n```", 5, "in a code block # is a character"
    RUBS  "a\n\n    # b", 9, "a\n\n    #b", 8, "in one with a margin too"
    RUBS  "- # a", 4, "- a", 2, "a heading in an item"
    RUBS  "- # a", 2, "# a", 0, "and the item around it"
    RUBS  "> # a", 4, "> a", 2, "a heading in a quote"
    RUBS  "> a", 2, "a", 0, "Backspace at the start of a quote ends it"
    RUBS  "> > a", 4, "> a", 2, "one level at a time"
    RUBS  ">> a", 3, ">a", 1, "without a blank between them"
    RUBS  ">>a", 2, ">a", 1, "or behind them"
    RUBS  "> a\n> \n> b", 6, "> a\n\n> b", 4, "on an empty line of it"
    RUBS  "> - a", 2, "- a", 0, "a list in a quote"
    RUBS  "> - a", 4, "> a", 2, "the marker goes first"
    RUBS  ">   a", 4, ">  a", 3, "more blanks go one by one"
    RUBS  "> a b", 4, "> ab", 3, "behind a word it is a plain key"
    RUBS  "a > b", 4, "a >b", 3, "a > in the text"
    RUBS  "```\n> a\n```", 6, "```\n>a\n```", 5, "a > in a code block"
    RUBS  "> ```\n> a\n> ```", 8, "> ```\n>a\n> ```", 7, "a code block in a quote keeps its marks"
    RUBS  "\360\237\230\200\n\n> \303\251", 6, "\360\237\230\200\n\n\303\251", 4, "behind an emoji"
    RUBS  "<pre>\n# a\n</pre>", 8, "<pre>\n#a\n</pre>", 7, "a # in HTML"
    RUBS  "<!--\n# a\n-->", 7, "<!--\n#a\n-->", 6, "in a comment"
    RUBS  "<div\n  class=\"x\"\n> a</div>", 19, "<div\n  class=\"x\"\n>a</div>", 18, "the end of a tag"
    RUBS  "- > a", 4, "- a", 2, "a quote in an item"
    RUBS  "- > > a", 6, "- > a", 4, "one level of it"
    RUBS  "- >  a", 5, "- > a", 4, "and its blanks one by one"
    START "x\n\n## Two", 6, 0
    ldr   x0, [x28, #G_TV]
    selr  x2, "deleteBackward:"
    msg   "doCommandBySelector:"
    bl    turn
    UNDO  "undo"
    TEXT_IS "x\n\n## Two"
    mov   w0, w20
    CHECK "one undo brings the marks back"

    KEYED "insertTab:", "a word b", 2, 4, "  a word b", 4, 4, "Tab does not take the place of selected words"
    KEYED "insertBacktab:", "  a word b", 4, 4, "a word b", 2, 4, "Shift+Tab takes them back"
    KEYED "insertTab:", "```\nab\n```", 4, 2, "```\n  ab\n```", 6, 2, "in a code block too"

    KEYED "insertTab:", "a\n    \nb", 2, 4, "a\n\t\nb", 3, 0, "selected blanks alone become a tab"
    KEYED "insertBacktab:", "abc", 0, 3, "abc", 0, 3, "Shift+Tab with no margin changes nothing"
    PASTE "www.info@x.io", "a word b", 2, 4, 1, "a [word](mailto:www.info@x.io) b", 30, "a mail address that starts with www"
    PASTE "www.x.io/a", "a word b", 2, 4, 1, "a [word](https://www.x.io/a) b", 28, "a pasted www address makes a link"
    PASTE " WWW.x.io ", "a word b", 2, 4, 1, "a [word](https://WWW.x.io) b", 26, "in capitals, with blanks around it"
    PASTE "www.x.io/(a)", "a word b", 2, 4, 1, "a [word](<https://www.x.io/(a)>) b", 32, "with parentheses"
    PASTE "www.x", "a word b", 2, 4, 0, "a word b", 0, "www.x is none"
    PASTE "www..x", "a word b", 2, 4, 0, "a word b", 0, "nor is www..x"
    PASTE "www.x.", "a word b", 2, 4, 0, "a word b", 0, "nor www.x."
    PASTE "www.x.io is good", "a word b", 2, 4, 0, "a word b", 0, "nor words that start with one"
    PASTE "https://x.io", "a www.x.io b", 2, 8, 0, "a www.x.io b", 0, "one over another is a plain paste"
    ACT   "insertLink:", "www.x.io", 0, 8, "[](https://www.x.io)", 1, 0, "Cmd+K on one puts it in its place"

    ACT   "deleteLine:", "abc\ndefg\nhijk", 7, 0, "abc\nhijk", 7, 0, "Delete Line keeps the column"
    ACT   "deleteLine:", "abcd\nef", 4, 0, "ef", 2, 0, "a shorter line: its end"
    ACT   "deleteLine:", "abcd\nefgh", 7, 0, "abcd", 2, 0, "the last line: the column in the one above"
    ACT   "deleteLine:", "ab\n\360\237\230\200c", 1, 0, "\360\237\230\200c", 0, 0, "never inside an emoji"
    ACT   "deleteLine:", "\303\251\303\251\303\251\nabc\nxyz", 6, 0, "\303\251\303\251\303\251\nxyz", 6, 0, "characters, not bytes"
    ACT   "deleteLine:", "abc\n", 2, 0, "", 0, 0, "nothing is left"

    START "", 0, 0                       // was there already: these must stay
    mov   w0, #F_QUOTE
    bl    app_format
    bl    turn
    TEXT_IS "> "
    AT    2, 0
    cstr  x0, "a"
    bl    type
    TEXT_IS "> a"
    mov   w0, w20
    CHECK "Quote on an empty line: the words come behind the mark"
    START "# one\n\none", 0, 0
    DO    "findShow:"
    FIELD G_FFIELD, "one"
    ldr   x0, [x28, #G_WIN]
    ldr   x2, [x28, #G_TABLE]
    msg   "makeFirstResponder:"
    AT    2, 3
    DO    "findNext:"
    AT    7, 3
    DO    "findPrevious:"
    AT    2, 3
    bl    m_done
    mov   w0, w20
    CHECK "Find Next works from the outline"
    RETN

.macro LAYS text, from, at, len, did, want, now, name // paste of lines
    BYTES x0, x1, "\from"
    bl    load
    bl    app_flush
    mov   x0, #\at
    mov   x1, #\len
    bl    select
    cstr  x0, "\text"
    bl    lay
    cmp   w0, #\did
    cset  w20, eq
    TEXT_IS "\want"
    AT    \now, (\len * (1 - \did))
    mov   w0, w20
    CHECK "\name"
.endm
FN lay                                   // (x0 C string) -> w0 what q_paste_block says
    bl    nsc
    mov   x19, x0
    ldr   x0, [x28, #G_BOARD]
    msg   "clearContents"
    ldr   x0, [x28, #G_BOARD]
    mov   x2, x19
    ext   x3, _NSPasteboardTypeString
    msg   "setString:forType:"
    ldr   x0, [x28, #G_BOARD]
    bl    q_paste_block
    mov   w19, w0
    bl    turn
    mov   w0, w19
    RETN
FN round12, 64
    LAYS  "b\nc", "> a ", 4, 0, 1, "> a b\n> c", 9, "lines pasted into a quote get its mark"
    LAYS  "b\r\nc\rd", "> > a", 5, 0, 1, "> > ab\n> > c\n> > d", 18, "all marks, and plain line ends"
    LAYS  "b\n\nc\n", "> \nz", 2, 0, 1, "> b\n> \n> c\n> \nz", 13, "empty lines too"
    LAYS  "x\ny", "> a word", 4, 4, 1, "> a x\n> y", 9, "over selected words"
    LAYS  "b", "> a", 3, 0, 0, "> a", 3, "one line is a plain paste"
    LAYS  "b\n> c", "> a", 3, 0, 0, "> a", 3, "a quote in a quote too"
    LAYS  "b\nc", "a", 1, 0, 0, "a", 1, "and lines in plain text"
    LAYS  "b\nc", "> a", 0, 0, 0, "> a", 0, "and in front of the mark"
    LAYS  "b\nc", "- a", 3, 0, 0, "- a", 3, "and in an item"
    LAYS  "b\nc", "```\n> a\n```", 7, 0, 0, "```\n> a\n```", 7, "and in a code block"
    LAYS  "b\nc", "> - a", 5, 0, 1, "> - ab\n> c", 10, "a list in a quote"
    LAYS  "- a\n- b\n", "- ", 2, 0, 1, "- a\n- b", 7, "a list pasted into an empty item takes its place"
    LAYS  "1. a\n2. b", "x\n\n- [ ] \nz", 9, 0, 1, "x\n\n1. a\n2. b\nz", 12, "of a to-do too"
    LAYS  "- a\n  - b", "- x\n  - ", 8, 0, 1, "- x\n  - a\n    - b", 17, "with the margin of the item"
    LAYS  "- a\n- b", "> - ", 4, 0, 1, "> - a\n> - b", 11, "in a quote"
    LAYS  "- a", "- ", 2, 0, 1, "- a", 3, "one item"
    LAYS  "- a\n- b", "- x", 3, 0, 0, "- x", 3, "not into an item with words"
    LAYS  "a\nb", "- ", 2, 0, 0, "- ", 2, "nor words into an empty item"
    LAYS  "-a", "- ", 2, 0, 0, "- ", 2, "-a is no item"
    LAYS  "- \303\251\n- \360\237\230\200", "\303\251\n\n- ", 5, 0, 1, "\303\251\n\n- \303\251\n- \360\237\230\200", 11, "characters of more bytes"
    LAYS  "- a\n> - b", "> - ", 4, 0, 0, "> - ", 4, "a list that has the marks of a quote"
    LAYS  "b\nc", "> ```\n> a\n> ```", 9, 0, 1, "> ```\n> ab\n> c\n> ```", 14, "code in a quote"
    LAYS  "- a\n- b", "- ", 2, 0, 1, "- a\n- b", 7, "once more"
    UNDO  "undo"
    TEXT_IS "- "
    mov   w0, w20
    CHECK "one undo takes it back"

    KEYED "moveToLeftEndOfLine:", "- one two", 7, 0, "- one two", 2, 0, "Cmd+Left in an item goes to its first word"
    KEYED "moveToLeftEndOfLine:", "- one two", 2, 0, "- one two", 0, 0, "from there to the start of the line"
    KEYED "moveToLeftEndOfLine:", "x\n1. [ ] a\n2. [x] one", 21, 0, "x\n1. [ ] a\n2. [x] one", 18, 0, "behind the box of a to-do"
    KEYED "moveToLeftEndOfLine:", "> > \303\251 b", 6, 0, "> > \303\251 b", 4, 0, "in a quote"
    KEYED "moveToLeftEndOfLine:", "one two", 5, 0, "one two", 0, 0, "in plain text to the start"
    KEYED "moveToLeftEndOfLine:", "```\n- a b\n```", 8, 0, "```\n- a b\n```", 4, 0, "in code too"
    KEYED "deleteToBeginningOfLine:", "- one two", 6, 0, "- two", 2, 0, "Cmd+Backspace in an item leaves the marker"
    KEYED "deleteToBeginningOfLine:", "- two", 2, 0, "two", 0, 0, "a second one takes it"
    KEYED "deleteToBeginningOfLine:", "a\n> one", 7, 0, "a\n> ", 4, 0, "in a quote it leaves the mark"
    KEYED "deleteToBeginningOfLine:", "a\none two", 6, 0, "a\ntwo", 2, 0, "in plain text all goes"
    UNDO  "undo"
    mov   w20, #1
    TEXT_IS "a\none two"
    mov   w0, w20
    CHECK "undo"
    START "- a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a b", 700, 0         // an item of many lines on the screen
    ldr   x0, [x28, #G_TV]
    selr  x2, "moveToLeftEndOfLine:"
    msg   "doCommandBySelector:"
    ldr   x0, [x28, #G_TV]
    msg   "selectedRange"
    cmp   x0, #500
    mov   x9, #700
    ccmp  x0, x9, #2, hi
    csel  w20, w20, wzr, lo
    mov   x0, #20
    mov   x1, #0
    bl    select
    ldr   x0, [x28, #G_TV]
    selr  x2, "moveToLeftEndOfLine:"
    msg   "doCommandBySelector:"
    AT    2, 0
    mov   w0, w20
    CHECK "in a long item the key goes to the start of the line on the screen"
    ldr   x0, [x28, #G_TV]
    selr  x2, "moveToRightEndOfLine:"
    msg   "doCommandBySelector:"
    ldr   x0, [x28, #G_TV]
    msg   "selectedRange"
    cmp   x0, #20
    cset  w20, hi
    ldr   x0, [x28, #G_TV]
    selr  x2, "deleteToBeginningOfLine:"
    msg   "doCommandBySelector:"
    AT    2, 0
    mov   w0, w20
    CHECK "from the right end of its first line on the screen the marker stays"
    KEYED "moveToLeftEndOfLine:", "- \327\251\327\234\327\225\327\235 \327\251\327\234\327\225\327\235", 6, 0, "- \327\251\327\234\327\225\327\235 \327\251\327\234\327\225\327\235", 11, 0, "Hebrew words end at the left"
    KEYED "deleteWordBackward:", "one\n- two", 6, 0, "one\ntwo", 4, 0, "Option+Backspace behind a marker takes only the marker"
    KEYED "deleteWordBackward:", "one\n- two", 9, 0, "one\n- ", 6, 0, "behind a word the word"

    START "ab\ncd\nef", 0, 0
    cstr  x0, "my file2.md:2:2: error: x"
    bl    l_to
    and   w20, w20, w0
    AT    4, 0
    cstr  x0, "/a/b.c:3"
    bl    l_to
    and   w20, w20, w0
    AT    6, 0
    cstr  x0, "a:2: words"
    bl    l_to
    and   w20, w20, w0
    AT    3, 0
    cstr  x0, "1:2x"
    bl    l_to
    cmp   w0, #0
    csel  w20, w20, wzr, eq
    cstr  x0, "L12:2"
    bl    l_to
    cmp   w0, #0
    csel  w20, w20, wzr, eq
    cstr  x0, "line 1:2"
    bl    l_to
    cmp   w0, #0
    csel  w20, w20, wzr, eq
    cstr  x0, "3:see 10:30"
    bl    l_to
    and   w20, w20, w0
    AT    6, 0
    cstr  x0, "Makefile:2"
    bl    l_to
    and   w20, w20, w0
    AT    3, 0
    cstr  x0, "words"
    bl    l_to
    cmp   w0, #0
    csel  w20, w20, wzr, eq
    cstr  x0, "a:123456789012345678901234567890123456"
    bl    l_to
    cmp   w0, #0
    csel  w20, w20, wzr, eq
    AT    3, 0
    mov   w0, w20
    CHECK "Go to Line reads name:line:column"
    ldr   x0, [x28, #G_SLEFT]
    msg   "gestureRecognizers"
    msg   "firstObject"
    msg   "action"
    selr  x9, "statusClick:"
    cmp   x0, x9
    cset  w0, eq
    CHECK "a click on the line number is wired to Go to Line"
    RETN

FN round13, 64
    KEYED "moveToBeginningOfParagraph:", "- one two", 7, 0, "- one two", 2, 0, "Control+A in an item goes to its first word"
    KEYED "moveToBeginningOfParagraph:", "- one two", 2, 0, "- one two", 0, 0, "from there to the start"
    KEYED "moveToBeginningOfParagraph:", "- one two", 1, 0, "- one two", 0, 0, "and from inside the marker"
    KEYED "moveToBeginningOfParagraph:", "one two", 5, 0, "one two", 0, 0, "in plain text to the start at once"
    KEYED "moveToBeginningOfParagraph:", "> 1. [ ] one", 12, 0, "> 1. [ ] one", 9, 0, "behind quote mark, number and box"
    START "- a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a a b", 1100, 0
    ldr   x0, [x28, #G_TV]
    selr  x2, "moveToBeginningOfParagraph:"
    msg   "doCommandBySelector:"
    AT    2, 0
    mov   w0, w20
    CHECK "from any line of a long item on the screen"
    KEYED "moveToLeftEndOfLineAndModifySelection:", "- one two", 6, 0, "- one two", 2, 4, "Cmd+Shift+Left selects up to the first word"
    KEYED "moveToLeftEndOfLineAndModifySelection:", "- one two", 6, 3, "- one two", 2, 7, "a selection grows up to it"
    KEYED "moveToLeftEndOfLineAndModifySelection:", "- one two", 2, 4, "- one two", 0, 6, "from there with the marker"
    KEYED "moveToLeftEndOfLineAndModifySelection:", "one two", 4, 3, "one two", 0, 7, "in plain text to the start"
    KEYED "moveToLeftEndOfLineAndModifySelection:", "a\n> - [x] one", 13, 0, "a\n> - [x] one", 10, 3, "behind all marks"
    KEYED "moveToBeginningOfParagraphAndModifySelection:", "- one two", 6, 0, "- one two", 2, 4, "Control+Shift+A does the same"
    KEYED "moveToLeftEndOfLineAndModifySelection:", "```\n- a b\n```", 9, 0, "```\n- a b\n```", 4, 5, "in code to the start"
    START "- one two", 6, 0
    ldr   x0, [x28, #G_TV]
    selr  x2, "moveToLeftEndOfLineAndModifySelection:"
    msg   "doCommandBySelector:"
    ldr   x0, [x28, #G_TV]
    selr  x2, "moveRightAndModifySelection:"
    msg   "doCommandBySelector:"
    AT    3, 3
    mov   w0, w20
    CHECK "Shift+Right afterwards moves the left end"

    ACT   "toggleTask:", "- a b", 4, 0, "- [ ] a b", 8, 0, "Cmd+Return on a bullet gives it a box"
    ACT   "toggleTask:", "- [ ] a b", 8, 0, "- [x] a b", 8, 0, "the next one marks it as done"
    ACT   "toggleTask:", "- a\n\n  - \303\251\n1. c\nd\n", 0, 16, "- [ ] a\n\n  - [ ] \303\251\n1. [ ] c\nd\n", 0, 28, "each selected item, no other line"
    ACT   "toggleTask:", "> * a b", 4, 1, "> * [ ] a b", 8, 1, "in a quote; the selection stays on its words"
    ACT   "toggleTask:", "- ", 2, 0, "- [ ] ", 6, 0, "an empty item, ready for the words"
    ACT   "toggleTask:", "- a\n- [ ] b", 0, 11, "- a\n- [x] b", 0, 11, "with a box among them only the boxes change"
    ACT   "toggleTask:", "a b", 1, 0, "a b", 1, 0, "a plain line stays"
    ACT   "toggleTask:", "The year was\n1986. It rained", 15, 0, "The year was\n1986. It rained", 15, 0, "a number in a paragraph is no item"
    ACT   "toggleTask:", "```\n- a\n```", 5, 0, "```\n- a\n```", 5, 0, "code stays"
    ACT   "toggleTask:", "- a\n- b\n", 1, 0, "- [ ] a\n- b\n", 1, 0, "the caret in front of the box stays there"
    ACT   "toggleTask:", "x\n- a\n- b", 3, 6, "x\n- [ ] a\n- [ ] b", 3, 14, "the last line has no line end"
    UNDO  "undo"
    mov   w20, #1
    TEXT_IS "x\n- a\n- b"
    mov   w0, w20
    CHECK "one undo takes all boxes back"

    ACT   "joinLines:", "- a\n- b\n- c", 0, 11, "- a b c", 5, 0, "Join takes the markers of the items that are joined"
    ACT   "joinLines:", "- [ ] a\n  - [x] b", 6, 0, "- [ ] a b", 7, 0, "with the box, a nested one too"
    ACT   "joinLines:", "1. a\n2. b", 3, 0, "1. a b", 4, 0, "numbers"
    ACT   "joinLines:", "- a\n  14. b", 2, 0, "- a 14. b", 3, 0, "a number in the text of an item stays"
    ACT   "joinLines:", "born in\n1986. b", 2, 0, "born in 1986. b", 7, 0, "and one in a paragraph"
    ACT   "joinLines:", "a\n- b", 0, 0, "a b", 1, 0, "a plain line takes the words of the item"
    ACT   "joinLines:", "## a\n## b", 3, 0, "## a b", 4, 0, "the # of a heading goes"
    ACT   "joinLines:", "a\n#b", 0, 0, "a #b", 1, 0, "a tag stays"
    ACT   "joinLines:", "```\na\n# b\n```", 4, 0, "```\na # b\n```", 5, 0, "in code all signs stay"
    ACT   "joinLines:", "> - a\n> - b", 4, 0, "> - a b", 5, 0, "items in a quote"
    ACT   "joinLines:", "- a\n- \n- b", 0, 10, "- a b", 3, 0, "an empty item gives no blank"
    ACT   "joinLines:", "- a\n- - -\nb", 2, 0, "- a - - -\nb", 3, 0, "a line of dashes is no item"
    ACT   "joinLines:", "- a\n- -b", 2, 0, "- a -b", 3, 0, "only the marker goes"
    KEYED "moveToBeginningOfParagraphAndModifySelection:", "- \327\251\327\234\327\225\327\235", 6, 0, "- \327\251\327\234\327\225\327\235", 2, 4, "Hebrew words too"
    KEYED "moveToBeginningOfParagraphAndModifySelection:", "- one\n- \327\251\327\234\327\225\327\235 \327\251\327\234\327\225\327\235\n- z", 12, 0, "- one\n- \327\251\327\234\327\225\327\235 \327\251\327\234\327\225\327\235\n- z", 8, 4, "and in the second item"
    ACT   "joinLines:", "- a\n  1. b\n  2. c", 0, 16, "- a b c", 5, 0, "numbers of a nested list go"
    ACT   "joinLines:", " 9. a\n10. b", 2, 0, " 9. a b", 5, 0, "numbers of two widths"
    ACT   "joinLines:", "a\n```sh\n# c\n- d\n```", 0, 21, "a ```sh # c - d ```", 15, 0, "code below the first line keeps its signs"
    ACT   "joinLines:", "\n- b\n- c", 0, 8, "- b c", 3, 0, "an empty first line"
    ACT   "joinLines:", "- a\n  b\n- c", 7, 0, "- a\n  b c", 7, 0, "from the second line of an item"
    ACT   "joinLines:", "- a\n-\n- b", 0, 9, "- a b", 3, 0, "a bare marker goes"
    ACT   "joinLines:", "a\n#\tb", 0, 0, "a b", 1, 0, "a tab behind the #"
    ACT   "toggleTask:", "a | b\n--|--\n2. c | d", 14, 0, "a | b\n--|--\n2. c | d", 14, 0, "a number in a table is no item"

.macro GROWS from, at, len, now, nowlen, name
    START "\from", \at, \len
    ldr   x0, [x28, #G_TV]
    mov   x2, #0
    msg   "selectParagraph:"
    AT    \now, \nowlen
    mov   w0, w20
    CHECK "\name"
.endm
    GROWS "ab\ncd\nef", 1, 0, 0, 3, "Select Line takes the line"
    GROWS "ab\ncd\nef", 0, 3, 0, 6, "the same key again adds the next one"
    GROWS "ab\ncd\nef", 0, 6, 0, 8, "up to the last"
    GROWS "ab\ncd\nef", 0, 8, 0, 8, "and no more"
    GROWS "ab\ncd\nef", 0, 2, 0, 3, "words that are selected become their line first"
    GROWS "ab\n\nef", 0, 3, 0, 4, "an empty line is a line"
    GROWS "", 0, 0, 0, 0, "an empty text"

.macro FOOT from, len, text, name
    START "\from", 0, \len
    ldr   x0, [x28, #G_SLEFT]
    ns    x1, "\text"
    bl    says
    CHECK "\name"
.endm
    FOOT  "ab\ncd\nef", 5, "(5 selected in 2 lines)", "the status line counts the selected lines"
    FOOT  "ab\ncd\nef", 3, "(3 selected)", "a line with its end is one line"
    FOOT  "ab\ncd\nef", 8, "in 3 lines)", "all three"
    FOOT  "ab\ncd\nef", 1, "(1 selected)", "one character"

    ldr   x0, [x28, #G_APP]
    msg   "mainMenu"
    mov   x2, #2
    msg   "itemAtIndex:"
    msg   "submenu"
    mov   x19, x0
    ns    x2, "Paste and Match Style"
    msg   "itemWithTitle:"
    msg   "action"
    selr  x9, "pasteAsPlainText:"
    cmp   x0, x9
    cset  w20, eq
    mov   x0, x19
    ns    x2, "Delete"
    msg   "itemWithTitle:"
    msg   "action"
    selr  x9, "delete:"
    cmp   x0, x9
    csel  w20, w20, wzr, eq
    ldr   x0, [x28, #G_TV]               // its paste is not taken for typed text
    selr  x2, "pasteAsPlainText:"
    msg   "methodForSelector:"
    LA    x9, q_read
    cmp   x0, x9
    csel  w0, w20, wzr, eq
    CHECK "Edit has Delete and Paste and Match Style"
    RETN

// enabled(x0 selector) -> w0 1 if a menu item with that action is on
FN enabled
    mov   x19, x0
    cls   x0, NSMenuItem
    bl    _objc_opt_new
    mov   x20, x0
    mov   x2, x19
    msg   "setAction:"
    ldr   x0, [x28, #G_CTL]
    mov   x2, x20
    msg   "validateMenuItem:"
    and   w19, w0, #1
    mov   x0, x20
    bl    _objc_release
    mov   w0, w19
    RETN

FN kinds
    mov   w20, #1
    OPEN  "k.json", "{}\n"
    KIND  FT_JSON
    OPEN  "k.svg", "<a/>\n"
    KIND  FT_XML
    OPEN  "k.HTM", "<p>a</p>\n"
    KIND  FT_HTML
    OPEN  "k.tsv", "a\tb\n"
    KIND  FT_CSV
    OPEN  "k.log", "# a\n"
    KIND  FT_TEXT
    OPEN  "k.md", "# a\n"
    KIND  FT_MD
    OPEN  "noname", " {\"a\": 1}\n"
    KIND  FT_JSON
    mov   w0, w20
    CHECK "the kind follows the name, else the first bytes"

    selr  x0, "treeView:"                // the file is JSON, the source shows
    bl    enabled
    mov   w20, w0
    selr  x0, "treeOpen:"
    bl    enabled
    bic   w20, w20, w0
    OPEN  "k.md", "# a\n"
    selr  x0, "treeView:"
    bl    enabled
    bic   w20, w20, w0
    mov   w0, w20
    CHECK "Structure is on for JSON, not for Markdown; Open All only in the tree"

    OPEN  "k.json", "{\"k\": \"s\\n\", \"n\": 12, \"t\": true}"
    BYTES x0, x1, "\1\2\2\2\1\0\3\3\7\7\3\1\0\2\2\2\1\0\4\4\1\0\2\2\2\1\0\5\5\5\5\1"
    bl    styles_are
    mov   w20, w0
    bl    looks
    and   w20, w20, w0
    ldr   x9, [x28, #G_NTOC]
    cmp   x9, #3
    csel  w20, w20, wzr, eq
    mov   x2, #0
    bl    fontat
    msg   "isFixedPitch"
    and   w20, w20, w0
    ldr   x0, [x28, #G_SRIGHT]
    ns    x1, "JSON"
    bl    says
    and   w0, w0, w20
    CHECK "json: classes become colours in the mono font, keys are the outline, the status line names the kind"
    mov   w20, #1
    HUE   0, 0x6a7079
    HUE   1, 0x0b62bf
    HUE   6, 0x2c7440
    HUE   8, 0x0c747c
    HUE   18, 0xb0560f
    HUE   27, 0x7d46a3
    OPEN  "k.json", "[oops]"
    HUE   1, 0xc4221f
    ldr   x0, [x28, #G_ST]
    ext   x2, _NSUnderlineStyleAttributeName
    mov   x3, #1
    mov   x4, #0
    msg   "attribute:atIndex:effectiveRange:"
    msg   "integerValue"
    cmp   x0, #0
    csel  w0, w20, wzr, ne
    CHECK "json: each class has its own colour, an error is red with a line under it"
    OPEN  "k.json", "{\"k\": \"s\\n\", \"n\": 12, \"t\": true}"

    mov   x0, #0                         // a quote at the start turns all that follows
    mov   x1, #0
    bl    select
    cstr  x0, "\""
    bl    type
    bl    looks
    mov   w20, w0
    ldr   x9, [x28, #G_CUR]
    ldrb  w9, [x9, #1]
    cmp   w9, #X_PUNCT
    csel  w20, w20, wzr, ne
    UNDO  "undo"
    bl    looks
    and   w20, w20, w0
    IS    G_EDITED, 0
    mov   w0, w20
    CHECK "json: an edit colours the text again, undo too"

    mov   x0, #1
    mov   x1, #3
    bl    select
    mov   w0, #F_BOLD
    bl    app_format
    ns    x0, "b"
    bl    command
    selr  x0, "format:"
    bl    enabled
    mov   w21, w0
    mov   w20, #1
    TEXT_IS "{\"k\": \"s\\n\", \"n\": 12, \"t\": true}"
    IS    G_EDITED, 0
    cmp   w21, #0
    csel  w20, w20, wzr, eq
    mov   x0, #1
    mov   x1, #3
    bl    at
    and   w0, w0, w20
    CHECK "json: format does nothing, Cmd+B is off"

    // one text through three kinds by Save As
    OPEN  "k.json", "# T\n\n    code `x`\n"
    bl    looks
    mov   w20, w0
    cstr  x0, "k2.md"
    bl    path
    bl    app_save_to
    and   w20, w20, w0
    KIND  FT_MD
    bl    looks
    and   w20, w20, w0
    BYTES x0, x1, "\51\11\11"            // dim bold heading, heading
    bl    styles_are
    and   w20, w20, w0
    ldr   x9, [x28, #G_NTOC]
    cmp   x9, #1
    csel  w20, w20, wzr, eq
    bl    side
    and   w20, w20, w0
    mov   w0, w20
    CHECK "Save As json to markdown: heading fonts and headings appear"
    bl    save_name
    ns    x2, "k2.md"
    msg   "isEqualToString:"
    and   w0, w0, #1
    CHECK "Save As suggests the name that the document has"
    cstr  x0, "k3.txt"
    bl    path
    LA    x9, T_
    str   x0, [x9, #T_K]
    bl    app_save_to
    mov   w20, w0
    KIND  FT_TEXT
    bl    looks
    and   w20, w20, w0
    BYTES x0, x1, "\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0"
    bl    styles_are
    and   w20, w20, w0
    ldr   x9, [x28, #G_NTOC]
    cmp   x9, #0
    csel  w20, w20, wzr, eq
    bl    side
    cmp   w0, #0
    csel  w20, w20, wzr, eq
    FILE_IS "# T\n\n    code `x`\n"
    mov   w0, w20
    CHECK "Save As markdown to text: nothing of the old look stays, the outline goes, the bytes are the same"

    // the outline pane
    mov   w20, #1
    OPEN  "k.json", "{\"a\": 1}"
    bl    side
    and   w20, w20, w0
    OPEN  "k.txt", "a"
    bl    side
    cmp   w0, #0
    csel  w20, w20, wzr, eq
    ldr   x0, [x28, #G_CTL]
    mov   x2, #0
    msg   "toggleOutline:"               // on for this text
    bl    side
    and   w20, w20, w0
    ldr   x0, [x28, #G_NOHEAD]
    ns    x1, "No outline"
    bl    says
    and   w20, w20, w0
    OPEN  "k.json", "{\"a\": 1}"
    ldr   x0, [x28, #G_CTL]
    mov   x2, #0
    msg   "toggleOutline:"               // off by the user
    OPEN  "k.txt", "a"
    OPEN  "k.md", "# a"
    bl    side
    cmp   w0, #0
    csel  w20, w20, wzr, eq
    ldr   x0, [x28, #G_CTL]
    mov   x2, #0
    msg   "toggleOutline:"
    OPEN  "k.xml", "<a/>"
    bl    side
    and   w0, w0, w20
    CHECK "text hides the outline, the next kind shows it, the user's choice stays"

    ldr   x19, [x28, #G_MAX]
    mov   x9, #8
    str   x9, [x28, #G_MAX]
    OPEN  "k.json", "{\"abc\": 12345}"
    bl    looks
    mov   w20, w0
    ldr   x9, [x28, #G_NTOC]
    cmp   x9, #0
    csel  w20, w20, wzr, eq
    str   x19, [x28, #G_MAX]
    BYTES x0, x1, "\0\0\0\0\0\0\0\0\0\0\0\0\0\0"
    bl    styles_are
    and   w0, w0, w20
    CHECK "json beyond the limit stays plain"

    OPEN  "k.json", ""
    cstr  x0, "[1]"
    bl    type
    bl    looks
    mov   w20, w0
    ldr   x0, [x28, #G_ST]
    msg   "length"
    cmp   x0, #3
    csel  w20, w20, wzr, eq
    bl    app_save
    FILE_IS "[1]"
    mov   w0, w20
    CHECK "empty json: type, colours, save"
    RETN

FN reader
    OPEN  "k.csv", "a,b\r\n1,2\r\n"
    mov   w20, #1
    IS    G_READER, 1
    bl    side
    cmp   w0, #0
    csel  w20, w20, wzr, eq
    OPEN  "k.html", "<h1>a</h1>\n"
    IS    G_READER, 1
    OPEN  "k.json", "{\"a\": 1}"
    IS    G_READER, 0
    OPEN  "k.md", "# a"
    IS    G_READER, 0
    mov   w9, #1
    str   w9, [x28, #G_VIEWPREF]
    OPEN  "k.csv", "a,b\n"
    IS    G_READER, 0
    mov   w9, #2
    str   w9, [x28, #G_VIEWPREF]
    OPEN  "k.json", "{\"a\": 1}"
    IS    G_READER, 1
    OPEN  "k.txt", "a"
    IS    G_READER, 0
    str   wzr, [x28, #G_VIEWPREF]
    mov   w0, w20
    CHECK "html and csv open in the reader view, others in the source, MEDIT_VIEW decides over that"

    OPEN  "k.json", "{\"a\": 1, \"b\": 2}"
    bl    chord
    mov   w20, w0
    IS    G_READER, 1
    ldr   x0, [x28, #G_VBTN]
    msg   "title"
    ns    x2, "Show Source"
    msg   "isEqualToString:"
    and   w20, w20, w0
    ldr   x0, [x28, #G_SLEFT]
    ns    x1, "read only"
    bl    says
    and   w20, w20, w0
    bl    chord
    and   w20, w20, w0
    IS    G_READER, 0
    ldr   x0, [x28, #G_WIN]
    msg   "firstResponder"
    ldr   x9, [x28, #G_TV]
    cmp   x0, x9
    csel  w20, w20, wzr, eq
    ldr   x0, [x28, #G_VBTN]             // the button does the same
    mov   x2, #0
    msg   "performClick:"
    IS    G_READER, 1
    bl    app_unread                     // a row of the outline
    mov   x0, #1
    bl    app_jump
    mov   x0, #9
    mov   x1, #0
    bl    at
    and   w20, w20, w0
    OPEN  "k.md", "# a"
    bl    chord
    IS    G_READER, 0
    selr  x0, "readerView:"
    bl    enabled
    cmp   w0, #0
    csel  w20, w20, wzr, eq
    selr  x0, "format:"
    bl    enabled
    and   w20, w20, w0
    ldr   x0, [x28, #G_VBTN]
    msg   "isHidden"
    and   w0, w0, w20
    CHECK "Cmd+Shift+V and the button switch the view, an outline row moves the caret, markdown has one view"

    mov   w9, #2
    str   w9, [x28, #G_VIEWPREF]
    OPEN  "k.json", "{\"BROKEN\": oops}"
    str   wzr, [x28, #G_VIEWPREF]
    mov   w20, #1
    IS    G_READER, 0
    IS    G_ASKED, 0
    ldr   x0, [x28, #G_SLEFT]
    ns    x1, "No reader view: "
    bl    says
    and   w20, w20, w0
    mov   x0, #0
    mov   x1, #0
    bl    select
    cstr  x0, " "
    bl    type
    TEXT_IS " {\"BROKEN\": oops}"
    ldr   x0, [x28, #G_SLEFT]
    ns    x1, "Line 1, Column 2"
    bl    says
    and   w0, w0, w20
    CHECK "text that is not well formed: the source stays open and the status line says why"
    RETN

// attack(): every way to change the document that the hidden text view knows
FN attack
    cstr  x0, "x"
    bl    insert
    ldr   x0, [x28, #G_TV]
    mov   x2, #0
    msg   "selectAll:"
    ldr   x0, [x28, #G_TV]
    mov   x2, #0
    msg   "deleteBackward:"
    ldr   x0, [x28, #G_TV]
    mov   x2, #0
    msg   "insertNewline:"
    cls   x0, NSPasteboard               // not the user's clipboard
    msg   "pasteboardWithUniqueName"
    mov   x19, x0
    msg   "clearContents"
    mov   x0, x19
    ns    x2, "pasted"
    ext   x3, _NSPasteboardTypeString
    msg   "setString:forType:"
    ldr   x0, [x28, #G_TV]
    mov   x2, x19
    msg   "readSelectionFromPasteboard:"
    mov   x0, x19
    msg   "releaseGlobally"
    mov   w0, #F_BOLD
    bl    app_format
    mov   w0, #F_H1
    bl    app_format
    ldr   x0, [x28, #G_WIN]              // what the menu's Undo and Redo reach in the end
    selr  x2, "undo:"
    mov   x3, #0
    msg   "tryToPerform:with:"
    ldr   x0, [x28, #G_WIN]
    selr  x2, "redo:"
    mov   x3, #0
    msg   "tryToPerform:with:"
    ldr   x0, [x28, #G_WIN]
    msg   "undoManager"
    msg   "undo"
    bl    m_find                         // the find of the reader view, not the bar
    bl    turn
    RETN

// ================================================================ long lines, titles, narrow window, three old faults

// longest_ok() -> w0 1 if longest() agrees with a simple count for all lengths to 200 and LFs at changing places
FN longest_ok, 256
    mov   w20, #1
    mov   x21, #0                        // length
1:  mov   x9, #0                         // LF where a small generator says so, also behind the end
    mov   x10, x21
    mov   x11, #0                        // this line
    mov   x22, #0                        // longest
2:  mov   w12, #109
    madd  w10, w10, w12, w12
    ubfx  w13, w10, #3, #5
    mov   w14, #10
    mov   w15, #'a'
    cmp   w13, #0
    csel  w14, w14, w15, eq
    strb  w14, [sp, x9]
    cmp   x9, x21
    b.hs  3f
    add   x11, x11, #1
    cmp   w14, #10
    csel  x11, x11, xzr, ne
    cmp   x11, x22
    csel  x22, x11, x22, hi
3:  add   x9, x9, #1
    cmp   x9, #256
    b.lo  2b
    mov   x0, sp
    mov   x1, x21
    bl    longest
    cmp   x0, x22
    csel  w20, w20, wzr, eq
    add   x21, x21, #1
    cmp   x21, #200
    b.ls  1b
    mov   w0, w20
    RETN

// open_long(x0 end of the text): a JSON file with one line of 150000 bytes and that end, opened
.set LONG, 150000
FN open_long
    mov   x20, x0
    ldr   x0, =LONG + 64
    bl    _malloc
    mov   x19, x0
    mov   w1, #'a'
    ldr   x2, =LONG
    bl    _memset
    mov   w9, #0x225b                    // ["
    strh  w9, [x19]
    ldr   x9, =LONG
    add   x0, x19, x9
    mov   x1, x20
    bl    _strcpy
    mov   x0, x19
    bl    _strlen
    mov   x2, x0
    mov   x1, x19
    cstr  x0, "long.json"
    bl    open_as
    mov   x0, x19
    bl    _free
    RETN

// shown() -> w0 1 if the source text is on screen, editable and has the keyboard
FN shown
    ldr   x0, [x28, #G_SCROLL]
    msg   "isHidden"
    and   w0, w0, #1
    eor   w19, w0, #1
    ldr   x0, [x28, #G_TV]
    msg   "isEditable"
    and   w19, w19, w0
    ldr   x0, [x28, #G_WIN]
    msg   "firstResponder"
    ldr   x9, [x28, #G_TV]
    cmp   x0, x9
    csel  w0, w19, wzr, eq
    ldr   w9, [x28, #G_HOLD]
    ldr   w10, [x28, #G_OWED]
    orr   w9, w9, w10
    cmp   w9, #0
    csel  w0, w0, wzr, eq
    RETN

// watch(): from now on AppKit tells t_lines of each line of source text that it lays out
.zerofill __DATA,__bss,t_lines,8,3
FN watch
    cls   x0, NSObject
    cstr  x1, "MeditWatch"
    mov   x2, #0
    bl    _objc_allocateClassPair
    mov   x19, x0
    selr  x1, "layoutManager:shouldSetLineFragmentRect:lineFragmentUsedRect:baselineOffset:inTextContainer:forGlyphRange:"
    LA    x2, line_laid
    cstr  x3, "B@:@^{CGRect={CGPoint=dd}{CGSize=dd}}^{CGRect={CGPoint=dd}{CGSize=dd}}^d@{_NSRange=QQ}"
    bl    _class_addMethod
    mov   x0, x19
    bl    _objc_registerClassPair
    mov   x0, x19
    bl    _objc_opt_new
    mov   x2, x0
    ldr   x0, [x28, #G_LM]
    msg   "setDelegate:"
    RETN
line_laid:
    LA    x8, t_lines
    ldr   x9, [x8]
    add   x9, x9, #1
    str   x9, [x8]
    mov   w0, #0
    ret

// laid() -> w0 1 if a line of source text was laid out since the last call
FN laid
    LA    x9, t_lines
    ldr   x10, [x9]
    str   xzr, [x9]
    cmp   x10, #0
    cset  w0, ne
    RETN

FN long_lines
    bl    watch
    bl    longest_ok
    CHECK "the longest line of a text"
    ldr   x0, [x28, #G_WIN]              // AppKit lays out only for a window that is on screen: there, but not to be seen
    fmov  d0, xzr
    msg   "setAlphaValue:"
    ldr   x0, [x28, #G_WIN]
    mov   w2, #1
    msg   "setIgnoresMouseEvents:"
    ldr   x0, [x28, #G_WIN]
    mov   x2, #0
    msg   "orderBack:"
    str   wzr, [x28, #G_VIEWPREF]
    OPEN  "k.json", "[1]"
    bl    laid
    cstr  x0, "\", 1]"
    bl    open_long
    mov   w20, #1
    IS    G_READER, 1
    bl    turn
    bl    app_flush
    bl    laid
    cmp   w0, #0
    csel  w20, w20, wzr, eq
    ldr   x0, [x28, #G_ST]
    msg   "length"
    ldr   x9, =LONG + 5
    cmp   x0, x9
    csel  w0, w20, wzr, eq
    CHECK "a line of 150 KB opens in the reader view, AppKit does not lay out the source"
    bl    app_unread
    bl    shown
    mov   w20, w0
    IS    G_READER, 0
    bl    laid
    and   w20, w20, w0
    ldr   x9, [x28, #G_CUR]              // the first bytes have their styles
    ldrb  w9, [x9]
    cmp   w9, #X_PUNCT
    csel  w20, w20, wzr, eq
    mov   x2, #0
    bl    fontat
    msg   "isFixedPitch"
    and   w20, w20, w0
    IS    G_EDITED, 0
    mov   w0, w20
    CHECK "from there to the source by hand: laid out, coloured, editable, nothing changed"

    cstr  x0, "\", oops]"
    bl    open_long
    bl    shown
    mov   w20, w0
    IS    G_READER, 0
    ldr   x9, [x28, #G_RDERR]
    cmp   x9, #0
    csel  w20, w20, wzr, ne
    ldr   x9, [x28, #G_CUR]
    ldrb  w9, [x9]
    cmp   w9, #X_PUNCT
    csel  w20, w20, wzr, eq
    mov   w0, w20
    CHECK "a long line that is not well formed: the source, with the reason"

    bl    laid
    OPEN  "k.csv", "a,b\n1,2\n"
    mov   w20, #1
    IS    G_READER, 1
    bl    laid
    cmp   w0, #0
    csel  w20, w20, wzr, eq
    cstr  x0, "\", 1]"                   // from one reader view to the next
    bl    open_long
    IS    G_READER, 1
    bl    laid
    cmp   w0, #0
    csel  w20, w20, wzr, eq
    OPEN  "k.json", "{\"a\": 1}"
    IS    G_READER, 0
    bl    shown
    and   w20, w20, w0
    bl    looks
    and   w20, w20, w0
    mov   w9, #1
    str   w9, [x28, #G_VIEWPREF]
    cstr  x0, "\", 1]"
    bl    open_long
    IS    G_READER, 0
    bl    shown
    and   w20, w20, w0
    str   wzr, [x28, #G_VIEWPREF]
    mov   w0, w20
    CHECK "reader view to reader view to source; MEDIT_VIEW=source wins over a long line"
    ldr   x0, [x28, #G_WIN]
    mov   x2, #0
    msg   "orderOut:"
    ldr   x0, [x28, #G_WIN]
    fmov  d0, #1.0
    msg   "setAlphaValue:"
    ldr   x0, [x28, #G_WIN]
    mov   w2, #0
    msg   "setIgnoresMouseEvents:"
    RETN

// a row of the outline in the reader view: view_jump says who goes there
FN outline_rows
    mov   w9, #2
    str   w9, [x28, #G_VIEWPREF]
    OPEN  "k.json", "{\"a\": 1, \"b\": 2}"
    mov   w20, #1
    IS    G_READER, 1
    mov   x0, #1
    bl    view_jump
    mov   w21, w0
    mov   x0, #1
    bl    app_jump
    ldr   w9, [x28, #G_READER]
    cmp   w9, w21
    csel  w20, w20, wzr, eq
    cbnz  w21, 1f
    mov   x0, #9
    mov   x1, #0
    bl    at
    and   w20, w20, w0
    bl    shown
    and   w20, w20, w0
1:  str   wzr, [x28, #G_VIEWPREF]
    mov   w0, w20
    CHECK "an outline row in the reader view: it scrolls there, or the source comes up"
    RETN

// cell(x0 row) -> x0 its title, C string
FN cell
    mov   x4, x0
    ldr   x0, [x28, #G_CTL]
    ldr   x2, [x28, #G_TABLE]
    mov   x3, #0
    msg   "tableView:viewForTableColumn:row:"
    msg   "textField"
    msg   "stringValue"
    msg   "UTF8String"
    RETN
.macro CELL row, text                    // w20 &= that row shows text
    mov   x0, #\row
    bl    cell
    cstr  x1, "\text"
    bl    _strcmp
    cmp   w0, #0
    csel  w20, w20, wzr, eq
.endm

FN titles
    mov   w9, #1
    str   w9, [x28, #G_VIEWPREF]
    OPEN  "k.html", "<h1>a &amp; b &lt;i&gt; &quot;q&quot; &apos;x&apos; &#39;y&#39;</h1><h1>1&nbsp;2 &#233; &#x20AC; &#X1f600;&#xA0;.</h1><h1>&amp;lt; &bogus; &#0; &#xD800; &#1114112; &#x; &#; & &#99999999999999999999; &#1a; &AMP; &am</h1><h1>a&#10;b&#x7f;c &#128;d</h1>"
    mov   w20, #1
    CELL  0, "a & b <i> \"q\" 'x' 'y'"
    CELL  1, "1\302\2402 \303\251 \342\202\254 \360\237\230\200\302\240."
    CELL  2, "&lt; &bogus; &#0; &#xD800; &#1114112; &#x; &#; & &#99999999999999999999; &#1a; &AMP; &am"
    CELL  3, "a b c  d"
    BYTES x1, x2, "a &amp; b"            // the lines behind it keep the bytes of the file
    ldr   x9, [x28, #G_ENT]
    ldr   x0, [x9, #8]
    bl    _memcmp
    cmp   w0, #0
    csel  w20, w20, wzr, eq
    OPEN  "k.md", "# a &amp; b"
    CELL  0, "a &amp; b"
    str   wzr, [x28, #G_VIEWPREF]
    mov   w0, w20
    CHECK "outline titles of html: character references are decoded, broken ones and markdown stay as they are"
    RETN

// clear(x0 view, x1 address of a left edge) -> w0 1 if the view is wide enough for its text and ends before that edge, which
// becomes its own. The size that AppKit gives for a label is too small by a bit, so ask what it does when a text is cut.
FN clear, 48
    mov   x21, x0
    mov   x22, x1
    msg   "frame"
    stp   d0, d1, [sp]
    stp   d2, d3, [sp, #16]
    fadd  d2, d0, d2
    ldr   d4, [x22]
    fcmp  d2, d4
    cset  w20, ls
    str   d0, [x22]
    mov   x0, x21
    msg   "intrinsicContentSize"
    ldr   d2, [sp, #16]
    fcmp  d2, d0
    csel  w20, w20, wzr, ge
    mov   x0, x21
    msg   "bounds"
    stp   d0, d1, [sp]
    stp   d2, d3, [sp, #16]
    mov   x0, x21
    msg   "cell"
    ldp   d0, d1, [sp]
    ldp   d2, d3, [sp, #16]
    mov   x2, x21
    msg   "expansionFrameWithFrame:inView:"
    fcmp  d2, #0.0
    csel  w0, w20, wzr, eq
    RETN

// fits() -> w0 1 if nothing in the status line is cut and nothing overlaps
FN fits, 16
    mov   w20, #1
    ldr   x0, [x28, #G_SRIGHT]
    msg   "superview"
    msg   "bounds"
    str   d2, [sp]
    ldr   w9, [x28, #G_HASV]
    cbz   w9, 1f
    ldr   x0, [x28, #G_VBTN]
    mov   x1, sp
    bl    clear
    and   w20, w20, w0
1:  ldr   x0, [x28, #G_SRIGHT]
    mov   x1, sp
    bl    clear
    and   w20, w20, w0
    ldr   x0, [x28, #G_SLEFT]
    mov   x1, sp
    bl    clear
    and   w0, w0, w20
    RETN
.macro FITS
    bl    fits
    and   w20, w20, w0
.endm
.macro WIDE w, h
    ldr   x0, [x28, #G_WIN]
    dbl   d0, \w
    dbl   d1, \h
    msg   "setContentSize:"
.endm

FN narrow
    mov   w20, #1
    WIDE  520.0, 320.0
    mov   w22, #1
1:  str   w22, [x28, #G_VIEWPREF]        // source, then reader
    OPEN  "k.json", "{\"a\": 1, \"b\": 2}"
    FITS
    OPEN  "k.xml", "<a><b/></a>"
    FITS
    OPEN  "k.html", "<h1>a</h1>"
    FITS
    OPEN  "k.csv", "a,b\r\n1,2\r\n"
    FITS
    OPEN  "k.txt", "a\n"
    FITS
    OPEN  "k.md", "# a\n"
    FITS
    add   w22, w22, #1
    cmp   w22, #3
    b.lo  1b
    str   wzr, [x28, #G_VIEWPREF]
    OPEN  "k.json", "{\"a\": 1, \"b\": 2}"
    WIDE  900.0, 640.0                   // room again: the length comes back
    FITS
    ldr   x0, [x28, #G_SRIGHT]
    ns    x1, "16 characters"
    bl    says
    and   w0, w0, w20
    CHECK "the smallest window: nothing in the status line is cut or overlaps, in a wide one all is there"
    RETN

// gone(): stands in for CFStringCreateWithBytes: no memory
gone:
    mov   x0, #0
    ret

// slot(x0 new routine) -> x0 the one before: what our calls of CFStringCreateWithBytes reach
FN slot
    mov   x19, x0
    adrp  x20, _CFStringCreateWithBytes@GOTPAGE
1:  ldr   x9, [x20, _CFStringCreateWithBytes@GOTPAGEOFF]
    adr   x9, 1b                         // the assembler has no form for the address of the slot: take it from this load
    ldr   w9, [x9]
    ubfx  x9, x9, #10, #12
    add   x20, x20, x9, lsl #3
    and   x0, x20, #~0x3fff
    mov   x1, #0x4000
    mov   w2, #3
    bl    _mprotect
    ldr   x0, [x20]
    str   x19, [x20]
    RETN

FN failed_open
    OPEN  "keep.txt", "one\r\ntwo\r\n"
    bl    turn
    LA    x9, T_
    ldr   x21, [x9, #T_K]
    LA    x0, gone
    bl    slot
    mov   x22, x0
    OPEN  "other.txt", "a much longer text\nwith other line ends\n"
    mov   w23, w0
    mov   x0, x22
    bl    slot
    LA    x9, T_
    str   x21, [x9, #T_K]
    cmp   w23, #0
    cset  w20, ne
    ldr   x9, [x28, #G_EOL]
    cmp   x9, #2                         // CRLF
    csel  w20, w20, wzr, eq
    ldr   x9, [x28, #G_SAVEDLEN]
    cmp   x9, #8
    csel  w20, w20, wzr, eq
    ldr   x0, [x28, #G_SAVED]
    BYTES x1, x2, "one\ntwo\n"
    bl    _memcmp
    cmp   w0, #0
    csel  w20, w20, wzr, eq
    TEXT_IS "one\ntwo\n"
    mov   x0, #0
    mov   x1, #0
    bl    select
    cstr  x0, "x"
    bl    type
    bl    app_save
    FILE_IS "xone\r\ntwo\r\n"
    mov   w0, w20
    CHECK "no memory for another file: the open document keeps its text, line ends and saved state"
    RETN

FN composing
    OPEN  "k.md", "word two\n"
    mov   x0, #4
    mov   x1, #0
    bl    select
    ldr   x0, [x28, #G_TV]
    ns    x2, "ab"
    mov   x3, #2
    mov   x4, #0
    mov   x5, #-1
    lsr   x5, x5, #1                     // NSNotFound
    mov   x6, #0
    msg   "setMarkedText:selectedRange:replacementRange:"
    ldr   x0, [x28, #G_TV]
    msg   "hasMarkedText"
    and   w20, w0, #1
    mov   w0, #F_BOLD
    bl    app_format
    mov   w0, #F_H1
    bl    app_format
    ldr   x0, [x28, #G_TV]
    msg   "hasMarkedText"
    and   w20, w20, w0
    TEXT_IS "wordab two\n"
    ldr   x0, [x28, #G_TV]
    msg   "unmarkText"
    mov   w0, w20
    CHECK "format does nothing while an input method composes"
    RETN

FN late_find
    OPEN  "k.txt", "0123456789012345678901234567890123456789 needle\n"
    ns    x0, "needle"
    bl    app_find_text
    bl    m_done
    movz  x9, #0x4000, lsl #16           // "slow": the next refresh waits
    str   x9, [x28, #G_COST]
    mov   x0, #0
    mov   x1, #40
    bl    select
    ldr   x0, [x28, #G_TV]
    mov   x2, #0
    msg   "deleteBackward:"
    mov   w20, #1
    IS    G_LATE, 1
    bl    m_find
    ldr   x9, [x28, #G_NMAT]
    cmp   x9, #1
    csel  w20, w20, wzr, eq
    ldr   x9, [x28, #G_MAT]
    ldr   x9, [x9]
    and   x9, x9, #0xffffffff
    cmp   x9, #1
    csel  w20, w20, wzr, eq
    bl    turn
    bl    m_done
    TEXT_IS " needle\n"
    mov   w0, w20
    CHECK "Cmd+F right after a deletion in a big document finds the text that is there now"
    RETN

FN reader_safe
    OPEN  "k.json", "{\"a\": 1,\r\n\"b\": 2}\r\n"
    mov   x0, #1
    mov   x1, #0
    bl    select
    cstr  x0, " "
    bl    type
    bl    app_reader
    mov   w20, w0
    bl    attack
    TEXT_IS "{ \"a\": 1,\n\"b\": 2}\n"
    IS    G_READER, 1
    IS    G_FINDON, 0
    IS    G_EDITED, 1
    ldr   x0, [x28, #G_WIN]
    msg   "undoManager"
    msg   "canUndo"
    tst   w0, #1
    csel  w20, w20, wzr, eq
    mov   w0, w20
    CHECK "reader view: typing, delete, paste, format, undo and redo do not reach the text"
    ldr   x0, [x28, #G_TV]               // two locks, each must hold alone
    msg   "isEditable"
    and   w20, w0, #1
    ldr   x0, [x28, #G_TV]
    msg   "delegate"
    ldr   x2, [x28, #G_TV]
    mov   x3, #0
    mov   x4, #1
    ns    x5, "x"
    msg   "textView:shouldChangeTextInRange:replacementString:"
    and   w0, w0, #1
    orr   w0, w0, w20
    cmp   w0, #0
    cset  w0, eq
    CHECK "reader view: the text view is not editable, and its delegate refuses a change"

    ns    x0, "s"
    bl    command
    mov   w20, w0
    FILE_IS "{ \"a\": 1,\r\n\"b\": 2}\r\n"
    IS    G_EDITED, 0
    IS    G_READER, 1
    IS    G_ASKED, 0
    mov   w0, w20
    CHECK "Cmd+S in the reader view writes the source with its line ends"

    bl    app_unread
    mov   w20, #1
    UNDO  "undo"
    TEXT_IS "{\"a\": 1,\n\"b\": 2}\n"
    UNDO  "redo"
    TEXT_IS "{ \"a\": 1,\n\"b\": 2}\n"
    cstr  x0, " "
    bl    insert
    bl    turn
    TEXT_IS "{  \"a\": 1,\n\"b\": 2}\n"
    bl    looks
    and   w0, w0, w20
    CHECK "back in the source, undo, redo and typing work as before"

    ns    x2, "\t"                       // text that an input method still composes
    mov   x4, #1
    mov   x3, #0
    mov   x5, #-1
    lsr   x5, x5, #1
    mov   x6, #0
    ldr   x0, [x28, #G_TV]
    msg   "setMarkedText:selectedRange:replacementRange:"
    bl    app_reader
    mov   w20, w0
    TEXT_IS "{  \t\"a\": 1,\n\"b\": 2}\n"
    bl    app_save
    and   w20, w20, w0
    FILE_IS "{  \t\"a\": 1,\r\n\"b\": 2}\r\n"
    mov   w0, w20
    CHECK "composed text goes into the document before the reader view opens"

    // open while the reader view is on: a file that fails leaves all as it is
    cstr  x0, "missing.json"
    bl    path
    bl    app_load
    cmp   w0, #0
    cset  w20, ne
    LA    x26, T_
    ldr   x0, [x26, #T_BADF]
    bl    app_load
    cmn   w0, #1
    csel  w20, w20, wzr, eq
    IS    G_READER, 1
    KIND  FT_JSON
    TEXT_IS "{  \t\"a\": 1,\n\"b\": 2}\n"
    OPEN  "k.md", "# new"
    IS    G_READER, 0
    KIND  FT_MD
    ldr   x0, [x28, #G_WIN]
    msg   "firstResponder"
    ldr   x9, [x28, #G_TV]
    cmp   x0, x9
    csel  w20, w20, wzr, eq
    mov   x0, #5
    mov   x1, #0
    bl    select
    cstr  x0, "er"
    bl    type
    TEXT_IS "# newer"
    UNDO  "undo"
    TEXT_IS "# new"
    bl    looks
    and   w0, w0, w20
    CHECK "open during the reader view: a bad file changes nothing, a good one comes up editable"

    OPEN  "k.csv", "a,b\n"               // reader view, then a name without one
    mov   w20, #1
    IS    G_READER, 1
    cstr  x0, "k4.txt"
    bl    path
    bl    app_save_to
    and   w20, w20, w0
    IS    G_READER, 0
    KIND  FT_TEXT
    bl    looks
    and   w0, w0, w20
    CHECK "Save As from the reader view to a kind without one goes back to the source"
    RETN

// fontat(x2 unit) -> x0 the font the storage has there
FN fontat
    mov   x3, x2
    ext   x2, _NSFontAttributeName
    mov   x4, #0
    ldr   x0, [x28, #G_ST]
    msg   "attribute:atIndex:effectiveRange:"
    RETN

// litter() -> w0 number of names in the test folder that start with ".medit-"
FN litter
    LA    x9, T_
    ldr   x0, [x9, #T_DIR]
    bl    _opendir
    mov   x19, x0
    mov   w20, #0
    cbz   x0, 3f
1:  mov   x0, x19
    bl    _readdir
    cbz   x0, 2f
    add   x0, x0, #21                    // d_name
    cstr  x1, ".medit-"
    mov   x2, #7
    bl    _strncmp
    cmp   w0, #0
    cinc  w20, w20, eq
    b     1b
2:  mov   x0, x19
    bl    _closedir
3:  mov   w0, w20
    RETN

// ================================================================ speed

.set KEYS, 60
FN cmp64
    ldr   x9, [x0]
    ldr   x10, [x1]
    cmp   x9, x10
    cset  w0, hi
    csinv w0, w0, wzr, hs
    RETN

// numbers(x0 array of KEYS ns, x1 label)
FN numbers, 32
    mov   x19, x0
    mov   x20, x1
    mov   x1, #KEYS
    mov   x2, #8
    LA    x3, cmp64
    bl    _qsort
    mov   x9, #1000
    ldr   x10, [x19, #KEYS*4]            // median
    udiv  x10, x10, x9
    ldr   x11, [x19, #KEYS*8 - 8]        // worst
    udiv  x11, x11, x9
    stp   x20, x10, [sp]
    str   x11, [sp, #16]
    cstr  x0, "%s: median %llu us, worst %llu us\n"
    bl    _printf
    RETN

now:
    mov   w0, #8
    b     _clock_gettime_nsec_np
cpu:                                     // time this thread ran: what counts on a busy machine
    mov   w0, #16
    b     _clock_gettime_nsec_np

FN _app_typebench, 1024
    mov   x19, x0
    bl    _objc_autoreleasePoolPush
    mov   x27, x0
    bl    start
    mov   w9, #1                         // the source, for csv and html too
    str   w9, [x28, #G_VIEWPREF]
    bl    now
    mov   x22, x0
    mov   x0, x19
    bl    app_load
    cbnz  w0, 9f
    bl    now
    sub   x23, x0, x22
    bl    app_flush
    bl    now
    sub   x24, x0, x22
    bl    app_refresh
    mov   x9, #1000
    udiv  x23, x23, x9
    udiv  x24, x24, x9
    ldr   x10, [x28, #G_COST]
    udiv  x10, x10, x9
    ldr   x11, [x28, #G_LEN]
    stp   x11, x23, [sp]
    stp   x24, x10, [sp, #16]
    cstr  x0, "%llu bytes: load %llu us, load and style all %llu us, full refresh %llu us\n"
    bl    _printf
    ldr   x0, [x28, #G_U16]
    lsr   x0, x0, #1
    mov   x1, #0
    bl    select
    ldr   x0, [x28, #G_TV]
    ldr   x2, [x28, #G_U16]
    lsr   x2, x2, #1
    mov   x3, #0
    msg   "scrollRangeToVisible:"
    bl    turn
    mov   x20, #0
1:  bl    cpu
    mov   x25, x0
    bl    now
    mov   x21, x0
    cstr  x0, "x"
    bl    insert
    bl    visible                        // lays the screen out again
    bl    now
    sub   x0, x0, x21
    add   x9, sp, #32
    str   x0, [x9, x20, lsl #3]
    bl    cpu
    sub   x0, x0, x25
    add   x9, sp, #528
    str   x0, [x9, x20, lsl #3]
    add   x20, x20, #1
    cmp   x20, #KEYS
    b.lo  1b
    add   x0, sp, #32
    cstr  x1, "key press, window hidden"
    bl    numbers
    add   x0, sp, #528
    cstr  x1, "its CPU time"
    bl    numbers
    bl    now                            // what a pinch does, 20 times
    mov   x21, x0
    mov   x20, #20
2:  ldr   w0, [x28, #G_PT]
    eor   w0, w0, #1
    bl    q_zoom
    bl    visible
    subs  x20, x20, #1
    b.ne  2b
    bl    now
    sub   x0, x0, x21
    mov   x9, #20000
    udiv  x9, x0, x9
    str   x9, [sp]
    cstr  x0, "text size step: %llu us\n"
    bl    _printf
    mov   w0, #0
9:  mov   x19, x0
    mov   x0, x27
    bl    _objc_autoreleasePoolPop
    mov   w0, w19
    RETN

// pump(d0 seconds): handle events like NSApplication run does
FN pump
    cls   x0, NSDate
    msg   "dateWithTimeIntervalSinceNow:"
    mov   x19, x0
1:  ldr   x0, [x28, #G_APP]
    mov   x2, #-1
    mov   x3, x19
    ext   x4, _NSDefaultRunLoopMode
    mov   w5, #1
    msg   "nextEventMatchingMask:untilDate:inMode:dequeue:"
    cbz   x0, 9f
    mov   x2, x0
    ldr   x0, [x28, #G_APP]
    msg   "sendEvent:"
    b     1b
9:  RETN

// Real window on screen, real key events, drawing included. The file is not saved.
FN _app_live, 1024
    mov   x19, x0
    bl    _objc_autoreleasePoolPush
    mov   x27, x0
    bl    start
    mov   w9, #1
    str   w9, [x28, #G_VIEWPREF]
    mov   x0, x19
    bl    app_load
    cbnz  w0, 9f
    ldr   x0, [x28, #G_APP]
    mov   x2, #0
    msg   "setActivationPolicy:"
    ldr   x0, [x28, #G_APP]
    msg   "finishLaunching"
    ldr   x0, [x28, #G_WIN]
    msg   "center"
    ldr   x0, [x28, #G_WIN]
    mov   x2, #0
    msg   "makeKeyAndOrderFront:"
    ldr   x0, [x28, #G_APP]
    mov   w2, #1
    msg   "activateIgnoringOtherApps:"
    ldr   x0, [x28, #G_U16]
    lsr   x20, x0, #1
    mov   x0, x20
    mov   x1, #0
    bl    select
    ldr   x0, [x28, #G_TV]
    mov   x2, x20
    mov   x3, #0
    msg   "scrollRangeToVisible:"
    dbl   d0, 1.0
    bl    pump
    ldr   x0, [x28, #G_WIN]
    msg   "windowNumber"
    str   x0, [sp]
    cstr  x0, "window %llu\n"            // for screencapture -l
    bl    _printf
    mov   x0, #0
    bl    _fflush
    ldr   x25, [x28, #G_U16]
    mov   x20, #0
1:  ns    x0, "x"
    mov   x1, #0
    mov   w2, #7
    bl    key
    mov   x22, x0
    bl    cpu
    mov   x26, x0
    bl    now
    mov   x21, x0
    mov   x2, x22
    ldr   x0, [x28, #G_WIN]
    msg   "sendEvent:"
    ldr   x0, [x28, #G_WIN]
    msg   "displayIfNeeded"
    bl    now
    sub   x0, x0, x21
    add   x9, sp, #32
    str   x0, [x9, x20, lsl #3]
    bl    cpu
    sub   x0, x0, x26
    add   x9, sp, #528
    str   x0, [x9, x20, lsl #3]
    dbl   d0, 0.02
    bl    pump
    add   x20, x20, #1
    cmp   x20, #KEYS
    b.lo  1b
    add   x0, sp, #32
    cstr  x1, "key press, window visible, drawing included"
    bl    numbers
    add   x0, sp, #528
    cstr  x1, "its CPU time"
    bl    numbers
    dbl   d0, 0.4
    bl    pump
    bl    app_sync
    ldr   x9, [x28, #G_U16]
    sub   x9, x9, x25
    ldr   x10, [x28, #G_COST]
    mov   x11, #1000
    udiv  x10, x10, x11
    stp   x9, x10, [sp]
    ldr   x0, [x28, #G_WIN]
    msg   "isKeyWindow"
    and   x0, x0, #1
    str   x0, [sp, #16]
    cstr  x0, "%llu characters arrived, refresh %llu us, key window %llu\n"
    bl    _printf
    ns    x0, "z"                        // Cmd+Z goes the whole way: menu, responder chain, undo manager
    bl    command
    str   x0, [sp]
    bl    app_sync
    ldr   x9, [x28, #G_U16]
    sub   x9, x9, x25
    str   x9, [sp, #8]
    cstr  x0, "Cmd+Z taken %llu, %llu characters left\n"
    bl    _printf
    mov   w0, #0
9:  mov   x19, x0
    mov   x0, x27
    bl    _objc_autoreleasePoolPop
    mov   w0, w19
    RETN

// _app_shot(x0 file, x1 png, x2 outline row, x3 needle or 0): the window content after a jump, with the find bar if asked
FN _app_shot
    mov   x19, x0
    mov   x20, x1
    mov   x21, x2
    mov   x22, x3
    bl    _objc_autoreleasePoolPush
    bl    start
    mov   x0, x19
    bl    app_load
    cbnz  w0, 9f
    bl    app_flush
    mov   x0, x21
    bl    app_jump
    cbz   x22, 1f
    mov   x0, #0
    bl    m_find
    cls   x0, NSString
    mov   x2, x22
    msg   "stringWithUTF8String:"
    bl    app_find_text
1:  bl    turn
    mov   x0, x20
    bl    app_shoot
9:  RETN
