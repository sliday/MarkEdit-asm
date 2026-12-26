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
| 14 | 676 | List: a selected part of a list moves by Tab as a whole and stays selected | 3 | 0.5 | 0.8 | 0.1 | 12.0 | done (was there already) |
| 15 | 4 | Open Recent menu | 8 | 2 | 1 | 1.5 | 10.7 | done |
| 16 | 13 | Copy File Path | 4 | 0.5 | 1 | 0.2 | 10.0 | done |
| 17 | 16 | Paste a web address over selected words: makes a link | 6 | 1 | 1 | 0.6 | 10.0 | done |
| 18 | 17 | Type * _ ` ( [ or a quote mark with words selected: goes round them | 6 | 1 | 1 | 0.6 | 10.0 | done |
| 19 | 67 | Revert to Saved | 4 | 1 | 1 | 0.4 | 10.0 | done |
| 20 | 79 | Insert link with Cmd+K | 6 | 1 | 1 | 0.6 | 10.0 | done |
| 21 | 129 | Control+Return and Shift+Return: a new line inside the same item or quote, never the invisible U+2028 | 4 | 1 | 1 | 0.4 | 10.0 | done |
| 22 | 130 | Option+Space right behind #, - or > becomes a plain space: a no-break space makes no heading | 4 | 1 | 1 | 0.4 | 10.0 | done |
| 23 | 290 | Save with no change does not touch the date, and says nothing | 4 | 0.25 | 1 | 0.1 | 10.0 | done (was there already) |
| 24 | 312 | Menu search of macOS finds each command: Help menu is there | 4 | 0.5 | 1 | 0.2 | 10.0 | done |
| 25 | 333 | Open... asks about unsaved text only after a file was chosen, not before | 3 | 1 | 1 | 0.3 | 10.0 | done |
| 26 | 651 | Find: a search for one letter in 10 MB does not colour more than the screen | 2 | 0.5 | 1 | 0.1 | 10.0 | done (was there already) |
| 27 | 660 | The save question of a new document names it by its heading | 2 | 0.5 | 1 | 0.1 | 10.0 | done |
| 28 | 723 | Reload: a file with the same bytes and a new date keeps the undo steps | 2 | 0.5 | 1 | 0.1 | 10.0 | done (was there already) |
| 29 | 753 | A click behind the last line puts the caret at the end of the text | 4 | 0.25 | 1 | 0.1 | 10.0 | done (was there already) |
| 30 | 786 | Tree: copy of a closed row takes all of its content | 2 | 0.5 | 1 | 0.1 | 10.0 | done (was there already) |
| 31 | 813 | Find: a match under the find bar scrolls to where it can be read | 2 | 0.5 | 1 | 0.1 | 10.0 | done (was there already) |
| 32 | 824 | Save: a text with no line end at its end stays as it is, no byte is added | 2 | 0.5 | 1 | 0.1 | 10.0 | done (was there already) |
| 33 | 881 | Lists: Return in the middle of an item splits it into two items | 4 | 0.25 | 1 | 0.1 | 10.0 | done (was there already) |
| 34 | 893 | Links: a reference such as [words][1] opens by Cmd+click at its address | 2 | 0.5 | 1 | 0.1 | 10.0 | done (was there already) |
| 35 | 923 | Files: a file dropped on the Dock icon opens | 2 | 0.5 | 1 | 0.1 | 10.0 | done (was there already) |
| 36 | 924 | Files: an unknown ending with text inside opens as plain text | 2 | 0.5 | 1 | 0.1 | 10.0 | done (was there already) |
| 37 | 3 | Text size: Cmd+Plus, Cmd+Minus, Cmd+0, remembered | 7 | 2 | 1 | 1.5 | 9.3 | done |
| 38 | 7 | File changed by another program: reload by itself if there are no edits, keep caret and scroll | 7 | 2 | 1 | 1.5 | 9.3 | done |
| 39 | 1 | Return continues a list, to-do or quote; on an empty item it ends it | 9 | 2 | 1 | 2 | 9.0 | done |
| 40 | 20 | Mark a to-do as done with a key | 5 | 1 | 1 | 0.6 | 8.3 | done |
| 41 | 131 | Cmd+click on the box of a to-do marks it as done or open, the caret stays | 5 | 1 | 1 | 0.6 | 8.3 | done |
| 42 | 329 | Bold and the like on a whole selected item, quote or heading line leave its marker outside | 4 | 1 | 1 | 0.5 | 8.0 | done |
| 43 | 330 | Bold and the like go off when the marks are selected with the words | 4 | 1 | 1 | 0.5 | 8.0 | done |
| 44 | 331 | Opening the file that is open already asks nothing: edits and undo history stay | 4 | 1 | 1 | 0.5 | 8.0 | done |
| 45 | 429 | Reopen the last file with Cmd+Shift+T, after New or after another file was opened | 4 | 1 | 1 | 0.5 | 8.0 | done |
| 46 | 562 | Find: Shift+Return goes to the match before | 4 | 0.5 | 0.8 | 0.2 | 8.0 | done (was there already) |
| 47 | 11 | Word count in the status line tooltip, for the selection too | 6 | 1 | 1 | 0.8 | 7.5 | done |
| 48 | 133 | Jump to Selection with Cmd+J: scrolls the caret to the middle | 3 | 0.25 | 1 | 0.1 | 7.5 | done |
| 49 | 158 | Return in JSON, XML and HTML keeps the margin | 3 | 1 | 1 | 0.4 | 7.5 | done |
| 50 | 447 | Go to Line puts the line in the middle, not at the edge | 3 | 0.5 | 1 | 0.2 | 7.5 | done |
| 51 | 752 | Up in the first line goes to its start, Down in the last line to its end | 3 | 0.25 | 1 | 0.1 | 7.5 | done (was there already) |
| 52 | 791 | Heading: Return in the middle of a heading gives the second half as plain text | 3 | 0.25 | 1 | 0.1 | 7.5 | done (was there already) |
| 53 | 799 | List: Tab on the last empty item moves it in, Return on it moves it out again | 3 | 0.25 | 1 | 0.1 | 7.5 | done (was there already) |
| 54 | 874 | Selection keeps its colour while the find bar has the keys | 3 | 0.25 | 1 | 0.1 | 7.5 | done (was there already) |
| 55 | 907 | Find: Cmd+F twice selects the text in the field again | 3 | 0.25 | 1 | 0.1 | 7.5 | done (was there already) |
| 56 | 911 | Find: the marks of the matches go when the bar closes | 3 | 0.25 | 1 | 0.1 | 7.5 | done (was there already) |
| 57 | 926 | Window: the window title has the mark of an edited file | 3 | 0.25 | 1 | 0.1 | 7.5 | done (was there already) |
| 58 | 119 | Cmd+click on #name goes to the heading, on a text file next to the document opens it | 4 | 1 | 1 | 0.6 | 6.7 | done |
| 59 | 134 | Save As starts in the folder of the document, a new one in the last folder | 5 | 0.5 | 0.8 | 0.3 | 6.7 | done |
| 60 | 135 | Open... starts in the folder of the document | 5 | 0.5 | 0.8 | 0.3 | 6.7 | done |
| 61 | 430 | Show or hide the outline: the line on top stays on top, though the text has another width | 4 | 0.5 | 1 | 0.3 | 6.7 | done |
| 62 | 155 | Return in a code block keeps the margin of the line | 5 | 1 | 1 | 0.8 | 6.2 | done |
| 63 | 181 | Find: the match is shown in the middle, not at the edge | 6 | 0.5 | 0.8 | 0.4 | 6.0 | done |
| 64 | 638 | A pasted www. address without https:// makes a link too | 3 | 0.5 | 0.8 | 0.2 | 6.0 | done |
| 65 | 730 | Duplicate Line keeps the caret in its column in the new line | 3 | 0.5 | 0.8 | 0.2 | 6.0 | done (was there already) |
| 66 | 29 | Edit > Transformations: upper case, lower case, capitals | 2 | 0.5 | 1 | 0.2 | 5.0 | done |
| 67 | 115 | Copy the bare value of a tree row, without key and quotes | 3 | 1 | 1 | 0.6 | 5.0 | done |
| 68 | 132 | Backspace right behind a list marker takes the whole marker away | 6 | 0.5 | 1 | 0.6 | 5.0 | done |
| 69 | 162 | Heading key pressed again gives a plain line back | 4 | 0.5 | 1 | 0.4 | 5.0 | done (was there already) |
| 70 | 191 | Outline row under the pointer shows the full title when it is cut | 4 | 0.25 | 1 | 0.2 | 5.0 | done (was there already) |
| 71 | 199 | Status line shows Read Only for a file without write rights, before the first edit | 3 | 1 | 1 | 0.6 | 5.0 | done |
| 72 | 281 | Find bar remembers its text when it is closed and opened | 4 | 0.25 | 1 | 0.2 | 5.0 | done (was there already) |
| 73 | 332 | The question before unsaved text goes away names the file | 3 | 0.5 | 1 | 0.3 | 5.0 | done |
| 74 | 431 | Window resize and full screen: the line on top stays on top | 5 | 0.5 | 1 | 0.5 | 5.0 | done |
| 75 | 432 | Replace field: Return replaces this match and goes to the next, Tab goes to the find field | 3 | 0.5 | 1 | 0.3 | 5.0 | done |
| 76 | 433 | Replace All keeps the caret in its words and the place on screen | 3 | 0.5 | 1 | 0.3 | 5.0 | done |
| 77 | 453 | Outline: the row of the caret is in view when the outline opens | 3 | 0.5 | 1 | 0.3 | 5.0 | done |
| 78 | 579 | Outline: setext and # headings look the same | 2 | 0.25 | 1 | 0.1 | 5.0 | done (was there already) |
| 79 | 607 | Drag the small icon in the title bar gives the file to another app | 2 | 0.25 | 1 | 0.1 | 5.0 | done (was there already) |
| 80 | 661 | Window menu and Mission Control show the heading of a new document | 2 | 0.25 | 1 | 0.1 | 5.0 | done |
| 81 | 722 | Save: no .medit file stays behind after an error | 1 | 0.5 | 1 | 0.1 | 5.0 | done (was there already) |
| 82 | 738 | Delete Line pressed many times is one undo step per line, never more | 2 | 0.25 | 1 | 0.1 | 5.0 | done (was there already) |
| 83 | 739 | Backspace at the start of a line behind an empty line takes the empty line, never the words | 2 | 0.25 | 1 | 0.1 | 5.0 | done (was there already) |
| 84 | 750 | Left and Right arrow on a selection made by Find go to its two ends | 2 | 0.25 | 1 | 0.1 | 5.0 | done (was there already) |
| 85 | 763 | A pasted address over the words of a heading keeps the heading in the outline | 2 | 0.25 | 1 | 0.1 | 5.0 | done (was there already) |
| 86 | 779 | Table view: the file ends without a line end and the last row is still there: a test | 1 | 0.5 | 1 | 0.1 | 5.0 | done (was there already) |
| 87 | 797 | List: Return on an item that is only a link or an image goes on with a new item | 2 | 0.25 | 1 | 0.1 | 5.0 | done (was there already) |
| 88 | 817 | Outline: a drag of the divider does not move the line on top of the text | 2 | 0.25 | 1 | 0.1 | 5.0 | done (was there already) |
| 89 | 827 | Window: the text column stays in the middle when the outline is hidden in full screen | 2 | 0.25 | 1 | 0.1 | 5.0 | done (was there already) |
| 90 | 834 | Control+K in an item takes the words and leaves the line end | 2 | 0.25 | 1 | 0.1 | 5.0 | done (was there already) |
| 91 | 837 | Backspace at the first word of a wrapped item works as on a short one | 2 | 0.25 | 1 | 0.1 | 5.0 | done (was there already) |
| 92 | 843 | Paste of a to-do list into an empty bullet keeps the boxes | 2 | 0.25 | 1 | 0.1 | 5.0 | done (was there already) |
| 93 | 846 | Paste of lines into a heading keeps only the first one in the heading | 2 | 0.25 | 1 | 0.1 | 5.0 | done (was there already) |
| 94 | 852 | Paste into Go to Line takes a whole line of grep output | 1 | 0.5 | 1 | 0.1 | 5.0 | done |
| 95 | 871 | Selection: Cmd+Shift+Up and Down reach the ends of a long text at once | 2 | 0.25 | 1 | 0.1 | 5.0 | done (was there already) |
| 96 | 879 | Lists: bullets of nested levels keep the sign that the list has | 2 | 0.25 | 1 | 0.1 | 5.0 | done (was there already) |
| 97 | 887 | Quotes: Return at the end of the last line of a pasted quote goes on with its mark | 2 | 0.25 | 1 | 0.1 | 5.0 | done (was there already) |
| 98 | 906 | Find: Escape puts the caret at the match, not at the place before the search | 2 | 0.25 | 1 | 0.1 | 5.0 | done (was there already) |
| 99 | 908 | Find: the bar says 0 of 0 never, it says Not found | 2 | 0.25 | 1 | 0.1 | 5.0 | done (was there already) |
| 100 | 913 | Outline: the arrow keys show the heading in the text while they move | 2 | 0.25 | 1 | 0.1 | 5.0 | done (was there already) |
| 101 | 922 | Files: the Dock menu of the app has the last files | 2 | 0.25 | 1 | 0.1 | 5.0 | done (was there already) |
| 102 | 928 | Speed: a paste of 10,000 lines into a quote is one edit and one parse | 1 | 0.5 | 1 | 0.1 | 5.0 | done |
| 103 | 2 | Tab and Shift+Tab indent and outdent list items and selected lines | 7 | 1 | 1 | 1.5 | 4.7 | done |
| 104 | 40 | Find count shows the current match: 3 of 17 | 7 | 0.5 | 1 | 0.8 | 4.4 | done (was there already) |
| 105 | 56 | Outline width and state remembered | 7 | 0.5 | 1 | 0.8 | 4.4 | done |
| 106 | 103 | Return on an empty nested item goes out one level first | 5 | 0.5 | 1 | 0.6 | 4.2 | done |
| 107 | 161 | Bold on a caret with no selection takes the word around it | 5 | 0.5 | 1 | 0.6 | 4.2 | done |
| 108 | 10 | Go to Line with Cmd+L | 4 | 1 | 1 | 1 | 4.0 | done |
| 109 | 32 | Delete Line | 4 | 0.5 | 1 | 0.5 | 4.0 | done |
| 110 | 113 | Tree: caret in the source goes to the row that was selected | 4 | 1 | 0.8 | 0.8 | 4.0 | done |
| 111 | 192 | Outline keeps the heading of the caret in view | 5 | 0.5 | 0.8 | 0.5 | 4.0 | done (was there already) |
| 112 | 302 | Recent files show the folder if two names are the same | 4 | 0.5 | 1 | 0.5 | 4.0 | done |
| 113 | 454 | Outline: a click on the row that is selected goes to its heading again | 3 | 0.5 | 0.8 | 0.3 | 4.0 | done (was there already) |
| 114 | 460 | Divider between outline and text is easy to catch: 8 points wide for the mouse | 3 | 0.5 | 0.8 | 0.3 | 4.0 | done |
| 115 | 477 | Tree: left key on a closed row goes to its parent | 3 | 0.5 | 0.8 | 0.3 | 4.0 | done (was there already) |
| 116 | 563 | Find: Cmd+Return selects the match and closes the bar | 3 | 0.5 | 0.8 | 0.3 | 4.0 | done |
| 117 | 584 | Heading keys keep the caret at its letter | 3 | 0.5 | 0.8 | 0.3 | 4.0 | done (was there already) |
| 118 | 586 | Return in front of a heading puts an empty line above and keeps the heading whole | 3 | 0.5 | 0.8 | 0.3 | 4.0 | done (was there already) |
| 119 | 608 | Save: when the disk is full the text stays edited and the note says why | 1 | 2 | 0.8 | 0.4 | 4.0 | done (was there already) |
| 120 | 621 | Start time stays under 100 ms: a test that says so | 5 | 0.5 | 0.8 | 0.5 | 4.0 | open |
| 121 | 653 | Find in the text goes on when Cmd+G is pressed from the outline | 2 | 0.5 | 0.8 | 0.2 | 4.0 | done (was there already) |
| 122 | 678 | Heading: Backspace right behind # and a blank takes the marks away | 3 | 0.5 | 0.8 | 0.3 | 4.0 | done |
| 123 | 683 | Quote: Cmd+Quote on an empty line starts a quote and keeps the caret behind the mark | 2 | 0.5 | 0.8 | 0.2 | 4.0 | done (was there already) |
| 124 | 729 | Delete Line keeps the caret in its column, like the original | 3 | 0.5 | 0.8 | 0.3 | 4.0 | done |
| 125 | 789 | Heading: Backspace behind the marks of an empty heading takes only one character, so that the level can be typed again | 2 | 0.25 | 0.8 | 0.1 | 4.0 | done |
| 126 | 823 | Status line: digits of one width, so that the text does not shake while typing | 4 | 0.25 | 0.8 | 0.2 | 4.0 | done (was there already) |
| 127 | 830 | Control+A goes to the first word of an item, a second time to the start of the line | 2 | 0.5 | 0.8 | 0.2 | 4.0 | open |
| 128 | 868 | Status line: the number of selected lines when more than one is selected | 3 | 0.5 | 0.8 | 0.3 | 4.0 | open |
| 129 | 27 | Window menu lists the window, Services menu works | 3 | 0.25 | 1 | 0.2 | 3.8 | done |
| 130 | 55 | Keep Window on Top | 3 | 0.5 | 1 | 0.4 | 3.8 | done |
| 131 | 303 | Recent files that are gone are left out of the menu | 3 | 0.5 | 1 | 0.4 | 3.8 | done |
| 132 | 483 | Tree: empty objects and lists have no triangle | 3 | 0.25 | 1 | 0.2 | 3.8 | done (was there already) |
| 133 | 510 | Heading key on an empty line gives the marks and waits for words | 3 | 0.25 | 1 | 0.2 | 3.8 | done (was there already) |
| 134 | 15 | Caret and scroll come back when a file opens again | 7 | 1 | 0.8 | 1.5 | 3.7 | done |
| 135 | 18 | Move Line Up and Down | 5 | 1 | 1 | 1.5 | 3.3 | done |
| 136 | 31 | Duplicate Line | 4 | 0.5 | 1 | 0.6 | 3.3 | done |
| 137 | 46 | Cmd+Option+Up and Down go to the previous and next heading | 4 | 0.5 | 1 | 0.6 | 3.3 | done |
| 138 | 81 | Insert code block command | 4 | 0.5 | 1 | 0.6 | 3.3 | done |
| 139 | 136 | Double-space gives no full stop: two spaces at a line end are a line break in Markdown | 4 | 1 | 0.5 | 0.6 | 3.3 | open (did not happen in a test with macOS 26; look again on a report) |
| 140 | 232 | Pinch on the trackpad changes the text size | 4 | 0.5 | 1 | 0.6 | 3.3 | done |
| 141 | 240 | Format commands trim blanks at the ends of the selected words | 5 | 0.5 | 0.8 | 0.6 | 3.3 | done |
| 142 | 246 | Edit the address of the link at the caret: Cmd+K selects it | 4 | 0.5 | 1 | 0.6 | 3.3 | done |
| 143 | 292 | Save As adds .md if the user types no ending | 4 | 0.5 | 1 | 0.6 | 3.3 | open (the panel asks before it writes over a file; the added ending must ask too) |
| 144 | 499 | Paste of text with CR line ends gives plain line ends | 2 | 0.5 | 1 | 0.3 | 3.3 | done (was there already) |
| 145 | 625 | Battery: no timer runs when the window is not used | 5 | 0.25 | 0.8 | 0.3 | 3.3 | done (was there already) |
| 146 | 121 | Go back to the place before a jump (heading, link, line) | 4 | 1 | 0.8 | 1 | 3.2 | done |
| 147 | 467 | Scroll place of the text survives Reader View and back in one key | 4 | 0.5 | 0.8 | 0.5 | 3.2 | done (was there already) |
| 148 | 614 | Reload of a file that another program writes in steps waits for the last step | 2 | 1 | 0.8 | 0.5 | 3.2 | open |
| 149 | 755 | A double click on a word leaves the ** and ` round it out of the selection | 4 | 0.5 | 0.8 | 0.5 | 3.2 | open |
| 150 | 22 | Last line can scroll up to the middle of the window | 6 | 0.5 | 0.8 | 0.8 | 3.0 | open (an inset in AppKit keeps the caret in the middle for good; needs another way) |
| 151 | 38 | Replace and Replace All | 6 | 2 | 1 | 4 | 3.0 | done |
| 152 | 66 | Edited dot and title stay right after undo to the saved text | 6 | 0.25 | 1 | 0.5 | 3.0 | done (was there already) |
| 153 | 80 | Insert image command | 3 | 0.5 | 1 | 0.5 | 3.0 | done |
| 154 | 110 | Copy Path of Node: jq style for JSON, XPath style for XML and HTML | 3 | 1 | 1 | 1 | 3.0 | done |
| 155 | 203 | Duplicate the document as an untitled copy | 3 | 0.5 | 1 | 0.5 | 3.0 | open |
| 156 | 244 | Link command with an address selected puts it in the address place | 3 | 0.5 | 1 | 0.5 | 3.0 | done (was there already) |
| 157 | 282 | Find bar: clear button and Cmd+A work as in other apps | 3 | 0.25 | 0.8 | 0.2 | 3.0 | done (was there already) |
| 158 | 291 | Save As changes the kind by the name and keeps the caret place | 3 | 0.5 | 0.8 | 0.4 | 3.0 | done (was there already) |
| 159 | 306 | Window title has the first heading for a new document | 3 | 0.5 | 0.8 | 0.4 | 3.0 | done |
| 160 | 359 | Text that was found stays selected after Escape | 3 | 0.5 | 1 | 0.5 | 3.0 | done (was there already) |
| 161 | 540 | Backspace between empty ** ** or a backtick pair takes both sides away | 3 | 0.5 | 0.8 | 0.4 | 3.0 | done |
| 162 | 559 | Find: a match behind the end wraps with a small sign, so that the reader knows | 3 | 0.5 | 0.8 | 0.4 | 3.0 | done |
| 163 | 593 | Quote: Return twice leaves one empty line, not a line with > alone | 3 | 0.5 | 0.8 | 0.4 | 3.0 | done (was there already) |
| 164 | 743 | Cmd+Backspace in an item takes the words and leaves the marker, a second one takes the marker | 3 | 0.5 | 0.8 | 0.4 | 3.0 | done |
| 165 | 820 | Status line: a click on Ln and Col opens Go to Line | 3 | 0.5 | 0.8 | 0.4 | 3.0 | done |
| 166 | 829 | Cmd+Shift+Left in an item selects up to its first word, not the marker | 3 | 0.5 | 0.8 | 0.4 | 3.0 | open |
| 167 | 884 | To-do: Cmd+Return on a bullet gives it a box | 3 | 0.5 | 0.8 | 0.4 | 3.0 | open |
| 168 | 21 | Cmd+click opens a link | 7 | 1 | 0.8 | 2 | 2.8 | done |
| 169 | 90 | CSV: copy selected rows | 5 | 1 | 0.8 | 1.5 | 2.7 | done (was there already) |
| 170 | 101 | Reload also while the window is not active, by a file watch | 4 | 1 | 1 | 1.5 | 2.7 | open |
| 171 | 177 | Find text is shared with other apps through the find pasteboard | 4 | 0.5 | 0.8 | 0.6 | 2.7 | open |
| 172 | 179 | Find goes on from the place on screen, not from an old caret far away | 4 | 0.5 | 0.8 | 0.6 | 2.7 | done |
| 173 | 237 | Undo scrolls to the place that changed | 4 | 0.5 | 0.8 | 0.6 | 2.7 | done (was there already) |
| 174 | 396 | Status line keeps its width while numbers change: digits of one width | 4 | 0.25 | 0.8 | 0.3 | 2.7 | done (was there already) |
| 175 | 497 | Tab with words selected in one line does not replace them | 2 | 0.5 | 0.8 | 0.3 | 2.7 | done |
| 176 | 513 | Quote key on a line in a quote takes one level away | 2 | 0.5 | 0.8 | 0.3 | 2.7 | done (was there already) |
| 177 | 533 | Copy the place of the caret as name:line:column | 2 | 0.5 | 0.8 | 0.3 | 2.7 | open |
| 178 | 543 | A typed ~ round selected words, twice, strikes them through | 2 | 0.5 | 0.8 | 0.3 | 2.7 | done |
| 179 | 550 | A pasted mail address over words makes a mailto: link | 2 | 0.5 | 0.8 | 0.3 | 2.7 | done |
| 180 | 594 | Quote of the selection keeps empty lines in it as > lines | 2 | 0.5 | 0.8 | 0.3 | 2.7 | open |
| 181 | 618 | First start: an empty text with a hint line in the status line, no welcome window | 2 | 0.5 | 0.8 | 0.3 | 2.7 | open |
| 182 | 682 | Quote: Backspace at its start takes one level away | 2 | 0.5 | 0.8 | 0.3 | 2.7 | done |
| 183 | 708 | Table view: Cmd+A and Cmd+C copy the whole table with its titles | 2 | 0.5 | 0.8 | 0.3 | 2.7 | done |
| 184 | 710 | Tree: typed letters go to the next key that starts with them | 2 | 0.5 | 0.8 | 0.3 | 2.7 | open |
| 185 | 725 | Close with Cmd+W asks as Quit does, and leaves the app with no window that cannot come back | 2 | 0.5 | 0.8 | 0.3 | 2.7 | done (was there already) |
| 186 | 732 | Select Line a second time adds the line below | 2 | 0.5 | 0.8 | 0.3 | 2.7 | open |
| 187 | 736 | Join Lines on a selection of several lines joins them all | 2 | 0.5 | 0.8 | 0.3 | 2.7 | open |
| 188 | 741 | Option+Backspace behind a list marker takes the marker and no word of the line above | 2 | 0.5 | 0.8 | 0.3 | 2.7 | done |
| 189 | 766 | Paste with Option+Shift+Cmd+V never makes a link | 2 | 0.5 | 0.8 | 0.3 | 2.7 | open |
| 190 | 851 | Paste into the find field takes only the first line | 2 | 0.5 | 0.8 | 0.3 | 2.7 | open |
| 191 | 916 | Reader: Escape goes back to the source when no find bar is open | 2 | 0.5 | 0.8 | 0.3 | 2.7 | open |
| 192 | 24 | Beep or show at once when find has no match | 5 | 0.25 | 0.8 | 0.4 | 2.5 | done (was there already) |
| 193 | 28 | Edit menu: Delete, Paste with no style, Speech | 3 | 0.25 | 1 | 0.3 | 2.5 | open |
| 194 | 57 | Last file opens again at start | 5 | 1 | 0.5 | 1 | 2.5 | open |
| 195 | 108 | Children of a list item move with it on Tab and Shift+Tab | 4 | 0.5 | 1 | 0.8 | 2.5 | done |
| 196 | 109 | Status line shows the path of the selected tree row | 4 | 0.5 | 1 | 0.8 | 2.5 | done |
| 197 | 143 | Paste as Code Block command, with a fence that fits | 3 | 0.5 | 1 | 0.6 | 2.5 | open |
| 198 | 144 | Copy the code of the block at the caret, without the fences | 3 | 0.5 | 1 | 0.6 | 2.5 | open |
| 199 | 154 | Three backticks and Return put the closing fence below | 5 | 0.5 | 0.8 | 0.8 | 2.5 | open |
| 200 | 185 | Go to Line takes line:column and also +5 and -5 | 2 | 0.5 | 1 | 0.4 | 2.5 | done |
| 201 | 186 | Go to Line shows the line now and the last line as a hint | 3 | 0.25 | 1 | 0.3 | 2.5 | done |
| 202 | 230 | Spelling menu: Show Spelling and Grammar, Check Document Now | 2 | 0.25 | 1 | 0.2 | 2.5 | open |
| 203 | 234 | Writing Tools of macOS give plain text back, never rich text | 3 | 1 | 0.5 | 0.6 | 2.5 | open |
| 204 | 249 | Copy the address of the link at the caret | 2 | 0.5 | 1 | 0.4 | 2.5 | open |
| 205 | 313 | Reader view: Cmd+Plus and Minus zoom the page | 4 | 0.5 | 1 | 0.8 | 2.5 | done |
| 206 | 498 | Shift+Tab on a line with no margin says nothing and does nothing | 2 | 0.25 | 1 | 0.2 | 2.5 | open |
| 207 | 727 | Self-test never leaves a window on the screen of the user | 1 | 0.25 | 1 | 0.1 | 2.5 | done (was there already) |
| 208 | 758 | Shift+click behind a search extends the selection from the match | 1 | 0.25 | 1 | 0.1 | 2.5 | done (was there already) |
| 209 | 781 | Table view: a click on the empty part below the rows clears the selection | 1 | 0.25 | 1 | 0.1 | 2.5 | done (was there already) |
| 210 | 783 | Table view: titles that are there twice get no number, they stay as in the file | 1 | 0.25 | 1 | 0.1 | 2.5 | done (was there already) |
| 211 | 794 | Quote: marks without a blank such as >word get the look of a quote too | 1 | 0.25 | 1 | 0.1 | 2.5 | done (was there already) |
| 212 | 801 | To-do: copy of a done item to plain text keeps the box | 1 | 0.25 | 1 | 0.1 | 2.5 | done (was there already) |
| 213 | 803 | Code block: Shift+Tab on its first line does not touch the fence | 1 | 0.25 | 1 | 0.1 | 2.5 | done (was there already) |
| 214 | 806 | Bold: a word with an apostrophe such as don't is one word | 3 | 0.25 | 1 | 0.3 | 2.5 | open |
| 215 | 814 | Find: the bar does not come back when the window is made small and big again | 1 | 0.25 | 1 | 0.1 | 2.5 | done (was there already) |
| 216 | 815 | Replace: an address that is replaced in all links is one undo step | 1 | 0.25 | 1 | 0.1 | 2.5 | done (was there already) |
| 217 | 857 | Go to Line: the text from the clipboard is never read before the user pastes it | 1 | 0.25 | 1 | 0.1 | 2.5 | done (was there already) |
| 218 | 876 | Selection: Option+drag selects a block of columns | 1 | 0.25 | 1 | 0.1 | 2.5 | done (was there already) |
| 219 | 880 | Lists: a number typed after Return in place of the next one is kept | 1 | 0.25 | 1 | 0.1 | 2.5 | done (was there already) |
| 220 | 58 | Unsaved text comes back after a crash | 6 | 3 | 0.8 | 6 | 2.4 | open |
| 221 | 153 | Return at the start of an item puts an empty item above | 3 | 0.5 | 0.8 | 0.5 | 2.4 | open |
| 222 | 187 | Command line: medit file.md:120 opens at that line | 3 | 1 | 0.8 | 1 | 2.4 | open |
| 223 | 189 | Command line: a name that is not there opens as a new document with that name | 3 | 1 | 0.8 | 1 | 2.4 | open |
| 224 | 200 | Save on a file without write rights offers Save As at once | 3 | 1 | 0.8 | 1 | 2.4 | open |
| 225 | 336 | A typed * or _ round a selection leaves a blank at its end outside | 3 | 0.5 | 0.8 | 0.5 | 2.4 | done |
| 226 | 337 | Paste of an address over words with a blank at the end leaves the blank outside the link | 3 | 0.5 | 0.8 | 0.5 | 2.4 | done |
| 227 | 338 | Cmd+K on words with a blank at the end leaves the blank outside the link | 3 | 0.5 | 0.8 | 0.5 | 2.4 | done |
| 228 | 383 | Bullet command leaves empty lines alone | 3 | 0.5 | 0.8 | 0.5 | 2.4 | open |
| 229 | 390 | To-do command on a list with bullets adds only the boxes | 3 | 0.5 | 0.8 | 0.5 | 2.4 | open |
| 230 | 445 | Go Back leads to the last edit if there was no jump | 3 | 0.5 | 0.8 | 0.5 | 2.4 | done |
| 231 | 492 | Typed - [] becomes - [ ] at the blank | 3 | 0.5 | 0.8 | 0.5 | 2.4 | open |
| 232 | 503 | Paste keeps the caret line on screen when the text is longer than the window | 3 | 0.5 | 0.8 | 0.5 | 2.4 | open |
| 233 | 508 | Bold key inside of ** ** with nothing typed yet takes the marks away | 3 | 0.5 | 0.8 | 0.5 | 2.4 | done |
| 234 | 517 | Link words and address: only the words have the link colour | 3 | 0.5 | 0.8 | 0.5 | 2.4 | open |
| 235 | 768 | Paste of a list into an empty item takes the place of its marker, so none is there twice | 3 | 0.5 | 0.8 | 0.5 | 2.4 | done |
| 236 | 770 | Paste into a quote puts > in front of each new line | 3 | 0.5 | 0.8 | 0.5 | 2.4 | done |
| 237 | 839 | Paste of lines into an item puts them under its words with its margin | 3 | 0.5 | 0.8 | 0.5 | 2.4 | open |
| 238 | 36 | Match Case switch in find | 5 | 0.5 | 1 | 1.2 | 2.1 | open |
| 239 | 93 | JSON and XML: write the tidy text into the source, one undo step | 4 | 1 | 0.8 | 1.5 | 2.1 | open |
| 240 | 105 | Text size works in the table and the page too | 4 | 1 | 0.8 | 1.5 | 2.1 | open (the page has it, see 313; table and tree not yet) |
| 241 | 202 | File renamed in Finder while open: window follows the new name | 4 | 1 | 0.8 | 1.5 | 2.1 | open |
| 242 | 54 | Light, dark or system look, as a menu | 4 | 0.5 | 1 | 1 | 2.0 | open |
| 243 | 63 | Drop a file on the window opens it | 5 | 0.5 | 0.8 | 1 | 2.0 | open |
| 244 | 73 | Reading time in the tooltip | 3 | 0.25 | 0.8 | 0.3 | 2.0 | done |
| 245 | 94 | JSON: place of the error in the status line, click goes there | 5 | 1 | 0.8 | 2 | 2.0 | open |
| 246 | 114 | Tree opens at the part that holds the caret | 4 | 0.5 | 0.8 | 0.8 | 2.0 | done |
| 247 | 122 | Copy a link to the heading at the caret, as #name | 2 | 0.5 | 1 | 0.5 | 2.0 | open |
| 248 | 123 | Table of contents: insert a list of links to the headings | 3 | 1 | 0.8 | 1.2 | 2.0 | open |
| 249 | 137 | Pasted text loses its zero-width characters | 3 | 0.5 | 0.8 | 0.6 | 2.0 | open |
| 250 | 149 | Cmd+Left in an item goes to the text first, then to the marker | 4 | 0.5 | 0.8 | 0.8 | 2.0 | done |
| 251 | 150 | Delete at the end of an item takes the marker of the next one too | 4 | 0.5 | 0.8 | 0.8 | 2.0 | open |
| 252 | 166 | Status line counts to-dos: 3 of 7 done, in the tooltip | 3 | 0.5 | 0.8 | 0.6 | 2.0 | open |
| 253 | 175 | Straight quote marks from curly ones, for the selection | 2 | 0.5 | 1 | 0.5 | 2.0 | open |
| 254 | 178 | Find opens with the last search text after a start | 3 | 0.25 | 0.8 | 0.3 | 2.0 | open |
| 255 | 210 | New document from the clipboard | 2 | 0.5 | 1 | 0.5 | 2.0 | open |
| 256 | 214 | Link to a file that is not there: the beep says why | 2 | 0.5 | 0.8 | 0.4 | 2.0 | open |
| 257 | 233 | Title bar shows the folder of the file under its name | 4 | 0.25 | 0.8 | 0.4 | 2.0 | open |
| 258 | 247 | Paste an address over a selected address in a link replaces only the address | 2 | 0.5 | 0.8 | 0.4 | 2.0 | open |
| 259 | 250 | Right click on a link: Open Link, Copy Address | 4 | 0.5 | 1 | 1 | 2.0 | open |
| 260 | 266 | Done to-dos are shown in a quiet colour | 4 | 0.5 | 0.8 | 0.8 | 2.0 | open |
| 261 | 307 | Window opens at a readable width on a wide screen the first time | 3 | 0.25 | 0.8 | 0.3 | 2.0 | open |
| 262 | 310 | Help menu with the list of keys | 4 | 0.5 | 1 | 1 | 2.0 | open |
| 263 | 314 | Reader view: Space and Shift+Space scroll a page | 3 | 0.25 | 0.8 | 0.3 | 2.0 | open |
| 264 | 347 | Open Recent leaves out the file that is open now | 3 | 0.25 | 0.8 | 0.3 | 2.0 | open |
| 265 | 423 | New document takes the folder of the last one for its first save | 3 | 0.25 | 0.8 | 0.3 | 2.0 | open |
| 266 | 446 | Go Back shows the line for a moment, like a match of Find | 3 | 0.25 | 0.8 | 0.3 | 2.0 | open |
| 267 | 458 | Outline says No headings when the text has none | 3 | 0.25 | 0.8 | 0.3 | 2.0 | done (was there already) |
| 268 | 461 | New window size stays inside the screen when a display goes away | 2 | 1 | 0.5 | 0.5 | 2.0 | open |
| 269 | 465 | Text keeps its place when the text size changes twice in a row | 3 | 0.25 | 0.8 | 0.3 | 2.0 | open |
| 270 | 481 | Tree: true, false and null have a colour of their own | 3 | 0.25 | 0.8 | 0.3 | 2.0 | open |
| 271 | 522 | Save As keeps the first name in the field and selects it without the ending | 3 | 0.25 | 0.8 | 0.3 | 2.0 | open |
| 272 | 529 | Go to Line: a pasted name:120:5 from a compiler or grep goes to line 120 | 2 | 0.5 | 0.8 | 0.4 | 2.0 | done |
| 273 | 534 | Page zoom steps are those of Safari: 110, 125, 150, 175, 200 | 2 | 0.25 | 0.8 | 0.2 | 2.0 | open |
| 274 | 541 | Typed closing mark behind words that Bold opened steps over it | 3 | 0.5 | 0.8 | 0.6 | 2.0 | open |
| 275 | 567 | Replace row: the button All says how many it will change | 2 | 0.5 | 0.8 | 0.4 | 2.0 | open |
| 276 | 576 | Outline row of the caret has the accent colour also when the text has the focus | 3 | 0.25 | 0.8 | 0.3 | 2.0 | open |
| 277 | 578 | Outline: a heading of only a link shows the words, not the address | 2 | 0.5 | 0.8 | 0.4 | 2.0 | open |
| 278 | 581 | Outline: drag its divider to the edge hides it | 3 | 0.25 | 0.8 | 0.3 | 2.0 | open |
| 279 | 589 | To-do: the box has a click area as wide as its three characters and one more | 2 | 0.25 | 0.8 | 0.2 | 2.0 | open |
| 280 | 592 | A line of dashes typed under a word asks nothing and shows at once that it is a heading | 2 | 0.25 | 0.8 | 0.2 | 2.0 | open |
| 281 | 610 | Save of a new document with Cmd+S puts the name in the field without its ending selected | 3 | 0.25 | 0.8 | 0.3 | 2.0 | open |
| 282 | 615 | A file that became empty on the disk asks before the window shows nothing | 1 | 1 | 0.8 | 0.4 | 2.0 | open |
| 283 | 630 | Backspace in an empty link [ ]( ) takes the whole link away | 2 | 0.5 | 0.8 | 0.4 | 2.0 | open |
| 284 | 631 | Delete forward in empty marks takes both sides, like Backspace | 1 | 0.5 | 0.8 | 0.2 | 2.0 | open |
| 285 | 646 | Find: a beep-free sign when the only match is the one on screen | 2 | 0.25 | 0.8 | 0.2 | 2.0 | open |
| 286 | 656 | Replace: a sign shows that Return went over the end of the text | 1 | 0.25 | 0.8 | 0.1 | 2.0 | done |
| 287 | 662 | Save As field follows the heading when the panel opens a second time | 1 | 0.25 | 0.8 | 0.1 | 2.0 | done (was there already) |
| 288 | 684 | Code block: Backspace on an empty block takes both fences away | 2 | 0.5 | 0.8 | 0.4 | 2.0 | open |
| 289 | 687 | Code block: Tab on selected lines moves them by the margin of the block | 2 | 0.5 | 0.8 | 0.4 | 2.0 | open |
| 290 | 691 | Rule: --- typed right under text gets an empty line in front by the command | 1 | 0.25 | 0.8 | 0.1 | 2.0 | done (was there already) |
| 291 | 692 | Caret after an undo of a paste stands where the paste began | 3 | 0.25 | 0.8 | 0.3 | 2.0 | open |
| 292 | 693 | Caret is never left between the two halves of an emoji by a command: a test for all commands | 2 | 0.5 | 0.8 | 0.4 | 2.0 | open |
| 293 | 696 | Text size: Cmd+0 on the normal size does nothing and makes no beep | 1 | 0.25 | 0.8 | 0.1 | 2.0 | done (was there already) |
| 294 | 702 | Outline: Tab from the outline goes to the text | 2 | 0.25 | 0.8 | 0.2 | 2.0 | open |
| 295 | 704 | Status line: the path is cut in the middle, name and first folder stay | 2 | 0.25 | 0.8 | 0.2 | 2.0 | open |
| 296 | 711 | Tree: Cmd+Up goes to the parent of the row | 2 | 0.25 | 0.8 | 0.2 | 2.0 | open |
| 297 | 713 | Tree: Return opens and closes the row | 2 | 0.25 | 0.8 | 0.2 | 2.0 | open |
| 298 | 715 | XML: a wrong end tag is named with its line in the note | 2 | 0.5 | 0.8 | 0.4 | 2.0 | open |
| 299 | 719 | HTML page: the pointer over a link shows its address in the status line | 3 | 0.5 | 0.8 | 0.6 | 2.0 | open |
| 300 | 720 | Save: a second Cmd+S while the first one runs is not lost | 1 | 0.5 | 0.8 | 0.2 | 2.0 | open |
| 301 | 735 | Join Lines takes the marker of the second item, quote or heading away | 2 | 0.5 | 0.8 | 0.4 | 2.0 | open |
| 302 | 740 | Backspace behind the margin of indented code goes back one step, not one blank | 2 | 0.5 | 0.8 | 0.4 | 2.0 | open |
| 303 | 744 | Forward Delete at the end of a quoted line takes the > of the next line too | 2 | 0.5 | 0.8 | 0.4 | 2.0 | open |
| 304 | 745 | Backspace on the second line of an item joins it with the first, without its margin | 2 | 0.5 | 0.8 | 0.4 | 2.0 | open |
| 305 | 754 | A click in the empty margin at the left selects nothing and puts the caret at the line start | 3 | 0.25 | 0.8 | 0.3 | 2.0 | open |
| 306 | 762 | A pasted bare host such as x.io/page over words asks for nothing and stays a plain paste | 1 | 0.25 | 0.8 | 0.1 | 2.0 | done (was there already) |
| 307 | 833 | Cmd+Backspace on a heading leaves the # marks | 2 | 0.25 | 0.8 | 0.2 | 2.0 | open |
| 308 | 841 | Paste of a list with a margin into an empty item drops the margin that its lines share | 2 | 0.5 | 0.8 | 0.4 | 2.0 | open |
| 309 | 853 | Paste of a text with a BOM in front drops it | 1 | 0.5 | 0.8 | 0.2 | 2.0 | open |
| 310 | 860 | Go to Line: L12 and #L12 from a web address of a repository work | 1 | 0.5 | 0.8 | 0.2 | 2.0 | open |
| 311 | 861 | Go to Line: 12-20 selects those lines | 2 | 0.5 | 0.8 | 0.4 | 2.0 | open |
| 312 | 863 | Status line: the pointer is a hand over the line number | 2 | 0.25 | 0.8 | 0.2 | 2.0 | open |
| 313 | 892 | Links: Cmd+K with the caret in a bare address makes a link of the whole address | 2 | 0.5 | 0.8 | 0.4 | 2.0 | open |
| 314 | 914 | Outline: rows cut at the end show all in a tooltip | 3 | 0.25 | 0.8 | 0.3 | 2.0 | open |
| 315 | 85 | Heading level up and down with keys | 3 | 0.5 | 1 | 0.8 | 1.9 | open |
| 316 | 125 | Clear formatting of the selected words | 3 | 0.5 | 1 | 0.8 | 1.9 | open |
| 317 | 261 | Wrapped lines of a list item hang under its text | 7 | 1 | 0.8 | 3 | 1.9 | open |
| 318 | 883 | To-do: Cmd+Return on a plain line makes it a to-do | 3 | 0.5 | 0.5 | 0.4 | 1.9 | open |
| 319 | 82 | Insert horizontal line command | 2 | 0.25 | 1 | 0.3 | 1.7 | done |
| 320 | 127 | Sort the selected lines | 2 | 0.5 | 1 | 0.6 | 1.7 | open |
| 321 | 239 | Bold and Italic show a check mark when the caret is in such words | 4 | 0.25 | 1 | 0.6 | 1.7 | open |
| 322 | 679 | Heading: Return at the start of an empty heading gives plain text | 2 | 0.5 | 0.5 | 0.3 | 1.7 | open (people who write an empty outline first would lose its marks) |
| 323 | 800 | To-do: Backspace right behind the box takes the box first and leaves the bullet | 2 | 0.5 | 0.5 | 0.3 | 1.7 | open |
| 324 | 804 | Code block: the language word gets no spelling mark | 2 | 0.25 | 1 | 0.3 | 1.7 | open |
| 325 | 819 | Outline: the row of the caret stays in view while the text is scrolled by a search | 2 | 0.25 | 1 | 0.3 | 1.7 | open |
| 326 | 64 | Drop an image writes an image link with a relative path | 4 | 1 | 0.8 | 2 | 1.6 | open |
| 327 | 72 | Status line: click on line and column opens Go to Line | 4 | 0.25 | 0.8 | 0.5 | 1.6 | open |
| 328 | 100 | VoiceOver reads heading levels in the outline | 2 | 1 | 0.8 | 1 | 1.6 | open |
| 329 | 106 | Undo goes back over a reload | 3 | 1 | 0.8 | 1.5 | 1.6 | open |
| 330 | 107 | Tab in a list gives the item the number that fits its new level | 4 | 0.5 | 0.8 | 1 | 1.6 | open |
| 331 | 111 | Tree keeps open rows when the file reloads | 3 | 1 | 0.8 | 1.5 | 1.6 | open |
| 332 | 117 | Join lines command | 2 | 0.5 | 0.8 | 0.5 | 1.6 | done |
| 333 | 168 | Move Line takes the nested items of a list item along | 3 | 1 | 0.8 | 1.5 | 1.6 | open |
| 334 | 188 | Command line: open the window and wait, for use as EDITOR in git | 2 | 2 | 0.8 | 2 | 1.6 | open |
| 335 | 201 | Deleted or moved file: the title says so, a save writes it again | 3 | 1 | 0.8 | 1.5 | 1.6 | open |
| 336 | 204 | Rename... in the File menu | 3 | 1 | 0.8 | 1.5 | 1.6 | open |
| 337 | 262 | Wrapped lines of a quote hang under its text | 4 | 0.5 | 0.8 | 1 | 1.6 | open |
| 338 | 289 | Save shows a short tick in the status line | 4 | 0.25 | 0.8 | 0.5 | 1.6 | open |
| 339 | 339 | Double tap with two fingers brings the normal text size back | 2 | 0.5 | 0.8 | 0.5 | 1.6 | open |
| 340 | 343 | Cmd+K twice on a link: first the address, then its words | 2 | 0.5 | 0.8 | 0.5 | 1.6 | open |
| 341 | 352 | Tab key goes from the find field to the text and back | 2 | 0.5 | 0.8 | 0.5 | 1.6 | open |
| 342 | 357 | Find: Cmd+F on a selection of more lines takes the first line only | 2 | 0.5 | 0.8 | 0.5 | 1.6 | open |
| 343 | 361 | Up at the first line goes to its start, Down at the last line to its end | 4 | 0.5 | 0.8 | 1 | 1.6 | open |
| 344 | 379 | Join Lines drops the marker of the item that is joined | 2 | 0.5 | 0.8 | 0.5 | 1.6 | open |
| 345 | 382 | Quote command on a list keeps its levels | 2 | 0.5 | 0.8 | 0.5 | 1.6 | open |
| 346 | 386 | Code block command on a block that is there takes the fences away | 2 | 1 | 0.8 | 1 | 1.6 | open |
| 347 | 397 | Tooltip of the status line counts characters with and without blanks | 2 | 0.5 | 0.8 | 0.5 | 1.6 | open |
| 348 | 406 | Tree: Option+click on a triangle opens all below it | 2 | 0.5 | 0.8 | 0.5 | 1.6 | open |
| 349 | 416 | Log files open at the end, not at the start | 2 | 1 | 0.8 | 1 | 1.6 | open |
| 350 | 420 | Save writes through a symbolic link, the link stays | 2 | 1 | 0.8 | 1 | 1.6 | done (was there already) |
| 351 | 468 | Reader view remembers its choice for each file | 2 | 0.5 | 0.8 | 0.5 | 1.6 | open |
| 352 | 471 | Table view: the source button goes to the line of the selected row | 2 | 1 | 0.8 | 1 | 1.6 | open |
| 353 | 479 | Tree: a list of numbers shows its first values in the closed row | 2 | 0.5 | 0.8 | 0.5 | 1.6 | open |
| 354 | 523 | Save a copy: a second file, the window stays with the first | 2 | 0.5 | 0.8 | 0.5 | 1.6 | open |
| 355 | 524 | Revert to Saved can be undone | 2 | 1 | 0.8 | 1 | 1.6 | open |
| 356 | 555 | Last edit place is kept with the file, so that Cmd+[ works after it opens again | 2 | 0.5 | 0.8 | 0.5 | 1.6 | open |
| 357 | 582 | Outline: Option+click on a row selects the section | 2 | 0.5 | 0.8 | 0.5 | 1.6 | open |
| 358 | 670 | To-do: next open box from any place in the text by a key | 2 | 0.5 | 0.8 | 0.5 | 1.6 | open |
| 359 | 726 | Menu items that cannot work now are grey in each kind of file: a test for all of them | 2 | 0.5 | 0.8 | 0.5 | 1.6 | open |
| 360 | 756 | A double click on an address selects the whole address | 2 | 0.5 | 0.8 | 0.5 | 1.6 | open |
| 361 | 875 | Selection of a whole section with a key | 2 | 0.5 | 0.8 | 0.5 | 1.6 | open |
| 362 | 897 | Links: remove the link and keep its words, as a command | 2 | 0.5 | 0.8 | 0.5 | 1.6 | open |
| 363 | 919 | Print: the source with its colours on white, never on black | 2 | 1 | 0.8 | 1 | 1.6 | open |
| 364 | 74 | Selected lines and bytes in the tooltip | 3 | 0.25 | 0.8 | 0.4 | 1.5 | done (lines and words) |
| 365 | 151 | Cmd+Backspace in an item keeps the marker | 3 | 0.5 | 0.8 | 0.8 | 1.5 | open |
| 366 | 152 | Return in the middle of a heading: the second half is plain text | 3 | 0.25 | 0.8 | 0.4 | 1.5 | open |
| 367 | 198 | Status line shows the heading that holds the caret, in the tooltip | 3 | 0.25 | 0.8 | 0.4 | 1.5 | open |
| 368 | 243 | New bullets use the same mark as the rest of the document | 3 | 0.5 | 0.8 | 0.8 | 1.5 | open |
| 369 | 264 | Tables use the mono font so that columns line up | 3 | 0.5 | 1 | 1 | 1.5 | open |
| 370 | 270 | Comment <!-- --> has the quiet colour in full | 3 | 0.25 | 0.8 | 0.4 | 1.5 | open |
| 371 | 327 | CSV: numbers stand on the right side | 3 | 0.5 | 0.8 | 0.8 | 1.5 | open |
| 372 | 346 | Open Recent is in the menu of the Dock icon too | 3 | 0.5 | 0.5 | 0.5 | 1.5 | open |
| 373 | 391 | Cmd+Return on a plain bullet gives it a box | 3 | 1 | 0.5 | 1 | 1.5 | open |
| 374 | 400 | Outline: rows show the text of a heading without its Markdown marks | 3 | 0.5 | 0.5 | 0.5 | 1.5 | open |
| 375 | 505 | Copy of a whole line with nothing selected: Cmd+C takes the line | 3 | 0.5 | 0.5 | 0.5 | 1.5 | open |
| 376 | 564 | Find: typed words that are not there turn the field red, the last match stays | 3 | 0.25 | 0.8 | 0.4 | 1.5 | open |
| 377 | 698 | Outline: a new heading appears without a jump of the scroll place | 3 | 0.25 | 0.8 | 0.4 | 1.5 | open |
| 378 | 724 | Reload: the status line says Reloaded for a second | 3 | 0.25 | 0.8 | 0.4 | 1.5 | open |
| 379 | 733 | Move Line Up and Down take the items below a list item along | 3 | 0.5 | 0.8 | 0.8 | 1.5 | open |
| 380 | 734 | Move Line in a numbered list keeps the numbers in order | 3 | 0.5 | 0.8 | 0.8 | 1.5 | open |
| 381 | 822 | Status line: numbers have the group sign of the system: 12,400 characters | 3 | 0.25 | 0.8 | 0.4 | 1.5 | open |
| 382 | 88 | Markdown reader view, as rendered page | 7 | 2 | 0.8 | 8 | 1.4 | open |
| 383 | 35 | Numbered list renumbers after an item is added or moved | 5 | 1 | 0.8 | 3 | 1.3 | open |
| 384 | 43 | Quick outline filter: type to find a heading | 5 | 1 | 0.8 | 3 | 1.3 | open |
| 385 | 102 | Reader view keeps its scroll place after a reload | 4 | 1 | 0.5 | 1.5 | 1.3 | open |
| 386 | 112 | Tree: open to a level with Cmd+1 to Cmd+9 | 2 | 0.5 | 0.8 | 0.6 | 1.3 | open |
| 387 | 142 | Paste as Quote command | 2 | 0.5 | 0.8 | 0.6 | 1.3 | open |
| 388 | 224 | Less motion: scroll jumps follow the system choice | 1 | 0.5 | 0.8 | 0.3 | 1.3 | open |
| 389 | 301 | Open the file whose name is at the caret | 2 | 0.5 | 0.8 | 0.6 | 1.3 | open |
| 390 | 328 | CSV: change the separator that was found: comma, semicolon, tab | 2 | 1 | 0.8 | 1.2 | 1.3 | open |
| 391 | 424 | File names with a slash or colon in the first heading give a clean Save As name | 1 | 0.5 | 0.8 | 0.3 | 1.3 | done (was there already) |
| 392 | 435 | Replace: the count says how many are left after each one | 2 | 0.25 | 0.8 | 0.3 | 1.3 | open |
| 393 | 448 | Go to Line keeps the number that was typed last, selected | 2 | 0.25 | 0.8 | 0.3 | 1.3 | open |
| 394 | 470 | Table view: Cmd+Up and Down go to the first and last row | 2 | 0.25 | 0.8 | 0.3 | 1.3 | open |
| 395 | 478 | Tree: Home and End go to the first and last row | 2 | 0.25 | 0.8 | 0.3 | 1.3 | open |
| 396 | 512 | Cmd+Option+0 makes plain text of a heading line | 2 | 0.25 | 0.8 | 0.3 | 1.3 | open |
| 397 | 532 | Go to Line in the table view goes to that row | 2 | 0.5 | 0.8 | 0.6 | 1.3 | open |
| 398 | 577 | Outline: Space on a row shows the heading and keeps the focus in the outline | 2 | 0.25 | 0.8 | 0.3 | 1.3 | open |
| 399 | 613 | Reload keeps the selection when its words are still there | 2 | 0.5 | 0.8 | 0.6 | 1.3 | open |
| 400 | 620 | Check for a new version, only as a menu command that opens the web page | 2 | 0.25 | 0.8 | 0.3 | 1.3 | open |
| 401 | 629 | Backspace in an empty pair of brackets or quote marks that was typed round a selection takes both sides | 2 | 0.25 | 0.8 | 0.3 | 1.3 | open |
| 402 | 644 | Find: Up at the start of the field and Down at its end go to the match before and after | 2 | 0.25 | 0.8 | 0.3 | 1.3 | open |
| 403 | 649 | Find: VoiceOver says "from the top" and not the name of an arrow | 1 | 0.5 | 0.8 | 0.3 | 1.3 | open |
| 404 | 658 | Title of a new plain text without a heading is its first words | 2 | 0.25 | 0.8 | 0.3 | 1.3 | open |
| 405 | 677 | List: Backspace at the start of the first item after a blank line joins only one line | 2 | 0.25 | 0.8 | 0.3 | 1.3 | open |
| 406 | 685 | Code block: Return behind an opening fence with a block below does not add a second end | 1 | 0.5 | 0.8 | 0.3 | 1.3 | open |
| 407 | 688 | Table: Bold in a cell never takes the bar of the next cell | 1 | 0.5 | 0.8 | 0.3 | 1.3 | open |
| 408 | 709 | Table view: typed letters go to the next row that starts with them | 1 | 0.5 | 0.8 | 0.3 | 1.3 | open |
| 409 | 759 | Words picked by a double click and dragged take one blank along, not two | 2 | 0.25 | 0.8 | 0.3 | 1.3 | open |
| 410 | 769 | Paste of # Heading behind an empty # does not give two marks | 2 | 0.25 | 0.8 | 0.3 | 1.3 | open |
| 411 | 776 | Table view: Cmd+Option+C copies the selected rows as a Markdown table | 2 | 0.5 | 0.8 | 0.6 | 1.3 | open |
| 412 | 778 | Table view: the status line says how many rows Cmd+C will take | 2 | 0.25 | 0.8 | 0.3 | 1.3 | open |
| 413 | 788 | Heading: # typed in front of a heading makes it one level deeper without a second blank | 2 | 0.25 | 0.8 | 0.3 | 1.3 | open |
| 414 | 828 | Speed: Backspace asks for the whole text only behind a marker, a test that counts it | 2 | 0.25 | 0.8 | 0.3 | 1.3 | open |
| 415 | 849 | Paste of a file copied in Finder writes a link with a relative path | 2 | 0.5 | 0.8 | 0.6 | 1.3 | open |
| 416 | 855 | Drop of lines on a quote gives them the marks as a paste does | 1 | 0.5 | 0.8 | 0.3 | 1.3 | open |
| 417 | 856 | Undo of a paste selects nothing and shows the place where it was | 2 | 0.25 | 0.8 | 0.3 | 1.3 | open |
| 418 | 862 | Go to Line: the line that was reached blinks for a moment | 2 | 0.25 | 0.8 | 0.3 | 1.3 | open |
| 419 | 864 | Status line: VoiceOver says that the line number can be pressed | 1 | 0.5 | 0.8 | 0.3 | 1.3 | open |
| 420 | 866 | Status line: a click on the path in the tree copies it | 2 | 0.25 | 0.8 | 0.3 | 1.3 | open |
| 421 | 894 | Links: Cmd+click on a footnote mark goes to the note and back | 2 | 0.5 | 0.8 | 0.6 | 1.3 | open |
| 422 | 896 | Links: a link to a heading of another file goes to that heading | 2 | 0.5 | 0.8 | 0.6 | 1.3 | open |
| 423 | 905 | Find: the search text of a selection with a line end is its first line | 2 | 0.25 | 0.8 | 0.3 | 1.3 | open |
| 424 | 912 | Outline: a heading that is deleted leaves the list without a jump | 2 | 0.25 | 0.8 | 0.3 | 1.3 | open |
| 425 | 26 | Print with Cmd+P, always on white | 3 | 1 | 0.8 | 2 | 1.2 | open |
| 426 | 30 | Delete spaces at line ends, as a command | 3 | 0.5 | 0.8 | 1 | 1.2 | open |
| 427 | 69 | Change line ends from the status line: LF, CRLF | 3 | 0.5 | 1 | 1.2 | 1.2 | open |
| 428 | 76 | Insert table command | 3 | 0.5 | 0.8 | 1 | 1.2 | open |
| 429 | 91 | CSV: column width by double click | 3 | 0.5 | 0.8 | 1 | 1.2 | open |
| 430 | 92 | JSON: copy the path of the key at the caret | 3 | 1 | 0.8 | 2 | 1.2 | open |
| 431 | 138 | Paste a list into a list item: the marker is not there twice | 3 | 0.5 | 0.8 | 1 | 1.2 | open |
| 432 | 141 | Copied cells from a spreadsheet can be pasted as a Markdown table | 3 | 1 | 0.8 | 2 | 1.2 | open |
| 433 | 156 | Tab in a code block follows its margin: spaces or tabs | 3 | 0.5 | 0.8 | 1 | 1.2 | open |
| 434 | 157 | Tab and Shift+Tab on lines of JSON, XML and HTML follow the margin of the file | 3 | 0.5 | 0.8 | 1 | 1.2 | open |
| 435 | 164 | Uncheck all to-dos of the document | 1 | 0.5 | 1 | 0.4 | 1.2 | open |
| 436 | 176 | Find: Up and Down keys bring back the last searches | 3 | 0.5 | 0.8 | 1 | 1.2 | open |
| 437 | 195 | Outline: copy the list of headings | 1 | 0.5 | 1 | 0.4 | 1.2 | open |
| 438 | 206 | Copy file name, and copy as Markdown link to the file | 2 | 0.25 | 1 | 0.4 | 1.2 | open |
| 439 | 219 | Front matter at the top of the file has the quiet colour of code | 3 | 0.5 | 0.8 | 1 | 1.2 | open |
| 440 | 235 | Dates and sums that macOS offers while typing stay off in Markdown | 2 | 0.5 | 0.5 | 0.4 | 1.2 | open |
| 441 | 236 | Undo and Redo in the menu name the step: Undo Move Line | 5 | 0.25 | 1 | 1 | 1.2 | open |
| 442 | 238 | Format commands on lines show a check mark in the menu: Heading 2 is on | 4 | 0.25 | 1 | 0.8 | 1.2 | open |
| 443 | 245 | Remove a link and keep its words | 2 | 0.5 | 1 | 0.8 | 1.2 | open |
| 444 | 253 | Copy as plain text without Markdown marks | 3 | 1 | 0.8 | 2 | 1.2 | open |
| 445 | 257 | Click in the empty space below the text puts the caret at the end | 4 | 0.25 | 0.5 | 0.4 | 1.2 | open |
| 446 | 277 | Outline: arrow keys move through headings and show them, Return goes to the text | 2 | 0.5 | 1 | 0.8 | 1.2 | open |
| 447 | 309 | Text size in the status line for a second after a change | 3 | 0.25 | 0.8 | 0.5 | 1.2 | open |
| 448 | 311 | Help menu: a short Markdown guide opens as a new document | 3 | 0.5 | 0.8 | 1 | 1.2 | open |
| 449 | 315 | Reader view: links to #name work, others open in the browser | 3 | 0.5 | 0.8 | 1 | 1.2 | open |
| 450 | 353 | Cmd+G with the find bar closed looks for the last text and leaves the bar closed | 3 | 0.5 | 0.8 | 1 | 1.2 | open |
| 451 | 364 | Double click on a word does not take a mark like _ next to it | 3 | 0.5 | 0.8 | 1 | 1.2 | open |
| 452 | 365 | Double click on a web address selects all of it | 3 | 0.5 | 0.8 | 1 | 1.2 | open |
| 453 | 395 | Status line: the count says selected when something is selected | 3 | 0.25 | 0.8 | 0.5 | 1.2 | open |
| 454 | 411 | Table view: long cells show in full in a tooltip | 3 | 0.5 | 0.8 | 1 | 1.2 | done (was there already) |
| 455 | 444 | Go Back also returns from a file that Cmd+click opened | 3 | 0.5 | 0.8 | 1 | 1.2 | open |
| 456 | 457 | Outline keeps its scroll place while headings are typed | 3 | 0.25 | 0.8 | 0.5 | 1.2 | open |
| 457 | 619 | About window has the version and the size of the app | 1 | 0.25 | 1 | 0.2 | 1.2 | open |
| 458 | 641 | A link made by a paste takes the words of the page title, never: no network is used | 1 | 0.25 | 0.5 | 0.1 | 1.2 | no (the app makes no network calls) |
| 459 | 731 | Duplicate with words selected in one line makes a second copy of the words, not of the line | 2 | 0.5 | 0.5 | 0.4 | 1.2 | open |
| 460 | 772 | Copy of a quote without its > marks, as a command | 2 | 0.5 | 0.5 | 0.4 | 1.2 | open |
| 461 | 832 | Cmd+Left on a heading goes to its first word, then to the # | 2 | 0.25 | 0.5 | 0.2 | 1.2 | open |
| 462 | 52 | Wider or narrower text column, remembered | 4 | 0.5 | 0.8 | 1.5 | 1.1 | open |
| 463 | 78 | Table: columns line up again as a command | 4 | 1 | 0.8 | 3 | 1.1 | open |
| 464 | 89 | CSV: sort by click on a column title | 4 | 1 | 0.8 | 3 | 1.1 | open |
| 465 | 190 | Command line: text from a pipe opens as a new document | 2 | 1 | 0.8 | 1.5 | 1.1 | open |
| 466 | 241 | Bold on more paragraphs marks each one, not across the empty line | 2 | 1 | 0.8 | 1.5 | 1.1 | open |
| 467 | 335 | Bold on several list items marks the words of each one | 2 | 1 | 0.8 | 1.5 | 1.1 | open |
| 468 | 369 | Return at the end of a table row starts the next row with its bars | 2 | 1 | 0.8 | 1.5 | 1.1 | open |
| 469 | 903 | Tables: Return in the last row starts a new row with its bars | 2 | 0.5 | 0.8 | 0.7 | 1.1 | open |
| 470 | 53 | Choose the font: system, serif, mono, round | 5 | 0.5 | 0.8 | 2 | 1.0 | open |
| 471 | 83 | Insert date | 2 | 0.25 | 0.8 | 0.4 | 1.0 | open |
| 472 | 96 | Reader view keeps the scroll place after a switch | 5 | 0.5 | 0.8 | 2 | 1.0 | open |
| 473 | 116 | CSV: status line shows row and column name of the selected cell | 2 | 0.5 | 0.8 | 0.8 | 1.0 | open |
| 474 | 120 | Pointer becomes a hand over a link while Cmd is down | 5 | 0.25 | 0.8 | 1 | 1.0 | open |
| 475 | 126 | Tree: copy a part as tidy text | 2 | 0.5 | 0.8 | 0.8 | 1.0 | open |
| 476 | 145 | Copy the whole section under the heading at the caret | 2 | 0.5 | 0.8 | 0.8 | 1.0 | open |
| 477 | 146 | Select the section under the heading at the caret | 2 | 0.5 | 0.8 | 0.8 | 1.0 | open |
| 478 | 159 | Typing } or ] on an empty line of JSON moves it one step out | 2 | 0.5 | 0.8 | 0.8 | 1.0 | open |
| 479 | 163 | Bullet to number to to-do: one key goes through the kinds of list | 2 | 0.5 | 0.8 | 0.8 | 1.0 | open |
| 480 | 173 | Tidy numbers of the list at the caret: 1, 2, 3 | 3 | 0.5 | 1 | 1.5 | 1.0 | open |
| 481 | 211 | Quit remembers the unsaved new document | 4 | 2 | 0.5 | 4 | 1.0 | open |
| 482 | 218 | Reference links: jump from [a][b] to its line and back | 2 | 0.5 | 0.8 | 0.8 | 1.0 | open |
| 483 | 271 | Escaped marks \* show the backslash in the quiet colour | 2 | 0.25 | 0.8 | 0.4 | 1.0 | open |
| 484 | 284 | Find a heading: a # in front looks in headings only | 2 | 0.5 | 0.8 | 0.8 | 1.0 | open |
| 485 | 295 | File with a byte order mark keeps it, status line says so | 2 | 0.5 | 0.8 | 0.8 | 1.0 | open |
| 486 | 300 | Open the file next to this one: next and previous file in the folder | 3 | 1 | 0.5 | 1.5 | 1.0 | open |
| 487 | 322 | JSON: make it one line, as a command on the source | 2 | 0.5 | 0.8 | 0.8 | 1.0 | open |
| 488 | 323 | XML: jump between the start and end tag | 2 | 0.5 | 0.8 | 0.8 | 1.0 | open |
| 489 | 324 | XML: Return after a start tag goes one step in | 2 | 0.5 | 0.8 | 0.8 | 1.0 | open |
| 490 | 334 | Bold on a heading like # Title # leaves the closing marks outside | 1 | 0.5 | 1 | 0.5 | 1.0 | open |
| 491 | 463 | Window can go to half of the screen: smallest width 400 | 2 | 0.5 | 0.5 | 0.5 | 1.0 | open |
| 492 | 486 | JSON: Return between { and } opens the pair on three lines | 2 | 0.5 | 0.8 | 0.8 | 1.0 | open |
| 493 | 500 | Paste of one line that ends in a line end into the middle of a line drops that end | 2 | 0.5 | 0.5 | 0.5 | 1.0 | open |
| 494 | 506 | Cut of a whole line with nothing selected | 2 | 0.5 | 0.5 | 0.5 | 1.0 | open |
| 495 | 509 | Bold at the end of a bold word steps out of the marks | 2 | 0.5 | 0.5 | 0.5 | 1.0 | open |
| 496 | 544 | A typed < round selected words makes <words> | 1 | 0.25 | 0.8 | 0.2 | 1.0 | open |
| 497 | 547 | Undo after a typed mark went round the words selects just those words again | 2 | 0.25 | 0.8 | 0.4 | 1.0 | open |
| 498 | 551 | A pasted path of a file over words makes a link with a relative path | 2 | 0.5 | 0.8 | 0.8 | 1.0 | open |
| 499 | 553 | Link without an address: the empty ( ) has a warning colour | 2 | 0.25 | 0.8 | 0.4 | 1.0 | open |
| 500 | 558 | Find: the start place is the caret again when the last letter is taken away | 2 | 0.25 | 0.8 | 0.4 | 1.0 | open |
| 501 | 561 | Find: blanks at the ends of a pasted search text are shown | 2 | 0.25 | 0.8 | 0.4 | 1.0 | open |
| 502 | 573 | Status line reads its text aloud to VoiceOver only when asked, not on each key | 1 | 0.5 | 0.8 | 0.4 | 1.0 | open |
| 503 | 580 | Outline: very many headings scroll without a stop at 10,000 rows | 1 | 0.5 | 0.8 | 0.4 | 1.0 | open |
| 504 | 597 | Code block without a closing fence has a mark at its start | 2 | 0.5 | 0.8 | 0.8 | 1.0 | open |
| 505 | 622 | Memory goes down again after a 100 MB file is closed: a test that says so | 1 | 0.5 | 0.8 | 0.4 | 1.0 | open |
| 506 | 635 | A typed backtick round words that hold a backtick takes two | 1 | 0.5 | 0.8 | 0.4 | 1.0 | open |
| 507 | 640 | Paste of an address over an address that is selected keeps the undo step to one | 1 | 0.25 | 0.8 | 0.2 | 1.0 | open |
| 508 | 648 | Find: the round arrow goes away as soon as the caret moves | 1 | 0.25 | 0.8 | 0.2 | 1.0 | open |
| 509 | 657 | Title of a new document keeps : and / as typed, only the file name changes them | 2 | 0.25 | 0.8 | 0.4 | 1.0 | open |
| 510 | 663 | Front matter line title: names the new document | 2 | 0.25 | 0.8 | 0.4 | 1.0 | open |
| 511 | 668 | To-do: a line in a table with [ ] is left alone by Cmd+Return | 1 | 0.25 | 0.8 | 0.2 | 1.0 | open |
| 512 | 669 | To-do: Shift+Cmd+Return marks it and goes to the next open one | 2 | 0.5 | 0.5 | 0.5 | 1.0 | open |
| 513 | 671 | List: a dash typed in front of selected lines makes a list of them | 2 | 0.5 | 0.5 | 0.5 | 1.0 | open |
| 514 | 695 | Text size: the status line shows the new size for a second in points and the page in percent | 2 | 0.25 | 0.8 | 0.4 | 1.0 | open |
| 515 | 700 | Outline: Cmd+C on a row copies the heading line | 1 | 0.25 | 0.8 | 0.2 | 1.0 | open |
| 516 | 717 | CSV: blanks behind the comma are shown as they are | 1 | 0.25 | 0.8 | 0.2 | 1.0 | open |
| 517 | 718 | HTML page: Cmd+R loads the source again after an edit in another app | 1 | 0.5 | 0.8 | 0.4 | 1.0 | open |
| 518 | 721 | Save: a folder that went away gives Save As with the old name | 1 | 0.5 | 0.8 | 0.4 | 1.0 | open |
| 519 | 728 | Every command of the menu has one line in the README | 2 | 0.25 | 0.8 | 0.4 | 1.0 | open |
| 520 | 748 | Shift+Tab with words selected keeps just those words selected at a margin of one blank | 1 | 0.25 | 0.8 | 0.2 | 1.0 | open |
| 521 | 760 | Dragged text that is dropped in the same place changes nothing and makes no undo step | 1 | 0.25 | 0.8 | 0.2 | 1.0 | open |
| 522 | 761 | A pasted ftp or file address over words makes a link too | 1 | 0.25 | 0.8 | 0.2 | 1.0 | open |
| 523 | 777 | Table view: Cmd+Shift+C copies the title and the value of the selected row, one on each line | 2 | 0.5 | 0.5 | 0.5 | 1.0 | open |
| 524 | 780 | Table view: Escape clears the selected rows | 1 | 0.25 | 0.8 | 0.2 | 1.0 | open |
| 525 | 787 | Heading: a command to make the section of the caret one level deeper, with all below it | 2 | 0.5 | 0.8 | 0.8 | 1.0 | open |
| 526 | 795 | Quote: Return in front of its first word puts an empty quote line above | 1 | 0.25 | 0.8 | 0.2 | 1.0 | open |
| 527 | 816 | Replace: Tab in the last field goes to the buttons when full keyboard access is on | 1 | 0.5 | 0.8 | 0.4 | 1.0 | open |
| 528 | 818 | Outline: Down from the last heading stays there, with no beep | 1 | 0.25 | 0.8 | 0.2 | 1.0 | open |
| 529 | 821 | Status line: a click on the line ends offers LF and CRLF | 2 | 0.5 | 0.8 | 0.8 | 1.0 | open |
| 530 | 825 | Save: the date of the file on the disk is new only if there was an edit | 1 | 0.25 | 0.8 | 0.2 | 1.0 | open |
| 531 | 845 | Paste of a quote into a quote joins them at the same level | 2 | 0.5 | 0.5 | 0.5 | 1.0 | open |
| 532 | 847 | Paste of lines into a table cell joins them with blanks | 1 | 0.5 | 0.8 | 0.4 | 1.0 | open |
| 533 | 850 | Paste of a picture says that the app keeps no pictures, with a beep and a line in the status | 2 | 0.5 | 0.5 | 0.5 | 1.0 | open |
| 534 | 859 | Go to Line: a place such as (12,5) from other compilers works too | 1 | 0.25 | 0.8 | 0.2 | 1.0 | open |
| 535 | 890 | Headings: Cmd+1 on several selected lines changes each of them | 2 | 0.25 | 0.8 | 0.4 | 1.0 | open |
| 536 | 925 | Files: a file that is no UTF-8 names the first bad byte and its line | 1 | 0.5 | 0.8 | 0.4 | 1.0 | open |
| 537 | 927 | Speed: Cmd+Left in a 10 MB text takes less than one frame, a test that says so | 1 | 0.5 | 0.8 | 0.4 | 1.0 | open |
| 538 | 180 | Find: Escape puts the caret back where the search began if nothing was picked | 3 | 0.5 | 0.5 | 0.8 | 0.9 | open |
| 539 | 305 | Quit with no edits is instant, no window closing motion | 3 | 0.25 | 0.5 | 0.4 | 0.9 | open |
| 540 | 737 | Delete Line on an item of a numbered list renumbers the rest | 3 | 0.5 | 0.5 | 0.8 | 0.9 | open |
| 541 | 757 | A triple click on an item selects its words without the marker | 3 | 0.25 | 0.5 | 0.4 | 0.9 | open |
| 542 | 37 | Whole word switch in find | 3 | 0.5 | 0.8 | 1.5 | 0.8 | open |
| 543 | 42 | Find goes on over a file change with no lost place | 3 | 0.25 | 0.8 | 0.8 | 0.8 | open |
| 544 | 68 | Save keeps Finder tags and rights of the file | 4 | 0.5 | 0.8 | 2 | 0.8 | open |
| 545 | 70 | Files with old encodings: open as Latin 1 or UTF-16 | 3 | 1 | 0.8 | 3 | 0.8 | open |
| 546 | 118 | Move Line renumbers an ordered list | 2 | 0.5 | 0.8 | 1 | 0.8 | open |
| 547 | 128 | Footnote command: mark here, text at the end | 2 | 0.5 | 0.8 | 1 | 0.8 | open |
| 548 | 139 | Paste of many lines in a quote gives each line its mark | 2 | 0.5 | 0.8 | 1 | 0.8 | open |
| 549 | 140 | Paste an address with no selection: stays bare, but gets < > if it has a blank or parenthesis | 2 | 0.25 | 0.8 | 0.5 | 0.8 | open |
| 550 | 147 | Select in steps: word, line, block, section | 3 | 0.5 | 0.8 | 1.5 | 0.8 | open |
| 551 | 169 | Reverse the selected lines | 1 | 0.25 | 1 | 0.3 | 0.8 | open |
| 552 | 193 | Outline: Return in it goes back to the text | 1 | 0.5 | 1 | 0.6 | 0.8 | no (same as 277) |
| 553 | 205 | Open the folder in Terminal | 1 | 0.5 | 0.8 | 0.5 | 0.8 | open |
| 554 | 207 | Share menu in File | 2 | 0.5 | 0.8 | 1 | 0.8 | open |
| 555 | 213 | Broken #links get a mark on a command: check links | 2 | 1 | 0.8 | 2 | 0.8 | open |
| 556 | 225 | More contrast: colours follow the system choice | 1 | 1 | 0.8 | 1 | 0.8 | open |
| 557 | 226 | CSV: Cmd+F jumps through cells and shows the column | 3 | 0.5 | 0.8 | 1.5 | 0.8 | open |
| 558 | 227 | CSV: sum and count of the selected cells in the status line | 3 | 0.5 | 0.8 | 1.5 | 0.8 | open |
| 559 | 228 | JSON: a long number or date in seconds shows as a date in the tooltip | 2 | 0.5 | 0.8 | 1 | 0.8 | open |
| 560 | 256 | Home and End go to the ends of the line, as a choice | 2 | 0.5 | 0.5 | 0.6 | 0.8 | open |
| 561 | 268 | Language name behind the fence has a colour of its own | 2 | 0.25 | 0.8 | 0.5 | 0.8 | open |
| 562 | 274 | A hard line break of two blanks shows a small sign | 3 | 0.5 | 0.5 | 1 | 0.8 | open |
| 563 | 287 | Find: accents count only if you type them | 4 | 0.5 | 0.8 | 2 | 0.8 | open |
| 564 | 297 | A folder dropped on the app icon opens the panel in that folder | 2 | 0.25 | 0.8 | 0.5 | 0.8 | open |
| 565 | 308 | Cmd+Option+F puts the caret into Replace, as in Safari and Xcode | 2 | 0.25 | 0.5 | 0.3 | 0.8 | done |
| 566 | 316 | HTML page: pictures of the folder are shown | 3 | 1 | 0.5 | 2 | 0.8 | open |
| 567 | 318 | JSON: same key twice in an object gets a mark | 2 | 0.5 | 0.8 | 1 | 0.8 | open |
| 568 | 319 | JSON Lines files open with one tree row for each line | 2 | 1 | 0.8 | 2 | 0.8 | open |
| 569 | 320 | JSON with comments and commas at the end opens in the tree with a note | 2 | 1 | 0.8 | 2 | 0.8 | open |
| 570 | 325 | CSV: copy the column that is selected | 2 | 0.5 | 0.8 | 1 | 0.8 | open |
| 571 | 326 | CSV: the first row stays on top as a title, or not, as a choice | 3 | 0.5 | 0.5 | 1 | 0.8 | open |
| 572 | 370 | Return on an empty table row ends the table | 2 | 0.5 | 0.8 | 1 | 0.8 | open |
| 573 | 380 | Join Lines on a quote drops its second > | 1 | 0.5 | 0.8 | 0.5 | 0.8 | done (was there already) |
| 574 | 381 | Heading command on several lines makes each one a heading | 1 | 0.5 | 0.8 | 0.5 | 0.8 | open |
| 575 | 384 | Numbered list command goes on from the number above | 2 | 0.5 | 0.8 | 1 | 0.8 | open |
| 576 | 387 | Closing fence grows when the code holds a fence of the same length | 1 | 0.5 | 0.8 | 0.5 | 0.8 | done (was there already) |
| 577 | 389 | Horizontal Line uses *** if the line above would become a heading | 1 | 0.5 | 0.8 | 0.5 | 0.8 | open |
| 578 | 392 | Cmd+Return in the lines below an item works on that item | 2 | 0.5 | 0.8 | 1 | 0.8 | open |
| 579 | 402 | Outline: type a letter to go to the next heading that starts with it | 1 | 0.5 | 0.8 | 0.5 | 0.8 | open |
| 580 | 405 | Tree: Return on a value goes to its place in the source | 2 | 0.5 | 0.8 | 1 | 0.8 | open |
| 581 | 407 | Tree: long text values wrap in a tooltip | 2 | 0.5 | 0.8 | 1 | 0.8 | done (was there already) |
| 582 | 408 | Tree: web addresses in values open with Cmd+click | 2 | 0.5 | 0.8 | 1 | 0.8 | open |
| 583 | 409 | Tree: number of items is shown behind a closed list | 3 | 0.5 | 0.5 | 1 | 0.8 | done (was there already) |
| 584 | 413 | CSV: a row with too many or too few cells gets a mark | 2 | 0.5 | 0.8 | 1 | 0.8 | open |
| 585 | 414 | HTML page: a page with scripts says that they do not run | 1 | 0.5 | 0.8 | 0.5 | 0.8 | open |
| 586 | 419 | Very long lines: the status line says why colours are off | 1 | 0.5 | 0.8 | 0.5 | 0.8 | open |
| 587 | 422 | Save As keeps the line ends and the rights of the first file | 2 | 0.25 | 0.8 | 0.5 | 0.8 | open |
| 588 | 442 | Go Back keeps more than one place, and Go Forward | 2 | 0.5 | 0.8 | 1 | 0.8 | open |
| 589 | 450 | Next Heading at the last heading goes to the end of the text | 2 | 0.25 | 0.5 | 0.3 | 0.8 | open |
| 590 | 456 | Outline: rows of level 1 have a little room above | 3 | 0.25 | 0.5 | 0.5 | 0.8 | open |
| 591 | 462 | Window remembers full screen | 2 | 0.25 | 0.8 | 0.5 | 0.8 | open |
| 592 | 464 | Double click on the title bar follows the system choice | 2 | 0.25 | 0.5 | 0.3 | 0.8 | open |
| 593 | 466 | A pinch keeps the line under the fingers, not the line on top | 2 | 0.5 | 0.8 | 1 | 0.8 | open |
| 594 | 482 | Tree: copy a value as a line of source with its key | 1 | 0.5 | 0.8 | 0.5 | 0.8 | open |
| 595 | 489 | HTML source: Cmd+click on src and href opens them | 2 | 0.5 | 0.8 | 1 | 0.8 | open |
| 596 | 491 | Typed ``` with a language after it has its colour at once | 2 | 0.25 | 0.5 | 0.3 | 0.8 | open |
| 597 | 494 | Return behind a line that ends in two blanks keeps the caret in the item | 1 | 0.5 | 0.8 | 0.5 | 0.8 | open |
| 598 | 504 | Drop of text from another app puts the window in front | 2 | 0.25 | 0.5 | 0.3 | 0.8 | open |
| 599 | 516 | Table header row is bold in the source | 2 | 0.25 | 0.8 | 0.5 | 0.8 | open |
| 600 | 521 | Word count reads Chinese and Japanese text by characters | 1 | 1 | 0.8 | 1 | 0.8 | open |
| 601 | 528 | Settings of the app are in one place that defaults can read, listed in the README | 1 | 0.5 | 0.8 | 0.5 | 0.8 | open |
| 602 | 537 | Table view: Cmd+Plus and Minus set the size of its text | 2 | 0.5 | 0.8 | 1 | 0.8 | open |
| 603 | 538 | Tree: Cmd+Plus and Minus set the size of its text | 2 | 0.5 | 0.8 | 1 | 0.8 | open |
| 604 | 554 | Last edit: a second Cmd+[ walks through older edits | 2 | 0.5 | 0.8 | 1 | 0.8 | open |
| 605 | 595 | Code block: Cmd+A selects the block first, then the whole text | 2 | 0.5 | 0.5 | 0.6 | 0.8 | open |
| 606 | 596 | Code block: a typed fence inside a list item stands at the margin of the item | 2 | 0.5 | 0.5 | 0.6 | 0.8 | open |
| 607 | 606 | Drag of a file on the text with Option writes a link, without it opens the file | 2 | 0.5 | 0.8 | 1 | 0.8 | open |
| 608 | 609 | Save asks about a file that was made read-only after it was opened, before it fails | 1 | 0.5 | 0.8 | 0.5 | 0.8 | open |
| 609 | 628 | CSV: Return on a cell goes to its place in the source | 1 | 0.5 | 0.8 | 0.5 | 0.8 | open |
| 610 | 642 | Cmd+K with a file name selected makes a link to that file if it is in the folder | 2 | 0.5 | 0.5 | 0.6 | 0.8 | open |
| 611 | 655 | Replace: Cmd+Return in the Replace field changes all matches and closes the bar | 2 | 0.25 | 0.5 | 0.3 | 0.8 | open |
| 612 | 667 | To-do: Space right behind a new box adds no second blank | 2 | 0.25 | 0.5 | 0.3 | 0.8 | open |
| 613 | 749 | Escape with a selection leaves the caret at its end | 2 | 0.25 | 0.5 | 0.3 | 0.8 | open |
| 614 | 764 | A pasted address over words in a table escapes a bar in it | 1 | 0.5 | 0.5 | 0.3 | 0.8 | open |
| 615 | 782 | Table view: a cell that starts with = is copied as text a spreadsheet does not run | 1 | 0.5 | 0.5 | 0.3 | 0.8 | open |
| 616 | 805 | Bold: Cmd+B with the caret in front of the first letter of a word takes the word | 2 | 0.25 | 0.5 | 0.3 | 0.8 | open |
| 617 | 807 | Bold: a word joined by a hyphen is one word for the key | 2 | 0.25 | 0.5 | 0.3 | 0.8 | open |
| 618 | 808 | Bold in a heading: the outline row does not blink while the marks are written | 2 | 0.25 | 0.5 | 0.3 | 0.8 | open |
| 619 | 810 | Find: words with a different blank, such as a no-break one, are found too | 2 | 0.5 | 0.5 | 0.6 | 0.8 | open |
| 620 | 840 | Paste of a list behind the words of an item puts the list below as nested items | 2 | 0.5 | 0.5 | 0.6 | 0.8 | open |
| 621 | 904 | Tables: line up the bars of the table of the caret, as a command | 2 | 1 | 0.8 | 2 | 0.8 | open |
| 622 | 915 | Outline: the right click has Copy Heading and Copy Link | 1 | 0.5 | 0.8 | 0.5 | 0.8 | open |
| 623 | 920 | Print: page numbers and the file name at the foot | 1 | 0.5 | 0.8 | 0.5 | 0.8 | open |
| 624 | 33 | Join Lines | 2 | 0.25 | 0.8 | 0.6 | 0.7 | no (same as 117) |
| 625 | 34 | Sort selected lines | 2 | 0.5 | 0.8 | 1.2 | 0.7 | no (same as 127) |
| 626 | 59 | Autosave, as a choice | 4 | 1 | 0.5 | 3 | 0.7 | open |
| 627 | 75 | Status line can be hidden | 2 | 0.25 | 0.8 | 0.6 | 0.7 | open |
| 628 | 280 | Outline divider: double click fits the longest heading | 2 | 0.25 | 0.8 | 0.6 | 0.7 | open |
| 629 | 425 | Save As name cuts a long heading at a word | 1 | 0.25 | 0.8 | 0.3 | 0.7 | open |
| 630 | 487 | JSON: a comma that is missing gets a mark at its place | 2 | 1 | 0.5 | 1.5 | 0.7 | open |
| 631 | 520 | Tooltip of the status line has the number of headings and links | 1 | 0.25 | 0.8 | 0.3 | 0.7 | open |
| 632 | 530 | Go to Line: 50% goes to the middle of the text | 1 | 0.25 | 0.8 | 0.3 | 0.7 | open |
| 633 | 591 | Tab in an empty document gives a tab and not four blanks when the file has tabs | 1 | 0.25 | 0.8 | 0.3 | 0.7 | open |
| 634 | 616 | Open Recent: Option shows the full paths | 1 | 0.25 | 0.8 | 0.3 | 0.7 | open |
| 635 | 790 | Heading: closing # marks go away with the opening ones | 1 | 0.25 | 0.8 | 0.3 | 0.7 | open |
| 636 | 842 | Paste of a numbered list into a numbered list goes on with its numbers | 2 | 0.5 | 0.5 | 0.7 | 0.7 | open |
| 637 | 844 | Paste of lines into a quote leaves blank lines without a blank behind the mark | 1 | 0.25 | 0.8 | 0.3 | 0.7 | open |
| 638 | 848 | Paste of tabs and lines from a spreadsheet offers a Markdown table by a command | 2 | 1 | 0.5 | 1.5 | 0.7 | open |
| 639 | 867 | Status line: a right click has Copy of what it says | 1 | 0.25 | 0.8 | 0.3 | 0.7 | open |
| 640 | 71 | Add a line end at the end of the file on save, as a choice | 3 | 0.25 | 0.5 | 0.6 | 0.6 | open |
| 641 | 86 | Remove all formatting from the selection | 3 | 0.5 | 0.8 | 2 | 0.6 | no (same as 125) |
| 642 | 170 | Remove double lines in the selection | 1 | 0.5 | 1 | 0.8 | 0.6 | open |
| 643 | 217 | Hover over a link with Cmd shows the address | 3 | 0.25 | 0.8 | 1 | 0.6 | open |
| 644 | 255 | Page Up and Down move the caret too | 3 | 0.25 | 0.5 | 0.6 | 0.6 | open |
| 645 | 350 | A small window opens its save question as a sheet of that window | 3 | 0.5 | 0.8 | 2 | 0.6 | open |
| 646 | 518 | Status line: Untitled has the size of the text, not 0 | 1 | 0.25 | 0.5 | 0.2 | 0.6 | open |
| 647 | 531 | Go to Line: a # and words go to the heading that starts with them | 2 | 0.5 | 0.5 | 0.8 | 0.6 | open |
| 648 | 575 | Full keyboard access: Tab goes from the text to outline, status line and back | 2 | 0.5 | 0.5 | 0.8 | 0.6 | open |
| 649 | 598 | Table: Return at the end of the header writes the line of dashes and an empty row | 2 | 0.5 | 0.5 | 0.8 | 0.6 | open |
| 650 | 603 | Paste keeps blank lines at the ends of the copied text out when the caret is in an item | 2 | 0.25 | 0.5 | 0.4 | 0.6 | open |
| 651 | 632 | Escape right after Bold with nothing typed takes the marks away | 2 | 0.25 | 0.5 | 0.4 | 0.6 | open |
| 652 | 645 | Find: Cmd+Return closes the bar also from the outline | 1 | 0.25 | 0.5 | 0.2 | 0.6 | open |
| 653 | 697 | Page zoom at its limit says so without a beep | 1 | 0.25 | 0.5 | 0.2 | 0.6 | open |
| 654 | 714 | JSON: a file that ends too early opens as far as it goes, with a note | 2 | 0.5 | 0.5 | 0.8 | 0.6 | open |
| 655 | 767 | Paste of lines with a shared margin into an item takes the margin of the item | 2 | 0.5 | 0.5 | 0.8 | 0.6 | open |
| 656 | 774 | Cut of a whole item takes its line end too | 2 | 0.25 | 0.5 | 0.4 | 0.6 | open |
| 657 | 784 | Tree: Cmd+A does not select what cannot be copied | 1 | 0.25 | 0.5 | 0.2 | 0.6 | open |
| 658 | 792 | Quote: a command to go one level deeper, beside the key that goes on and off | 1 | 0.5 | 0.5 | 0.4 | 0.6 | open |
| 659 | 798 | List: a number that is typed over in the first item renumbers the ones below | 2 | 0.5 | 0.5 | 0.8 | 0.6 | open |
| 660 | 809 | Inline code: Cmd+E on words with a line end in them makes a code block | 1 | 0.5 | 0.5 | 0.4 | 0.6 | open |
| 661 | 812 | Find: the field keeps the last twenty searches in its menu | 3 | 0.25 | 0.5 | 0.6 | 0.6 | open |
| 662 | 831 | Cmd+Left at the start of the line goes to the first word again, as other editors do | 1 | 0.25 | 0.5 | 0.2 | 0.6 | open |
| 663 | 836 | Option+Delete forward at the end of an item takes the marker of the next one, not its first word | 1 | 0.5 | 0.5 | 0.4 | 0.6 | open |
| 664 | 898 | Links: tooltip on a link with its address after a moment | 3 | 0.25 | 0.5 | 0.6 | 0.6 | open |
| 665 | 902 | Tables: the row of dashes is quiet, the header is not | 2 | 0.25 | 0.5 | 0.4 | 0.6 | open |
| 666 | 918 | Reader: Cmd+P prints the page or table | 2 | 0.5 | 0.5 | 0.8 | 0.6 | open |
| 667 | 61 | More than one window | 6 | 2 | 0.5 | 13 | 0.5 | open |
| 668 | 95 | HTML: reader view follows dark mode | 4 | 0.5 | 0.5 | 2 | 0.5 | open |
| 669 | 171 | Wrap a paragraph hard at 80, and undo it | 2 | 0.5 | 0.8 | 1.5 | 0.5 | open |
| 670 | 183 | Find count of the selected word in the status line tooltip | 2 | 0.25 | 0.8 | 0.8 | 0.5 | open |
| 671 | 197 | Outline: words of each section in the row tooltip | 2 | 0.25 | 0.8 | 0.8 | 0.5 | open |
| 672 | 222 | Text column can go to the left of a wide window | 2 | 0.25 | 0.8 | 0.8 | 0.5 | open |
| 673 | 242 | Italic uses the same mark as the rest of the document: * or _ | 2 | 0.25 | 0.8 | 0.8 | 0.5 | open |
| 674 | 254 | Caret keeps its column over short lines and headings of other size | 4 | 0.5 | 0.5 | 2 | 0.5 | open |
| 675 | 276 | Outline shows only levels up to 3, as a choice | 1 | 0.5 | 0.8 | 0.8 | 0.5 | open |
| 676 | 286 | Find skips the marks: "a b" finds "a **b**" | 3 | 1 | 0.5 | 3 | 0.5 | open |
| 677 | 298 | Open panel shows only text files first, All Files as a choice | 3 | 0.25 | 0.5 | 0.8 | 0.5 | open |
| 678 | 341 | Cmd and scroll wheel change the text size, for a mouse | 1 | 0.5 | 0.5 | 0.5 | 0.5 | open |
| 679 | 342 | Cmd+K in [words][label] goes to the line that has the address | 1 | 0.5 | 1 | 1 | 0.5 | open |
| 680 | 354 | Find bar at the bottom edge never covers the match | 2 | 0.5 | 0.5 | 1 | 0.5 | open |
| 681 | 358 | Matches stay marked while the text under them is edited | 2 | 0.5 | 0.5 | 1 | 0.5 | open |
| 682 | 362 | Option+Up and Down go by paragraph and skip empty lines | 2 | 0.5 | 0.5 | 1 | 0.5 | open |
| 683 | 367 | Triple click leaves the line end out, so that typing keeps the line | 2 | 0.5 | 0.5 | 1 | 0.5 | open |
| 684 | 375 | Delete Line on the last item leaves no empty line behind | 2 | 0.25 | 0.5 | 0.5 | 0.5 | open |
| 685 | 376 | Duplicate Line on a selection inside one line doubles only the words | 2 | 0.25 | 0.5 | 0.5 | 0.5 | open |
| 686 | 388 | Inline Code on text with a backtick takes two backticks | 1 | 0.5 | 1 | 1 | 0.5 | open |
| 687 | 410 | Table view: Cmd+C on a row gives tabs, so a spreadsheet takes it | 2 | 0.5 | 0.5 | 1 | 0.5 | open |
| 688 | 417 | Log files follow new lines at the end while the caret is there | 2 | 1 | 0.5 | 2 | 0.5 | open |
| 689 | 428 | Text direction: lines in Arabic and Hebrew start on the right | 1 | 1 | 0.5 | 1 | 0.5 | open |
| 690 | 434 | Replace in the selected lines only | 2 | 1 | 0.5 | 2 | 0.5 | open |
| 691 | 469 | Show Source goes to the place that was on screen in the page | 2 | 1 | 0.5 | 2 | 0.5 | open |
| 692 | 472 | Table view: Find shows the count and the row | 2 | 0.5 | 0.5 | 1 | 0.5 | open |
| 693 | 476 | Tree: the row under the pointer has a soft background | 2 | 0.25 | 0.5 | 0.5 | 0.5 | open |
| 694 | 480 | Tree: double click on a value selects its text for copying | 2 | 0.5 | 0.5 | 1 | 0.5 | open |
| 695 | 502 | Paste of rich text keeps its links and bold as Markdown, with a key of its own | 3 | 1 | 0.5 | 3 | 0.5 | open |
| 696 | 542 | Bold in the middle of a bold run of several words ends it there, not at the word | 2 | 0.5 | 0.5 | 1 | 0.5 | open |
| 697 | 565 | Find in the page: the count of matches as in the source | 2 | 0.5 | 0.5 | 1 | 0.5 | open |
| 698 | 602 | Picture file that is not there: the link has a warning colour | 2 | 0.5 | 0.5 | 1 | 0.5 | open |
| 699 | 637 | A pasted address with a blank or line end inside it is put together again | 1 | 0.5 | 0.5 | 0.5 | 0.5 | open |
| 700 | 650 | Find: a match inside a closed part of the tree says so in the count | 1 | 0.25 | 0.8 | 0.4 | 0.5 | open |
| 701 | 654 | Replace: Undo after All selects the first place that changed | 2 | 0.25 | 0.5 | 0.5 | 0.5 | open |
| 702 | 705 | Status line: click on the kind name changes the kind for this text | 2 | 0.5 | 0.5 | 1 | 0.5 | open |
| 703 | 773 | Copy of a heading from the outline takes the whole section with Option | 1 | 0.5 | 0.5 | 0.5 | 0.5 | open |
| 704 | 785 | Tree: copy of an element keeps its first line at the left margin | 1 | 0.25 | 0.8 | 0.4 | 0.5 | open |
| 705 | 811 | Find: é is found when it is written as e and an accent | 2 | 0.5 | 0.5 | 1 | 0.5 | open |
| 706 | 835 | Option+Left stops at the first word of an item and does not land inside of [ ] | 2 | 0.25 | 0.5 | 0.5 | 0.5 | open |
| 707 | 858 | Go to Line: the name in a pasted place is compared with the open file, a different one gets a note | 1 | 0.5 | 0.5 | 0.5 | 0.5 | open |
| 708 | 870 | Status line: words of the section of the caret in the tooltip | 2 | 0.25 | 0.5 | 0.5 | 0.5 | open |
| 709 | 882 | Lists: Shift+Tab on a paragraph of an item moves only that paragraph | 1 | 0.25 | 0.8 | 0.4 | 0.5 | open |
| 710 | 888 | Quotes: callout marks such as [!NOTE] have a colour of their own | 2 | 0.25 | 0.5 | 0.5 | 0.5 | open |
| 711 | 917 | Reader: the scroll place of a page is kept while the app runs | 2 | 0.25 | 0.5 | 0.5 | 0.5 | open |
| 712 | 47 | Line of the caret has a soft background | 5 | 0.25 | 0.5 | 1.5 | 0.4 | open |
| 713 | 49 | Line numbers, off by default | 4 | 0.5 | 0.8 | 4 | 0.4 | open |
| 714 | 51 | Typewriter mode keeps the line in the middle | 2 | 0.5 | 0.8 | 2 | 0.4 | open |
| 715 | 148 | Triple click on an item selects its text without the marker | 3 | 0.25 | 0.5 | 1 | 0.4 | open |
| 716 | 194 | Outline: Left and Right keys skip to the heading above and below of the same level | 1 | 0.5 | 0.8 | 1 | 0.4 | open |
| 717 | 248 | Paste of an image address makes an image, not a link, with Option | 1 | 0.5 | 0.5 | 0.6 | 0.4 | open |
| 718 | 260 | Text column is centred with half pixels rounded: sharp letters on each screen | 2 | 0.25 | 0.5 | 0.6 | 0.4 | open |
| 719 | 275 | Outline can be on the right side | 1 | 0.25 | 1 | 0.6 | 0.4 | open |
| 720 | 278 | Outline: right click copies the section or its #name | 1 | 0.5 | 0.8 | 1 | 0.4 | open |
| 721 | 293 | A file on a slow or lost network drive does not block the window | 2 | 2 | 0.5 | 5 | 0.4 | open |
| 722 | 299 | Open panel shows hidden files with a check box | 1 | 0.25 | 0.8 | 0.5 | 0.4 | open |
| 723 | 304 | Dock icon shows a dot while the text is not saved | 2 | 0.25 | 0.5 | 0.6 | 0.4 | open |
| 724 | 340 | Pinch works in the page, the table and the tree | 2 | 0.5 | 0.8 | 2 | 0.4 | open |
| 725 | 345 | Open Recent shows the place of the file as a small second line | 2 | 0.25 | 0.8 | 1 | 0.4 | open |
| 726 | 355 | Find: a line end can be typed with Option+Return | 1 | 0.5 | 0.8 | 1 | 0.4 | open |
| 727 | 374 | Table: a row can be moved up and down, never above the header | 1 | 0.5 | 0.8 | 1 | 0.4 | open |
| 728 | 377 | Duplicate Line on a numbered item gives the copy the next number | 1 | 0.5 | 0.8 | 1 | 0.4 | open |
| 729 | 394 | Status line shows the column in characters as people count them: an emoji is one | 1 | 0.25 | 0.8 | 0.5 | 0.4 | open |
| 730 | 398 | Tooltip of the status line gives the size of the file on the disk | 1 | 0.25 | 0.8 | 0.5 | 0.4 | open |
| 731 | 401 | Outline: an empty heading shows a quiet dash | 1 | 0.25 | 0.8 | 0.5 | 0.4 | open |
| 732 | 437 | Replace: Shift+Return replaces and goes back to the match before | 1 | 0.25 | 0.5 | 0.3 | 0.4 | open |
| 733 | 441 | Replace keeps the find field text when a selection is only one blank | 1 | 0.25 | 0.5 | 0.3 | 0.4 | open |
| 734 | 449 | Go to Line goes on as a small field in the window, not as a question | 2 | 0.5 | 0.8 | 2 | 0.4 | open |
| 735 | 535 | Page zoom keeps the words in the middle of the screen in the middle | 2 | 0.25 | 0.5 | 0.6 | 0.4 | open |
| 736 | 545 | A typed = twice round selected words makes a highlight | 1 | 0.25 | 0.5 | 0.3 | 0.4 | open |
| 737 | 556 | Lines that changed since the save have a thin bar at the left | 3 | 0.5 | 0.5 | 2 | 0.4 | open |
| 738 | 570 | Status line: click on the word count or size goes through words, characters, bytes | 2 | 0.25 | 0.5 | 0.6 | 0.4 | open |
| 739 | 587 | Number typed in front of a list of bullets makes only that line a number | 1 | 0.25 | 0.5 | 0.3 | 0.4 | open |
| 740 | 600 | Image line: Space over it shows the picture in Quick Look | 2 | 0.5 | 0.5 | 1.2 | 0.4 | open |
| 741 | 611 | Files of iCloud that are not on this Mac load with a note, not with a beep | 1 | 1 | 0.5 | 1.2 | 0.4 | open |
| 742 | 612 | File that is locked in Finder: Unlock in the question | 1 | 0.5 | 0.5 | 0.6 | 0.4 | open |
| 743 | 624 | Scroll of a 10 MB text at 120 frames has no lost frame: a test that counts them | 2 | 0.5 | 0.5 | 1.2 | 0.4 | open |
| 744 | 636 | A pasted telephone number over words makes a tel: link | 1 | 0.25 | 0.5 | 0.3 | 0.4 | open |
| 745 | 639 | A pasted address loses its tracking parts such as utm_source, as a choice | 2 | 0.25 | 0.5 | 0.6 | 0.4 | open |
| 746 | 643 | Cmd+K on an empty line writes < > for a bare address | 1 | 0.25 | 0.5 | 0.3 | 0.4 | open |
| 747 | 647 | Find: the last match of the text says that it is the last before the search goes over the end | 1 | 0.25 | 0.5 | 0.3 | 0.4 | open |
| 748 | 664 | New document with the clipboard text when Option is down | 1 | 0.5 | 0.5 | 0.6 | 0.4 | open |
| 749 | 666 | To-do: Cmd+Return at an empty box starts the words, it does not mark an empty item | 1 | 0.25 | 0.5 | 0.3 | 0.4 | open |
| 750 | 699 | Outline: titles in *italic* or **bold** are shown with that look and no marks | 2 | 0.25 | 0.5 | 0.6 | 0.4 | open |
| 751 | 703 | Status line: Read-only is a button that offers a copy | 1 | 0.5 | 0.5 | 0.6 | 0.4 | open |
| 752 | 706 | Status line: the count of a selection is there also in the table view | 1 | 0.25 | 0.8 | 0.5 | 0.4 | open |
| 753 | 716 | CSV: a file with one column opens as text with no table | 1 | 0.25 | 0.5 | 0.3 | 0.4 | open |
| 754 | 742 | Option+Backspace stops at a mark such as ** and does not take half of a pair | 2 | 0.25 | 0.5 | 0.6 | 0.4 | open |
| 755 | 765 | A pasted address with a closing full stop or comma from a sentence loses it | 1 | 0.25 | 0.5 | 0.3 | 0.4 | open |
| 756 | 775 | Table view: one row that is copied from a table of one row has no titles, and the tooltip says how to get them | 1 | 0.25 | 0.5 | 0.3 | 0.4 | open |
| 757 | 796 | List: a blank typed twice behind the marker is taken as a slip and leaves one | 1 | 0.25 | 0.5 | 0.3 | 0.4 | open |
| 758 | 838 | Words deleted by Cmd+Backspace come back with Control+Y | 1 | 0.25 | 0.5 | 0.3 | 0.4 | open |
| 759 | 854 | Paste of a very long line leaves the window ready in less than a tenth of a second | 1 | 0.5 | 0.5 | 0.6 | 0.4 | open |
| 760 | 865 | Status line: a click on Read-only file shows the file in Finder | 1 | 0.25 | 0.5 | 0.3 | 0.4 | open |
| 761 | 869 | Status line: the percent of the text that is above the screen, in the tooltip | 1 | 0.25 | 0.5 | 0.3 | 0.4 | open |
| 762 | 877 | Lists: a blank line between two items stays when one of them moves up or down | 1 | 0.5 | 0.5 | 0.6 | 0.4 | open |
| 763 | 886 | To-do: remove done items by a command, one undo step | 1 | 0.5 | 0.5 | 0.6 | 0.4 | open |
| 764 | 889 | Headings: a # without a blank behind it gets a hint, for it is no heading | 2 | 0.25 | 0.5 | 0.6 | 0.4 | open |
| 765 | 900 | Code: long lines of code wrap with their margin | 2 | 0.25 | 0.5 | 0.6 | 0.4 | open |
| 766 | 44 | Fold outline levels | 3 | 0.5 | 0.8 | 4 | 0.3 | open |
| 767 | 48 | Matching bracket gets a mark | 3 | 0.25 | 0.8 | 2 | 0.3 | open |
| 768 | 65 | Paste an image: saves a file next to the document and links it | 3 | 1 | 0.5 | 5 | 0.3 | open |
| 769 | 77 | Table: Tab goes to the next cell | 4 | 0.5 | 0.5 | 3 | 0.3 | open |
| 770 | 87 | Copy as HTML | 4 | 1 | 0.5 | 6 | 0.3 | open |
| 771 | 97 | More text kinds: YAML and TOML colours | 4 | 1 | 0.5 | 6 | 0.3 | open |
| 772 | 160 | A second mark typed at a closing mark steps over it | 4 | 0.25 | 0.5 | 1.5 | 0.3 | open |
| 773 | 165 | Move done to-dos to the end of the list | 1 | 0.5 | 0.8 | 1.5 | 0.3 | open |
| 774 | 258 | Click left of the text column starts a line selection | 2 | 0.5 | 0.5 | 1.5 | 0.3 | open |
| 775 | 272 | Heading marks # hang in the margin, the words line up | 4 | 0.5 | 0.5 | 3 | 0.3 | open |
| 776 | 344 | Cmd+K on a # heading name offers the headings of this document | 2 | 1 | 0.5 | 3 | 0.3 | open |
| 777 | 363 | Option+Delete stops at Markdown marks | 2 | 0.5 | 0.5 | 1.5 | 0.3 | open |
| 778 | 366 | Double click on a bracket selects what is inside | 1 | 0.5 | 0.8 | 1.5 | 0.3 | open |
| 779 | 440 | Replace All shows the new words in colour until the next key | 2 | 0.5 | 0.5 | 1.5 | 0.3 | open |
| 780 | 451 | Previous and Next Heading of the same level | 1 | 0.5 | 0.5 | 0.8 | 0.3 | open |
| 781 | 475 | Table view: the header takes the first line only if it has no numbers | 1 | 0.5 | 0.5 | 0.8 | 0.3 | open |
| 782 | 484 | Tree: find opens only the parts that hold a match, and closes them after | 2 | 0.5 | 0.5 | 1.5 | 0.3 | open |
| 783 | 485 | Tidy text of JSON keeps short lists on one line | 2 | 0.5 | 0.5 | 1.5 | 0.3 | open |
| 784 | 490 | HTML page: Cmd+F marks all matches, not only one | 2 | 0.5 | 0.5 | 1.5 | 0.3 | open |
| 785 | 507 | Copy in code leaves the shared margin out | 1 | 0.5 | 0.5 | 0.8 | 0.3 | open |
| 786 | 525 | Reload from the disk marks the lines that changed for a second | 2 | 0.5 | 0.5 | 1.5 | 0.3 | open |
| 787 | 526 | A file that was opened from an archive or a disk image says so when it cannot be saved | 1 | 0.5 | 0.5 | 0.8 | 0.3 | open |
| 788 | 546 | A typed mark on selected words in several lines goes round each line | 1 | 0.5 | 0.5 | 0.8 | 0.3 | open |
| 789 | 557 | Go to the next and previous change since the save | 2 | 0.5 | 0.5 | 1.5 | 0.3 | open |
| 790 | 569 | Status line: the column is shown as 1 to 5 for a selection in one line | 1 | 0.25 | 0.5 | 0.4 | 0.3 | open |
| 791 | 583 | Outline: the level of a heading goes up and down with Cmd+Left and Right | 1 | 0.5 | 0.5 | 0.8 | 0.3 | open |
| 792 | 590 | To-do: a done item can take the date of today behind it, as a command | 1 | 0.25 | 0.5 | 0.4 | 0.3 | open |
| 793 | 626 | JSON: Cmd+click on a $ref goes to the part it names | 1 | 0.5 | 0.5 | 0.8 | 0.3 | open |
| 794 | 627 | XML: Cmd+Option+Up and Down go to the parent and the next brother in the source | 1 | 0.5 | 0.5 | 0.8 | 0.3 | open |
| 795 | 652 | Find: a selection of a few words gives the count when the bar is open, with no search key | 1 | 0.25 | 0.5 | 0.4 | 0.3 | open |
| 796 | 665 | New document starts with the caret in a heading line, as a choice | 1 | 0.25 | 0.5 | 0.4 | 0.3 | open |
| 797 | 672 | List: Return in the middle of a link in an item goes behind the link | 1 | 0.25 | 0.5 | 0.4 | 0.3 | open |
| 798 | 674 | List: two empty lines in a row end the list for the next number too | 1 | 0.25 | 0.5 | 0.4 | 0.3 | open |
| 799 | 680 | Heading: Tab and Shift+Tab in it change its level when the caret is at its start | 1 | 0.25 | 0.5 | 0.4 | 0.3 | open |
| 800 | 681 | Heading: a new one of the same level as the last by a key | 1 | 0.25 | 0.5 | 0.4 | 0.3 | open |
| 801 | 686 | Code block: triple click selects a line without its margin | 1 | 0.25 | 0.5 | 0.4 | 0.3 | open |
| 802 | 689 | Table: a typed bar inside inline code gets its backslash | 1 | 0.25 | 0.5 | 0.4 | 0.3 | open |
| 803 | 690 | Image: a pasted address that ends in .png over words makes a link, with Shift+Cmd+I an image | 1 | 0.25 | 0.5 | 0.4 | 0.3 | open |
| 804 | 694 | Caret line stays at the same height on screen when lines above change by Replace | 1 | 0.25 | 0.5 | 0.4 | 0.3 | open |
| 805 | 707 | Table view: Cmd+Return opens an address in the selected cell | 1 | 0.25 | 0.5 | 0.4 | 0.3 | open |
| 806 | 712 | Tree: the path in the status line can be copied by a click | 1 | 0.25 | 0.5 | 0.4 | 0.3 | open |
| 807 | 751 | Cmd+Right in a line with two blanks at its end stops behind the words first | 1 | 0.25 | 0.5 | 0.4 | 0.3 | open |
| 808 | 771 | Paste of code into a code block that holds a fence makes the fences of the block longer | 1 | 0.5 | 0.5 | 0.8 | 0.3 | open |
| 809 | 802 | Code block: a paste of three backticks in the text makes no half block: the text below keeps its look | 1 | 0.5 | 0.5 | 0.8 | 0.3 | open |
| 810 | 826 | Open: a file with the name of a folder in a dropped list says what was not opened | 1 | 0.25 | 0.5 | 0.4 | 0.3 | open |
| 811 | 878 | Lists: sort the selected items by name, as a command | 1 | 0.5 | 0.5 | 0.8 | 0.3 | open |
| 812 | 891 | Headings: moving one with Cmd+Control+Up takes its section along, with Option | 1 | 0.5 | 0.5 | 0.8 | 0.3 | open |
| 813 | 895 | Links: Escape while the empty address is selected takes the link marks away | 1 | 0.25 | 0.5 | 0.4 | 0.3 | open |
| 814 | 909 | Find: Option+Return in the field selects all matches | 1 | 0.5 | 0.5 | 0.8 | 0.3 | open |
| 815 | 39 | Regular expressions in find | 3 | 1 | 0.5 | 8 | 0.2 | open |
| 816 | 41 | Marks in the scroll bar where matches are | 4 | 0.5 | 0.5 | 4 | 0.2 | open |
| 817 | 60 | Versions: browse old saves | 3 | 1 | 0.5 | 8 | 0.2 | open |
| 818 | 62 | Native tabs | 5 | 1 | 0.5 | 13 | 0.2 | open |
| 819 | 84 | Footnote: jump between mark and text | 2 | 0.5 | 0.5 | 3 | 0.2 | open |
| 820 | 99 | Quick Look for Markdown files | 4 | 1 | 0.5 | 8 | 0.2 | open |
| 821 | 167 | Delete Line on an item takes its nested items if they are selected in part | 2 | 0.25 | 0.5 | 1 | 0.2 | open |
| 822 | 172 | Tidy the marks of a list: all - or all * | 1 | 0.25 | 0.8 | 1 | 0.2 | open |
| 823 | 174 | Heading made with === or --- becomes a # heading by command | 1 | 0.25 | 0.8 | 0.8 | 0.2 | open |
| 824 | 182 | Find: headings with a match get a dot in the outline | 2 | 0.5 | 0.5 | 2 | 0.2 | open |
| 825 | 184 | Find All: select each match at once | 2 | 0.5 | 0.5 | 2 | 0.2 | open |
| 826 | 208 | Export the page as HTML file | 3 | 1 | 0.5 | 6 | 0.2 | open |
| 827 | 215 | Link colour of a target that is there differs from one that is not | 2 | 0.5 | 0.5 | 3 | 0.2 | open |
| 828 | 216 | Rename a heading: links to its #name follow | 1 | 1 | 0.5 | 3 | 0.2 | open |
| 829 | 220 | Invisible blanks at a line end are shown while the caret is on that line | 3 | 0.5 | 0.5 | 3 | 0.2 | open |
| 830 | 223 | Cursor stays visible: thicker caret as a choice | 2 | 0.25 | 0.5 | 1 | 0.2 | open |
| 831 | 231 | Spelling language follows a lang line in the front matter | 1 | 0.5 | 0.5 | 1 | 0.2 | open |
| 832 | 251 | Right click on a word outside a selection does not lose the scroll place | 2 | 0.25 | 0.5 | 1 | 0.2 | open |
| 833 | 263 | Long addresses wrap at / and not in the middle of a name | 3 | 0.25 | 0.5 | 1.5 | 0.2 | open |
| 834 | 267 | Code block has one soft box, not one stripe for each line | 3 | 0.25 | 0.5 | 1.5 | 0.2 | open |
| 835 | 269 | Colours in code blocks for the most used languages | 4 | 1 | 0.5 | 10 | 0.2 | open |
| 836 | 273 | Marks are hidden until the caret is on that line | 4 | 1 | 0.5 | 13 | 0.2 | open |
| 837 | 285 | Find shows the line of the match when it is folded in the tree | 1 | 0.5 | 0.5 | 1.5 | 0.2 | open |
| 838 | 288 | Replace keeps capitals: Foo to Bar, foo to bar | 2 | 0.25 | 0.5 | 1.5 | 0.2 | open |
| 839 | 296 | File with NUL bytes opens as read only text with a note | 1 | 0.5 | 0.5 | 1.5 | 0.2 | open |
| 840 | 321 | JSON: sort the keys as a command on the source | 1 | 0.5 | 0.8 | 2 | 0.2 | open |
| 841 | 348 | A file on a disk that sleeps does not hold up the Open Recent menu | 1 | 1 | 0.5 | 2 | 0.2 | open |
| 842 | 349 | Save question says how many words would be lost | 1 | 0.25 | 0.5 | 0.5 | 0.2 | open |
| 843 | 351 | Quit while the save panel is open does not lose the choice | 1 | 0.5 | 0.5 | 1 | 0.2 | open |
| 844 | 356 | Find: long text in the field shows its start after Return | 1 | 0.25 | 0.5 | 0.5 | 0.2 | open |
| 845 | 371 | Bar typed in a table header gives the line of dashes below | 1 | 0.5 | 0.5 | 1.5 | 0.2 | open |
| 846 | 373 | Table: add a column left or right of the caret | 1 | 1 | 0.5 | 3 | 0.2 | open |
| 847 | 393 | Marking a to-do as done marks the ones below it too, with Option | 1 | 0.5 | 0.5 | 1.5 | 0.2 | open |
| 848 | 403 | Outline hides by itself in a narrow window and comes back | 2 | 0.5 | 0.5 | 2 | 0.2 | open |
| 849 | 412 | Table view: empty cells look other than cells with blanks | 1 | 0.25 | 0.5 | 0.5 | 0.2 | open |
| 850 | 415 | XML: the name of the start tag changes with the end tag | 1 | 1 | 0.5 | 3 | 0.2 | open |
| 851 | 421 | Save of a file that another program changed shows what is different | 2 | 1 | 0.5 | 4 | 0.2 | open |
| 852 | 426 | Two starts of the app with the same file show one window | 1 | 0.5 | 0.5 | 1 | 0.2 | open |
| 853 | 436 | Replace field remembers its last words after a start | 1 | 0.25 | 0.5 | 0.5 | 0.2 | open |
| 854 | 438 | Replace takes a line end and a tab in its field | 1 | 0.5 | 0.5 | 1 | 0.2 | open |
| 855 | 439 | Replace All says before it starts when it would change more than 1000 places | 1 | 0.25 | 0.5 | 0.5 | 0.2 | open |
| 856 | 443 | Go Back works in the tree and the page too | 2 | 0.5 | 0.5 | 2 | 0.2 | open |
| 857 | 452 | Outline: Page Up and Down scroll the list, not the text | 1 | 0.25 | 0.5 | 0.5 | 0.2 | open |
| 858 | 455 | Outline: double click selects the words of the heading | 1 | 0.25 | 0.5 | 0.5 | 0.2 | open |
| 859 | 459 | Outline width goes back to normal with a double click on its title | 1 | 0.25 | 0.5 | 0.5 | 0.2 | open |
| 860 | 474 | Table view: numbers have a sum in the tooltip of the status line | 1 | 0.5 | 0.5 | 1.5 | 0.2 | open |
| 861 | 493 | Typed * at a line start and Return on a list of - goes on with - | 1 | 0.25 | 0.5 | 0.5 | 0.2 | open |
| 862 | 495 | Return on a heading with a # at its end puts the new line below, not the mark | 1 | 0.25 | 0.5 | 0.5 | 0.2 | open |
| 863 | 496 | Tab on a paragraph under an item moves the paragraph into the item | 1 | 0.5 | 0.5 | 1 | 0.2 | open |
| 864 | 501 | Paste of a table from a web page gives a Markdown table | 1 | 1 | 0.5 | 2 | 0.2 | open |
| 865 | 511 | Heading keys work on === and --- headings | 1 | 0.25 | 0.8 | 0.8 | 0.2 | open |
| 866 | 514 | Highlight marks ==words== have a soft background | 1 | 0.25 | 0.5 | 0.8 | 0.2 | open |
| 867 | 515 | Keyboard keys in <kbd> have the look of code | 1 | 0.25 | 0.5 | 0.5 | 0.2 | open |
| 868 | 519 | Status line names the match of Find when the bar is closed: 3 of 17 | 1 | 0.25 | 0.5 | 0.5 | 0.2 | open |
| 869 | 527 | Open a folder in the panel: the last file of it is selected | 1 | 0.25 | 0.5 | 0.8 | 0.2 | open |
| 870 | 536 | Page zoom of a file is forgotten when another site-like page is opened, as a choice | 1 | 0.25 | 0.5 | 0.6 | 0.2 | open |
| 871 | 539 | Bold on an empty line inside a list keeps the caret between the marks after Return | 1 | 0.25 | 0.5 | 0.5 | 0.2 | open |
| 872 | 548 | Cmd+K with an address in the clipboard says so in the placeholder, without reading it before | 1 | 0.25 | 0.5 | 0.8 | 0.2 | open |
| 873 | 549 | Cmd+K on several selected lines makes a list of links | 1 | 0.25 | 0.5 | 0.8 | 0.2 | open |
| 874 | 552 | A pasted address over an image alt text goes to the image address | 1 | 0.25 | 0.5 | 0.5 | 0.2 | open |
| 875 | 560 | Find: the count has the number at once also for a text of 10 MB, by a search in parts | 1 | 0.5 | 0.5 | 1.5 | 0.2 | open |
| 876 | 566 | Find in the tree: Return opens the row and shows its place in the source on Cmd+Return | 1 | 0.25 | 0.5 | 0.6 | 0.2 | open |
| 877 | 568 | Replace: preview of the next change in the count label | 1 | 0.25 | 0.5 | 0.8 | 0.2 | open |
| 878 | 571 | Status line: the language of a code block when the caret is in it | 1 | 0.25 | 0.5 | 0.6 | 0.2 | open |
| 879 | 574 | VoiceOver: headings of the source are in the rotor | 1 | 1 | 0.5 | 2 | 0.2 | open |
| 880 | 585 | Heading 1 on a line in bold takes the bold marks away | 1 | 0.25 | 0.5 | 0.5 | 0.2 | open |
| 881 | 599 | Table: paste of cells from a table view goes in as a Markdown table | 1 | 0.5 | 0.5 | 1 | 0.2 | open |
| 882 | 601 | Image line: size of the picture in the tooltip | 1 | 0.25 | 0.5 | 0.8 | 0.2 | open |
| 883 | 604 | Paste shows for a moment what came in, by a soft colour | 1 | 0.25 | 0.5 | 0.6 | 0.2 | open |
| 884 | 605 | Copy with a caret in a table takes the cell when nothing is selected | 1 | 0.25 | 0.5 | 0.5 | 0.2 | open |
| 885 | 617 | Last window state per kind of file: the outline is hidden for CSV and shown for Markdown | 1 | 0.25 | 0.5 | 0.6 | 0.2 | open |
| 886 | 623 | Key press in a line of 1 MB stays under 16 ms | 1 | 1 | 0.5 | 2 | 0.2 | open |
| 887 | 633 | A third typed * round selected words makes them bold and italic, a fourth goes back to plain | 1 | 0.25 | 0.5 | 0.5 | 0.2 | open |
| 888 | 634 | A typed quote mark round selected words follows the curly style of the document | 1 | 0.25 | 0.5 | 0.6 | 0.2 | open |
| 889 | 659 | Title of a saved file shows its first heading behind the name, as a choice | 1 | 0.25 | 0.5 | 0.5 | 0.2 | open |
| 890 | 673 | List: the number of a new item has the same width as the one above, for 9 to 10 | 1 | 0.25 | 0.5 | 0.5 | 0.2 | open |
| 891 | 675 | List: letters as in a) b) go on with Return | 1 | 0.25 | 0.5 | 0.6 | 0.2 | no (a) is no list in Markdown) |
| 892 | 701 | Outline: the number of words below a heading in grey, as a choice | 1 | 0.25 | 0.5 | 0.8 | 0.2 | open |
| 893 | 746 | Tab with words selected in a table row goes to the next cell, once cells have a Tab at all | 1 | 0.5 | 0.5 | 1 | 0.2 | open |
| 894 | 747 | Tab on selected lines leaves the lines of a code fence alone when only a part of the block is selected | 1 | 0.25 | 0.5 | 0.6 | 0.2 | open |
| 895 | 793 | Quote: Backspace at the start of its last line also ends a line that only hangs on it | 1 | 0.25 | 0.5 | 0.5 | 0.2 | open |
| 896 | 872 | Selection: a second Cmd+A in a code block goes from the block to the text | 1 | 0.25 | 0.5 | 0.5 | 0.2 | open |
| 897 | 873 | Selection: Control+Shift+Cmd+Right grows from word to sentence to paragraph | 1 | 0.5 | 0.5 | 1.2 | 0.2 | open |
| 898 | 885 | To-do: all done items go to the end of the list by a command | 1 | 0.5 | 0.5 | 1 | 0.2 | open |
| 899 | 899 | Code: a fence typed in front of selected lines puts the closing one behind them | 1 | 0.25 | 0.5 | 0.5 | 0.2 | open |
| 900 | 901 | Code: the block of the caret can be sent to a file by a command | 1 | 0.25 | 0.5 | 0.6 | 0.2 | open |
| 901 | 910 | Find: a search in a table view of a number finds 1,000 for 1000 | 1 | 0.25 | 0.5 | 0.5 | 0.2 | open |
| 902 | 921 | Save: Export as HTML by the clipboard, for a mail | 1 | 0.5 | 0.5 | 1.5 | 0.2 | open |
| 903 | 45 | Outline rows can be moved by drag, the section moves too | 2 | 1 | 0.5 | 8 | 0.1 | open |
| 904 | 50 | Focus mode dims other paragraphs | 2 | 0.5 | 0.5 | 4 | 0.1 | open |
| 905 | 98 | Shortcuts and AppleScript: open, read and set text | 2 | 1 | 0.5 | 8 | 0.1 | open |
| 906 | 196 | Outline marks headings that jump a level | 1 | 0.25 | 0.5 | 1 | 0.1 | open |
| 907 | 209 | Template: new document starts with a text the user keeps | 1 | 0.5 | 0.5 | 2 | 0.1 | open |
| 908 | 212 | Warn at save if two headings have the same name and a link points there | 1 | 0.25 | 0.5 | 2 | 0.1 | open |
| 909 | 221 | Blanks that Markdown reads as tabs are the same width as in GitHub | 1 | 0.25 | 0.5 | 1 | 0.1 | open |
| 910 | 252 | Services and Share get the text without Markdown marks | 1 | 0.5 | 0.5 | 3 | 0.1 | open |
| 911 | 259 | Drag of selected text shows where it will land by a caret, never in a mark | 1 | 0.25 | 0.5 | 2 | 0.1 | open |
| 912 | 265 | Table wider than the window scrolls or wraps with a hint | 2 | 0.5 | 0.5 | 4 | 0.1 | open |
| 913 | 279 | Outline has a filter for to-dos that are open | 1 | 0.5 | 0.5 | 2 | 0.1 | open |
| 914 | 283 | Find in code blocks only, or outside them only | 1 | 0.5 | 0.5 | 2 | 0.1 | open |
| 915 | 294 | Files over 1 GB say how long the load takes | 1 | 0.25 | 0.5 | 1 | 0.1 | open |
| 916 | 360 | Caret goes to a new line by itself when Return is pressed on a heading in the outline | 1 | 0.25 | 0.5 | 1 | 0.1 | open |
| 917 | 368 | Drag of selected lines puts them on lines of their own | 1 | 0.5 | 0.5 | 2 | 0.1 | open |
| 918 | 372 | Shift+Tab in a table goes one cell back | 1 | 0.5 | 0.5 | 2 | 0.1 | open |
| 919 | 378 | Move Line carries the line over an empty line in one step | 1 | 0.25 | 0.5 | 1 | 0.1 | open |
| 920 | 385 | Code block command takes the language from the last block in the document | 1 | 0.25 | 0.5 | 1 | 0.1 | open |
| 921 | 399 | Copy the word count with a click | 1 | 0.25 | 0.5 | 1 | 0.1 | open |
| 922 | 404 | Outline of a JSON file shows the top keys only when it is very long | 1 | 0.5 | 0.5 | 2 | 0.1 | open |
| 923 | 418 | A file that grows reloads only its new part | 1 | 0.5 | 0.5 | 3 | 0.1 | open |
| 924 | 427 | Command line: medit - reads the text from the pipe into the reader view | 1 | 0.5 | 0.5 | 2 | 0.1 | open |
| 925 | 473 | Table view: a column with only one value for all rows can be hidden | 1 | 0.25 | 0.5 | 1.5 | 0.1 | open |
| 926 | 488 | XML: attributes one on each line, as a choice of the tidy text | 1 | 0.25 | 0.5 | 1 | 0.1 | open |
| 927 | 572 | Status line: a file in a git folder shows the name of the branch | 1 | 0.25 | 0.5 | 1.5 | 0.1 | open |
| 928 | 588 | A list item with a very long text folds to one line with a key | 1 | 0.25 | 0.5 | 2 | 0.1 | open |
