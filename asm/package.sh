#!/bin/zsh
# Build MarkEdit-asm.app. Usage: ./package.sh [FOLDER]   (default: bin; use /Applications to install)
# An older MarkEdit-asm.app in that folder moves to the Trash.
set -euo pipefail
here=${0:A:h}
dir=${1:-$here/bin}
app=$dir/MarkEdit-asm.app
work=$(mktemp -d)/MarkEdit-asm.app
mkdir -p "$work/Contents/MacOS" "$work/Contents/Resources"
"$here/build.sh" "$work/Contents/MacOS/medit"
cp "$here/Info.plist" "$work/Contents/"
cp "$here/AppIcon.icns" "$work/Contents/Resources/"
plutil -lint -s "$work/Contents/Info.plist"
codesign --force --sign - "$work"      # local signature, no Apple notarisation
codesign --verify --strict "$work"
[[ ! -e "$app" ]] || mv "$app" ~/.Trash/"MarkEdit-asm $(date +%Y%m%d-%H%M%S).app"
ditto "$work" "$app"
print "$app"
