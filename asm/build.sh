#!/bin/zsh
# Build asm/bin/medit from the modules that exist; a missing module gets a stub that exits 2.
# Usage: ./build.sh [OUT]      (default bin/medit). Objects stay in obj/NAME, one folder for each output name,
# so two builders that use different OUT names can build at the same time.
set -euo pipefail
here=${0:A:h}
out=${1:-$here/bin/medit}
obj=$here/obj/${out:t}
mkdir -p "${out:h}" "$obj"
target=(-arch arm64 -mmacosx-version-min=26.0)
as=(clang -c $target -mcpu=apple-m4 -I "$here")
typeset -A syms
syms=(rt "" main "" tools "_t_tokens _t_toc _t_eol _t_find _t_fuzzy _t_fmt" block "_md_parse _md_blocks" inline "_md_inline _md_inline_cell" app "_app_main _app_snapshot" app_selftest "_app_selftest" kind "_t_kind _f_scan _f_tidy _t_marks" json "_j_scan _j_tidy" markup "_x_scan _x_tidy" csv "_c_scan _c_tidy _c_index _c_cell" nodes "_n_index _n_list _n_level _n_open _n_rows _n_at" view "view_has view_show view_hide view_find view_error view_next view_shoot view_jump view_zoom view_zoomed" tree "tree tree_find tree_jump tree_valid tree_start m_tree m_treeopen m_treeclose" view_selftest "_view_selftest" qol "q_setup" lines "indent")
objs=()
libs=()
stubs=$obj/stubs.s
print '.text' > "$stubs"
for m in main rt tools block inline kind json markup csv nodes app qol lines links replace app_selftest view tree view_selftest; do
  if [[ -f "$here/$m.s" ]]; then
    $as "$here/$m.s" -o "$obj/$m.o"
    objs+=("$obj/$m.o")
    if [[ $m == view ]]; then libs+=(-Wl,-delay_framework,WebKit); fi   # starts with the first page
    if [[ $m == app ]]; then
      # delay: the frameworks start only when the app starts, so the text commands launch fast
      libs+=(-lobjc -framework CoreFoundation -framework CoreGraphics)   # constant strings need the first at once; ld refuses to delay the second
      for f in AppKit Foundation CoreText ImageIO QuartzCore UniformTypeIdentifiers; do
        libs+=(-Wl,-delay_framework,$f)
      done
    fi
  else
    print "medit build: $m.s is missing, stub used" >&2
    for s in ${=syms[$m]}; do
      print -r -- ".globl $s
.weak_definition $s
.p2align 2
$s:
    adr x0, 1f
    b _die
1:  .asciz \"module $m is not built\"" >> "$stubs"
    done
  fi
done
$as "$stubs" -o "$obj/stubs.o"
new=$out.new
# no -dead_strip: short branches between routines have no relocation, so no routine may be dropped
clang $target "${objs[@]}" "$obj/stubs.o" -o "$new" -Wl,-x "${libs[@]}"
strip -x "$new"
mv -f "$new" "$out"          # never rewrite a signed file in place
