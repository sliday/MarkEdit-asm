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
| 11 | 959 | To-do: a new item behind a done one starts with an open box | 3 | 0.5 | 1 | 0.1 | 15.0 | done (was there already) |
| 12 | 25 | Check Spelling While Typing in the Edit menu | 5 | 0.5 | 1 | 0.2 | 12.5 | done |
| 13 | 104 | Spelling choice remembered | 5 | 0.5 | 1 | 0.2 | 12.5 | done |
| 14 | 229 | Spell checking leaves code, addresses and Markdown marks alone | 5 | 1 | 1 | 0.4 | 12.5 | done |
| 15 | 676 | List: a selected part of a list moves by Tab as a whole and stays selected | 3 | 0.5 | 0.8 | 0.1 | 12.0 | done (was there already) |
| 16 | 4 | Open Recent menu | 8 | 2 | 1 | 1.5 | 10.7 | done |
| 17 | 13 | Copy File Path | 4 | 0.5 | 1 | 0.2 | 10.0 | done |
| 18 | 16 | Paste a web address over selected words: makes a link | 6 | 1 | 1 | 0.6 | 10.0 | done |
| 19 | 17 | Type * _ ` ( [ or a quote mark with words selected: goes round them | 6 | 1 | 1 | 0.6 | 10.0 | done |
| 20 | 67 | Revert to Saved | 4 | 1 | 1 | 0.4 | 10.0 | done |
| 21 | 79 | Insert link with Cmd+K | 6 | 1 | 1 | 0.6 | 10.0 | done |
| 22 | 129 | Control+Return and Shift+Return: a new line inside the same item or quote, never the invisible U+2028 | 4 | 1 | 1 | 0.4 | 10.0 | done |
| 23 | 130 | Option+Space right behind #, - or > becomes a plain space: a no-break space makes no heading | 4 | 1 | 1 | 0.4 | 10.0 | done |
| 24 | 290 | Save with no change does not touch the date, and says nothing | 4 | 0.25 | 1 | 0.1 | 10.0 | done (was there already) |
| 25 | 312 | Menu search of macOS finds each command: Help menu is there | 4 | 0.5 | 1 | 0.2 | 10.0 | done |
| 26 | 333 | Open... asks about unsaved text only after a file was chosen, not before | 3 | 1 | 1 | 0.3 | 10.0 | done |
| 27 | 651 | Find: a search for one letter in 10 MB does not colour more than the screen | 2 | 0.5 | 1 | 0.1 | 10.0 | done (was there already) |
| 28 | 660 | The save question of a new document names it by its heading | 2 | 0.5 | 1 | 0.1 | 10.0 | done |
| 29 | 723 | Reload: a file with the same bytes and a new date keeps the undo steps | 2 | 0.5 | 1 | 0.1 | 10.0 | done (was there already) |
| 30 | 753 | A click behind the last line puts the caret at the end of the text | 4 | 0.25 | 1 | 0.1 | 10.0 | done (was there already) |
| 31 | 786 | Tree: copy of a closed row takes all of its content | 2 | 0.5 | 1 | 0.1 | 10.0 | done (was there already) |
| 32 | 813 | Find: a match under the find bar scrolls to where it can be read | 2 | 0.5 | 1 | 0.1 | 10.0 | done (was there already) |
| 33 | 824 | Save: a text with no line end at its end stays as it is, no byte is added | 2 | 0.5 | 1 | 0.1 | 10.0 | done (was there already) |
| 34 | 881 | Lists: Return in the middle of an item splits it into two items | 4 | 0.25 | 1 | 0.1 | 10.0 | done (was there already) |
| 35 | 893 | Links: a reference such as [words][1] opens by Cmd+click at its address | 2 | 0.5 | 1 | 0.1 | 10.0 | done (was there already) |
| 36 | 923 | Files: a file dropped on the Dock icon opens | 2 | 0.5 | 1 | 0.1 | 10.0 | done (was there already) |
| 37 | 924 | Files: an unknown ending with text inside opens as plain text | 2 | 0.5 | 1 | 0.1 | 10.0 | done (was there already) |
| 38 | 3 | Text size: Cmd+Plus, Cmd+Minus, Cmd+0, remembered | 7 | 2 | 1 | 1.5 | 9.3 | done |
| 39 | 7 | File changed by another program: reload by itself if there are no edits, keep caret and scroll | 7 | 2 | 1 | 1.5 | 9.3 | done |
| 40 | 1 | Return continues a list, to-do or quote; on an empty item it ends it | 9 | 2 | 1 | 2 | 9.0 | done |
| 41 | 20 | Mark a to-do as done with a key | 5 | 1 | 1 | 0.6 | 8.3 | done |
| 42 | 131 | Cmd+click on the box of a to-do marks it as done or open, the caret stays | 5 | 1 | 1 | 0.6 | 8.3 | done |
| 43 | 329 | Bold and the like on a whole selected item, quote or heading line leave its marker outside | 4 | 1 | 1 | 0.5 | 8.0 | done |
| 44 | 330 | Bold and the like go off when the marks are selected with the words | 4 | 1 | 1 | 0.5 | 8.0 | done |
| 45 | 331 | Opening the file that is open already asks nothing: edits and undo history stay | 4 | 1 | 1 | 0.5 | 8.0 | done |
| 46 | 429 | Reopen the last file with Cmd+Shift+T, after New or after another file was opened | 4 | 1 | 1 | 0.5 | 8.0 | done |
| 47 | 562 | Find: Shift+Return goes to the match before | 4 | 0.5 | 0.8 | 0.2 | 8.0 | done (was there already) |
| 48 | 11 | Word count in the status line tooltip, for the selection too | 6 | 1 | 1 | 0.8 | 7.5 | done |
| 49 | 133 | Jump to Selection with Cmd+J: scrolls the caret to the middle | 3 | 0.25 | 1 | 0.1 | 7.5 | done |
| 50 | 158 | Return in JSON, XML and HTML keeps the margin | 3 | 1 | 1 | 0.4 | 7.5 | done |
| 51 | 447 | Go to Line puts the line in the middle, not at the edge | 3 | 0.5 | 1 | 0.2 | 7.5 | done |
| 52 | 752 | Up in the first line goes to its start, Down in the last line to its end | 3 | 0.25 | 1 | 0.1 | 7.5 | done (was there already) |
| 53 | 791 | Heading: Return in the middle of a heading gives the second half as plain text | 3 | 0.25 | 1 | 0.1 | 7.5 | done (was there already) |
| 54 | 799 | List: Tab on the last empty item moves it in, Return on it moves it out again | 3 | 0.25 | 1 | 0.1 | 7.5 | done (was there already) |
| 55 | 874 | Selection keeps its colour while the find bar has the keys | 3 | 0.25 | 1 | 0.1 | 7.5 | done (was there already) |
| 56 | 907 | Find: Cmd+F twice selects the text in the field again | 3 | 0.25 | 1 | 0.1 | 7.5 | done (was there already) |
| 57 | 911 | Find: the marks of the matches go when the bar closes | 3 | 0.25 | 1 | 0.1 | 7.5 | done (was there already) |
| 58 | 926 | Window: the window title has the mark of an edited file | 3 | 0.25 | 1 | 0.1 | 7.5 | done (was there already) |
| 59 | 970 | Edit menu: items stand in the order of TextEdit | 3 | 0.25 | 1 | 0.1 | 7.5 | done |
| 60 | 972 | Edit menu: Emoji & Symbols is there with its key | 3 | 0.25 | 1 | 0.1 | 7.5 | done (was there already) |
| 61 | 1023 | Files: Open Recent keeps the order by the last use, not by the name | 3 | 0.25 | 1 | 0.1 | 7.5 | done (was there already) |
| 62 | 1024 | Window: Cmd+W on an empty Untitled asks nothing | 3 | 0.25 | 1 | 0.1 | 7.5 | done (was there already) |
| 63 | 119 | Cmd+click on #name goes to the heading, on a text file next to the document opens it | 4 | 1 | 1 | 0.6 | 6.7 | done |
| 64 | 134 | Save As starts in the folder of the document, a new one in the last folder | 5 | 0.5 | 0.8 | 0.3 | 6.7 | done |
| 65 | 135 | Open... starts in the folder of the document | 5 | 0.5 | 0.8 | 0.3 | 6.7 | done |
| 66 | 430 | Show or hide the outline: the line on top stays on top, though the text has another width | 4 | 0.5 | 1 | 0.3 | 6.7 | done |
| 67 | 155 | Return in a code block keeps the margin of the line | 5 | 1 | 1 | 0.8 | 6.2 | done |
| 68 | 181 | Find: the match is shown in the middle, not at the edge | 6 | 0.5 | 0.8 | 0.4 | 6.0 | done |
| 69 | 638 | A pasted www. address without https:// makes a link too | 3 | 0.5 | 0.8 | 0.2 | 6.0 | done |
| 70 | 730 | Duplicate Line keeps the caret in its column in the new line | 3 | 0.5 | 0.8 | 0.2 | 6.0 | done (was there already) |
| 71 | 29 | Edit > Transformations: upper case, lower case, capitals | 2 | 0.5 | 1 | 0.2 | 5.0 | done |
| 72 | 115 | Copy the bare value of a tree row, without key and quotes | 3 | 1 | 1 | 0.6 | 5.0 | done |
| 73 | 132 | Backspace right behind a list marker takes the whole marker away | 6 | 0.5 | 1 | 0.6 | 5.0 | done |
| 74 | 162 | Heading key pressed again gives a plain line back | 4 | 0.5 | 1 | 0.4 | 5.0 | done (was there already) |
| 75 | 191 | Outline row under the pointer shows the full title when it is cut | 4 | 0.25 | 1 | 0.2 | 5.0 | done (was there already) |
| 76 | 199 | Status line shows Read Only for a file without write rights, before the first edit | 3 | 1 | 1 | 0.6 | 5.0 | done |
| 77 | 281 | Find bar remembers its text when it is closed and opened | 4 | 0.25 | 1 | 0.2 | 5.0 | done (was there already) |
| 78 | 332 | The question before unsaved text goes away names the file | 3 | 0.5 | 1 | 0.3 | 5.0 | done |
| 79 | 431 | Window resize and full screen: the line on top stays on top | 5 | 0.5 | 1 | 0.5 | 5.0 | done |
| 80 | 432 | Replace field: Return replaces this match and goes to the next, Tab goes to the find field | 3 | 0.5 | 1 | 0.3 | 5.0 | done |
| 81 | 433 | Replace All keeps the caret in its words and the place on screen | 3 | 0.5 | 1 | 0.3 | 5.0 | done |
| 82 | 453 | Outline: the row of the caret is in view when the outline opens | 3 | 0.5 | 1 | 0.3 | 5.0 | done |
| 83 | 579 | Outline: setext and # headings look the same | 2 | 0.25 | 1 | 0.1 | 5.0 | done (was there already) |
| 84 | 607 | Drag the small icon in the title bar gives the file to another app | 2 | 0.25 | 1 | 0.1 | 5.0 | done (was there already) |
| 85 | 661 | Window menu and Mission Control show the heading of a new document | 2 | 0.25 | 1 | 0.1 | 5.0 | done |
| 86 | 722 | Save: no .medit file stays behind after an error | 1 | 0.5 | 1 | 0.1 | 5.0 | done (was there already) |
| 87 | 738 | Delete Line pressed many times is one undo step per line, never more | 2 | 0.25 | 1 | 0.1 | 5.0 | done (was there already) |
| 88 | 739 | Backspace at the start of a line behind an empty line takes the empty line, never the words | 2 | 0.25 | 1 | 0.1 | 5.0 | done (was there already) |
| 89 | 750 | Left and Right arrow on a selection made by Find go to its two ends | 2 | 0.25 | 1 | 0.1 | 5.0 | done (was there already) |
| 90 | 763 | A pasted address over the words of a heading keeps the heading in the outline | 2 | 0.25 | 1 | 0.1 | 5.0 | done (was there already) |
| 91 | 779 | Table view: the file ends without a line end and the last row is still there: a test | 1 | 0.5 | 1 | 0.1 | 5.0 | done (was there already) |
| 92 | 797 | List: Return on an item that is only a link or an image goes on with a new item | 2 | 0.25 | 1 | 0.1 | 5.0 | done (was there already) |
| 93 | 817 | Outline: a drag of the divider does not move the line on top of the text | 2 | 0.25 | 1 | 0.1 | 5.0 | done (was there already) |
| 94 | 827 | Window: the text column stays in the middle when the outline is hidden in full screen | 2 | 0.25 | 1 | 0.1 | 5.0 | done (was there already) |
| 95 | 834 | Control+K in an item takes the words and leaves the line end | 2 | 0.25 | 1 | 0.1 | 5.0 | done (was there already) |
| 96 | 837 | Backspace at the first word of a wrapped item works as on a short one | 2 | 0.25 | 1 | 0.1 | 5.0 | done (was there already) |
| 97 | 843 | Paste of a to-do list into an empty bullet keeps the boxes | 2 | 0.25 | 1 | 0.1 | 5.0 | done (was there already) |
| 98 | 846 | Paste of lines into a heading keeps only the first one in the heading | 2 | 0.25 | 1 | 0.1 | 5.0 | done (was there already) |
| 99 | 852 | Paste into Go to Line takes a whole line of grep output | 1 | 0.5 | 1 | 0.1 | 5.0 | done |
| 100 | 871 | Selection: Cmd+Shift+Up and Down reach the ends of a long text at once | 2 | 0.25 | 1 | 0.1 | 5.0 | done (was there already) |
| 101 | 879 | Lists: bullets of nested levels keep the sign that the list has | 2 | 0.25 | 1 | 0.1 | 5.0 | done (was there already) |
| 102 | 887 | Quotes: Return at the end of the last line of a pasted quote goes on with its mark | 2 | 0.25 | 1 | 0.1 | 5.0 | done (was there already) |
| 103 | 906 | Find: Escape puts the caret at the match, not at the place before the search | 2 | 0.25 | 1 | 0.1 | 5.0 | done (was there already) |
| 104 | 908 | Find: the bar says 0 of 0 never, it says Not found | 2 | 0.25 | 1 | 0.1 | 5.0 | done (was there already) |
| 105 | 913 | Outline: the arrow keys show the heading in the text while they move | 2 | 0.25 | 1 | 0.1 | 5.0 | done (was there already) |
| 106 | 922 | Files: the Dock menu of the app has the last files | 2 | 0.25 | 1 | 0.1 | 5.0 | done (was there already) |
| 107 | 928 | Speed: a paste of 10,000 lines into a quote is one edit and one parse | 1 | 0.5 | 1 | 0.1 | 5.0 | done |
| 108 | 934 | To-do: a box given to a list of items keeps the selection on its words | 2 | 0.25 | 1 | 0.1 | 5.0 | done |
| 109 | 936 | Paste and Match Style of a * over selected words replaces them, it does not go round them | 1 | 0.5 | 1 | 0.1 | 5.0 | done |
| 110 | 937 | Option+Up in a list still goes from line to line, with no stop at the marker | 2 | 0.25 | 1 | 0.1 | 5.0 | done |
| 111 | 938 | Status line: the number of lines counts a selected line end as part of its line | 2 | 0.25 | 1 | 0.1 | 5.0 | done |
| 112 | 947 | Select Line, then Cmd+C and Cmd+V puts the copy on a line of its own | 2 | 0.25 | 1 | 0.1 | 5.0 | no (a paste goes over the selected line, as in each app; Duplicate Line does this) |
| 113 | 949 | Join Lines goes on from the joint: three presses join three lines | 2 | 0.25 | 1 | 0.1 | 5.0 | done (was there already) |
| 114 | 953 | Join Lines: a hard break of two blanks becomes one blank | 2 | 0.25 | 1 | 0.1 | 5.0 | done (was there already) |
| 115 | 956 | To-do: a second Cmd+Return on an item that got its box a moment ago marks it, a third opens it | 2 | 0.25 | 1 | 0.1 | 5.0 | done (was there already) |
| 116 | 975 | Edit menu: Spelling words of a text can be learned from the right click | 2 | 0.25 | 1 | 0.1 | 5.0 | done (was there already) |
| 117 | 976 | Paste and Match Style into a quote or an item puts the text in as it is, with no marks | 1 | 0.5 | 1 | 0.1 | 5.0 | done |
| 118 | 979 | Paste of one line with a list marker into an empty item takes its place too | 2 | 0.25 | 1 | 0.1 | 5.0 | done (was there already) |
| 119 | 984 | Copy of part of a line in a code block gives plain text with no fence | 2 | 0.25 | 1 | 0.1 | 5.0 | done (was there already) |
| 120 | 988 | Delete Line with a selection that ends at a line start leaves the next line | 2 | 0.25 | 1 | 0.1 | 5.0 | done (was there already) |
| 121 | 999 | Return on a line of only > and blanks ends the quote with an empty line | 2 | 0.25 | 1 | 0.1 | 5.0 | done (was there already) |
| 122 | 1000 | Tab at the end of a line of text gives a tab and does not move the line | 2 | 0.25 | 1 | 0.1 | 5.0 | done (was there already) |
| 123 | 1027 | Speed: Cmd+Return on 10,000 items is one edit and one parse | 1 | 0.5 | 1 | 0.1 | 5.0 | done |
| 124 | 2 | Tab and Shift+Tab indent and outdent list items and selected lines | 7 | 1 | 1 | 1.5 | 4.7 | done |
| 125 | 40 | Find count shows the current match: 3 of 17 | 7 | 0.5 | 1 | 0.8 | 4.4 | done (was there already) |
| 126 | 56 | Outline width and state remembered | 7 | 0.5 | 1 | 0.8 | 4.4 | done |
| 127 | 103 | Return on an empty nested item goes out one level first | 5 | 0.5 | 1 | 0.6 | 4.2 | done |
| 128 | 161 | Bold on a caret with no selection takes the word around it | 5 | 0.5 | 1 | 0.6 | 4.2 | done |
| 129 | 10 | Go to Line with Cmd+L | 4 | 1 | 1 | 1 | 4.0 | done |
| 130 | 32 | Delete Line | 4 | 0.5 | 1 | 0.5 | 4.0 | done |
| 131 | 113 | Tree: caret in the source goes to the row that was selected | 4 | 1 | 0.8 | 0.8 | 4.0 | done |
| 132 | 192 | Outline keeps the heading of the caret in view | 5 | 0.5 | 0.8 | 0.5 | 4.0 | done (was there already) |
| 133 | 302 | Recent files show the folder if two names are the same | 4 | 0.5 | 1 | 0.5 | 4.0 | done |
| 134 | 454 | Outline: a click on the row that is selected goes to its heading again | 3 | 0.5 | 0.8 | 0.3 | 4.0 | done (was there already) |
| 135 | 460 | Divider between outline and text is easy to catch: 8 points wide for the mouse | 3 | 0.5 | 0.8 | 0.3 | 4.0 | done |
| 136 | 477 | Tree: left key on a closed row goes to its parent | 3 | 0.5 | 0.8 | 0.3 | 4.0 | done (was there already) |
| 137 | 563 | Find: Cmd+Return selects the match and closes the bar | 3 | 0.5 | 0.8 | 0.3 | 4.0 | done |
| 138 | 584 | Heading keys keep the caret at its letter | 3 | 0.5 | 0.8 | 0.3 | 4.0 | done (was there already) |
| 139 | 586 | Return in front of a heading puts an empty line above and keeps the heading whole | 3 | 0.5 | 0.8 | 0.3 | 4.0 | done (was there already) |
| 140 | 608 | Save: when the disk is full the text stays edited and the note says why | 1 | 2 | 0.8 | 0.4 | 4.0 | done (was there already) |
| 141 | 621 | Start time stays under 100 ms: a test that says so | 5 | 0.5 | 0.8 | 0.5 | 4.0 | open |
| 142 | 653 | Find in the text goes on when Cmd+G is pressed from the outline | 2 | 0.5 | 0.8 | 0.2 | 4.0 | done (was there already) |
| 143 | 678 | Heading: Backspace right behind # and a blank takes the marks away | 3 | 0.5 | 0.8 | 0.3 | 4.0 | done |
| 144 | 683 | Quote: Cmd+Quote on an empty line starts a quote and keeps the caret behind the mark | 2 | 0.5 | 0.8 | 0.2 | 4.0 | done (was there already) |
| 145 | 729 | Delete Line keeps the caret in its column, like the original | 3 | 0.5 | 0.8 | 0.3 | 4.0 | done |
| 146 | 789 | Heading: Backspace behind the marks of an empty heading takes only one character, so that the level can be typed again | 2 | 0.25 | 0.8 | 0.1 | 4.0 | done |
| 147 | 823 | Status line: digits of one width, so that the text does not shake while typing | 4 | 0.25 | 0.8 | 0.2 | 4.0 | done (was there already) |
| 148 | 830 | Control+A goes to the first word of an item, a second time to the start of the line | 2 | 0.5 | 0.8 | 0.2 | 4.0 | done |
| 149 | 868 | Status line: the number of selected lines when more than one is selected | 3 | 0.5 | 0.8 | 0.3 | 4.0 | done |
| 150 | 929 | Control+Shift+A in an item selects up to its first word | 2 | 0.5 | 0.8 | 0.2 | 4.0 | done |
| 151 | 930 | Shift+Right after Cmd+Shift+Left gives the letters at the left end back, one for one | 2 | 0.5 | 0.8 | 0.2 | 4.0 | done |
| 152 | 935 | To-do: an empty bullet gets its box and the caret stands behind it | 2 | 0.5 | 0.8 | 0.2 | 4.0 | done |
| 153 | 27 | Window menu lists the window, Services menu works | 3 | 0.25 | 1 | 0.2 | 3.8 | done |
| 154 | 55 | Keep Window on Top | 3 | 0.5 | 1 | 0.4 | 3.8 | done |
| 155 | 303 | Recent files that are gone are left out of the menu | 3 | 0.5 | 1 | 0.4 | 3.8 | done |
| 156 | 483 | Tree: empty objects and lists have no triangle | 3 | 0.25 | 1 | 0.2 | 3.8 | done (was there already) |
| 157 | 510 | Heading key on an empty line gives the marks and waits for words | 3 | 0.25 | 1 | 0.2 | 3.8 | done (was there already) |
| 158 | 15 | Caret and scroll come back when a file opens again | 7 | 1 | 0.8 | 1.5 | 3.7 | done |
| 159 | 18 | Move Line Up and Down | 5 | 1 | 1 | 1.5 | 3.3 | done |
| 160 | 31 | Duplicate Line | 4 | 0.5 | 1 | 0.6 | 3.3 | done |
| 161 | 46 | Cmd+Option+Up and Down go to the previous and next heading | 4 | 0.5 | 1 | 0.6 | 3.3 | done |
| 162 | 81 | Insert code block command | 4 | 0.5 | 1 | 0.6 | 3.3 | done |
| 163 | 136 | Double-space gives no full stop: two spaces at a line end are a line break in Markdown | 4 | 1 | 0.5 | 0.6 | 3.3 | open (did not happen in a test with macOS 26; look again on a report) |
| 164 | 232 | Pinch on the trackpad changes the text size | 4 | 0.5 | 1 | 0.6 | 3.3 | done |
| 165 | 240 | Format commands trim blanks at the ends of the selected words | 5 | 0.5 | 0.8 | 0.6 | 3.3 | done |
| 166 | 246 | Edit the address of the link at the caret: Cmd+K selects it | 4 | 0.5 | 1 | 0.6 | 3.3 | done |
| 167 | 292 | Save As adds .md if the user types no ending | 4 | 0.5 | 1 | 0.6 | 3.3 | open (the panel asks before it writes over a file; the added ending must ask too) |
| 168 | 499 | Paste of text with CR line ends gives plain line ends | 2 | 0.5 | 1 | 0.3 | 3.3 | done (was there already) |
| 169 | 625 | Battery: no timer runs when the window is not used | 5 | 0.25 | 0.8 | 0.3 | 3.3 | done (was there already) |
| 170 | 1005 | Links: an address with a ) at its end from a sentence opens without it | 2 | 0.5 | 1 | 0.3 | 3.3 | open |
| 171 | 121 | Go back to the place before a jump (heading, link, line) | 4 | 1 | 0.8 | 1 | 3.2 | done |
| 172 | 467 | Scroll place of the text survives Reader View and back in one key | 4 | 0.5 | 0.8 | 0.5 | 3.2 | done (was there already) |
| 173 | 614 | Reload of a file that another program writes in steps waits for the last step | 2 | 1 | 0.8 | 0.5 | 3.2 | open |
| 174 | 755 | A double click on a word leaves the ** and ` round it out of the selection | 4 | 0.5 | 0.8 | 0.5 | 3.2 | open |
| 175 | 22 | Last line can scroll up to the middle of the window | 6 | 0.5 | 0.8 | 0.8 | 3.0 | open (an inset in AppKit keeps the caret in the middle for good; needs another way) |
| 176 | 38 | Replace and Replace All | 6 | 2 | 1 | 4 | 3.0 | done |
| 177 | 66 | Edited dot and title stay right after undo to the saved text | 6 | 0.25 | 1 | 0.5 | 3.0 | done (was there already) |
| 178 | 80 | Insert image command | 3 | 0.5 | 1 | 0.5 | 3.0 | done |
| 179 | 110 | Copy Path of Node: jq style for JSON, XPath style for XML and HTML | 3 | 1 | 1 | 1 | 3.0 | done |
| 180 | 203 | Duplicate the document as an untitled copy | 3 | 0.5 | 1 | 0.5 | 3.0 | open |
| 181 | 244 | Link command with an address selected puts it in the address place | 3 | 0.5 | 1 | 0.5 | 3.0 | done (was there already) |
| 182 | 282 | Find bar: clear button and Cmd+A work as in other apps | 3 | 0.25 | 0.8 | 0.2 | 3.0 | done (was there already) |
| 183 | 291 | Save As changes the kind by the name and keeps the caret place | 3 | 0.5 | 0.8 | 0.4 | 3.0 | done (was there already) |
| 184 | 306 | Window title has the first heading for a new document | 3 | 0.5 | 0.8 | 0.4 | 3.0 | done |
| 185 | 359 | Text that was found stays selected after Escape | 3 | 0.5 | 1 | 0.5 | 3.0 | done (was there already) |
| 186 | 540 | Backspace between empty ** ** or a backtick pair takes both sides away | 3 | 0.5 | 0.8 | 0.4 | 3.0 | done |
| 187 | 559 | Find: a match behind the end wraps with a small sign, so that the reader knows | 3 | 0.5 | 0.8 | 0.4 | 3.0 | done |
| 188 | 593 | Quote: Return twice leaves one empty line, not a line with > alone | 3 | 0.5 | 0.8 | 0.4 | 3.0 | done (was there already) |
| 189 | 743 | Cmd+Backspace in an item takes the words and leaves the marker, a second one takes the marker | 3 | 0.5 | 0.8 | 0.4 | 3.0 | done |
| 190 | 820 | Status line: a click on Ln and Col opens Go to Line | 3 | 0.5 | 0.8 | 0.4 | 3.0 | done |
| 191 | 829 | Cmd+Shift+Left in an item selects up to its first word, not the marker | 3 | 0.5 | 0.8 | 0.4 | 3.0 | done |
| 192 | 884 | To-do: Cmd+Return on a bullet gives it a box | 3 | 0.5 | 0.8 | 0.4 | 3.0 | done |
| 193 | 21 | Cmd+click opens a link | 7 | 1 | 0.8 | 2 | 2.8 | done |
| 194 | 90 | CSV: copy selected rows | 5 | 1 | 0.8 | 1.5 | 2.7 | done (was there already) |
| 195 | 101 | Reload also while the window is not active, by a file watch | 4 | 1 | 1 | 1.5 | 2.7 | open |
| 196 | 177 | Find text is shared with other apps through the find pasteboard | 4 | 0.5 | 0.8 | 0.6 | 2.7 | open |
| 197 | 179 | Find goes on from the place on screen, not from an old caret far away | 4 | 0.5 | 0.8 | 0.6 | 2.7 | done |
| 198 | 237 | Undo scrolls to the place that changed | 4 | 0.5 | 0.8 | 0.6 | 2.7 | done (was there already) |
| 199 | 396 | Status line keeps its width while numbers change: digits of one width | 4 | 0.25 | 0.8 | 0.3 | 2.7 | done (was there already) |
| 200 | 497 | Tab with words selected in one line does not replace them | 2 | 0.5 | 0.8 | 0.3 | 2.7 | done |
| 201 | 513 | Quote key on a line in a quote takes one level away | 2 | 0.5 | 0.8 | 0.3 | 2.7 | done (was there already) |
| 202 | 533 | Copy the place of the caret as name:line:column | 2 | 0.5 | 0.8 | 0.3 | 2.7 | open |
| 203 | 543 | A typed ~ round selected words, twice, strikes them through | 2 | 0.5 | 0.8 | 0.3 | 2.7 | done |
| 204 | 550 | A pasted mail address over words makes a mailto: link | 2 | 0.5 | 0.8 | 0.3 | 2.7 | done |
| 205 | 594 | Quote of the selection keeps empty lines in it as > lines | 2 | 0.5 | 0.8 | 0.3 | 2.7 | open |
| 206 | 618 | First start: an empty text with a hint line in the status line, no welcome window | 2 | 0.5 | 0.8 | 0.3 | 2.7 | open |
| 207 | 682 | Quote: Backspace at its start takes one level away | 2 | 0.5 | 0.8 | 0.3 | 2.7 | done |
| 208 | 708 | Table view: Cmd+A and Cmd+C copy the whole table with its titles | 2 | 0.5 | 0.8 | 0.3 | 2.7 | done |
| 209 | 710 | Tree: typed letters go to the next key that starts with them | 2 | 0.5 | 0.8 | 0.3 | 2.7 | open |
| 210 | 725 | Close with Cmd+W asks as Quit does, and leaves the app with no window that cannot come back | 2 | 0.5 | 0.8 | 0.3 | 2.7 | done (was there already) |
| 211 | 732 | Select Line a second time adds the line below | 2 | 0.5 | 0.8 | 0.3 | 2.7 | done |
| 212 | 736 | Join Lines on a selection of several lines joins them all | 2 | 0.5 | 0.8 | 0.3 | 2.7 | done (was there already) |
| 213 | 741 | Option+Backspace behind a list marker takes the marker and no word of the line above | 2 | 0.5 | 0.8 | 0.3 | 2.7 | done |
| 214 | 766 | Paste with Option+Shift+Cmd+V never makes a link | 2 | 0.5 | 0.8 | 0.3 | 2.7 | done |
| 215 | 851 | Paste into the find field takes only the first line | 2 | 0.5 | 0.8 | 0.3 | 2.7 | open |
| 216 | 916 | Reader: Escape goes back to the source when no find bar is open | 2 | 0.5 | 0.8 | 0.3 | 2.7 | open |
| 217 | 1001 | Tab on an item that has no item above gives a quiet beep, not a code block | 2 | 0.5 | 0.8 | 0.3 | 2.7 | open |
| 218 | 1010 | Find: Cmd+G with words selected and an empty field looks for those words | 2 | 0.5 | 0.8 | 0.3 | 2.7 | open |
| 219 | 24 | Beep or show at once when find has no match | 5 | 0.25 | 0.8 | 0.4 | 2.5 | done (was there already) |
| 220 | 28 | Edit menu: Delete, Paste with no style, Speech | 3 | 0.25 | 1 | 0.3 | 2.5 | done |
| 221 | 57 | Last file opens again at start | 5 | 1 | 0.5 | 1 | 2.5 | open |
| 222 | 108 | Children of a list item move with it on Tab and Shift+Tab | 4 | 0.5 | 1 | 0.8 | 2.5 | done |
| 223 | 109 | Status line shows the path of the selected tree row | 4 | 0.5 | 1 | 0.8 | 2.5 | done |
| 224 | 143 | Paste as Code Block command, with a fence that fits | 3 | 0.5 | 1 | 0.6 | 2.5 | open |
| 225 | 144 | Copy the code of the block at the caret, without the fences | 3 | 0.5 | 1 | 0.6 | 2.5 | open |
| 226 | 154 | Three backticks and Return put the closing fence below | 5 | 0.5 | 0.8 | 0.8 | 2.5 | open |
| 227 | 185 | Go to Line takes line:column and also +5 and -5 | 2 | 0.5 | 1 | 0.4 | 2.5 | done |
| 228 | 186 | Go to Line shows the line now and the last line as a hint | 3 | 0.25 | 1 | 0.3 | 2.5 | done |
| 229 | 230 | Spelling menu: Show Spelling and Grammar, Check Document Now | 2 | 0.25 | 1 | 0.2 | 2.5 | open |
| 230 | 234 | Writing Tools of macOS give plain text back, never rich text | 3 | 1 | 0.5 | 0.6 | 2.5 | open |
| 231 | 249 | Copy the address of the link at the caret | 2 | 0.5 | 1 | 0.4 | 2.5 | open |
| 232 | 313 | Reader view: Cmd+Plus and Minus zoom the page | 4 | 0.5 | 1 | 0.8 | 2.5 | done |
| 233 | 498 | Shift+Tab on a line with no margin says nothing and does nothing | 2 | 0.25 | 1 | 0.2 | 2.5 | open |
| 234 | 727 | Self-test never leaves a window on the screen of the user | 1 | 0.25 | 1 | 0.1 | 2.5 | done (was there already) |
| 235 | 758 | Shift+click behind a search extends the selection from the match | 1 | 0.25 | 1 | 0.1 | 2.5 | done (was there already) |
| 236 | 781 | Table view: a click on the empty part below the rows clears the selection | 1 | 0.25 | 1 | 0.1 | 2.5 | done (was there already) |
| 237 | 783 | Table view: titles that are there twice get no number, they stay as in the file | 1 | 0.25 | 1 | 0.1 | 2.5 | done (was there already) |
| 238 | 794 | Quote: marks without a blank such as >word get the look of a quote too | 1 | 0.25 | 1 | 0.1 | 2.5 | done (was there already) |
| 239 | 801 | To-do: copy of a done item to plain text keeps the box | 1 | 0.25 | 1 | 0.1 | 2.5 | done (was there already) |
| 240 | 803 | Code block: Shift+Tab on its first line does not touch the fence | 1 | 0.25 | 1 | 0.1 | 2.5 | done (was there already) |
| 241 | 806 | Bold: a word with an apostrophe such as don't is one word | 3 | 0.25 | 1 | 0.3 | 2.5 | open |
| 242 | 814 | Find: the bar does not come back when the window is made small and big again | 1 | 0.25 | 1 | 0.1 | 2.5 | done (was there already) |
| 243 | 815 | Replace: an address that is replaced in all links is one undo step | 1 | 0.25 | 1 | 0.1 | 2.5 | done (was there already) |
| 244 | 857 | Go to Line: the text from the clipboard is never read before the user pastes it | 1 | 0.25 | 1 | 0.1 | 2.5 | done (was there already) |
| 245 | 876 | Selection: Option+drag selects a block of columns | 1 | 0.25 | 1 | 0.1 | 2.5 | done (was there already) |
| 246 | 880 | Lists: a number typed after Return in place of the next one is kept | 1 | 0.25 | 1 | 0.1 | 2.5 | done (was there already) |
| 247 | 932 | Join Lines: a number such as 1986. in a paragraph is text and stays | 1 | 0.5 | 1 | 0.2 | 2.5 | done |
| 248 | 933 | Join Lines: an empty item between two others leaves no second blank | 1 | 0.25 | 1 | 0.1 | 2.5 | done |
| 249 | 950 | Join Lines at the last line says nothing is below, by a beep | 1 | 0.25 | 1 | 0.1 | 2.5 | done (was there already) |
| 250 | 960 | To-do: a sign such as [-] for a dropped task is left as it is | 1 | 0.25 | 1 | 0.1 | 2.5 | done (was there already) |
| 251 | 990 | Move Line at the first line gives a beep and changes nothing | 1 | 0.25 | 1 | 0.1 | 2.5 | done (was there already) |
| 252 | 1011 | Find: a match in a link address is shown though the line is wrapped in the address | 1 | 0.25 | 1 | 0.1 | 2.5 | done (was there already) |
| 253 | 1012 | Replace: \1 has no meaning in it, what you type is what you get | 1 | 0.25 | 1 | 0.1 | 2.5 | done (was there already) |
| 254 | 1022 | Files: Save writes at once, and Reveal in Finder shows the new size | 1 | 0.25 | 1 | 0.1 | 2.5 | done (was there already) |
| 255 | 58 | Unsaved text comes back after a crash | 6 | 3 | 0.8 | 6 | 2.4 | open |
| 256 | 153 | Return at the start of an item puts an empty item above | 3 | 0.5 | 0.8 | 0.5 | 2.4 | open |
| 257 | 187 | Command line: medit file.md:120 opens at that line | 3 | 1 | 0.8 | 1 | 2.4 | open |
| 258 | 189 | Command line: a name that is not there opens as a new document with that name | 3 | 1 | 0.8 | 1 | 2.4 | open |
| 259 | 200 | Save on a file without write rights offers Save As at once | 3 | 1 | 0.8 | 1 | 2.4 | open |
| 260 | 336 | A typed * or _ round a selection leaves a blank at its end outside | 3 | 0.5 | 0.8 | 0.5 | 2.4 | done |
| 261 | 337 | Paste of an address over words with a blank at the end leaves the blank outside the link | 3 | 0.5 | 0.8 | 0.5 | 2.4 | done |
| 262 | 338 | Cmd+K on words with a blank at the end leaves the blank outside the link | 3 | 0.5 | 0.8 | 0.5 | 2.4 | done |
| 263 | 383 | Bullet command leaves empty lines alone | 3 | 0.5 | 0.8 | 0.5 | 2.4 | open |
| 264 | 390 | To-do command on a list with bullets adds only the boxes | 3 | 0.5 | 0.8 | 0.5 | 2.4 | open |
| 265 | 445 | Go Back leads to the last edit if there was no jump | 3 | 0.5 | 0.8 | 0.5 | 2.4 | done |
| 266 | 492 | Typed - [] becomes - [ ] at the blank | 3 | 0.5 | 0.8 | 0.5 | 2.4 | open |
| 267 | 503 | Paste keeps the caret line on screen when the text is longer than the window | 3 | 0.5 | 0.8 | 0.5 | 2.4 | open |
| 268 | 508 | Bold key inside of ** ** with nothing typed yet takes the marks away | 3 | 0.5 | 0.8 | 0.5 | 2.4 | done |
| 269 | 517 | Link words and address: only the words have the link colour | 3 | 0.5 | 0.8 | 0.5 | 2.4 | open |
| 270 | 768 | Paste of a list into an empty item takes the place of its marker, so none is there twice | 3 | 0.5 | 0.8 | 0.5 | 2.4 | done |
| 271 | 770 | Paste into a quote puts > in front of each new line | 3 | 0.5 | 0.8 | 0.5 | 2.4 | done |
| 272 | 839 | Paste of lines into an item puts them under its words with its margin | 3 | 0.5 | 0.8 | 0.5 | 2.4 | open |
| 273 | 954 | Join Lines on a paragraph with one key for all of its lines, for text from a mail | 2 | 1 | 0.8 | 0.7 | 2.3 | open |
| 274 | 36 | Match Case switch in find | 5 | 0.5 | 1 | 1.2 | 2.1 | open |
| 275 | 93 | JSON and XML: write the tidy text into the source, one undo step | 4 | 1 | 0.8 | 1.5 | 2.1 | open |
| 276 | 105 | Text size works in the table and the page too | 4 | 1 | 0.8 | 1.5 | 2.1 | open (the page has it, see 313; table and tree not yet) |
| 277 | 202 | File renamed in Finder while open: window follows the new name | 4 | 1 | 0.8 | 1.5 | 2.1 | open |
| 278 | 54 | Light, dark or system look, as a menu | 4 | 0.5 | 1 | 1 | 2.0 | open |
| 279 | 63 | Drop a file on the window opens it | 5 | 0.5 | 0.8 | 1 | 2.0 | open |
| 280 | 73 | Reading time in the tooltip | 3 | 0.25 | 0.8 | 0.3 | 2.0 | done |
| 281 | 94 | JSON: place of the error in the status line, click goes there | 5 | 1 | 0.8 | 2 | 2.0 | open |
| 282 | 114 | Tree opens at the part that holds the caret | 4 | 0.5 | 0.8 | 0.8 | 2.0 | done |
| 283 | 122 | Copy a link to the heading at the caret, as #name | 2 | 0.5 | 1 | 0.5 | 2.0 | open |
| 284 | 123 | Table of contents: insert a list of links to the headings | 3 | 1 | 0.8 | 1.2 | 2.0 | open |
| 285 | 137 | Pasted text loses its zero-width characters | 3 | 0.5 | 0.8 | 0.6 | 2.0 | open |
| 286 | 149 | Cmd+Left in an item goes to the text first, then to the marker | 4 | 0.5 | 0.8 | 0.8 | 2.0 | done |
| 287 | 150 | Delete at the end of an item takes the marker of the next one too | 4 | 0.5 | 0.8 | 0.8 | 2.0 | open |
| 288 | 166 | Status line counts to-dos: 3 of 7 done, in the tooltip | 3 | 0.5 | 0.8 | 0.6 | 2.0 | open |
| 289 | 175 | Straight quote marks from curly ones, for the selection | 2 | 0.5 | 1 | 0.5 | 2.0 | open |
| 290 | 178 | Find opens with the last search text after a start | 3 | 0.25 | 0.8 | 0.3 | 2.0 | open |
| 291 | 210 | New document from the clipboard | 2 | 0.5 | 1 | 0.5 | 2.0 | open |
| 292 | 214 | Link to a file that is not there: the beep says why | 2 | 0.5 | 0.8 | 0.4 | 2.0 | open |
| 293 | 233 | Title bar shows the folder of the file under its name | 4 | 0.25 | 0.8 | 0.4 | 2.0 | open |
| 294 | 247 | Paste an address over a selected address in a link replaces only the address | 2 | 0.5 | 0.8 | 0.4 | 2.0 | open |
| 295 | 250 | Right click on a link: Open Link, Copy Address | 4 | 0.5 | 1 | 1 | 2.0 | open |
| 296 | 266 | Done to-dos are shown in a quiet colour | 4 | 0.5 | 0.8 | 0.8 | 2.0 | open |
| 297 | 307 | Window opens at a readable width on a wide screen the first time | 3 | 0.25 | 0.8 | 0.3 | 2.0 | open |
| 298 | 310 | Help menu with the list of keys | 4 | 0.5 | 1 | 1 | 2.0 | open |
| 299 | 314 | Reader view: Space and Shift+Space scroll a page | 3 | 0.25 | 0.8 | 0.3 | 2.0 | open |
| 300 | 347 | Open Recent leaves out the file that is open now | 3 | 0.25 | 0.8 | 0.3 | 2.0 | open |
| 301 | 423 | New document takes the folder of the last one for its first save | 3 | 0.25 | 0.8 | 0.3 | 2.0 | open |
| 302 | 446 | Go Back shows the line for a moment, like a match of Find | 3 | 0.25 | 0.8 | 0.3 | 2.0 | open |
| 303 | 458 | Outline says No headings when the text has none | 3 | 0.25 | 0.8 | 0.3 | 2.0 | done (was there already) |
| 304 | 461 | New window size stays inside the screen when a display goes away | 2 | 1 | 0.5 | 0.5 | 2.0 | open |
| 305 | 465 | Text keeps its place when the text size changes twice in a row | 3 | 0.25 | 0.8 | 0.3 | 2.0 | open |
| 306 | 481 | Tree: true, false and null have a colour of their own | 3 | 0.25 | 0.8 | 0.3 | 2.0 | open |
| 307 | 522 | Save As keeps the first name in the field and selects it without the ending | 3 | 0.25 | 0.8 | 0.3 | 2.0 | open |
| 308 | 529 | Go to Line: a pasted name:120:5 from a compiler or grep goes to line 120 | 2 | 0.5 | 0.8 | 0.4 | 2.0 | done |
| 309 | 534 | Page zoom steps are those of Safari: 110, 125, 150, 175, 200 | 2 | 0.25 | 0.8 | 0.2 | 2.0 | open |
| 310 | 541 | Typed closing mark behind words that Bold opened steps over it | 3 | 0.5 | 0.8 | 0.6 | 2.0 | open |
| 311 | 567 | Replace row: the button All says how many it will change | 2 | 0.5 | 0.8 | 0.4 | 2.0 | open |
| 312 | 576 | Outline row of the caret has the accent colour also when the text has the focus | 3 | 0.25 | 0.8 | 0.3 | 2.0 | open |
| 313 | 578 | Outline: a heading of only a link shows the words, not the address | 2 | 0.5 | 0.8 | 0.4 | 2.0 | open |
| 314 | 581 | Outline: drag its divider to the edge hides it | 3 | 0.25 | 0.8 | 0.3 | 2.0 | open |
| 315 | 589 | To-do: the box has a click area as wide as its three characters and one more | 2 | 0.25 | 0.8 | 0.2 | 2.0 | open |
| 316 | 592 | A line of dashes typed under a word asks nothing and shows at once that it is a heading | 2 | 0.25 | 0.8 | 0.2 | 2.0 | open |
| 317 | 610 | Save of a new document with Cmd+S puts the name in the field without its ending selected | 3 | 0.25 | 0.8 | 0.3 | 2.0 | open |
| 318 | 615 | A file that became empty on the disk asks before the window shows nothing | 1 | 1 | 0.8 | 0.4 | 2.0 | open |
| 319 | 630 | Backspace in an empty link [ ]( ) takes the whole link away | 2 | 0.5 | 0.8 | 0.4 | 2.0 | open |
| 320 | 631 | Delete forward in empty marks takes both sides, like Backspace | 1 | 0.5 | 0.8 | 0.2 | 2.0 | open |
| 321 | 646 | Find: a beep-free sign when the only match is the one on screen | 2 | 0.25 | 0.8 | 0.2 | 2.0 | open |
| 322 | 656 | Replace: a sign shows that Return went over the end of the text | 1 | 0.25 | 0.8 | 0.1 | 2.0 | done |
| 323 | 662 | Save As field follows the heading when the panel opens a second time | 1 | 0.25 | 0.8 | 0.1 | 2.0 | done (was there already) |
| 324 | 684 | Code block: Backspace on an empty block takes both fences away | 2 | 0.5 | 0.8 | 0.4 | 2.0 | open |
| 325 | 687 | Code block: Tab on selected lines moves them by the margin of the block | 2 | 0.5 | 0.8 | 0.4 | 2.0 | open |
| 326 | 691 | Rule: --- typed right under text gets an empty line in front by the command | 1 | 0.25 | 0.8 | 0.1 | 2.0 | done (was there already) |
| 327 | 692 | Caret after an undo of a paste stands where the paste began | 3 | 0.25 | 0.8 | 0.3 | 2.0 | open |
| 328 | 693 | Caret is never left between the two halves of an emoji by a command: a test for all commands | 2 | 0.5 | 0.8 | 0.4 | 2.0 | open |
| 329 | 696 | Text size: Cmd+0 on the normal size does nothing and makes no beep | 1 | 0.25 | 0.8 | 0.1 | 2.0 | done (was there already) |
| 330 | 702 | Outline: Tab from the outline goes to the text | 2 | 0.25 | 0.8 | 0.2 | 2.0 | open |
| 331 | 704 | Status line: the path is cut in the middle, name and first folder stay | 2 | 0.25 | 0.8 | 0.2 | 2.0 | open |
| 332 | 711 | Tree: Cmd+Up goes to the parent of the row | 2 | 0.25 | 0.8 | 0.2 | 2.0 | open |
| 333 | 713 | Tree: Return opens and closes the row | 2 | 0.25 | 0.8 | 0.2 | 2.0 | open |
| 334 | 715 | XML: a wrong end tag is named with its line in the note | 2 | 0.5 | 0.8 | 0.4 | 2.0 | open |
| 335 | 719 | HTML page: the pointer over a link shows its address in the status line | 3 | 0.5 | 0.8 | 0.6 | 2.0 | open |
| 336 | 720 | Save: a second Cmd+S while the first one runs is not lost | 1 | 0.5 | 0.8 | 0.2 | 2.0 | open |
| 337 | 735 | Join Lines takes the marker of the second item, quote or heading away | 2 | 0.5 | 0.8 | 0.4 | 2.0 | done |
| 338 | 740 | Backspace behind the margin of indented code goes back one step, not one blank | 2 | 0.5 | 0.8 | 0.4 | 2.0 | open |
| 339 | 744 | Forward Delete at the end of a quoted line takes the > of the next line too | 2 | 0.5 | 0.8 | 0.4 | 2.0 | open |
| 340 | 745 | Backspace on the second line of an item joins it with the first, without its margin | 2 | 0.5 | 0.8 | 0.4 | 2.0 | open |
| 341 | 754 | A click in the empty margin at the left selects nothing and puts the caret at the line start | 3 | 0.25 | 0.8 | 0.3 | 2.0 | open |
| 342 | 762 | A pasted bare host such as x.io/page over words asks for nothing and stays a plain paste | 1 | 0.25 | 0.8 | 0.1 | 2.0 | done (was there already) |
| 343 | 833 | Cmd+Backspace on a heading leaves the # marks | 2 | 0.25 | 0.8 | 0.2 | 2.0 | open |
| 344 | 841 | Paste of a list with a margin into an empty item drops the margin that its lines share | 2 | 0.5 | 0.8 | 0.4 | 2.0 | open |
| 345 | 853 | Paste of a text with a BOM in front drops it | 1 | 0.5 | 0.8 | 0.2 | 2.0 | open |
| 346 | 860 | Go to Line: L12 and #L12 from a web address of a repository work | 1 | 0.5 | 0.8 | 0.2 | 2.0 | open |
| 347 | 861 | Go to Line: 12-20 selects those lines | 2 | 0.5 | 0.8 | 0.4 | 2.0 | open |
| 348 | 863 | Status line: the pointer is a hand over the line number | 2 | 0.25 | 0.8 | 0.2 | 2.0 | open |
| 349 | 892 | Links: Cmd+K with the caret in a bare address makes a link of the whole address | 2 | 0.5 | 0.8 | 0.4 | 2.0 | open |
| 350 | 914 | Outline: rows cut at the end show all in a tooltip | 3 | 0.25 | 0.8 | 0.3 | 2.0 | open |
| 351 | 931 | Join Lines: the # marks of the second heading go | 1 | 0.5 | 0.8 | 0.2 | 2.0 | done |
| 352 | 957 | To-do: Option+Cmd+Return takes the box away and leaves the bullet | 2 | 0.5 | 0.8 | 0.4 | 2.0 | open |
| 353 | 994 | Heading keys on a line in a quote put the # behind the > | 2 | 0.5 | 0.8 | 0.4 | 2.0 | open |
| 354 | 1004 | Links: a link at the caret shows its address in the status line | 3 | 0.5 | 0.8 | 0.6 | 2.0 | open |
| 355 | 1017 | Reader: the find bar keeps its words when you go to the source | 2 | 0.5 | 0.8 | 0.4 | 2.0 | open |
| 356 | 85 | Heading level up and down with keys | 3 | 0.5 | 1 | 0.8 | 1.9 | open |
| 357 | 125 | Clear formatting of the selected words | 3 | 0.5 | 1 | 0.8 | 1.9 | open |
| 358 | 261 | Wrapped lines of a list item hang under its text | 7 | 1 | 0.8 | 3 | 1.9 | open |
| 359 | 883 | To-do: Cmd+Return on a plain line makes it a to-do | 3 | 0.5 | 0.5 | 0.4 | 1.9 | open |
| 360 | 82 | Insert horizontal line command | 2 | 0.25 | 1 | 0.3 | 1.7 | done |
| 361 | 127 | Sort the selected lines | 2 | 0.5 | 1 | 0.6 | 1.7 | open |
| 362 | 239 | Bold and Italic show a check mark when the caret is in such words | 4 | 0.25 | 1 | 0.6 | 1.7 | open |
| 363 | 679 | Heading: Return at the start of an empty heading gives plain text | 2 | 0.5 | 0.5 | 0.3 | 1.7 | open (people who write an empty outline first would lose its marks) |
| 364 | 800 | To-do: Backspace right behind the box takes the box first and leaves the bullet | 2 | 0.5 | 0.5 | 0.3 | 1.7 | open |
| 365 | 804 | Code block: the language word gets no spelling mark | 2 | 0.25 | 1 | 0.3 | 1.7 | open |
| 366 | 819 | Outline: the row of the caret stays in view while the text is scrolled by a search | 2 | 0.25 | 1 | 0.3 | 1.7 | open |
| 367 | 1007 | Images: the alt text of a new image is selected, so that you type it at once | 2 | 0.5 | 0.5 | 0.3 | 1.7 | open |
| 368 | 1015 | Outline: a second click on its row goes back to where you were | 2 | 0.5 | 0.5 | 0.3 | 1.7 | open |
| 369 | 64 | Drop an image writes an image link with a relative path | 4 | 1 | 0.8 | 2 | 1.6 | open |
| 370 | 72 | Status line: click on line and column opens Go to Line | 4 | 0.25 | 0.8 | 0.5 | 1.6 | open |
| 371 | 100 | VoiceOver reads heading levels in the outline | 2 | 1 | 0.8 | 1 | 1.6 | open |
| 372 | 106 | Undo goes back over a reload | 3 | 1 | 0.8 | 1.5 | 1.6 | open |
| 373 | 107 | Tab in a list gives the item the number that fits its new level | 4 | 0.5 | 0.8 | 1 | 1.6 | open |
| 374 | 111 | Tree keeps open rows when the file reloads | 3 | 1 | 0.8 | 1.5 | 1.6 | open |
| 375 | 117 | Join lines command | 2 | 0.5 | 0.8 | 0.5 | 1.6 | done |
| 376 | 168 | Move Line takes the nested items of a list item along | 3 | 1 | 0.8 | 1.5 | 1.6 | open |
| 377 | 188 | Command line: open the window and wait, for use as EDITOR in git | 2 | 2 | 0.8 | 2 | 1.6 | open |
| 378 | 201 | Deleted or moved file: the title says so, a save writes it again | 3 | 1 | 0.8 | 1.5 | 1.6 | open |
| 379 | 204 | Rename... in the File menu | 3 | 1 | 0.8 | 1.5 | 1.6 | open |
| 380 | 262 | Wrapped lines of a quote hang under its text | 4 | 0.5 | 0.8 | 1 | 1.6 | open |
| 381 | 289 | Save shows a short tick in the status line | 4 | 0.25 | 0.8 | 0.5 | 1.6 | open |
| 382 | 339 | Double tap with two fingers brings the normal text size back | 2 | 0.5 | 0.8 | 0.5 | 1.6 | open |
| 383 | 343 | Cmd+K twice on a link: first the address, then its words | 2 | 0.5 | 0.8 | 0.5 | 1.6 | open |
| 384 | 352 | Tab key goes from the find field to the text and back | 2 | 0.5 | 0.8 | 0.5 | 1.6 | open |
| 385 | 357 | Find: Cmd+F on a selection of more lines takes the first line only | 2 | 0.5 | 0.8 | 0.5 | 1.6 | open |
| 386 | 361 | Up at the first line goes to its start, Down at the last line to its end | 4 | 0.5 | 0.8 | 1 | 1.6 | open |
| 387 | 379 | Join Lines drops the marker of the item that is joined | 2 | 0.5 | 0.8 | 0.5 | 1.6 | done |
| 388 | 382 | Quote command on a list keeps its levels | 2 | 0.5 | 0.8 | 0.5 | 1.6 | open |
| 389 | 386 | Code block command on a block that is there takes the fences away | 2 | 1 | 0.8 | 1 | 1.6 | open |
| 390 | 397 | Tooltip of the status line counts characters with and without blanks | 2 | 0.5 | 0.8 | 0.5 | 1.6 | open |
| 391 | 406 | Tree: Option+click on a triangle opens all below it | 2 | 0.5 | 0.8 | 0.5 | 1.6 | open |
| 392 | 416 | Log files open at the end, not at the start | 2 | 1 | 0.8 | 1 | 1.6 | open |
| 393 | 420 | Save writes through a symbolic link, the link stays | 2 | 1 | 0.8 | 1 | 1.6 | done (was there already) |
| 394 | 468 | Reader view remembers its choice for each file | 2 | 0.5 | 0.8 | 0.5 | 1.6 | open |
| 395 | 471 | Table view: the source button goes to the line of the selected row | 2 | 1 | 0.8 | 1 | 1.6 | open |
| 396 | 479 | Tree: a list of numbers shows its first values in the closed row | 2 | 0.5 | 0.8 | 0.5 | 1.6 | open |
| 397 | 523 | Save a copy: a second file, the window stays with the first | 2 | 0.5 | 0.8 | 0.5 | 1.6 | open |
| 398 | 524 | Revert to Saved can be undone | 2 | 1 | 0.8 | 1 | 1.6 | open |
| 399 | 555 | Last edit place is kept with the file, so that Cmd+[ works after it opens again | 2 | 0.5 | 0.8 | 0.5 | 1.6 | open |
| 400 | 582 | Outline: Option+click on a row selects the section | 2 | 0.5 | 0.8 | 0.5 | 1.6 | open |
| 401 | 670 | To-do: next open box from any place in the text by a key | 2 | 0.5 | 0.8 | 0.5 | 1.6 | open |
| 402 | 726 | Menu items that cannot work now are grey in each kind of file: a test for all of them | 2 | 0.5 | 0.8 | 0.5 | 1.6 | open |
| 403 | 756 | A double click on an address selects the whole address | 2 | 0.5 | 0.8 | 0.5 | 1.6 | open |
| 404 | 875 | Selection of a whole section with a key | 2 | 0.5 | 0.8 | 0.5 | 1.6 | open |
| 405 | 897 | Links: remove the link and keep its words, as a command | 2 | 0.5 | 0.8 | 0.5 | 1.6 | open |
| 406 | 919 | Print: the source with its colours on white, never on black | 2 | 1 | 0.8 | 1 | 1.6 | open |
| 407 | 74 | Selected lines and bytes in the tooltip | 3 | 0.25 | 0.8 | 0.4 | 1.5 | done (lines and words) |
| 408 | 151 | Cmd+Backspace in an item keeps the marker | 3 | 0.5 | 0.8 | 0.8 | 1.5 | open |
| 409 | 152 | Return in the middle of a heading: the second half is plain text | 3 | 0.25 | 0.8 | 0.4 | 1.5 | open |
| 410 | 198 | Status line shows the heading that holds the caret, in the tooltip | 3 | 0.25 | 0.8 | 0.4 | 1.5 | open |
| 411 | 243 | New bullets use the same mark as the rest of the document | 3 | 0.5 | 0.8 | 0.8 | 1.5 | open |
| 412 | 264 | Tables use the mono font so that columns line up | 3 | 0.5 | 1 | 1 | 1.5 | open |
| 413 | 270 | Comment <!-- --> has the quiet colour in full | 3 | 0.25 | 0.8 | 0.4 | 1.5 | open |
| 414 | 327 | CSV: numbers stand on the right side | 3 | 0.5 | 0.8 | 0.8 | 1.5 | open |
| 415 | 346 | Open Recent is in the menu of the Dock icon too | 3 | 0.5 | 0.5 | 0.5 | 1.5 | open |
| 416 | 391 | Cmd+Return on a plain bullet gives it a box | 3 | 1 | 0.5 | 1 | 1.5 | done |
| 417 | 400 | Outline: rows show the text of a heading without its Markdown marks | 3 | 0.5 | 0.5 | 0.5 | 1.5 | open |
| 418 | 505 | Copy of a whole line with nothing selected: Cmd+C takes the line | 3 | 0.5 | 0.5 | 0.5 | 1.5 | open |
| 419 | 564 | Find: typed words that are not there turn the field red, the last match stays | 3 | 0.25 | 0.8 | 0.4 | 1.5 | open |
| 420 | 698 | Outline: a new heading appears without a jump of the scroll place | 3 | 0.25 | 0.8 | 0.4 | 1.5 | open |
| 421 | 724 | Reload: the status line says Reloaded for a second | 3 | 0.25 | 0.8 | 0.4 | 1.5 | open |
| 422 | 733 | Move Line Up and Down take the items below a list item along | 3 | 0.5 | 0.8 | 0.8 | 1.5 | open |
| 423 | 734 | Move Line in a numbered list keeps the numbers in order | 3 | 0.5 | 0.8 | 0.8 | 1.5 | open |
| 424 | 822 | Status line: numbers have the group sign of the system: 12,400 characters | 3 | 0.25 | 0.8 | 0.4 | 1.5 | open |
| 425 | 88 | Markdown reader view, as rendered page | 7 | 2 | 0.8 | 8 | 1.4 | open |
| 426 | 35 | Numbered list renumbers after an item is added or moved | 5 | 1 | 0.8 | 3 | 1.3 | open |
| 427 | 43 | Quick outline filter: type to find a heading | 5 | 1 | 0.8 | 3 | 1.3 | open |
| 428 | 102 | Reader view keeps its scroll place after a reload | 4 | 1 | 0.5 | 1.5 | 1.3 | open |
| 429 | 112 | Tree: open to a level with Cmd+1 to Cmd+9 | 2 | 0.5 | 0.8 | 0.6 | 1.3 | open |
| 430 | 142 | Paste as Quote command | 2 | 0.5 | 0.8 | 0.6 | 1.3 | open |
| 431 | 224 | Less motion: scroll jumps follow the system choice | 1 | 0.5 | 0.8 | 0.3 | 1.3 | open |
| 432 | 301 | Open the file whose name is at the caret | 2 | 0.5 | 0.8 | 0.6 | 1.3 | open |
| 433 | 328 | CSV: change the separator that was found: comma, semicolon, tab | 2 | 1 | 0.8 | 1.2 | 1.3 | open |
| 434 | 424 | File names with a slash or colon in the first heading give a clean Save As name | 1 | 0.5 | 0.8 | 0.3 | 1.3 | done (was there already) |
| 435 | 435 | Replace: the count says how many are left after each one | 2 | 0.25 | 0.8 | 0.3 | 1.3 | open |
| 436 | 448 | Go to Line keeps the number that was typed last, selected | 2 | 0.25 | 0.8 | 0.3 | 1.3 | open |
| 437 | 470 | Table view: Cmd+Up and Down go to the first and last row | 2 | 0.25 | 0.8 | 0.3 | 1.3 | open |
| 438 | 478 | Tree: Home and End go to the first and last row | 2 | 0.25 | 0.8 | 0.3 | 1.3 | open |
| 439 | 512 | Cmd+Option+0 makes plain text of a heading line | 2 | 0.25 | 0.8 | 0.3 | 1.3 | open |
| 440 | 532 | Go to Line in the table view goes to that row | 2 | 0.5 | 0.8 | 0.6 | 1.3 | open |
| 441 | 577 | Outline: Space on a row shows the heading and keeps the focus in the outline | 2 | 0.25 | 0.8 | 0.3 | 1.3 | open |
| 442 | 613 | Reload keeps the selection when its words are still there | 2 | 0.5 | 0.8 | 0.6 | 1.3 | open |
| 443 | 620 | Check for a new version, only as a menu command that opens the web page | 2 | 0.25 | 0.8 | 0.3 | 1.3 | open |
| 444 | 629 | Backspace in an empty pair of brackets or quote marks that was typed round a selection takes both sides | 2 | 0.25 | 0.8 | 0.3 | 1.3 | open |
| 445 | 644 | Find: Up at the start of the field and Down at its end go to the match before and after | 2 | 0.25 | 0.8 | 0.3 | 1.3 | open |
| 446 | 649 | Find: VoiceOver says "from the top" and not the name of an arrow | 1 | 0.5 | 0.8 | 0.3 | 1.3 | open |
| 447 | 658 | Title of a new plain text without a heading is its first words | 2 | 0.25 | 0.8 | 0.3 | 1.3 | open |
| 448 | 677 | List: Backspace at the start of the first item after a blank line joins only one line | 2 | 0.25 | 0.8 | 0.3 | 1.3 | open |
| 449 | 685 | Code block: Return behind an opening fence with a block below does not add a second end | 1 | 0.5 | 0.8 | 0.3 | 1.3 | open |
| 450 | 688 | Table: Bold in a cell never takes the bar of the next cell | 1 | 0.5 | 0.8 | 0.3 | 1.3 | open |
| 451 | 709 | Table view: typed letters go to the next row that starts with them | 1 | 0.5 | 0.8 | 0.3 | 1.3 | open |
| 452 | 759 | Words picked by a double click and dragged take one blank along, not two | 2 | 0.25 | 0.8 | 0.3 | 1.3 | open |
| 453 | 769 | Paste of # Heading behind an empty # does not give two marks | 2 | 0.25 | 0.8 | 0.3 | 1.3 | open |
| 454 | 776 | Table view: Cmd+Option+C copies the selected rows as a Markdown table | 2 | 0.5 | 0.8 | 0.6 | 1.3 | open |
| 455 | 778 | Table view: the status line says how many rows Cmd+C will take | 2 | 0.25 | 0.8 | 0.3 | 1.3 | open |
| 456 | 788 | Heading: # typed in front of a heading makes it one level deeper without a second blank | 2 | 0.25 | 0.8 | 0.3 | 1.3 | open |
| 457 | 828 | Speed: Backspace asks for the whole text only behind a marker, a test that counts it | 2 | 0.25 | 0.8 | 0.3 | 1.3 | open |
| 458 | 849 | Paste of a file copied in Finder writes a link with a relative path | 2 | 0.5 | 0.8 | 0.6 | 1.3 | open |
| 459 | 855 | Drop of lines on a quote gives them the marks as a paste does | 1 | 0.5 | 0.8 | 0.3 | 1.3 | open |
| 460 | 856 | Undo of a paste selects nothing and shows the place where it was | 2 | 0.25 | 0.8 | 0.3 | 1.3 | open |
| 461 | 862 | Go to Line: the line that was reached blinks for a moment | 2 | 0.25 | 0.8 | 0.3 | 1.3 | open |
| 462 | 864 | Status line: VoiceOver says that the line number can be pressed | 1 | 0.5 | 0.8 | 0.3 | 1.3 | open |
| 463 | 866 | Status line: a click on the path in the tree copies it | 2 | 0.25 | 0.8 | 0.3 | 1.3 | open |
| 464 | 894 | Links: Cmd+click on a footnote mark goes to the note and back | 2 | 0.5 | 0.8 | 0.6 | 1.3 | open |
| 465 | 896 | Links: a link to a heading of another file goes to that heading | 2 | 0.5 | 0.8 | 0.6 | 1.3 | open |
| 466 | 905 | Find: the search text of a selection with a line end is its first line | 2 | 0.25 | 0.8 | 0.3 | 1.3 | open |
| 467 | 912 | Outline: a heading that is deleted leaves the list without a jump | 2 | 0.25 | 0.8 | 0.3 | 1.3 | open |
| 468 | 952 | Join Lines: a line that ends in a \ for a hard break loses the \ | 1 | 0.5 | 0.8 | 0.3 | 1.3 | open |
| 469 | 983 | Paste of a fenced block into an item takes the margin of the item | 2 | 0.5 | 0.8 | 0.6 | 1.3 | open |
| 470 | 1019 | Tree: the row of the caret opens with the place in the middle of the window | 2 | 0.25 | 0.8 | 0.3 | 1.3 | open |
| 471 | 26 | Print with Cmd+P, always on white | 3 | 1 | 0.8 | 2 | 1.2 | open |
| 472 | 30 | Delete spaces at line ends, as a command | 3 | 0.5 | 0.8 | 1 | 1.2 | open |
| 473 | 69 | Change line ends from the status line: LF, CRLF | 3 | 0.5 | 1 | 1.2 | 1.2 | open |
| 474 | 76 | Insert table command | 3 | 0.5 | 0.8 | 1 | 1.2 | open |
| 475 | 91 | CSV: column width by double click | 3 | 0.5 | 0.8 | 1 | 1.2 | open |
| 476 | 92 | JSON: copy the path of the key at the caret | 3 | 1 | 0.8 | 2 | 1.2 | open |
| 477 | 138 | Paste a list into a list item: the marker is not there twice | 3 | 0.5 | 0.8 | 1 | 1.2 | open |
| 478 | 141 | Copied cells from a spreadsheet can be pasted as a Markdown table | 3 | 1 | 0.8 | 2 | 1.2 | open |
| 479 | 156 | Tab in a code block follows its margin: spaces or tabs | 3 | 0.5 | 0.8 | 1 | 1.2 | open |
| 480 | 157 | Tab and Shift+Tab on lines of JSON, XML and HTML follow the margin of the file | 3 | 0.5 | 0.8 | 1 | 1.2 | open |
| 481 | 164 | Uncheck all to-dos of the document | 1 | 0.5 | 1 | 0.4 | 1.2 | open |
| 482 | 176 | Find: Up and Down keys bring back the last searches | 3 | 0.5 | 0.8 | 1 | 1.2 | open |
| 483 | 195 | Outline: copy the list of headings | 1 | 0.5 | 1 | 0.4 | 1.2 | open |
| 484 | 206 | Copy file name, and copy as Markdown link to the file | 2 | 0.25 | 1 | 0.4 | 1.2 | open |
| 485 | 219 | Front matter at the top of the file has the quiet colour of code | 3 | 0.5 | 0.8 | 1 | 1.2 | open |
| 486 | 235 | Dates and sums that macOS offers while typing stay off in Markdown | 2 | 0.5 | 0.5 | 0.4 | 1.2 | open |
| 487 | 236 | Undo and Redo in the menu name the step: Undo Move Line | 5 | 0.25 | 1 | 1 | 1.2 | open |
| 488 | 238 | Format commands on lines show a check mark in the menu: Heading 2 is on | 4 | 0.25 | 1 | 0.8 | 1.2 | open |
| 489 | 245 | Remove a link and keep its words | 2 | 0.5 | 1 | 0.8 | 1.2 | open |
| 490 | 253 | Copy as plain text without Markdown marks | 3 | 1 | 0.8 | 2 | 1.2 | open |
| 491 | 257 | Click in the empty space below the text puts the caret at the end | 4 | 0.25 | 0.5 | 0.4 | 1.2 | open |
| 492 | 277 | Outline: arrow keys move through headings and show them, Return goes to the text | 2 | 0.5 | 1 | 0.8 | 1.2 | open |
| 493 | 309 | Text size in the status line for a second after a change | 3 | 0.25 | 0.8 | 0.5 | 1.2 | open |
| 494 | 311 | Help menu: a short Markdown guide opens as a new document | 3 | 0.5 | 0.8 | 1 | 1.2 | open |
| 495 | 315 | Reader view: links to #name work, others open in the browser | 3 | 0.5 | 0.8 | 1 | 1.2 | open |
| 496 | 353 | Cmd+G with the find bar closed looks for the last text and leaves the bar closed | 3 | 0.5 | 0.8 | 1 | 1.2 | open |
| 497 | 364 | Double click on a word does not take a mark like _ next to it | 3 | 0.5 | 0.8 | 1 | 1.2 | open |
| 498 | 365 | Double click on a web address selects all of it | 3 | 0.5 | 0.8 | 1 | 1.2 | open |
| 499 | 395 | Status line: the count says selected when something is selected | 3 | 0.25 | 0.8 | 0.5 | 1.2 | open |
| 500 | 411 | Table view: long cells show in full in a tooltip | 3 | 0.5 | 0.8 | 1 | 1.2 | done (was there already) |
| 501 | 444 | Go Back also returns from a file that Cmd+click opened | 3 | 0.5 | 0.8 | 1 | 1.2 | open |
| 502 | 457 | Outline keeps its scroll place while headings are typed | 3 | 0.25 | 0.8 | 0.5 | 1.2 | open |
| 503 | 619 | About window has the version and the size of the app | 1 | 0.25 | 1 | 0.2 | 1.2 | open |
| 504 | 641 | A link made by a paste takes the words of the page title, never: no network is used | 1 | 0.25 | 0.5 | 0.1 | 1.2 | no (the app makes no network calls) |
| 505 | 731 | Duplicate with words selected in one line makes a second copy of the words, not of the line | 2 | 0.5 | 0.5 | 0.4 | 1.2 | open |
| 506 | 772 | Copy of a quote without its > marks, as a command | 2 | 0.5 | 0.5 | 0.4 | 1.2 | open |
| 507 | 832 | Cmd+Left on a heading goes to its first word, then to the # | 2 | 0.25 | 0.5 | 0.2 | 1.2 | open |
| 508 | 962 | To-do: a click on the box needs no Cmd while the pointer is a hand | 3 | 0.5 | 0.5 | 0.6 | 1.2 | open |
| 509 | 995 | Heading: Cmd+Return on it opens a new line below, from any place in it | 2 | 0.5 | 0.5 | 0.4 | 1.2 | open |
| 510 | 1016 | Outline: the menu command moves the keys to it when it opens, Escape brings them back | 2 | 0.5 | 0.5 | 0.4 | 1.2 | open |
| 511 | 52 | Wider or narrower text column, remembered | 4 | 0.5 | 0.8 | 1.5 | 1.1 | open |
| 512 | 78 | Table: columns line up again as a command | 4 | 1 | 0.8 | 3 | 1.1 | open |
| 513 | 89 | CSV: sort by click on a column title | 4 | 1 | 0.8 | 3 | 1.1 | open |
| 514 | 190 | Command line: text from a pipe opens as a new document | 2 | 1 | 0.8 | 1.5 | 1.1 | open |
| 515 | 241 | Bold on more paragraphs marks each one, not across the empty line | 2 | 1 | 0.8 | 1.5 | 1.1 | open |
| 516 | 335 | Bold on several list items marks the words of each one | 2 | 1 | 0.8 | 1.5 | 1.1 | open |
| 517 | 369 | Return at the end of a table row starts the next row with its bars | 2 | 1 | 0.8 | 1.5 | 1.1 | open |
| 518 | 903 | Tables: Return in the last row starts a new row with its bars | 2 | 0.5 | 0.8 | 0.7 | 1.1 | open |
| 519 | 53 | Choose the font: system, serif, mono, round | 5 | 0.5 | 0.8 | 2 | 1.0 | open |
| 520 | 83 | Insert date | 2 | 0.25 | 0.8 | 0.4 | 1.0 | open |
| 521 | 96 | Reader view keeps the scroll place after a switch | 5 | 0.5 | 0.8 | 2 | 1.0 | open |
| 522 | 116 | CSV: status line shows row and column name of the selected cell | 2 | 0.5 | 0.8 | 0.8 | 1.0 | open |
| 523 | 120 | Pointer becomes a hand over a link while Cmd is down | 5 | 0.25 | 0.8 | 1 | 1.0 | open |
| 524 | 126 | Tree: copy a part as tidy text | 2 | 0.5 | 0.8 | 0.8 | 1.0 | open |
| 525 | 145 | Copy the whole section under the heading at the caret | 2 | 0.5 | 0.8 | 0.8 | 1.0 | open |
| 526 | 146 | Select the section under the heading at the caret | 2 | 0.5 | 0.8 | 0.8 | 1.0 | open |
| 527 | 159 | Typing } or ] on an empty line of JSON moves it one step out | 2 | 0.5 | 0.8 | 0.8 | 1.0 | open |
| 528 | 163 | Bullet to number to to-do: one key goes through the kinds of list | 2 | 0.5 | 0.8 | 0.8 | 1.0 | open |
| 529 | 173 | Tidy numbers of the list at the caret: 1, 2, 3 | 3 | 0.5 | 1 | 1.5 | 1.0 | open |
| 530 | 211 | Quit remembers the unsaved new document | 4 | 2 | 0.5 | 4 | 1.0 | open |
| 531 | 218 | Reference links: jump from [a][b] to its line and back | 2 | 0.5 | 0.8 | 0.8 | 1.0 | open |
| 532 | 271 | Escaped marks \* show the backslash in the quiet colour | 2 | 0.25 | 0.8 | 0.4 | 1.0 | open |
| 533 | 284 | Find a heading: a # in front looks in headings only | 2 | 0.5 | 0.8 | 0.8 | 1.0 | open |
| 534 | 295 | File with a byte order mark keeps it, status line says so | 2 | 0.5 | 0.8 | 0.8 | 1.0 | open |
| 535 | 300 | Open the file next to this one: next and previous file in the folder | 3 | 1 | 0.5 | 1.5 | 1.0 | open |
| 536 | 322 | JSON: make it one line, as a command on the source | 2 | 0.5 | 0.8 | 0.8 | 1.0 | open |
| 537 | 323 | XML: jump between the start and end tag | 2 | 0.5 | 0.8 | 0.8 | 1.0 | open |
| 538 | 324 | XML: Return after a start tag goes one step in | 2 | 0.5 | 0.8 | 0.8 | 1.0 | open |
| 539 | 334 | Bold on a heading like # Title # leaves the closing marks outside | 1 | 0.5 | 1 | 0.5 | 1.0 | open |
| 540 | 463 | Window can go to half of the screen: smallest width 400 | 2 | 0.5 | 0.5 | 0.5 | 1.0 | open |
| 541 | 486 | JSON: Return between { and } opens the pair on three lines | 2 | 0.5 | 0.8 | 0.8 | 1.0 | open |
| 542 | 500 | Paste of one line that ends in a line end into the middle of a line drops that end | 2 | 0.5 | 0.5 | 0.5 | 1.0 | open |
| 543 | 506 | Cut of a whole line with nothing selected | 2 | 0.5 | 0.5 | 0.5 | 1.0 | open |
| 544 | 509 | Bold at the end of a bold word steps out of the marks | 2 | 0.5 | 0.5 | 0.5 | 1.0 | open |
| 545 | 544 | A typed < round selected words makes <words> | 1 | 0.25 | 0.8 | 0.2 | 1.0 | open |
| 546 | 547 | Undo after a typed mark went round the words selects just those words again | 2 | 0.25 | 0.8 | 0.4 | 1.0 | open |
| 547 | 551 | A pasted path of a file over words makes a link with a relative path | 2 | 0.5 | 0.8 | 0.8 | 1.0 | open |
| 548 | 553 | Link without an address: the empty ( ) has a warning colour | 2 | 0.25 | 0.8 | 0.4 | 1.0 | open |
| 549 | 558 | Find: the start place is the caret again when the last letter is taken away | 2 | 0.25 | 0.8 | 0.4 | 1.0 | open |
| 550 | 561 | Find: blanks at the ends of a pasted search text are shown | 2 | 0.25 | 0.8 | 0.4 | 1.0 | open |
| 551 | 573 | Status line reads its text aloud to VoiceOver only when asked, not on each key | 1 | 0.5 | 0.8 | 0.4 | 1.0 | open |
| 552 | 580 | Outline: very many headings scroll without a stop at 10,000 rows | 1 | 0.5 | 0.8 | 0.4 | 1.0 | open |
| 553 | 597 | Code block without a closing fence has a mark at its start | 2 | 0.5 | 0.8 | 0.8 | 1.0 | open |
| 554 | 622 | Memory goes down again after a 100 MB file is closed: a test that says so | 1 | 0.5 | 0.8 | 0.4 | 1.0 | open |
| 555 | 635 | A typed backtick round words that hold a backtick takes two | 1 | 0.5 | 0.8 | 0.4 | 1.0 | open |
| 556 | 640 | Paste of an address over an address that is selected keeps the undo step to one | 1 | 0.25 | 0.8 | 0.2 | 1.0 | open |
| 557 | 648 | Find: the round arrow goes away as soon as the caret moves | 1 | 0.25 | 0.8 | 0.2 | 1.0 | open |
| 558 | 657 | Title of a new document keeps : and / as typed, only the file name changes them | 2 | 0.25 | 0.8 | 0.4 | 1.0 | open |
| 559 | 663 | Front matter line title: names the new document | 2 | 0.25 | 0.8 | 0.4 | 1.0 | open |
| 560 | 668 | To-do: a line in a table with [ ] is left alone by Cmd+Return | 1 | 0.25 | 0.8 | 0.2 | 1.0 | open |
| 561 | 669 | To-do: Shift+Cmd+Return marks it and goes to the next open one | 2 | 0.5 | 0.5 | 0.5 | 1.0 | open |
| 562 | 671 | List: a dash typed in front of selected lines makes a list of them | 2 | 0.5 | 0.5 | 0.5 | 1.0 | open |
| 563 | 695 | Text size: the status line shows the new size for a second in points and the page in percent | 2 | 0.25 | 0.8 | 0.4 | 1.0 | open |
| 564 | 700 | Outline: Cmd+C on a row copies the heading line | 1 | 0.25 | 0.8 | 0.2 | 1.0 | open |
| 565 | 717 | CSV: blanks behind the comma are shown as they are | 1 | 0.25 | 0.8 | 0.2 | 1.0 | open |
| 566 | 718 | HTML page: Cmd+R loads the source again after an edit in another app | 1 | 0.5 | 0.8 | 0.4 | 1.0 | open |
| 567 | 721 | Save: a folder that went away gives Save As with the old name | 1 | 0.5 | 0.8 | 0.4 | 1.0 | open |
| 568 | 728 | Every command of the menu has one line in the README | 2 | 0.25 | 0.8 | 0.4 | 1.0 | open |
| 569 | 748 | Shift+Tab with words selected keeps just those words selected at a margin of one blank | 1 | 0.25 | 0.8 | 0.2 | 1.0 | open |
| 570 | 760 | Dragged text that is dropped in the same place changes nothing and makes no undo step | 1 | 0.25 | 0.8 | 0.2 | 1.0 | open |
| 571 | 761 | A pasted ftp or file address over words makes a link too | 1 | 0.25 | 0.8 | 0.2 | 1.0 | open |
| 572 | 777 | Table view: Cmd+Shift+C copies the title and the value of the selected row, one on each line | 2 | 0.5 | 0.5 | 0.5 | 1.0 | open |
| 573 | 780 | Table view: Escape clears the selected rows | 1 | 0.25 | 0.8 | 0.2 | 1.0 | open |
| 574 | 787 | Heading: a command to make the section of the caret one level deeper, with all below it | 2 | 0.5 | 0.8 | 0.8 | 1.0 | open |
| 575 | 795 | Quote: Return in front of its first word puts an empty quote line above | 1 | 0.25 | 0.8 | 0.2 | 1.0 | open |
| 576 | 816 | Replace: Tab in the last field goes to the buttons when full keyboard access is on | 1 | 0.5 | 0.8 | 0.4 | 1.0 | open |
| 577 | 818 | Outline: Down from the last heading stays there, with no beep | 1 | 0.25 | 0.8 | 0.2 | 1.0 | open |
| 578 | 821 | Status line: a click on the line ends offers LF and CRLF | 2 | 0.5 | 0.8 | 0.8 | 1.0 | open |
| 579 | 825 | Save: the date of the file on the disk is new only if there was an edit | 1 | 0.25 | 0.8 | 0.2 | 1.0 | open |
| 580 | 845 | Paste of a quote into a quote joins them at the same level | 2 | 0.5 | 0.5 | 0.5 | 1.0 | open |
| 581 | 847 | Paste of lines into a table cell joins them with blanks | 1 | 0.5 | 0.8 | 0.4 | 1.0 | open |
| 582 | 850 | Paste of a picture says that the app keeps no pictures, with a beep and a line in the status | 2 | 0.5 | 0.5 | 0.5 | 1.0 | open |
| 583 | 859 | Go to Line: a place such as (12,5) from other compilers works too | 1 | 0.25 | 0.8 | 0.2 | 1.0 | open |
| 584 | 890 | Headings: Cmd+1 on several selected lines changes each of them | 2 | 0.25 | 0.8 | 0.4 | 1.0 | open |
| 585 | 925 | Files: a file that is no UTF-8 names the first bad byte and its line | 1 | 0.5 | 0.8 | 0.4 | 1.0 | open |
| 586 | 927 | Speed: Cmd+Left in a 10 MB text takes less than one frame, a test that says so | 1 | 0.5 | 0.8 | 0.4 | 1.0 | open |
| 587 | 944 | Cmd+Shift+Left at the first word with nothing selected takes the marker only, ready to be typed over | 1 | 0.25 | 0.8 | 0.2 | 1.0 | open |
| 588 | 969 | Edit menu: Find Selection of macOS, Cmd+E, is told in the README as Inline Code | 1 | 0.25 | 0.8 | 0.2 | 1.0 | open |
| 589 | 980 | Paste of text from a PDF joins its short lines, as a command | 2 | 1 | 0.5 | 1 | 1.0 | open |
| 590 | 981 | Paste of text from a terminal drops its colour codes | 1 | 0.5 | 0.8 | 0.4 | 1.0 | open |
| 591 | 982 | Paste of curly quote marks into code makes them straight | 2 | 0.5 | 0.5 | 0.5 | 1.0 | open |
| 592 | 985 | Copy of selected items from the middle of a list drops the margin they share | 2 | 0.5 | 0.5 | 0.5 | 1.0 | open |
| 593 | 996 | Option+Return in an item starts a new item below without a cut of its words | 2 | 0.5 | 0.5 | 0.5 | 1.0 | open |
| 594 | 1006 | Links: Cmd+click with Shift copies the address in place of a visit | 1 | 0.5 | 0.8 | 0.4 | 1.0 | open |
| 595 | 1009 | Find: the field shows the number of matches for VoiceOver once, at the end of typing | 1 | 0.5 | 0.8 | 0.4 | 1.0 | open |
| 596 | 1026 | Speed: Select All in a 100 MB text shows its number of lines in one frame | 1 | 0.5 | 0.8 | 0.4 | 1.0 | open |
| 597 | 1028 | Speed: Join Lines on 10,000 lines takes less than one tenth of a second, a test that says so | 1 | 0.5 | 0.8 | 0.4 | 1.0 | open |
| 598 | 180 | Find: Escape puts the caret back where the search began if nothing was picked | 3 | 0.5 | 0.5 | 0.8 | 0.9 | open |
| 599 | 305 | Quit with no edits is instant, no window closing motion | 3 | 0.25 | 0.5 | 0.4 | 0.9 | open |
| 600 | 737 | Delete Line on an item of a numbered list renumbers the rest | 3 | 0.5 | 0.5 | 0.8 | 0.9 | open |
| 601 | 757 | A triple click on an item selects its words without the marker | 3 | 0.25 | 0.5 | 0.4 | 0.9 | open |
| 602 | 37 | Whole word switch in find | 3 | 0.5 | 0.8 | 1.5 | 0.8 | open |
| 603 | 42 | Find goes on over a file change with no lost place | 3 | 0.25 | 0.8 | 0.8 | 0.8 | open |
| 604 | 68 | Save keeps Finder tags and rights of the file | 4 | 0.5 | 0.8 | 2 | 0.8 | open |
| 605 | 70 | Files with old encodings: open as Latin 1 or UTF-16 | 3 | 1 | 0.8 | 3 | 0.8 | open |
| 606 | 118 | Move Line renumbers an ordered list | 2 | 0.5 | 0.8 | 1 | 0.8 | open |
| 607 | 128 | Footnote command: mark here, text at the end | 2 | 0.5 | 0.8 | 1 | 0.8 | open |
| 608 | 139 | Paste of many lines in a quote gives each line its mark | 2 | 0.5 | 0.8 | 1 | 0.8 | open |
| 609 | 140 | Paste an address with no selection: stays bare, but gets < > if it has a blank or parenthesis | 2 | 0.25 | 0.8 | 0.5 | 0.8 | open |
| 610 | 147 | Select in steps: word, line, block, section | 3 | 0.5 | 0.8 | 1.5 | 0.8 | open |
| 611 | 169 | Reverse the selected lines | 1 | 0.25 | 1 | 0.3 | 0.8 | open |
| 612 | 193 | Outline: Return in it goes back to the text | 1 | 0.5 | 1 | 0.6 | 0.8 | no (same as 277) |
| 613 | 205 | Open the folder in Terminal | 1 | 0.5 | 0.8 | 0.5 | 0.8 | open |
| 614 | 207 | Share menu in File | 2 | 0.5 | 0.8 | 1 | 0.8 | open |
| 615 | 213 | Broken #links get a mark on a command: check links | 2 | 1 | 0.8 | 2 | 0.8 | open |
| 616 | 225 | More contrast: colours follow the system choice | 1 | 1 | 0.8 | 1 | 0.8 | open |
| 617 | 226 | CSV: Cmd+F jumps through cells and shows the column | 3 | 0.5 | 0.8 | 1.5 | 0.8 | open |
| 618 | 227 | CSV: sum and count of the selected cells in the status line | 3 | 0.5 | 0.8 | 1.5 | 0.8 | open |
| 619 | 228 | JSON: a long number or date in seconds shows as a date in the tooltip | 2 | 0.5 | 0.8 | 1 | 0.8 | open |
| 620 | 256 | Home and End go to the ends of the line, as a choice | 2 | 0.5 | 0.5 | 0.6 | 0.8 | open |
| 621 | 268 | Language name behind the fence has a colour of its own | 2 | 0.25 | 0.8 | 0.5 | 0.8 | open |
| 622 | 274 | A hard line break of two blanks shows a small sign | 3 | 0.5 | 0.5 | 1 | 0.8 | open |
| 623 | 287 | Find: accents count only if you type them | 4 | 0.5 | 0.8 | 2 | 0.8 | open |
| 624 | 297 | A folder dropped on the app icon opens the panel in that folder | 2 | 0.25 | 0.8 | 0.5 | 0.8 | open |
| 625 | 308 | Cmd+Option+F puts the caret into Replace, as in Safari and Xcode | 2 | 0.25 | 0.5 | 0.3 | 0.8 | done |
| 626 | 316 | HTML page: pictures of the folder are shown | 3 | 1 | 0.5 | 2 | 0.8 | open |
| 627 | 318 | JSON: same key twice in an object gets a mark | 2 | 0.5 | 0.8 | 1 | 0.8 | open |
| 628 | 319 | JSON Lines files open with one tree row for each line | 2 | 1 | 0.8 | 2 | 0.8 | open |
| 629 | 320 | JSON with comments and commas at the end opens in the tree with a note | 2 | 1 | 0.8 | 2 | 0.8 | open |
| 630 | 325 | CSV: copy the column that is selected | 2 | 0.5 | 0.8 | 1 | 0.8 | open |
| 631 | 326 | CSV: the first row stays on top as a title, or not, as a choice | 3 | 0.5 | 0.5 | 1 | 0.8 | open |
| 632 | 370 | Return on an empty table row ends the table | 2 | 0.5 | 0.8 | 1 | 0.8 | open |
| 633 | 380 | Join Lines on a quote drops its second > | 1 | 0.5 | 0.8 | 0.5 | 0.8 | done (was there already) |
| 634 | 381 | Heading command on several lines makes each one a heading | 1 | 0.5 | 0.8 | 0.5 | 0.8 | open |
| 635 | 384 | Numbered list command goes on from the number above | 2 | 0.5 | 0.8 | 1 | 0.8 | open |
| 636 | 387 | Closing fence grows when the code holds a fence of the same length | 1 | 0.5 | 0.8 | 0.5 | 0.8 | done (was there already) |
| 637 | 389 | Horizontal Line uses *** if the line above would become a heading | 1 | 0.5 | 0.8 | 0.5 | 0.8 | open |
| 638 | 392 | Cmd+Return in the lines below an item works on that item | 2 | 0.5 | 0.8 | 1 | 0.8 | open |
| 639 | 402 | Outline: type a letter to go to the next heading that starts with it | 1 | 0.5 | 0.8 | 0.5 | 0.8 | open |
| 640 | 405 | Tree: Return on a value goes to its place in the source | 2 | 0.5 | 0.8 | 1 | 0.8 | open |
| 641 | 407 | Tree: long text values wrap in a tooltip | 2 | 0.5 | 0.8 | 1 | 0.8 | done (was there already) |
| 642 | 408 | Tree: web addresses in values open with Cmd+click | 2 | 0.5 | 0.8 | 1 | 0.8 | open |
| 643 | 409 | Tree: number of items is shown behind a closed list | 3 | 0.5 | 0.5 | 1 | 0.8 | done (was there already) |
| 644 | 413 | CSV: a row with too many or too few cells gets a mark | 2 | 0.5 | 0.8 | 1 | 0.8 | open |
| 645 | 414 | HTML page: a page with scripts says that they do not run | 1 | 0.5 | 0.8 | 0.5 | 0.8 | open |
| 646 | 419 | Very long lines: the status line says why colours are off | 1 | 0.5 | 0.8 | 0.5 | 0.8 | open |
| 647 | 422 | Save As keeps the line ends and the rights of the first file | 2 | 0.25 | 0.8 | 0.5 | 0.8 | open |
| 648 | 442 | Go Back keeps more than one place, and Go Forward | 2 | 0.5 | 0.8 | 1 | 0.8 | open |
| 649 | 450 | Next Heading at the last heading goes to the end of the text | 2 | 0.25 | 0.5 | 0.3 | 0.8 | open |
| 650 | 456 | Outline: rows of level 1 have a little room above | 3 | 0.25 | 0.5 | 0.5 | 0.8 | open |
| 651 | 462 | Window remembers full screen | 2 | 0.25 | 0.8 | 0.5 | 0.8 | open |
| 652 | 464 | Double click on the title bar follows the system choice | 2 | 0.25 | 0.5 | 0.3 | 0.8 | open |
| 653 | 466 | A pinch keeps the line under the fingers, not the line on top | 2 | 0.5 | 0.8 | 1 | 0.8 | open |
| 654 | 482 | Tree: copy a value as a line of source with its key | 1 | 0.5 | 0.8 | 0.5 | 0.8 | open |
| 655 | 489 | HTML source: Cmd+click on src and href opens them | 2 | 0.5 | 0.8 | 1 | 0.8 | open |
| 656 | 491 | Typed ``` with a language after it has its colour at once | 2 | 0.25 | 0.5 | 0.3 | 0.8 | open |
| 657 | 494 | Return behind a line that ends in two blanks keeps the caret in the item | 1 | 0.5 | 0.8 | 0.5 | 0.8 | open |
| 658 | 504 | Drop of text from another app puts the window in front | 2 | 0.25 | 0.5 | 0.3 | 0.8 | open |
| 659 | 516 | Table header row is bold in the source | 2 | 0.25 | 0.8 | 0.5 | 0.8 | open |
| 660 | 521 | Word count reads Chinese and Japanese text by characters | 1 | 1 | 0.8 | 1 | 0.8 | open |
| 661 | 528 | Settings of the app are in one place that defaults can read, listed in the README | 1 | 0.5 | 0.8 | 0.5 | 0.8 | open |
| 662 | 537 | Table view: Cmd+Plus and Minus set the size of its text | 2 | 0.5 | 0.8 | 1 | 0.8 | open |
| 663 | 538 | Tree: Cmd+Plus and Minus set the size of its text | 2 | 0.5 | 0.8 | 1 | 0.8 | open |
| 664 | 554 | Last edit: a second Cmd+[ walks through older edits | 2 | 0.5 | 0.8 | 1 | 0.8 | open |
| 665 | 595 | Code block: Cmd+A selects the block first, then the whole text | 2 | 0.5 | 0.5 | 0.6 | 0.8 | open |
| 666 | 596 | Code block: a typed fence inside a list item stands at the margin of the item | 2 | 0.5 | 0.5 | 0.6 | 0.8 | open |
| 667 | 606 | Drag of a file on the text with Option writes a link, without it opens the file | 2 | 0.5 | 0.8 | 1 | 0.8 | open |
| 668 | 609 | Save asks about a file that was made read-only after it was opened, before it fails | 1 | 0.5 | 0.8 | 0.5 | 0.8 | open |
| 669 | 628 | CSV: Return on a cell goes to its place in the source | 1 | 0.5 | 0.8 | 0.5 | 0.8 | open |
| 670 | 642 | Cmd+K with a file name selected makes a link to that file if it is in the folder | 2 | 0.5 | 0.5 | 0.6 | 0.8 | open |
| 671 | 655 | Replace: Cmd+Return in the Replace field changes all matches and closes the bar | 2 | 0.25 | 0.5 | 0.3 | 0.8 | open |
| 672 | 667 | To-do: Space right behind a new box adds no second blank | 2 | 0.25 | 0.5 | 0.3 | 0.8 | open |
| 673 | 749 | Escape with a selection leaves the caret at its end | 2 | 0.25 | 0.5 | 0.3 | 0.8 | open |
| 674 | 764 | A pasted address over words in a table escapes a bar in it | 1 | 0.5 | 0.5 | 0.3 | 0.8 | open |
| 675 | 782 | Table view: a cell that starts with = is copied as text a spreadsheet does not run | 1 | 0.5 | 0.5 | 0.3 | 0.8 | open |
| 676 | 805 | Bold: Cmd+B with the caret in front of the first letter of a word takes the word | 2 | 0.25 | 0.5 | 0.3 | 0.8 | open |
| 677 | 807 | Bold: a word joined by a hyphen is one word for the key | 2 | 0.25 | 0.5 | 0.3 | 0.8 | open |
| 678 | 808 | Bold in a heading: the outline row does not blink while the marks are written | 2 | 0.25 | 0.5 | 0.3 | 0.8 | open |
| 679 | 810 | Find: words with a different blank, such as a no-break one, are found too | 2 | 0.5 | 0.5 | 0.6 | 0.8 | open |
| 680 | 840 | Paste of a list behind the words of an item puts the list below as nested items | 2 | 0.5 | 0.5 | 0.6 | 0.8 | open |
| 681 | 904 | Tables: line up the bars of the table of the caret, as a command | 2 | 1 | 0.8 | 2 | 0.8 | open |
| 682 | 915 | Outline: the right click has Copy Heading and Copy Link | 1 | 0.5 | 0.8 | 0.5 | 0.8 | open |
| 683 | 920 | Print: page numbers and the file name at the foot | 1 | 0.5 | 0.8 | 0.5 | 0.8 | open |
| 684 | 942 | Option+Up in an item stops at the words, not at the marker | 2 | 0.25 | 0.5 | 0.3 | 0.8 | open |
| 685 | 973 | Edit menu: Undo names what it takes back: Undo Paste, Undo Box | 2 | 0.25 | 0.8 | 0.5 | 0.8 | open |
| 686 | 977 | Paste a second time at once turns the link that a paste made into the bare address | 2 | 0.5 | 0.5 | 0.6 | 0.8 | open |
| 687 | 991 | Duplicate Line on a done to-do gives an open one | 1 | 0.5 | 0.5 | 0.3 | 0.8 | open |
| 688 | 33 | Join Lines | 2 | 0.25 | 0.8 | 0.6 | 0.7 | no (same as 117) |
| 689 | 34 | Sort selected lines | 2 | 0.5 | 0.8 | 1.2 | 0.7 | no (same as 127) |
| 690 | 59 | Autosave, as a choice | 4 | 1 | 0.5 | 3 | 0.7 | open |
| 691 | 75 | Status line can be hidden | 2 | 0.25 | 0.8 | 0.6 | 0.7 | open |
| 692 | 280 | Outline divider: double click fits the longest heading | 2 | 0.25 | 0.8 | 0.6 | 0.7 | open |
| 693 | 425 | Save As name cuts a long heading at a word | 1 | 0.25 | 0.8 | 0.3 | 0.7 | open |
| 694 | 487 | JSON: a comma that is missing gets a mark at its place | 2 | 1 | 0.5 | 1.5 | 0.7 | open |
| 695 | 520 | Tooltip of the status line has the number of headings and links | 1 | 0.25 | 0.8 | 0.3 | 0.7 | open |
| 696 | 530 | Go to Line: 50% goes to the middle of the text | 1 | 0.25 | 0.8 | 0.3 | 0.7 | open |
| 697 | 591 | Tab in an empty document gives a tab and not four blanks when the file has tabs | 1 | 0.25 | 0.8 | 0.3 | 0.7 | open |
| 698 | 616 | Open Recent: Option shows the full paths | 1 | 0.25 | 0.8 | 0.3 | 0.7 | open |
| 699 | 790 | Heading: closing # marks go away with the opening ones | 1 | 0.25 | 0.8 | 0.3 | 0.7 | open |
| 700 | 842 | Paste of a numbered list into a numbered list goes on with its numbers | 2 | 0.5 | 0.5 | 0.7 | 0.7 | open |
| 701 | 844 | Paste of lines into a quote leaves blank lines without a blank behind the mark | 1 | 0.25 | 0.8 | 0.3 | 0.7 | open |
| 702 | 848 | Paste of tabs and lines from a spreadsheet offers a Markdown table by a command | 2 | 1 | 0.5 | 1.5 | 0.7 | open |
| 703 | 867 | Status line: a right click has Copy of what it says | 1 | 0.25 | 0.8 | 0.3 | 0.7 | open |
| 704 | 948 | Select Line keeps the caret line on screen when the line is longer than the window | 1 | 0.25 | 0.8 | 0.3 | 0.7 | open |
| 705 | 964 | Status line: the end of a selection as line and column in the tooltip | 1 | 0.25 | 0.8 | 0.3 | 0.7 | open |
| 706 | 971 | Edit menu: Speak the selection from the menu, Stop when it speaks | 1 | 0.25 | 0.8 | 0.3 | 0.7 | open |
| 707 | 992 | Duplicate Line on a heading leaves the outline on the new one | 1 | 0.25 | 0.8 | 0.3 | 0.7 | open |
| 708 | 1002 | Shift+Tab on an item keeps its words under the pointer, the view does not jump | 1 | 0.25 | 0.8 | 0.3 | 0.7 | open |
| 709 | 71 | Add a line end at the end of the file on save, as a choice | 3 | 0.25 | 0.5 | 0.6 | 0.6 | open |
| 710 | 86 | Remove all formatting from the selection | 3 | 0.5 | 0.8 | 2 | 0.6 | no (same as 125) |
| 711 | 170 | Remove double lines in the selection | 1 | 0.5 | 1 | 0.8 | 0.6 | open |
| 712 | 217 | Hover over a link with Cmd shows the address | 3 | 0.25 | 0.8 | 1 | 0.6 | open |
| 713 | 255 | Page Up and Down move the caret too | 3 | 0.25 | 0.5 | 0.6 | 0.6 | open |
| 714 | 350 | A small window opens its save question as a sheet of that window | 3 | 0.5 | 0.8 | 2 | 0.6 | open |
| 715 | 518 | Status line: Untitled has the size of the text, not 0 | 1 | 0.25 | 0.5 | 0.2 | 0.6 | open |
| 716 | 531 | Go to Line: a # and words go to the heading that starts with them | 2 | 0.5 | 0.5 | 0.8 | 0.6 | open |
| 717 | 575 | Full keyboard access: Tab goes from the text to outline, status line and back | 2 | 0.5 | 0.5 | 0.8 | 0.6 | open |
| 718 | 598 | Table: Return at the end of the header writes the line of dashes and an empty row | 2 | 0.5 | 0.5 | 0.8 | 0.6 | open |
| 719 | 603 | Paste keeps blank lines at the ends of the copied text out when the caret is in an item | 2 | 0.25 | 0.5 | 0.4 | 0.6 | open |
| 720 | 632 | Escape right after Bold with nothing typed takes the marks away | 2 | 0.25 | 0.5 | 0.4 | 0.6 | open |
| 721 | 645 | Find: Cmd+Return closes the bar also from the outline | 1 | 0.25 | 0.5 | 0.2 | 0.6 | open |
| 722 | 697 | Page zoom at its limit says so without a beep | 1 | 0.25 | 0.5 | 0.2 | 0.6 | open |
| 723 | 714 | JSON: a file that ends too early opens as far as it goes, with a note | 2 | 0.5 | 0.5 | 0.8 | 0.6 | open |
| 724 | 767 | Paste of lines with a shared margin into an item takes the margin of the item | 2 | 0.5 | 0.5 | 0.8 | 0.6 | open |
| 725 | 774 | Cut of a whole item takes its line end too | 2 | 0.25 | 0.5 | 0.4 | 0.6 | open |
| 726 | 784 | Tree: Cmd+A does not select what cannot be copied | 1 | 0.25 | 0.5 | 0.2 | 0.6 | open |
| 727 | 792 | Quote: a command to go one level deeper, beside the key that goes on and off | 1 | 0.5 | 0.5 | 0.4 | 0.6 | open |
| 728 | 798 | List: a number that is typed over in the first item renumbers the ones below | 2 | 0.5 | 0.5 | 0.8 | 0.6 | open |
| 729 | 809 | Inline code: Cmd+E on words with a line end in them makes a code block | 1 | 0.5 | 0.5 | 0.4 | 0.6 | open |
| 730 | 812 | Find: the field keeps the last twenty searches in its menu | 3 | 0.25 | 0.5 | 0.6 | 0.6 | open |
| 731 | 831 | Cmd+Left at the start of the line goes to the first word again, as other editors do | 1 | 0.25 | 0.5 | 0.2 | 0.6 | open |
| 732 | 836 | Option+Delete forward at the end of an item takes the marker of the next one, not its first word | 1 | 0.5 | 0.5 | 0.4 | 0.6 | open |
| 733 | 898 | Links: tooltip on a link with its address after a moment | 3 | 0.25 | 0.5 | 0.6 | 0.6 | open |
| 734 | 902 | Tables: the row of dashes is quiet, the header is not | 2 | 0.25 | 0.5 | 0.4 | 0.6 | open |
| 735 | 918 | Reader: Cmd+P prints the page or table | 2 | 0.5 | 0.5 | 0.8 | 0.6 | open |
| 736 | 945 | Select Line with Shift held adds the line above | 1 | 0.5 | 0.5 | 0.4 | 0.6 | open |
| 737 | 961 | To-do: the count of open boxes stands behind the heading in the outline, as a choice | 2 | 0.5 | 0.5 | 0.8 | 0.6 | open |
| 738 | 963 | Status line: a selection in one paragraph says its words, not its characters, after a click | 2 | 0.25 | 0.5 | 0.4 | 0.6 | open |
| 739 | 974 | Edit menu: Delete is off with nothing selected | 1 | 0.25 | 0.5 | 0.2 | 0.6 | open |
| 740 | 1013 | Outline: a click with Cmd copies #name of the heading | 1 | 0.5 | 0.5 | 0.4 | 0.6 | open |
| 741 | 1018 | Reader: Cmd+C with nothing selected in the page says so by a beep | 1 | 0.25 | 0.5 | 0.2 | 0.6 | open |
| 742 | 61 | More than one window | 6 | 2 | 0.5 | 13 | 0.5 | open |
| 743 | 95 | HTML: reader view follows dark mode | 4 | 0.5 | 0.5 | 2 | 0.5 | open |
| 744 | 171 | Wrap a paragraph hard at 80, and undo it | 2 | 0.5 | 0.8 | 1.5 | 0.5 | open |
| 745 | 183 | Find count of the selected word in the status line tooltip | 2 | 0.25 | 0.8 | 0.8 | 0.5 | open |
| 746 | 197 | Outline: words of each section in the row tooltip | 2 | 0.25 | 0.8 | 0.8 | 0.5 | open |
| 747 | 222 | Text column can go to the left of a wide window | 2 | 0.25 | 0.8 | 0.8 | 0.5 | open |
| 748 | 242 | Italic uses the same mark as the rest of the document: * or _ | 2 | 0.25 | 0.8 | 0.8 | 0.5 | open |
| 749 | 254 | Caret keeps its column over short lines and headings of other size | 4 | 0.5 | 0.5 | 2 | 0.5 | open |
| 750 | 276 | Outline shows only levels up to 3, as a choice | 1 | 0.5 | 0.8 | 0.8 | 0.5 | open |
| 751 | 286 | Find skips the marks: "a b" finds "a **b**" | 3 | 1 | 0.5 | 3 | 0.5 | open |
| 752 | 298 | Open panel shows only text files first, All Files as a choice | 3 | 0.25 | 0.5 | 0.8 | 0.5 | open |
| 753 | 341 | Cmd and scroll wheel change the text size, for a mouse | 1 | 0.5 | 0.5 | 0.5 | 0.5 | open |
| 754 | 342 | Cmd+K in [words][label] goes to the line that has the address | 1 | 0.5 | 1 | 1 | 0.5 | open |
| 755 | 354 | Find bar at the bottom edge never covers the match | 2 | 0.5 | 0.5 | 1 | 0.5 | open |
| 756 | 358 | Matches stay marked while the text under them is edited | 2 | 0.5 | 0.5 | 1 | 0.5 | open |
| 757 | 362 | Option+Up and Down go by paragraph and skip empty lines | 2 | 0.5 | 0.5 | 1 | 0.5 | open |
| 758 | 367 | Triple click leaves the line end out, so that typing keeps the line | 2 | 0.5 | 0.5 | 1 | 0.5 | open |
| 759 | 375 | Delete Line on the last item leaves no empty line behind | 2 | 0.25 | 0.5 | 0.5 | 0.5 | open |
| 760 | 376 | Duplicate Line on a selection inside one line doubles only the words | 2 | 0.25 | 0.5 | 0.5 | 0.5 | open |
| 761 | 388 | Inline Code on text with a backtick takes two backticks | 1 | 0.5 | 1 | 1 | 0.5 | open |
| 762 | 410 | Table view: Cmd+C on a row gives tabs, so a spreadsheet takes it | 2 | 0.5 | 0.5 | 1 | 0.5 | open |
| 763 | 417 | Log files follow new lines at the end while the caret is there | 2 | 1 | 0.5 | 2 | 0.5 | open |
| 764 | 428 | Text direction: lines in Arabic and Hebrew start on the right | 1 | 1 | 0.5 | 1 | 0.5 | open |
| 765 | 434 | Replace in the selected lines only | 2 | 1 | 0.5 | 2 | 0.5 | open |
| 766 | 469 | Show Source goes to the place that was on screen in the page | 2 | 1 | 0.5 | 2 | 0.5 | open |
| 767 | 472 | Table view: Find shows the count and the row | 2 | 0.5 | 0.5 | 1 | 0.5 | open |
| 768 | 476 | Tree: the row under the pointer has a soft background | 2 | 0.25 | 0.5 | 0.5 | 0.5 | open |
| 769 | 480 | Tree: double click on a value selects its text for copying | 2 | 0.5 | 0.5 | 1 | 0.5 | open |
| 770 | 502 | Paste of rich text keeps its links and bold as Markdown, with a key of its own | 3 | 1 | 0.5 | 3 | 0.5 | open |
| 771 | 542 | Bold in the middle of a bold run of several words ends it there, not at the word | 2 | 0.5 | 0.5 | 1 | 0.5 | open |
| 772 | 565 | Find in the page: the count of matches as in the source | 2 | 0.5 | 0.5 | 1 | 0.5 | open |
| 773 | 602 | Picture file that is not there: the link has a warning colour | 2 | 0.5 | 0.5 | 1 | 0.5 | open |
| 774 | 637 | A pasted address with a blank or line end inside it is put together again | 1 | 0.5 | 0.5 | 0.5 | 0.5 | open |
| 775 | 650 | Find: a match inside a closed part of the tree says so in the count | 1 | 0.25 | 0.8 | 0.4 | 0.5 | open |
| 776 | 654 | Replace: Undo after All selects the first place that changed | 2 | 0.25 | 0.5 | 0.5 | 0.5 | open |
| 777 | 705 | Status line: click on the kind name changes the kind for this text | 2 | 0.5 | 0.5 | 1 | 0.5 | open |
| 778 | 773 | Copy of a heading from the outline takes the whole section with Option | 1 | 0.5 | 0.5 | 0.5 | 0.5 | open |
| 779 | 785 | Tree: copy of an element keeps its first line at the left margin | 1 | 0.25 | 0.8 | 0.4 | 0.5 | open |
| 780 | 811 | Find: é is found when it is written as e and an accent | 2 | 0.5 | 0.5 | 1 | 0.5 | open |
| 781 | 835 | Option+Left stops at the first word of an item and does not land inside of [ ] | 2 | 0.25 | 0.5 | 0.5 | 0.5 | open |
| 782 | 858 | Go to Line: the name in a pasted place is compared with the open file, a different one gets a note | 1 | 0.5 | 0.5 | 0.5 | 0.5 | open |
| 783 | 870 | Status line: words of the section of the caret in the tooltip | 2 | 0.25 | 0.5 | 0.5 | 0.5 | open |
| 784 | 882 | Lists: Shift+Tab on a paragraph of an item moves only that paragraph | 1 | 0.25 | 0.8 | 0.4 | 0.5 | open |
| 785 | 888 | Quotes: callout marks such as [!NOTE] have a colour of their own | 2 | 0.25 | 0.5 | 0.5 | 0.5 | open |
| 786 | 917 | Reader: the scroll place of a page is kept while the app runs | 2 | 0.25 | 0.5 | 0.5 | 0.5 | open |
| 787 | 965 | Status line: the place shown is the moving end of a selection | 2 | 0.25 | 0.5 | 0.5 | 0.5 | open |
| 788 | 978 | Paste history: the place of the last paste can be selected by a key | 1 | 0.5 | 0.5 | 0.5 | 0.5 | open |
| 789 | 47 | Line of the caret has a soft background | 5 | 0.25 | 0.5 | 1.5 | 0.4 | open |
| 790 | 49 | Line numbers, off by default | 4 | 0.5 | 0.8 | 4 | 0.4 | open |
| 791 | 51 | Typewriter mode keeps the line in the middle | 2 | 0.5 | 0.8 | 2 | 0.4 | open |
| 792 | 148 | Triple click on an item selects its text without the marker | 3 | 0.25 | 0.5 | 1 | 0.4 | open |
| 793 | 194 | Outline: Left and Right keys skip to the heading above and below of the same level | 1 | 0.5 | 0.8 | 1 | 0.4 | open |
| 794 | 248 | Paste of an image address makes an image, not a link, with Option | 1 | 0.5 | 0.5 | 0.6 | 0.4 | open |
| 795 | 260 | Text column is centred with half pixels rounded: sharp letters on each screen | 2 | 0.25 | 0.5 | 0.6 | 0.4 | open |
| 796 | 275 | Outline can be on the right side | 1 | 0.25 | 1 | 0.6 | 0.4 | open |
| 797 | 278 | Outline: right click copies the section or its #name | 1 | 0.5 | 0.8 | 1 | 0.4 | open |
| 798 | 293 | A file on a slow or lost network drive does not block the window | 2 | 2 | 0.5 | 5 | 0.4 | open |
| 799 | 299 | Open panel shows hidden files with a check box | 1 | 0.25 | 0.8 | 0.5 | 0.4 | open |
| 800 | 304 | Dock icon shows a dot while the text is not saved | 2 | 0.25 | 0.5 | 0.6 | 0.4 | open |
| 801 | 340 | Pinch works in the page, the table and the tree | 2 | 0.5 | 0.8 | 2 | 0.4 | open |
| 802 | 345 | Open Recent shows the place of the file as a small second line | 2 | 0.25 | 0.8 | 1 | 0.4 | open |
| 803 | 355 | Find: a line end can be typed with Option+Return | 1 | 0.5 | 0.8 | 1 | 0.4 | open |
| 804 | 374 | Table: a row can be moved up and down, never above the header | 1 | 0.5 | 0.8 | 1 | 0.4 | open |
| 805 | 377 | Duplicate Line on a numbered item gives the copy the next number | 1 | 0.5 | 0.8 | 1 | 0.4 | open |
| 806 | 394 | Status line shows the column in characters as people count them: an emoji is one | 1 | 0.25 | 0.8 | 0.5 | 0.4 | open |
| 807 | 398 | Tooltip of the status line gives the size of the file on the disk | 1 | 0.25 | 0.8 | 0.5 | 0.4 | open |
| 808 | 401 | Outline: an empty heading shows a quiet dash | 1 | 0.25 | 0.8 | 0.5 | 0.4 | open |
| 809 | 437 | Replace: Shift+Return replaces and goes back to the match before | 1 | 0.25 | 0.5 | 0.3 | 0.4 | open |
| 810 | 441 | Replace keeps the find field text when a selection is only one blank | 1 | 0.25 | 0.5 | 0.3 | 0.4 | open |
| 811 | 449 | Go to Line goes on as a small field in the window, not as a question | 2 | 0.5 | 0.8 | 2 | 0.4 | open |
| 812 | 535 | Page zoom keeps the words in the middle of the screen in the middle | 2 | 0.25 | 0.5 | 0.6 | 0.4 | open |
| 813 | 545 | A typed = twice round selected words makes a highlight | 1 | 0.25 | 0.5 | 0.3 | 0.4 | open |
| 814 | 556 | Lines that changed since the save have a thin bar at the left | 3 | 0.5 | 0.5 | 2 | 0.4 | open |
| 815 | 570 | Status line: click on the word count or size goes through words, characters, bytes | 2 | 0.25 | 0.5 | 0.6 | 0.4 | open |
| 816 | 587 | Number typed in front of a list of bullets makes only that line a number | 1 | 0.25 | 0.5 | 0.3 | 0.4 | open |
| 817 | 600 | Image line: Space over it shows the picture in Quick Look | 2 | 0.5 | 0.5 | 1.2 | 0.4 | open |
| 818 | 611 | Files of iCloud that are not on this Mac load with a note, not with a beep | 1 | 1 | 0.5 | 1.2 | 0.4 | open |
| 819 | 612 | File that is locked in Finder: Unlock in the question | 1 | 0.5 | 0.5 | 0.6 | 0.4 | open |
| 820 | 624 | Scroll of a 10 MB text at 120 frames has no lost frame: a test that counts them | 2 | 0.5 | 0.5 | 1.2 | 0.4 | open |
| 821 | 636 | A pasted telephone number over words makes a tel: link | 1 | 0.25 | 0.5 | 0.3 | 0.4 | open |
| 822 | 639 | A pasted address loses its tracking parts such as utm_source, as a choice | 2 | 0.25 | 0.5 | 0.6 | 0.4 | open |
| 823 | 643 | Cmd+K on an empty line writes < > for a bare address | 1 | 0.25 | 0.5 | 0.3 | 0.4 | open |
| 824 | 647 | Find: the last match of the text says that it is the last before the search goes over the end | 1 | 0.25 | 0.5 | 0.3 | 0.4 | open |
| 825 | 664 | New document with the clipboard text when Option is down | 1 | 0.5 | 0.5 | 0.6 | 0.4 | open |
| 826 | 666 | To-do: Cmd+Return at an empty box starts the words, it does not mark an empty item | 1 | 0.25 | 0.5 | 0.3 | 0.4 | open |
| 827 | 699 | Outline: titles in *italic* or **bold** are shown with that look and no marks | 2 | 0.25 | 0.5 | 0.6 | 0.4 | open |
| 828 | 703 | Status line: Read-only is a button that offers a copy | 1 | 0.5 | 0.5 | 0.6 | 0.4 | open |
| 829 | 706 | Status line: the count of a selection is there also in the table view | 1 | 0.25 | 0.8 | 0.5 | 0.4 | open |
| 830 | 716 | CSV: a file with one column opens as text with no table | 1 | 0.25 | 0.5 | 0.3 | 0.4 | open |
| 831 | 742 | Option+Backspace stops at a mark such as ** and does not take half of a pair | 2 | 0.25 | 0.5 | 0.6 | 0.4 | open |
| 832 | 765 | A pasted address with a closing full stop or comma from a sentence loses it | 1 | 0.25 | 0.5 | 0.3 | 0.4 | open |
| 833 | 775 | Table view: one row that is copied from a table of one row has no titles, and the tooltip says how to get them | 1 | 0.25 | 0.5 | 0.3 | 0.4 | open |
| 834 | 796 | List: a blank typed twice behind the marker is taken as a slip and leaves one | 1 | 0.25 | 0.5 | 0.3 | 0.4 | open |
| 835 | 838 | Words deleted by Cmd+Backspace come back with Control+Y | 1 | 0.25 | 0.5 | 0.3 | 0.4 | open |
| 836 | 854 | Paste of a very long line leaves the window ready in less than a tenth of a second | 1 | 0.5 | 0.5 | 0.6 | 0.4 | open |
| 837 | 865 | Status line: a click on Read-only file shows the file in Finder | 1 | 0.25 | 0.5 | 0.3 | 0.4 | open |
| 838 | 869 | Status line: the percent of the text that is above the screen, in the tooltip | 1 | 0.25 | 0.5 | 0.3 | 0.4 | open |
| 839 | 877 | Lists: a blank line between two items stays when one of them moves up or down | 1 | 0.5 | 0.5 | 0.6 | 0.4 | open |
| 840 | 886 | To-do: remove done items by a command, one undo step | 1 | 0.5 | 0.5 | 0.6 | 0.4 | open |
| 841 | 889 | Headings: a # without a blank behind it gets a hint, for it is no heading | 2 | 0.25 | 0.5 | 0.6 | 0.4 | open |
| 842 | 900 | Code: long lines of code wrap with their margin | 2 | 0.25 | 0.5 | 0.6 | 0.4 | open |
| 843 | 939 | Control+E at the end of an item with blanks behind it goes to the last word first | 1 | 0.25 | 0.5 | 0.3 | 0.4 | open |
| 844 | 946 | Select Line on a caret in an item with nested items: the third press takes all of them | 1 | 0.5 | 0.5 | 0.6 | 0.4 | open |
| 845 | 951 | Join Lines: a word cut by a hyphen at the line end is put together, with Option | 1 | 0.5 | 0.5 | 0.6 | 0.4 | open |
| 846 | 958 | To-do: Cmd+Return on a heading marks all open to-dos of its section | 1 | 0.5 | 0.5 | 0.6 | 0.4 | open |
| 847 | 966 | Status line: a very narrow window drops the column first, then the kind, never the line | 1 | 0.25 | 0.8 | 0.5 | 0.4 | open |
| 848 | 968 | Status line: the size of a file in the reader view of HTML too | 1 | 0.25 | 0.5 | 0.3 | 0.4 | open |
| 849 | 986 | Copy with Option takes the text with its line numbers, for a review | 1 | 0.5 | 0.5 | 0.6 | 0.4 | open |
| 850 | 987 | Copy Link to This File with the line of the caret, for a note in another app | 1 | 0.5 | 0.5 | 0.6 | 0.4 | open |
| 851 | 989 | Move Line over the edge of a code block carries the line past the whole block | 1 | 0.5 | 0.5 | 0.7 | 0.4 | open |
| 852 | 997 | Return in a long number list keeps the words of all items in one column | 2 | 0.25 | 0.5 | 0.6 | 0.4 | open |
| 853 | 998 | Return after a line that ends in a colon starts a bullet list, never by itself | 1 | 0.25 | 0.5 | 0.3 | 0.4 | open |
| 854 | 1020 | Table view: a drag of a column title moves the column, the file stays as it is | 1 | 0.25 | 0.5 | 0.3 | 0.4 | open |
| 855 | 1025 | Window: the title of a file in iCloud has no long folder name | 1 | 0.25 | 0.5 | 0.3 | 0.4 | open |
| 856 | 44 | Fold outline levels | 3 | 0.5 | 0.8 | 4 | 0.3 | open |
| 857 | 48 | Matching bracket gets a mark | 3 | 0.25 | 0.8 | 2 | 0.3 | open |
| 858 | 65 | Paste an image: saves a file next to the document and links it | 3 | 1 | 0.5 | 5 | 0.3 | open |
| 859 | 77 | Table: Tab goes to the next cell | 4 | 0.5 | 0.5 | 3 | 0.3 | open |
| 860 | 87 | Copy as HTML | 4 | 1 | 0.5 | 6 | 0.3 | open |
| 861 | 97 | More text kinds: YAML and TOML colours | 4 | 1 | 0.5 | 6 | 0.3 | open |
| 862 | 160 | A second mark typed at a closing mark steps over it | 4 | 0.25 | 0.5 | 1.5 | 0.3 | open |
| 863 | 165 | Move done to-dos to the end of the list | 1 | 0.5 | 0.8 | 1.5 | 0.3 | open |
| 864 | 258 | Click left of the text column starts a line selection | 2 | 0.5 | 0.5 | 1.5 | 0.3 | open |
| 865 | 272 | Heading marks # hang in the margin, the words line up | 4 | 0.5 | 0.5 | 3 | 0.3 | open |
| 866 | 344 | Cmd+K on a # heading name offers the headings of this document | 2 | 1 | 0.5 | 3 | 0.3 | open |
| 867 | 363 | Option+Delete stops at Markdown marks | 2 | 0.5 | 0.5 | 1.5 | 0.3 | open |
| 868 | 366 | Double click on a bracket selects what is inside | 1 | 0.5 | 0.8 | 1.5 | 0.3 | open |
| 869 | 440 | Replace All shows the new words in colour until the next key | 2 | 0.5 | 0.5 | 1.5 | 0.3 | open |
| 870 | 451 | Previous and Next Heading of the same level | 1 | 0.5 | 0.5 | 0.8 | 0.3 | open |
| 871 | 475 | Table view: the header takes the first line only if it has no numbers | 1 | 0.5 | 0.5 | 0.8 | 0.3 | open |
| 872 | 484 | Tree: find opens only the parts that hold a match, and closes them after | 2 | 0.5 | 0.5 | 1.5 | 0.3 | open |
| 873 | 485 | Tidy text of JSON keeps short lists on one line | 2 | 0.5 | 0.5 | 1.5 | 0.3 | open |
| 874 | 490 | HTML page: Cmd+F marks all matches, not only one | 2 | 0.5 | 0.5 | 1.5 | 0.3 | open |
| 875 | 507 | Copy in code leaves the shared margin out | 1 | 0.5 | 0.5 | 0.8 | 0.3 | open |
| 876 | 525 | Reload from the disk marks the lines that changed for a second | 2 | 0.5 | 0.5 | 1.5 | 0.3 | open |
| 877 | 526 | A file that was opened from an archive or a disk image says so when it cannot be saved | 1 | 0.5 | 0.5 | 0.8 | 0.3 | open |
| 878 | 546 | A typed mark on selected words in several lines goes round each line | 1 | 0.5 | 0.5 | 0.8 | 0.3 | open |
| 879 | 557 | Go to the next and previous change since the save | 2 | 0.5 | 0.5 | 1.5 | 0.3 | open |
| 880 | 569 | Status line: the column is shown as 1 to 5 for a selection in one line | 1 | 0.25 | 0.5 | 0.4 | 0.3 | open |
| 881 | 583 | Outline: the level of a heading goes up and down with Cmd+Left and Right | 1 | 0.5 | 0.5 | 0.8 | 0.3 | open |
| 882 | 590 | To-do: a done item can take the date of today behind it, as a command | 1 | 0.25 | 0.5 | 0.4 | 0.3 | open |
| 883 | 626 | JSON: Cmd+click on a $ref goes to the part it names | 1 | 0.5 | 0.5 | 0.8 | 0.3 | open |
| 884 | 627 | XML: Cmd+Option+Up and Down go to the parent and the next brother in the source | 1 | 0.5 | 0.5 | 0.8 | 0.3 | open |
| 885 | 652 | Find: a selection of a few words gives the count when the bar is open, with no search key | 1 | 0.25 | 0.5 | 0.4 | 0.3 | open |
| 886 | 665 | New document starts with the caret in a heading line, as a choice | 1 | 0.25 | 0.5 | 0.4 | 0.3 | open |
| 887 | 672 | List: Return in the middle of a link in an item goes behind the link | 1 | 0.25 | 0.5 | 0.4 | 0.3 | open |
| 888 | 674 | List: two empty lines in a row end the list for the next number too | 1 | 0.25 | 0.5 | 0.4 | 0.3 | open |
| 889 | 680 | Heading: Tab and Shift+Tab in it change its level when the caret is at its start | 1 | 0.25 | 0.5 | 0.4 | 0.3 | open |
| 890 | 681 | Heading: a new one of the same level as the last by a key | 1 | 0.25 | 0.5 | 0.4 | 0.3 | open |
| 891 | 686 | Code block: triple click selects a line without its margin | 1 | 0.25 | 0.5 | 0.4 | 0.3 | open |
| 892 | 689 | Table: a typed bar inside inline code gets its backslash | 1 | 0.25 | 0.5 | 0.4 | 0.3 | open |
| 893 | 690 | Image: a pasted address that ends in .png over words makes a link, with Shift+Cmd+I an image | 1 | 0.25 | 0.5 | 0.4 | 0.3 | open |
| 894 | 694 | Caret line stays at the same height on screen when lines above change by Replace | 1 | 0.25 | 0.5 | 0.4 | 0.3 | open |
| 895 | 707 | Table view: Cmd+Return opens an address in the selected cell | 1 | 0.25 | 0.5 | 0.4 | 0.3 | open |
| 896 | 712 | Tree: the path in the status line can be copied by a click | 1 | 0.25 | 0.5 | 0.4 | 0.3 | open |
| 897 | 751 | Cmd+Right in a line with two blanks at its end stops behind the words first | 1 | 0.25 | 0.5 | 0.4 | 0.3 | open |
| 898 | 771 | Paste of code into a code block that holds a fence makes the fences of the block longer | 1 | 0.5 | 0.5 | 0.8 | 0.3 | open |
| 899 | 802 | Code block: a paste of three backticks in the text makes no half block: the text below keeps its look | 1 | 0.5 | 0.5 | 0.8 | 0.3 | open |
| 900 | 826 | Open: a file with the name of a folder in a dropped list says what was not opened | 1 | 0.25 | 0.5 | 0.4 | 0.3 | open |
| 901 | 878 | Lists: sort the selected items by name, as a command | 1 | 0.5 | 0.5 | 0.8 | 0.3 | open |
| 902 | 891 | Headings: moving one with Cmd+Control+Up takes its section along, with Option | 1 | 0.5 | 0.5 | 0.8 | 0.3 | open |
| 903 | 895 | Links: Escape while the empty address is selected takes the link marks away | 1 | 0.25 | 0.5 | 0.4 | 0.3 | open |
| 904 | 909 | Find: Option+Return in the field selects all matches | 1 | 0.5 | 0.5 | 0.8 | 0.3 | open |
| 905 | 940 | Control+A in a table row goes to the start of the cell, then of the row | 1 | 0.25 | 0.5 | 0.4 | 0.3 | open |
| 906 | 941 | Control+T changes two letters and never takes a mark such as * apart | 1 | 0.25 | 0.5 | 0.4 | 0.3 | open |
| 907 | 943 | Shift+Option+Up selects up to the first word of an item | 1 | 0.25 | 0.5 | 0.4 | 0.3 | open |
| 908 | 967 | Status line: a drop of a file on it opens the file | 1 | 0.25 | 0.5 | 0.4 | 0.3 | open |
| 909 | 993 | Heading keys on a list item keep the bullet: - ## Title | 1 | 0.25 | 0.5 | 0.4 | 0.3 | open |
| 910 | 1014 | Outline: headings in a quote are listed with a quiet sign | 1 | 0.25 | 0.5 | 0.4 | 0.3 | open |
| 911 | 1021 | Files: a file that is open in another editor with unsaved text gets a note | 1 | 0.5 | 0.5 | 0.8 | 0.3 | open |
| 912 | 39 | Regular expressions in find | 3 | 1 | 0.5 | 8 | 0.2 | open |
| 913 | 41 | Marks in the scroll bar where matches are | 4 | 0.5 | 0.5 | 4 | 0.2 | open |
| 914 | 60 | Versions: browse old saves | 3 | 1 | 0.5 | 8 | 0.2 | open |
| 915 | 62 | Native tabs | 5 | 1 | 0.5 | 13 | 0.2 | open |
| 916 | 84 | Footnote: jump between mark and text | 2 | 0.5 | 0.5 | 3 | 0.2 | open |
| 917 | 99 | Quick Look for Markdown files | 4 | 1 | 0.5 | 8 | 0.2 | open |
| 918 | 167 | Delete Line on an item takes its nested items if they are selected in part | 2 | 0.25 | 0.5 | 1 | 0.2 | open |
| 919 | 172 | Tidy the marks of a list: all - or all * | 1 | 0.25 | 0.8 | 1 | 0.2 | open |
| 920 | 174 | Heading made with === or --- becomes a # heading by command | 1 | 0.25 | 0.8 | 0.8 | 0.2 | open |
| 921 | 182 | Find: headings with a match get a dot in the outline | 2 | 0.5 | 0.5 | 2 | 0.2 | open |
| 922 | 184 | Find All: select each match at once | 2 | 0.5 | 0.5 | 2 | 0.2 | open |
| 923 | 208 | Export the page as HTML file | 3 | 1 | 0.5 | 6 | 0.2 | open |
| 924 | 215 | Link colour of a target that is there differs from one that is not | 2 | 0.5 | 0.5 | 3 | 0.2 | open |
| 925 | 216 | Rename a heading: links to its #name follow | 1 | 1 | 0.5 | 3 | 0.2 | open |
| 926 | 220 | Invisible blanks at a line end are shown while the caret is on that line | 3 | 0.5 | 0.5 | 3 | 0.2 | open |
| 927 | 223 | Cursor stays visible: thicker caret as a choice | 2 | 0.25 | 0.5 | 1 | 0.2 | open |
| 928 | 231 | Spelling language follows a lang line in the front matter | 1 | 0.5 | 0.5 | 1 | 0.2 | open |
| 929 | 251 | Right click on a word outside a selection does not lose the scroll place | 2 | 0.25 | 0.5 | 1 | 0.2 | open |
| 930 | 263 | Long addresses wrap at / and not in the middle of a name | 3 | 0.25 | 0.5 | 1.5 | 0.2 | open |
| 931 | 267 | Code block has one soft box, not one stripe for each line | 3 | 0.25 | 0.5 | 1.5 | 0.2 | open |
| 932 | 269 | Colours in code blocks for the most used languages | 4 | 1 | 0.5 | 10 | 0.2 | open |
| 933 | 273 | Marks are hidden until the caret is on that line | 4 | 1 | 0.5 | 13 | 0.2 | open |
| 934 | 285 | Find shows the line of the match when it is folded in the tree | 1 | 0.5 | 0.5 | 1.5 | 0.2 | open |
| 935 | 288 | Replace keeps capitals: Foo to Bar, foo to bar | 2 | 0.25 | 0.5 | 1.5 | 0.2 | open |
| 936 | 296 | File with NUL bytes opens as read only text with a note | 1 | 0.5 | 0.5 | 1.5 | 0.2 | open |
| 937 | 321 | JSON: sort the keys as a command on the source | 1 | 0.5 | 0.8 | 2 | 0.2 | open |
| 938 | 348 | A file on a disk that sleeps does not hold up the Open Recent menu | 1 | 1 | 0.5 | 2 | 0.2 | open |
| 939 | 349 | Save question says how many words would be lost | 1 | 0.25 | 0.5 | 0.5 | 0.2 | open |
| 940 | 351 | Quit while the save panel is open does not lose the choice | 1 | 0.5 | 0.5 | 1 | 0.2 | open |
| 941 | 356 | Find: long text in the field shows its start after Return | 1 | 0.25 | 0.5 | 0.5 | 0.2 | open |
| 942 | 371 | Bar typed in a table header gives the line of dashes below | 1 | 0.5 | 0.5 | 1.5 | 0.2 | open |
| 943 | 373 | Table: add a column left or right of the caret | 1 | 1 | 0.5 | 3 | 0.2 | open |
| 944 | 393 | Marking a to-do as done marks the ones below it too, with Option | 1 | 0.5 | 0.5 | 1.5 | 0.2 | open |
| 945 | 403 | Outline hides by itself in a narrow window and comes back | 2 | 0.5 | 0.5 | 2 | 0.2 | open |
| 946 | 412 | Table view: empty cells look other than cells with blanks | 1 | 0.25 | 0.5 | 0.5 | 0.2 | open |
| 947 | 415 | XML: the name of the start tag changes with the end tag | 1 | 1 | 0.5 | 3 | 0.2 | open |
| 948 | 421 | Save of a file that another program changed shows what is different | 2 | 1 | 0.5 | 4 | 0.2 | open |
| 949 | 426 | Two starts of the app with the same file show one window | 1 | 0.5 | 0.5 | 1 | 0.2 | open |
| 950 | 436 | Replace field remembers its last words after a start | 1 | 0.25 | 0.5 | 0.5 | 0.2 | open |
| 951 | 438 | Replace takes a line end and a tab in its field | 1 | 0.5 | 0.5 | 1 | 0.2 | open |
| 952 | 439 | Replace All says before it starts when it would change more than 1000 places | 1 | 0.25 | 0.5 | 0.5 | 0.2 | open |
| 953 | 443 | Go Back works in the tree and the page too | 2 | 0.5 | 0.5 | 2 | 0.2 | open |
| 954 | 452 | Outline: Page Up and Down scroll the list, not the text | 1 | 0.25 | 0.5 | 0.5 | 0.2 | open |
| 955 | 455 | Outline: double click selects the words of the heading | 1 | 0.25 | 0.5 | 0.5 | 0.2 | open |
| 956 | 459 | Outline width goes back to normal with a double click on its title | 1 | 0.25 | 0.5 | 0.5 | 0.2 | open |
| 957 | 474 | Table view: numbers have a sum in the tooltip of the status line | 1 | 0.5 | 0.5 | 1.5 | 0.2 | open |
| 958 | 493 | Typed * at a line start and Return on a list of - goes on with - | 1 | 0.25 | 0.5 | 0.5 | 0.2 | open |
| 959 | 495 | Return on a heading with a # at its end puts the new line below, not the mark | 1 | 0.25 | 0.5 | 0.5 | 0.2 | open |
| 960 | 496 | Tab on a paragraph under an item moves the paragraph into the item | 1 | 0.5 | 0.5 | 1 | 0.2 | open |
| 961 | 501 | Paste of a table from a web page gives a Markdown table | 1 | 1 | 0.5 | 2 | 0.2 | open |
| 962 | 511 | Heading keys work on === and --- headings | 1 | 0.25 | 0.8 | 0.8 | 0.2 | open |
| 963 | 514 | Highlight marks ==words== have a soft background | 1 | 0.25 | 0.5 | 0.8 | 0.2 | open |
| 964 | 515 | Keyboard keys in <kbd> have the look of code | 1 | 0.25 | 0.5 | 0.5 | 0.2 | open |
| 965 | 519 | Status line names the match of Find when the bar is closed: 3 of 17 | 1 | 0.25 | 0.5 | 0.5 | 0.2 | open |
| 966 | 527 | Open a folder in the panel: the last file of it is selected | 1 | 0.25 | 0.5 | 0.8 | 0.2 | open |
| 967 | 536 | Page zoom of a file is forgotten when another site-like page is opened, as a choice | 1 | 0.25 | 0.5 | 0.6 | 0.2 | open |
| 968 | 539 | Bold on an empty line inside a list keeps the caret between the marks after Return | 1 | 0.25 | 0.5 | 0.5 | 0.2 | open |
| 969 | 548 | Cmd+K with an address in the clipboard says so in the placeholder, without reading it before | 1 | 0.25 | 0.5 | 0.8 | 0.2 | open |
| 970 | 549 | Cmd+K on several selected lines makes a list of links | 1 | 0.25 | 0.5 | 0.8 | 0.2 | open |
| 971 | 552 | A pasted address over an image alt text goes to the image address | 1 | 0.25 | 0.5 | 0.5 | 0.2 | open |
| 972 | 560 | Find: the count has the number at once also for a text of 10 MB, by a search in parts | 1 | 0.5 | 0.5 | 1.5 | 0.2 | open |
| 973 | 566 | Find in the tree: Return opens the row and shows its place in the source on Cmd+Return | 1 | 0.25 | 0.5 | 0.6 | 0.2 | open |
| 974 | 568 | Replace: preview of the next change in the count label | 1 | 0.25 | 0.5 | 0.8 | 0.2 | open |
| 975 | 571 | Status line: the language of a code block when the caret is in it | 1 | 0.25 | 0.5 | 0.6 | 0.2 | open |
| 976 | 574 | VoiceOver: headings of the source are in the rotor | 1 | 1 | 0.5 | 2 | 0.2 | open |
| 977 | 585 | Heading 1 on a line in bold takes the bold marks away | 1 | 0.25 | 0.5 | 0.5 | 0.2 | open |
| 978 | 599 | Table: paste of cells from a table view goes in as a Markdown table | 1 | 0.5 | 0.5 | 1 | 0.2 | open |
| 979 | 601 | Image line: size of the picture in the tooltip | 1 | 0.25 | 0.5 | 0.8 | 0.2 | open |
| 980 | 604 | Paste shows for a moment what came in, by a soft colour | 1 | 0.25 | 0.5 | 0.6 | 0.2 | open |
| 981 | 605 | Copy with a caret in a table takes the cell when nothing is selected | 1 | 0.25 | 0.5 | 0.5 | 0.2 | open |
| 982 | 617 | Last window state per kind of file: the outline is hidden for CSV and shown for Markdown | 1 | 0.25 | 0.5 | 0.6 | 0.2 | open |
| 983 | 623 | Key press in a line of 1 MB stays under 16 ms | 1 | 1 | 0.5 | 2 | 0.2 | open |
| 984 | 633 | A third typed * round selected words makes them bold and italic, a fourth goes back to plain | 1 | 0.25 | 0.5 | 0.5 | 0.2 | open |
| 985 | 634 | A typed quote mark round selected words follows the curly style of the document | 1 | 0.25 | 0.5 | 0.6 | 0.2 | open |
| 986 | 659 | Title of a saved file shows its first heading behind the name, as a choice | 1 | 0.25 | 0.5 | 0.5 | 0.2 | open |
| 987 | 673 | List: the number of a new item has the same width as the one above, for 9 to 10 | 1 | 0.25 | 0.5 | 0.5 | 0.2 | open |
| 988 | 675 | List: letters as in a) b) go on with Return | 1 | 0.25 | 0.5 | 0.6 | 0.2 | no (a) is no list in Markdown) |
| 989 | 701 | Outline: the number of words below a heading in grey, as a choice | 1 | 0.25 | 0.5 | 0.8 | 0.2 | open |
| 990 | 746 | Tab with words selected in a table row goes to the next cell, once cells have a Tab at all | 1 | 0.5 | 0.5 | 1 | 0.2 | open |
| 991 | 747 | Tab on selected lines leaves the lines of a code fence alone when only a part of the block is selected | 1 | 0.25 | 0.5 | 0.6 | 0.2 | open |
| 992 | 793 | Quote: Backspace at the start of its last line also ends a line that only hangs on it | 1 | 0.25 | 0.5 | 0.5 | 0.2 | open |
| 993 | 872 | Selection: a second Cmd+A in a code block goes from the block to the text | 1 | 0.25 | 0.5 | 0.5 | 0.2 | open |
| 994 | 873 | Selection: Control+Shift+Cmd+Right grows from word to sentence to paragraph | 1 | 0.5 | 0.5 | 1.2 | 0.2 | open |
| 995 | 885 | To-do: all done items go to the end of the list by a command | 1 | 0.5 | 0.5 | 1 | 0.2 | open |
| 996 | 899 | Code: a fence typed in front of selected lines puts the closing one behind them | 1 | 0.25 | 0.5 | 0.5 | 0.2 | open |
| 997 | 901 | Code: the block of the caret can be sent to a file by a command | 1 | 0.25 | 0.5 | 0.6 | 0.2 | open |
| 998 | 910 | Find: a search in a table view of a number finds 1,000 for 1000 | 1 | 0.25 | 0.5 | 0.5 | 0.2 | open |
| 999 | 921 | Save: Export as HTML by the clipboard, for a mail | 1 | 0.5 | 0.5 | 1.5 | 0.2 | open |
| 1000 | 955 | Split a long line into sentences, one on each line, as a command | 1 | 0.5 | 0.5 | 1 | 0.2 | open |
| 1001 | 1003 | Links: Cmd+Option+K cuts the address at the caret and puts it at the end as [1] | 1 | 0.5 | 0.5 | 1 | 0.2 | open |
| 1002 | 1008 | Find: a number behind : in the field, such as todo:3, goes to the third match | 1 | 0.25 | 0.5 | 0.5 | 0.2 | open |
| 1003 | 45 | Outline rows can be moved by drag, the section moves too | 2 | 1 | 0.5 | 8 | 0.1 | open |
| 1004 | 50 | Focus mode dims other paragraphs | 2 | 0.5 | 0.5 | 4 | 0.1 | open |
| 1005 | 98 | Shortcuts and AppleScript: open, read and set text | 2 | 1 | 0.5 | 8 | 0.1 | open |
| 1006 | 196 | Outline marks headings that jump a level | 1 | 0.25 | 0.5 | 1 | 0.1 | open |
| 1007 | 209 | Template: new document starts with a text the user keeps | 1 | 0.5 | 0.5 | 2 | 0.1 | open |
| 1008 | 212 | Warn at save if two headings have the same name and a link points there | 1 | 0.25 | 0.5 | 2 | 0.1 | open |
| 1009 | 221 | Blanks that Markdown reads as tabs are the same width as in GitHub | 1 | 0.25 | 0.5 | 1 | 0.1 | open |
| 1010 | 252 | Services and Share get the text without Markdown marks | 1 | 0.5 | 0.5 | 3 | 0.1 | open |
| 1011 | 259 | Drag of selected text shows where it will land by a caret, never in a mark | 1 | 0.25 | 0.5 | 2 | 0.1 | open |
| 1012 | 265 | Table wider than the window scrolls or wraps with a hint | 2 | 0.5 | 0.5 | 4 | 0.1 | open |
| 1013 | 279 | Outline has a filter for to-dos that are open | 1 | 0.5 | 0.5 | 2 | 0.1 | open |
| 1014 | 283 | Find in code blocks only, or outside them only | 1 | 0.5 | 0.5 | 2 | 0.1 | open |
| 1015 | 294 | Files over 1 GB say how long the load takes | 1 | 0.25 | 0.5 | 1 | 0.1 | open |
| 1016 | 360 | Caret goes to a new line by itself when Return is pressed on a heading in the outline | 1 | 0.25 | 0.5 | 1 | 0.1 | open |
| 1017 | 368 | Drag of selected lines puts them on lines of their own | 1 | 0.5 | 0.5 | 2 | 0.1 | open |
| 1018 | 372 | Shift+Tab in a table goes one cell back | 1 | 0.5 | 0.5 | 2 | 0.1 | open |
| 1019 | 378 | Move Line carries the line over an empty line in one step | 1 | 0.25 | 0.5 | 1 | 0.1 | open |
| 1020 | 385 | Code block command takes the language from the last block in the document | 1 | 0.25 | 0.5 | 1 | 0.1 | open |
| 1021 | 399 | Copy the word count with a click | 1 | 0.25 | 0.5 | 1 | 0.1 | open |
| 1022 | 404 | Outline of a JSON file shows the top keys only when it is very long | 1 | 0.5 | 0.5 | 2 | 0.1 | open |
| 1023 | 418 | A file that grows reloads only its new part | 1 | 0.5 | 0.5 | 3 | 0.1 | open |
| 1024 | 427 | Command line: medit - reads the text from the pipe into the reader view | 1 | 0.5 | 0.5 | 2 | 0.1 | open |
| 1025 | 473 | Table view: a column with only one value for all rows can be hidden | 1 | 0.25 | 0.5 | 1.5 | 0.1 | open |
| 1026 | 488 | XML: attributes one on each line, as a choice of the tidy text | 1 | 0.25 | 0.5 | 1 | 0.1 | open |
| 1027 | 572 | Status line: a file in a git folder shows the name of the branch | 1 | 0.25 | 0.5 | 1.5 | 0.1 | open |
| 1028 | 588 | A list item with a very long text folds to one line with a key | 1 | 0.25 | 0.5 | 2 | 0.1 | open |
