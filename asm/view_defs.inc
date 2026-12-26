// view_defs.inc: state and frame of the reader views, shared by view.s and tree.s. Owner: view.
.set M_TEXT, 1
.set M_GRID, 2
.set M_PAGE, 3
.set M_TREE, 4

.set woff, 0
.macro W name, size=8
    .set  \name, woff
    .set  woff, woff + \size
.endm
    W W_OUT, 24             // tidy text, page source, rows for the clipboard
    W W_SCR, 24
    W W_TOC, 24
    W W_CLS, 24             // class per byte, then per UTF-16 unit with the two flags below
    W W_ROWS, 24            // u32 start of each row, then the length. Tree: the nodes, see nodes.inc
    W W_TEXT, 24            // the grid's own copy
    W W_CELL, 24            // tree: u32 node of each row
    .set W_ARENAS, 7
    W W_LEN                 // bytes in W_TEXT
    W W_UNITS               // units in W_CLS
    W W_NROWS               // rows with the heading row. Tree: rows that show
    W W_NCOLS
    .set W_NODES, W_NCOLS   // tree: nodes
    W W_SHOWN
    W W_SEP
    W W_BOX                 // container; the views in it are owned by it
    W W_BODY                // scroll view or page
    W W_MAIN                // text view, table or page: gets the focus
    W W_BAR
    W W_FIELD
    W W_COUNT
    W W_NOTE
    W W_NOTELINE
    W W_CTL
    W W_KEPT                // scroll view of the grid, for the life of the process: AppKit leaks the backdrop of the header
                            // (NSScrollPocket, 100 KB) with each scroll view that dies
    W W_GRIDCLASS
    W W_TREECLASS
    W W_CUT                 // paragraph style of a row of the tree
    W W_WEBCLASS
    W W_RULES               // compiled once
    W W_JUMP                // answer of the page to view_jump: 0 not yet, 1 no, 2 yes
    W W_PAGE                // +1 text that waits for the rules
    W W_SNAP
    W W_URL                 // self-test: the link that would have opened
    W W_BOARD               // self-test: a pasteboard of our own
    W W_ENTER               // tree: node that was selected when it came on screen
    W W_CW                  // width of a character
    W W_MODE, 4
    W W_BUSY, 4             // rules are being compiled
    W W_FIRST, 4            // our own load is on its way
    W W_LOADED, 4
    W W_ZOOM, 4             // the page in tenths of its own size, 0 = not set: as it is
    W W_PAD4, 4
    W W_ERR, 160
    W W_SIZE, 0

.macro WFN name, loc=0                   // x28 = app state, x27 = ours
    FN    \name, \loc
    LA    x27, _view_G
.endm
