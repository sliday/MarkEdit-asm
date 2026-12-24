// Local against full parse for fmt bold/italic/strike/code. t_fmt is the shipped routine; f_fmt is the same source with the
// region forced to the whole text. Both use the real parser. Usage: test_fmt_local SECONDS SEED
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>
typedef struct { char *base, *cur, *limit; } Arena;
typedef struct { void *p; size_t n; } Pair;
void ar_init(Arena *, size_t);
int t_fmt(const char *, size_t, int, size_t, size_t, Arena *, Arena *, Arena *), f_fmt(const char *, size_t, int, size_t, size_t, Arena *, Arena *, Arena *);
Pair md_parse(const char *, size_t, Arena *, Arena *);
static size_t seen;
Pair md_spy(const char *t, size_t n, Arena *a, Arena *s) { seen = n; return md_parse(t, n, a, s); }
static uint64_t st;
static uint32_t rnd(uint32_t n) { st ^= st << 13; st ^= st >> 7; st ^= st << 17; return (uint32_t)((st * 0x2545F4914F6CDD1Dull) >> 32) % n; }
static const char *lead[] = { "", "", "", "", "", "", "", "", " ", "  ", "   ", "    ", "     ", "\t", " \t", "- ", "* ", "+ ", "-\t", "-", "1. ", "2) ", "10. ", "> ", ">", "> - ", "- > ", "  - ", "   1. ", "- - ", "> > ", "123456789. ", "1234567890. " };
static const char *body[] = { "```", "```", "```js", "````", "~~~", "~~~~ x", "``` a`b", "~~~ a`b", "```  ", "``", "~~", "<!--", "-->", "<!-- **c** -->", "<!-->", "<!--->", "<!-- x --> **t**", "x --> *a*", "<!-", "<!DOCTYPE x>", "<?php", "?>", "<![CDATA[", "]]>",
  "<script>", "</script>", "<pre>", "</pre>", "<style", "<textarea>", "</textarea>", "<strong>", "<div>", "</div>", "<div", "<p>", "<b>x</b> **y**", "<br/>", "<x-y>", "<http://a.b> *l*", "< *a*", "</pre> **q**",
  "", "", "", "", "", "", "", "", "", " ", "\t", "---", "***", "* * *", "- - -", "===", "=", "-", "--", "| a | **b** |", "|---|---|", "|*c*|`d`|", "a | b", "--- | ---", "[a]: /u", "[a]: <u> \"t", "t\" *x*", "[**b**]:", "[a]:", "# *h* `c`", "## **b** ##", "#", "####### x",
  "**bold** a", "a *it* b", "a **b *c* d** e", "`code` ``c`", "~~s~~ ~x~", "**open", "close**", "*open", "close*", "`open", "close`", "~~open", "close~~", "\\*a*", "[l *i*](u \"t", ")", "&amp; *a*", "word", "*", "**", "***a** b*", "é **😀** *ü*", "  \\", "`<!--` *a*", "a ``` *b*", "a <!-- *b*" };
#define N(a) (sizeof a / sizeof *a)
static size_t make(char *o, int lines) {
  char *p = o;
  // a small vocabulary per document makes openers and closers meet
  const char *few[6]; int k = 2 + rnd(5), mix = rnd(3);
  for (int i = 0; i < 6; i++) few[i] = body[rnd(N(body))];
  const char *in[3]; int tight = rnd(3); for (int i = 0; i < 3; i++) in[i] = lead[rnd(18)];
  for (int i = 0; i < lines; i++) {
    if (!tight) p = stpcpy(p, in[rnd(3)]); else if (rnd(5)) p = stpcpy(p, lead[rnd(rnd(2) ? 14 : N(lead))]);
    if (!rnd(9)) p = stpcpy(p, lead[rnd(N(lead))]);
    if (rnd(4)) p = stpcpy(p, mix && rnd(3) ? few[rnd(k)] : body[rnd(N(body))]);
    if (!rnd(8)) { *p++ = ' '; p = stpcpy(p, body[rnd(N(body))]); }
    if (i + 1 < lines || rnd(2)) *p++ = '\n';
    if (!rnd(3)) *p++ = '\n';
  }
  return p - o;
}
int main(int argc, char **argv) {
  double seconds = argc > 1 ? atof(argv[1]) : 20; uint64_t seed = argc > 2 ? strtoull(argv[2], 0, 10) : 1;
  st = seed * 0x9E3779B97F4A7C15ull + 1;
  Arena o1, o2, na, sa; ar_init(&o1, 1ull << 30); ar_init(&o2, 1ull << 30); ar_init(&na, 1ull << 30); ar_init(&sa, 1ull << 30);
  char *raw = malloc(1 << 22); clock_t t0 = clock(); uint64_t cases = 0, docs = 0, local = 0, unmark = 0, unmarklocal = 0, wild = 0; double bytes = 0, all = 0;
  while ((clock() - t0) / (double)CLOCKS_PER_SEC < seconds) {
    int big = !rnd(400); size_t n = make(raw, big ? 3000 + rnd(9000) : 1 + rnd(rnd(3) ? 16 : 60));
    if (!rnd(3000)) { int d = 2300 + rnd(500); memcpy(raw + n, "\n\n", 2); n += 2; memset(raw + n, '*', d); n += d; raw[n++] = 'a'; memset(raw + n, '*', d); n += d; } // the 2500-level rule
    char *s = malloc(n + 64); memcpy(s, raw, n); memset(s + n, 0, 64); docs++;
    for (int t = big ? 40 : 60; t--;) {
      size_t a = rnd(n + 1), b = rnd(3) ? a : a + rnd(9); if (b > n) b = n;
      while (a && (s[a] & 0xc0) == 0x80) a--; while (b < n && (s[b] & 0xc0) == 0x80) b++; if (b < a) b = a;
      if (rnd(3)) { size_t c = a; while (c < n && !strchr("*`~", s[c])) c++; while (c < n && strchr("*`~", s[c])) c++; if (c < n && (s[c] & 0xc0) != 0x80) { b = c + (b - a); a = c; if (b > n) b = n; while (b < n && (s[b] & 0xc0) == 0x80) b++; } }
      int k = rnd(4);
      o1.cur = o1.base; o2.cur = o2.base; na.cur = na.base; char *keep = sa.cur;
      if (!big) memset(sa.base, "`*<\n"[t & 3], n + 512); // old bytes in the scratch arena must not count
      int r1 = t_fmt(s, n, k, a, b, &o1, &na, &sa); size_t part = seen; if (sa.cur != keep) wild++;
      int r2 = f_fmt(s, n, k, a, b, &o2, &na, &sa); cases++;
      int un = (size_t)(o2.cur - o2.base) < n + 1 + 4; local += part < n; unmark += un; unmarklocal += un && part < n; bytes += part; all += n;
      if (r1 != r2 || o1.cur - o1.base != o2.cur - o2.base || memcmp(o1.base, o2.base, o1.cur - o1.base) || wild) {
        printf("FAIL kind %d sel %zu %zu len %zu region %zu, case %llu\n", k, a, b, n, part, cases);
        FILE *f = fopen("obj/fmt_local_fail.md", "wb"); fwrite(s, 1, n, f); fclose(f); if (n < 600) printf("%s\n--- local %.30s\n--- full %.30s\n", s, o1.base, o2.base); return 1; }
    }
    free(s);
  }
  printf("ok %llu cases, %llu documents; local region in %.0f%%, bytes parsed %.0f%%; marks removed in %llu, %llu of them local\n", cases, docs, 100. * local / cases, 100 * bytes / all, unmark, unmarklocal);
}
