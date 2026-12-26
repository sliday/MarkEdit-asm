// main.s: command line, file input, output, bench. Owner: main.
// Exit 0 ok; 2 with one line on stderr and empty stdout for bad arguments, unreadable file, invalid UTF-8.
// Plan: parse all arguments into the job block, load and check the file, run the job (output in J_OUTA), write.
//   x28 = g (job block) in every routine here
.include "defs.inc"
.include "nodes.inc"
.section __TEXT,__text,regular,pure_instructions
.globl _main

// job block
.set J_CMD,    0        // command number
.set J_ARG,    8        // first extra argument (needle, query), pointer and length
.set J_ALEN,   16
.set J_KIND,   24       // fmt kind or eol mode
.set J_FROM,   32
.set J_TO,     40
.set J_RAW,    48       // file bytes, zero bytes after them
.set J_RLEN,   56
.set J_N,      64       // bench runs, 0 = print the output
.set J_PATH,   72
.set J_RAWA,   80       // arenas
.set J_TXTA,   104
.set J_NODEA,  128
.set J_SCRA,   152
.set J_OUTA,   176
.set J_TIMEA,  200
.set J_TREEA,  224
.set J_SIZE,   248

.set C_TOKENS, 0
.set C_TOC,    1
.set C_EOL,    2
.set C_FIND,   3
.set C_FUZZY,  4
.set C_FMT,    5
.set C_KIND,   6        // from here on: any file kind, see FORMATS.md
.set C_MARKS,  7
.set C_OUTLN,  8
.set C_TIDY,   9
.set C_TREE,   10

.macro DIE msg
    LA    x0, \msg
    bl    _die
    brk   #1
.endm

.p2align 4
_main:
    stp   x29, x30, [sp, #-48]!
    mov   x29, sp
    stp   x19, x20, [sp, #16]
    stp   x21, x28, [sp, #32]
    LA    x28, g
    mov   x19, x0                           // argc
    mov   x20, x1                           // argv
    mov   w0, #13                           // SIGPIPE: a closed pipe shows as EPIPE from write
    mov   x1, #1                            // SIG_IGN
    bl    _signal
    cmp   w19, #2
    b.lt  Lbare
    ldr   x0, [x20, #8]
    LA    x1, Ls_top
    bl    lookup
    cbz   w0, Lapp
    cmp   w0, #1
    b.eq  Lsnap
    cmp   w0, #3
    b.eq  Lself
    cmp   w0, #4
    b.eq  Lvself
    cmp   w0, #2
    b.ne  1f
    cmp   w19, #4                           // medit bench CMD N ...
    b.lt  Lusage
    ldr   x0, [x20, #24]
    bl    parse_u64
    cbnz  w1, Lbadnum
    cbz   x0, Lbadnum
    str   x0, [x28, #J_N]
    ldr   x0, [x20, #16]                    // argv[3] = CMD, then drop two arguments
    str   x0, [x20, #24]
    add   x20, x20, #16
    sub   w19, w19, #2
1:  mov   w0, w19
    mov   x1, x20
    bl    parse_job
    ldr   x0, [x28, #J_PATH]
    bl    load
    ldr   x0, [x28, #J_N]
    cbnz  x0, Lbench
    bl    run
    cbnz  w0, Lbadsel
    add   x2, x28, #J_OUTA
    ldp   x0, x1, [x2]
    sub   x1, x1, x0
    bl    write_all
    mov   w0, #0
    bl    __exit
Lbench:
    bl    bench
    mov   w0, #0
    bl    __exit
Lapp:
    cmp   w19, #3
    b.gt  Lusage
    mov   x0, #0
    b.ne  1f
    ldr   x0, [x20, #16]
1:  bl    _app_main
    b     Lreturn
Lsnap:
    cmp   w19, #4
    b.ne  Lusage
    ldp   x0, x1, [x20, #16]
    bl    _app_snapshot
    b     Lreturn
Lself:                                      // hidden: medit app-selftest DIR
    cmp   w19, #3
    b.ne  Lusage
    ldr   x0, [x20, #16]
    bl    _app_selftest
    b     Lreturn
Lvself:                                     // hidden: medit view-selftest DIR
    cmp   w19, #3
    b.ne  Lusage
    ldr   x0, [x20, #16]
    bl    _view_selftest
Lreturn:
    ldp   x19, x20, [sp, #16]
    ldp   x21, x28, [sp, #32]
    ldp   x29, x30, [sp], #48
    ret
Lbare:                                      // no arguments: a double-click on the app bundle opens the window
    cbz   w19, Lusage
    ldr   x0, [x20]
    LA    x1, Lbundle
    bl    _strstr
    cbz   x0, Lusage
    mov   x0, #0
    bl    _app_main
    b     Lreturn
Lusage:
    DIE   Lm0
Lbadnum:
    DIE   Lm1
Lbadsel:
    DIE   Lm2
    .p2align 2

// parse_u64(x0 cstr) -> x0 value, w1 0 ok / 1 bad. Digits only, at most 18.
parse_u64:
    mov   x2, x0
    mov   x0, #0
    mov   w3, #0
    mov   w5, #10
1:  ldrb  w4, [x2], #1
    cbz   w4, 2f
    sub   w4, w4, #'0'
    cmp   w4, #9
    b.hi  3f
    madd  x0, x0, x5, x4
    add   w3, w3, #1
    cmp   w3, #18
    b.ls  1b
3:  mov   w1, #1
    ret
2:  cmp   w3, #0
    cset  w1, eq
    ret

// lookup(x0 cstr, x1 list of NUL-ended names, empty name = end) -> w0 index or -1
lookup:
    mov   w5, #0
1:  mov   x2, x0
    ldrb  w3, [x1]
    cbz   w3, 5f
2:  ldrb  w3, [x1], #1
    ldrb  w4, [x2], #1
    cmp   w3, w4
    b.ne  3f
    cbnz  w3, 2b
    mov   w0, w5
    ret
3:  cbz   w3, 4f                            // skip the rest of this name
    ldrb  w3, [x1], #1
    b     3b
4:  add   w5, w5, #1
    b     1b
5:  mov   w0, #-1
    ret

// parse_job(w0 argc, x1 argv): argv[1] = CMD, then its arguments, then FILE
.p2align 4
parse_job:
    stp   x29, x30, [sp, #-32]!
    mov   x29, sp
    stp   x19, x20, [sp, #16]
    mov   w19, w0
    mov   x20, x1
    ldr   x0, [x20, #8]
    LA    x1, Lcmds
    bl    lookup
    tbnz  w0, #31, Lusage
    str   x0, [x28, #J_CMD]
    LA    x1, Largc
    ldrb  w1, [x1, w0, uxtw]
    cmp   w1, w19
    b.ne  Lusage
    sub   w1, w1, #1
    ldr   x1, [x20, w1, uxtw #3]
    str   x1, [x28, #J_PATH]
    cmp   w0, #C_EOL
    b.lo  9f
    b.eq  Lpj_eol
    cmp   w0, #C_FMT
    b.eq  Lpj_fmt
    cmp   w0, #C_KIND
    b.hs  9f
    ldr   x0, [x20, #16]                    // needle or query: must be UTF-8 too
    str   x0, [x28, #J_ARG]
    bl    _strlen
    str   x0, [x28, #J_ALEN]
    mov   x1, x0
    ldr   x0, [x28, #J_ARG]
    bl    _utf8_ok
    cbz   w0, Lbadarg
    b     9f
Lpj_eol:
    ldr   x0, [x20, #16]
    LA    x1, Leols
    bl    lookup
    tbnz  w0, #31, Lusage
    str   x0, [x28, #J_KIND]
    b     9f
Lpj_fmt:
    ldr   x0, [x20, #16]
    LA    x1, Lfmts
    bl    lookup
    tbnz  w0, #31, Lusage
    str   x0, [x28, #J_KIND]
    ldr   x0, [x20, #24]
    bl    parse_u64
    cbnz  w1, Lbadnum
    str   x0, [x28, #J_FROM]
    ldr   x0, [x20, #32]
    bl    parse_u64
    cbnz  w1, Lbadnum
    str   x0, [x28, #J_TO]
9:  ldp   x19, x20, [sp, #16]
    ldp   x29, x30, [sp], #32
    ret
Lbadarg:
    DIE   Lm3
    .p2align 2

// load(x0 path): file into the raw arena, UTF-8 check, then the other arenas, sized from the length
// (1 GB of address space costs about 2 us to reserve; memory is used only when touched)
.p2align 4
load:
    stp   x29, x30, [sp, #-48]!
    mov   x29, sp
    stp   x19, x20, [sp, #16]
    stp   x21, x22, [sp, #32]
    sub   sp, sp, #160                      // struct stat
    mov   w1, #0x1000000                    // O_RDONLY | O_CLOEXEC
    bl    _open
    mov   w19, w0
    tbnz  w0, #31, Lnofile
    mov   x1, sp
    bl    _fstat
    cbnz  w0, Lnofile
    ldrh  w0, [sp, #4]                      // st_mode
    ldr   x20, [sp, #96]                    // st_size
    and   w0, w0, #0xf000
    cmp   w0, #0x8000
    mov   x1, #0x40000000                   // no size to trust (pipe, device): stop after 1 GiB, /dev/zero never ends
    csel  x20, x20, x1, eq
    lsr   x1, x20, #32                      // offsets are 32 bits; the exact check comes after the read
    cmp   x1, #1
    b.hi  Ltoobig
    add   x0, x28, #J_RAWA
    add   x1, x20, #0x100, lsl #12          // + 1 MB: slack, and room if the file grows
    bl    _ar_init
    ldr   x21, [x28, #J_RAWA + A_BASE]
    ldr   x22, [x28, #J_RAWA + A_LIMIT]
    sub   x22, x22, #4096                   // zero bytes stay after the text
1:  subs  x2, x22, x21
    b.eq  Ltoobig
    mov   x3, #0x40000000                   // read takes at most 2 GB per call
    cmp   x2, x3
    csel  x2, x2, x3, lo
    mov   w0, w19
    mov   x1, x21
    bl    _read
    cbz   x0, 2f
    tbnz  x0, #63, 3f
    add   x21, x21, x0
    b     1b
3:  bl    ___error
    ldr   w0, [x0]
    cmp   w0, #4                            // EINTR
    b.eq  1b
    b     Lnofile
2:  mov   w0, w19
    bl    _close
    ldr   x0, [x28, #J_RAWA + A_BASE]
    sub   x20, x21, x0                      // length
    lsr   x1, x20, #32
    cbnz  x1, Ltoobig
    stp   x0, x20, [x28, #J_RAW]
    mov   x1, x20
    bl    _utf8_ok
    cbz   w0, Lnotutf
    add   x0, x28, #J_TXTA
    add   x1, x20, #0x100, lsl #12
    bl    _ar_init
    add   x21, x20, x20, lsl #1             // 3 n
    mov   x22, #0x1000000                   // 16 MB
    add   x0, x28, #J_NODEA                 // 48 n + 16 MB: ">>>>" makes 2 nodes of 16 bytes per text byte
    add   x1, x22, x21, lsl #4
    bl    _ar_init
    add   x0, x28, #J_SCRA                  // 96 n + 64 MB
    lsl   x1, x22, #2
    add   x1, x1, x21, lsl #5
    bl    _ar_init
    add   x0, x28, #J_OUTA                  // 192 n + 16 MB
    add   x1, x22, x21, lsl #6
    bl    _ar_init
    mov   sp, x29
    ldp   x19, x20, [sp, #16]
    ldp   x21, x22, [sp, #32]
    ldp   x29, x30, [sp], #48
    ret
Lnofile:
    DIE   Lm4
Ltoobig:
    DIE   Lm5
Lnotutf:
    DIE   Lm6

// run() -> w0 0 ok / 2 bad selection. One full job: everything the bench clock covers.
.p2align 4
run:
    stp   x29, x30, [sp, #-32]!
    mov   x29, sp
    stp   x19, x20, [sp, #16]
    str   x21, [sp, #-16]!
    ldr   x0, [x28, #J_TXTA]
    str   x0, [x28, #J_TXTA + A_CUR]
    ldr   x0, [x28, #J_NODEA]
    str   x0, [x28, #J_NODEA + A_CUR]
    ldr   x0, [x28, #J_SCRA]
    str   x0, [x28, #J_SCRA + A_CUR]
    ldr   x0, [x28, #J_OUTA]
    str   x0, [x28, #J_OUTA + A_CUR]
    ldp   x19, x20, [x28, #J_RAW]           // text, length
    ldr   x21, [x28, #J_CMD]
    cmp   w21, #C_EOL
    b.eq  Lr_eol
    mov   x0, x19
    mov   x1, x20
    bl    _has_cr                           // no CR: the file bytes are the normalised text
    cbz   w0, 1f
    add   x0, x28, #J_TXTA
    add   x1, x20, #TEXT_SLACK
    bl    _ar_alloc
    mov   x2, x0
    mov   x0, x19
    mov   x1, x20
    mov   x19, x2
    bl    _normalize
    mov   x20, x0
1:  mov   x0, x19
    mov   x1, x20
    cmp   w21, #C_FIND
    b.eq  Lr_find
    cmp   w21, #C_FUZZY
    b.eq  Lr_fuzzy
    cmp   w21, #C_FMT
    b.eq  Lr_fmt
    cmp   w21, #C_KIND
    b.hs  Lr_any
    add   x2, x28, #J_NODEA                 // tokens, toc
    add   x3, x28, #J_SCRA
    cbnz  w21, Lr_toc
    bl    _md_parse
    add   x2, x28, #J_OUTA
    bl    _t_tokens
    b     Lr_ok
Lr_toc:                                     // the outline needs no inline nodes
    bl    _md_blocks
    mov   x2, x0
    mov   x3, x1
    mov   x0, x19
    mov   x1, x20
    add   x4, x28, #J_OUTA
    bl    _t_toc
    b     Lr_ok
Lr_any:                                     // x19 text, x20 length, w21 command
    ldr   x0, [x28, #J_PATH]
    mov   x1, x19
    mov   x2, x20
    bl    _t_kind
    str   w0, [x28, #J_KIND]
    cmp   w21, #C_KIND
    b.eq  Lr_kind
    cmp   w21, #C_TIDY
    b.eq  Lr_tidy
    cmp   w21, #C_TREE
    b.ne  2f
    sub   w9, w0, #FT_JSON                  // json, xml, html
    cmp   w9, #2
    b.hi  Lr_notree
2:  cbnz  w0, 1f
    cmp   w21, #C_OUTLN
    b.ne  Lr_ok
    mov   x0, x19
    mov   x1, x20
    add   x2, x28, #J_NODEA
    add   x3, x28, #J_SCRA
    b     Lr_toc
1:  add   x0, x28, #J_NODEA                 // class bytes
    add   x1, x20, #TEXT_SLACK
    bl    _ar_alloc
    str   x0, [x28, #J_FROM]
    mov   w1, #0
    add   x2, x20, #TEXT_SLACK
    bl    _memset
    ldr   w0, [x28, #J_KIND]
    mov   x1, x19
    mov   x2, x20
    ldr   x3, [x28, #J_FROM]
    add   x4, x28, #J_OUTA
    add   x5, x28, #J_SCRA
    bl    _f_scan
    cmp   w21, #C_OUTLN
    b.eq  Lr_ok
    ldr   x9, [x28, #J_OUTA]                // drop the outline
    str   x9, [x28, #J_OUTA + A_CUR]
    cmp   w21, #C_TREE
    b.eq  Lr_tree
    ldr   x0, [x28, #J_FROM]
    mov   x1, x20
    add   x2, x28, #J_OUTA
    bl    _t_marks
    b     Lr_ok
Lr_tree:                                    // x0 = first error of the scan
    ldr   w3, [x28, #J_KIND]
    cmp   w3, #FT_HTML                      // HTML has no errors
    ccmn  x0, #1, #4, ne
    b.eq  1f
    DIE   Lm8
1:  ldr   x0, [x28, #J_SCRA]
    str   x0, [x28, #J_SCRA + A_CUR]
    mov   x0, x19
    mov   x1, x20
    ldr   x2, [x28, #J_FROM]
    add   x4, x28, #J_TREEA        // nodes: an arena of their own, the class bytes stand in J_NODEA
    add   x5, x28, #J_SCRA
    ldr   x9, [x4]
    cbnz  x9, 2f
    mov   x0, x4
    mov   x1, #NODES_MOST << D_SHIFT
    bl    _ar_init
    b     1b
2:  ldr   w3, [x28, #J_KIND]
    bl    _n_index
    cmn   x0, #1
    b.ne  3f
    DIE   Lm10
3:  mov   x1, x0
    ldr   x0, [x28, #J_TREEA]
    ldr   x9, [x28, #J_N]                   // the bench clock stops after the index
    cbnz  x9, Lr_ok
    add   x2, x28, #J_OUTA
    bl    _n_list
    b     Lr_ok
Lr_notree:
    DIE   Lm11
Lr_kind:
    LA    x1, _t_kinds
    add   x19, x1, w0, uxtw #4
    mov   x0, x19
    bl    _strlen
    mov   x2, x0
    mov   x1, x19
    add   x0, x28, #J_OUTA
    bl    _out_put
    add   x0, x28, #J_OUTA
    adr   x1, Lnl
    mov   x2, #1
    bl    _out_put
    b     Lr_ok
Lr_tidy:
    mov   x1, x19
    mov   x2, x20
    add   x3, x28, #J_OUTA
    add   x4, x28, #J_SCRA
    bl    _f_tidy
    cmn   x0, #1
    b.eq  Lr_ok
    cmn   x0, #2
    b.eq  2f
    DIE   Lm8
2:  DIE   Lm9
Lr_eol:
    mov   x0, x19
    mov   x1, x20
    ldr   x2, [x28, #J_KIND]
    add   x3, x28, #J_OUTA
    bl    _t_eol
    b     Lr_ok
Lr_find:
    ldp   x2, x3, [x28, #J_ARG]
    add   x4, x28, #J_OUTA
    bl    _t_find
    b     Lr_ok
Lr_fuzzy:
    ldp   x2, x3, [x28, #J_ARG]
    add   x4, x28, #J_OUTA
    add   x5, x28, #J_SCRA
    bl    _t_fuzzy
Lr_ok:
    mov   w0, #0
Lr_end:
    ldr   x21, [sp], #16
    ldp   x19, x20, [sp, #16]
    ldp   x29, x30, [sp], #32
    ret
Lr_fmt:
    ldr   x2, [x28, #J_KIND]
    ldp   x3, x4, [x28, #J_FROM]
    add   x5, x28, #J_OUTA
    add   x6, x28, #J_NODEA
    add   x7, x28, #J_SCRA
    bl    _t_fmt
    b     Lr_end

// bench(): J_N runs, then the median time in ns (mean of the middle two for an even count)
.p2align 4
bench:
    stp   x29, x30, [sp, #-48]!
    mov   x29, sp
    stp   x19, x20, [sp, #16]
    stp   x21, x22, [sp, #32]
    ldr   x20, [x28, #J_N]
    lsr   x0, x20, #32
    cbnz  x0, Lbadnum
    add   x0, x28, #J_TIMEA
    lsl   x1, x20, #3
    bl    _ar_init
    ldr   x19, [x28, #J_TIMEA]
    mov   x21, #0
1:  mov   w0, #8                            // CLOCK_UPTIME_RAW
    bl    _clock_gettime_nsec_np
    mov   x22, x0
    bl    run
    cbnz  w0, Lbadsel
    mov   w0, #8
    bl    _clock_gettime_nsec_np
    sub   x0, x0, x22
    str   x0, [x19, x21, lsl #3]
    add   x21, x21, #1
    cmp   x21, x20
    b.ne  1b
    lsr   x1, x20, #1                       // Shell sort, gaps n/2, n/4 .. 1
2:  cbz   x1, 6f
    mov   x2, x1                            // i
3:  cmp   x2, x20
    b.hs  5f
    ldr   x3, [x19, x2, lsl #3]
    mov   x4, x2                            // j
4:  subs  x5, x4, x1
    b.lo  7f
    ldr   x6, [x19, x5, lsl #3]
    cmp   x6, x3
    b.ls  7f
    str   x6, [x19, x4, lsl #3]
    mov   x4, x5
    b     4b
7:  str   x3, [x19, x4, lsl #3]
    add   x2, x2, #1
    b     3b
5:  lsr   x1, x1, #1
    b     2b
6:  lsr   x1, x20, #1                       // upper middle; lower middle = (n - 1) / 2
    sub   x2, x20, #1
    lsr   x2, x2, #1
    ldr   x1, [x19, x1, lsl #3]
    ldr   x2, [x19, x2, lsl #3]
    add   x1, x1, x2
    lsr   x1, x1, #1
    add   x0, x28, #J_OUTA
    ldr   x2, [x0]
    str   x2, [x0, #A_CUR]
    bl    _out_dec
    add   x0, x28, #J_OUTA
    adr   x1, Lnl
    mov   x2, #1
    bl    _out_put
    add   x2, x28, #J_OUTA
    ldp   x0, x1, [x2]
    sub   x1, x1, x0
    bl    write_all
    ldp   x19, x20, [sp, #16]
    ldp   x21, x22, [sp, #32]
    ldp   x29, x30, [sp], #48
    ret
Lnl: .byte 10, 0, 0, 0

// write_all(x0 ptr, x1 len) to stdout. A closed pipe ends the program with 0; any other error is fatal.
.p2align 4
write_all:
    stp   x29, x30, [sp, #-32]!
    mov   x29, sp
    stp   x19, x20, [sp, #16]
    mov   x19, x0
    mov   x20, x1
1:  cbz   x20, 2f
    mov   w0, #1
    mov   x1, x19
    mov   x2, #0x40000000                   // write takes at most 2 GB per call
    cmp   x20, x2
    csel  x2, x20, x2, lo
    bl    _write
    tbnz  x0, #63, 3f
    add   x19, x19, x0
    sub   x20, x20, x0
    b     1b
2:  ldp   x19, x20, [sp, #16]
    ldp   x29, x30, [sp], #32
    ret
3:  bl    ___error
    ldr   w0, [x0]
    cmp   w0, #4                            // EINTR
    b.eq  1b
    cmp   w0, #35                           // EAGAIN: stdout is non-blocking, wait 1 ms
    b.eq  4f
    cmp   w0, #32                           // EPIPE
    b.ne  5f
    mov   w0, #0
    bl    __exit
4:  mov   w0, #1000
    bl    _usleep
    b     1b
5:  DIE   Lm7

.zerofill __DATA,__bss,g,J_SIZE,4
.subsections_via_symbols

.section __TEXT,__const
// lists end with an empty string
Ls_top: .asciz "app", "app-snapshot", "bench", "app-selftest", "view-selftest", ""
Lcmds:  .asciz "tokens", "toc", "eol", "find", "fuzzy", "fmt", "kind", "marks", "outline", "tidy", "tree", ""
Largc:  .byte 3, 3, 4, 4, 4, 6, 3, 3, 3, 3, 3           // argc with FILE
Leols:  .asciz "detect", "lf", "crlf", "cr", ""
Lfmts:  .asciz "bold", "italic", "strike", "code", "h1", "h2", "h3", "h4", "h5", "h6", "quote", "bullet", "number", "todo", ""

.cstring                                        // out of the code: a text word can look like an instruction
Lm0: .asciz "usage: medit tokens|toc|eol MODE|find NEEDLE|fuzzy QUERY|fmt KIND FROM TO|kind|marks|outline|tidy|tree|bench CMD N [ARGS]|app|app-snapshot FILE [OUT.png]"
Lm1: .asciz "bad number"
Lbundle: .asciz ".app/Contents/MacOS/"
Lm2: .asciz "bad selection: need FROM <= TO <= length, both on character boundaries"
Lm3: .asciz "argument is not valid UTF-8"
Lm4: .asciz "cannot read the file"
Lm5: .asciz "file is too large"
Lm6: .asciz "file is not valid UTF-8"
Lm7: .asciz "cannot write the output"
Lm8: .asciz "the text is not well formed"
Lm9: .asciz "no tidy text for this kind of file"
Lm10: .asciz "the tree has too many parts"
Lm11: .asciz "no tree for this kind of file"
