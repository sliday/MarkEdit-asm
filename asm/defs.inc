// defs.inc: constants and small macros for every asm module. Owner: main.
// Use: .include "defs.inc"   (build.sh passes -I asm)

// Node: 16 bytes, pre-order. end = absolute array index just past the last descendant.
.set N_FROM, 0
.set N_TO,   4
.set N_KIND, 8
.set N_END,  12
.set N_SIZE, 16

// Arena: 24 bytes. Free bytes = limit - cur.
.set A_BASE,  0
.set A_CUR,   8
.set A_LIMIT, 16
.set A_SIZE,  24

.set TEXT_SLACK, 64         // zero bytes that follow each text buffer

// fmt kinds, SPEC order
.set F_BOLD, 0
.set F_ITALIC, 1
.set F_STRIKE, 2
.set F_CODE, 3
.set F_H1, 4
.set F_H6, 9
.set F_QUOTE, 10
.set F_BULLET, 11
.set F_NUMBER, 12
.set F_TODO, 13

// Node kinds, from ../reference/kinds.tsv
.set K_Document, 0
.set K_CodeBlock, 1
.set K_FencedCode, 2
.set K_Blockquote, 3
.set K_HorizontalRule, 4
.set K_BulletList, 5
.set K_OrderedList, 6
.set K_ListItem, 7
.set K_ATXHeading1, 8
.set K_ATXHeading2, 9
.set K_ATXHeading3, 10
.set K_ATXHeading4, 11
.set K_ATXHeading5, 12
.set K_ATXHeading6, 13
.set K_SetextHeading1, 14
.set K_SetextHeading2, 15
.set K_HTMLBlock, 16
.set K_LinkReference, 17
.set K_Paragraph, 18
.set K_CommentBlock, 19
.set K_ProcessingInstructionBlock, 20
.set K_Escape, 21
.set K_Entity, 22
.set K_HardBreak, 23
.set K_Emphasis, 24
.set K_StrongEmphasis, 25
.set K_Link, 26
.set K_Image, 27
.set K_InlineCode, 28
.set K_HTMLTag, 29
.set K_Comment, 30
.set K_ProcessingInstruction, 31
.set K_Autolink, 32
.set K_HeaderMark, 33
.set K_QuoteMark, 34
.set K_ListMark, 35
.set K_LinkMark, 36
.set K_EmphasisMark, 37
.set K_CodeMark, 38
.set K_CodeText, 39
.set K_CodeInfo, 40
.set K_LinkTitle, 41
.set K_LinkLabel, 42
.set K_URL, 43
.set K_Table, 44
.set K_TableHeader, 45
.set K_TableRow, 46
.set K_TableCell, 47
.set K_TableDelimiter, 48
.set K_Task, 49
.set K_TaskMarker, 50
.set K_Strikethrough, 51
.set K_StrikethroughMark, 52
.set K_Subscript, 53
.set K_SubscriptMark, 54
.set K_Superscript, 55
.set K_SuperscriptMark, 56
.set K_Emoji, 57
.set K_COUNT, 58

// File kinds, see FORMATS.md
.set FT_MD, 0
.set FT_TEXT, 1
.set FT_JSON, 2
.set FT_XML, 3
.set FT_HTML, 4
.set FT_CSV, 5
.set FT_COUNT, 6

// Classes of source text, one byte per text byte. Names in the same order: kind.s, xnames
.set X_NONE, 0
.set X_PUNCT, 1
.set X_KEY, 2
.set X_STRING, 3
.set X_NUMBER, 4
.set X_WORD, 5
.set X_COMMENT, 6
.set X_ESCAPE, 7
.set X_TAG, 8
.set X_ATTR, 9
.set X_DECL, 10
.set X_RAW, 11
.set X_ERROR, 12
.set X_COUNT, 13

// LA reg, symbol: address of a symbol of this image (any section, any module)
.macro LA reg, sym
    adrp  \reg, \sym@PAGE
    add   \reg, \reg, \sym@PAGEOFF
.endm

// ROOM arena, need, cur, tmp: cur = arena.cur; at least `need` (x register or #imm) bytes are free, else exit 2.
// Kills cur, tmp and flags. x30 dies only on the path that never returns.
.macro ROOM ar, need, cur, tmp
    ldp   \cur, \tmp, [\ar, #A_CUR]
    sub   \tmp, \tmp, \cur
    cmp   \tmp, \need
    b.hs  Lroom\@
    bl    _ar_oom
    brk   #1                                // never reached; tells mc lint that this path ends
Lroom\@:
.endm

// PUSH / POP frame helpers: FRAME n saves fp, lr and reserves n bytes (multiple of 16) below them
.macro FRAME n
    stp   x29, x30, [sp, #-16]!
    mov   x29, sp
    .if \n
    sub   sp, sp, #\n
    .endif
.endm
.macro UNFRAME
    mov   sp, x29
    ldp   x29, x30, [sp], #16
    ret
.endm
