# MarkEdit-asm

The core of [MarkEdit](https://github.com/MarkEdit-app/MarkEdit), written by hand in ARM64 assembly: Markdown parser, outline, find, fuzzy match, format toggles, line endings, and a small native editor window. The program is about 140 KB.

This is an experiment, not the official app and not a full replacement. It has no preview, extensions, workspaces, tabs, settings or autosave.

Needs Apple Silicon, macOS 26 or later, and the Xcode command line tools.

## Install

    ./asm/package.sh /Applications

This builds `MarkEdit-asm.app` on your Mac and signs it locally. An older copy goes to the Trash.

## Use

Open the app, or right-click a Markdown file and choose Open With. From the shell:

    ./asm/build.sh
    asm/bin/medit app FILE.md
    asm/bin/medit toc FILE.md
    asm/bin/medit tokens FILE.md

## Results

Output is the same as MarkEdit's own code in 12,493 fixed cases and 20,000 random documents. A full parse of a 1 MB file takes 0.97 ms, against 91 ms for the original JavaScript parser in node. `REPORT.md` has the full comparison with a second rewrite in Blood; that code is not in this repo. The report measured the build before the app bundle was added.

## Test

    (cd oracle && npm install && swiftc -O fuzzy.swift -o fuzzy)
    asm/test_cli.sh
    asm/test_app.sh
    python3 eval/run.py asm/bin/medit --name asm

## Files

- `asm/`: the program. Start with `asm/README.md` and `asm/ABI.md`.
- `SPEC.md`: what each command must do.
- `oracle/`, `fixtures/`, `eval/`: the tests, with MarkEdit's own code as the reference.
- `NOTICE.md`: licences of third-party parts.
