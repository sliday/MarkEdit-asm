// qol.s: small comforts of the window. The ranked list is ../QOL.md. Everything here runs on a command, on Return, on a paste
// or on a hover, never on a plain key press; text is always changed through `replace` or insertText, so undo knows it.
.include "app_defs.inc"
.include "view_defs.inc"
.globl mail, q_setup, q_start, q_command, q_surround, q_paste, q_paste_link, q_valid, q_note, q_noted, q_name, q_heading, q_reload, q_active, q_new, q_revert, codeline, headof, q_line
.globl q_trim, q_empty, q_asks, q_same, q_fill, q_pinch, q_word, q_folder, q_spelled, q_nobreak, q_tasks, editable, remember, remembered, item, lineends, incode, listmark, choose, q_read, q_spell, q_split
.globl q_ruler, q_paste_block, back, place, liney, q_last, q_pick, samefile, q_reveal, q_copypath, q_link, q_task, q_bigger, q_smaller, q_actual, q_zoom, q_tip, q_words, q_recent, q_recents, q_nokeys, q_clear, q_keep, words_of, q_leave, q_return
.text

.macro BEEP                              // silent in the self-test
    ldr   w9, [x28, #G_TEST]
    cbnz  w9, Lbp\@
    bl    _NSBeep
Lbp\@:
.endm

// ================================================================ list items

// item(x0 text, x1 start of the line, x2 end of the line) -> x0 behind the quote marks, x1 list marker or -1, x2 content,
// x3 the character between the brackets of a to-do or -1, x4 number or -1, x5 behind the marker. Offsets in the text. Leaf.
// Without a marker x2 to x5 mean nothing. Reads at most 3 bytes past the end of the line: there is slack behind the text.
item:
    mov   x8, x1                         // behind the quote marks
1:  mov   x9, x8
2:  ldrb  w10, [x0, x9]
    cmp   w10, #' '
    b.ne  3f
    add   x9, x9, #1
    b     2b
3:  cmp   w10, #'>'
    b.ne  4f
    add   x8, x9, #1
    ldrb  w10, [x0, x8]
    cmp   w10, #' '
    cinc  x8, x8, eq
    b     1b
4:  mov   x9, x8
5:  ldrb  w10, [x0, x9]
    cmp   w10, #' '
    ccmp  w10, #9, #4, ne
    b.ne  6f
    add   x9, x9, #1
    b     5b
6:  mov   x11, x9                        // marker
    mov   x4, #-1
    cmp   w10, #'-'
    b.eq  8f
    cmp   w10, #'+'
    b.eq  8f
    cmp   w10, #'*'
    b.eq  8f
    mov   x4, #0
7:  ldrb  w10, [x0, x9]
    sub   w12, w10, #'0'
    cmp   w12, #9
    b.hi  71f
    mov   w13, #10
    madd  x4, x4, x13, x12
    add   x9, x9, #1
    sub   x12, x9, x11
    cmp   x12, #9
    b.ls  7b
    b     Lno
71: cmp   x9, x11
    b.eq  Lno
    cmp   w10, #'.'
    b.eq  81f
    cmp   w10, #')'
    b.ne  Lno
    b     81f
8:  mov   x12, #0                        // a rule like "- - -" is no item
    mov   x13, x11
82: cmp   x13, x2
    b.hs  83f
    ldrb  w14, [x0, x13]
    add   x13, x13, #1
    cmp   w14, w10
    cinc  x12, x12, eq
    b.eq  82b
    cmp   w14, #' '
    ccmp  w14, #9, #4, ne
    b.eq  82b
    b     81f
83: cmp   x12, #2
    b.hs  Lno
81: add   x9, x9, #1
    mov   x5, x9
    ldrb  w10, [x0, x9]
    cmp   w10, #' '
    ccmp  w10, #9, #4, ne
    b.ne  Lno
9:  ldrb  w10, [x0, x9]
    cmp   w10, #' '
    ccmp  w10, #9, #4, ne
    b.ne  10f
    add   x9, x9, #1
    b     9b
10: mov   x3, #-1
    cmp   w10, #'['
    b.ne  12f
    add   x12, x0, x9
    ldrb  w13, [x12, #1]
    orr   w14, w13, #0x20                // X or x; a space stays
    mov   w10, #' '
    cmp   w14, #'x'
    ccmp  w13, w10, #4, ne
    b.ne  12f
    ldrb  w13, [x12, #2]
    cmp   w13, #']'
    b.ne  12f
    ldrb  w13, [x12, #3]
    cmp   w13, #' '
    ccmp  w13, #9, #4, ne
    b.eq  11f
    add   x14, x9, #3
    cmp   x14, x2
    b.ne  12f
11: add   x3, x9, #1
    add   x9, x9, #3
13: ldrb  w13, [x0, x9]
    cmp   w13, #' '
    ccmp  w13, #9, #4, ne
    b.ne  12f
    add   x9, x9, #1
    b     13b
12: mov   x0, x8
    mov   x1, x11
    mov   x2, x9
    ret
Lno:
    mov   x0, x8
    mov   x1, #-1
    ret

// lineends(x0 text, x1 length, x2 offset) -> x0 start, x1 end (at the LF or the end of the text) of that line. Leaf.
lineends:
    mov   x8, x2
1:  cbz   x8, 2f
    sub   x9, x8, #1
    ldrb  w10, [x0, x9]
    cmp   w10, #10
    b.eq  2f
    mov   x8, x9
    b     1b
2:  cmp   x2, x1
    b.hs  3f
    ldrb  w10, [x0, x2]
    cmp   w10, #10
    b.eq  3f
    add   x2, x2, #1
    b     2b
3:  mov   x0, x8
    mov   x1, x2
    ret

// incode(w0 markdown style byte) -> w0 1 in a code block, 2 in inline code. Leaf.
incode:
    cmp   w0, #STYLE_UNKNOWN
    b.eq  1f
    tbz   w0, #2, 1f
    lsr   w8, w0, #5
    mov   w0, #1
    cmp   w8, #R_DIM
    b.ls  2f
    mov   w0, #2
    cmp   w8, #R_CODE
    b.eq  2f
1:  mov   w0, #0
2:  ret

// listmark(x0 marker byte in G_TEXT) -> w0 0 if the parser says that it starts no list: "1986. " inside a paragraph.
// A marker with nothing behind it cannot follow a paragraph either, but Return and Tab leave one there in a list: it counts
// if there is an item around it, a number only up to two digits.
FN listmark
    mov   x19, x0
    mov   x1, x0
    ldr   x0, [x28, #G_TEXT]
    bl    app_b2u
    ldr   x9, [x28, #G_CURLEN]
    cmp   x0, x9
    b.hs  1f
    ldr   x9, [x28, #G_CUR]
    ldrb  w9, [x9, x0]
    cmp   w9, #STYLE_UNKNOWN
    b.eq  1f
    lsr   w9, w9, #5
    cmp   w9, #R_LIST
    b.eq  1f
    ldr   x20, [x28, #G_TEXT]
    mov   x0, x20
    ldr   x1, [x28, #G_LEN]
    mov   x2, x19
    bl    lineends
    mov   x21, x0
    mov   x22, x1
    mov   x2, x1
    mov   x1, x0
    mov   x0, x20
    bl    item
    cmp   x2, x22                        // x2 stops at the LF, or behind the text
    b.lo  8f
    cmp   x4, #99
    b.gt  8f
    sub   x3, x1, x0
    sub   x2, x0, x21
    mov   x0, x20
    mov   x1, x21
    bl    parent
    tbz   x0, #63, 1f
8:  mov   w0, #0
    RETN
1:  mov   w0, #1                         // not painted yet
    RETN

// editable() -> w0 1 if markdown source is on screen and no input method is composing
FN editable
    ldr   w9, [x28, #G_KIND]
    ldr   w10, [x28, #G_READER]
    orr   w9, w9, w10
    mov   w0, #0
    cbnz  w9, 9f
    ldr   x0, [x28, #G_TV]
    msg   "hasMarkedText"
    and   w0, w0, #1
    eor   w0, w0, #1
9:  RETN

// insert(x0 NSString) at the selection, as typed text
FN insert
    mov   x2, x0
    mov   x3, #-1                        // NSNotFound
    lsr   x3, x3, #1
    mov   x4, #0
    ldr   x0, [x28, #G_TV]
    msg   "insertText:replacementRange:"
    ldr   x0, [x28, #G_TV]
    msg   "selectedRange"
    mov   x2, x0
    mov   x3, x1
    ldr   x0, [x28, #G_TV]
    msg   "scrollRangeToVisible:"
    RETN

// newline() -> w0 1 if Return is done: the next list item or quote line. On an empty item: one level out, or the end of the list.
.set NL_MOST, 200                        // bytes in front of the content
FN newline, 336
    str   xzr, [sp, #304]                // 1: the new marks replace this line
    bl    editable
    cbz   w0, 9f
    ldr   x0, [x28, #G_TV]
    msg   "selectedRange"
    cbnz  x1, 8f
    mov   x27, x0                        // caret in units
    bl    app_sync
    ldr   x20, [x28, #G_LEN]
    ldr   x9, [x28, #G_MAX]
    cmp   x20, x9
    b.hi  8f
    ldr   x19, [x28, #G_TEXT]
    mov   x0, x19
    mov   x1, x20
    mov   x2, x27
    bl    app_u2b
    mov   x21, x0                        // caret in bytes
    mov   x0, x19
    mov   x1, x20
    mov   x2, x21
    bl    lineends
    mov   x22, x0
    mov   x23, x1
    add   x0, x19, x22                   // inside a code block Return is Return
    sub   x1, x21, x22
    bl    app_b2u
    sub   x24, x27, x0                   // start of the line in units
    ldr   x9, [x28, #G_CURLEN]
    cmp   x24, x9
    b.hs  8f
    ldr   x9, [x28, #G_CUR]
    ldrb  w0, [x9, x24]
    bl    incode
    cbnz  w0, 8f
    mov   x0, x19
    mov   x1, x22
    mov   x2, x23
    bl    item
    mov   x25, x0                        // behind the quote marks
    mov   x26, x1
    tbnz  x1, #63, 11f
    stp   x2, x3, [sp, #272]
    stp   x4, x5, [sp, #288]
    mov   x0, x1
    bl    listmark
    ldp   x2, x3, [sp, #272]
    ldp   x4, x5, [sp, #288]
    cbz   w0, 8f
    b     1f
11:
    cmp   x25, x22                       // no list: a quote?
    b.eq  8f
    mov   x2, x25
1:  cmp   x21, x2                        // the caret stands in the marks
    b.lo  8f
    sub   x9, x2, x22
    cmp   x9, #NL_MOST
    b.hi  8f
    mov   x9, x2                         // nothing behind them: this line ends the list
2:  cmp   x9, x23
    b.hs  5f
    ldrb  w10, [x19, x9]
    add   x9, x9, #1
    cmp   w10, #' '
    ccmp  w10, #9, #4, ne
    b.eq  2b
21: mov   x20, sp                        // LF, what stands before the marker, the marker, the spaces, an open to-do
    ldr   x10, [sp, #304]
    cbnz  x10, 22f
    mov   w9, #10
    strb  w9, [x20], #1
22: tst   x26, x26
    csel  x9, x25, x26, mi
    mov   x10, x22
3:  cmp   x10, x9
    b.hs  31f
    ldrb  w11, [x19, x10]
    strb  w11, [x20], #1
    add   x10, x10, #1
    b     3b
31: tbnz  x26, #63, 4f
    tbnz  x4, #63, 32f
    add   x4, x4, #1
    movz  x11, #0xca00                   // 1000000000: ten digits are no list
    movk  x11, #0x3b9a, lsl #16
    cmp   x4, x11
    b.hs  8f
    sub   x11, x5, #1                    // "." or ")"
    ldrb  w11, [x19, x11]
    stp   x4, x11, [sp, #256]
    mov   x24, x2
    mov   x25, x3
    mov   x26, x5
    sub   sp, sp, #16
    str   x4, [sp]
    mov   x0, x20
    mov   x1, #16
    cstr  x2, "%llu"
    bl    _snprintf
    add   sp, sp, #16
    add   x20, x20, x0
    ldr   x11, [sp, #264]
    strb  w11, [x20], #1
    mov   x2, x24
    mov   x3, x25
    mov   x5, x26
    b     33f
32: ldrb  w11, [x19, x26]
    strb  w11, [x20], #1
33: ldrb  w11, [x19, x5]                 // the spaces behind the marker
    cmp   w11, #' '
    ccmp  w11, #9, #4, ne
    b.ne  34f
    strb  w11, [x20], #1
    add   x5, x5, #1
    b     33b
34: tbnz  x3, #63, 4f
    movz  w9, #0x205b                    // "[ ] "
    movk  w9, #0x205d, lsl #16
    str   w9, [x20], #4
4:  strb  wzr, [x20]
    mov   x0, sp
    bl    nsc
    ldr   x9, [sp, #304]
    cbnz  x9, 41f
    bl    insert
    mov   w0, #1
    RETN
41: mov   x26, x0
    ldr   x24, [sp, #320]
    ldr   x0, [x28, #G_TV]
    msg   "breakUndoCoalescing"
    mov   x0, x24
    ldr   x1, [sp, #312]
    mov   x2, x26
    bl    replace
    mov   x0, x26
    msg   "length"
    add   x0, x0, x24
    mov   x1, #0
    bl    choose
    mov   w0, #1
    RETN
5:  tbnz  x26, #63, 51f                  // nested: this line becomes the next item of the list around it
    subs  x3, x26, x25
    b.eq  51f
    sub   x3, x3, #1
    mov   x0, x19
    mov   x1, x22
    sub   x2, x25, x22
    bl    parent
    tbnz  x0, #63, 51f
    mov   x27, x0
    mov   x2, x0
    mov   x0, x19
    mov   x1, x20
    bl    lineends
    mov   x2, x1
    mov   x0, x19
    mov   x1, x27
    bl    item
    sub   x9, x2, x27
    cmp   x9, #NL_MOST
    b.hi  51f
    stp   x2, x3, [sp, #272]
    stp   x4, x5, [sp, #288]
    stp   x0, x1, [sp, #256]
    add   x0, x19, x22
    sub   x1, x23, x22
    bl    app_b2u
    mov   x9, #1
    stp   x9, x0, [sp, #304]
    str   x24, [sp, #320]                // the numbers need the register
    ldp   x25, x26, [sp, #256]
    ldp   x2, x3, [sp, #272]
    ldp   x4, x5, [sp, #288]
    mov   x22, x27
    b     21b
51: tst   x26, x26                       // a list inside a quote ends, the quote goes on; a quote alone ends
    csel  x25, x22, x25, mi
    add   x0, x19, x25
    sub   x1, x21, x25
    bl    app_b2u
    sub   x24, x27, x0
    add   x0, x19, x25
    sub   x1, x23, x25
    bl    app_b2u
    mov   x25, x0
    ldr   x0, [x28, #G_TV]
    msg   "breakUndoCoalescing"
    mov   x0, x24
    mov   x1, x25
    ns    x2, ""
    bl    replace
    mov   w0, #1
    RETN
8:  mov   w0, #0
9:  RETN

// codeline(x0 byte) -> w0 1 if that character belongs to a code block, w1 its role
FN codeline
    mov   x1, x0
    ldr   x0, [x28, #G_TEXT]
    bl    app_b2u
    ldr   x9, [x28, #G_CURLEN]
    cmp   x0, x9
    b.hs  8f
    ldr   x9, [x28, #G_CUR]
    ldrb  w0, [x9, x0]
    lsr   w1, w0, #5
    bl    incode
    cmp   w0, #1
    cset  w0, eq
    RETN
8:  mov   w0, #0
    RETN

// margin(w0 1 a new line inside the item, 0 Return) -> w0 1 if done. The new line starts with the quote marks and the margin of the
// text of this line. For Return only in code, JSON, XML and HTML, and a line of nothing but blanks gives its blanks to the next.
.set MARGIN_BUF, 336
FN margin, MARGIN_BUF
    mov   w24, w0
    ldr   w9, [x28, #G_READER]
    cbnz  w9, 8f
    ldr   x0, [x28, #G_TV]
    msg   "hasMarkedText"
    tbnz  w0, #0, 8f
    ldr   x0, [x28, #G_TV]
    msg   "selectedRange"
    mov   x26, x0
    mov   x27, x1
    bl    app_sync
    mov   x23, sp                        // write
    mov   w9, #10
    strb  w9, [x23], #1
    ldr   x19, [x28, #G_TEXT]
    ldr   x20, [x28, #G_LEN]
    mov   x0, x19
    mov   x1, x20
    mov   x2, x26
    bl    app_u2b
    mov   x21, x0                        // caret
    mov   x0, x19
    mov   x1, x20
    mov   x2, x21
    bl    lineends
    mov   x22, x0                        // start of its line
    mov   x25, x1
    ldr   w9, [x28, #G_KIND]
    cbz   w9, 1f
    cmp   w9, #FT_JSON
    b.lo  5f
    cmp   w9, #FT_HTML
    b.hi  5f
    b     3f
1:  ldr   x9, [x28, #G_MAX]
    cmp   x20, x9
    b.hi  5f
    mov   x2, x22                        // code? its first character knows; the margin may belong to a list
11: cmp   x2, x21
    b.hs  12f
    ldrb  w10, [x19, x2]
    cmp   w10, #' '
    ccmp  w10, #9, #4, ne
    b.ne  12f
    add   x2, x2, #1
    b     11b
12: mov   x20, x2
    mov   x0, x2
    bl    codeline
    cbz   w0, 16f
    ldrb  w10, [x19, x20]                // code in a quote: > is dim there, a > of the code itself is not
    cmp   w10, #'>'
    ccmp  w1, #R_DIM, #0, eq
    b.ne  3f
    mov   x0, x19
    mov   x1, x22
    mov   x2, x25
    bl    item
    cmp   x21, x0
    b.lo  17f
    sub   x9, x0, x22
    cmp   x9, #NL_MOST
    b.hi  17f
    mov   x25, x0
    b     2f
17: cbz   w24, 8f
    b     5f
16: cmp   x20, x21                       // only blanks: the end of a block that is open, or indented code. The text above knows
    b.ne  13f
18: cbz   x20, 13f
    sub   x20, x20, #1
    ldrb  w10, [x19, x20]
    cmp   w10, #' '
    b.ls  18b
    mov   x0, x20
    bl    codeline
    cbnz  w0, 3f
13: cbz   w24, 8f
    mov   x0, x19
    mov   x1, x22
    mov   x2, x25
    bl    item
    cmp   x21, x0                        // the caret stands in the marks
    b.lo  5f
    sub   x9, x0, x22
    cmp   x9, #NL_MOST
    b.hi  5f
    mov   x25, x0
    tbnz  x1, #63, 2f
    cmp   x21, x2
    b.lo  5f
    sub   x9, x2, x22
    cmp   x9, #NL_MOST
    b.hi  5f
    mov   x20, x1
    mov   x26, x5
    mov   x0, x1
    bl    listmark
    cbz   w0, 2f
14: ldrb  w10, [x19, x22]                // blanks as they are, the marker as spaces
    cmp   x22, x20
    b.lo  15f
    cmp   x22, x26
    mov   w9, #' '
    csel  w10, w9, w10, lo
    b.lo  15f
    cmp   w10, #' '
    ccmp  w10, #9, #4, ne
    b.ne  5f
15: strb  w10, [x23], #1
    add   x22, x22, #1
    b     14b
2:  cmp   x22, x25                       // quote marks
    b.hs  3f
    ldrb  w10, [x19, x22]
    strb  w10, [x23], #1
    add   x22, x22, #1
    b     2b
3:  mov   x20, x23                       // margin, up to the caret
31: cmp   x22, x21
    b.hs  4f
    ldrb  w10, [x19, x22]
    cmp   w10, #' '
    ccmp  w10, #9, #4, ne
    b.ne  4f
    mov   x9, sp
    sub   x9, x23, x9
    cmp   x9, #MARGIN_BUF - 2
    b.hs  4f
    strb  w10, [x23], #1
    add   x22, x22, #1
    b     31b
4:  cbnz  w24, 5f
    mov   x9, sp
    sub   x9, x23, x9
    cmp   x9, #1                         // no marks, no margin: a plain Return
    b.eq  8f
    subs  x9, x23, x20
    b.eq  5f
    mov   x0, x19
    ldr   x1, [x28, #G_LEN]
    mov   x2, x21
    bl    lineends
    mov   x25, x1
    subs  x9, x23, x20
    cmp   x22, x25                       // nothing else in the line: take the blanks along
    ccmp  x27, #0, #0, eq
    b.ne  5f
    sub   x26, x26, x9
    mov   x27, x9
    b     6f
5:  ldr   x0, [x28, #G_TV]
    msg   "selectedRange"
    mov   x26, x0
    mov   x27, x1
6:  strb  wzr, [x23]
    mov   x0, sp
    bl    nsc
    mov   x2, x0
    mov   x3, x26
    mov   x4, x27
    ldr   x0, [x28, #G_TV]
    msg   "insertText:replacementRange:"
    ldr   x0, [x28, #G_TV]
    msg   "selectedRange"
    mov   x2, x0
    mov   x3, x1
    ldr   x0, [x28, #G_TV]
    msg   "scrollRangeToVisible:"
    mov   w0, #1
    RETN
8:  mov   w0, #0
    RETN

// unmark() -> w0 1 if the caret stood right behind a list marker, which is gone now, with its box. Quote marks and margin stay.
// Behind quote marks the last one goes, and in front of the words of a heading its marks.
FN unmark
    bl    editable
    cbz   w0, 8f
    ldr   x0, [x28, #G_TV]
    msg   "selectedRange"
    cbnz  x1, 8f
    cbz   x0, 8f
    mov   x26, x0
    ldr   x0, [x28, #G_ST]               // most presses end here: no blank or ] in front, or a letter before that
    msg   "string"
    mov   x19, x0
    sub   x2, x26, #1                    // between empty marks: both go
    msg   "characterAtIndex:"
    and   w0, w0, #0xffff
    mov   w1, #F_STRIKE
    cmp   w0, #'~'
    b.eq  11f
    mov   w1, #F_CODE
    cmp   w0, #'`'
    b.eq  11f
    cmp   w0, #'*'
    b.ne  12f
    mov   x0, x26
    mov   w1, #F_BOLD
    bl    q_empty
    cbnz  w0, 9f
    mov   w1, #F_ITALIC
11: mov   x0, x26
    bl    q_empty
9:  RETN
12: mov   x20, x26
    cstr  x21, " \t]"
1:  sub   x20, x20, #1
    mov   x0, x19
    mov   x2, x20
    msg   "characterAtIndex:"
    and   w0, w0, #0xffff
    cmp   w0, #10
    b.eq  2f
    mov   x1, x21
    bl    among
    cbz   w0, 8f
    cstr  x21, " \t>-+*.)[]xX0123456789#"
    sub   x9, x26, x20
    cmp   x9, #NL_MOST
    b.hs  8f
    cbnz  x20, 1b
2:
    bl    app_sync
    ldr   x20, [x28, #G_LEN]
    ldr   x9, [x28, #G_MAX]
    cmp   x20, x9
    b.hi  8f
    ldr   x19, [x28, #G_TEXT]
    mov   x0, x19
    mov   x1, x20
    mov   x2, x26
    bl    app_u2b
    mov   x21, x0
    mov   x2, x0
    mov   x0, x19
    mov   x1, x20
    bl    lineends
    mov   x24, x0
    mov   x25, x1
    mov   x2, x1
    mov   x1, x0
    mov   x0, x19
    bl    item
    cmp   x0, x21                        // behind quote marks
    ccmp  x0, x24, #4, eq
    b.ne  5f
    mov   x22, x0
    tbnz  x1, #63, 31f
    cmp   x2, x21
    b.ne  4f
    mov   x22, x1
    mov   x0, x1
    bl    codeline
    cbnz  w0, 8f
    mov   x0, x22
    bl    listmark
    cbz   w0, 8f
    b     7f
31: ldrb  w9, [x19, x22]
    cmp   w9, #' '
    ccmp  w9, #9, #4, ne
    b.ne  41f
    add   x22, x22, #1
    b     31b
4:  mov   x22, x2                        // a heading in an item, or a quote
    mov   x9, x2
45: cmp   x9, x21
    b.hs  46f
    ldrb  w10, [x19, x9]
    cmp   w10, #' '
    mov   w11, #'>'
    ccmp  w10, w11, #4, ne
    b.ne  41f
    add   x9, x9, #1
    b     45b
46: b.ne  8f                             // the caret is in front of it
    sub   x9, x21, #1
    ldrb  w10, [x19, x9]
    cmp   w10, #' '
    cset  x10, eq
    sub   x9, x9, x10
    ldrb  w10, [x19, x9]
    cmp   w10, #'>'
    b.eq  5f
    b     8f
41: mov   x9, x22
42: ldrb  w10, [x19, x9]
    add   x9, x9, #1
    cmp   w10, #'#'
    b.eq  42b
    sub   x11, x9, x22                   // one more than the marks
    sub   x11, x11, #2
    cmp   x11, #6
    b.hs  8f
    sub   x9, x9, #1
    cmp   x9, x21
    b.hs  8f
43: ldrb  w10, [x19, x9]                 // blanks up to the caret, and words behind it
    cmp   w10, #' '
    ccmp  w10, #9, #4, ne
    b.ne  44f
    add   x9, x9, #1
    b     43b
44: cmp   x9, x21
    b.ne  8f
    cmp   x9, x25
    b.hs  8f
    b     6f
5:  sub   x22, x21, #1                   // the last > and its blank
    ldrb  w9, [x19, x22]
    cmp   w9, #' '
    cset  x9, eq
    sub   x22, x22, x9
6:  mov   x0, x21
    bl    codeline
    cbnz  w0, 8f
    mov   x0, x22
    bl    codeline
    cbnz  w0, 8f
    cbz   w1, 8f                         // plain text to the parser
    cmp   w1, #R_HTML
    b.eq  8f
7:  ldr   x0, [x28, #G_TV]
    msg   "breakUndoCoalescing"
    sub   x1, x21, x22                   // all ASCII: bytes are units
    sub   x26, x26, x1
    mov   x0, x26
    ns    x2, ""
    bl    replace
    mov   x0, x26
    mov   x1, #0
    bl    choose
    mov   w0, #1
    RETN
8:  mov   w0, #0
    RETN

// q_word(x0 caret in units, w1 F_BOLD .. F_CODE) -> x0 and x1 the word that has the caret inside, else x0 as it was and x1 0.
// Inside words that have the format already, the caret stays: marks there end it. If the word alone has it, the word comes.
FN q_word
    mov   x19, x0
    mov   w20, w1
    cbz   x0, 8f
    ldr   x9, [x28, #G_CURLEN]
    cmp   x0, x9
    b.hs  8f
    ldr   x0, [x28, #G_ST]
    msg   "string"
    mov   x21, x0
    cls   x0, NSCharacterSet
    msg   "alphanumericCharacterSet"
    mov   x22, x0
    sub   x23, x19, #1
1:  mov   x0, x21
    mov   x2, x23
    msg   "characterAtIndex:"
    and   w2, w0, #0xffff
    mov   x0, x22
    msg   "characterIsMember:"
    tbz   w0, #0, 8f
    add   x23, x23, #1
    cmp   x23, x19
    b.ls  1b
    ldr   x0, [x28, #G_TV]
    mov   x2, x19
    mov   x3, #0
    mov   x4, #1                         // NSSelectByWord
    msg   "selectionRangeForProposedRange:granularity:"
    mov   x23, x0
    add   x24, x0, x1                    // its end
2:  cmp   x23, x19                       // for AppKit the marks in _one_ belong to the word
    b.hs  8f
    mov   x0, x21
    mov   x2, x23
    msg   "characterAtIndex:"
    and   w0, w0, #0xffff
    cmp   w0, #'_'
    b.ne  5f
    add   x23, x23, #1
    b     2b
5:  cmp   x24, x19
    b.ls  8f
    mov   x0, x21
    sub   x2, x24, #1
    msg   "characterAtIndex:"
    and   w0, w0, #0xffff
    cmp   w0, #'_'
    b.ne  6f
    sub   x24, x24, #1
    b     5b
6:  sub   x24, x24, x23
    ldr   x9, [x28, #G_CUR]
    ldrb  w25, [x9, x19]
    cmp   w25, #STYLE_UNKNOWN
    b.eq  7f
    mov   w0, w25
    bl    incode
    cbnz  w0, 4f
    lsr   w9, w25, #5
    cmp   w20, #F_STRIKE
    b.hi  7f
    b.eq  3f
    tst   w25, #3                        // a heading is bold by itself
    b.ne  7f
    mov   w9, #S_BOLD
    mov   w10, #S_ITAL
    cmp   w20, #F_BOLD
    csel  w9, w9, w10, eq
    tst   w25, w9
    b.eq  7f
    b     4f
3:  cmp   w9, #R_STRIKE
    b.ne  7f
4:  cbz   x23, 8f                        // it has the format: do the marks stand right there?
    mov   x0, x21
    sub   x2, x23, #1
    msg   "characterAtIndex:"
    and   w0, w0, #0xffff
    cstr  x1, "*_~`"
    bl    among
    cbz   w0, 8f
7:  mov   x0, x23
    mov   x1, x24
    RETN
8:  mov   x0, x19
    mov   x1, #0
    RETN

// q_empty(x0 unit, w1 F_BOLD .. F_CODE) -> w0 1 if the caret stood between marks of that format with nothing inside: they are gone.
// The runs on both sides must be equal: ** or *** for bold, * or *** for italic, ~~, one backtick. Not in code, and not with text
// at both outer ends: those are the marks of two words side by side.
FN q_empty
    mov   x19, x0
    mov   w20, w1
    cbz   x0, 8f
    bl    code_at
    cbnz  w0, 8f
    ldr   x0, [x28, #G_ST]
    msg   "length"
    mov   x21, x0
    cmp   x19, x0
    b.hs  8f
    ldr   x0, [x28, #G_ST]
    msg   "string"
    mov   x22, x0
    mov   x2, x19
    msg   "characterAtIndex:"
    and   w23, w0, #0xffff               // the mark
    mov   x24, #1                        // the run in front, 4 at most
1:  subs  x2, x19, x24
    b.lo  2f
    mov   x0, x22
    msg   "characterAtIndex:"
    and   w0, w0, #0xffff
    cmp   w0, w23
    b.ne  2f
    add   x24, x24, #1
    cmp   x24, #4
    b.ls  1b
2:  sub   x24, x24, #1
    mov   x25, #1                        // the run behind
3:  add   x2, x19, x25
    cmp   x2, x21
    b.hs  4f
    mov   x0, x22
    msg   "characterAtIndex:"
    and   w0, w0, #0xffff
    cmp   w0, w23
    b.ne  4f
    add   x25, x25, #1
    cmp   x25, #4
    b.lo  3b
4:  cmp   x24, x25
    b.ne  8f
    mov   w26, #0                        // the characters outside, 0 at an end of the text
    subs  x2, x19, x24
    b.eq  41f
    sub   x2, x2, #1
    mov   x0, x22
    msg   "characterAtIndex:"
    and   w26, w0, #0xffff
41: mov   w0, #0
    add   x2, x19, x25
    cmp   x2, x21
    b.hs  42f
    mov   x0, x22
    msg   "characterAtIndex:"
    and   w0, w0, #0xffff
42: cmp   w26, #' '
    cset  w10, hi
    cmp   w0, #' '
    cinc  w10, w10, hi
    cbz   w10, 43f
    cmp   w10, #2
    b.eq  8f
    ldr   x9, [x28, #G_CURLEN]           // text at one end: in the middle of a mark that works, as in **a*|*
    cmp   x19, x9
    b.hs  43f
    ldr   x9, [x28, #G_CUR]
    ldrb  w9, [x9, x19]
    lsr   w9, w9, #5
    cmp   w9, #R_DIM
    b.eq  8f
43: mov   x21, #2                        // marks to take away on each side
    cmp   w20, #F_STRIKE
    b.hi  6f
    b.eq  5f
    cmp   w23, #'*'                      // the commands write no _, and a row of those is a blank to fill in
    b.ne  8f
    cmp   x24, #3
    b.eq  7f
    b.hi  8f
    add   x9, x20, x24                   // bold is 0 and has two, italic is 1 and has one
    cmp   x9, #2
    b.ne  8f
7:  sub   x21, x21, x20
    b     9f
5:  cmp   w23, #'~'
    ccmp  x24, #2, #0, eq
    b.ne  8f
    b     9f
6:  cmp   w23, #'`'
    ccmp  x24, #1, #0, eq
    b.ne  8f
    mov   x21, #1
9:  ldr   x0, [x28, #G_TV]
    msg   "breakUndoCoalescing"
    sub   x19, x19, x21
    mov   x0, x19
    lsl   x1, x21, #1
    ns    x2, ""
    bl    replace
    mov   x0, x19
    mov   x1, #0
    bl    choose
    mov   w0, #1
    RETN
8:  mov   w0, #0
    RETN

// q_trim(x0 byte, x1 byte, w2 F_BOLD .. F_CODE) -> x0 and x1: the selection that a format command works on. No blanks and line ends at its edges, and in one
// line no marker of a list, quote or heading in front: with marks round it, it would be none.
// Marks of that format which are selected with their words are left out too: then they go off. Nothing but blanks: as it was.
FN q_trim
    mov   x19, x0
    mov   x20, x1
    mov   x23, x0
    mov   x24, x1
    mov   w26, w2
    ldr   x21, [x28, #G_TEXT]
1:  cmp   x19, x20
    b.hs  8f
    ldrb  w9, [x21, x19]
    cmp   w9, #' '
    ccmp  w9, #9, #4, ne
    ccmp  w9, #10, #4, ne
    b.ne  2f
    add   x19, x19, #1
    b     1b
2:  sub   x9, x20, #1
    ldrb  w9, [x21, x9]
    cmp   w9, #' '
    ccmp  w9, #9, #4, ne
    ccmp  w9, #10, #4, ne
    b.ne  3f
    sub   x20, x20, #1
    b     2b
3:  mov   x0, x21
    ldr   x1, [x28, #G_LEN]
    mov   x2, x19
    bl    lineends
    cmp   x1, x20
    b.lo  9f
    mov   x22, x0
    mov   x25, x1
    bl    codeline
    cbnz  w0, 9f
    mov   x0, x21
    mov   x1, x22
    mov   x2, x25
    bl    item
    mov   x22, x0                        // behind the quote marks
    tbnz  x1, #63, 4f
    mov   x25, x2
    mov   x0, x1
    bl    listmark
    cbz   w0, 4f
    mov   x22, x25
4:  mov   x9, x22                        // # to ######
5:  ldrb  w10, [x21, x9]
    cmp   w10, #'#'
    b.ne  6f
    add   x9, x9, #1
    b     5b
6:  sub   x11, x9, x22
    sub   x11, x11, #1
    cmp   x11, #5
    b.hi  7f
    cmp   w10, #' '
    ccmp  w10, #9, #4, ne
    b.ne  7f
61: add   x9, x9, #1
    ldrb  w10, [x21, x9]
    cmp   w10, #' '
    ccmp  w10, #9, #4, ne
    b.eq  61b
    mov   x22, x9
7:  cmp   x22, x19
    ccmp  x20, x22, #0, hi
    csel  x19, x22, x19, hi
9:  bl    app_refresh                    // the parser knows what is a mark: is there one node of that format from x19 to x20?
    LA    x9, wraps
    add   x9, x9, x26, lsl #1
    ldrb  w22, [x9]                      // its kind, bytes of its mark
    ldrb  w25, [x9, #1]
    ldr   x10, [x28, #G_NODE]
    ldr   w11, [x10, #N_END]
    mov   x9, #0
81: cmp   x9, x11
    b.hs  83f
    add   x12, x10, x9, lsl #4
    ldp   w13, w14, [x12]
    cmp   w13, w19
    b.hi  83f
    ldp   w15, w16, [x12, #N_KIND]
    add   x9, x9, #1
    cmp   w14, w20
    csel  w9, w16, w9, lo                // it ends before
    ccmp  w13, w19, #0, eq
    ccmp  w15, w22, #0, eq
    b.ne  81b
    ldp   w13, w14, [x12, #N_SIZE]       // the first child is the mark; ``a`` has a longer one
    sub   w14, w14, w13
    cmp   w14, w25
    b.ne  83f
    add   x13, x19, x25
    sub   x14, x20, x25
    cmp   x13, x14
    b.hs  83f
    mov   x19, x13
    mov   x20, x14
83: mov   x0, x19
    mov   x1, x20
    RETN
8:  mov   x0, x23
    mov   x1, x24
    RETN
    .const
wraps: .byte K_StrongEmphasis, 2, K_Emphasis, 1, K_Strikethrough, 2, K_InlineCode, 1
.text

FN q_folder                              // (x0 panel): it starts in the folder of the document, a new one where the user was last
    mov   x19, x0
    ldr   x9, [x28, #G_PATH]
    cbz   x9, 9f
    ldr   x0, [x28, #G_WIN]
    msg   "representedURL"
    cbz   x0, 9f
    msg   "URLByDeletingLastPathComponent"
    mov   x2, x0
    mov   x0, x19
    msg   "setDirectoryURL:"
9:  RETN

FN q_spelled                             // textView:shouldSetSpellingState:range: no red line under code, marks, addresses and HTML
    mov   x0, x3
    ldr   w9, [x28, #G_KIND]
    cbnz  w9, 9f
    ldr   x9, [x28, #G_CURLEN]
    cmp   x4, x9
    b.hs  9f
    ldr   x9, [x28, #G_CUR]
    ldrb  w9, [x9, x4]
    cmp   w9, #STYLE_UNKNOWN
    b.eq  9f
    lsr   w10, w9, #5
    cmp   w10, #R_LIST                   // with mono: the text of a table
    b.eq  9f
    cmp   w10, #R_DIM
    b.eq  8f
    cmp   w10, #R_HTML
    b.eq  8f
    tbz   w9, #2, 9f                     // mono
8:  mov   x0, #0
9:  RETN

// q_nobreak(x0 location, x1 length, x2 new text) -> w0 1 if a no-break space typed right behind #, - or another mark at the start of
// a line became a plain one. On many keyboards # needs Option, and Option+Space makes a character that Markdown takes for a letter.
FN q_nobreak
    ldr   w9, [x28, #G_OURS]
    ldr   w10, [x28, #G_KIND]
    orr   w9, w9, w10
    cbnz  w9, 8f
    mov   x19, x0
    mov   x20, x1
    mov   x21, x2
    mov   x0, x2
    msg   "length"
    cmp   x0, #1
    b.ne  8f
    mov   x0, x21
    mov   x2, #0
    msg   "characterAtIndex:"
    and   w0, w0, #0xffff
    cmp   w0, #0xa0
    b.ne  8f
    ldr   x0, [x28, #G_TV]
    msg   "undoManager"
    mov   x24, x0
    msg   "isUndoing"
    tbnz  w0, #0, 8f
    mov   x0, x24
    msg   "isRedoing"
    tbnz  w0, #0, 8f
    ldr   x0, [x28, #G_ST]
    msg   "string"
    mov   x22, x0
    mov   x23, x19
    mov   w24, #0                        // nearest
    mov   w25, #0                        // first of the line
1:  cbz   x23, 3f
    sub   x9, x19, x23
    cmp   x9, #24
    b.hs  8f
    sub   x23, x23, #1
    mov   x0, x22
    mov   x2, x23
    msg   "characterAtIndex:"
    and   w0, w0, #0xffff
    cmp   w0, #10
    b.eq  3f
    cmp   w24, #0
    csel  w24, w0, w24, eq
    cmp   w0, #' '
    ccmp  w0, #9, #4, ne
    csel  w25, w25, w0, eq
    cstr  x1, " \t#>-+*.)[]xX0123456789"
    bl    among
    cbnz  w0, 1b
    b     8f
3:  mov   w0, w24
    cstr  x1, "#>-+*.)]"
    bl    among
    cbz   w0, 8f
    mov   w0, w25
    cstr  x1, "#>-+*0123456789"
    bl    among
    cbz   w0, 8f
    ns    x2, " "
    mov   x3, x19
    mov   x4, x20
    ldr   x0, [x28, #G_TV]
    msg   "insertText:replacementRange:"
    mov   w0, #1
    RETN
8:  mov   w0, #0
    RETN

// among(w0 character, x1 C string) -> w0 1 if it is in there. Leaf.
among:
    ldrb  w9, [x1], #1
    cbz   w9, 1f
    cmp   w9, w0
    b.ne  among
    mov   w0, #1
    ret
1:  mov   w0, #0
    ret

FN q_command                             // textView:doCommandBySelector:
    mov   x19, x3
    selr  x9, "insertNewline:"
    cmp   x19, x9
    b.ne  1f
    ldr   x0, [x28, #G_APP]              // Shift+Return sends the same command
    msg   "currentEvent"
    cbz   x0, 4f
    msg   "modifierFlags"
    tbnz  x0, #17, 5f
4:  bl    newline
    cbnz  w0, 6f
    mov   w0, #0
    bl    margin
6:  RETN
5:  mov   w0, #1
    bl    margin
    RETN
1:  selr  x9, "insertLineBreak:"         // Control+Return: AppKit would write U+2028
    cmp   x19, x9
    b.eq  5b
    selr  x9, "cancelOperation:"         // Escape closes the find bar
    cmp   x19, x9
    b.ne  8f
    ldr   w9, [x28, #G_FINDON]
    cbz   w9, 8f
    bl    m_done
    mov   w0, #1
    RETN
8:  selr  x9, "deleteBackward:"
    cmp   x19, x9
    b.ne  83f
    bl    unmark
    RETN
83: selr  x9, "deleteWordBackward:"      // AppKit would take the marks and the end of the line above
    cmp   x19, x9
    b.eq  84f
    mov   w20, #0
    selr  x9, "moveToLeftEndOfLine:"
    cmp   x19, x9
    b.eq  85f
    mov   w20, #1
    selr  x9, "deleteToBeginningOfLine:"
    cmp   x19, x9
    b.eq  85f
    mov   w20, #4
    selr  x9, "moveToLeftEndOfLineAndModifySelection:"
    cmp   x19, x9
    b.eq  85f
    mov   w20, #6
    selr  x9, "moveToBeginningOfParagraphAndModifySelection:"
    cmp   x19, x9
    b.eq  85f
    selr  x9, "moveToBeginningOfParagraph:"
    cmp   x19, x9
    b.eq  86f
    selr  x9, "insertTab:"
    cmp   x19, x9
    b.ne  81f
    mov   w0, #1
    bl    indent
    RETN
81: selr  x9, "insertBacktab:"
    cmp   x19, x9
    b.ne  82f
    mov   w0, #0
    bl    indent
    RETN
82: mov   w0, #0
    RETN
84: bl    unmark
    RETN
86: ldr   x0, [x28, #G_APP]              // Option+Up sends it too: that key goes from line to line
    msg   "currentEvent"
    cbz   x0, 87f
    msg   "modifierFlags"
    tbnz  x0, #19, 82b
87: mov   w20, #2
85: mov   w0, w20
    bl    front
    RETN

// front(w0 0 Cmd+Left, 1 Cmd+Backspace, 2 Control+A, 4 Cmd+Shift+Left, 6 Control+Shift+A) -> w0 1 if done: the caret, the words or
// the start of the selection go to the first word of a list item or quote. From there, and for Cmd on a line below the first one
// of a long item, the keys are those of AppKit.
.set MARKS_MOST, 64
FN front, 16
    mov   w27, w0
    bl    editable
    cbz   w0, 8f
    ldr   x0, [x28, #G_TV]
    msg   "selectedRange"
    cbz   x0, 8f
    mov   x26, x0
    add   x25, x0, x1                    // the end
    cbz   x1, 4f
    tbz   w27, #2, 8f
4:
    bl    app_sync
    ldr   x19, [x28, #G_TEXT]
    ldr   x20, [x28, #G_LEN]
    ldr   x9, [x28, #G_MAX]
    cmp   x20, x9
    b.hi  8f
    mov   x0, x19
    mov   x1, x20
    mov   x2, x26
    bl    app_u2b
    mov   x21, x0                        // caret
    mov   x2, x0
    mov   x0, x19
    mov   x1, x20
    bl    lineends
    mov   x22, x0                        // its line
    mov   x23, x1
    cmp   x25, x26
    b.eq  5f
    mov   x0, x19                        // a selection of more lines: AppKit
    mov   x1, x20
    mov   x2, x25
    bl    app_u2b
    cmp   x0, x23
    b.hi  8f
5:  mov   x0, x22
    mov   x1, x23
    bl    headof
    cmp   x0, x22                        // no marks
    b.eq  8f
    cmp   x0, x21
    b.hs  8f
    add   x9, x19, x0
    sub   x1, x21, x0
    mov   x0, x9
    bl    app_b2u
    sub   x24, x26, x0                   // the first word
    tbnz  w27, #1, 2f                    // Control: the whole paragraph
    ldr   x0, [x28, #G_TV]               // at the right end of a line on the screen, or behind the last character: the one in
    msg   "selectionAffinity"            // front tells the line
    cmp   x0, #0
    ccmp  x21, x23, #2, ne
    cset  x9, hs
    sub   x2, x26, x9
    ldr   x0, [x28, #G_LM]
    msg   "glyphIndexForCharacterAtIndex:"
    mov   x25, x0
    mov   x2, x0
    mov   x3, sp
    ldr   x0, [x28, #G_LM]
    msg   "lineFragmentRectForGlyphAtIndex:effectiveRange:"
    ldp   x2, x3, [sp]
    mov   x4, #0
    ldr   x0, [x28, #G_LM]
    msg   "characterRangeForGlyphRange:actualGlyphRange:"
    cmp   x0, x24
    b.hi  8f
    tbnz  w27, #0, 2f
    mov   x2, x25                        // words that run from right to left end at the left
    ldr   x0, [x28, #G_LM]
    msg   "locationForGlyphAtIndex:"
    fmov  x25, d0
    mov   x2, x24
    ldr   x0, [x28, #G_LM]
    msg   "glyphIndexForCharacterAtIndex:"
    mov   x2, x0
    ldr   x0, [x28, #G_LM]
    msg   "locationForGlyphAtIndex:"
    fmov  d1, x25
    fcmp  d0, d1
    b.gt  8f
2:  ldr   x0, [x28, #G_TV]
    msg   "breakUndoCoalescing"
    tbnz  w27, #2, 6f
    tbz   w27, #0, 1f
    mov   x0, x24
    sub   x1, x26, x24
    ns    x2, ""
    bl    replace
1:  mov   x0, x24
    mov   x1, #0
    bl    choose
    mov   w0, #1
    RETN
6:  ldr   x0, [x28, #G_TV]               // AppKit selects, and then steps back over the marks: so it knows which end the next
    mov   x2, #0                         // key moves
    tbnz  w27, #1, 61f
    msg   "moveToLeftEndOfLineAndModifySelection:"
    b     62f
61: msg   "moveToBeginningOfParagraphAndModifySelection:"
62: mov   w25, #MARKS_MOST
63: ldr   x0, [x28, #G_TV]
    msg   "selectedRange"
    mov   x26, x0
    add   x23, x0, x1
    cmp   x0, x24
    b.hs  64f
    subs  w25, w25, #1
    b.lt  64f
    ldr   x0, [x28, #G_TV]
    mov   x2, #0
    msg   "moveForwardAndModifySelection:"
    b     63b
64: cmp   x26, x24
    b.eq  65f
    cmp   x23, x24
    b.ls  65f
    mov   x0, x24
    sub   x1, x23, x24
    bl    choose
65: mov   w0, #1
    RETN
8:  mov   w0, #0
    RETN

// headof(x0 start of a line, x1 its end) -> x0 where its words start: behind the quote marks, the list marker and the box; the
// start of the line if there are none or in code. x1 marker of the item or -1, x2 behind the quote marks. Bytes.
FN headof, 16
    mov   x19, x0
    mov   x2, x1
    mov   x1, x0
    ldr   x0, [x28, #G_TEXT]
    bl    item
    mov   x20, x0
    mov   x21, x1
    mov   x22, x2
    tbnz  x21, #63, 1f
    mov   x0, x21
    bl    codeline
    cbnz  w0, 1f
    mov   x0, x21
    bl    listmark
    cbnz  w0, 2f
1:  mov   x21, #-1
    mov   x22, x20
2:  cmp   x20, x19
    b.eq  3f
    ldr   x9, [x28, #G_TEXT]             // the first > with a margin of blanks
    mov   x0, x19
21: ldrb  w10, [x9, x0]
    cmp   w10, #' '
    cinc  x0, x0, eq
    b.eq  21b
    bl    codeline
    cbz   w0, 22f
    cmp   w1, #R_DIM                     // code in a quote: > is dim there, a > of the code itself is not
    b.ne  8f
22: cbz   w1, 8f
    cmp   w1, #R_HTML
    b.eq  8f
3:  mov   x0, x22
    mov   x1, x21
    mov   x2, x20
    RETN
8:  mov   x0, x19
    mov   x1, #-1
    mov   x2, x19
    RETN

// infind() -> w0 1 if a field of the find bar takes the keys
FN infind
    ldr   w0, [x28, #G_FINDON]
    cbz   w0, 9f
    ldr   x0, [x28, #G_FFIELD]
    msg   "currentEditor"
    mov   x19, x0
    ldr   x0, [x28, #G_RFIELD]
    msg   "currentEditor"
    orr   x0, x0, x19
    cmp   x0, #0
    cset  w0, ne
9:  RETN

FN q_task                                // toggleTask: in the find bar Cmd+Return closes it, the match stays selected
    bl    infind
    cbz   w0, 1f
    bl    m_done
    RETN
1:
    ldr   x0, [x28, #G_TV]
    msg   "selectedRange"
    mov   x2, x0
    mov   x3, x1
    bl    q_tasks
    RETN

// q_tasks(x0 location, x1 length, x2 and x3 what is selected afterwards): all to-dos of those lines become done, or open if all are done
FN q_tasks, 16
    mov   x26, x0
    mov   x27, x1
    stp   x2, x3, [sp]
    bl    editable
    cbz   w0, 8f
    ldr   w9, [x28, #G_DIRTY]            // G_SB must be of this text
    ldr   w10, [x28, #G_LATE]
    orr   w9, w9, w10
    cbz   w9, 1f
    bl    app_refresh
1:  ldr   x19, [x28, #G_TEXT]
    ldr   x20, [x28, #G_LEN]
    ldr   x9, [x28, #G_MAX]              // not parsed: nobody knows what is code
    cmp   x20, x9
    b.hi  8f
    mov   x0, x19
    mov   x1, x20
    mov   x2, x26
    bl    app_u2b
    mov   x2, x0
    mov   x0, x19
    mov   x1, x20
    bl    lineends
    mov   x21, x0                        // first byte of the lines
    mov   x0, x19
    mov   x1, x20
    add   x2, x26, x27
    bl    app_u2b
    cbz   x27, 2f                        // a selection that ends at the start of a line does not mean that line
    sub   x9, x0, #1
    ldrb  w10, [x19, x9]
    cmp   w10, #10
    csel  x0, x9, x0, eq
2:  mov   x2, x0
    mov   x0, x19
    mov   x1, x20
    bl    lineends
    mov   x22, x1                        // their end
    sub   x0, x22, x21
    add   x0, x0, #1
    bl    _malloc
    cbz   x0, 8f
    mov   x23, x0
    mov   w24, #0                        // pass 0 looks for an open one, pass 1 writes
    mov   w25, #0                        // bit 0: a to-do, bit 1: an open one
    mov   x1, x19
    add   x1, x1, x21
    sub   x2, x22, x21
    bl    _memcpy
3:  mov   x20, x21
4:  mov   x9, x20                        // end of this line
5:  cmp   x9, x22
    b.hs  6f
    ldrb  w10, [x19, x9]
    cmp   w10, #10
    b.eq  6f
    add   x9, x9, #1
    b     5b
6:  mov   x7, x9
    ldr   x9, [x28, #G_SB]
    ldrb  w0, [x9, x20]
    bl    incode
    cbnz  w0, 7f
    mov   x0, x19
    mov   x1, x20
    mov   x2, x7
    bl    item
    tbnz  x1, #63, 7f
    tbnz  x3, #63, 7f
    ldrb  w9, [x19, x3]
    cmp   w9, #' '
    mov   w10, #1
    mov   w11, #3
    csel  w10, w11, w10, eq
    cbnz  w24, 61f
    orr   w25, w25, w10
    b     7f
61: mov   w10, #' '                      // all are done: open them
    tbz   w25, #1, 62f
    mov   w10, #'x'
62: sub   x11, x3, x21
    strb  w10, [x23, x11]
7:  add   x20, x7, #1
    cmp   x20, x22
    b.ls  4b
    cbnz  w24, 71f
    cbz   w25, 72f
    mov   w24, #1
    b     3b
72: mov   x0, x23                        // no box in those lines: the items get one
    bl    _free
    ldp   x2, x3, [sp]
    mov   x0, x21
    mov   x1, x22
    bl    boxes
    cbz   w0, 8f
    RETN
71: mov   x0, x23
    sub   x1, x22, x21
    bl    nsutf
    mov   x24, x0
    cbz   x0, 73f
    ldr   x0, [x28, #G_TV]
    msg   "breakUndoCoalescing"
    mov   x0, x19
    mov   x1, x21
    bl    app_b2u
    mov   x25, x0
    add   x0, x19, x21
    sub   x1, x22, x21
    bl    app_b2u
    mov   x1, x0
    mov   x0, x25
    mov   x2, x24
    bl    replace
    mov   x0, x24
    bl    _CFRelease
    ldp   x0, x1, [sp]
    bl    choose
    mov   x0, x23
    bl    _free
    RETN
73: mov   x0, x23
    bl    _free
8:  BEEP
    RETN

// boxes(x0 first byte of the lines, x1 their end, x2 location, x3 length of the selection) -> w0 1 if the list items there got an
// open box, 0 if there are none. The selection stays on its words. G_SB is of this text.
// sp: 0 start and end of the selection, 16 what they move by, 32 words of the item, 40 boxes
FN boxes, 48
    mov   x21, x0
    mov   x22, x1
    add   x3, x2, x3
    stp   x2, x3, [sp]
    stp   xzr, xzr, [sp, #16]
    str   xzr, [sp, #40]
    ldr   x19, [x28, #G_TEXT]
    add   x0, x19, x21
    sub   x1, x22, x21
    bl    newlines
    lsl   x0, x0, #2                     // four bytes for each line
    add   x0, x0, #8
    add   x0, x0, x22
    sub   x0, x0, x21
    bl    _malloc
    cbz   x0, 8f
    mov   x23, x0
    mov   x24, x0                        // write
    mov   x0, x19
    mov   x1, x21
    bl    app_b2u
    mov   x25, x0                        // unit of the line
    mov   x26, x0                        // of the first one
    mov   x20, x21
1:  mov   x0, x19
    mov   x1, x22
    mov   x2, x20
    bl    lineend
    mov   x27, x0
    ldr   x9, [x28, #G_SB]
    ldrb  w0, [x9, x20]
    bl    incode
    cbnz  w0, 5f
    mov   x0, x19
    mov   x1, x20
    mov   x2, x27
    bl    item
    tbnz  x1, #63, 5f
    str   x2, [sp, #32]
    ldr   x9, [x28, #G_SB]
    ldrb  w9, [x9, x1]
    lsr   w10, w9, #5
    tst   w9, #4                         // in a table the letters are of one width: "2. " in a cell is no item
    ccmp  w10, #R_LIST, #0, eq
    b.eq  2f
    cmp   x2, x27                        // "1986. " in a paragraph is no item, a marker with no words may be one
    b.lo  5f
    mov   x0, x1
    bl    listmark
    cbz   w0, 5f
2:  ldr   x2, [sp, #32]
    sub   x2, x2, x20
    mov   x0, x24
    add   x1, x19, x20
    add   x24, x24, x2
    bl    _memcpy
    movz  w9, #0x205b                    // "[ ] "
    movk  w9, #0x205d, lsl #16
    str   w9, [x24], #4
    ldr   x9, [sp, #40]
    add   x9, x9, #1
    str   x9, [sp, #40]
    add   x0, x19, x20
    ldr   x1, [sp, #32]
    sub   x1, x1, x20
    bl    app_b2u
    add   x0, x0, x25                    // unit of the words
    ldp   x9, x10, [sp]
    ldp   x11, x12, [sp, #16]
    cmp   x9, x0
    add   x13, x11, #4
    csel  x11, x13, x11, hs
    cmp   x10, x0
    add   x13, x12, #4
    csel  x12, x13, x12, hs
    stp   x11, x12, [sp, #16]
    ldr   x1, [sp, #32]
    b     6f
5:  mov   x1, x20
6:  sub   x2, x27, x1                    // what is left of the line, with its LF
    cmp   x27, x22
    cinc  x2, x2, lo
    mov   x0, x24
    add   x1, x19, x1
    add   x24, x24, x2
    bl    _memcpy
    add   x0, x19, x20
    sub   x1, x27, x20
    bl    app_b2u
    add   x25, x25, x0
    add   x25, x25, #1
    add   x20, x27, #1
    cmp   x20, x22
    b.ls  1b
    ldr   x9, [sp, #40]
    cbz   x9, 7f
    mov   x0, x23
    sub   x1, x24, x23
    bl    nsutf
    cbz   x0, 7f
    mov   x24, x0
    ldr   x0, [x28, #G_TV]
    msg   "breakUndoCoalescing"
    add   x0, x19, x21
    sub   x1, x22, x21
    bl    app_b2u
    mov   x1, x0
    mov   x0, x26
    mov   x2, x24
    bl    replace
    mov   x0, x24
    bl    _CFRelease
    ldp   x0, x1, [sp]
    ldp   x9, x10, [sp, #16]
    add   x0, x0, x9
    add   x1, x1, x10
    sub   x1, x1, x0
    bl    choose
    mov   x0, x23
    bl    _free
    mov   w0, #1
    RETN
7:  mov   x0, x23
    bl    _free
8:  mov   w0, #0
    RETN

// choose(x0 location, x1 length): select, and end the undo step
FN choose
    mov   x2, x0
    mov   x3, x1
    ldr   x0, [x28, #G_TV]
    msg   "setSelectedRange:"
    ldr   x0, [x28, #G_TV]
    msg   "breakUndoCoalescing"
    RETN

// ================================================================ around the selection

// words_of(x0 location, x1 length) -> x0 that text as NSString, or 0 if it has a line end or is long
.set SEL_MOST, 2000
FN words_of
    cmp   x1, #SEL_MOST
    b.hi  8f
    mov   x2, x0
    mov   x3, x1
    ldr   x0, [x28, #G_ST]
    msg   "string"
    msg   "substringWithRange:"
    mov   x19, x0
    ns    x2, "\n"
    msg   "containsString:"
    tst   w0, #1
    csel  x0, x19, xzr, eq
    RETN
8:  mov   x0, #0
    RETN

// core(x0 location, x1 length) -> x0, x1 the same without the blanks at its ends. Only blanks: as it was.
FN core
    mov   x19, x0
    mov   x20, x1
    mov   x21, x0
    add   x22, x0, x1
    ldr   x0, [x28, #G_ST]
    msg   "string"
    mov   x23, x0
1:  cmp   x22, x21                       // from the end
    b.ls  8f
    mov   x0, x23
    sub   x2, x22, #1
    msg   "characterAtIndex:"
    and   w0, w0, #0xffff
    cmp   w0, #' '
    ccmp  w0, #9, #4, ne
    b.ne  2f
    sub   x22, x22, #1
    b     1b
2:  mov   x0, x23                        // there is a character that stops it
    mov   x2, x21
    msg   "characterAtIndex:"
    and   w0, w0, #0xffff
    cmp   w0, #' '
    ccmp  w0, #9, #4, ne
    b.ne  3f
    add   x21, x21, #1
    b     2b
3:  mov   x0, x21
    sub   x1, x22, x21
    RETN
8:  mov   x0, x19
    mov   x1, x20
    RETN

// code_at(x0 unit) -> w0 like incode
FN code_at
    ldr   x9, [x28, #G_CURLEN]
    cmp   x0, x9
    b.hs  8f
    ldr   x9, [x28, #G_CUR]
    ldrb  w0, [x9, x0]
    bl    incode
    RETN
8:  mov   w0, #0
    RETN

// inlink(x0 unit) -> w0 1 if a link is there already: in its words, its address or its marks. A link in a link is none.
FN inlink
    ldr   x9, [x28, #G_CURLEN]
    cmp   x0, x9
    b.hs  8f
    ldr   x9, [x28, #G_CUR]
    ldrb  w9, [x9, x0]
    cmp   w9, #STYLE_UNKNOWN
    b.eq  8f
    lsr   w9, w9, #5
    cmp   w9, #R_LINK
    b.eq  7f
    cmp   w9, #R_DIM
    b.ne  8f
    mov   x19, x0
    ldr   x0, [x28, #G_ST]
    msg   "string"
    mov   x2, x19
    msg   "characterAtIndex:"
    and   w9, w0, #0xffff
    cmp   w9, #'*'                       // marks of bold and the like may stand in a link
    b.eq  8f
    cmp   w9, #'_'
    b.eq  8f
    cmp   w9, #'~'
    b.eq  8f
    cmp   w9, #'`'
    b.eq  8f
7:  mov   w0, #1
    RETN
8:  mov   w0, #0
    RETN

// join(x0 a, x1 b) -> x0 both, NSString
FN join
    mov   x2, x1
    msg   "stringByAppendingString:"
    RETN

// q_surround(x0 location, x1 length, x2 new text) -> w0 1 if a typed mark went round the selected words instead of over them
FN q_surround, 16
    cbz   x1, 8f
    ldr   w9, [x28, #G_OURS]
    ldr   w10, [x28, #G_KIND]
    orr   w9, w9, w10
    cbnz  w9, 8f
    mov   x19, x0
    mov   x20, x1
    mov   x21, x2
    mov   x0, x2
    msg   "length"
    cmp   x0, #1
    b.ne  8f
    mov   x0, x21
    mov   x2, #0
    msg   "characterAtIndex:"
    and   w22, w0, #0xffff
    LA    x9, pairs
1:  ldrh  w10, [x9], #4
    cbz   w10, 8f
    cmp   w10, w22
    b.ne  1b
    ldrh  w23, [x9, #-2]
    ldr   x0, [x28, #G_APP]              // a dead key: the character is still to come
    msg   "currentEvent"
    mov   x24, x0
    cbz   x0, 11f
    msg   "type"
    cmp   x0, #10                        // NSEventTypeKeyDown
    b.ne  11f
    mov   x0, x24
    msg   "characters"
    msg   "length"
    cbz   x0, 8f
11: ldr   x0, [x28, #G_TV]
    msg   "undoManager"
    mov   x24, x0
    msg   "isUndoing"
    tbnz  w0, #0, 8f
    mov   x0, x24
    msg   "isRedoing"
    tbnz  w0, #0, 8f
    bl    editable
    cbz   w0, 8f
    cmp   w22, #'*'                      // marks with a blank inside do not work
    mov   w9, #'_'
    mov   w10, #'`'
    mov   w11, #'~'
    ccmp  w22, w9, #4, ne
    ccmp  w22, w10, #4, ne
    ccmp  w22, w11, #4, ne
    b.ne  3f
    mov   x0, x19
    mov   x1, x20
    bl    core
    mov   x19, x0
    mov   x20, x1
3:  cmp   w22, #'*'                      // in code these are characters like others
    mov   w9, #'_'
    mov   w11, #'~'
    ccmp  w22, w9, #4, ne
    ccmp  w22, w11, #4, ne
    b.ne  2f
    mov   x0, x19
    bl    code_at
    cbnz  w0, 8f
2:  mov   x0, x19
    mov   x1, x20
    bl    words_of
    cbz   x0, 8f
    mov   x24, x0
    mov   x0, x21
    mov   x1, x24
    bl    join
    mov   x24, x0
    strh  w23, [sp]
    cls   x0, NSString
    mov   x2, sp
    mov   x3, #1
    msg   "stringWithCharacters:length:"
    mov   x1, x0
    mov   x0, x24
    bl    join
    mov   x24, x0
    ldr   x0, [x28, #G_TV]
    msg   "breakUndoCoalescing"
    mov   x0, x19
    mov   x1, x20
    mov   x2, x24
    bl    replace
    add   x0, x19, #1                    // the same words stay selected: a second * makes them bold
    mov   x1, x20
    bl    choose
    mov   w0, #1
    RETN
8:  mov   w0, #0
    RETN
    .const
    .p2align 1
pairs: .short '*', '*', '~', '~', '_', '_', '`', '`', '(', ')', '[', ']', '"', '"', 0, 0
.text

// address(x0 NSString) -> x0 the web or mail address that it is, without spaces around, or 0; w1 1 if it has a parenthesis
FN address
    mov   x19, x0
    cbz   x0, 8f
    msg   "length"
    cmp   x0, #SEL_MOST
    b.hi  8f
    cls   x0, NSCharacterSet
    msg   "whitespaceAndNewlineCharacterSet"
    mov   x2, x0
    mov   x0, x19
    msg   "stringByTrimmingCharactersInSet:"
    mov   x19, x0
    msg   "UTF8String"
    cbz   x0, 8f
    mov   x20, x0
    LA    x21, schemes
1:  ldrb  w22, [x21], #1
    cbz   w22, 8f
    mov   x0, x20
    mov   x1, x21
    mov   x2, x22
    bl    _strncasecmp
    add   x21, x21, x22
    cbnz  w0, 1b
    add   x9, x20, x22
    ldrb  w10, [x9]
    cbz   w10, 8f                        // a scheme alone
    mov   w1, #0
2:  ldrb  w10, [x9], #1
    cbz   w10, 3f
    cmp   w10, #' '
    b.ls  8f
    cmp   w10, #'<'
    b.eq  8f
    cmp   w10, #'>'
    b.eq  8f
    sub   w11, w10, #'('
    cmp   w11, #1
    csinc w1, w1, wzr, hi
    b     2b
3:  mov   x0, x19
    RETN
8:  mov   x0, #0
    mov   w1, #0
    RETN
    .const
schemes: .byte 7
    .ascii "http://"
    .byte 8
    .ascii "https://"
    .byte 7
    .ascii "mailto:"
    .byte 0
.text

// target(x0 NSString) -> x0 and w1 like address, and a bare mail address gets its mailto:, www.x.io its https://
.set MAIL_MOST, 254
FN target
    mov   x19, x0
    cbz   x0, 9f
    bl    address
    cbnz  x0, 9f
    mov   x0, x19
    msg   "length"
    cmp   x0, #SEL_MOST
    b.hi  8f
    cls   x0, NSCharacterSet
    msg   "whitespaceAndNewlineCharacterSet"
    mov   x2, x0
    mov   x0, x19
    msg   "stringByTrimmingCharactersInSet:"
    mov   x19, x0
    msg   "UTF8String"
    cbz   x0, 8f
    mov   x20, x0
    bl    _strlen
    cmp   x0, #MAIL_MOST
    b.hi  1f
    mov   x0, x20
    bl    mail
    cbz   w0, 1f
    ns    x0, "mailto:"
    mov   x1, x19
    bl    join
    mov   w1, #0
    RETN
1:  mov   x0, x20
    cstr  x1, "www."                     // www.x.io
    mov   x2, #4
    bl    _strncasecmp
    cbnz  w0, 8f
    ldrb  w9, [x20, #4]
    cmp   w9, #'.'
    b.eq  8f
    add   x0, x20, #4
    mov   w1, #'.'
    bl    _strchr
    cbz   x0, 8f
    ldrb  w9, [x0, #1]
    cbz   w9, 8f
    ns    x0, "https://"
    mov   x1, x19
    bl    join
    bl    address
9:  RETN
8:  mov   x0, #0
    mov   w1, #0
    RETN

// mail(x0 C string) -> w0 1 if it is name@host.end and nothing else: letters, digits and . _ + - in the name, letters, digits and
// . - in the host, a dot in the host, no dot at an end of a part or beside another one, and only letters behind the last dot. So
// react@18.2.0 is none, and icon@2x.png is taken out by hand. Leaf.
mail:
    mov   w8, #'.'                       // the character before
    mov   w10, #0                        // 1 behind the @, 2 behind a dot there
    mov   w12, #0                        // 1: a character that is no letter since the last dot
1:  ldrb  w9, [x0], #1
    cbz   w9, 5f
    cmp   w9, #'.'
    b.ne  2f
    cmp   w8, #'.'
    b.eq  8f
    mov   w12, #0
    cmp   w10, #0
    mov   w11, #2
    csel  w10, w11, wzr, ne
    b     4f
2:  cmp   w9, #'@'
    b.ne  3f
    cmp   w8, #'.'
    b.eq  8f
    cbnz  w10, 8f
    ldrb  w11, [x0]
    cbz   w11, 8f
    ldrb  w11, [x0, #1]
    cmp   w11, #'x'
    b.ne  21f
    ldrb  w11, [x0, #2]
    cmp   w11, #'.'
    b.ne  21f
    ldrb  w11, [x0]
    sub   w11, w11, #'0'
    cmp   w11, #10
    b.lo  8f
21: mov   w10, #1
    mov   w9, #'.'                       // no dot right behind it, and not the end
    b     4f
3:  orr   w11, w9, #0x20
    sub   w11, w11, #'a'
    cmp   w11, #26
    b.lo  4f
    mov   w12, #1
    sub   w11, w9, #'0'
    cmp   w11, #10
    b.lo  4f
    cmp   w9, #'-'
    b.eq  4f
    cbnz  w10, 8f
    cmp   w9, #'_'
    mov   w11, #'+'
    ccmp  w9, w11, #4, ne
    b.ne  8f
4:  mov   w8, w9
    b     1b
5:  cbnz  w12, 8f
    cmp   w10, #2
    mov   w11, #'.'
    ccmp  w8, w11, #4, eq
    cset  w0, ne
    cmp   w10, #2
    csel  w0, w0, wzr, eq
    ret
8:  mov   w0, #0
    ret

// q_paste_link(x0 pasteboard) -> w0 1 if an address in it became a link on the selected words
FN q_paste_link
    mov   x25, x0
    bl    editable
    cbz   w0, 8f
    ldr   x0, [x28, #G_TV]
    msg   "selectedRange"
    cbz   x1, 8f
    bl    core
    mov   x19, x0
    mov   x20, x1
    bl    words_of
    cbz   x0, 8f
    mov   x21, x0
    ns    x2, "["
    msg   "containsString:"
    tbnz  w0, #0, 8f
    mov   x0, x21
    ns    x2, "]"
    msg   "containsString:"
    tbnz  w0, #0, 8f
    mov   x0, x21                        // a backslash before the "]" would escape it
    ns    x2, "\\"
    msg   "hasSuffix:"
    tbnz  w0, #0, 8f
    mov   x0, x21                        // one address over another: a plain paste
    bl    target
    cbnz  x0, 8f
    mov   x0, x19
    bl    code_at
    cbnz  w0, 8f
    mov   x0, x19
    bl    inlink
    cbnz  w0, 8f
    mov   x0, x25
    ext   x2, _NSPasteboardTypeString
    msg   "stringForType:"
    bl    target
    cbz   x0, 8f
    mov   x22, x0
    mov   w23, w1
    ns    x0, "["
    mov   x1, x21
    bl    join
    ns    x1, "]("
    ns    x9, "](<"
    cmp   w23, #0
    csel  x1, x1, x9, eq
    bl    join
    mov   x1, x22
    bl    join
    ns    x1, ")"
    ns    x9, ">)"
    cmp   w23, #0
    csel  x1, x1, x9, eq
    bl    join
    mov   x24, x0
    ldr   x0, [x28, #G_TV]
    msg   "breakUndoCoalescing"
    mov   x0, x19
    mov   x1, x20
    mov   x2, x24
    bl    replace
    mov   x0, x24
    msg   "length"
    add   x0, x0, x19
    mov   x1, #0
    bl    choose
    mov   w0, #1
    RETN
8:  mov   w0, #0
    RETN

// q_paste_block(x0 pasteboard) -> w0 1 if its text went in line by line. In a quote each new line gets the quote marks of this one,
// but not if one of them has a mark already. A list that comes into an empty item takes the place of its marker, with its margin.
FN q_paste_block
    mov   x25, x0
    bl    editable
    cbz   w0, 8f
    ldr   x0, [x28, #G_TV]
    msg   "selectedRange"
    mov   x26, x0
    mov   x27, x1
    bl    app_sync
    ldr   x19, [x28, #G_TEXT]
    ldr   x20, [x28, #G_LEN]
    ldr   x9, [x28, #G_MAX]
    cmp   x20, x9
    b.hi  8f
    mov   x0, x19
    mov   x1, x20
    mov   x2, x26
    bl    app_u2b
    mov   x21, x0                        // where the text goes
    mov   x2, x0
    mov   x0, x19
    mov   x1, x20
    bl    lineends
    mov   x22, x0                        // the line
    mov   x23, x1
    bl    headof
    cmp   x0, x22                        // plain text: a plain paste
    b.eq  8f
    cmp   x2, x21                        // the caret stands in the marks
    b.hi  8f
    sub   x9, x0, x22
    cmp   x9, #NL_MOST
    b.hi  8f
    mov   x24, x2                        // end of what each line gets
    cmp   x0, x21                        // an empty item?
    ccmp  x21, x23, #0, eq
    ccmp  x27, #0, #0, eq
    csinv x20, x1, xzr, eq               // its marker, or -1
    mov   x0, x25
    ext   x2, _NSPasteboardTypeString
    msg   "stringForType:"
    cbz   x0, 8f
    ns    x2, "\r\n"
    ns    x3, "\n"
    msg   "stringByReplacingOccurrencesOfString:withString:"
    ns    x2, "\r"
    ns    x3, "\n"
    msg   "stringByReplacingOccurrencesOfString:withString:"
    mov   x25, x0
    ns    x2, "\n>"
    msg   "containsString:"
    tbnz  w0, #0, 8f
    tbnz  x20, #63, 3f
    mov   x0, x25
    msg   "UTF8String"
    cbz   x0, 8f
    mov   x9, x0
1:  ldrb  w10, [x9]
    cbz   w10, 2f
    cmp   w10, #10
    b.eq  2f
    add   x9, x9, #1
    b     1b
2:  sub   x2, x9, x0
    mov   x1, #0
    bl    item
    cbnz  x1, 3f                         // it does not start with a marker
    sub   x9, x21, x20                   // the marker is ASCII
    sub   x26, x26, x9
    mov   x27, x9
    mov   x24, x20
    mov   x0, x25
    ns    x2, "\n"
    msg   "hasSuffix:"
    tbz   w0, #0, 5f
    mov   x0, x25                        // the line has its end already
    msg   "length"
    sub   x2, x0, #1
    mov   x0, x25
    msg   "substringToIndex:"
    mov   x25, x0
    b     5f
3:  cmp   x24, x22                       // an item with no quote round it
    b.eq  8f
    mov   x0, x25
    ns    x2, "\n"
    msg   "containsString:"
    tbz   w0, #0, 8f
5:  subs  x1, x24, x22
    b.eq  6f
    add   x0, x19, x22
    bl    nsutf
    cbz   x0, 8f
    bl    _objc_autorelease
    mov   x1, x0
    ns    x0, "\n"
    bl    join
    mov   x3, x0
    mov   x0, x25
    ns    x2, "\n"
    msg   "stringByReplacingOccurrencesOfString:withString:"
    mov   x25, x0
6:  ldr   x0, [x28, #G_TV]
    msg   "breakUndoCoalescing"
    mov   x0, x26
    mov   x1, x27
    mov   x2, x25
    bl    replace
    mov   x0, x25
    msg   "length"
    add   x26, x0, x26
    mov   x0, x26
    mov   x1, #0
    bl    choose
    ldr   x0, [x28, #G_TV]
    mov   x2, x26
    mov   x3, #0
    msg   "scrollRangeToVisible:"
    mov   w0, #1
    RETN
8:  mov   w0, #0
    RETN

FN q_paste, 16                           // MeditText paste:
    mov   x19, x0
    mov   x20, x1
    mov   x21, x2
    cls   x0, NSPasteboard
    msg   "generalPasteboard"
    mov   x22, x0
    bl    q_paste_link
    cbnz  w0, 9f
    mov   x0, x22
    bl    q_paste_block
    cbnz  w0, 9f
    mov   x0, x19
    mov   x1, x20
    mov   x2, x21
    bl    q_read
9:  RETN

FN q_read, 16                            // MeditText readSelectionFromPasteboard: and the way to every other method of NSTextView
    cls   x9, NSTextView
    stp   x0, x9, [sp]
    mov   w9, #1                         // a pasted * is not a typed one: it does not go round the selection
    str   w9, [x28, #G_OURS]
    mov   x0, sp
    bl    _objc_msgSendSuper
    str   wzr, [x28, #G_OURS]
    RETN

FN q_line, 16                            // MeditText selectParagraph: whole lines that are selected already grow by the next one
    mov   x19, x0
    mov   x20, x2
    msg   "selectedRange"
    mov   x21, x0
    mov   x22, x1
    cls   x9, NSTextView
    stp   x19, x9, [sp]
    mov   x0, sp
    selr  x1, "selectParagraph:"
    mov   x2, x20
    bl    _objc_msgSendSuper
    cbz   x22, 9f
    mov   x0, x19
    msg   "selectedRange"
    cmp   x0, x21
    ccmp  x1, x22, #0, eq
    b.ne  9f
    add   x23, x21, x22
    mov   x0, x19
    msg   "string"
    mov   x24, x0
    msg   "length"
    cmp   x23, x0
    b.hs  9f
    mov   x0, x24
    mov   x2, x23
    mov   x3, #0
    msg   "paragraphRangeForRange:"
    mov   x24, x1
    mov   x0, x19
    mov   x2, x21
    add   x3, x22, x24
    msg   "setSelectedRange:"
    mov   x0, x19
    mov   x2, x23
    mov   x3, x24
    msg   "scrollRangeToVisible:"
9:  RETN
FN q_spell                               // MeditText toggleContinuousSpellChecking: the choice is remembered
    mov   x19, x0
    bl    q_read
    ldr   w9, [x28, #G_TEST]
    cbnz  w9, 9f
    mov   x0, x19
    msg   "isContinuousSpellCheckingEnabled"
    and   w2, w0, #1
    ns    x3, "CheckSpelling"
    bl    remember
9:  RETN

// remember(x2 number, x3 key)
FN remember
    mov   x19, x2
    mov   x20, x3
    cls   x0, NSUserDefaults
    msg   "standardUserDefaults"
    mov   x2, x19
    mov   x3, x20
    msg   "setInteger:forKey:"
    RETN

// remembered(x2 key) -> x0 number, 0 if there is none
FN remembered
    mov   x19, x2
    cls   x0, NSUserDefaults
    msg   "standardUserDefaults"
    mov   x2, x19
    msg   "integerForKey:"
    RETN

FN q_split                               // splitViewDidResizeSubviews: only a drag of the divider names it
    ldr   w9, [x28, #G_TEST]
    cbnz  w9, 9f
    mov   x0, x2
    msg   "userInfo"
    ns    x2, "NSSplitViewDividerIndex"
    msg   "objectForKey:"
    cbz   x0, 9f
    ldr   x0, [x28, #G_SIDE]
    msg   "isHidden"
    tbnz  w0, #0, 9f
    ldr   x0, [x28, #G_SIDE]
    msg   "frame"
    fcvtzs x2, d2
    ns    x3, "OutlineWidth"
    bl    remember
9:  RETN

FN q_link                                // insertLink:, insertImage: the same with a ! in front. the caret goes to the part that is missing. Never reads the clipboard: macOS would ask.
    selr  x9, "insertImage:"
    cmp   x1, x9
    cset  x25, eq
    bl    editable
    cbz   w0, 8f
    ldr   x0, [x28, #G_TV]
    msg   "selectedRange"
    mov   x19, x0
    mov   x20, x1
    bl    k_address                      // in a link already: to its address, ready to be typed or pasted over
    cbz   w2, 5f
    cmp   w2, #1
    b.ne  8f
    mov   x19, x0
    bl    choose
    ldr   x0, [x28, #G_TV]
    mov   x2, x19
    mov   x3, #0
    msg   "scrollRangeToVisible:"
    RETN
5:  mov   x0, x19
    mov   x1, x20
    bl    core
    mov   x19, x0
    mov   x20, x1
    bl    words_of
    cbz   x0, 8f
    mov   x21, x0
    cbz   x25, 51f
    bl    address                        // a picture has no mail address
    b     52f
51: bl    target
52: mov   x22, x0
    mov   w24, w1
    cbz   x20, 3f
    mov   x0, x19
    bl    code_at
    cbnz  w0, 8f
    mov   x0, x19
    bl    inlink
    cbz   w0, 3f
    cbz   x22, 8f                        // a bare address is a link too, and gets words
    ldr   x0, [x28, #G_ST]
    msg   "string"
    mov   x2, x19
    cbz   x19, 3f
    sub   x2, x19, #1
    msg   "characterAtIndex:"
    cmp   w0, #'('                       // [words](address), <address>
    mov   w9, #'<'
    ccmp  w0, w9, #4, ne
    b.eq  8f
3:  ldr   x0, [x28, #G_TV]
    msg   "breakUndoCoalescing"
    ns    x0, "["
    ns    x9, "!["
    cmp   x25, #0
    csel  x26, x0, x9, eq
    mov   x0, x26
    cbnz  x22, 1f
    mov   x0, x21                        // brackets in the words must not end them
    ns    x2, "\\"
    msg   "containsString:"
    tbnz  w0, #0, 4f
    mov   x0, x21
    ns    x2, "["
    ns    x3, "\\["
    msg   "stringByReplacingOccurrencesOfString:withString:"
    ns    x2, "]"
    ns    x3, "\\]"
    msg   "stringByReplacingOccurrencesOfString:withString:"
    mov   x21, x0
4:  mov   x0, x26
    mov   x1, x21
    bl    join
    ns    x1, "]()"
    bl    join
    mov   x22, x0
    msg   "length"
    add   x23, x19, x0
    sub   x23, x23, #1
    add   x9, x19, x25
    add   x9, x9, #1
    cmp   x20, #0
    csel  x23, x9, x23, eq
    mov   x0, x22
    b     2f
1:  ns    x1, "]("
    ns    x9, "](<"
    cmp   w24, #0
    csel  x1, x1, x9, eq
    bl    join
    mov   x1, x22
    bl    join
    ns    x1, ")"
    ns    x9, ">)"
    cmp   w24, #0
    csel  x1, x1, x9, eq
    bl    join
    add   x23, x19, x25
    add   x23, x23, #1
2:  mov   x2, x0
    mov   x0, x19
    mov   x1, x20
    bl    replace
    mov   x0, x23
    mov   x1, #0
    bl    choose
    RETN
8:  BEEP
    RETN

// ================================================================ the place in the text

// liney(x0 unit) -> d0 top of its line in the text view
FN liney
    mov   x2, x0
    ldr   x9, [x28, #G_CURLEN]
    cmp   x0, x9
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
    fadd  d0, d1, d0
    RETN

// q_keep(x0 32 bytes): selection, the first character on screen and how far its line stands from the edge
FN q_keep
    mov   x19, x0
    mov   x9, #-1
    str   x9, [x19, #16]
    ldr   x0, [x28, #G_TV]
    msg   "selectedRange"
    stp   x0, x1, [x19]
    ldr   w9, [x28, #G_READER]
    cbnz  w9, 9f
    ldr   x9, [x28, #G_CURLEN]
    cbz   x9, 9f
    mov   x20, #3
1:  ldr   x0, [x28, #G_TV]
    msg   "visibleRect"
    fmov  x21, d1
    ldr   x0, [x28, #G_TV]
    msg   "textContainerOrigin"
    fmov  d2, x21
    fsub  d1, d2, d1
    fmov  d0, xzr
    fmaxnm d1, d1, d0
    ldr   x0, [x28, #G_LM]
    ldr   x2, [x28, #G_TC]
    msg   "glyphIndexForPoint:inTextContainer:"
    mov   x2, x0
    ldr   x0, [x28, #G_LM]
    msg   "characterIndexForGlyphAtIndex:"
    str   x0, [x19, #16]
    bl    liney
    fmov  d1, x21
    fsub  d0, d0, d1
    str   d0, [x19, #24]
    ldr   x0, [x28, #G_TV]               // measuring can lay out text, and then AppKit moves the view: once more
    msg   "visibleRect"
    fmov  x9, d1
    subs  x20, x20, #1
    ccmp  x9, x21, #4, ne
    b.ne  1b
9:  RETN

// back(x0 what q_keep wrote): the same place again, in a text or a size that may differ
FN back
    mov   x19, x0
    ldr   x20, [x28, #G_CURLEN]
    ldp   x2, x3, [x19]
    cmp   x2, x20
    csel  x2, x2, x20, ls
    sub   x9, x20, x2
    cmp   x3, x9
    csel  x3, x3, x9, ls
    ldr   x0, [x28, #G_TV]
    msg   "setSelectedRange:"
    mov   x0, x19
    bl    place
    RETN

// place(x0 what q_keep wrote): the same line on top again; the selection stays as it is
FN place
    mov   x19, x0
    ldr   x20, [x28, #G_CURLEN]
    ldr   w9, [x28, #G_READER]
    cbnz  w9, 9f
    ldr   x21, [x19, #16]
    tbnz  x21, #63, 9f
    cmp   x21, x20
    csel  x21, x21, x20, ls
    ldr   x0, [x28, #G_TV]
    mov   x2, x21
    mov   x3, #0
    msg   "scrollRangeToVisible:"
    bl    visible                        // real heights first, see app_jump
    mov   x2, #-1
    bl    restyle
    mov   x0, x21
    bl    liney
    ldr   d1, [x19, #24]
    fsub  d1, d0, d1
    fmov  d0, xzr
    fmaxnm d1, d1, d0
    ldr   x0, [x28, #G_TV]
    msg   "scrollPoint:"
    bl    visible
    mov   x2, #-1
    bl    restyle
9:  RETN

// ================================================================ files

// again(x0 path) -> w0 like app_load. Reads the file of this window again: same view, same place.
FN again, 32
    bl    _strdup
    mov   x19, x0
    mov   x0, sp
    bl    q_keep
    ldr   x22, [x28, #G_BACK]
    ldr   x23, [x28, #G_LANDED]
    ldr   x24, [x28, #G_EDITAT]
    ldr   w20, [x28, #G_VIEWPREF]
    ldr   w9, [x28, #G_READER]
    add   w9, w9, #1                     // 1 source, 2 reader
    str   w9, [x28, #G_VIEWPREF]
    mov   x0, x19
    bl    app_load
    mov   w21, w0
    str   w20, [x28, #G_VIEWPREF]
    cbnz  w0, 1f
    str   x23, [x28, #G_LANDED]
    str   x22, [x28, #G_BACK]            // the same file: its ways back stay
    str   x24, [x28, #G_EDITAT]
    mov   x0, sp
    bl    back
1:  mov   x0, x19
    bl    _free
    mov   w0, w21
    RETN

// q_reload() -> w0 1 if the file had a newer text and the window shows it now. Unsaved edits win: then a save asks, as before.
FN q_reload, 48
    ldr   x19, [x28, #G_PATH]
    cbz   x19, 8f
    mov   x0, x19
    mov   x1, sp
    bl    stamp
    cbnz  w0, 8f                         // gone or not readable: the text in the window stays
    ldr   x9, [sp, #16]                  // empty now: a writer that has only begun, or an accident. The text stays too
    ldr   x10, [x28, #G_SAVEDLEN]
    cmp   x9, #0
    ccmp  x10, #0, #4, eq
    b.ne  8f
    add   x20, x28, #G_FSTAMP
    ldp   q0, q1, [sp]                   // mtime, size, inode
    ldp   q2, q3, [x20]
    cmeq  v0.2d, v0.2d, v2.2d
    cmeq  v1.2d, v1.2d, v3.2d
    and   v0.16b, v0.16b, v1.16b
    uminv b0, v0.16b
    fmov  w9, s0
    cbnz  w9, 8f
    ldr   x0, [x28, #G_TV]
    msg   "hasMarkedText"
    tbnz  w0, #0, 8f
    bl    app_sync
    bl    edited_check
    ldr   w9, [x28, #G_EDITED]
    cbnz  w9, 8f
    ldr   x9, [sp, #16]                  // written again with the same bytes: keep the undo history
    ldr   x10, [x20, #16]
    cmp   x9, x10
    b.ne  1f
    mov   x0, x19
    bl    unchanged
    cbz   w0, 1f
    ldp   q0, q1, [sp]
    ldr   q2, [sp, #32]
    stp   q0, q1, [x20]
    str   q2, [x20, #32]
    b     8f
1:  mov   x0, x19                        // if this fails, a writer may be in the middle of it: the next look tries again
    bl    again
    cmp   w0, #0
    cset  w0, eq
    RETN
8:  mov   w0, #0
    RETN

FN q_active                              // applicationDidBecomeActive:, windowDidBecomeKey:
    ldr   x0, [x28, #G_APP]              // a question is open
    msg   "modalWindow"
    cbnz  x0, 9f
    bl    q_reload
    ldr   x0, [x28, #G_PATH]             // its rights may be others now
    cbz   x0, 9f
    mov   w1, #2                         // W_OK
    bl    _access
    ldr   w9, [x28, #G_LOCKED]
    cmp   w0, w9
    b.eq  9f
    str   w0, [x28, #G_LOCKED]
    bl    status
9:  RETN

FN q_revert                              // revertToSaved:
    ldr   x9, [x28, #G_PATH]
    cbz   x9, 9f
    ns    x0, "Do you want to go back to the saved text?"
    ns    x1, "Your changes since the last save will be lost."
    ns    x2, "Revert"
    ns    x3, "Cancel"
    mov   x4, #0
    bl    ask
    cbnz  w0, 9f
    ldr   x0, [x28, #G_PATH]
    bl    again
    cbz   w0, 9f
    mov   w2, w0
    mov   w9, #92                        // EILSEQ
    cmp   w2, #0
    csel  w2, w9, w2, lt
    ldr   x1, [x28, #G_PATH]
    ns    x0, "The document could not be opened."
    cstr  x3, "Your text is still in this window."
    bl    complain
9:  RETN

FN q_new                                 // newDocument: an empty text in the one window
    bl    app_may_close
    cbz   w0, 9f
    mov   w9, #1
    str   w9, [x28, #G_HOLD]
    ns    x2, ""
    ldr   x0, [x28, #G_TV]
    msg   "setString:"
    bl    app_unread
    str   wzr, [x28, #G_HOLD]
    str   wzr, [x28, #G_OWED]
    str   wzr, [x28, #G_MIXED]
    str   xzr, [x28, #G_SAVEDLEN]
    mov   x9, #1
    str   x9, [x28, #G_EOL]
    ldr   x0, [x28, #G_PATH]
    str   xzr, [x28, #G_PATH]
    bl    _free
    add   x9, x28, #G_FSTAMP
    stp   xzr, xzr, [x9]
    stp   xzr, xzr, [x9, #16]
    stp   xzr, xzr, [x9, #32]
    mov   w0, #FT_MD
    bl    set_kind
    ldr   x0, [x28, #G_WIN]
    ns    x2, ""
    msg   "setRepresentedFilename:"
    ldr   x0, [x28, #G_WIN]
    ns    x2, "Untitled"
    msg   "setTitle:"
    ldr   x0, [x28, #G_TV]
    msg   "undoManager"
    msg   "removeAllActions"
    str   xzr, [x28, #G_BACK]
    str   xzr, [x28, #G_EDITAT]
    str   wzr, [x28, #G_PLACED]
    bl    fit
    bl    app_refresh
    ldr   x0, [x28, #G_WIN]
    ldr   x2, [x28, #G_TV]
    msg   "makeFirstResponder:"
9:  RETN

// q_name() -> x0 file name for a new document: its first heading, or Untitled.md
.set NAME_MOST, 80
FN q_name
    ldr   w9, [x28, #G_DIRTY]
    ldr   w10, [x28, #G_LATE]
    orr   w9, w9, w10
    cbz   w9, 1f
    bl    app_refresh
1:  bl    q_heading
    RETN

// q_heading() -> x0 the same from the outline as it is
FN q_heading, 112
    ldr   w9, [x28, #G_KIND]
    cbnz  w9, 8f
    ldr   x9, [x28, #G_NTOC]
    cbz   x9, 8f
    ldr   x9, [x28, #G_ENT]
    ldp   x10, x11, [x9, #8]             // title
    add   x11, x10, x11
    mov   x12, sp
    add   x13, sp, #NAME_MOST
2:  cmp   x10, x11
    b.hs  5f
    ldrb  w14, [x10], #1
    cmp   w14, #' '
    b.lo  2b
    cmp   w14, #'*'                      // marks are not part of a name
    b.eq  2b
    cmp   w14, #'`'
    b.eq  2b
    cmp   w14, #'['
    b.eq  2b
    cmp   w14, #']'
    b.ne  4f
    cmp   x10, x11
    b.hs  2b
    ldrb  w14, [x10]
    cmp   w14, #'('
    b.ne  2b
3:  cmp   x10, x11                       // the address of a link
    b.hs  2b
    ldrb  w14, [x10], #1
    cmp   w14, #')'
    b.ne  3b
    b     2b
4:  cmp   sp, x12                        // no name starts with a dot or a space
    b.ne  41f
    cmp   w14, #' '
    b.eq  2b
    cmp   w14, #'.'
    b.eq  2b
41: cmp   w14, #'/'
    mov   w15, #':'
    ccmp  w14, w15, #4, ne
    mov   w15, #'-'
    csel  w14, w15, w14, eq
    cmp   x12, x13
    b.hs  42f
    strb  w14, [x12], #1
    b     2b
42: and   w14, w14, #0xc0                // full: a character that is cut goes as a whole
    cmp   w14, #0x80
    b.ne  5f
43: ldrb  w14, [x12, #-1]!
    and   w14, w14, #0xc0
    cmp   w14, #0x80
    b.eq  43b
5:  cmp   sp, x12
    b.eq  8f
    ldrb  w14, [x12, #-1]
    cmp   w14, #' '
    b.ne  6f
    sub   x12, x12, #1
    b     5b
6:  movz  w9, #0x6d2e                    // ".md"
    movk  w9, #0x64, lsl #16
    str   w9, [x12]
    mov   x0, sp
    bl    nsc
    cbnz  x0, 9f
8:  ns    x0, "Untitled.md"
9:  RETN

FN q_reveal                              // revealFile:
    ldr   x0, [x28, #G_WIN]
    msg   "representedURL"
    cbz   x0, 9f
    mov   x2, x0
    cls   x0, NSArray
    msg   "arrayWithObject:"
    mov   x19, x0
    cls   x0, NSWorkspace
    msg   "sharedWorkspace"
    mov   x2, x19
    msg   "activateFileViewerSelectingURLs:"
9:  RETN

FN q_ruler                               // statusClick: on the line and column, not on the empty rest of the label
    ldr   x9, [x28, #G_RDERR]            // it says why there is no reader view
    cbnz  x9, 9f
    mov   x0, x2
    ldr   x2, [x28, #G_SLEFT]
    msg   "locationInView:"
    fmov  x19, d0
    ldr   x0, [x28, #G_SLEFT]
    msg   "intrinsicContentSize"
    fmov  d1, x19
    fcmp  d1, d0
    b.gt  9f
    bl    l_goto
9:  RETN

FN q_copypath                            // copyPath:
    cls   x0, NSPasteboard
    msg   "generalPasteboard"
    ldr   x19, [x28, #G_BOARD]           // self-test: its own
    cmp   x19, #0
    csel  x19, x0, x19, eq
    ldr   x0, [x28, #G_WIN]
    msg   "representedFilename"
    mov   x20, x0
    msg   "length"
    cbz   x0, 9f
    mov   x0, x19
    msg   "clearContents"
    mov   x0, x19
    mov   x2, x20
    ext   x3, _NSPasteboardTypeString
    msg   "setString:forType:"
9:  RETN

// ---- recent files: the list that macOS keeps for the app, also behind the Dock icon
.macro recentsof                         // x0 the shared document controller. It serves only this list.
    cls   x0, NSDocumentController
    msg   "sharedDocumentController"
.endm

FN q_note                                // q_note(): the document of the window was opened or got a new name. The window comes first.
    ldr   w9, [x28, #G_TEST]
    cbnz  w9, 9f
    selr  x0, "noteRecent:"
    dbl   d0, 0.3
    bl    later
9:  RETN
FN q_noted                               // noteRecent:
    ldr   x0, [x28, #G_WIN]
    msg   "representedURL"
    cbz   x0, 9f
    mov   x19, x0
    recentsof
    mov   x2, x19
    msg   "noteNewRecentDocumentURL:"
9:  RETN

FN q_recents                             // menuNeedsUpdate: the menu is filled when it opens
    mov   x19, x2
    recentsof
    msg   "recentDocumentURLs"
    mov   x1, x0
    mov   x0, x19
    bl    q_fill
    RETN

// q_fill(x0 menu, x1 NSArray of file NSURL): one item for each file that is there now. The list itself stays: a disk can come back.
FN q_fill
    mov   x19, x0
    mov   x20, x1
    msg   "removeAllItems"
    mov   x0, x20
    msg   "count"
    mov   x27, x0
    cls   x0, NSMutableArray
    msg   "array"
    mov   x26, x0
    mov   x22, #0
1:  cmp   x22, x27
    b.hs  2f
    mov   x0, x20
    mov   x2, x22
    msg   "objectAtIndex:"
    mov   x23, x0
    add   x22, x22, #1
    msg   "fileSystemRepresentation"
    cbz   x0, 1b
    mov   w1, #0                         // F_OK
    bl    _access
    cbnz  w0, 1b
    mov   x0, x26
    mov   x2, x23
    msg   "addObject:"
    b     1b
2:  mov   x20, x26
    mov   x0, x20
    msg   "count"
    mov   x21, x0
    mov   x22, #0
3:  cmp   x22, x21
    b.hs  7f
    mov   x0, x20
    mov   x2, x22
    msg   "objectAtIndex:"
    mov   x23, x0
    msg   "lastPathComponent"
    mov   x25, x0
    mov   x26, #0                        // the same name once more: say the folder
4:  cmp   x26, x21
    b.hs  6f
    mov   x0, x20
    mov   x2, x26
    msg   "objectAtIndex:"
    cmp   x26, x22
    add   x26, x26, #1
    b.eq  4b
    msg   "lastPathComponent"
    mov   x2, x25
    msg   "isEqualToString:"
    tbz   w0, #0, 4b
    mov   x0, x25
    ns    x1, " ("
    bl    join
    mov   x25, x0
    mov   x0, x23
    msg   "URLByDeletingLastPathComponent"
    msg   "lastPathComponent"
    mov   x1, x0
    mov   x0, x25
    bl    join
    ns    x1, ")"
    bl    join
    mov   x25, x0
6:  mov   x0, x25
    selr  x3, "openRecent:"
    bl    additem
    mov   x2, x23
    msg   "setRepresentedObject:"
    mov   x0, x23
    msg   "path"
    msg   "stringByAbbreviatingWithTildeInPath"
    mov   x2, x0
    mov   x0, x24
    msg   "setToolTip:"
    add   x22, x22, #1
    b     3b
7:  cbz   x21, 8f
    cls   x0, NSMenuItem
    msg   "separatorItem"
    mov   x2, x0
    mov   x0, x19
    msg   "addItem:"
8:  ns    x0, "Clear Menu"
    selr  x3, "clearRecent:"
    bl    additem
    cmp   x27, #0
    cset  w2, ne
    msg   "setEnabled:"
    RETN
// x0 title, x3 action, x19 menu -> x0 = x24 the new item. Its target is the controller.
additem:
    stp   x29, x30, [sp, #-16]!
    mov   x29, sp
    mov   x2, x0
    ns    x4, ""
    mov   x0, x19
    msg   "addItemWithTitle:action:keyEquivalent:"
    mov   x24, x0
    ldr   x2, [x28, #G_CTL]
    msg   "setTarget:"
    mov   x0, x24
    ldp   x29, x30, [sp], #16
    ret

q_nokeys:                                // menuHasKeyEquivalent: none, so a key press never builds the menu
    mov   w0, #0
    ret

FN q_clear                               // clearRecent:
    recentsof
    mov   x2, #0
    msg   "clearRecentDocuments:"
    bl    places                         // those names too
    ns    x2, "Places"
    msg   "removeObjectForKey:"
    RETN

// ---- the place in each file: caret and first line, for the PLACES files that were left last
.set PLACES, 100
FN places                                // -> x0 where they are kept
    ldr   x0, [x28, #G_STORE]
    cbnz  x0, 9f
    cls   x0, NSUserDefaults
    msg   "standardUserDefaults"
9:  RETN

FN placelist                             // -> x0 what is kept, x1 how many. Another program can write there: no list = 0, 0
    bl    places
    ns    x2, "Places"
    msg   "objectForKey:"
    mov   x19, x0
    cls   x2, NSArray
    msg   "isKindOfClass:"
    ands  w0, w0, #1
    csel  x19, x19, xzr, ne
    mov   x0, x19
    msg   "count"
    mov   x1, x0
    mov   x0, x19
    RETN

FN placeat                               // (x0 list, x1 index, x2 key) -> x0 the note, w1 1 if it is text, w2 1 if it has the key
    mov   x20, x2
    mov   x2, x1
    msg   "objectAtIndex:"
    mov   x19, x0
    cls   x2, NSString
    msg   "isKindOfClass:"
    ands  w21, w0, #1
    mov   w2, #0
    b.eq  1f
    mov   x0, x19
    mov   x2, x20
    msg   "hasPrefix:"
    and   w2, w0, #1
1:  mov   x0, x19
    mov   w1, w21
    RETN

FN placekey                              // -> x0 path of the document and an LF, NSString; 0 = no file, or a test that has no store
    ldr   w9, [x28, #G_TEST]
    ldr   x10, [x28, #G_STORE]
    cmp   w9, #0
    ccmp  x10, #0, #0, ne
    b.eq  8f
    ldr   x9, [x28, #G_PATH]
    cbz   x9, 8f
    ldr   x0, [x28, #G_WIN]
    msg   "representedURL"
    cbz   x0, 9f
    msg   "path"
    cbz   x0, 9f
    ns    x2, "\n"
    msg   "stringByAppendingString:"
    RETN
8:  mov   x0, #0
9:  RETN

FN q_leave, 112                          // the document may go away now
    bl    _objc_autoreleasePoolPush
    mov   x26, x0
    bl    placekey
    cbz   x0, 9f
    mov   x19, x0
    add   x0, sp, #32
    bl    q_keep
    cls   x0, NSMutableArray
    msg   "array"
    mov   x20, x0
    ldp   x9, x10, [sp, #32]
    ldp   x11, x12, [sp, #48]
    cmp   x11, #0                        // the reader view has no first line
    b.ge  1f
    mov   x12, #0
1:  fmov  d0, x12
    fcvtns x12, d0
    stp   x9, x10, [sp]
    stp   x11, x12, [sp, #16]
    orr   x9, x9, x10                    // the start of the text needs no note
    cmp   x11, #0
    ccmp  x9, #0, #0, le
    b.eq  2f
    add   x0, sp, #64
    mov   x1, #48
    cstr  x2, "%lx %lx %lx %ld"
    bl    _snprintf
    add   x0, sp, #64
    bl    nsc
    mov   x2, x0
    mov   x0, x19
    msg   "stringByAppendingString:"
    mov   x2, x0
    mov   x0, x20
    msg   "addObject:"
2:  bl    placelist
    mov   x21, x0
    mov   x22, x1
    mov   x23, #0
3:  cmp   x23, x22
    b.hs  4f
    mov   x0, x20
    msg   "count"
    cmp   x0, #PLACES
    b.hs  4f
    mov   x0, x21
    mov   x1, x23
    mov   x2, x19
    bl    placeat
    add   x23, x23, #1
    cmp   w1, w2
    b.eq  3b                             // no text, or the old note of this file
    mov   x2, x0
    mov   x0, x20
    msg   "addObject:"
    b     3b
4:  bl    places
    mov   x2, x20
    ns    x3, "Places"
    msg   "setObject:forKey:"
9:  mov   x0, x26
    bl    _objc_autoreleasePoolPop
    RETN

FN q_return, 64                          // the document was opened: back to where the user left it
    bl    _objc_autoreleasePoolPush
    mov   x26, x0
    bl    placekey
    cbz   x0, 9f
    mov   x19, x0
    bl    placelist
    mov   x21, x0
    mov   x22, x1
    mov   x23, #0
1:  cmp   x23, x22
    b.hs  9f
    mov   x0, x21
    mov   x1, x23
    mov   x2, x19
    bl    placeat
    add   x23, x23, #1
    cbz   w2, 1b
    mov   x24, x0
    mov   x0, x19
    msg   "length"
    mov   x2, x0
    mov   x0, x24
    msg   "substringFromIndex:"
    msg   "UTF8String"
    cbz   x0, 9f
    add   x9, sp, #32
    add   x10, sp, #40
    stp   x9, x10, [sp]
    add   x9, sp, #48
    add   x10, sp, #56
    stp   x9, x10, [sp, #16]
    cstr  x1, "%lx %lx %lx %ld"
    bl    _sscanf
    cmp   w0, #4
    b.ne  9f
    ldp   x9, x10, [sp, #32]
    orr   x9, x9, x10
    tbnz  x9, #63, 9f
    ldr   d0, [sp, #56]
    scvtf d0, d0
    str   d0, [sp, #56]
    add   x0, sp, #32
    bl    back
9:  mov   x0, x26
    bl    _objc_autoreleasePoolPop
    RETN

FN q_recent                              // openRecent:
    mov   x0, x2
    msg   "representedObject"
    msg   "fileSystemRepresentation"
    bl    app_open
    RETN

FN q_last                                // reopenLast: the file that was open before this one
    recentsof
    msg   "recentDocumentURLs"
    bl    q_pick
    cbz   x0, 8f
    bl    app_open
    RETN
8:  BEEP
    RETN

// q_pick(x0 NSArray of file NSURL, the last one first) -> x0 path of the first that is there and not in the window, or 0
FN q_pick
    mov   x19, x0
    msg   "count"
    mov   x20, x0
    mov   x21, #0
1:  cmp   x21, x20
    b.hs  8f
    mov   x0, x19
    mov   x2, x21
    msg   "objectAtIndex:"
    add   x21, x21, #1
    msg   "fileSystemRepresentation"
    cbz   x0, 1b
    mov   x22, x0
    mov   w1, #0                         // F_OK
    bl    _access
    cbnz  w0, 1b
    mov   x0, x22
    bl    samefile
    cbnz  w0, 1b
    mov   x0, x22
    RETN
8:  mov   x0, #0
    RETN

// samefile(x0 path) -> w0 1 if that file is the one in the window
.set ST_NLINK, 6
FN samefile, 288
    mov   x19, x0
    ldr   x20, [x28, #G_PATH]
    cbz   x20, 8f
    mov   x1, sp
    bl    _stat
    cbnz  w0, 8f
    mov   x0, x20
    add   x1, sp, #144
    bl    _stat
    cbnz  w0, 8f                         // ours is gone: read what is there
    ldr   w9, [sp]                       // st_dev
    ldr   w10, [sp, #144]
    ldr   x11, [sp, #8]                  // st_ino
    ldr   x12, [sp, #144 + 8]
    cmp   w9, w10
    ccmp  x11, x12, #0, eq
    b.ne  8f
    ldrh  w9, [sp, #ST_NLINK]
    cmp   w9, #1
    b.eq  1f
    mov   x0, x19                        // a file with two names: a save goes to the one that was opened
    mov   x1, x20
    bl    _strcmp
    cbnz  w0, 8f
1:  mov   w0, #1
    RETN
8:  mov   w0, #0
    RETN

// q_same(x0 path) -> w0 1 if that file is the one in the window, which comes to the front
FN q_same
    bl    samefile
    cbz   w0, 8f
    ldr   x0, [x28, #G_WIN]
    msg   "isMiniaturized"
    tbz   w0, #0, 2f
    ldr   x0, [x28, #G_WIN]
    mov   x2, #0
    msg   "deminiaturize:"
2:  bl    q_reload                       // newer on the disk, and no edits here
    mov   w0, #1
    RETN
8:  mov   w0, #0
    RETN

// q_asks() -> x0 the question before unsaved text goes away, NSString. It names the file.
FN q_asks
    ldr   x9, [x28, #G_PATH]
    cbz   x9, 1f
    ldr   x0, [x28, #G_WIN]
    msg   "title"
    mov   x19, x0
    cstr  x0, "Do you want to save the changes you made to \342\200\234"
    bl    nsc
    mov   x1, x19
    bl    join
    mov   x19, x0
    cstr  x0, "\342\200\235?"
    bl    nsc
    mov   x1, x0
    mov   x0, x19
    bl    join
    RETN
1:  ns    x0, "Do you want to save the changes you made?"
    RETN

// ================================================================ text size
.set PT_MIN, 10
.set PT_MAX, 32

FN q_bigger
    mov   x0, #1
    bl    pagesize
    cbnz  w0, 9f
    ldr   w0, [x28, #G_PT]
    add   w0, w0, #1
    bl    resize
9:  RETN
FN q_smaller
    mov   x0, #-1
    bl    pagesize
    cbnz  w0, 9f
    ldr   w0, [x28, #G_PT]
    sub   w0, w0, #1
    bl    resize
9:  RETN
FN q_actual
    mov   x0, #0
    bl    pagesize
    cbnz  w0, 9f
    mov   w0, #PT_BODY
    bl    resize
9:  RETN

// pagesize(x0 1 bigger, -1 smaller, 0 normal) -> w0 1 if the reader view is on: its page took that, not the source text
FN pagesize
    ldr   w9, [x28, #G_READER]
    cbz   w9, 8f
    bl    view_zoom
    tbnz  w0, #31, 7f
    ldr   w9, [x28, #G_TEST]
    cbnz  w9, 9f
    mov   w2, w0
    ns    x3, "PageZoom"
    bl    remember
    b     9f
7:  BEEP
9:  mov   w0, #1
    RETN
8:  mov   w0, #0
    RETN

// resize(w0 points): the user's choice, remembered
FN resize
    cmp   w0, #PT_MIN
    b.lo  8f
    cmp   w0, #PT_MAX
    b.hi  8f
    mov   w19, w0
    bl    q_zoom
    ldr   w9, [x28, #G_TEST]
    cbnz  w9, 9f
    mov   x2, x19
    ns    x3, "TextSize"
    bl    remember
9:  RETN
8:  BEEP
    RETN

// MeditText magnifyWithEvent: two fingers on the trackpad. The size follows them in whole points and is remembered at the end.
FN q_pinch
    mov   x19, x2
    mov   x0, x2
    msg   "phase"
    mov   x20, x0
    ldr   w9, [x28, #G_PT]
    ldr   w10, [x28, #G_PINCHPT]
    tst   x20, #1                        // NSEventPhaseBegan
    ccmp  w10, #0, #4, eq
    b.ne  1f
    str   w9, [x28, #G_PINCHPT]
    str   xzr, [x28, #G_PINCH]
1:  mov   x0, x19
    msg   "magnification"
    ldr   d1, [x28, #G_PINCH]
    fadd  d0, d0, d1
    str   d0, [x28, #G_PINCH]
    fmov  d1, #1.0
    fadd  d0, d0, d1
    ldr   w9, [x28, #G_PINCHPT]
    ucvtf d1, w9
    fmul  d0, d0, d1
    mov   w9, #PT_MIN
    ucvtf d1, w9
    fmaxnm d0, d0, d1
    mov   w9, #PT_MAX
    ucvtf d1, w9
    fminnm d0, d0, d1
    ldr   w9, [x28, #G_PT]
    ucvtf d1, w9
    fabd  d1, d0, d1
    dbl   d2, 0.6                        // more than a half: fingers that rest between two sizes do not flicker
    fcmp  d1, d2
    b.lt  2f
    fcvtas w0, d0
    bl    q_zoom
2:  tst   x20, #8 | 16                   // ended, cancelled
    b.eq  9f
    str   wzr, [x28, #G_PINCHPT]
    ldr   w9, [x28, #G_TEST]
    cbnz  w9, 9f
    ldr   w2, [x28, #G_PT]
    ns    x3, "TextSize"
    bl    remember
9:  RETN

// drop(x0 first object pointer, x1 count): release and forget
FN drop
    mov   x19, x0
    mov   x20, x1
1:  ldr   x0, [x19]
    str   xzr, [x19], #8
    bl    _objc_release
    subs  x20, x20, #1
    b.ne  1b
    RETN

// q_zoom(w0 points of the body text): new fonts, everything else follows from them
FN q_zoom, 32
    ldr   w9, [x28, #G_PT]
    cmp   w9, w0
    b.eq  9f
    mov   w19, w0
    mov   x0, sp
    bl    q_keep
    str   w19, [x28, #G_PT]
    add   x0, x28, #G_FONT
    mov   x1, #32                        // G_FONT and G_FONTX
    bl    drop
    add   x0, x28, #G_ATTR
    mov   x1, #256
    bl    drop
    add   x0, x28, #G_ATTRX
    mov   x1, #X_COUNT
    bl    drop
    add   x0, x28, #G_PARA               // G_PARA, G_PARACODE, G_PARAHEAD
    mov   x1, #3
    bl    drop
    add   x0, x28, #G_PARASRC
    mov   x1, #1
    bl    drop
    bl    paragraphs
    ldr   x0, [x28, #G_TV]
    ldr   x2, [x28, #G_PARA]
    msg   "setDefaultParagraphStyle:"
    mov   w0, #0
    bl    attr
    mov   x2, x0
    ldr   x0, [x28, #G_TV]
    msg   "setTypingAttributes:"
    bl    base
    str   xzr, [x28, #G_STYLED]
    bl    fit
    bl    style_soon
    mov   x0, sp
    bl    back
    ldr   w9, [x28, #G_FINDON]
    cbz   w9, 9f
    bl    find_paint
9:  RETN

// ================================================================ words

// q_words(x0 bytes, x1 length) -> x0 words. A word is a run without spaces that has a letter or digit: list marks and rules
// are none. Chinese and Japanese have no spaces: each character counts as one. Leaf.
q_words:
    mov   x8, x0
    add   x9, x0, x1
    mov   x0, #0
    mov   w10, #0                        // 1: this run counts already
1:  cmp   x8, x9
    b.hs  9f
    ldrb  w11, [x8], #1
    tbnz  w11, #7, 3f
    cmp   w11, #' '
    b.hi  2f
    mov   w10, #0
    b     1b
2:  sub   w12, w11, #'0'
    cmp   w12, #9
    orr   w13, w11, #0x20
    sub   w13, w13, #'a'
    ccmp  w13, #25, #0, hi
    b.hi  1b
    eor   w12, w10, #1
    add   x0, x0, x12
    mov   w10, #1
    b     1b
3:  cmp   w11, #0xe0
    b.lo  5f                             // two bytes: a letter, but for U+0080 to U+00BF
    cmp   w11, #0xf0
    b.hs  6f                             // four: emoji are no words
    ldrb  w12, [x8]
    ldrb  w13, [x8, #1]
    add   x8, x8, #2
    and   w12, w12, #0x3f
    and   w13, w13, #0x3f
    and   w11, w11, #15
    orr   w12, w13, w12, lsl #6
    orr   w11, w12, w11, lsl #12
    mov   w12, #0x3040
    sub   w12, w11, w12
    mov   w13, #0xa000 - 0x3040          // kana, CJK
    cmp   w12, w13
    b.lo  4f
    mov   w12, #0xf900
    sub   w12, w11, w12
    cmp   w12, #0x200
    b.lo  4f
    mov   w12, #0x2000                   // punctuation, arrows, symbols
    sub   w12, w11, w12
    mov   w13, #0x1040
    cmp   w12, w13
    b.lo  1b
    b     7f
4:  add   x0, x0, #1
    mov   w10, #0
    b     1b
5:  add   x8, x8, #1
    cmp   w11, #0xc2
    b.eq  1b
    b     7f
6:  add   x8, x8, #3
    b     1b
7:  eor   w12, w10, #1
    add   x0, x0, x12
    mov   w10, #1
    b     1b
9:  ret

.set WORDS_MINUTE, 240
FN q_tip, 304                            // view:stringForToolTip:point:userData: counted when the pointer rests there, not before
    bl    app_sync
    ldr   x19, [x28, #G_TEXT]
    ldr   x20, [x28, #G_LEN]
    mov   x0, x19
    mov   x1, x20
    bl    q_words
    mov   x21, x0
    mov   x0, x19
    mov   x1, x20
    bl    newlines
    add   x22, x0, #1
    cstr  x9, "s"
    cstr  x10, ""
    cmp   x21, #1
    csel  x11, x10, x9, eq
    cmp   x22, #1
    csel  x12, x10, x9, eq
    stp   x21, x11, [sp]
    stp   x22, x12, [sp, #16]
    add   x0, sp, #48
    mov   x1, #250
    cstr  x2, "%llu word%s, %llu line%s"
    add   x9, x21, #WORDS_MINUTE / 2     // reading time, from two minutes on
    mov   x10, #WORDS_MINUTE
    udiv  x9, x9, x10
    str   x9, [sp, #32]
    cmp   x9, #2
    b.lo  2f
    cstr  x2, "%llu word%s, %llu line%s, %llu minutes to read"
2:  bl    _snprintf
    ldr   w9, [x28, #G_READER]
    cbnz  w9, 1f
    ldr   x0, [x28, #G_TV]
    msg   "selectedRange"
    cbz   x1, 1f
    mov   x23, x0
    add   x24, x0, x1
    mov   x0, x19
    mov   x1, x20
    mov   x2, x23
    bl    app_u2b
    mov   x23, x0
    mov   x0, x19
    mov   x1, x20
    mov   x2, x24
    bl    app_u2b
    sub   x24, x0, x23
    add   x0, x19, x23
    mov   x1, x24
    bl    newlines
    add   x22, x0, #1
    add   x9, x19, x23                   // an LF at the end begins no line
    add   x9, x9, x24
    ldurb w9, [x9, #-1]
    cmp   w9, #10
    cset  w9, eq
    sub   x22, x22, x9
    mov   x1, x24
    add   x0, x19, x23
    bl    q_words
    cstr  x9, "s"
    cstr  x10, ""
    cmp   x0, #1
    csel  x11, x10, x9, eq
    cmp   x22, #1
    csel  x12, x10, x9, eq
    stp   x0, x11, [sp]
    stp   x22, x12, [sp, #16]
    str   x21, [sp, #32]
    add   x0, sp, #48
    mov   x1, #250
    cstr  x2, "%llu word%s in %llu line%s selected, %llu words in the document"
    bl    _snprintf
1:  add   x0, sp, #48
    bl    nsc
    RETN

// ================================================================ start and menus

// q_valid(x0 menu item, x1 action) -> w0 1 if the item can be used now
FN q_valid
    mov   x19, x0
    mov   x20, x1
    ldr   w21, [x28, #G_READER]
    selr  x9, "toggleOutline:"
    cmp   x20, x9
    b.ne  1f
    ldr   x0, [x28, #G_SIDE]
    msg   "isHidden"
    and   w2, w0, #1
    eor   w2, w2, #1
    mov   x0, x19
    msg   "setState:"
    b     8f
1:  selr  x9, "revealFile:"
    selr  x10, "copyPath:"
    cmp   x20, x9
    ccmp  x20, x10, #4, ne
    b.ne  2f
    ldr   x9, [x28, #G_PATH]
    cmp   x9, #0
    cset  w0, ne
    RETN
2:  selr  x9, "revertToSaved:"
    cmp   x20, x9
    b.ne  3f
    ldr   x9, [x28, #G_PATH]
    ldr   w10, [x28, #G_EDITED]
    cmp   x9, #0
    csel  w0, w10, wzr, ne
    RETN
3:  selr  x9, "toggleTask:"
    cmp   x20, x9
    b.ne  31f
    bl    infind
    cbnz  w0, 9f
31: selr  x9, "insertLink:"
    selr  x10, "toggleTask:"
    selr  x11, "codeBlock:"
    selr  x12, "insertImage:"
    selr  x13, "insertRule:"
    cmp   x20, x9
    ccmp  x20, x10, #4, ne
    ccmp  x20, x11, #4, ne
    ccmp  x20, x12, #4, ne
    ccmp  x20, x13, #4, ne
    b.ne  4f
    ldr   w9, [x28, #G_KIND]
    orr   w9, w9, w21
    cmp   w9, #0
    cset  w0, eq
9:  RETN
4:  selr  x9, "textBigger:"
    selr  x10, "textSmaller:"
    selr  x11, "textActual:"
    cmp   x20, x9
    ccmp  x20, x10, #4, ne
    ccmp  x20, x11, #4, ne
    b.ne  8f
    LA    x9, _view_mode                 // table and tree keep their size
    ldr   w9, [x9]
    cmp   w21, #0
    ccmp  w9, #M_PAGE, #4, ne
    cset  w0, eq
    RETN
8:  selr  x9, "keepOnTop:"
    cmp   x20, x9
    b.ne  81f
    ldr   x0, [x28, #G_WIN]
    msg   "level"
    cmp   x0, #0
    cset  w2, ne
    mov   x0, x19
    msg   "setState:"
    b     83f
81: selr  x9, "goBack:"
    cmp   x20, x9
    b.ne  84f
    bl    r_way
    cbnz  x0, 82f
    mov   w0, #0
    RETN
84: selr  x9, "replaceShow:"
    cmp   x20, x9
    b.eq  82f
    selr  x9, "goToLine:"
    selr  x10, "deleteLine:"
    selr  x11, "duplicateLine:"
    cmp   x20, x9
    ccmp  x20, x10, #4, ne
    ccmp  x20, x11, #4, ne
    b.eq  82f
    selr  x9, "moveLineUp:"
    selr  x10, "moveLineDown:"
    selr  x11, "joinLines:"
    cmp   x20, x9
    ccmp  x20, x10, #4, ne
    ccmp  x20, x11, #4, ne
    b.eq  82f
    selr  x9, "nextHeading:"
    selr  x10, "previousHeading:"
    cmp   x20, x9
    ccmp  x20, x10, #4, ne
    b.ne  83f
    ldr   x9, [x28, #G_NTOC]
    cbnz  x9, 82f
    mov   w0, #0
    RETN
82: eor   w0, w21, #1
    RETN
83: mov   w0, #1
    RETN

// submenu(x0 main menu, x1 its menu, x2 title, x3 place, -1 = last) -> x0 the new empty menu in it
FN submenu
    mov   x20, x2
    mov   x21, x3
    mov   x2, x1
    msg   "itemAtIndex:"
    msg   "submenu"
    mov   x19, x0
    msg   "numberOfItems"
    cmp   x21, #0
    csel  x21, x0, x21, lt
    cls   x0, NSMenu
    bl    _objc_alloc
    mov   x2, x20
    msg   "initWithTitle:"
    mov   x22, x0
    mov   x0, x19
    mov   x2, x20
    mov   x3, #0
    ns    x4, ""
    mov   x5, x21
    msg   "insertItemWithTitle:action:keyEquivalent:atIndex:"
    mov   x2, x22
    msg   "setSubmenu:"
    mov   x0, x22
    bl    _objc_release
    mov   x0, x22
    RETN
.macro PLAIN title, sel                  // an item of menu x20 for the text view itself
    mov   x0, x20
    ns    x2, "\title"
    selr  x3, "\sel"
    ns    x4, ""
    msg   "addItemWithTitle:action:keyEquivalent:"
.endm

// q_setup(x0 main menu): what the menu table cannot say, and the count behind the status line
FN q_setup
    mov   x21, x0
    mov   x1, #0
    ns    x2, "Services"
    mov   x3, #2                         // behind About
    bl    submenu
    mov   x2, x0
    ldr   x0, [x28, #G_APP]
    msg   "setServicesMenu:"
    mov   x0, x21
    mov   x1, #2                         // Edit
    ns    x2, "Transformations"
    mov   x3, #-1
    bl    submenu
    mov   x20, x0
    PLAIN "Make Upper Case", "uppercaseWord:"
    PLAIN "Make Lower Case", "lowercaseWord:"
    PLAIN "Capitalize", "capitalizeWord:"
    mov   x0, x21
    mov   x2, #5                         // Window
    msg   "itemAtIndex:"
    msg   "submenu"
    mov   x2, x0
    ldr   x0, [x28, #G_APP]
    msg   "setWindowsMenu:"
    mov   x0, x21
    mov   x2, #6                         // Help
    msg   "itemAtIndex:"
    msg   "submenu"
    mov   x2, x0
    ldr   x0, [x28, #G_APP]
    msg   "setHelpMenu:"
    mov   x0, x21
    mov   x2, #1                         // File
    msg   "itemAtIndex:"
    msg   "submenu"
    mov   x19, x0
    cls   x0, NSMenu
    bl    _objc_alloc
    ns    x2, "Open Recent"
    msg   "initWithTitle:"
    mov   x20, x0
    ldr   x2, [x28, #G_CTL]
    msg   "setDelegate:"
    mov   x0, x19
    ldr   x2, [x28, #G_CTL]
    selr  x3, "openDocument:"
    msg   "indexOfItemWithTarget:andAction:"
    add   x5, x0, #1
    mov   x0, x19
    ns    x2, "Open Recent"
    mov   x3, #0
    ns    x4, ""
    msg   "insertItemWithTitle:action:keyEquivalent:atIndex:"
    mov   x2, x20
    msg   "setSubmenu:"
    mov   x0, x20
    bl    _objc_release
    rect  0, 0, 4000, 40                 // cut to what is seen of the label, whatever its width
    ldr   x0, [x28, #G_SRIGHT]
    ldr   x2, [x28, #G_CTL]
    mov   x3, #0
    msg   "addToolTipRect:owner:userData:"
    RETN

// q_start(): what a real window remembers. Not for pictures and tests.
FN q_start
    ns    x2, "TextSize"
    bl    remembered
    cmp   x0, #PT_MIN
    b.lt  1f
    cmp   x0, #PT_MAX
    b.gt  1f
    bl    q_zoom
1:  ns    x2, "PageZoom"
    bl    remembered
    bl    view_zoomed
    ns    x2, "CheckSpelling"
    bl    remembered
    cbz   x0, 2f
    ldr   x0, [x28, #G_TV]
    mov   w2, #1
    msg   "setContinuousSpellCheckingEnabled:"
2:  ns    x2, "OutlineWidth"
    bl    remembered
    cbz   x0, 3f
    scvtf d0, x0
    ldr   x0, [x28, #G_SPLIT]
    mov   x2, #0
    msg   "setPosition:ofDividerAtIndex:"
3:  ns    x2, "OutlineHidden"
    bl    remembered
    cbz   x0, 9f
    mov   w9, #1
    str   w9, [x28, #G_NOSIDE]
    mov   w0, #0
    bl    app_side
9:  bl    tree_start
    RETN
