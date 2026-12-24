// Differential fuzz of tools.s against the oracles. Usage: node test_tools.mjs CMD[,CMD] SECONDS [SEED]
// CMD: tokens toc eol find fuzzy fmt. Needs obj/test_tools (test_tools.sh builds it).
import { spawnSync } from 'node:child_process';
import { writeFileSync } from 'node:fs';
import { md, tokens, toc, eol, find, normalize, byteMap, kinds } from '../oracle/core.mjs';
import { fmt } from '../oracle/fmt.mjs';
const fmtKinds = 'bold italic strike code h1 h2 h3 h4 h5 h6 quote bullet number todo'.split(' ');
const here = new URL('.', import.meta.url).pathname.replaceAll('%20', ' ');
const [which = 'tokens,toc,eol,find,fuzzy,fmt', seconds = '20', seed0 = '1'] = process.argv.slice(2);
let seed = Number(seed0);
const rnd = n => { seed = (Math.imul(seed, 1103515245) + 12345) >>> 0; return Math.floor(((seed >>> 8) / 16777216) * n); };
const pick = a => a[rnd(a.length)];
const cmds = ['tokens', 'toc', 'eol', 'find', 'fuzzy', 'fmt'];
const id = new Map(kinds.map((k, i) => [k, i]));
function nodeArray(s) {
  const m = byteMap(s), out = [], stack = [];
  md.parse(s).iterate({
    enter: n => { stack.push(out.length); out.push([m[n.from], m[n.to], id.get(n.name), 0]); },
    leave: () => { out[stack.pop()][3] = out.length; },
  });
  return Buffer.from(Uint32Array.from(out.flat()).buffer);
}
const atoms = ['a', 'b', 'c', 'ab', 'abc', 'A', 'B', 'Hello', 'world', ' ', ' ', '  ', '    ', '\n', '\n', '\n', '\n\n', '\r\n', '\r', '#', '##', '# ', '## x', '### ', '#\t', ' # ', '*', '**', '_', '~~', '~', '`', '``',
  '- ', '* ', '+ ', '-', '1. ', '2. ', '3. ', '10. ', '- [ ] ', '- [x] ', '[ ]', '- [X]', '> ', '>> ', '>', '\n===', '\n---\n', 'é', 'ß', '日本', '😀', '🇵🇱', '\u00a0', '\u2003', '\u3000', '\ufeff', '\u2028', '\t', '.', '_', '/', 'x.y', '0', '9', '[', ']', '(', ')', 'Z', '@', '`{', '\\', '|', '\v', '\f'];
const small = ['a', 'b', 'A', 'B', ' ', '.', 'é', '\n', 'ab', '_b', '日'];
function text(cmd) {
  const mode = rnd(10), n = mode < 6 ? rnd(12) : mode < 9 ? rnd(80) : rnd(1200);
  let set = rnd(3) ? atoms : small, s = '';
  if ((cmd === 'eol') && rnd(2)) set = ['\r', '\n', '\r\n', 'a', 'bcdefg', 'é'.repeat(9), 'x'.repeat(40), 'y'.repeat(70)];
  if (cmd === 'fuzzy' && rnd(3) === 0) set = [...set, 'q'.repeat(rnd(90)), 'Path/To ', '日'.repeat(rnd(30))];
  if (cmd === 'fmt' && rnd(8) === 0) return pick(['', 'a', '😀']) + pick(['😀\n', 'é😀\n', '😀a\n', '\n', '😀😀\n']) + pick(['- ', '# ', '### ', '> ', '1. ', '10. ', '- [ ] ', '- [x] ', '  - ']) + pick(['', 'a', '😀', 'ab\n- b']);
  if (cmd === 'fmt' && rnd(3) === 0) { const few = pick([['*', 'a'], ['*', '*', 'a', 'é', ' '], ['~', '~~', 'a', '😀'], ['`', '`', 'a', '``'], ['**', 'é', '😀\n', '- ', '\n'], ['1', '2', '.', ' ', '\n', '10']]); for (let i = rnd(14); i >= 0; i--) s += pick(few); return s; }
  if (cmd === 'fmt' || cmd === 'toc') { for (let i = 0; i < n; i++) s += rnd(4) === 0 ? pick(['\n', '\n- ', '\n1. ', '\n2. ', '\n# ', '\n### ', '\n> ', '\n- [ ] ', '\n  - ', '\n\t* ', '\n   ##  ']) : pick(set); return s; }
  if (cmd === 'fuzzy' && rnd(3) === 0) { const few = rnd(2) ? ['a', 'b', 'ab', ' a', '.b', 'aaa'] : ['a', 'b', 'c', ' ', '.', 'é', '日', '😀', 'xx']; for (let i = 0; i < 40 + rnd(300); i++) s += rnd(60) ? pick(few) : '\n'; return s; }
  for (let i = 0; i < n; i++) s += pick(set);
  return s;
}
function piece(s) {                       // a needle that can hit: a slice of the text, often with changed case
  const c = [...normalize(s)]; if (!c.length || rnd(5) === 0) return pick([...atoms, 'a', 'ab', '']);
  const i = rnd(c.length); let p = c.slice(i, i + 1 + rnd(rnd(4) ? 6 : 60));
  return p.map(x => rnd(3) ? x : rnd(2) ? x.replace(/[a-z]/, y => y.toUpperCase()) : x.replace(/[A-Z]/, y => y.toLowerCase())).join('');
}
function make(cmd) {
  const raw = text(cmd), s = normalize(raw), h = [cmds.indexOf(cmd), 0, 0, 0], none = Buffer.alloc(0);
  let arg = none, body = Buffer.from(s), nodes = none, want, info = '';
  if (cmd === 'tokens') { nodes = nodeArray(s); want = tokens(s); }
  if (cmd === 'toc') { nodes = nodeArray(s); want = toc(s); }
  if (cmd === 'eol') { h[1] = rnd(4); body = Buffer.from(raw); want = eol(['detect', 'lf', 'crlf', 'cr'][h[1]], raw); }
  if (cmd === 'find') { info = piece(s); arg = Buffer.from(info); want = find(info, s); }
  if (cmd === 'fuzzy') {
    const line = pick(s.split('\n')), c = [...line];
    info = c.length && rnd(8) ? c.filter(() => rnd(rnd(3) ? 3 : 12) === 0).join('') || piece(line) : piece(s);
    if (rnd(4) === 0) info = piece(line);
    arg = Buffer.from(info);
  }
  if (cmd === 'fmt') {
    h[1] = rnd(14); const c = [...s]; let i = rnd(c.length + 1), j = rnd(3) ? Math.min(c.length, i + rnd(8)) : i; if (rnd(6) === 0) j = rnd(c.length + 1); if (j < i) [i, j] = [j, i];
    h[2] = Buffer.byteLength(c.slice(0, i).join('')); h[3] = Buffer.byteLength(c.slice(0, j).join(''));
    if (h[1] < 4) nodes = nodeArray(s);
    info = `${fmtKinds[h[1]]} ${h[2]} ${h[3]}`; want = fmt(fmtKinds[h[1]], h[2], h[3], s).out;
  }
  return { cmd, s: raw, info, want, rec: Buffer.concat([Buffer.from(Uint32Array.from([...h, arg.length, body.length, nodes.length / 16]).buffer), arg, body, nodes]), arg, body };
}
let total = 0; const seen = {}, stop = Date.now() + 1000 * seconds, list = which.split(',');
const u32 = n => Buffer.from(Uint32Array.of(n).buffer);
while (Date.now() < stop) {
  const cases = Array.from({ length: 1500 }, () => make(pick(list)));
  const fz = cases.filter(c => c.cmd === 'fuzzy');
  if (fz.length) {
    const r = spawnSync(here + '../oracle/fuzzy', ['--batch'], { input: Buffer.concat(fz.flatMap(c => [u32(c.arg.length), c.arg, u32(c.body.length), c.body])), maxBuffer: 1 << 30, timeout: 60000 }).stdout;
    let at = 0; for (const c of fz) { const n = r.readUInt32LE(at); c.want = r.toString('utf8', at + 4, at + 4 + n); at += 4 + n; }
  }
  const run = spawnSync(here + 'obj/test_tools', [], { input: Buffer.concat(cases.map(c => c.rec)), maxBuffer: 1 << 30, timeout: 60000 });
  let at = 0;
  for (const c of cases) {
    let got = '(no output: ' + (run.signal ?? run.status) + ')';
    if (at + 8 <= run.stdout.length) { const n = run.stdout.readUInt32LE(at + 4); got = run.stdout.toString('utf8', at + 8, at + 8 + n); if (run.stdout.readUInt32LE(at)) got = 'status 2'; at += 8 + n; }
    if (got !== c.want) {
      writeFileSync(here + 'obj/fail.bin', c.rec);
      console.log(`FAIL ${c.cmd} [${c.info}] after ${total}\ntext ${JSON.stringify(c.s)}\nwant ${JSON.stringify(c.want)}\ngot  ${JSON.stringify(got)}`); process.exit(1);
    }
    total++; const s = seen[c.cmd] ??= [0, 0]; s[0]++; if (c.want) s[1]++;
  }
}
console.log('ok', total, 'cases; with output:', JSON.stringify(seen)); process.exit(0);
