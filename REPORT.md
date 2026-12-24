# MarkEdit core: asm, Blood and the original

**Winner by the score fixed at the start: asm, 91 to 87.4.** The lead is small. Both rewrites give the same output as MarkEdit's own code in all tests.

Scope: MarkEdit's core only (Markdown parser, outline, line endings, find, fuzzy match, format toggles, command line, a small native editor window). The rewrites do not replace the full app: no preview, extensions, workspaces, tabs, settings or iCloud.

Builds tested: asm `90886a7d`, Blood `0f3158dc` (Blood 0.0.21). Machine: M4 Max, macOS 26.7.4. Date: 2026-12-24.

## Score

| Part (weight) | Blood | Asm | Basis |
|---|---|---|---|
| Fixtures (gate) | pass | pass | 12,493 of 12,493 each |
| Correctness, unseen random documents (30) | 30 | 30 | 20,000 of 20,000 each, same new seed |
| Robustness (15) | 15 | 15 | 524 pass, 0 fail each |
| Speed (20) | 19.4 | 20 | asm 3.3% faster overall |
| App (15) | 12 | 13 | lead's judgement, see below |
| Size, memory, start (10) | 6 | 9 | lead's judgement on measured numbers |
| Maintainability (10) | 5 | 4 | one independent critic for each side |
| **Total** | **87.4** | **91** | |

App, size and maintainability hold judgement. With equal app scores asm still leads by 2.6. If you care about size and memory less than the weights say, the result is a tie.

## Three-way comparison

| | Original | Blood | Asm |
|---|---|---|---|
| All tokens, 1 MB | 91.4 ms | 1.16 ms (79x) | 0.97 ms (94x) |
| All tokens, 10 MB | 892 ms | 13.1 ms (68x) | 11.0 ms (81x) |
| Outline, 1 MB | 87.5 ms | 0.52 ms (169x) | 0.56 ms (156x) |
| Size on disk | 9.3 MB, full app | 1.80 MB | 0.14 MB |
| Process start, empty file | not measured | 5.2 ms | 4.1 ms |
| Peak memory, tokens, 10 MB file | not measured | 65 MB | 41 MB |
| Source lines, no tests | not comparable | 7,488 | 12,953 |

The original's times are its JavaScript parser in node on a full parse. In the app it parses in steps while you type, so you do not wait 90 ms for each key. The size compares a full app with a core.

## Speed, Blood against asm

Ratio = Blood time / asm time, 15 rounds in turns. Under 1: Blood is faster. Treat a gap under about 10% in one row as a tie.

| Command | 100 KB | 1 MB | 10 MB |
|---|---|---|---|
| tokens | 1.38 | 1.19 | 1.18 |
| toc | 1.04 | 0.93 | 0.90 |
| eol detect | 1.03 | 1.15 | 1.20 |
| eol lf | 1.56 | 1.72 | 1.73 |
| eol crlf | 1.43 | 1.55 | 1.12 |
| find | 1.09 | 1.07 | 0.82 |
| fuzzy | 1.06 | 0.86 | 0.88 |
| fmt bold | 0.96 | 0.96 | 1.00 |
| fmt h2 | 0.98 | 1.01 | 1.00 |
| fmt bullet | 0.98 | 1.01 | 1.00 |

Overall 1.033. The race toggles bold only at the file start. Other places, 1 MB file, not in the score:

| Bold toggle at | Blood | Asm |
|---|---|---|
| start | 24 µs | 25 µs |
| middle | 24 µs | 52 µs |
| end | 260 µs | 80 µs |

An early table showed asm about 40 times slower here. Asm parsed the full file then; it now parses only near the cursor.

## App

| | Blood | Asm |
|---|---|---|
| Load, edit, undo, save, shortcuts, outline, find, light and dark | works | works |
| Bold and italic inside tables | **not drawn** | drawn |
| Edit menu | **grey**, keys work | works |
| Snapshot of the window, 1 MB file | 0.06 s | 0.40 s |
| Memory for that, as resident size, small file | 57 MB | 112 MB |
| Memory for that, as footprint, small file | 477 MB | 40 MB |
| Finder tags and permissions on save | kept | kept |
| Changes by another program | refuses to overwrite | asks first |
| Hard links on save | broken | broken |
| Creation date on save | not checked | kept |
| Mixed line endings | become one kind, user told | become one kind, user told |

The two memory counts disagree about which app is smaller. The footprint also counts memory that the resident size leaves out, probably graphics memory for Blood.

The critics found faults that lose data in both apps. The builders fixed them and the critics' cases pass on the final builds:
- Asm: half an emoji code cut the file at that point; a byte order mark was lost.
- Blood: Finder tags were lost; another program's changes could be overwritten.

## Not tested, and known limits

- Copy and paste by hand, input methods for Chinese or Japanese, and the Open and Save panels.
- The original app's start time and memory.
- 6 hostile inputs got only a crash and hang check: MarkEdit's parser gave no answer.
- No autosave in either app. Out of memory can lose unsaved text.
- Asm: a 200 MB file of only headings took 96 s to open. No highlighting over 256 MiB.
- Blood: the language is at version 0.0.21. The script that made its Unicode tables is not in the project.
- Asm: a change of build flags made four format toggles crash for some minutes during the work. The tests found it.

## Run it

From `rewrites/`:

    asm/bin/medit app FILE.md
    blood/bin/medit app FILE.md
    python3 eval/run.py asm/bin/medit --name asm
    python3 eval/bench.py blood/bin/medit asm/bin/medit

More: `asm/README.md`, `blood/README.md`, `SPEC.md` (contract and weights), `eval/results.md` (all race numbers).
