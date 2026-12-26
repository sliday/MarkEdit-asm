// replace.s: Replace in the find bar, the way back after a jump, and the reading place when the window gets another width.
.include "app_defs.inc"
.globl r_place, r_show, r_one, r_all, r_note, r_back, r_way, r_hold, r_release
.text

.macro BEEP                              // silent in the self-test
    ldr   w9, [x28, #G_TEST]
    cbnz  w9, Lbp\@
    bl    _NSBeep
Lbp\@:
.endm

// ================================================================ replace

FN r_show                                // replaceShow: Cmd+Option+F
    ldr   w9, [x28, #G_READER]
    cbnz  w9, 8f
    mov   x0, #0
    bl    m_find
    mov   w0, #2
    bl    bar
    ldr   x0, [x28, #G_FFIELD]           // nothing to look for yet: the caret stays there
    msg   "stringValue"
    msg   "length"
    cbz   x0, 9f
    ldr   x0, [x28, #G_WIN]
    ldr   x2, [x28, #G_RFIELD]
    msg   "makeFirstResponder:"
9:  RETN
8:  BEEP
    RETN

// ready() -> w0 1 if the source may change and G_MAT holds at least one match of the text as it is now
FN ready
    ldr   w9, [x28, #G_READER]
    cbnz  w9, 8f
    ldr   w9, [x28, #G_SHORT]            // the shadow ends before the text does
    cbnz  w9, 8f
    ldr   x0, [x28, #G_TV]
    msg   "hasMarkedText"
    tbnz  w0, #0, 8f
    ldr   w9, [x28, #G_DIRTY]
    ldr   w10, [x28, #G_LATE]
    orr   w9, w9, w10
    cbz   w9, 1f
    bl    app_refresh
1:  bl    find_run
    ldr   x9, [x28, #G_NMAT]
    cmp   x9, #0
    cset  w0, ne
    RETN
8:  mov   w0, #0
    RETN

FN r_one                                 // replaceOne: the match that is selected, then on to the next. No match selected: only on to the next
    bl    ready
    cbz   w0, 8f
    ldr   x0, [x28, #G_TV]
    msg   "selectedRange"
    mov   x19, x0
    mov   x20, x1
    bl    first_from
    ldr   x9, [x28, #G_NMAT]
    cmp   x0, x9
    b.hs  2f
    ldr   x9, [x28, #G_MAT]
    add   x9, x9, x0, lsl #3
    ldp   w10, w11, [x9]
    sub   x11, x11, x10
    cmp   x10, x19
    ccmp  x11, x20, #0, eq
    b.ne  2f
    ldr   x0, [x28, #G_RFIELD]
    msg   "stringValue"
    mov   x21, x0
    msg   "length"
    mov   x22, x0
    ldr   x23, [x28, #G_LANDED]
    ldr   x0, [x28, #G_TV]
    msg   "breakUndoCoalescing"
    mov   x0, x19
    mov   x1, x20
    mov   x2, x21
    bl    replace
    add   x0, x19, x22                   // behind the new words: they are not looked at again
    cmp   x23, x19
    csel  x9, x0, x23, eq                // still the same walk: Go Back leads to where it began
    str   x9, [x28, #G_LANDED]
    mov   x1, #0
    bl    choose
2:  mov   x0, #0
    bl    app_find_go
    RETN
8:  BEEP
    RETN

// later_place(x0 40 bytes: what q_keep wrote, G_BACK): undo and redo come by here and go to that place.
// One stands in front of the edit and one behind it: undo runs them from the last to the first, redo the other way.
FN later_place
    mov   x2, x0
    mov   x3, #40
    cls   x0, NSData
    msg   "dataWithBytes:length:"
    bl    place_data
    RETN
FN place_data                            // (x0 NSData)
    mov   x19, x0
    ldr   x0, [x28, #G_TV]
    msg   "undoManager"
    ldr   x2, [x28, #G_CTL]
    selr  x3, "placeBack:"
    mov   x4, x19
    msg   "registerUndoWithTarget:selector:object:"
    RETN
FN r_place                               // placeBack:
    mov   x19, x2
    mov   x0, x2
    bl    place_data                     // for the way there again
    ldr   w9, [x28, #G_DIRTY]
    cbz   w9, 1f
    bl    app_refresh
1:  mov   x0, x19
    msg   "bytes"
    ldr   x9, [x0, #32]
    str   x9, [x28, #G_BACK]
    bl    back
    RETN

// moved(x0 unit, x1 units of the new words) -> x0 where that place is when all matches are replaced. Leaf.
moved:
    LA    x8, _app_G
    ldr   x9, [x8, #G_MAT]
    ldr   x10, [x8, #G_NMAT]
    add   x10, x9, x10, lsl #3
    mov   x11, x0
1:  cmp   x9, x10
    b.hs  9f
    ldp   w12, w13, [x9], #8
    cmp   x12, x11
    b.hs  9f
    cmp   x13, x11
    b.hi  2f
    sub   x14, x13, x12
    sub   x14, x1, x14
    add   x0, x0, x14
    b     1b
2:  sub   x14, x11, x12                  // inside a match: behind the new words
    sub   x0, x0, x14
    add   x0, x0, x1
9:  ret

.set ALL_BITS, 29                        // the new text has fewer than 2^29 units
FN r_all, 96                             // replaceAll: one edit, one undo step. The place on screen stays
    bl    ready
    cbz   w0, 8f
    ldr   x0, [x28, #G_RFIELD]
    msg   "stringValue"
    mov   x21, x0
    msg   "length"
    mov   x22, x0
    ldr   x19, [x28, #G_MAT]
    ldr   x20, [x28, #G_NMAT]
    add   x20, x19, x20, lsl #3          // end of the matches
    ldr   w23, [x19]                     // from the first match to the last
    ldur  w24, [x20, #-4]
    sub   x24, x24, x23
    mov   x25, x24                       // units of what comes in its place
    mov   x9, x19
1:  ldp   w10, w11, [x9], #8
    sub   x10, x10, x11
    add   x25, x25, x10
    add   x25, x25, x22
    cmp   x9, x20
    b.lo  1b
    lsr   x9, x25, #ALL_BITS
    cbnz  x9, 8f
    add   x0, x24, x22                   // old text, new words
    add   x0, x0, x25
    lsl   x0, x0, #1
    add   x0, x0, #16
    bl    _malloc
    cbz   x0, 8f
    mov   x26, x0
    ldr   x0, [x28, #G_ST]
    msg   "string"
    mov   x2, x26
    mov   x3, x23
    mov   x4, x24
    msg   "getCharacters:range:"
    add   x27, x26, x24, lsl #1
    mov   x0, x21
    mov   x2, x27
    mov   x3, #0
    mov   x4, x22
    msg   "getCharacters:range:"
    add   x0, x27, x22, lsl #1           // write
    mov   x8, x0
    mov   x9, x19
    sub   x10, x26, x23, lsl #1          // unit 0 of the document would be here
    mov   x11, x23                       // unit reached
2:  ldp   w12, w13, [x9], #8
3:  cmp   x11, x12                       // the text in front of the match
    b.hs  4f
    ldrh  w14, [x10, x11, lsl #1]
    strh  w14, [x0], #2
    add   x11, x11, #1
    b     3b
4:  mov   x11, x13
    mov   x15, #0
5:  cmp   x15, x22
    b.hs  6f
    ldrh  w14, [x27, x15, lsl #1]
    strh  w14, [x0], #2
    add   x15, x15, #1
    b     5b
6:  cmp   x9, x20
    b.lo  2b
    mov   x1, x8
    mov   x2, x25
    mov   x0, #0
    bl    _CFStringCreateWithCharacters
    mov   x27, x0
    mov   x0, x26
    bl    _free
    cbz   x27, 8f
    ldr   x26, [x28, #G_NMAT]
    mov   x0, sp
    bl    q_keep
    ldr   x9, [x28, #G_BACK]
    str   x9, [sp, #32]
    ldr   x0, [x28, #G_TV]
    msg   "breakUndoCoalescing"
    mov   x0, sp
    bl    later_place
    ldr   x0, [x28, #G_BACK]
    cbz   x0, 61f
    sub   x0, x0, #1
    mov   x1, x22
    bl    moved
    add   x0, x0, #1
61: str   x0, [sp, #32]
    ldr   x0, [sp]
    mov   x1, x22
    bl    moved
    stp   x0, xzr, [sp]
    ldr   x0, [sp, #16]
    tbnz  x0, #63, 62f                   // an empty text has no first character
    mov   x1, x22
    bl    moved
    str   x0, [sp, #16]
62: mov   x0, x23
    mov   x1, x24
    mov   x2, x27
    bl    replace
    ldr   x9, [sp, #32]
    str   x9, [x28, #G_BACK]
    mov   x0, x27
    bl    _CFRelease
    mov   x0, sp
    bl    later_place
    ldr   x0, [x28, #G_TV]
    msg   "breakUndoCoalescing"
    ldr   w9, [x28, #G_LATE]             // refresh now: the matches and the count belong to the old text
    cbz   w9, 7f
    str   wzr, [x28, #G_LATE]
    cls   x0, NSObject
    ldr   x2, [x28, #G_CTL]
    selr  x3, "refreshLate:"
    mov   x4, #0
    msg   "cancelPreviousPerformRequestsWithTarget:selector:object:"
7:  bl    app_refresh
    mov   x0, sp
    bl    back
    str   x26, [sp]
    add   x0, sp, #32
    mov   x1, #60
    cstr  x2, "%llu replaced"
    bl    _snprintf
    add   x0, sp, #32
    bl    nsc
    mov   x2, x0
    ldr   x0, [x28, #G_FCOUNT]
    msg   "setStringValue:"
    RETN
8:  BEEP
    RETN

// ================================================================ the way back

// r_note(x0 unit): the caret is about to jump there. Where it was is kept, but a jump right after a jump keeps the first place.
FN r_note
    mov   x19, x0
    str   wzr, [x28, #G_PLACED]          // a jump while the window changes: the new place counts
    ldr   x0, [x28, #G_TV]
    msg   "selectedRange"
    cmp   x0, x19
    b.eq  9f
    ldr   x9, [x28, #G_BACK]
    ldr   x10, [x28, #G_LANDED]
    str   x19, [x28, #G_LANDED]
    cmp   x9, #0
    ccmp  x0, x10, #0, ne
    b.eq  9f
    add   x0, x0, #1
    str   x0, [x28, #G_BACK]
    str   wzr, [x28, #G_EDITWAY]
9:  RETN

// r_way() -> x0 where Go Back leads + 1: to the place before the last jump. No jump yet: to the last edit, if the caret is not there. Else 0
FN r_way
    ldr   x0, [x28, #G_BACK]
    cbnz  x0, 9f
    ldr   x19, [x28, #G_EDITAT]
    cbz   x19, 9f
    ldr   x0, [x28, #G_TV]
    msg   "selectedRange"
    add   x0, x0, x1                     // marks round words, a new link: the caret stands a little in front of the end
    sub   x0, x0, x19
    add   x0, x0, #3
    cmp   x0, #4
    csel  x0, xzr, x19, ls
9:  RETN

FN r_back                                // goBack: and once more: there again
    ldr   w9, [x28, #G_READER]
    cbnz  w9, 8f
    bl    r_way
    mov   x19, x0
    cbz   x0, 8f
    ldr   x9, [x28, #G_BACK]
    cbnz  x9, 2f
    mov   w9, #1
    str   w9, [x28, #G_EDITWAY]
2:  sub   x19, x19, #1
    ldr   x9, [x28, #G_CURLEN]
    cmp   x19, x9
    csel  x19, x19, x9, ls
    ldr   w9, [x28, #G_DIRTY]
    cbz   w9, 1f
    bl    app_refresh
1:  ldr   x0, [x28, #G_TV]
    msg   "selectedRange"
    add   x0, x0, #1
    str   x0, [x28, #G_BACK]
    mov   x9, #-1
    str   x9, [x28, #G_LANDED]
    ldr   x0, [x28, #G_TV]
    msg   "breakUndoCoalescing"
    mov   x0, x19
    mov   x1, #0
    bl    app_show
    ldr   x0, [x28, #G_WIN]
    ldr   x2, [x28, #G_TV]
    msg   "makeFirstResponder:"
    RETN
8:  BEEP
    RETN

// ================================================================ another width

FN r_hold                                // windowWillStartLiveResize: and the way to and from the full screen
    str   wzr, [x28, #G_PLACED]
    ldr   w9, [x28, #G_READER]
    cbnz  w9, 9f
    add   x0, x28, #G_PLACE
    bl    q_keep
    mov   w9, #1
    str   w9, [x28, #G_PLACED]
9:  RETN
FN r_release                             // it is over: the line that was on top is on top again
    ldr   w9, [x28, #G_PLACED]
    ldr   w10, [x28, #G_READER]
    str   wzr, [x28, #G_PLACED]
    cmp   w10, #0
    csel  w9, w9, wzr, eq
    cbz   w9, 9f
    add   x0, x28, #G_PLACE
    bl    place
9:  RETN
