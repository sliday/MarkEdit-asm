// app_defs.inc: macros and state layout shared by app.s and app_selftest.s. Owner: app.
.include "defs.inc"

// ---- frames. FN saves x19-x28 and points x28 at the app state; \loc bytes of locals sit at sp.
.macro FN name, loc=0
    .p2align 2
\name:
    stp   x29, x30, [sp, #-96]!
    mov   x29, sp
    stp   x19, x20, [sp, #16]
    stp   x21, x22, [sp, #32]
    stp   x23, x24, [sp, #48]
    stp   x25, x26, [sp, #64]
    stp   x27, x28, [sp, #80]
    .if \loc
    sub   sp, sp, #\loc
    .endif
    LA    x28, _app_G
.endm
.macro RETN
    mov   sp, x29
    ldp   x19, x20, [sp, #16]
    ldp   x21, x22, [sp, #32]
    ldp   x23, x24, [sp, #48]
    ldp   x25, x26, [sp, #64]
    ldp   x27, x28, [sp, #80]
    ldp   x29, x30, [sp], #96
    ret
.endm

// ---- Objective-C. Use cls and ext only in routines that saved x30: see nsc. dyld resolves classes and selectors once; each use is one load.
.macro cls r, name
    adrp  \r, _OBJC_CLASS_$_\name@GOTPAGE
    ldr   \r, [\r, _OBJC_CLASS_$_\name@GOTPAGEOFF]
.endm
.macro selr r, text                      // \r = SEL
    .section __TEXT,__objc_methname,cstring_literals
Lmn\@: .asciz "\text"
    .section __DATA,__objc_selrefs,literal_pointers,no_dead_strip
    .p2align 3
Lsr\@: .quad Lmn\@
    .text
    adrp  \r, Lsr\@@PAGE
    ldr   \r, [\r, Lsr\@@PAGEOFF]
.endm
.macro msg text                          // [x0 text, x2, ...]
    selr  x1, "\text"
    bl    _objc_msgSend
.endm
.macro ns r, text                        // constant ASCII NSString
    .section __TEXT,__cstring,cstring_literals
Lns\@: .asciz "\text"
Lne\@:
    .section __DATA,__cfstring
    .p2align 3
Lcf\@: .quad ___CFConstantStringClassReference, 0x7c8, Lns\@, Lne\@ - Lns\@ - 1
    .text
    LA    \r, Lcf\@
.endm
.macro cstr r, text
    .section __TEXT,__cstring,cstring_literals
Lcs\@: .asciz "\text"
    .text
    LA    \r, Lcs\@
.endm
.macro ext r, sym                        // value of an imported constant (NSString *const, ...)
    adrp  \r, \sym@GOTPAGE
    ldr   \r, [\r, \sym@GOTPAGEOFF]
    ldr   \r, [\r]
.endm
.macro rect a, b, c, d                   // d0-d3; kills x9
    .const
    .p2align 3
Lrc\@: .double \a, \b, \c, \d
    .text
    LA    x9, Lrc\@
    ldp   d0, d1, [x9]
    ldp   d2, d3, [x9, #16]
.endm
.macro dbl r, v                          // one double; kills x9
    .const
    .p2align 3
Ldb\@: .double \v
    .text
    adrp  x9, Ldb\@@PAGE
    ldr   \r, [x9, Ldb\@@PAGEOFF]
.endm

// ---- state, one zero-filled block at _app_G
.set voff, 0
.macro V name, size=8
    .set  \name, voff
    .set  voff, voff + \size
.endm
// arenas (base, cur, limit)
    V G_TEXT, 24            // UTF-8 shadow of the text storage, LF only, 64 zero bytes behind it
    V G_NODE, 24            // syntax nodes
    V G_SCR, 24             // parser scratch
    V G_OUT, 24             // fmt / eol output
    V G_TOC, 24             // toc output, titles live here
    V G_ENT, 24             // outline entries, 24 bytes: u32 level, u32 from byte, title pointer, title length
    V G_FIND, 24            // find output
    V G_MAT, 24             // matches in UTF-16 units: u32 from, u32 to
    V G_SB, 24              // style per text byte
    V G_WANT, 24            // style per UTF-16 unit, as the engine wants it
    V G_CUR, 24             // style per UTF-16 unit, as the storage has it; 255 = unknown
    V G_SAVED, 24           // text as last loaded or saved, to know "edited"
    V G_RAW, 24             // file bytes
    .set G_ARENAS, 13
    V G_LEN                 // bytes in G_TEXT
    V G_U16                 // UTF-16 units in the storage at the last sync
    V G_CHARS               // Unicode scalars
    V G_CURLEN              // units tracked in G_CUR
    V G_WANTLEN             // units valid in G_WANT; 0 = nothing to apply
    V G_SAVEDLEN
    V G_NTOC
    V G_TOCHASH
    V G_NMAT
    V G_COST                // ns of the last full refresh
    V G_EDAT                // edits since the last sync, as one: units G_EDAT .. G_EDOLD of the synced text became
    V G_EDNEW               // G_EDAT .. G_EDNEW of the storage. Valid while G_DIRTY is set
    V G_EDOLD
    V G_STYLED              // the background pass goes on from this unit
    V G_EOL                 // 1 lf 2 crlf 3 cr
    V G_PATH                // malloc'd C string or 0
    V G_FSTAMP, 48          // mtime sec, nsec, size, inode, ctime sec, nsec of the file as we last saw it
    V G_MAX                 // longer texts are not parsed: the engine ends the process when an arena is full
    V G_SAID                // self-test: last words of the last complaint
    V G_CTL                 // controller
    V G_APP
    V G_WIN
    V G_ST                  // NSTextStorage
    V G_LM
    V G_TC
    V G_TV
    V G_SCROLL
    V G_CLIP
    V G_SPLIT
    V G_SIDE
    V G_PANE
    V G_TABLE
    V G_NOHEAD              // "No headings"
    V G_BAR                 // find bar
    V G_FFIELD
    V G_FCOUNT
    V G_SLEFT
    V G_SRIGHT
    V G_NAMES               // @[aqua, darkAqua]
    V G_FONT, 128           // fonts: index = style & 31
    V G_FONTX, 128
    V G_ROWCLASS            // our small subclasses
    V G_LAYCLASS
    V G_SPLITCLASS
    V G_CODEBG              // the colour object behind inline code
    V G_PARA                // paragraph styles
    V G_PARACODE
    V G_PARAHEAD
    V G_ATTR, 2048          // attribute dictionaries by style byte, made on first use
    V G_DIRTY, 4            // storage is newer than G_TEXT
    V G_EDITED, 4           // text differs from the file
    V G_LATE, 4             // a delayed refresh is scheduled
    V G_MORE, 4             // a background styling pass is scheduled
    V G_FINDON, 4
    V G_QUIET, 4            // our own outline selection: do not jump
    V G_DISCARD, 4          // the user chose "Don't Save"
    V G_TEST, 4             // self-test: no modal windows
    V G_ANSWER, 4           // self-test: button index that ask() returns
    V G_ASKED, 4            // self-test: how often ask() ran
    V G_MARKED, 4           // find colours are on the layout
    V G_SHORT, 4            // G_TEXT does not hold the whole text: do not save
    V G_MIXED, 4            // the file mixes line endings and the user does not know yet
    V G_KIND, 4             // FT_*
    V G_READER, 4           // the reader view covers the text
    V G_HASV, 4             // this kind has a reader view
    V G_VIEWPREF, 4         // MEDIT_VIEW: 0 by kind, 1 source, 2 reader
    V G_NOSIDE, 4           // the user hid the outline
    V G_ATTRX, 8*X_COUNT    // attribute dictionaries by class, for all kinds but markdown
    V G_PARASRC             // their paragraph style
    V G_HOLD, 4             // app_load goes to the reader view: see quiet
    V G_OWED, 4             // the source text still needs base() and its first line on top; 2: only the last
    V G_RDERR               // why there is no reader view: C string or 0
    V G_VBTN                // Show Source / Show Reader
    V G_UNDO                // the undo manager of the document
    V G_UNDO0               // an empty one, for the reader view
    V G_PT, 4               // points of the body text
    V G_OURS, 4             // `replace` is at work: not the user's typing
    V G_TEXTCLASS
    V G_BOARD               // self-test: its own clipboard, else 0
    V G_STORE               // self-test: a dictionary for the places of files, else 0
    V G_LOCKED, 4           // the file has no write rights: a save will refuse
    V G_PINCHPT, 4          // text size at the start of a pinch, 0 = none is going on
    V G_PINCH               // double: how far it went
    V G_BACK                // where the caret was before the last jump + 1, 0 = no jump yet
    V G_LANDED              // where that jump put it
    V G_RBAR                // the Replace row under the find bar
    V G_RFIELD
    V G_PLACE, 32           // the place on screen before the window gets another width, see q_keep
    V G_PLACED, 4           // it holds one
    V G_REPON, 4            // the Replace row is open
    V G_EDITAT              // behind the last edit + 1, 0 = none in this document
    V G_EDITWAY, 4          // G_BACK is the other end of a way back to the last edit: the next edit starts anew
    V G_WRAPPED, 4          // Find went over the end of the text to the match at this unit + 1, else 0
    V G_SIZE, 0

// style byte of markdown (all other kinds: the class X_*): bits 0-1 size (0 body, 1-3 headings), 2 mono, 3 bold, 4 italic, 5-7 role
.set S_MONO, 4
.set S_BOLD, 8
.set S_ITAL, 16
.set R_TEXT, 0
.set R_DIM,  1              // markup
.set R_LINK, 2
.set R_QUOTE, 3             // with mono: dim outside a code block
.set R_CODE, 4              // inline code
.set R_LIST, 5              // with mono: table text
.set R_STRIKE, 6
.set R_HTML, 7
.set STYLE_UNKNOWN, 255
.set PT_BODY, 15            // the sizes in app.s are made for this
