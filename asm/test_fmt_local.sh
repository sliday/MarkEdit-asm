#!/bin/zsh
# fmt bold/italic/strike/code: region parse against whole-text parse. Usage: ./test_fmt_local.sh [SECONDS] [SEED]   TOOLS=file tests another tools.s
set -euo pipefail
cd "${0:A:h}"; mkdir -p obj
as=(clang -c -arch arm64 -mmacosx-version-min=26.0 -mcpu=apple-m4 -I .)
sed 's/bl    _md_parse/bl    _md_spy/' "${TOOLS:-tools.s}" > obj/local_t.s
sed 's/^    bl    fmt_region$/    mov x1, x20 %% mov x0, #0/; s/_t_/_f_/g' obj/local_t.s > obj/local_f.s
for m in rt.s block.s inline.s obj/local_t.s obj/local_f.s; do $as $m -o obj/fl_${m:t:r}.o; done
clang -O2 -Wl,-dead_strip -mmacosx-version-min=26.0 test_fmt_local.c obj/fl_*.o -o obj/test_fmt_local
exec perl -e 'alarm 90; exec {$ARGV[0]} @ARGV' obj/test_fmt_local "$@"
