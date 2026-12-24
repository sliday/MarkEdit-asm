// Test driver for _md_inline (not shipped). Reads a case file written by test_inline.mjs:
//   per case: u32 len, base, marks, nodes; marks x 16 bytes; nodes x 16 bytes (end relative to the first); text
// Each text ends 64 bytes before a guard page. Slack is zero (mode 0) or, as for a table cell, other text (mode 1).
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <stdint.h>
#include <sys/mman.h>
#include <mach/mach_time.h>
typedef struct { uint32_t from, to, kind, end; } Node;
typedef struct { uint8_t *base, *cur, *limit; } Arena;
extern void _ar_init(Arena *, uint64_t) __asm("_ar_init");
extern int checked(const uint8_t *, uint64_t, uint64_t, Arena *, Arena *, const Node *, uint64_t) __asm("_checked_inline");
extern void md_inline(const uint8_t *, uint64_t, uint64_t, Arena *, Arena *, const Node *, uint64_t);
static uint8_t *slurp(const char *p, size_t *n) {
  FILE *f = fopen(p, "rb"); if (!f) { perror(p); exit(3); }
  fseek(f, 0, SEEK_END); *n = ftell(f); rewind(f); uint8_t *b = malloc(*n + 128); if (fread(b, 1, *n, f) != *n) exit(3); memset(b + *n, 0, 128); fclose(f); return b;
}
int main(int c, char **v) {
  size_t n; uint8_t *f = slurp(v[1], &n); Arena nodes, scratch; _ar_init(&nodes, 1ull << 34); _ar_init(&scratch, 1ull << 34);
  if (c > 3 && !strcmp(v[2], "bench")) { // FILE bench REPS: whole file as one leaf
    int reps = atoi(v[3]); double best = 1e30; mach_timebase_info_data_t tb; mach_timebase_info(&tb);
    for (int i = 0; i < reps; i++) { nodes.cur = nodes.base; uint64_t t = mach_absolute_time(); md_inline(f, n, 0, &nodes, &scratch, 0, 0);
      double d = (double)(mach_absolute_time() - t) * tb.numer / tb.denom; if (d < best) best = d; }
    printf("%zu bytes %zu nodes %.0f ns %.2f GB/s\n", n, (size_t)(nodes.cur - nodes.base) / 16, best, n / best); return 0;
  }
  if (c > 3 && !strcmp(v[2], "each")) { // CASES each REPS: every case text as its own leaf
    int reps = atoi(v[3]); double best = 1e30; size_t bytes = 0, leaves = 0, out = 0; mach_timebase_info_data_t tb; mach_timebase_info(&tb);
    for (int i = 0; i < reps; i++) { nodes.cur = nodes.base; bytes = leaves = 0; uint64_t t = mach_absolute_time();
      for (uint8_t *p = f; p < f + n;) { uint32_t *h = (uint32_t *)p; p += 16 + 16ull * (h[2] + h[3]); md_inline(p, h[0], 0, &nodes, &scratch, 0, 0); p += h[0]; bytes += h[0]; leaves++; }
      double d = (double)(mach_absolute_time() - t) * tb.numer / tb.denom; if (d < best) best = d; out = (nodes.cur - nodes.base) / 16; }
    printf("%zu leaves %zu bytes %zu nodes %.0f ns: %.2f GB/s, %.1f ns/leaf\n", leaves, bytes, out, best, bytes / best, best / leaves); return 0;
  }
  size_t cap = 1 << 26; uint8_t *area = mmap(0, cap + 16384, PROT_READ | PROT_WRITE, MAP_PRIVATE | MAP_ANON, -1, 0); mprotect(area + cap, 16384, PROT_NONE);
  uint8_t *p = f; long cases = 0, bad = 0; int show = c > 2 ? atoi(v[2]) : 5;
  uint8_t *start = f; uint32_t best = ~0u; int pass = 0; uint8_t *worst = 0;
again: // pass 0 counts and finds the shortest bad case, pass 1 prints it
  p = pass ? worst : start; while (p < f + n) {
    uint8_t *here = p;
    uint32_t h[4]; memcpy(h, p, 16); p += 16; Node *mk = malloc(h[2] * 16 + 16), *want = malloc(h[3] * 16 + 16);
    memcpy(mk, p, h[2] * 16); p += h[2] * 16; memcpy(want, p, h[3] * 16); p += h[3] * 16;
    for (int mode = 0; mode < 2; mode++) {
      uint8_t *t = area + cap - 64 - h[0]; memcpy(t, p, h[0]);
      if (mode) for (int i = 0; i < 64; i++) t[h[0] + i] = "|*_`>)]\nw ~:@^"[(cases + i) % 14]; else memset(t + h[0], 0, 64);
      nodes.cur = nodes.base + 48; memset(nodes.base, 0xee, 48); scratch.cur = scratch.base + (cases % 5) * 8; uint8_t *keep = scratch.cur;
      int abi = checked(t, h[0], h[1], &nodes, &scratch, mk, h[2]);
      size_t got = (nodes.cur - nodes.base) / 16 - 3; Node *g = (Node *)nodes.base + 3; int ok = got == h[3] && !abi && scratch.cur == keep;
      for (size_t i = 0; ok && i < got; i++) ok = g[i].from == want[i].from && g[i].to == want[i].to && g[i].kind == want[i].kind && g[i].end == want[i].end + 3;
      if (memcmp(t, p, h[0])) ok = 0;
      if (!ok && !pass) { bad++; if (h[0] < best) best = h[0], worst = here; }
      if (!ok && pass) {
        printf("case %ld mode %d len %u base %u marks %u abi %d: got %zu want %u\n text: ", cases, mode, h[0], h[1], h[2], abi, got, h[3]);
        for (uint32_t i = 0; i < h[0] && i < 400; i++) p[i] == '\n' ? printf("\\n") : p[i] ? putchar(p[i]) : printf("\\0"); puts("");
        for (size_t i = 0; i < got || i < h[3]; i++) { Node a = {0}, b = {0}; if (i < got) a = g[i], a.end -= 3; if (i < h[3]) b = want[i];
          if (i < 60) printf(" %s got %u-%u k%u e%u   want %u-%u k%u e%u\n", memcmp(&a, &b, 16) ? "*" : " ", a.from, a.to, a.kind, a.end, b.from, b.to, b.kind, b.end); }
      }
    }
    p += h[0]; free(mk); free(want); if (pass) return 1; cases++;
  }
  printf("%ld cases, %ld bad\n", cases, bad); if (bad && show) { pass = 1; goto again; } return bad != 0;
}
