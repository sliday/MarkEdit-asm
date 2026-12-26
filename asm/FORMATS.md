# File kinds: contract (read ABI.md first)

The window shows and edits Markdown, plain text, JSON, XML, HTML and CSV. Each kind has a *source* view (coloured text, editable) and may have a *reader* view (read only, built from the text on screen; it never changes the file).

| Kind | id | Extensions | Outline | Reader view |
|---|---|---|---|---|
| markdown | FT_MD 0 | md markdown mdown mkd mkdn mdx qmd; an untitled document | headings | none: the source is styled already |
| text | FT_TEXT 1 | txt text log and all unknown names whose content is not recognised | none | none |
| json | FT_JSON 2 | json jsonl ndjson geojson jsonc webmanifest ipynb | keys | tree, or tidy text |
| xml | FT_XML 3 | xml svg plist rss atom xsd xsl xslt kml gpx xhtml | elements | tree, or tidy text |
| html | FT_HTML 4 | html htm | h1 to h6 | page, or tree |
| csv | FT_CSV 5 | csv tsv tab | none | table |

## Rules for each module
- AAPCS64, Darwin, never x18. No recursion that input depth can drive; depth lives in the scratch arena. No fixed buffer that input can overflow. Near-linear time on every input, hostile input included. Text = valid UTF-8, LF only, up to 4 GB on the command line, followed by 64 zero bytes, so vector loads may read past the end. Text can hold NUL bytes: use the length. A BOM at the start is skipped as blank.
- An arena that is full ends the process, and unsaved text with it. Keep to these worst cases per text byte: scratch 64, out 160, toc 160 bytes (plus 1 MB each). Scratch, out and toc arenas are empty at the call (cur = base) but their memory is NOT zero. `cls` holds len + 64 bytes, zeroed by the caller.
- Colours are for unfinished text too: a scanner never fails. It marks what it knows, marks a wrong byte or token X_ERROR, and goes on.

## Functions
- `_t_kind(x0 path or 0, x1 text, x2 len) -> w0 FT_*` (kind.s)
- `_f_scan(w0 kind, x1 text, x2 len, x3 cls, x4 toc, x5 scratch) -> x0` first error offset or -1; calls the scanner of the kind (kind.s; not for FT_MD)
- `_f_tidy(w0 kind, x1 text, x2 len, x3 out, x4 scratch) -> x0` -1 ok, -2 no tidy text for this kind, else error offset (kind.s)
- `_j_scan`, `_c_scan` `(x0 text, x1 len, x2 cls, x3 toc, x4 scratch) -> x0` first error offset or -1
- `_x_scan(same, w5 = 1 for HTML, 0 for XML) -> x0` the same
- `_j_tidy`, `_x_tidy`, `_c_tidy` `(x0 text, x1 len, x2 out, x3 scratch) -> x0` -1, or the offset where the text is not well formed (then `out` is to be ignored)
- `_c_index(x0 text, x1 len, x2 rows arena) -> x0 rows, x1 columns of the widest row, w2 separator byte`; the arena gets rows + 1 u32: the start of each row, then len
- `_c_cell(x0 text, x1 len, x2 row start, x3 column from 0, w4 separator, x5 out arena) -> x0 pointer, x1 bytes`; x1 = -1 if the row has no such cell. Quotes removed, "" is one ". The pointer may point into the text (nothing written) or into the out arena (appended).

Outline line: `level\tfrom\tto\tline\ttitle\n`, byte offsets, line from 1, level 1 to 6, title without TAB or LF (each becomes a space). At most 5000 lines per file.

## JSON (json.s)
Colours: X_PUNCT `{}[],:`; X_KEY a key with its quotes; X_STRING; X_NUMBER; X_WORD true false null; X_COMMENT `//` and `/* */`; X_ESCAPE inside keys and strings: `\n`, `\u00e9`; X_ERROR all else. RFC 8259 grammar. More than one value at top level is fine (JSON lines). A string with no end stops at the end of its line. Comments get colour and are no scan error; a trailing comma is an error on the closing bracket.
Outline: at depth 1 every key; at depth 2 and 3 only keys whose value is an object or array. Depth counts objects and arrays that hold the key (`{"a":..}` is 1; `[{"a":..}]` is 2). level = depth, from/to = the key with its quotes, title = raw bytes between the quotes.
Tidy: the layout of Python `json.dumps(v, indent=2, ensure_ascii=False)`, but strings and numbers keep their source bytes, duplicate keys stay, order stays. Indent stops growing at 40 levels. Values at top level each end with LF. Not well formed (comments included): the offset of the first bad byte; for text that ends too soon, len. An empty or blank text gives an empty result.

## XML and HTML (markup.s)
Colours: X_PUNCT `<`, `</`, `>`, `/>`, `=`; X_TAG name; X_ATTR attribute name; X_STRING value with its quotes (HTML: also a bare value); X_ESCAPE `&amp;` `&#10;` in text and values; X_COMMENT; X_DECL `<!DOCTYPE ...>` (with an internal subset) and `<?...?>`; X_RAW CDATA section with its marks, and the content of script, style, textarea, title in HTML (title and textarea keep X_ESCAPE); text has no colour (0). HTML follows the WHATWG tokenizer for where tags, comments, attributes and raw text begin and end. XML: a wrong or missing end tag is X_ERROR on its name. HTML end tags are not checked.
Outline, XML: elements at depth 1 to 3 (root = 1), from `<` to after `>` of the start tag, title = name, then a space and the value of `id`, else of `name`, if the tag has it and it is not empty. HTML: h1 to h6, level 1 to 6, from `<` of the start tag to after `>` of its end tag (or where the next heading starts, or the end), title = its text without tags and comments, blanks collapsed and trimmed, entities as in the source; nothing for an empty title.
Tidy (XML only): each child on its own line, 2 spaces per level (stops growing at 40). An element is copied byte for byte if it has `xml:space="preserve"`, or if its direct content has non-blank text, an entity or CDATA, or if it has no child at all. Else its start tag, children and end tag each get a line, and blank text between them goes. Tags, comments, declarations are copied byte for byte. Ends with LF. Well-formedness checked: tags nest and match, one root, quoted attribute values, no duplicate attribute name, comments and CDATA close, only blank text outside the root. Not checked: name characters beyond "no blank, no markup byte", entity names, DTD rules, namespaces.

## CSV (csv.s)
RFC 4180 plus: separator is the one of `,` `;` TAB `|` that occurs most often outside quotes in the first 10 non-empty lines (tie: this order; none: `,`). A quote opens a quoted field only as the first byte of the field; in it `""` is a quote and separators and LF are data; after the closing quote all bytes up to the next separator or LF are taken as they are, like Python's `csv.reader`. A quote with no end runs to the end of the text (X_ERROR on the opening quote). A final LF makes no extra row; an empty line is a row with no cells (`[]`).
Colours: X_PUNCT separators; X_KEY cells of the first row; X_STRING quoted cells; X_NUMBER cells that are only a number (`-?digits[.digits][e[+-]digits]`, digits may have no leading-zero rule); X_ESCAPE `""` in quotes; other cells 0.
Tidy: each row as one JSON array of strings, `["a","b"]\n`, with `"` `\` and control bytes escaped as Python's json.dumps(ensure_ascii=False) does (`\n` `\t` `\r` `\b` `\f`, else `\u00XX`).

## Tree (nodes.s, nodes.inc)
`_n_index` makes one flat array of 32-byte nodes in the order of the text, in one pass and with no recursion. The classes that `_f_scan` gave are its tokenizer.
- Node kinds: 1 object, 2 list, 3 value, 4 element, 5 text, 6 comment or declaration. Offsets are bytes: `from` (with the key), `val` (JSON: the value; element: after its start tag), `to`. `end` is the index after the last node inside, so a closed row costs one step.
- An element that holds one text and nothing else is one node. Text of blanks only is left out.
- JSON and XML must be well formed. An XML DOCTYPE with its `[ ]` is one node.
- HTML may be anything. Void elements and end tags that may be left out (`p li td th tr dt dd option thead tbody tfoot head`) are known. An end tag closes the nearest open element of its name; one that finds none is left out. The search stops at a table, and at a cell if the tag is no table tag. It goes 1000 levels up, and 16 after 20,000 searches that found nothing, so hostile texts stay fast.
- One choice against the HTML standard: `<div/>` is closed, as its writer meant it. Browsers ignore that slash.
- At most 16 million nodes; with more, the tidy text or the page shows.
- First view: as many levels open as fit in 300 rows, a single root always.

## Command line
`medit kind FILE` name of the kind. `medit marks FILE` lines `from\tto\tClass\n`, one for each longest run of one class; class 0 is left out; nothing for markdown and text. `medit outline FILE` outline lines (markdown: same as `toc`). `medit tidy FILE` the tidy text; exit 2 if there is none or the text is not well formed. `medit tree FILE` lines `depth\tkind\tfrom\tval\tto\tchildren\n`, exit 2 if there is no tree or the text is not well formed. All five work under `bench`.

## Window
`app.s` owns G_KIND and G_READER (1 = reader view is on), menus and the choice of view. `view.s` owns what the reader view shows. It never writes to the document.
- `view_has(w0 kind) -> w0` 1 if the kind has a reader view
- `view_show() -> w0` 1 shown, 0 not possible (text not well formed, too long); builds from G_TEXT, covers G_SCROLL and takes the keyboard focus. The caller has called app_sync.
- `view_hide()` takes it away, frees what it built, gives the focus back to G_TV
- `view_find()` Cmd+F while the reader view is on
- `view_error -> x0` after view_show gave 0: a C string that tells why
- `view_next(w0 1 or -1)` the next or previous match while the reader view is on
- `view_jump(x0 entry of the outline, from 0) -> w0` 1 if the reader view went there, 0 if it cannot
- `m_tree`, `m_treeopen`, `m_treeclose` (tree.s): the menu items Structure, Open All, Close All; `tree_valid` says when they are on. `_view_want` has one byte for each kind: 1 = the tree
- `view_shoot(x0 NSBitmapImageRep)` draws what cacheDisplayInRect cannot: the page

## Readings, fixed after the build
- JSON: scan and tidy give the same error offset, the first impossible byte or len (`tru` is red from its start). Only the opening quote of a string without end is red. A wrong closing bracket still closes one level. `{}{}`, `1"a"` are values side by side at top level; `01` and `1true` are errors.
- XML: `--` in a comment, `]]>` in text, `<` in a value, a bare `&`, no blank between attributes and a misplaced DOCTYPE or `<?xml` are errors too. Missing end tag: the error is on the name of the start tag. Text with no root (blank, or only comments and `<?...?>`): tidy refuses it, scan marks nothing red and gives -1. Control bytes and `&#0;` are not checked.
- HTML: a `<` that starts no tag is X_ERROR. CDATA is a comment up to `>`. A heading ends only at the end tag of its own level.
- CSV: in the vote for the separator a quote opens after any of the four candidates, and a line is a record. A quote with no end: scan gives its offset, tidy still gives the data. Quoted cells of the first row are X_KEY. A quoted cell with bytes after its closing quote (`"a"b`) is X_STRING as a whole. `1E5` is a number. After a BOM the first row starts at byte 3.
