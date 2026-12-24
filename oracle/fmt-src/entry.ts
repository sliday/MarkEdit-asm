// Real toggles from CoreEditor/src/modules/commands, over a real CodeMirror EditorState.
import './stubs.js';
import { EditorSelection, EditorState } from '@codemirror/state';
import { defineLanguageFacet, Language } from '@codemirror/language';
import { Parser, Tree } from '@lezer/common';
import { parser, GFM, Subscript, Superscript, Emoji } from '@lezer/markdown';
import * as commands from '../../../CoreEditor/src/modules/commands';

const md = parser.configure([GFM, Subscript, Superscript, Emoji]);

// Parse the whole document in one step, so syntaxTree() never depends on CodeMirror's time slices.
// The toggles read the tree of the state before their edits only, so later documents get an empty tree.
let original = '';
class WholeParser extends Parser {
  createParse(input: any) {
    return { parsedPos: 0, stoppedAt: null, stopAt() { /* noop */ }, advance() {
      const text = input.read(0, input.length);
      return text === original ? md.parse(text) : new Tree(md.nodeSet.types[1], [], [], text.length);
    } } as any;
  }
}
const data = defineLanguageFacet();
const language = new Language(data, Object.assign(new WholeParser(), { nodeSet: md.nodeSet }) as any, [], 'markdown');

const toggles: Record<string, () => void> = {
  bold: commands.toggleBold, italic: commands.toggleItalic, strike: commands.toggleStrikethrough, code: commands.toggleInlineCode,
  quote: commands.toggleBlockquote, bullet: commands.toggleBullet, number: commands.toggleNumbering, todo: commands.toggleTodo,
};
for (let level = 1; level <= 6; ++level) toggles[`h${level}`] = () => commands.toggleHeading(level);
export const kinds = Object.keys(toggles);

/** UTF-16 offsets in and out. `threw` holds the error message when MarkEdit's toggle throws; the state is then what the user keeps. */
export function toggle(kind: string, doc: string, from: number, to: number) {
  original = doc;
  const editor = {
    state: EditorState.create({ doc, selection: EditorSelection.range(from, to), extensions: [language] }),
    dispatch(...specs: any[]) { this.state = this.state.update(...specs).state; },
  };
  (globalThis as any).editor = editor;
  let threw: string | undefined;
  try { toggles[kind](); } catch (error: any) { threw = String(error?.message ?? error); }
  const { anchor, head } = editor.state.selection.main;
  return { anchor, head, text: editor.state.sliceDoc(), threw };
}
