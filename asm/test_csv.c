// Drives csv.s for test_csv.py. The 64 zero bytes after each text end at a page that cannot be read, the text itself
// cannot be written, and the class bytes end at such a page too.
//   clang -O1 test_csv.c obj/medit/{rt,csv}.o -o /tmp/tc
//   /tmp/tc             cases on stdin: u32 len, u32 cells of a row to ask for (0 = all), bytes. Answers on stdout
//   /tmp/tc bench FILE  GB/s of the four routines
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/mman.h>
#include <time.h>

typedef struct { uint8_t *base, *cur, *limit; } Arena;
typedef struct { uint64_t a, b; } Pair;
void ar_init(Arena *, uint64_t);
int64_t c_scan(const uint8_t *, uint64_t, uint8_t *, Arena *, Arena *);
int64_t c_tidy(const uint8_t *, uint64_t, Arena *, Arena *);
Pair c_index_(const uint8_t *, uint64_t, Arena *, uint32_t *sep);
Pair c_cell(const uint8_t *, uint64_t, uint64_t, uint64_t, uint32_t, Arena *);
__asm__(".text\n.globl _c_index_\n.p2align 2\n_c_index_:\n"
        "stp x29, x30, [sp, #-32]!\nmov x29, sp\nstr x3, [sp, #16]\nbl _c_index\n"
        "ldr x3, [sp, #16]\nstr w2, [x3]\nldp x29, x30, [sp], #32\nret\n");

enum { PAGE = 16384 };
static uint8_t *guard(size_t n, size_t *size) {     // n bytes that end at a closed page
    *size = ((n + PAGE - 1) & ~(size_t)(PAGE - 1)) + PAGE;
    uint8_t *m = mmap(0, *size, PROT_READ | PROT_WRITE, MAP_PRIVATE | MAP_ANON, -1, 0);
    if (m == MAP_FAILED) { perror("mmap"); exit(3); }
    mprotect(m + *size - PAGE, PAGE, PROT_NONE);
    return m + *size - PAGE - n;
}
static void release(uint8_t *p, size_t n, size_t size) { munmap(p + n + PAGE - size, size); }
static void put(const void *p, size_t n) { if (n && fwrite(p, 1, n, stdout) != n) exit(3); }
static void put64(int64_t v) { put(&v, 8); }
static double now(void) { return clock_gettime_nsec_np(CLOCK_UPTIME_RAW) * 1e-9; }

int main(int argc, char **argv) {
    Arena rows, out, toc = {0}, scratch = {0};
    ar_init(&rows, 1ull << 34);
    ar_init(&out, 1ull << 36);
    uint32_t sep;
    if (argc == 3 && !strcmp(argv[1], "bench")) {
        FILE *f = fopen(argv[2], "rb");
        if (!f) { perror(argv[2]); return 3; }
        fseek(f, 0, SEEK_END);
        size_t n = ftell(f), st, sc;
        rewind(f);
        uint8_t *t = guard(n + 64, &st), *cls = guard(n + 64, &sc);
        if (fread(t, 1, n, f) != n) return 3;
        double best[4] = {9, 9, 9, 9};
        Pair r = {0};
        uint64_t asked = 0;
        for (int i = 0; i < 15; i++) {
            rows.cur = rows.base;
            double a = now();
            r = c_index_(t, n, &rows, &sep);
            double b = now();
            memset(cls, 0, n + 64);
            double c = now();
            c_scan(t, n, cls, &toc, &scratch);
            double d = now();
            out.cur = out.base;
            c_tidy(t, n, &out, &scratch);
            double e = now();
            out.cur = out.base;
            uint32_t *row = (uint32_t *)rows.base;
            asked = 0;
            double g = now();
            for (uint64_t k = 0; k < r.a && k < 1000; k++)
                for (uint64_t j = 0; j < r.b && j < 20; j++, asked++) c_cell(t, n, row[k], j, sep, &out);
            double h = now();
            double v[4] = {b - a, d - c, e - d, h - g};
            for (int j = 0; j < 4; j++) if (v[j] < best[j]) best[j] = v[j];
        }
        printf("%llu rows, %llu columns: index %.2f GB/s, scan %.2f, tidy %.2f, cell %.0f ns\n", r.a, r.b,
               n / best[0] * 1e-9, n / best[1] * 1e-9, n / best[2] * 1e-9, best[3] / (asked ? asked : 1) * 1e9);
        return 0;
    }
    uint32_t head[2];
    uint8_t *limit = out.limit;
    while (fread(head, 4, 2, stdin) == 2) {
        size_t n = head[0], st, sc, lines = 0;
        uint8_t *t = guard(n + 64, &st), *cls = guard(n + 64, &sc);
        if (n && fread(t, 1, n, stdin) != n) return 3;
        for (size_t i = 0; i < n; i++) lines += t[i] == '\n';
        mprotect(t + n + 64 - (st - PAGE), st - PAGE, PROT_READ);
        rows.cur = rows.base;
        rows.limit = rows.base + 4 * (lines + 2);   // not one byte more than the worst case
        Pair r = c_index_(t, n, &rows, &sep);
        if (rows.cur - rows.base != 4 * (int64_t)(r.a + 1)) return 4;
        put64(r.a), put64(r.b), put64(sep);
        put(rows.base, 4 * (r.a + 1));
        uint32_t *row = (uint32_t *)rows.base;
        uint64_t step = head[1] ? r.a / head[1] + 1 : 1;
        for (uint64_t k = 0; k < r.a; k += step) {
            uint64_t cstep = head[1] ? r.b / head[1] + 1 : 1;
            for (uint64_t j = 0;; j += cstep) {
                out.cur = out.base;
                memset(out.base, 0xa5, 64);
                Pair c = c_cell(t, n, row[k], j, sep, &out);
                put64(c.b);
                if ((int64_t)c.b < 0) {
                    if (out.cur != out.base) return 5;
                    break;
                }
                int in = (uint8_t *)c.a >= t && (uint8_t *)c.a + c.b <= t + n;
                if (in ? out.cur != out.base : (uint8_t *)c.a != out.base || out.cur != out.base + c.b) return 6;
                put((void *)c.a, c.b);
            }
        }
        if (n && r.a && (int64_t)c_cell(t, n, row[0], r.b, sep, &out).b != -1) return 7;
        put64(c_scan(t, n, cls, &toc, &scratch));
        put(cls, n);
        for (int i = 0; i < 64; i++) if (cls[n + i]) return 8;
        out.cur = out.base;
        put64(c_tidy(t, n, &out, &scratch));
        put64(out.cur - out.base);
        put(out.base, out.cur - out.base);
        out.limit = limit;
        fflush(stdout);
        release(t, n + 64, st);
        release(cls, n + 64, sc);
    }
    return 0;
}
