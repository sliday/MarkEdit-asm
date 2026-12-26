#!/bin/zsh
# Build and run the window's own checks. Usage: test_app.sh [OUT_DIR]   (default: a fresh temp folder)
# A missing module gets a stub that ends the process, as in build.sh; json, markup, csv and view get one that answers 0,
# and the checks of the file kinds are skipped then. STUBS="FILE ..." links stand-ins (C, Objective-C or .o)
# before the stubs. BUILD_ONLY=1 stops after the link.
set -euo pipefail
here=${0:A:h}
out=${1:-$(mktemp -d)}
mkdir -p "$out/obj" "$out/files"
typeset -A syms
syms=(tools "_t_tokens _t_toc _t_eol _t_find _t_fuzzy _t_fmt" block "_md_parse _md_blocks" inline "_md_inline _md_inline_cell" kind "_t_kind _t_kinds _f_scan _f_tidy _t_marks" json "_j_scan _j_tidy" markup "_x_scan _x_tidy" csv "_c_scan _c_tidy _c_index _c_cell" view "view_has view_show view_hide view_find view_error view_next view_shoot view_jump view_zoom view_zoomed" view_selftest "_view_selftest")
objs=()
stubs=$out/obj/stubs.s
print '.text' > "$stubs"
for s in app qol lines links replace app_selftest test_app_main rt block inline tools kind json markup csv nodes view tree view_selftest; do
  if [[ -f "$here/$s.s" ]]; then
    clang -c -arch arm64 -mcpu=apple-m4 -I "$here" "$here/$s.s" -o "$out/obj/$s.o"
    objs+=("$out/obj/$s.o")
  else
    print "test_app: $s.s is missing, stub used" >&2
    body=$'    adr x0, 1f\n    b _die\n1:  .asciz "module '$s$' is not built"'
    if [[ $s == (json|markup|csv|view) ]]; then
      body=$'    mov x0, #0\n    ret'
      [[ -n "${STUBS:-}" ]] || export MEDIT_NO_KINDS=1
    fi
    for f in ${=syms[$s]}; do
      print -r -- ".globl $f
.weak_definition $f
.p2align 2
$f:
$body" >> "$stubs"
    done
  fi
done
for f in ${=STUBS:-}; do
  if [[ $f == *.o ]]; then objs+=("$f"); else
    clang -O2 -fobjc-arc -c "$f" -o "$out/obj/${f:t:r}_c.o" -x none; objs+=("$out/obj/${f:t:r}_c.o")
  fi
done
print '.subsections_via_symbols' >> "$stubs"      # each stub alone, so that a stand-in can replace it
clang -c -arch arm64 "$stubs" -o "$out/obj/stubs.o"
objs+=("$out/obj/stubs.o")
libs=()
for f in AppKit Foundation CoreFoundation CoreGraphics CoreText ImageIO QuartzCore UniformTypeIdentifiers; do libs+=(-framework $f); done
[[ ! -f "$here/view.s" ]] || libs+=(-framework WebKit)
clang -arch arm64 "${objs[@]}" -o "$out/test_app.new" -lobjc "${libs[@]}"
mv -f "$out/test_app.new" "$out/test_app"
print "built $out/test_app"
[[ -n "${BUILD_ONLY:-}" ]] || perl -e 'alarm 60; exec @ARGV' "$out/test_app" selftest "$out/files"
