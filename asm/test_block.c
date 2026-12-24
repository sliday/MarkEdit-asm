// Test driver for _md_parse (not shipped). stdin or argv[1]: records {u32 len, bytes}. stdout: per record u32 count, then nodes.
// -DSTUB: an inline parser that only copies the marks. Text ends 64 zero bytes before a guard page.
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/mman.h>
#include <time.h>
typedef struct { uint32_t from, to, kind, end; } Node;
typedef struct { char *base, *cur, *limit; } Arena;
typedef struct { Node *n; uint64_t count; } Res;
extern Res md_parse(const char *, uint64_t, Arena *, Arena *);
extern Res md_blocks(const char *, uint64_t, Arena *, Arena *);
extern void ar_init(Arena *, uint64_t);
#ifdef STUB
void md_inline(const char *c, uint64_t len, uint64_t base, Arena *na, Arena *sa, const Node *m, uint64_t mc) {
  for (uint64_t i = 0; i < mc; i++) { Node *n = (Node *)na->cur; *n = m[i]; na->cur += 16; n->end = (uint32_t)((na->cur - na->base) / 16); }
}
void md_inline_cell(const char *c, uint64_t len, uint64_t base, Arena *na, Arena *sa, const Node *m, uint64_t mc) { md_inline(c, len, base, na, sa, m, mc); }
#endif
static char *guarded(size_t n) {
  size_t p = (n + 64 + 16383) & ~16383ul;
  char *m = mmap(0, p + 32768, 3, 0x1002, -1, 0);
  mprotect(m, 16384, 0); mprotect(m + 16384 + p, 16384, 0);
  return m + 16384 + p - n - 64;
}
int main(int argc, char **argv) {
  FILE *f = argc > 1 ? fopen(argv[1], "rb") : stdin;
  int bench = argc > 2 ? atoi(argv[2]) : 0;
  Arena na, sa; ar_init(&na, 1ul << 36); ar_init(&sa, 1ul << 34);
  // TINY=node bytes,scratch bytes: the arenas end at a guard page; the only good result is exit 2 or a full parse
  if (getenv("TINY")) { long a, b; sscanf(getenv("TINY"), "%ld,%ld", &a, &b); na.base = na.cur = guarded(a) + 64; na.limit = na.base + a; sa.base = sa.cur = guarded(b) + 64; sa.limit = sa.base + b; }
  uint32_t len, idx = 0;
  while (fread(&len, 4, 1, f) == 1) {
    char *t = guarded(len); fread(t, 1, len, f); mprotect((char *)((uintptr_t)t & ~16383ul), (len + 64 + 32767) & ~16383ul, 3);
    size_t p = (len + 64 + 16383) & ~16383ul; mprotect(t + len + 64, 16384, 0);
    na.cur = na.base; char *sc = sa.cur;
    if (bench) {
      double best = 1e18;
      for (int i = 0; i < bench; i++) { na.cur = na.base; struct timespec a, b; clock_gettime(CLOCK_MONOTONIC, &a); md_parse(t, len, &na, &sa); clock_gettime(CLOCK_MONOTONIC, &b);
        double d = (b.tv_sec - a.tv_sec) * 1e9 + b.tv_nsec - a.tv_nsec; if (d < best) best = d; }
      fprintf(stderr, "%u bytes %.0f ns %.3f ns/byte\n", len, best, best / len); 
    } else {
      fprintf(stderr, "\r%u", idx);
      Res r = (getenv("BLOCKS") ? md_blocks : md_parse)(t, len, &na, &sa);
      if (sa.cur != sc) { fprintf(stderr, "scratch not restored\n"); return 3; }
      uint32_t c = (uint32_t)r.count; fwrite(&c, 4, 1, stdout); fwrite(r.n, 16, c, stdout);
    }
    idx++;
    munmap((char *)(((uintptr_t)t & ~16383ul) - 16384), p + 32768);
  }
  return 0;
}
