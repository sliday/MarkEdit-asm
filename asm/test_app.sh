#!/bin/zsh
# Build and run the window's own checks. Usage: test_app.sh [OUT_DIR]   (default: a fresh temp folder)
# STUBS=file.c links stand-ins for the engine while a module is missing.
set -euo pipefail
here=${0:A:h}
out=${1:-$(mktemp -d)}
mkdir -p "$out/obj" "$out/files"
srcs=(app app_selftest test_app_main rt)
[[ -n "${STUBS:-}" && -z "${ENGINE:-}" ]] || srcs+=(block inline tools)
objs=()
for s in $srcs; do
  clang -c -arch arm64 -mcpu=apple-m4 -I "$here" "$here/$s.s" -o "$out/obj/$s.o"
  objs+=("$out/obj/$s.o")
done
if [[ -n "${STUBS:-}" ]]; then clang -O2 -c "$STUBS" -o "$out/obj/stubs.o"; objs+=("$out/obj/stubs.o"); fi
clang -arch arm64 "${objs[@]}" -o "$out/test_app.new" -lobjc -framework AppKit -framework Foundation -framework CoreFoundation
mv -f "$out/test_app.new" "$out/test_app"
print "built $out/test_app"
[[ -n "${BUILD_ONLY:-}" ]] || perl -e 'alarm 60; exec @ARGV' "$out/test_app" selftest "$out/files"
