# medit: one contract, two rewrites (Blood, ARM64 asm)

Source app: MarkEdit (../). Target: macOS arm64, Apple M4 Max. The oracle decides; if this text and the oracle differ, the oracle wins and you report it.

## Scope
In: Markdown parser MarkEdit uses (`@lezer/markdown` 1.8.3 + GFM, Subscript, Superscript, Emoji), outline, line endings, literal find, fuzzy line match, format toggles, native editor window.
Out (say so in reports): MarkEdit's math and link-definition parser add-ons, nested code/HTML highlighting, front matter, workspaces, extensions, Writing Tools, AppleScript, updater, Quick Look, preview, settings.

## CLI
`medit CMD ARGS FILE`. Output to stdout, byte exact. Exit 0 ok; 2 for bad arguments, unreadable file or invalid UTF-8 (one line on stderr, empty stdout). Empty file is valid. A closed pipe must not crash. No size limit below 1 GiB; no fixed-size buffer that input can overflow; no stack recursion that input depth can overflow.
"Normalised text" = CRLF and lone CR become LF. All offsets are BYTE offsets in normalised UTF-8 text. A BOM is ordinary text.

| Command | Output |
|---|---|
| `tokens FILE` | one line per syntax node, pre-order: `from\tto\tName\n`, starting with Document |
| `toc FILE` | per heading: `level\tfrom\tto\tline\ttitle\n` (line is 1-based) |
| `eol detect\|lf\|crlf\|cr FILE` | detect: `none\|lf\|crlf\|cr` + LF; else converted text |
| `find NEEDLE FILE` | non-overlapping matches `from\tto\n`; ASCII case-insensitive, other bytes exact; empty needle: no output |
| `fuzzy QUERY FILE` | for each LF-separated line of normalised text that matches (a final empty line does not count as a line): `lineno\trank\tpenalty\tstart-end,start-end\n`, file order. Rules: FuzzyMatcher.swift, `matchFileStem: false`, but folding is ASCII case only, and one element = one Unicode scalar. Ranges are byte offsets in the line. isLetter/isNumber: ASCII letters and digits, and EVERY scalar >= 0x80 counts as a letter. Empty query: no output |
| `fmt KIND FROM TO FILE` | apply MarkEdit's toggle to one selection FROM..TO (byte offsets, FROM<=TO, on scalar boundaries, else exit 2). Output: `anchor\thead\n` then the new text. KIND: bold italic strike code h1..h6 quote bullet number todo |
| `bench CMD N ARGS... FILE` | runs CMD's work N times in-process on the loaded file, output formatted into memory and discarded, prints median nanoseconds per run as one integer + LF. File reading, UTF-8 check and process start are outside the clock; line-ending normalisation is inside |
| `app [FILE]` | opens the editor window |
| `app-snapshot FILE OUT.png` | renders the editor window content for FILE at 900x640 points, no visible window needed, exit 0 |

Kind ids 0..57: reference/kinds.tsv. Parser reference: reference/lezer-markdown-1.8.3.js (its positions are UTF-16; yours are bytes; its character class tests use Unicode Punctuation, see the source). Toggle sources: ../CoreEditor/src/modules/commands/, ../CoreEditor/src/modules/{lines,selection}/.

## App
One window, one document: load, edit (type, delete, select, copy/paste, undo/redo), Cmd+S saves with the file's original line endings, Cmd+B / Cmd+I and Cmd+1..6 use the engine's fmt, live highlighting of headings, strong, emphasis, inline code, code blocks, links, quotes and list marks from the engine's own tokens, outline sidebar from the engine's own toc (click jumps), status line with line, column and characters, Cmd+F find, light and dark. Never lose data: save is write-temp-then-rename; a failed save tells the user. Closing with unsaved edits asks.

## Rules
- Real implementation only: no embedded JS engine, no shelling out, no call to the oracle, no hard-coded fixture answers. C may be used only as a test oracle; it does not ship.
- Blood ships only Blood code plus Blood's own packages. Asm ships only our words/asm plus system libraries and frameworks.
- The parser may be non-incremental. Time must be near linear on normal text.

## Score (fixed before any result)
Gate: 100% byte-exact on fixtures. A side that fails the gate cannot win unless both fail.
Correctness on held-out fuzz 30, robustness (crash, hang, hostile input) 15, speed 20, app 15, size and memory and launch 10, maintainability 10.
Speed: geometric mean of per-command time ratios against the other side.

## Clarifications from the oracle (same for both sides)
1. fmt selection arithmetic is in UTF-16 units, as in MarkEdit; convert the result to bytes. A position inside a surrogate pair prints as scalar start + 2 bytes.
2. A toggle that throws in MarkEdit (new selection past the document end; bullet/number/todo on 2+ lines that are all empty) leaves text and selection as before, exit 0.
3. toc: an ATX title drops the FIRST match of ` {0,3}#+ +` anywhere in the heading text. A Setext title is the first line after JS trim() (Unicode spaces and BOM too).
Oracles: `oracle/fuzzy QUERY FILE`, `node oracle/fmt.mjs KIND FROM TO FILE`; batch modes: `fuzzy --batch`, `fmt.mjs --batch`, `batch.mjs` (formats in the file heads).
4. Deep nesting: the tree builder in `@lezer/common` (`Tree.build`, depth cut-off 2500) flattens nodes past that depth and keeps only the leaves. `tokens` must match it. Source: oracle/node_modules/@lezer/common/dist/index.js. Where node's own stack fails, only "no crash, no hang" counts.
