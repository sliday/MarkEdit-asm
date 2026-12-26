// kind.s: which kind of file is it, and the way to its scanner. Contract: FORMATS.md. Owner: lead.
.include "defs.inc"
.section __TEXT,__text,regular,pure_instructions
.globl _t_kind, _t_kinds, _f_scan, _f_tidy, _t_marks

// _t_kind(x0 path or 0, x1 text, x2 len) -> w0 FT_*. The name decides; an unknown name leaves it to the first bytes.
.p2align 4
_t_kind:
    cbz   x0, Lk_md
    mov   x3, #0                            // place of the last dot in the last part of the path
1:  ldrb  w4, [x0], #1
    cbz   w4, 2f
    cmp   w4, #'/'
    csel  x3, xzr, x3, eq
    cmp   w4, #'.'
    csel  x3, x0, x3, eq
    b     1b
2:  cbz   x3, Lk_text
    mov   x5, #0                            // extension, lower case, first letter lowest: up to 8 bytes; w6 = shift
    mov   w6, #0
    mov   x8, #0                            // the bytes after the first 8
3:  ldrb  w4, [x3], #1
    cbz   w4, 5f
    sub   w7, w4, #'A'
    cmp   w7, #25
    add   w7, w4, #32
    csel  w4, w7, w4, ls
    cmp   w6, #64
    b.hs  4f
    lsl   x7, x4, x6
    orr   x5, x5, x7
    add   w6, w6, #8
    b     3b
4:  cmp   w6, #120
    b.hs  Lk_text
    lsl   x7, x4, x6                        // shift counts modulo 64
    orr   x8, x8, x7
    add   w6, w6, #8
    b     3b
5:  adr   x3, Lexts
6:  ldp   x4, x7, [x3], #16
    cbz   x4, Lk_text
    ubfx  x9, x7, #0, #56
    cmp   x4, x5
    ccmp  x9, x8, #0, eq
    b.ne  6b
    lsr   x0, x7, #56
    ret
Lk_md:
    mov   w0, #FT_MD
    ret
Lk_text:                                    // the first bytes: blanks and a BOM do not count
    add   x2, x1, x2
    ldr   w4, [x1]
    and   w4, w4, #0xffffff
    mov   w5, #0xbbef
    movk  w5, #0xbf, lsl #16
    cmp   w4, w5
    b.ne  7f
    add   x1, x1, #3
7:  cmp   x1, x2
    b.hs  9f
    ldrb  w4, [x1]
    cmp   w4, #32
    ccmp  w4, #10, #4, ne
    ccmp  w4, #9, #4, ne
    b.ne  8f
    add   x1, x1, #1
    b     7b
8:  cmp   w4, #'<'
    b.eq  Lk_markup
    add   x1, x1, #1
    cmp   w4, #'{'
    b.eq  Lk_brace
    cmp   w4, #'['
    b.ne  9f
    // "[" then a value or "]": "[2026-01-02] started" is a log and "[main]" is an ini file
10: cmp   x1, x2
    b.hs  9f
    ldrb  w4, [x1], #1
    cmp   w4, #32
    ccmp  w4, #10, #4, ne
    ccmp  w4, #9, #4, ne
    b.eq  10b
    cmp   w4, #'{'
    b.eq  Lk_json
    cmp   w4, #'['
    b.eq  Lk_json
    cmp   w4, #'"'
    b.eq  Lk_json
    b     9f
Lk_brace:                                   // "{" then a key or "}"
    cmp   x1, x2
    b.hs  9f
    ldrb  w4, [x1], #1
    cmp   w4, #32
    ccmp  w4, #10, #4, ne
    ccmp  w4, #9, #4, ne
    b.eq  Lk_brace
    cmp   w4, #'"'
    b.eq  Lk_json
9:  mov   w0, #FT_TEXT
    ret
Lk_json:
    mov   w0, #FT_JSON
    ret
Lk_markup:                                  // <?xml, <!doctype html, <html
    ldr   x4, [x1, #1]
    mov   w5, #0x783f                       // "?xml"
    movk  w5, #0x6c6d, lsl #16
    cmp   w4, w5
    b.eq  11f
    orr   x4, x4, #0x2020202020202020
    mov   w5, #0x7468                       // "html"
    movk  w5, #0x6c6d, lsl #16
    cmp   w4, w5
    b.eq  12f
    movz  x5, #0x6421                       // "!doctype"
    movk  x5, #0x636f, lsl #16
    movk  x5, #0x7974, lsl #32
    movk  x5, #0x6570, lsl #48
    cmp   x4, x5
    b.ne  9b
    ldr   w4, [x1, #10]
    orr   w4, w4, #0x20202020
    mov   w5, #0x7468
    movk  w5, #0x6c6d, lsl #16
    cmp   w4, w5
    b.eq  12f
11: mov   w0, #FT_XML
    ret
12: mov   w0, #FT_HTML
    ret

// rows of 16 bytes: extension padded with zeros to 15, kind
.macro EXT name, kind
9:  .ascii "\name"
    .space 15 - (. - 9b)
    .byte \kind
.endm
    .p2align 3
Lexts:
    EXT "md", FT_MD
    EXT "txt", FT_TEXT
    EXT "json", FT_JSON
    EXT "xml", FT_XML
    EXT "html", FT_HTML
    EXT "htm", FT_HTML
    EXT "csv", FT_CSV
    EXT "tsv", FT_CSV
    EXT "tab", FT_CSV
    EXT "markdown", FT_MD
    EXT "mdown", FT_MD
    EXT "mkd", FT_MD
    EXT "mkdn", FT_MD
    EXT "mdx", FT_MD
    EXT "qmd", FT_MD
    EXT "text", FT_TEXT
    EXT "log", FT_TEXT
    EXT "jsonl", FT_JSON
    EXT "ndjson", FT_JSON
    EXT "geojson", FT_JSON
    EXT "jsonc", FT_JSON
    EXT "webmanifest", FT_JSON
    EXT "ipynb", FT_JSON
    EXT "svg", FT_XML
    EXT "plist", FT_XML
    EXT "rss", FT_XML
    EXT "atom", FT_XML
    EXT "xsd", FT_XML
    EXT "xsl", FT_XML
    EXT "xslt", FT_XML
    EXT "kml", FT_XML
    EXT "gpx", FT_XML
    EXT "xhtml", FT_XML
    .quad 0, 0

// _f_scan(w0 kind, x1 text, x2 len, x3 cls, x4 toc, x5 scratch) -> x0 first error or -1
.p2align 4
_f_scan:
    mov   w6, w0
    mov   x0, x1
    mov   x1, x2
    mov   x2, x3
    mov   x3, x4
    mov   x4, x5
    cmp   w6, #FT_JSON
    b.ne  1f
    b     _j_scan
1:  cmp   w6, #FT_CSV
    b.ne  1f
    b     _c_scan
1:  mov   w5, #0
    cmp   w6, #FT_XML
    b.ne  1f
    b     _x_scan
1:  mov   w5, #1
    cmp   w6, #FT_HTML
    b.ne  1f
    b     _x_scan
1:  mov   x0, #-1
    ret

// _f_tidy(w0 kind, x1 text, x2 len, x3 out, x4 scratch) -> x0 -1 ok, -2 none, else error offset
.p2align 4
_f_tidy:
    mov   w6, w0
    mov   x0, x1
    mov   x1, x2
    mov   x2, x3
    mov   x3, x4
    cmp   w6, #FT_JSON
    b.ne  1f
    b     _j_tidy
1:  cmp   w6, #FT_XML
    b.ne  1f
    b     _x_tidy
1:  cmp   w6, #FT_CSV
    b.ne  1f
    b     _c_tidy
1:  mov   x0, #-2
    ret

// _t_marks(x0 cls, x1 len, x2 out): "from\tto\tClass\n" for each run
.p2align 4
_t_marks:
    stp   x29, x30, [sp, #-64]!
    mov   x29, sp
    stp   x19, x20, [sp, #16]
    stp   x21, x22, [sp, #32]
    stp   x23, x24, [sp, #48]
    mov   x19, x0
    mov   x20, x1
    mov   x21, x2
    mov   x22, #0                           // place
1:  cmp   x22, x20
    b.hs  9f
    ldrb  w23, [x19, x22]
    mov   x24, x22
2:  add   x24, x24, #1
    cmp   x24, x20
    b.hs  3f
    ldrb  w9, [x19, x24]
    cmp   w9, w23
    b.eq  2b
3:  cbz   w23, 4f
    mov   x0, x21
    mov   x1, x22
    bl    _out_dec
    mov   x0, x21
    adr   x1, Ltab
    mov   x2, #1
    bl    _out_put
    mov   x0, x21
    mov   x1, x24
    bl    _out_dec
    cmp   w23, #X_COUNT
    csel  w23, wzr, w23, hs
    LA    x9, Lxnames
    add   x1, x9, x23, lsl #4
    ldrb  w2, [x1, #15]
    mov   x0, x21
    bl    _out_put
4:  mov   x22, x24
    b     1b
9:  ldp   x19, x20, [sp, #16]
    ldp   x21, x22, [sp, #32]
    ldp   x23, x24, [sp, #48]
    ldp   x29, x30, [sp], #64
    ret
Ltab: .byte 9, 0, 0, 0
.subsections_via_symbols

.section __TEXT,__const
    .p2align 4
_t_kinds:                                   // 16 bytes each
.irp n, "markdown", "text", "json", "xml", "html", "csv"
9:  .ascii "\n"
    .space 16 - (. - 9b)
.endr
.macro XN name                              // tab, name, LF, zeros, length in the last byte
9:  .ascii "\t\name\n"
8:  .space 15 - (8b - 9b)
    .byte 8b - 9b
.endm
    .p2align 4
Lxnames:
    XN BAD
    XN Punct
    XN Key
    XN String
    XN Number
    XN Word
    XN Comment
    XN Escape
    XN Tag
    XN Attr
    XN Decl
    XN Raw
    XN Error
