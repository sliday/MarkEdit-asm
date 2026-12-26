# MarkEdit-asm

The core of [MarkEdit](https://github.com/MarkEdit-app/MarkEdit), written by hand in ARM64 assembly: Markdown parser, outline, find, fuzzy match, format toggles, line endings, and a small native window. It also opens plain text, JSON, XML, HTML and CSV. The program is about 410 KB.

This is an experiment, not the official app and not a full replacement. It has no Markdown preview, extensions, workspaces, tabs, settings or autosave.

Needs Apple Silicon, macOS 26 or later, and the Xcode command line tools.

## Install

    ./asm/package.sh /Applications

This builds `MarkEdit-asm.app` on your Mac and signs it locally. An older copy goes to the Trash.

## File types

| Type | Source, with colours | Reader view |
|---|---|---|
| Markdown | styled text, outline | |
| Plain text | plain | |
| JSON, JSON lines | outline of keys | structure, or tidy text |
| XML, SVG, plist | outline of elements | structure, or tidy text |
| HTML | outline of headings | page with no scripts and no network, or structure |
| CSV, TSV | | table |

You can edit the source of each type. Cmd+Shift+V, or the button in the status line, switches to the reader view. It is read only and never changes the file. HTML and CSV files open in it. In a table, Cmd+C copies the selected rows with tabs between the cells; after Cmd+A the titles come along. Files must be UTF-8.

### Structure

JSON, XML and HTML can show as a tree. Each object, list or element is a row that you can open and close. A closed row shows how many parts it has and how it goes on.

- Click the triangle, or double-click the row. With Option, everything inside opens or closes too.
- Up and Down move. Right opens and goes in, Left closes and goes out, Space or Return switches.
- Cmd+Option+Right opens all, Cmd+Option+Left closes all.
- Cmd+F and the outline open the rows that hold the place you look for.
- Cmd+C copies the part as it stands in the file.
- The status line shows the path of the selected row, as `.a[1].name` for JSON or `/rss/channel/item[2]` for XML and HTML. Cmd+Shift+C copies it. Cmd+Option+Shift+C copies the bare value: a string without quotes and escapes, the text of an element.
- The tree opens at the caret of the source. If you select another row and go back, the caret stands there.
- Cmd+Option+V (View > Structure) switches between the tree and the tidy text or page. The app remembers the choice for each type. At first JSON and XML show the tree, HTML shows the page.

## Small comforts

- Return continues a list, to-do or quote; on an empty item it goes one level out, or ends the list. Tab and Shift+Tab move an item in and out, with the items below it. With words selected, Tab moves their line and does not replace them. Backspace right behind a list marker takes the marker away; at the start of a quote it takes one `>`, and in front of the words of a heading the `#` marks. Option+Backspace does the same there. Cmd+Left, Control+A and Cmd+Backspace in an item or quote stop at its first word; from there they go on to the start of the line. With Shift, Cmd+Left and Control+A select up to that word. Shift+Return or Control+Return starts a new line inside the same item. Cmd+Return, or Cmd+click on its box, marks a to-do as done. On a list item with no box, Cmd+Return gives it one.
- In a code block, and in JSON, XML and HTML, Return keeps the margin of the line. Option+Space right behind `#` or `-` gives a plain space, so the heading works.
- Bold, Italic, Strikethrough and Inline Code work on the word that has the caret inside. The same key again, or Backspace, with nothing typed between the marks takes them away. Blanks at the ends of a selection, and the marker of a whole selected item or heading, stay outside the marks. With words selected: `*`, `_`, `~`, a backtick, a bracket or a quote mark goes round them, and a pasted web or mail address, also one that starts with `www.`, makes a link; blanks at the ends stay outside. Cmd+K adds a link by hand, Cmd+Shift+I an image. Inside a link, Cmd+K selects its address.
- Lines pasted into a quote get its `>` marks. A list pasted into an empty item takes the place of its marker.
- Cmd+click opens a link: web and mail addresses in their app, `#name` at that heading, a text file here. Any other file is only shown in Finder.
- Cmd+Plus, Cmd+Minus and Cmd+0 set the text size of the source, and so does a pinch on the trackpad. In the reader view of HTML the same keys zoom the page.
- If another program changes the file and you have no edits, the text reloads when you come back to the window. The caret stays in place.
- Cmd+Option+F opens Replace under the find bar. Return replaces a match and goes to the next one. All is one undo step, and the text stays where it is on screen.
- Cmd+L, or a click on the line number in the status line, goes to a line: `12`, `12:5` with a column, `+5` and `-5` from the caret, or a pasted `name.md:120:5` from grep. Cmd+Option+Up and Down go to a heading. Cmd+[ goes back to the place before a jump or a search, and once more to the other place. With no jump yet it goes to your last edit. Words typed in Find are looked for from the place on screen. A round arrow in the count says that the search went over the end of the text. Cmd+Return closes the find bar and leaves the match selected. Cmd+Shift+K deletes a line and keeps the column of the caret, Cmd+Shift+D makes a second one, Cmd+Shift+L selects it and, pressed again, the next one too, Cmd+Control+Up and Down move it, Control+J joins it with the next, or all selected lines, and takes the markers of the joined items away. Cmd+J scrolls back to the caret.
- Cmd+Option+E puts the selected lines in a code block. Format > Horizontal Line adds `---`.
- A file opens again at the place where you left it. Open Recent > Clear Menu forgets the places too.
- Spell checking leaves code, addresses and marks alone. The status line says if the file is read-only. Open and Save As start in the folder of the document.
- The window, the outline and the spelling choice come back as you left them. When the window or the outline changes its width, the line on top stays on top. Window > Keep on Top.
- File menu: Reopen Last File (Cmd+Shift+T), Open Recent, Revert to Saved, Reveal in Finder, Copy File Path. Save As suggests the first heading as the name, and a new document has it as its window title. Open Recent adds the folder if two files have the same name, and leaves out files that are gone. Opening the file that is open already keeps your edits.
- Hold the pointer over the status line for the word count and the reading time, or for the lines and words of the selection. The line itself says how many characters and lines are selected.

`QOL.md` is the ranked list of what is done and what may come next.

## Use

Open the app, or right-click a file and choose Open With. From the shell:

    ./asm/build.sh
    asm/bin/medit app FILE.md
    asm/bin/medit toc FILE.md
    asm/bin/medit tokens FILE.md
    asm/bin/medit tidy FILE.json
    asm/bin/medit outline FILE.xml
    asm/bin/medit tree FILE.xml

## Results

Output is the same as MarkEdit's own code in 12,493 fixed cases and 20,000 random documents. A full parse of a 1 MB file takes 0.97 ms, against 91 ms for the original JavaScript parser in node. `REPORT.md` has the full comparison with a second rewrite in Blood; that code is not in this repo. The report measured the build before the app bundle was added.

## Test

    (cd oracle && npm install && swiftc -O fuzzy.swift -o fuzzy)
    asm/test_cli.sh
    asm/test_app.sh
    python3 eval/run.py asm/bin/medit --name asm
    python3 eval/formats_gate.py asm/bin/medit
    python3 eval/formats.py asm/bin/medit

## Files

- `asm/`: the program. Start with `asm/README.md`, `asm/ABI.md` and `asm/FORMATS.md`.
- `SPEC.md`: what each command must do.
- `oracle/`, `fixtures/`, `eval/`: the tests, with MarkEdit's own code as the reference.
- `QOL.md`: ranked list of small improvements.
- `NOTICE.md`: licences of third-party parts.
