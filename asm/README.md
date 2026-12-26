# medit in ARM64 assembly

The program of `../SPEC.md`, plus the file kinds of `FORMATS.md` (text, JSON, XML, HTML, CSV), for Apple Silicon and macOS 26.0 or later. No compiler output is shipped; C and JavaScript are tests only.

## Build
    ./build.sh                 # -> bin/medit
    ./build.sh /tmp/x/medit    # another place, its own objects in obj/medit

Build to another place while you test, then copy. Needs the Xcode command line tools. `app.s` loads AppKit late, so text commands start fast.

## Test
    ./test_cli.sh [BIN]                       # linked program: output, exit codes, endless input
    ./test_tools.sh [CMDS] [SECONDS] [SEED]   # tools.s against the oracle, with guard pages
    ./test_fmt_local.sh [SECONDS] [SEED]      # fmt: region parse against full parse
    ./test_inline.sh DIR [COUNT] [SEED]       # inline.s against lezer
    clang -O1 -mcpu=apple-m4 -I . test_block.c obj/medit/{rt,block,inline}.o -o /tmp/tb   # after build.sh
    node test_block.mjs /tmp/tb --full --count 3000 --seed 5   # blocks and inline against lezer
    ./test_app.sh [DIR]                       # window, save, undo, file kinds
    bin/medit view-selftest DIR               # reader views: tree, tidy text, table, page; DIR must exist
    MEDIT_PARTS=1 bin/medit view-selftest DIR # one part (bits: tree cases text grid page jump pictures)
    python3 test_json.py [BIN] [SECONDS] [SEED]     # the same for test_markup.py, test_csv.py and test_nodes.py
    python3 ../eval/formats_gate.py BIN       # fixed files; ../eval/formats.py BIN: random and hostile ones
    ./package.sh [FOLDER]                     # MarkEdit-asm.app
    python3 ../eval/run.py BIN --name X       # the gate; ../eval/fuzz.py and hostile.py go further

Tests need node; the oracle packages are in `../oracle/node_modules`.

## Files
| File | Work |
|---|---|
| `ABI.md` | contracts between modules; read it first |
| `defs.inc` | kind ids `K_*`, node and arena layout, macros |
| `main.s` | arguments, file load (pipes stop at 1 GiB, files at 4 GiB), output, bench |
| `rt.s` | arena, UTF-8 check, line ends, decimal output |
| `block.s` | block parser, one line at a time; calls `_md_inline` for each leaf |
| `inline.s`, `inline_tab.s` | inline parser; the table file comes from `test_inline_gen_tab.mjs` |
| `tools.s` | tokens, toc, eol, find, fuzzy, fmt |
| `kind.s` | which kind of file, and the way to its scanner |
| `json.s`, `markup.s`, `csv.s` | colours, outline and tidy text of each kind; contract in `FORMATS.md` |
| `nodes.s`, `nodes.inc` | the tree of a JSON, XML or HTML text, and which rows of it show |
| `view.s`, `view_defs.inc` | reader views; `view_selftest.s` is its own check |
| `tree.s` | the reader view that shows the tree: drawing, keys, mouse, find, copy |
| `qol.s` | small comforts of the window: list continuation, new lines with a margin, links, text size, reload, recent files (`../QOL.md`) |
| `replace.s` | Replace and Replace All, Go Back, the reading place in a window of another width |
| `lines.s` | commands on whole lines: Tab, Delete, Duplicate, Move and Join Lines, Go to Line, Code Block, Horizontal Line, headings |
| `links.s` | Cmd+click: the box of a to-do; a link, which one it is and where it may go |
| `app.s`, `app_defs.inc` | window; `app_selftest.s` is its own check |

Flow: load, normalise line ends, `_md_parse` gives a pre-order array of 16-byte nodes, a tool writes into the out arena, one write.

## Add a Markdown extension
Example: `==mark==`. The ids are in table order, so add new kinds at the end.
1. **Oracle first:** add the extension in `../oracle/core.mjs` and the names in `../reference/kinds.tsv`, then make the fixtures again with `../fixtures/gen_expected.py`.
2. **Kinds:** `defs.inc`: `K_Highlight`, `K_HighlightMark`, and raise `K_COUNT`.
3. **Names:** `tools.s`, `token_rows`: one 32-byte row for each kind (tab, name, LF, zeros, length in the last byte).
4. **Inline syntax:** `inline.s`: make the byte an event in `Lnib`, give it a row in `Ljump` and a handler beside `Lh_caret`. A pair mark that nests with emphasis goes through `Ldelim`, and `Lw_delim` picks its node kinds.
   **Block syntax:** `block.s`: a class in `Lclass`, a row in `Lstart_jump`, a handler that uses `push_frame` (container) or `emit` and `close` (leaf). If it can end a paragraph, add it to that check too.
5. **Window:** `app.s`, `kindop`: one style byte for each kind.
6. **fmt:** a block that can run over a blank line at top level must be known to `fmt_region` in `tools.s`. If it is not, `fmt bold` can be wrong. `test_fmt_local.sh` finds this when its word list has the syntax.
7. Run the tests above.

## Add a file kind
`defs.inc`: `FT_*`. `kind.s`: name, extensions, a branch in `_f_scan` (and `_f_tidy`). `build.sh`: the module and its stubs. `app.s`: the kind's name in the status line. `view.s`: `view_has`, if it has a reader view. Then `Info.plist`, `FORMATS.md` and `../eval/formats.py`.

## Traps
- `x18` is not ours. 64 zero bytes follow each text, so vector loads may read past its end.
- A label without `L` starts a new atom. Short branches (`b.eq`, `cbz`, `adr`) to another atom have no relocation, so do not link with `-dead_strip`: one build lost the inline half of `fmt` that way, and `test_cli.sh` looks for it.
- In Apple's assembler `;` starts a comment; `%%` separates instructions.
