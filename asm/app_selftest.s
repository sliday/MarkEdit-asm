// app_selftest.s: drives the real controller, text view, undo manager and menus of app.s without a user.
//   _app_selftest(x0 writable folder) -> w0 0 or 1     one line per check
//   _app_typebench(x0 file) -> w0                       cost of a key press in that file, window hidden
//   _app_live(x0 file) -> w0                            the same through real key events in a visible window, then quits
.include "app_defs.inc"
.globl _app_shot, _app_selftest, _app_typebench, _app_live
.zerofill __DATA,__bss,T_,80,3
.set T_BAD, 0                            // failed checks
.set T_DIR, 8
.set T_A, 16                             // paths
.set T_RO, 24
.set T_ROF, 32
.set T_LINK, 40
.set T_BADF, 48
.set T_EMPTY, 56
.set T_BORN, 64                          // creation date of T_A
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
    mov   x0, sp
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
