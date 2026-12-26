// lines.s: commands on whole lines: Tab and Shift+Tab, Delete Line, Go to Line, headings. Same rules as qol.s.
.include "app_defs.inc"
.globl indent, parent, l_goto, l_line, l_to, l_hint, where, l_delete, l_next, l_previous, l_ontop, l_up, l_down, l_double, l_fence, l_rule, l_join, lineend
.text

.macro BEEP                              // silent in the self-test
    ldr   w9, [x28, #G_TEST]
    cbnz  w9, Lbp\@
    bl    _NSBeep
Lbp\@:
.endm

// parent(x0 text, x1 start of a line, x2 length of its quote marks, x3 column) -> x0 start of the nearest line above with a list
// marker at that column or left of it, -1 if the list ends before. Columns are bytes behind the quote marks.
.set UP_MOST, 1000                       // lines
FN parent
    mov   x19, x0
    mov   x20, x1
    mov   x21, x2
    mov   x22, x3
    mov   x23, #UP_MOST
1:  cbz   x20, 8f
    subs  x23, x23, #1
    b.eq  8f
    sub   x24, x20, #1                   // the LF that ends the line above
    mov   x20, x24
2:  cbz   x20, 3f
    sub   x9, x20, #1
    ldrb  w10, [x19, x9]
    cmp   w10, #10
    b.eq  3f
    mov   x20, x9
    b     2b
3:  mov   x0, x19
    mov   x1, x20
    mov   x2, x24
    bl    item
    sub   x9, x0, x20
    cmp   x9, x21
    b.ne  8f
    tbnz  x1, #63, 4f
    sub   x9, x1, x0
    cmp   x9, x22
    b.gt  1b
    mov   x0, x20
    RETN
4:  mov   x9, x0                         // no item: an empty line or one with a margin may belong to the list
5:  cmp   x9, x24
    b.hs  1b
    ldrb  w10, [x19, x9]
    cmp   w10, #' '
    ccmp  w10, #9, #4, ne
    b.ne  6f
    add   x9, x9, #1
    b     5b
6:  cmp   x9, x0
    b.ne  1b
8:  mov   x0, #-1
    RETN

// region(x0 16 bytes) -> w0 1 if source text can be edited now; x1, x2 bytes from the first to the end of the last selected line,
// without its LF. The selection in units goes to x0. A selection that ends at the start of a line does not mean that line.
FN region
    mov   x19, x0
    ldr   w9, [x28, #G_READER]
    cbnz  w9, 8f
    ldr   x0, [x28, #G_TV]
    msg   "hasMarkedText"
    tbnz  w0, #0, 8f
    bl    app_sync
    ldr   x0, [x28, #G_TV]
    msg   "selectedRange"
    stp   x0, x1, [x19]
    mov   x23, x1
    add   x24, x0, x1
    ldr   x20, [x28, #G_TEXT]
    ldr   x21, [x28, #G_LEN]
    mov   x2, x0
    mov   x0, x20
    mov   x1, x21
    bl    app_u2b
    mov   x2, x0
    mov   x0, x20
    mov   x1, x21
    bl    lineends
    mov   x22, x0
    mov   x0, x20
    mov   x1, x21
    mov   x2, x24
    bl    app_u2b
    cbz   x23, 1f
    sub   x9, x0, #1
    ldrb  w10, [x20, x9]
    cmp   w10, #10
    csel  x0, x9, x0, eq
1:  mov   x2, x0
    mov   x0, x20
    mov   x1, x21
    bl    lineends
    mov   x2, x1
    mov   x1, x22
    mov   w0, #1
    RETN
8:  mov   w0, #0
    RETN

// change(x0 from byte, x1 to byte, x2 NSString) -> x0 its first unit. One undo step.
FN change
    mov   x19, x0
    mov   x20, x1
    mov   x21, x2
    ldr   x0, [x28, #G_TEXT]
    mov   x1, x19
    bl    app_b2u
    mov   x22, x0
    ldr   x0, [x28, #G_TEXT]
    add   x0, x0, x19
    sub   x1, x20, x19
    bl    app_b2u
    mov   x23, x0
    ldr   x0, [x28, #G_TV]
    msg   "breakUndoCoalescing"
    mov   x0, x22
    mov   x1, x23
    mov   x2, x21
    bl    replace
    mov   x0, x22
    RETN

// indent(w0 1 Tab, 0 Shift+Tab) -> w0 1 if done, 0 if the key is a plain one. A list item goes under the item above it, so that
// Markdown nests it, or back to the item around it. Other lines move by two spaces, for Tab only if something is selected.
// What is nested in the item moves with it.
// A number that starts a nested list becomes 1: any other number is text of the paragraph above it.
// sp: 0 selection, 16 text of the first line is an item, 24 change of the first line, 32 selected lines but one,
// 40 digits that become 1
.set STEP, 2
FN indent, 48
    mov   w27, w0
    stp   xzr, xzr, [sp, #16]
    str   xzr, [sp, #40]
    mov   x0, sp
    bl    region
    cbz   w0, 8f
    mov   x21, x1
    mov   x22, x2
    ldr   x19, [x28, #G_TEXT]
    add   x0, x19, x21
    sub   x1, x22, x21
    bl    newlines
    mov   x26, x0                        // lines but one
    str   x0, [sp, #32]
    mov   x25, #STEP
    ldr   w9, [x28, #G_KIND]
    cbnz  w9, 3f
    ldr   x9, [x28, #G_LEN]
    ldr   x10, [x28, #G_MAX]
    cmp   x9, x10
    b.hi  3f
    mov   x0, x19
    ldr   x1, [x28, #G_LEN]
    mov   x2, x21
    bl    lineends
    mov   x2, x1
    mov   x0, x19
    mov   x1, x21
    bl    item
    tbnz  x1, #63, 3f
    sub   x23, x0, x21                   // quote marks
    sub   x24, x1, x0                    // column of the marker
    mov   x0, x1
    bl    listmark
    cbz   w0, 3f
    mov   x9, #1
    str   x9, [sp, #16]
    mov   x0, x19
    mov   x1, x21
    mov   x2, x23
    cbz   w27, 1f
    mov   x3, x24                        // Tab
    bl    parent
    tbnz  x0, #63, 7f                    // the first item: nothing to go under
    bl    column
    sub   x25, x1, x24
    mov   x3, x1
    mov   x0, x19
    mov   x1, x21
    mov   x2, x23
    bl    parent
    tbnz  x0, #63, 11f
    bl    column
    cmp   x0, x24
    b.le  11f
    ldrb  w10, [x19, x2]                 // a nested list is there already: with numbers, this one goes on
    sub   w10, w10, #'0'
    cmp   w10, #9
    b.ls  2f
11: add   x9, x21, x23
    add   x9, x9, x24
    mov   x11, #0
12: ldrb  w10, [x19, x9]
    sub   w10, w10, #'0'
    cmp   w10, #9
    b.hi  13f
    add   x9, x9, #1
    add   x11, x11, #1
    b     12b
13: str   x11, [sp, #40]
    b     2f
1:  cbz   x24, 7f                        // Shift+Tab
    sub   x3, x24, #1
    bl    parent
    mov   x25, x24
    tbnz  x0, #63, 2f
    bl    column
    sub   x25, x24, x0
2:  cmp   x25, #0
    b.le  7f                             // as deep as Markdown allows
    mov   x20, x22
21: ldr   x1, [x28, #G_LEN]              // the lines behind it with a wider margin, and empty ones between them
    cmp   x20, x1
    b.hs  25f
    mov   x0, x19
    add   x2, x20, #1
    bl    lineend
    mov   x26, x0
    mov   x0, x19
    add   x1, x20, #1
    mov   x2, x26
    bl    item
    sub   x9, x0, x20
    sub   x9, x9, #1
    cmp   x9, x23
    b.ne  25f
    mov   x20, x26
    mov   x9, x0
22: cmp   x9, x26
    b.hs  21b
    ldrb  w10, [x19, x9]
    cmp   w10, #' '
    ccmp  w10, #9, #4, ne
    b.ne  23f
    add   x9, x9, #1
    b     22b
23: sub   x9, x9, x0
    cmp   x9, x24
    b.le  25f
    mov   x22, x26
    b     21b
25: add   x0, x19, x21
    sub   x1, x22, x21
    bl    newlines
    mov   x26, x0
    b     4f
3:  cbz   w27, 4f
    ldr   x9, [sp, #8]                   // Tab in one line is a tab, but it does not take the place of selected words
    orr   x9, x9, x26
    cbz   x9, 8f
4:  add   x9, x26, #1
    madd  x0, x9, x25, xzr
    sub   x9, x22, x21
    add   x0, x0, x9
    add   x0, x0, #1
    bl    _malloc
    cbz   x0, 7f
    mov   x23, x0
    mov   x24, x0                        // write
    mov   x20, x21                       // read: start of a line
5:  mov   x0, x19
    mov   x1, x22
    mov   x2, x20
    bl    lineend
    mov   x26, x0                        // its end
    mov   x0, x20
    ldr   x9, [sp, #16]
    cbz   x9, 51f
    mov   x0, x19
    mov   x1, x20
    mov   x2, x26
    bl    item
51: mov   x9, x20                        // quote marks stay
52: cmp   x9, x0
    b.hs  53f
    ldrb  w10, [x19, x9]
    strb  w10, [x24], #1
    add   x9, x9, #1
    b     52b
53: mov   x10, x9                        // an empty line gets no margin
54: cmp   x10, x26
    b.hs  58f
    ldrb  w11, [x19, x10]
    cmp   w11, #' '
    ccmp  w11, #9, #4, ne
    b.ne  541f
    add   x10, x10, #1
    b     54b
541: mov  x13, x10                       // x10 end of the margin. It changes there: a tab in front would swallow the spaces
    mov   x12, #0
    cbnz  w27, 56f
    mov   x14, x25
55: cmp   x13, x9
    b.ls  56f
    sub   x13, x13, #1
    sub   x12, x12, #1
    ldrb  w11, [x19, x13]
    cmp   w11, #9
    b.eq  56f                            // a tab is a whole step
    subs  x14, x14, #1
    b.ne  55b
56: cmp   x9, x13
    b.hs  561f
    ldrb  w11, [x19, x9]
    strb  w11, [x24], #1
    add   x9, x9, #1
    b     56b
561: mov  x9, x10
    cbz   w27, 57f
    mov   x12, x25
    mov   x14, x25
    mov   w11, #' '
562: strb w11, [x24], #1
    subs  x14, x14, #1
    b.ne  562b
57: cmp   x20, x21
    b.ne  58f
    ldr   x14, [sp, #40]
    cbz   x14, 571f
    mov   w11, #'1'
    strb  w11, [x24], #1
    add   x9, x9, x14
    sub   x12, x12, x14
    add   x12, x12, #1
571: str  x12, [sp, #24]
58: cmp   x9, x26
    b.hs  59f
    ldrb  w10, [x19, x9]
    strb  w10, [x24], #1
    add   x9, x9, #1
    b     58b
59: cmp   x26, x22
    b.hs  6f
    mov   w10, #10
    strb  w10, [x24], #1
    add   x20, x26, #1
    b     5b
6:  mov   x0, x23
    sub   x1, x24, x23
    sub   x9, x22, x21
    ldr   x10, [sp, #40]
    cmp   x1, x9
    ccmp  x10, #0, #0, eq
    b.eq  63f                            // nothing moved
    bl    nsutf
    cbz   x0, 61f
    mov   x26, x0
    ldr   x25, [sp, #32]
    mov   x0, x21
    mov   x1, x22
    mov   x2, x26
    bl    change
    mov   x20, x0
    mov   x0, x26
    msg   "length"
    add   x21, x20, x0                   // new end
    mov   x0, x26
    bl    _CFRelease
    mov   x0, x20                        // more lines: all of them are selected now
    sub   x1, x21, x20
    cbnz  x25, 62f
    ldp   x0, x1, [sp]                   // one: the same characters
    ldr   x9, [sp, #24]
    add   x0, x0, x9
    cmp   x0, x20
    csel  x0, x0, x20, gt
    sub   x9, x21, x0
    cmp   x1, x9
    csel  x1, x1, x9, lt
62: bl    choose
61: mov   x0, x23
    bl    _free
7:  mov   w0, #1
    RETN
63: mov   x0, x23
    bl    _free
    ldp   x9, x10, [sp, #16]             // Tab on selected blanks of one line is a tab
    ldr   x10, [sp, #32]
    orr   x9, x9, x10
    cmp   x9, #0
    ccmp  w27, #0, #4, eq
    cset  w0, eq
    RETN
8:  mov   w0, #0
    RETN

// column(x0 start of an item's line) -> x0 column of its marker, x1 column where a nested marker goes, x2 offset of the marker
FN column
    mov   x19, x0
    mov   x2, x0
    ldr   x0, [x28, #G_TEXT]
    ldr   x1, [x28, #G_LEN]
    bl    lineends
    mov   x2, x1
    mov   x1, x19
    ldr   x0, [x28, #G_TEXT]
    bl    item
    ldr   x8, [x28, #G_TEXT]
    sub   x10, x5, x0                    // behind the marker
    mov   x11, x10
1:  ldrb  w12, [x8, x5]                  // the text begins after one to four blanks; after more it is code, one blank away
    add   x5, x5, #1
    cmp   w12, #' '
    cinc  x11, x11, eq
    b.eq  1b
    cmp   w12, #9
    b.ne  2f
    orr   x11, x11, #3
    add   x11, x11, #1
    b     1b
2:  sub   x13, x11, x10
    sub   x13, x13, #1
    add   x10, x10, #1
    cmp   w12, #10                       // an empty item, or the end of the text
    ccmp  x13, #3, #2, hi
    csel  x10, x11, x10, ls
    mov   x2, x1
    sub   x0, x1, x0
    mov   x1, x10
    RETN

// lineend(x0 text, x1 limit, x2 offset) -> x0 offset of the next LF, or the limit. Leaf.
lineend:
    cmp   x2, x1
    b.hs  1f
    ldrb  w9, [x0, x2]
    cmp   w9, #10
    b.eq  1f
    add   x2, x2, #1
    b     lineend
1:  mov   x0, x2
    ret

FN l_delete, 16                          // deleteLine: all selected lines. The caret keeps its column in the line that comes in their place
    mov   x0, sp
    bl    region
    cbz   w0, 8f
    mov   x19, x1
    mov   x20, x2
    ldr   x0, [x28, #G_TEXT]
    bl    app_b2u
    ldr   x9, [sp]
    sub   x21, x9, x0                    // the column
    mov   x1, x19
    mov   x2, x20
    ldr   x9, [x28, #G_LEN]
    cmp   x2, x9
    b.hs  1f
    add   x2, x2, #1                     // with its LF
    b     2f
1:  cbz   x1, 2f                         // the last line takes the LF in front
    sub   x1, x1, #1
2:  cmp   x1, x2
    b.eq  8f
    mov   x0, x1
    mov   x1, x2
    ns    x2, ""
    bl    change
    mov   x22, x0
    bl    app_sync
    ldr   x19, [x28, #G_TEXT]
    mov   x0, x19
    ldr   x1, [x28, #G_LEN]
    mov   x2, x22
    bl    app_u2b
    mov   x2, x0
    mov   x0, x19
    ldr   x1, [x28, #G_LEN]
    bl    lineends
    mov   x20, x0
    sub   x1, x1, x0
    add   x0, x19, x0
    bl    app_b2u
    cmp   x21, x0
    csel  x21, x21, x0, lo
    mov   x0, x19
    mov   x1, x20
    bl    app_b2u
    add   x20, x0, x21
    cbz   x21, 3f
    ldr   x0, [x28, #G_ST]               // not into the middle of a character
    msg   "string"
    mov   x19, x0
    msg   "length"
    cmp   x20, x0
    b.hs  3f
    mov   x0, x19
    mov   x2, x20
    msg   "rangeOfComposedCharacterSequenceAtIndex:"
    mov   x20, x0
3:  mov   x0, x20
    mov   x1, #0
    bl    choose
    RETN
8:  BEEP
    RETN

// l_line(x0 number from 1): caret to the start of that line, or of the last one
FN l_line
    mov   x1, #1
    bl    l_place
    RETN

// l_place(x0 line, x1 column in characters): no farther than the end of that line
FN l_place
    mov   x19, x0
    mov   x20, x1
    bl    app_sync
    ldr   x0, [x28, #G_TEXT]
    ldr   x9, [x28, #G_LEN]
    mov   x1, #0                         // start of the line
    mov   x10, #0
1:  subs  x19, x19, #1
    b.le  3f
2:  cmp   x10, x9
    b.hs  3f
    ldrb  w11, [x0, x10]
    add   x10, x10, #1
    cmp   w11, #10
    b.ne  2b
    mov   x1, x10
    b     1b
3:  subs  x20, x20, #1
    b.ls  5f
    cmp   x1, x9
    b.hs  5f
    ldrb  w11, [x0, x1]
    cmp   w11, #10
    b.eq  5f
4:  add   x1, x1, #1                     // the rest of a character of more bytes
    ldrb  w11, [x0, x1]
    and   w11, w11, #0xc0
    cmp   w11, #0x80
    b.eq  4b
    b     3b
5:  bl    app_b2u
    mov   x19, x0
    bl    r_note
    ldr   x0, [x28, #G_TV]
    msg   "breakUndoCoalescing"
    mov   x0, x19
    mov   x1, #0
    bl    app_show
    RETN

// where(x0 C string, x1 line of the caret) -> x0 line, x1 column, both from 1; line 0 = not readable.
// 12   12:5   +3 and -3 from the line of the caret, which can have a column too. Leaf.
.set WHERE_MOST, 1 << 40
where:
    mov   x8, x0
    mov   x15, #WHERE_MOST
    mov   w14, #0                        // the sign
1:  ldrb  w9, [x8], #1
    cmp   w9, #' '
    b.eq  1b
    cmp   w9, #'+'
    mov   w10, #'-'
    ccmp  w9, w10, #4, ne
    b.ne  2f
    mov   w14, w9
    ldrb  w9, [x8], #1
2:  mov   x0, #0
    mov   x11, #10
    sub   w10, w9, #'0'
    cmp   w10, #9
    b.hi  8f
3:  madd  x0, x0, x11, x10
    cmp   x0, x15
    csel  x0, x0, x15, lo
    ldrb  w9, [x8], #1
    sub   w10, w9, #'0'
    cmp   w10, #9
    b.ls  3b
    cbz   w14, 5f
    cmp   w14, #'+'
    b.eq  4f
    subs  x0, x1, x0                     // in front of the text: its first line
    csinc x0, x0, xzr, gt
    b     5f
4:  add   x0, x1, x0
5:  cbz   x0, 8f
    mov   x1, #1
    cmp   w9, #':'
    b.ne  7f
    ldrb  w9, [x8], #1
    mov   x1, #0
6:  sub   w10, w9, #'0'
    cmp   w10, #9
    b.hi  61f
    madd  x1, x1, x11, x10
    cmp   x1, x15
    csel  x1, x1, x15, lo
    ldrb  w9, [x8], #1
    b     6b
61: cmp   x1, #0                         // 12: and 12:0 are the start of the line
    csinc x1, x1, xzr, ne
7:  cbz   w9, 9f
    cmp   w9, #' '
    b.ne  8f
    ldrb  w9, [x8], #1
    b     7b
8:  mov   x0, #0
9:  ret

// l_now() -> x0 line of the caret, x1 lines of the text
FN l_now
    bl    app_sync
    bl    caret
    mov   x1, x0
    ldr   x0, [x28, #G_TEXT]
    bl    newlines
    mov   x19, x0
    ldr   x0, [x28, #G_TEXT]
    ldr   x1, [x28, #G_LEN]
    bl    newlines
    add   x1, x0, #1
    add   x0, x19, #1
    RETN

// named(x0 C string, x1 32 bytes) -> x0 C string, there: the 120:5 of "name.md:120:5: words", as grep and compilers write it, or
// the 120 of "120:words"; 0 if there is none. A name ends in a letter, or has a dot or a slash: 10:30 is a time. Leaf.
named:
    mov   x7, x0
11: ldrb  w9, [x7], #1
    sub   w10, w9, #'0'
    cmp   w10, #9
    b.ls  11b
    cmp   w9, #':'
    b.ne  12f
    sub   x10, x7, x0
    cmp   x10, #1
    b.eq  12f
    ldrb  w9, [x7]
    sub   w10, w9, #'0'
    cmp   w10, #9
    b.hi  3f
12: mov   w8, #0                         // 1: a dot or a slash since the last blank
    mov   w7, #0                         // the character in front
1:  ldrb  w9, [x0], #1
    cbz   w9, 8f
    cmp   w9, #' '
    csel  w8, wzr, w8, eq
    cmp   w9, #'.'
    csinc w8, w8, wzr, ne
    cmp   w9, #'/'
    csinc w8, w8, wzr, ne
    cmp   w9, #':'
    b.ne  2f
    cmp   w7, #'@'                       // letters stand behind it
    cset  w10, hi
    orr   w10, w10, w8
    cbz   w10, 2f
    ldrb  w10, [x0]
    sub   w10, w10, #'0'
    cmp   w10, #9
    b.ls  3f
2:  mov   w7, w9
    b     1b
3:  mov   x11, x1
    mov   w12, #0                        // colons
    add   x13, x1, #31
4:  ldrb  w9, [x0], #1
    cmp   x11, x13
    b.hs  8f
    sub   w10, w9, #'0'
    cmp   w10, #9
    b.ls  5f
    cmp   w9, #':'
    b.ne  6f
    cbnz  w12, 6f
    mov   w12, #1
5:  strb  w9, [x11], #1
    b     4b
6:  strb  wzr, [x11]
    mov   x0, x1
    ret
8:  mov   x0, #0
    ret

// l_to(x0 C string): go to the line and column that it names -> w0 0 if it names none
FN l_to, 32
    mov   x19, x0
    bl    l_now
    mov   x20, x0
    mov   x1, x0
    mov   x0, x19
    bl    where
    cbnz  x0, 1f
    mov   x0, x19
    mov   x1, sp
    bl    named
    cbz   x0, 9f
    mov   x1, x20
    bl    where
    cbz   x0, 9f
1:  bl    l_place
    mov   w0, #1
9:  RETN

// l_hint() -> x0 NSString, what the panel of Go to Line says
FN l_hint, 192
    bl    l_now
    stp   x0, x1, [sp]
    add   x0, sp, #32
    mov   x1, #160
    cstr  x2, "The caret is in line %llu of %llu.\n12:5 is line 12, column 5. +5 and -5 count from the caret."
    bl    _snprintf
    add   x0, sp, #32
    bl    nsc
    RETN

FN l_goto                                // goToLine:
    ldr   w9, [x28, #G_READER]
    cbnz  w9, 9f
    cls   x0, NSAlert
    bl    _objc_opt_new
    mov   x19, x0
    ns    x2, "Go to Line"
    msg   "setMessageText:"
    bl    l_hint
    mov   x2, x0
    mov   x0, x19
    msg   "setInformativeText:"
    mov   x0, x19
    ns    x2, "Go"
    msg   "addButtonWithTitle:"
    mov   x0, x19
    ns    x2, "Cancel"
    msg   "addButtonWithTitle:"
    cls   x0, NSTextField
    bl    _objc_alloc
    rect  0, 0, 200, 24
    msg   "initWithFrame:"
    mov   x20, x0
    ns    x2, "Line, or line:column"
    msg   "setPlaceholderString:"
    mov   x0, x19
    mov   x2, x20
    msg   "setAccessoryView:"
    mov   x0, x19
    msg   "window"
    mov   x2, x20
    msg   "setInitialFirstResponder:"
    mov   x0, x19
    msg   "runModal"
    mov   x21, x0
    mov   x0, x20
    msg   "stringValue"                  // autoreleased: it outlives the field
    mov   x22, x0
    mov   x0, x20
    bl    _objc_release
    mov   x0, x19
    bl    _objc_release
    cmp   x21, #1000                     // the first button
    b.ne  9f
    mov   x0, x22
    msg   "UTF8String"
    cbz   x0, 8f
    bl    l_to
    cbz   w0, 8f
9:  RETN
8:  BEEP
    RETN

FN l_next                                // nextHeading:
    mov   w0, #1
    bl    heading
    RETN
FN l_previous                            // previousHeading: from inside a section to its own heading first
    mov   w0, #0
    bl    heading
    RETN

// heading(w0 1 next, 0 previous)
FN heading
    mov   w19, w0
    ldr   w9, [x28, #G_READER]
    cbnz  w9, 9f
    ldr   w9, [x28, #G_DIRTY]
    ldr   w10, [x28, #G_LATE]
    orr   w9, w9, w10
    cbz   w9, 1f
    bl    app_refresh
1:  ldr   x0, [x28, #G_TV]
    msg   "selectedRange"
    mov   x2, x0
    ldr   x0, [x28, #G_TEXT]
    ldr   x1, [x28, #G_LEN]
    bl    app_u2b
    mov   x20, x0
    mov   x2, x0
    ldr   x0, [x28, #G_TEXT]
    ldr   x1, [x28, #G_LEN]
    bl    lineends
    mov   x21, x0                        // start of the caret's line
    mov   x0, x20
    bl    here
    cbz   w19, 2f
    add   x0, x0, #1
    b     3f
2:  tbnz  x0, #63, 8f
    ldr   x9, [x28, #G_ENT]
    add   x10, x0, x0, lsl #1
    add   x9, x9, x10, lsl #3
    ldr   w9, [x9, #4]
    cmp   x9, x21                        // the caret is on that heading
    b.lo  3f
    subs  x0, x0, #1
    b.lt  8f
3:  ldr   x9, [x28, #G_NTOC]
    cmp   x0, x9
    b.hs  8f
    bl    app_jump
9:  RETN
8:  BEEP
    RETN

FN l_ontop                               // keepOnTop:
    ldr   x0, [x28, #G_WIN]
    msg   "level"
    mov   x9, #3                         // NSFloatingWindowLevel
    cmp   x0, #0
    csel  x2, x9, xzr, eq
    ldr   x0, [x28, #G_WIN]
    msg   "setLevel:"
    RETN


// ================================================================ moving and copying lines

// swap(x0 from, x1 its end, x2 from, x3 its end) -> x0 malloc'd NSString: the first part, LF, the second; 0 = no memory
FN swap
    mov   x19, x0
    sub   x20, x1, x0
    mov   x21, x2
    sub   x22, x3, x2
    add   x0, x20, x22
    add   x0, x0, #1
    bl    _malloc
    cbz   x0, 9f
    mov   x23, x0
    ldr   x24, [x28, #G_TEXT]
    add   x1, x24, x19
    mov   x2, x20
    bl    _memcpy
    add   x0, x23, x20
    mov   w9, #10
    strb  w9, [x0], #1
    add   x1, x24, x21
    mov   x2, x22
    bl    _memcpy
    mov   x0, x23
    add   x1, x20, x22
    add   x1, x1, #1
    bl    nsutf
    mov   x24, x0
    mov   x0, x23
    bl    _free
    mov   x0, x24
9:  RETN

// put_lines(x0 from byte, x1 to byte, x2 +1 NSString, x3 selection of 16 bytes, x4 units it goes on): one undo step
FN put_lines
    mov   x19, x2
    ldp   x20, x21, [x3]
    add   x20, x20, x4
    bl    change
    mov   x0, x19
    bl    _CFRelease
    ldr   x0, [x28, #G_ST]               // the selection may have ended behind an LF that the last line does not have
    msg   "length"
    cmp   x20, x0
    csel  x20, x20, x0, ls
    sub   x9, x0, x20
    cmp   x21, x9
    csel  x21, x21, x9, ls
    mov   x0, x20
    mov   x1, x21
    bl    choose
    ldr   x0, [x28, #G_TV]
    mov   x2, x20
    mov   x3, x21
    msg   "scrollRangeToVisible:"
    RETN

FN l_up, 16                              // moveLineUp: the selected lines change place with the one above
    mov   x0, sp
    bl    region
    cbz   w0, 8f
    cbz   x1, 8f
    mov   x21, x1
    mov   x22, x2
    ldr   x19, [x28, #G_TEXT]
    sub   x23, x21, #1                   // end of the line above
    mov   x20, x23                       // and its start
1:  cbz   x20, 2f
    sub   x9, x20, #1
    ldrb  w10, [x19, x9]
    cmp   w10, #10
    b.eq  2f
    mov   x20, x9
    b     1b
2:  add   x0, x19, x20
    sub   x1, x21, x20
    bl    app_b2u
    neg   x24, x0
    mov   x0, x21
    mov   x1, x22
    mov   x2, x20
    mov   x3, x23
    bl    swap
    cbz   x0, 8f
    mov   x2, x0
    mov   x0, x20
    mov   x1, x22
    mov   x3, sp
    mov   x4, x24
    bl    put_lines
    RETN
8:  BEEP
    RETN

FN l_down, 16                            // moveLineDown:
    mov   x0, sp
    bl    region
    cbz   w0, 8f
    ldr   x9, [x28, #G_LEN]
    cmp   x2, x9
    b.hs  8f
    mov   x21, x1
    mov   x22, x2
    ldr   x19, [x28, #G_TEXT]
    mov   x0, x19
    mov   x1, x9
    add   x2, x22, #1
    bl    lineend
    mov   x23, x0                        // end of the line below
    add   x0, x19, x22
    sub   x1, x23, x22
    bl    app_b2u
    mov   x24, x0
    add   x0, x22, #1
    mov   x1, x23
    mov   x2, x21
    mov   x3, x22
    bl    swap
    cbz   x0, 8f
    mov   x2, x0
    mov   x0, x21
    mov   x1, x23
    mov   x3, sp
    mov   x4, x24
    bl    put_lines
    RETN
8:  BEEP
    RETN

FN l_double, 16                          // duplicateLine: the copy stands below and is the one that is selected
    mov   x0, sp
    bl    region
    cbz   w0, 8f
    mov   x21, x1
    mov   x22, x2
    ldr   x0, [x28, #G_TEXT]
    add   x0, x0, x21
    sub   x1, x22, x21
    bl    app_b2u
    add   x24, x0, #1
    mov   x0, x22
    mov   x1, x22
    mov   x2, x21
    mov   x3, x22
    bl    swap
    cbz   x0, 8f
    mov   x2, x0
    mov   x0, x22
    mov   x1, x22
    mov   x3, sp
    mov   x4, x24
    bl    put_lines
    RETN
8:  BEEP
    RETN

// codeBlock: fences around the selected lines, longer than any row of backticks in them, with the margin of the first line.
// The caret goes behind the first fence, for the language; with nothing in the lines it goes between the fences.
FN l_fence, 16
    ldr   w9, [x28, #G_KIND]
    cbnz  w9, 8f
    mov   x0, sp
    bl    region
    cbz   w0, 8f
    mov   x21, x1
    mov   x22, x2
    ldr   x19, [x28, #G_TEXT]
    mov   x23, #0                        // margin
1:  add   x9, x21, x23
    cmp   x9, x22
    b.hs  2f
    ldrb  w10, [x19, x9]
    cmp   w10, #' '
    ccmp  w10, #9, #4, ne
    b.ne  2f
    add   x23, x23, #1
    b     1b
2:  cmp   x23, #0
    b.eq  23f
    mov   x0, x19                        // more than three blanks further in than the item around it, a fence would be code itself
    mov   x1, x21
    mov   x2, #0
    mov   x3, x23
    bl    parent
    mov   x24, #0
    tbnz  x0, #63, 21f
    bl    column
    mov   x24, x1
    add   x9, x24, #3
    b     22f
21: ldrb  w10, [x19, x21]
    cmp   w10, #9
    b.eq  221f
    mov   x9, #3
22: cmp   x23, x9
    b.ls  23f
221: mov  x23, x24
23: mov   x24, #2                        // longest row of backticks
    mov   x11, #0
    mov   w25, #0                        // 1 = something is in the lines
    mov   x9, x21
3:  cmp   x9, x22
    b.hs  5f
    ldrb  w10, [x19, x9]
    add   x9, x9, #1
    cmp   w10, #' '
    csinc w25, w25, wzr, ls
    add   x11, x11, #1
    cmp   w10, #'`'
    csel  x11, x11, xzr, eq
    cmp   x11, x24
    csel  x24, x11, x24, hi
    b     3b
5:  add   x24, x24, #1                   // the fence
    sub   x9, x22, x21
    add   x0, x23, x24
    add   x0, x9, x0, lsl #1
    add   x0, x0, #2
    mov   x20, x0
    bl    _malloc
    cbz   x0, 8f
    mov   x26, x0
    add   x1, x19, x21
    mov   x2, x23
    bl    _memcpy
    add   x0, x26, x23
    mov   w1, #'`'
    mov   x2, x24
    bl    _memset
    add   x0, x0, x24
    mov   w9, #10
    strb  w9, [x0], #1
    add   x1, x19, x21
    sub   x2, x22, x21
    mov   x27, x2
    bl    _memcpy
    add   x0, x0, x27
    mov   w9, #10
    strb  w9, [x0], #1
    mov   x1, x26
    add   x2, x23, x24
    bl    _memcpy
    mov   x0, x26
    mov   x1, x20
    bl    nsutf
    mov   x20, x0
    mov   x0, x26
    bl    _free
    cbz   x20, 8f
    mov   x0, x21
    mov   x1, x22
    mov   x2, x20
    bl    change
    add   x0, x0, x23
    add   x0, x0, x24
    cbnz  w25, 6f
    add   x0, x0, x27                    // spaces and tabs only: bytes are units
    add   x0, x0, #1
6:  mov   x1, #0
    bl    choose
    mov   x0, x20
    bl    _CFRelease
    RETN
8:  BEEP
    RETN

// blank(x0 text, x1 from, x2 to) -> w0 1 if nothing but spaces and tabs is there. Leaf.
blank:
    cmp   x1, x2
    b.hs  1f
    ldrb  w9, [x0, x1]
    add   x1, x1, #1
    cmp   w9, #' '
    b.eq  blank
    cmp   w9, #9
    b.eq  blank
    mov   w0, #0
    ret
1:  mov   w0, #1
    ret

// insertRule: --- below the line, with an empty line in front: right under a text it would make that a heading
FN l_rule, 16
    ldr   w9, [x28, #G_KIND]
    cbnz  w9, 8f
    mov   x0, sp
    bl    region
    cbz   w0, 8f
    mov   x21, x1
    mov   x22, x2
    ldr   x19, [x28, #G_TEXT]
    mov   x0, x19
    ldr   x1, [x28, #G_LEN]              // the last selected line
    mov   x2, x22
    bl    lineends
    mov   x23, x0
    mov   x0, x19
    mov   x1, x23
    mov   x2, x22
    bl    blank
    cstr  x24, "\n\n---\n"
    mov   x21, x22
    cbz   w0, 1f
    mov   x21, x23                       // an empty line gives its place
    cstr  x24, "---\n"
    cbz   x23, 1f
    mov   x0, x19
    ldr   x1, [x28, #G_LEN]
    sub   x2, x23, #1
    bl    lineends
    mov   x2, x1
    mov   x1, x0
    mov   x0, x19
    bl    blank
    cbnz  w0, 1f
    cstr  x24, "\n---\n"
1:  mov   x0, x24
    bl    _strlen
    mov   x25, x0
    ldr   x9, [x28, #G_LEN]              // the line end that is there already serves
    cmp   x22, x9
    cset  x9, lo
    sub   x1, x25, x9
    mov   x0, x24
    bl    nsutf
    cbz   x0, 8f
    mov   x26, x0
    mov   x0, x21
    mov   x1, x22
    mov   x2, x26
    bl    change
    add   x20, x0, x25
    mov   x0, x26
    bl    _CFRelease
    mov   x0, x20
    mov   x1, #0
    bl    choose
    ldr   x0, [x28, #G_TV]
    mov   x2, x20
    mov   x3, #0
    msg   "scrollRangeToVisible:"
    RETN
8:  BEEP
    RETN

// signs(x0 first character of a line that is joined) -> x0 the same, or behind the marker of a list item with its box, or the # of
// a heading. The parser says what is one: "1986. " in a paragraph is text, and so is all in code. G_SB is of this text.
FN signs
    mov   x19, x0
    ldr   x21, [x28, #G_TEXT]
    ldr   x9, [x28, #G_SB]
    ldrb  w20, [x9, x19]
    mov   w0, w20
    bl    incode
    cbnz  w0, 9f
    ldrb  w9, [x21, x19]
    cmp   w9, #'#'
    b.ne  3f
    mov   x10, x19
1:  add   x10, x10, #1
    ldrb  w9, [x21, x10]
    cmp   w9, #'#'
    b.eq  1b
    sub   x11, x10, x19
    cmp   x11, #6
    b.hi  9f
    cmp   w9, #' '
    ccmp  w9, #9, #4, ne
    b.ne  9f
2:  add   x10, x10, #1
    ldrb  w9, [x21, x10]
    cmp   w9, #' '
    ccmp  w9, #9, #4, ne
    b.eq  2b
    mov   x0, x10
    RETN
3:  lsr   w10, w20, #5
    tst   w20, #4                        // in a table the letters are of one width
    ccmp  w10, #R_LIST, #0, eq
    b.ne  9f
    mov   x0, x21
    ldr   x1, [x28, #G_LEN]
    mov   x2, x19
    bl    lineend
    mov   x20, x0
    add   x9, x19, #1                    // a marker with nothing behind it
    cmp   x9, x20
    b.eq  4f
    mov   x2, x0
    mov   x0, x21
    mov   x1, x19
    bl    item
    cmp   x1, x19
    b.ne  9f
    mov   x20, x2
4:  mov   x0, x20
    RETN
9:  mov   x0, x19
    RETN

// joinLines: the selected lines, or this one and the next, become one line with one space at each joint. Margins and, in a quote,
// quote marks go; in Markdown the markers of items and headings too. The caret stands at the last joint.
// sp: 0 selection, 16 the last joint, 24 1 if the text is Markdown that was parsed
FN l_join, 32
    mov   x0, sp
    bl    region
    cbz   w0, 8f
    mov   x21, x1
    mov   x22, x2
    ldr   x19, [x28, #G_TEXT]
    ldr   x20, [x28, #G_LEN]
    add   x0, x19, x21
    sub   x1, x22, x21
    bl    newlines
    cbnz  x0, 1f
    cmp   x22, x20                       // the last line has none to take
    b.hs  8f
    mov   x0, x19
    mov   x1, x20
    add   x2, x22, #1
    bl    lineend
    mov   x22, x0
1:  mov   x0, x19
    mov   x1, x21
    mov   x2, x22
    bl    item
    sub   x9, x0, x21
    ldr   w10, [x28, #G_KIND]
    cmp   w10, #0
    csel  x27, x9, xzr, eq               // not 0: a quote
    ldr   x9, [x28, #G_MAX]
    ccmp  x20, x9, #2, eq
    cset  w9, ls
    str   x9, [sp, #24]
    cbz   w9, 11f
    ldr   w9, [x28, #G_DIRTY]
    ldr   w10, [x28, #G_LATE]
    orr   w9, w9, w10
    cbz   w9, 11f
    bl    app_refresh
    ldr   x19, [x28, #G_TEXT]
11:
    sub   x0, x22, x21
    add   x0, x0, #1
    bl    _malloc
    cbz   x0, 8f
    mov   x23, x0
    mov   x24, x0                        // write
    mov   x25, x21                       // read
    str   x23, [sp, #16]                 // the last joint
2:  cmp   x25, x22
    b.hs  5f
    ldrb  w9, [x19, x25]
    add   x25, x25, #1
    cmp   w9, #10
    b.eq  3f
    strb  w9, [x24], #1
    b     2b
3:  cmp   x24, x23                       // blanks at the end of the line go
    b.ls  31f
    ldurb w9, [x24, #-1]
    cmp   w9, #' '
    ccmp  w9, #9, #4, ne
    b.ne  31f
    sub   x24, x24, #1
    b     3b
31: str   x24, [sp, #16]
    cbz   x27, 32f
    mov   x0, x19
    mov   x1, x25
    mov   x2, x22
    bl    item
    mov   x25, x0
32: cmp   x25, x22
    b.hs  5f
    ldrb  w9, [x19, x25]
    cmp   w9, #' '
    ccmp  w9, #9, #4, ne
    b.ne  4f
    add   x25, x25, #1
    b     32b
4:  cmp   w9, #10
    b.eq  2b                             // an empty line gives no space
    cmp   x24, x23
    b.eq  2b
    ldr   x9, [sp, #24]
    cbz   x9, 41f
    mov   x0, x25
    bl    signs
    mov   x25, x0
    cmp   x25, x22
    b.hs  5f
    ldrb  w9, [x19, x25]
    cmp   w9, #10
    b.eq  2b
41:
    mov   w9, #' '
    strb  w9, [x24], #1
    b     2b
5:  mov   x0, x23
    sub   x1, x24, x23
    bl    nsutf
    mov   x26, x0
    mov   x0, x23
    ldr   x1, [sp, #16]
    sub   x1, x1, x23
    bl    app_b2u
    mov   x25, x0
    mov   x0, x23
    bl    _free
    cbz   x26, 8f
    mov   x0, x21
    mov   x1, x22
    mov   x2, x26
    bl    change
    add   x20, x0, x25
    mov   x0, x26
    bl    _CFRelease
    mov   x0, x20
    mov   x1, #0
    bl    choose
    RETN
8:  BEEP
    RETN
