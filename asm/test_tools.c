// Test driver for tools.s (never shipped). stdin: records, stdout: [u32 status, u32 len, bytes].
// Record: u32 cmd, kind, from, to, argLen, textLen, nodeCount; then arg, text, nodes (16 bytes each).
// cmd 0 tokens 1 toc 2 eol 3 find 4 fuzzy 5 fmt. The text ends 64 (fuzzy 66) zero bytes before a dead page and,
// on every second record, starts right after one. _md_parse hands back the nodes of the record.
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <stdint.h>
#include <unistd.h>
#include <sys/mman.h>
typedef uint32_t u32;
typedef struct { char *base, *cur, *limit; } Arena;
void ar_init(Arena *, size_t);
void t_tokens(void *, size_t, Arena *);
void t_toc(const char *, size_t, void *, size_t, Arena *);
void t_eol(const char *, size_t, int, Arena *);
void t_find(const char *, size_t, const char *, size_t, Arena *);
void t_fuzzy(const char *, size_t, const char *, size_t, Arena *, Arena *);
int t_fmt(const char *, size_t, int, size_t, size_t, Arena *, Arena *, Arena *);
size_t canary(void *fn, void *args);   // calls fn(args[0..7]) and checks x19-x28, d8-d15
static char *nodes; static size_t count;
typedef struct { void *p; size_t n; } Pair;
Pair md_parse(const char *t, size_t n, Arena *a, Arena *s) { (void)t; (void)n; (void)a; (void)s; return (Pair){nodes, count}; }
__attribute__((naked)) size_t canary(void *fn, void *args) {
  __asm__("stp x29,x30,[sp,#-176]!\nmov x29,sp\nstp x19,x20,[sp,#16]\nstp x21,x22,[sp,#32]\nstp x23,x24,[sp,#48]\nstp x25,x26,[sp,#64]\n"
    "stp x27,x28,[sp,#80]\nstp d8,d9,[sp,#96]\nstp d10,d11,[sp,#112]\nstp d12,d13,[sp,#128]\nstp d14,d15,[sp,#144]\n"
    "mov x16,x0\nmov x17,x1\nmov x19,#1901\nmov x20,#1902\nmov x21,#1903\nmov x22,#1904\nmov x23,#1905\nmov x24,#1906\nmov x25,#1907\nmov x26,#1908\nmov x27,#1909\nmov x28,#1910\n"
    "fmov d8,x19\nfmov d9,x20\nfmov d10,x21\nfmov d11,x22\nfmov d12,x23\nfmov d13,x24\nfmov d14,x25\nfmov d15,x26\n"
    "ldp x0,x1,[x17]\nldp x2,x3,[x17,#16]\nldp x4,x5,[x17,#32]\nldp x6,x7,[x17,#48]\nblr x16\n"
    "add x1,x19,x20\nadd x1,x1,x21\nadd x1,x1,x22\nadd x1,x1,x23\nadd x1,x1,x24\nadd x1,x1,x25\nadd x1,x1,x26\nadd x1,x1,x27\nadd x1,x1,x28\n"
    "fmov x2,d8\nadd x1,x1,x2\nfmov x2,d9\nadd x1,x1,x2\nfmov x2,d10\nadd x1,x1,x2\nfmov x2,d11\nadd x1,x1,x2\nfmov x2,d12\nadd x1,x1,x2\nfmov x2,d13\nadd x1,x1,x2\nfmov x2,d14\nadd x1,x1,x2\nfmov x2,d15\nadd x1,x1,x2\n"
    "mov x2,#34291\ncmp x1,x2\nb.eq 1f\nbrk #77\n1:\n"
    "ldp x19,x20,[sp,#16]\nldp x21,x22,[sp,#32]\nldp x23,x24,[sp,#48]\nldp x25,x26,[sp,#64]\nldp x27,x28,[sp,#80]\nldp d8,d9,[sp,#96]\nldp d10,d11,[sp,#112]\nldp d12,d13,[sp,#128]\nldp d14,d15,[sp,#144]\nldp x29,x30,[sp],#176\nret\n");
}
#define CALL(f, ...) (int)canary((void *)f, (size_t[8]){__VA_ARGS__})
int main(void) {
  Arena out, scr, nod; ar_init(&out, 1ull << 33); ar_init(&scr, 1ull << 33); ar_init(&nod, 1 << 20);
  size_t P = 16384, big = 64 << 20;
  char *zone = mmap(0, big + 2 * P, 3, MAP_PRIVATE | MAP_ANON, -1, 0);
  mprotect(zone, P, 0); mprotect(zone + P + big, P, 0);
  u32 h[7]; static char argb[1 << 20]; nodes = malloc(big);
  for (long k = 0; fread(h, 4, 7, stdin) == 7; k++) {
    size_t n = h[5], slack = h[0] == 4 ? 66 : 64;
    if (h[4] && fread(argb, 1, h[4], stdin) != h[4]) return 1;
    char *text = k & 1 ? zone + P : zone + P + big - slack - n;
    memset(zone + P + big - slack - n - 64, 0xaa, 64);
    if (n && fread(text, 1, n, stdin) != n) return 1;
    memset(text + n, 0, slack);
    count = h[6]; if (count && fread(nodes, 16, count, stdin) != count) return 1;
    memset(out.base, 0xee, 256); memset(scr.base, 0xee, 4096);
    out.cur = out.base; scr.cur = scr.base; nod.cur = nod.base; char *lim = out.limit;
    size_t T = (size_t)text, O = (size_t)&out, S = (size_t)&scr; int st = 0;
    switch (h[0]) {
      case 0: CALL(t_tokens, (size_t)nodes, count, O); break;
      case 1: CALL(t_toc, T, n, (size_t)nodes, count, O); break;
      case 2: CALL(t_eol, T, n, h[1], O); break;
      case 3: CALL(t_find, T, n, (size_t)argb, h[4], O); break;
      case 4: CALL(t_fuzzy, T, n, (size_t)argb, h[4], O, S); break;
      case 5: st = CALL(t_fmt, T, n, h[1], h[2], h[3], O, (size_t)&nod, S); break;
    }
    if (out.limit != lim) return 3;
    u32 r[2] = {st, out.cur - out.base};
    fwrite(r, 4, 2, stdout); fwrite(out.base, 1, r[1], stdout); fflush(stdout);
  }
}
