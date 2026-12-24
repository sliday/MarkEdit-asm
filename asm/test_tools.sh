#!/bin/zsh
# Build the test driver and fuzz tools.s. Usage: ./test_tools.sh [CMDS] [SECONDS] [SEED]
set -euo pipefail
cd "${0:A:h}"; mkdir -p obj
# the driver hands back the nodes of the whole text, so fmt must ask for the whole text here; test_fmt_local.sh tests the region
sed 's/^    bl    fmt_region$/    mov x1, x20 %% mov x0, #0/' tools.s > obj/test_tools.s
for m in rt.s obj/test_tools.s; do clang -c -arch arm64 -mmacosx-version-min=26.0 -mcpu=apple-m4 -I . $m -o obj/test_${${m:t:r}#test_}.o; done
clang -O1 -Wl,-dead_strip -mmacosx-version-min=26.0 test_tools.c obj/test_rt.o obj/test_tools.o -o obj/test_tools
exec node test_tools.mjs "$@"
