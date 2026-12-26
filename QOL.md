# Quality-of-life list

One master list of small improvements, ranked by RICE. The first idea of MarkEdit is the test for each: like TextEdit, but for Markdown; small, fast, native, no invented syntax. An idea that adds a mode, a setting or work for each key press must earn it.

- **R** reach: of 10 sessions, how many meet it. **I** impact: 0.25, 0.5, 1, 2, 3. **C** confidence: 0.5, 0.8, 1. **E** effort in half days.
- The numbers are estimates by the author, not measured from users.
- State: `open`, `done`, or `no` with the reason.
- After an edit run `python3 eval/qol.py`: it computes the scores and sorts the table.

<!-- list -->
| Rank | Id | Idea | R | I | C | E | RICE | State |
|---|---|---|---|---|---|---|---|---|
| 1 | 6 | Window comes back at its last size and place | 10 | 1 | 1 | 0.3 | 33.3 | done |
| 2 | 317 | JSON: numbers are shown as in the file, never rounded | 3 | 1 | 1 | 0.1 | 30.0 | done (was there already) |
| 3 | 9 | Cmd+F takes the selected words as the search text | 8 | 1 | 1 | 0.4 | 20.0 | done |
| 4 | 12 | Reveal in Finder | 4 | 1 | 1 | 0.2 | 20.0 | done |
| 5 | 23 | Outline menu item shows a check mark | 8 | 0.25 | 1 | 0.1 | 20.0 | done |
| 6 | 5 | New document with Cmd+N | 7 | 2 | 1 | 0.8 | 17.5 | done |
| 7 | 8 | Escape in the text closes the find bar | 7 | 0.5 | 1 | 0.2 | 17.5 | done |
| 8 | 14 | Menus say MarkEdit-asm, with a standard About window | 10 | 0.5 | 1 | 0.3 | 16.7 | done |
| 9 | 19 | Save As suggests the first heading as file name | 6 | 1 | 1 | 0.4 | 15.0 | done |
| 10 | 124 | Select the whole line or paragraph with a key | 3 | 0.5 | 1 | 0.1 | 15.0 | done |
| 11 | 25 | Check Spelling While Typing in the Edit menu | 5 | 0.5 | 1 | 0.2 | 12.5 | done |
| 12 | 104 | Spelling choice remembered | 5 | 0.5 | 1 | 0.2 | 12.5 | done |
| 13 | 229 | Spell checking leaves code, addresses and Markdown marks alone | 5 | 1 | 1 | 0.4 | 12.5 | done |
| 14 | 4 | Open Recent menu | 8 | 2 | 1 | 1.5 | 10.7 | done |
| 15 | 13 | Copy File Path | 4 | 0.5 | 1 | 0.2 | 10.0 | done |
| 16 | 16 | Paste a web address over selected words: makes a link | 6 | 1 | 1 | 0.6 | 10.0 | done |
| 17 | 17 | Type * _ ` ( [ or a quote mark with words selected: goes round them | 6 | 1 | 1 | 0.6 | 10.0 | done |
| 18 | 67 | Revert to Saved | 4 | 1 | 1 | 0.4 | 10.0 | done |
| 19 | 79 | Insert link with Cmd+K | 6 | 1 | 1 | 0.6 | 10.0 | done |
| 20 | 129 | Control+Return and Shift+Return: a new line inside the same item or quote, never the invisible U+2028 | 4 | 1 | 1 | 0.4 | 10.0 | done |
| 21 | 130 | Option+Space right behind #, - or > becomes a plain space: a no-break space makes no heading | 4 | 1 | 1 | 0.4 | 10.0 | done |
| 22 | 290 | Save with no change does not touch the date, and says nothing | 4 | 0.25 | 1 | 0.1 | 10.0 | done (was there already) |
| 23 | 312 | Menu search of macOS finds each command: Help menu is there | 4 | 0.5 | 1 | 0.2 | 10.0 | done |
| 24 | 3 | Text size: Cmd+Plus, Cmd+Minus, Cmd+0, remembered | 7 | 2 | 1 | 1.5 | 9.3 | done |
| 25 | 7 | File changed by another program: reload by itself if there are no edits, keep caret and scroll | 7 | 2 | 1 | 1.5 | 9.3 | done |
| 26 | 1 | Return continues a list, to-do or quote; on an empty item it ends it | 9 | 2 | 1 | 2 | 9.0 | done |
| 27 | 20 | Mark a to-do as done with a key | 5 | 1 | 1 | 0.6 | 8.3 | done |
| 28 | 131 | Cmd+click on the box of a to-do marks it as done or open, the caret stays | 5 | 1 | 1 | 0.6 | 8.3 | done |
| 29 | 11 | Word count in the status line tooltip, for the selection too | 6 | 1 | 1 | 0.8 | 7.5 | done |
| 30 | 133 | Jump to Selection with Cmd+J: scrolls the caret to the middle | 3 | 0.25 | 1 | 0.1 | 7.5 | done |
| 31 | 158 | Return in JSON, XML and HTML keeps the margin | 3 | 1 | 1 | 0.4 | 7.5 | done |
| 32 | 119 | Cmd+click on #name goes to the heading, on a text file next to the document opens it | 4 | 1 | 1 | 0.6 | 6.7 | done |
| 33 | 134 | Save As starts in the folder of the document, a new one in the last folder | 5 | 0.5 | 0.8 | 0.3 | 6.7 | done |
| 34 | 135 | Open... starts in the folder of the document | 5 | 0.5 | 0.8 | 0.3 | 6.7 | done |
| 35 | 155 | Return in a code block keeps the margin of the line | 5 | 1 | 1 | 0.8 | 6.2 | done |
| 36 | 181 | Find: the match is shown in the middle, not at the edge | 6 | 0.5 | 0.8 | 0.4 | 6.0 | done |
| 37 | 29 | Edit > Transformations: upper case, lower case, capitals | 2 | 0.5 | 1 | 0.2 | 5.0 | done |
| 38 | 115 | Copy the bare value of a tree row, without key and quotes | 3 | 1 | 1 | 0.6 | 5.0 | done |
| 39 | 132 | Backspace right behind a list marker takes the whole marker away | 6 | 0.5 | 1 | 0.6 | 5.0 | done |
| 40 | 162 | Heading key pressed again gives a plain line back | 4 | 0.5 | 1 | 0.4 | 5.0 | done (was there already) |
| 41 | 191 | Outline row under the pointer shows the full title when it is cut | 4 | 0.25 | 1 | 0.2 | 5.0 | done (was there already) |
| 42 | 199 | Status line shows Read Only for a file without write rights, before the first edit | 3 | 1 | 1 | 0.6 | 5.0 | done |
| 43 | 281 | Find bar remembers its text when it is closed and opened | 4 | 0.25 | 1 | 0.2 | 5.0 | done (was there already) |
| 44 | 2 | Tab and Shift+Tab indent and outdent list items and selected lines | 7 | 1 | 1 | 1.5 | 4.7 | done |
| 45 | 40 | Find count shows the current match: 3 of 17 | 7 | 0.5 | 1 | 0.8 | 4.4 | done (was there already) |
| 46 | 56 | Outline width and state remembered | 7 | 0.5 | 1 | 0.8 | 4.4 | done |
| 47 | 103 | Return on an empty nested item goes out one level first | 5 | 0.5 | 1 | 0.6 | 4.2 | done |
| 48 | 161 | Bold on a caret with no selection takes the word around it | 5 | 0.5 | 1 | 0.6 | 4.2 | done |
| 49 | 10 | Go to Line with Cmd+L | 4 | 1 | 1 | 1 | 4.0 | done |
| 50 | 32 | Delete Line | 4 | 0.5 | 1 | 0.5 | 4.0 | done |
| 51 | 113 | Tree: caret in the source goes to the row that was selected | 4 | 1 | 0.8 | 0.8 | 4.0 | done |
| 52 | 192 | Outline keeps the heading of the caret in view | 5 | 0.5 | 0.8 | 0.5 | 4.0 | done (was there already) |
| 53 | 302 | Recent files show the folder if two names are the same | 4 | 0.5 | 1 | 0.5 | 4.0 | open |
| 54 | 27 | Window menu lists the window, Services menu works | 3 | 0.25 | 1 | 0.2 | 3.8 | done |
| 55 | 55 | Keep Window on Top | 3 | 0.5 | 1 | 0.4 | 3.8 | done |
| 56 | 303 | Recent files that are gone are left out of the menu | 3 | 0.5 | 1 | 0.4 | 3.8 | open |
| 57 | 15 | Caret and scroll come back when a file opens again | 7 | 1 | 0.8 | 1.5 | 3.7 | done |
| 58 | 18 | Move Line Up and Down | 5 | 1 | 1 | 1.5 | 3.3 | done |
| 59 | 31 | Duplicate Line | 4 | 0.5 | 1 | 0.6 | 3.3 | done |
| 60 | 46 | Cmd+Option+Up and Down go to the previous and next heading | 4 | 0.5 | 1 | 0.6 | 3.3 | done |
| 61 | 81 | Insert code block command | 4 | 0.5 | 1 | 0.6 | 3.3 | done |
| 62 | 136 | Double-space gives no full stop: two spaces at a line end are a line break in Markdown | 4 | 1 | 0.5 | 0.6 | 3.3 | open (did not happen in a test with macOS 26; look again on a report) |
| 63 | 232 | Pinch on the trackpad changes the text size | 4 | 0.5 | 1 | 0.6 | 3.3 | open |
| 64 | 240 | Format commands trim blanks at the ends of the selected words | 5 | 0.5 | 0.8 | 0.6 | 3.3 | open |
| 65 | 246 | Edit the address of the link at the caret: Cmd+K selects it | 4 | 0.5 | 1 | 0.6 | 3.3 | open |
| 66 | 292 | Save As adds .md if the user types no ending | 4 | 0.5 | 1 | 0.6 | 3.3 | open (the panel asks before it writes over a file; the added ending must ask too) |
| 67 | 121 | Go back to the place before a jump (heading, link, line) | 4 | 1 | 0.8 | 1 | 3.2 | open |
| 68 | 22 | Last line can scroll up to the middle of the window | 6 | 0.5 | 0.8 | 0.8 | 3.0 | open (an inset in AppKit keeps the caret in the middle for good; needs another way) |
| 69 | 38 | Replace and Replace All | 6 | 2 | 1 | 4 | 3.0 | open |
| 70 | 66 | Edited dot and title stay right after undo to the saved text | 6 | 0.25 | 1 | 0.5 | 3.0 | done (was there already) |
| 71 | 80 | Insert image command | 3 | 0.5 | 1 | 0.5 | 3.0 | done |
| 72 | 110 | Copy Path of Node: jq style for JSON, XPath style for XML and HTML | 3 | 1 | 1 | 1 | 3.0 | done |
| 73 | 203 | Duplicate the document as an untitled copy | 3 | 0.5 | 1 | 0.5 | 3.0 | open |
| 74 | 244 | Link command with an address selected puts it in the address place | 3 | 0.5 | 1 | 0.5 | 3.0 | open |
| 75 | 282 | Find bar: clear button and Cmd+A work as in other apps | 3 | 0.25 | 0.8 | 0.2 | 3.0 | open |
| 76 | 291 | Save As changes the kind by the name and keeps the caret place | 3 | 0.5 | 0.8 | 0.4 | 3.0 | open |
| 77 | 306 | Window title has the first heading for a new document | 3 | 0.5 | 0.8 | 0.4 | 3.0 | open |
| 78 | 21 | Cmd+click opens a link | 7 | 1 | 0.8 | 2 | 2.8 | done |
| 79 | 90 | CSV: copy selected rows | 5 | 1 | 0.8 | 1.5 | 2.7 | done (was there already) |
| 80 | 101 | Reload also while the window is not active, by a file watch | 4 | 1 | 1 | 1.5 | 2.7 | open |
| 81 | 177 | Find text is shared with other apps through the find pasteboard | 4 | 0.5 | 0.8 | 0.6 | 2.7 | open |
| 82 | 179 | Find goes on from the place on screen, not from an old caret far away | 4 | 0.5 | 0.8 | 0.6 | 2.7 | open |
| 83 | 237 | Undo scrolls to the place that changed | 4 | 0.5 | 0.8 | 0.6 | 2.7 | open |
| 84 | 24 | Beep or show at once when find has no match | 5 | 0.25 | 0.8 | 0.4 | 2.5 | done (was there already) |
| 85 | 28 | Edit menu: Delete, Paste with no style, Speech | 3 | 0.25 | 1 | 0.3 | 2.5 | open |
| 86 | 57 | Last file opens again at start | 5 | 1 | 0.5 | 1 | 2.5 | open |
| 87 | 108 | Children of a list item move with it on Tab and Shift+Tab | 4 | 0.5 | 1 | 0.8 | 2.5 | done |
| 88 | 109 | Status line shows the path of the selected tree row | 4 | 0.5 | 1 | 0.8 | 2.5 | done |
| 89 | 143 | Paste as Code Block command, with a fence that fits | 3 | 0.5 | 1 | 0.6 | 2.5 | open |
| 90 | 144 | Copy the code of the block at the caret, without the fences | 3 | 0.5 | 1 | 0.6 | 2.5 | open |
| 91 | 154 | Three backticks and Return put the closing fence below | 5 | 0.5 | 0.8 | 0.8 | 2.5 | open |
| 92 | 185 | Go to Line takes line:column and also +5 and -5 | 2 | 0.5 | 1 | 0.4 | 2.5 | open |
| 93 | 186 | Go to Line shows the line now and the last line as a hint | 3 | 0.25 | 1 | 0.3 | 2.5 | open |
| 94 | 230 | Spelling menu: Show Spelling and Grammar, Check Document Now | 2 | 0.25 | 1 | 0.2 | 2.5 | open |
| 95 | 234 | Writing Tools of macOS give plain text back, never rich text | 3 | 1 | 0.5 | 0.6 | 2.5 | open |
| 96 | 249 | Copy the address of the link at the caret | 2 | 0.5 | 1 | 0.4 | 2.5 | open |
| 97 | 313 | Reader view: Cmd+Plus and Minus zoom the page | 4 | 0.5 | 1 | 0.8 | 2.5 | open |
| 98 | 58 | Unsaved text comes back after a crash | 6 | 3 | 0.8 | 6 | 2.4 | open |
| 99 | 153 | Return at the start of an item puts an empty item above | 3 | 0.5 | 0.8 | 0.5 | 2.4 | open |
| 100 | 187 | Command line: medit file.md:120 opens at that line | 3 | 1 | 0.8 | 1 | 2.4 | open |
| 101 | 189 | Command line: a name that is not there opens as a new document with that name | 3 | 1 | 0.8 | 1 | 2.4 | open |
| 102 | 200 | Save on a file without write rights offers Save As at once | 3 | 1 | 0.8 | 1 | 2.4 | open |
| 103 | 36 | Match Case switch in find | 5 | 0.5 | 1 | 1.2 | 2.1 | open |
| 104 | 93 | JSON and XML: write the tidy text into the source, one undo step | 4 | 1 | 0.8 | 1.5 | 2.1 | open |
| 105 | 105 | Text size works in the table and the page too | 4 | 1 | 0.8 | 1.5 | 2.1 | open |
| 106 | 202 | File renamed in Finder while open: window follows the new name | 4 | 1 | 0.8 | 1.5 | 2.1 | open |
| 107 | 54 | Light, dark or system look, as a menu | 4 | 0.5 | 1 | 1 | 2.0 | open |
| 108 | 63 | Drop a file on the window opens it | 5 | 0.5 | 0.8 | 1 | 2.0 | open |
| 109 | 73 | Reading time in the tooltip | 3 | 0.25 | 0.8 | 0.3 | 2.0 | done |
| 110 | 94 | JSON: place of the error in the status line, click goes there | 5 | 1 | 0.8 | 2 | 2.0 | open |
| 111 | 114 | Tree opens at the part that holds the caret | 4 | 0.5 | 0.8 | 0.8 | 2.0 | done |
| 112 | 122 | Copy a link to the heading at the caret, as #name | 2 | 0.5 | 1 | 0.5 | 2.0 | open |
| 113 | 123 | Table of contents: insert a list of links to the headings | 3 | 1 | 0.8 | 1.2 | 2.0 | open |
| 114 | 137 | Pasted text loses its zero-width characters | 3 | 0.5 | 0.8 | 0.6 | 2.0 | open |
| 115 | 149 | Cmd+Left in an item goes to the text first, then to the marker | 4 | 0.5 | 0.8 | 0.8 | 2.0 | open |
| 116 | 150 | Delete at the end of an item takes the marker of the next one too | 4 | 0.5 | 0.8 | 0.8 | 2.0 | open |
| 117 | 166 | Status line counts to-dos: 3 of 7 done, in the tooltip | 3 | 0.5 | 0.8 | 0.6 | 2.0 | open |
| 118 | 175 | Straight quote marks from curly ones, for the selection | 2 | 0.5 | 1 | 0.5 | 2.0 | open |
| 119 | 178 | Find opens with the last search text after a start | 3 | 0.25 | 0.8 | 0.3 | 2.0 | open |
| 120 | 210 | New document from the clipboard | 2 | 0.5 | 1 | 0.5 | 2.0 | open |
| 121 | 214 | Link to a file that is not there: the beep says why | 2 | 0.5 | 0.8 | 0.4 | 2.0 | open |
| 122 | 233 | Title bar shows the folder of the file under its name | 4 | 0.25 | 0.8 | 0.4 | 2.0 | open |
| 123 | 247 | Paste an address over a selected address in a link replaces only the address | 2 | 0.5 | 0.8 | 0.4 | 2.0 | open |
| 124 | 250 | Right click on a link: Open Link, Copy Address | 4 | 0.5 | 1 | 1 | 2.0 | open |
| 125 | 266 | Done to-dos are shown in a quiet colour | 4 | 0.5 | 0.8 | 0.8 | 2.0 | open |
| 126 | 307 | Window opens at a readable width on a wide screen the first time | 3 | 0.25 | 0.8 | 0.3 | 2.0 | open |
| 127 | 310 | Help menu with the list of keys | 4 | 0.5 | 1 | 1 | 2.0 | open |
| 128 | 314 | Reader view: Space and Shift+Space scroll a page | 3 | 0.25 | 0.8 | 0.3 | 2.0 | open |
| 129 | 85 | Heading level up and down with keys | 3 | 0.5 | 1 | 0.8 | 1.9 | open |
| 130 | 125 | Clear formatting of the selected words | 3 | 0.5 | 1 | 0.8 | 1.9 | open |
| 131 | 261 | Wrapped lines of a list item hang under its text | 7 | 1 | 0.8 | 3 | 1.9 | open |
| 132 | 82 | Insert horizontal line command | 2 | 0.25 | 1 | 0.3 | 1.7 | done |
| 133 | 127 | Sort the selected lines | 2 | 0.5 | 1 | 0.6 | 1.7 | open |
| 134 | 239 | Bold and Italic show a check mark when the caret is in such words | 4 | 0.25 | 1 | 0.6 | 1.7 | open |
| 135 | 64 | Drop an image writes an image link with a relative path | 4 | 1 | 0.8 | 2 | 1.6 | open |
| 136 | 72 | Status line: click on line and column opens Go to Line | 4 | 0.25 | 0.8 | 0.5 | 1.6 | open |
| 137 | 100 | VoiceOver reads heading levels in the outline | 2 | 1 | 0.8 | 1 | 1.6 | open |
| 138 | 106 | Undo goes back over a reload | 3 | 1 | 0.8 | 1.5 | 1.6 | open |
| 139 | 107 | Tab in a list gives the item the number that fits its new level | 4 | 0.5 | 0.8 | 1 | 1.6 | open |
| 140 | 111 | Tree keeps open rows when the file reloads | 3 | 1 | 0.8 | 1.5 | 1.6 | open |
| 141 | 117 | Join lines command | 2 | 0.5 | 0.8 | 0.5 | 1.6 | done |
| 142 | 168 | Move Line takes the nested items of a list item along | 3 | 1 | 0.8 | 1.5 | 1.6 | open |
| 143 | 188 | Command line: open the window and wait, for use as EDITOR in git | 2 | 2 | 0.8 | 2 | 1.6 | open |
| 144 | 201 | Deleted or moved file: the title says so, a save writes it again | 3 | 1 | 0.8 | 1.5 | 1.6 | open |
| 145 | 204 | Rename... in the File menu | 3 | 1 | 0.8 | 1.5 | 1.6 | open |
| 146 | 262 | Wrapped lines of a quote hang under its text | 4 | 0.5 | 0.8 | 1 | 1.6 | open |
| 147 | 289 | Save shows a short tick in the status line | 4 | 0.25 | 0.8 | 0.5 | 1.6 | open |
| 148 | 74 | Selected lines and bytes in the tooltip | 3 | 0.25 | 0.8 | 0.4 | 1.5 | done (lines and words) |
| 149 | 151 | Cmd+Backspace in an item keeps the marker | 3 | 0.5 | 0.8 | 0.8 | 1.5 | open |
| 150 | 152 | Return in the middle of a heading: the second half is plain text | 3 | 0.25 | 0.8 | 0.4 | 1.5 | open |
| 151 | 198 | Status line shows the heading that holds the caret, in the tooltip | 3 | 0.25 | 0.8 | 0.4 | 1.5 | open |
| 152 | 243 | New bullets use the same mark as the rest of the document | 3 | 0.5 | 0.8 | 0.8 | 1.5 | open |
| 153 | 264 | Tables use the mono font so that columns line up | 3 | 0.5 | 1 | 1 | 1.5 | open |
| 154 | 270 | Comment <!-- --> has the quiet colour in full | 3 | 0.25 | 0.8 | 0.4 | 1.5 | open |
| 155 | 327 | CSV: numbers stand on the right side | 3 | 0.5 | 0.8 | 0.8 | 1.5 | open |
| 156 | 88 | Markdown reader view, as rendered page | 7 | 2 | 0.8 | 8 | 1.4 | open |
| 157 | 35 | Numbered list renumbers after an item is added or moved | 5 | 1 | 0.8 | 3 | 1.3 | open |
| 158 | 43 | Quick outline filter: type to find a heading | 5 | 1 | 0.8 | 3 | 1.3 | open |
| 159 | 102 | Reader view keeps its scroll place after a reload | 4 | 1 | 0.5 | 1.5 | 1.3 | open |
| 160 | 112 | Tree: open to a level with Cmd+1 to Cmd+9 | 2 | 0.5 | 0.8 | 0.6 | 1.3 | open |
| 161 | 142 | Paste as Quote command | 2 | 0.5 | 0.8 | 0.6 | 1.3 | open |
| 162 | 224 | Less motion: scroll jumps follow the system choice | 1 | 0.5 | 0.8 | 0.3 | 1.3 | open |
| 163 | 301 | Open the file whose name is at the caret | 2 | 0.5 | 0.8 | 0.6 | 1.3 | open |
| 164 | 328 | CSV: change the separator that was found: comma, semicolon, tab | 2 | 1 | 0.8 | 1.2 | 1.3 | open |
| 165 | 26 | Print with Cmd+P, always on white | 3 | 1 | 0.8 | 2 | 1.2 | open |
| 166 | 30 | Delete spaces at line ends, as a command | 3 | 0.5 | 0.8 | 1 | 1.2 | open |
| 167 | 69 | Change line ends from the status line: LF, CRLF | 3 | 0.5 | 1 | 1.2 | 1.2 | open |
| 168 | 76 | Insert table command | 3 | 0.5 | 0.8 | 1 | 1.2 | open |
| 169 | 91 | CSV: column width by double click | 3 | 0.5 | 0.8 | 1 | 1.2 | open |
| 170 | 92 | JSON: copy the path of the key at the caret | 3 | 1 | 0.8 | 2 | 1.2 | open |
| 171 | 138 | Paste a list into a list item: the marker is not there twice | 3 | 0.5 | 0.8 | 1 | 1.2 | open |
| 172 | 141 | Copied cells from a spreadsheet can be pasted as a Markdown table | 3 | 1 | 0.8 | 2 | 1.2 | open |
| 173 | 156 | Tab in a code block follows its margin: spaces or tabs | 3 | 0.5 | 0.8 | 1 | 1.2 | open |
| 174 | 157 | Tab and Shift+Tab on lines of JSON, XML and HTML follow the margin of the file | 3 | 0.5 | 0.8 | 1 | 1.2 | open |
| 175 | 164 | Uncheck all to-dos of the document | 1 | 0.5 | 1 | 0.4 | 1.2 | open |
| 176 | 176 | Find: Up and Down keys bring back the last searches | 3 | 0.5 | 0.8 | 1 | 1.2 | open |
| 177 | 195 | Outline: copy the list of headings | 1 | 0.5 | 1 | 0.4 | 1.2 | open |
| 178 | 206 | Copy file name, and copy as Markdown link to the file | 2 | 0.25 | 1 | 0.4 | 1.2 | open |
| 179 | 219 | Front matter at the top of the file has the quiet colour of code | 3 | 0.5 | 0.8 | 1 | 1.2 | open |
| 180 | 235 | Dates and sums that macOS offers while typing stay off in Markdown | 2 | 0.5 | 0.5 | 0.4 | 1.2 | open |
| 181 | 236 | Undo and Redo in the menu name the step: Undo Move Line | 5 | 0.25 | 1 | 1 | 1.2 | open |
| 182 | 238 | Format commands on lines show a check mark in the menu: Heading 2 is on | 4 | 0.25 | 1 | 0.8 | 1.2 | open |
| 183 | 245 | Remove a link and keep its words | 2 | 0.5 | 1 | 0.8 | 1.2 | open |
| 184 | 253 | Copy as plain text without Markdown marks | 3 | 1 | 0.8 | 2 | 1.2 | open |
| 185 | 257 | Click in the empty space below the text puts the caret at the end | 4 | 0.25 | 0.5 | 0.4 | 1.2 | open |
| 186 | 277 | Outline: arrow keys move through headings and show them, Return goes to the text | 2 | 0.5 | 1 | 0.8 | 1.2 | open |
| 187 | 309 | Text size in the status line for a second after a change | 3 | 0.25 | 0.8 | 0.5 | 1.2 | open |
| 188 | 311 | Help menu: a short Markdown guide opens as a new document | 3 | 0.5 | 0.8 | 1 | 1.2 | open |
| 189 | 315 | Reader view: links to #name work, others open in the browser | 3 | 0.5 | 0.8 | 1 | 1.2 | open |
| 190 | 52 | Wider or narrower text column, remembered | 4 | 0.5 | 0.8 | 1.5 | 1.1 | open |
| 191 | 78 | Table: columns line up again as a command | 4 | 1 | 0.8 | 3 | 1.1 | open |
| 192 | 89 | CSV: sort by click on a column title | 4 | 1 | 0.8 | 3 | 1.1 | open |
| 193 | 190 | Command line: text from a pipe opens as a new document | 2 | 1 | 0.8 | 1.5 | 1.1 | open |
| 194 | 241 | Bold on more paragraphs marks each one, not across the empty line | 2 | 1 | 0.8 | 1.5 | 1.1 | open |
| 195 | 53 | Choose the font: system, serif, mono, round | 5 | 0.5 | 0.8 | 2 | 1.0 | open |
| 196 | 83 | Insert date | 2 | 0.25 | 0.8 | 0.4 | 1.0 | open |
| 197 | 96 | Reader view keeps the scroll place after a switch | 5 | 0.5 | 0.8 | 2 | 1.0 | open |
| 198 | 116 | CSV: status line shows row and column name of the selected cell | 2 | 0.5 | 0.8 | 0.8 | 1.0 | open |
| 199 | 120 | Pointer becomes a hand over a link while Cmd is down | 5 | 0.25 | 0.8 | 1 | 1.0 | open |
| 200 | 126 | Tree: copy a part as tidy text | 2 | 0.5 | 0.8 | 0.8 | 1.0 | open |
| 201 | 145 | Copy the whole section under the heading at the caret | 2 | 0.5 | 0.8 | 0.8 | 1.0 | open |
| 202 | 146 | Select the section under the heading at the caret | 2 | 0.5 | 0.8 | 0.8 | 1.0 | open |
| 203 | 159 | Typing } or ] on an empty line of JSON moves it one step out | 2 | 0.5 | 0.8 | 0.8 | 1.0 | open |
| 204 | 163 | Bullet to number to to-do: one key goes through the kinds of list | 2 | 0.5 | 0.8 | 0.8 | 1.0 | open |
| 205 | 173 | Tidy numbers of the list at the caret: 1, 2, 3 | 3 | 0.5 | 1 | 1.5 | 1.0 | open |
| 206 | 211 | Quit remembers the unsaved new document | 4 | 2 | 0.5 | 4 | 1.0 | open |
| 207 | 218 | Reference links: jump from [a][b] to its line and back | 2 | 0.5 | 0.8 | 0.8 | 1.0 | open |
| 208 | 271 | Escaped marks \* show the backslash in the quiet colour | 2 | 0.25 | 0.8 | 0.4 | 1.0 | open |
| 209 | 284 | Find a heading: a # in front looks in headings only | 2 | 0.5 | 0.8 | 0.8 | 1.0 | open |
| 210 | 295 | File with a byte order mark keeps it, status line says so | 2 | 0.5 | 0.8 | 0.8 | 1.0 | open |
| 211 | 300 | Open the file next to this one: next and previous file in the folder | 3 | 1 | 0.5 | 1.5 | 1.0 | open |
| 212 | 322 | JSON: make it one line, as a command on the source | 2 | 0.5 | 0.8 | 0.8 | 1.0 | open |
| 213 | 323 | XML: jump between the start and end tag | 2 | 0.5 | 0.8 | 0.8 | 1.0 | open |
| 214 | 324 | XML: Return after a start tag goes one step in | 2 | 0.5 | 0.8 | 0.8 | 1.0 | open |
| 215 | 180 | Find: Escape puts the caret back where the search began if nothing was picked | 3 | 0.5 | 0.5 | 0.8 | 0.9 | open |
| 216 | 305 | Quit with no edits is instant, no window closing motion | 3 | 0.25 | 0.5 | 0.4 | 0.9 | open |
| 217 | 37 | Whole word switch in find | 3 | 0.5 | 0.8 | 1.5 | 0.8 | open |
| 218 | 42 | Find goes on over a file change with no lost place | 3 | 0.25 | 0.8 | 0.8 | 0.8 | open |
| 219 | 68 | Save keeps Finder tags and rights of the file | 4 | 0.5 | 0.8 | 2 | 0.8 | open |
| 220 | 70 | Files with old encodings: open as Latin 1 or UTF-16 | 3 | 1 | 0.8 | 3 | 0.8 | open |
| 221 | 118 | Move Line renumbers an ordered list | 2 | 0.5 | 0.8 | 1 | 0.8 | open |
| 222 | 128 | Footnote command: mark here, text at the end | 2 | 0.5 | 0.8 | 1 | 0.8 | open |
| 223 | 139 | Paste of many lines in a quote gives each line its mark | 2 | 0.5 | 0.8 | 1 | 0.8 | open |
| 224 | 140 | Paste an address with no selection: stays bare, but gets < > if it has a blank or parenthesis | 2 | 0.25 | 0.8 | 0.5 | 0.8 | open |
| 225 | 147 | Select in steps: word, line, block, section | 3 | 0.5 | 0.8 | 1.5 | 0.8 | open |
| 226 | 169 | Reverse the selected lines | 1 | 0.25 | 1 | 0.3 | 0.8 | open |
| 227 | 193 | Outline: Return in it goes back to the text | 1 | 0.5 | 1 | 0.6 | 0.8 | no (same as 277) |
| 228 | 205 | Open the folder in Terminal | 1 | 0.5 | 0.8 | 0.5 | 0.8 | open |
| 229 | 207 | Share menu in File | 2 | 0.5 | 0.8 | 1 | 0.8 | open |
| 230 | 213 | Broken #links get a mark on a command: check links | 2 | 1 | 0.8 | 2 | 0.8 | open |
| 231 | 225 | More contrast: colours follow the system choice | 1 | 1 | 0.8 | 1 | 0.8 | open |
| 232 | 226 | CSV: Cmd+F jumps through cells and shows the column | 3 | 0.5 | 0.8 | 1.5 | 0.8 | open |
| 233 | 227 | CSV: sum and count of the selected cells in the status line | 3 | 0.5 | 0.8 | 1.5 | 0.8 | open |
| 234 | 228 | JSON: a long number or date in seconds shows as a date in the tooltip | 2 | 0.5 | 0.8 | 1 | 0.8 | open |
| 235 | 256 | Home and End go to the ends of the line, as a choice | 2 | 0.5 | 0.5 | 0.6 | 0.8 | open |
| 236 | 268 | Language name behind the fence has a colour of its own | 2 | 0.25 | 0.8 | 0.5 | 0.8 | open |
| 237 | 274 | A hard line break of two blanks shows a small sign | 3 | 0.5 | 0.5 | 1 | 0.8 | open |
| 238 | 287 | Find: accents count only if you type them | 4 | 0.5 | 0.8 | 2 | 0.8 | open |
| 239 | 297 | A folder dropped on the app icon opens the panel in that folder | 2 | 0.25 | 0.8 | 0.5 | 0.8 | open |
| 240 | 308 | Cmd+Option+F puts the caret into Replace, as in Safari and Xcode | 2 | 0.25 | 0.5 | 0.3 | 0.8 | open |
| 241 | 316 | HTML page: pictures of the folder are shown | 3 | 1 | 0.5 | 2 | 0.8 | open |
| 242 | 318 | JSON: same key twice in an object gets a mark | 2 | 0.5 | 0.8 | 1 | 0.8 | open |
| 243 | 319 | JSON Lines files open with one tree row for each line | 2 | 1 | 0.8 | 2 | 0.8 | open |
| 244 | 320 | JSON with comments and commas at the end opens in the tree with a note | 2 | 1 | 0.8 | 2 | 0.8 | open |
| 245 | 325 | CSV: copy the column that is selected | 2 | 0.5 | 0.8 | 1 | 0.8 | open |
| 246 | 326 | CSV: the first row stays on top as a title, or not, as a choice | 3 | 0.5 | 0.5 | 1 | 0.8 | open |
| 247 | 33 | Join Lines | 2 | 0.25 | 0.8 | 0.6 | 0.7 | no (same as 117) |
| 248 | 34 | Sort selected lines | 2 | 0.5 | 0.8 | 1.2 | 0.7 | no (same as 127) |
| 249 | 59 | Autosave, as a choice | 4 | 1 | 0.5 | 3 | 0.7 | open |
| 250 | 75 | Status line can be hidden | 2 | 0.25 | 0.8 | 0.6 | 0.7 | open |
| 251 | 280 | Outline divider: double click fits the longest heading | 2 | 0.25 | 0.8 | 0.6 | 0.7 | open |
| 252 | 71 | Add a line end at the end of the file on save, as a choice | 3 | 0.25 | 0.5 | 0.6 | 0.6 | open |
| 253 | 86 | Remove all formatting from the selection | 3 | 0.5 | 0.8 | 2 | 0.6 | no (same as 125) |
| 254 | 170 | Remove double lines in the selection | 1 | 0.5 | 1 | 0.8 | 0.6 | open |
| 255 | 217 | Hover over a link with Cmd shows the address | 3 | 0.25 | 0.8 | 1 | 0.6 | open |
| 256 | 255 | Page Up and Down move the caret too | 3 | 0.25 | 0.5 | 0.6 | 0.6 | open |
| 257 | 61 | More than one window | 6 | 2 | 0.5 | 13 | 0.5 | open |
| 258 | 95 | HTML: reader view follows dark mode | 4 | 0.5 | 0.5 | 2 | 0.5 | open |
| 259 | 171 | Wrap a paragraph hard at 80, and undo it | 2 | 0.5 | 0.8 | 1.5 | 0.5 | open |
| 260 | 183 | Find count of the selected word in the status line tooltip | 2 | 0.25 | 0.8 | 0.8 | 0.5 | open |
| 261 | 197 | Outline: words of each section in the row tooltip | 2 | 0.25 | 0.8 | 0.8 | 0.5 | open |
| 262 | 222 | Text column can go to the left of a wide window | 2 | 0.25 | 0.8 | 0.8 | 0.5 | open |
| 263 | 242 | Italic uses the same mark as the rest of the document: * or _ | 2 | 0.25 | 0.8 | 0.8 | 0.5 | open |
| 264 | 254 | Caret keeps its column over short lines and headings of other size | 4 | 0.5 | 0.5 | 2 | 0.5 | open |
| 265 | 276 | Outline shows only levels up to 3, as a choice | 1 | 0.5 | 0.8 | 0.8 | 0.5 | open |
| 266 | 286 | Find skips the marks: "a b" finds "a **b**" | 3 | 1 | 0.5 | 3 | 0.5 | open |
| 267 | 298 | Open panel shows only text files first, All Files as a choice | 3 | 0.25 | 0.5 | 0.8 | 0.5 | open |
| 268 | 47 | Line of the caret has a soft background | 5 | 0.25 | 0.5 | 1.5 | 0.4 | open |
| 269 | 49 | Line numbers, off by default | 4 | 0.5 | 0.8 | 4 | 0.4 | open |
| 270 | 51 | Typewriter mode keeps the line in the middle | 2 | 0.5 | 0.8 | 2 | 0.4 | open |
| 271 | 148 | Triple click on an item selects its text without the marker | 3 | 0.25 | 0.5 | 1 | 0.4 | open |
| 272 | 194 | Outline: Left and Right keys skip to the heading above and below of the same level | 1 | 0.5 | 0.8 | 1 | 0.4 | open |
| 273 | 248 | Paste of an image address makes an image, not a link, with Option | 1 | 0.5 | 0.5 | 0.6 | 0.4 | open |
| 274 | 260 | Text column is centred with half pixels rounded: sharp letters on each screen | 2 | 0.25 | 0.5 | 0.6 | 0.4 | open |
| 275 | 275 | Outline can be on the right side | 1 | 0.25 | 1 | 0.6 | 0.4 | open |
| 276 | 278 | Outline: right click copies the section or its #name | 1 | 0.5 | 0.8 | 1 | 0.4 | open |
| 277 | 293 | A file on a slow or lost network drive does not block the window | 2 | 2 | 0.5 | 5 | 0.4 | open |
| 278 | 299 | Open panel shows hidden files with a check box | 1 | 0.25 | 0.8 | 0.5 | 0.4 | open |
| 279 | 304 | Dock icon shows a dot while the text is not saved | 2 | 0.25 | 0.5 | 0.6 | 0.4 | open |
| 280 | 44 | Fold outline levels | 3 | 0.5 | 0.8 | 4 | 0.3 | open |
| 281 | 48 | Matching bracket gets a mark | 3 | 0.25 | 0.8 | 2 | 0.3 | open |
| 282 | 65 | Paste an image: saves a file next to the document and links it | 3 | 1 | 0.5 | 5 | 0.3 | open |
| 283 | 77 | Table: Tab goes to the next cell | 4 | 0.5 | 0.5 | 3 | 0.3 | open |
| 284 | 87 | Copy as HTML | 4 | 1 | 0.5 | 6 | 0.3 | open |
| 285 | 97 | More text kinds: YAML and TOML colours | 4 | 1 | 0.5 | 6 | 0.3 | open |
| 286 | 160 | A second mark typed at a closing mark steps over it | 4 | 0.25 | 0.5 | 1.5 | 0.3 | open |
| 287 | 165 | Move done to-dos to the end of the list | 1 | 0.5 | 0.8 | 1.5 | 0.3 | open |
| 288 | 258 | Click left of the text column starts a line selection | 2 | 0.5 | 0.5 | 1.5 | 0.3 | open |
| 289 | 272 | Heading marks # hang in the margin, the words line up | 4 | 0.5 | 0.5 | 3 | 0.3 | open |
| 290 | 39 | Regular expressions in find | 3 | 1 | 0.5 | 8 | 0.2 | open |
| 291 | 41 | Marks in the scroll bar where matches are | 4 | 0.5 | 0.5 | 4 | 0.2 | open |
| 292 | 60 | Versions: browse old saves | 3 | 1 | 0.5 | 8 | 0.2 | open |
| 293 | 62 | Native tabs | 5 | 1 | 0.5 | 13 | 0.2 | open |
| 294 | 84 | Footnote: jump between mark and text | 2 | 0.5 | 0.5 | 3 | 0.2 | open |
| 295 | 99 | Quick Look for Markdown files | 4 | 1 | 0.5 | 8 | 0.2 | open |
| 296 | 167 | Delete Line on an item takes its nested items if they are selected in part | 2 | 0.25 | 0.5 | 1 | 0.2 | open |
| 297 | 172 | Tidy the marks of a list: all - or all * | 1 | 0.25 | 0.8 | 1 | 0.2 | open |
| 298 | 174 | Heading made with === or --- becomes a # heading by command | 1 | 0.25 | 0.8 | 0.8 | 0.2 | open |
| 299 | 182 | Find: headings with a match get a dot in the outline | 2 | 0.5 | 0.5 | 2 | 0.2 | open |
| 300 | 184 | Find All: select each match at once | 2 | 0.5 | 0.5 | 2 | 0.2 | open |
| 301 | 208 | Export the page as HTML file | 3 | 1 | 0.5 | 6 | 0.2 | open |
| 302 | 215 | Link colour of a target that is there differs from one that is not | 2 | 0.5 | 0.5 | 3 | 0.2 | open |
| 303 | 216 | Rename a heading: links to its #name follow | 1 | 1 | 0.5 | 3 | 0.2 | open |
| 304 | 220 | Invisible blanks at a line end are shown while the caret is on that line | 3 | 0.5 | 0.5 | 3 | 0.2 | open |
| 305 | 223 | Cursor stays visible: thicker caret as a choice | 2 | 0.25 | 0.5 | 1 | 0.2 | open |
| 306 | 231 | Spelling language follows a lang line in the front matter | 1 | 0.5 | 0.5 | 1 | 0.2 | open |
| 307 | 251 | Right click on a word outside a selection does not lose the scroll place | 2 | 0.25 | 0.5 | 1 | 0.2 | open |
| 308 | 263 | Long addresses wrap at / and not in the middle of a name | 3 | 0.25 | 0.5 | 1.5 | 0.2 | open |
| 309 | 267 | Code block has one soft box, not one stripe for each line | 3 | 0.25 | 0.5 | 1.5 | 0.2 | open |
| 310 | 269 | Colours in code blocks for the most used languages | 4 | 1 | 0.5 | 10 | 0.2 | open |
| 311 | 273 | Marks are hidden until the caret is on that line | 4 | 1 | 0.5 | 13 | 0.2 | open |
| 312 | 285 | Find shows the line of the match when it is folded in the tree | 1 | 0.5 | 0.5 | 1.5 | 0.2 | open |
| 313 | 288 | Replace keeps capitals: Foo to Bar, foo to bar | 2 | 0.25 | 0.5 | 1.5 | 0.2 | open |
| 314 | 296 | File with NUL bytes opens as read only text with a note | 1 | 0.5 | 0.5 | 1.5 | 0.2 | open |
| 315 | 321 | JSON: sort the keys as a command on the source | 1 | 0.5 | 0.8 | 2 | 0.2 | open |
| 316 | 45 | Outline rows can be moved by drag, the section moves too | 2 | 1 | 0.5 | 8 | 0.1 | open |
| 317 | 50 | Focus mode dims other paragraphs | 2 | 0.5 | 0.5 | 4 | 0.1 | open |
| 318 | 98 | Shortcuts and AppleScript: open, read and set text | 2 | 1 | 0.5 | 8 | 0.1 | open |
| 319 | 196 | Outline marks headings that jump a level | 1 | 0.25 | 0.5 | 1 | 0.1 | open |
| 320 | 209 | Template: new document starts with a text the user keeps | 1 | 0.5 | 0.5 | 2 | 0.1 | open |
| 321 | 212 | Warn at save if two headings have the same name and a link points there | 1 | 0.25 | 0.5 | 2 | 0.1 | open |
| 322 | 221 | Blanks that Markdown reads as tabs are the same width as in GitHub | 1 | 0.25 | 0.5 | 1 | 0.1 | open |
| 323 | 252 | Services and Share get the text without Markdown marks | 1 | 0.5 | 0.5 | 3 | 0.1 | open |
| 324 | 259 | Drag of selected text shows where it will land by a caret, never in a mark | 1 | 0.25 | 0.5 | 2 | 0.1 | open |
| 325 | 265 | Table wider than the window scrolls or wraps with a hint | 2 | 0.5 | 0.5 | 4 | 0.1 | open |
| 326 | 279 | Outline has a filter for to-dos that are open | 1 | 0.5 | 0.5 | 2 | 0.1 | open |
| 327 | 283 | Find in code blocks only, or outside them only | 1 | 0.5 | 0.5 | 2 | 0.1 | open |
| 328 | 294 | Files over 1 GB say how long the load takes | 1 | 0.25 | 0.5 | 1 | 0.1 | open |
