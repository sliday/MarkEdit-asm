// Differential test of the asm parser. node test_block.mjs BIN [--full] [--seed N --count N --maxlen N] [FILES...]
// Without --full the oracle's inline nodes are left out (BIN built with the stub).
import { md, kinds, byteMap, normalize } from '../oracle/core.mjs';
import { readFileSync, writeFileSync } from 'node:fs';
import { spawnSync } from 'node:child_process';
import { tmpdir } from 'node:os';
const a = process.argv.slice(2), bin = a.shift(); const opt = {}; const files = [];
while (a.length) { const x = a.shift(); if (x === '--full') opt.full = 1; else if (x.startsWith('--')) opt[x.slice(2)] = a.shift(); else files.push(x); }
const INL = new Set(['Escape','Entity','HardBreak','Emphasis','StrongEmphasis','Link','Image','InlineCode','HTMLTag','Comment','ProcessingInstruction','Autolink','EmphasisMark','Strikethrough','StrikethroughMark','Subscript','SubscriptMark','Superscript','SuperscriptMark','Emoji']);
const BLK = { LinkMark: 'LinkReference', LinkLabel: 'LinkReference', URL: 'LinkReference', LinkTitle: 'LinkReference', CodeMark: 'FencedCode' };
function oracle(s) {
  const m = byteMap(s), out = [], st = [];
  md.parse(s).iterate({ enter: n => {
    const nm = n.name, up = st.at(-1); st.push(nm);
    if (!opt.full && (INL.has(nm) || (BLK[nm] && up !== BLK[nm]))) return;
    out.push([m[n.from], m[n.to], nm, 0]);
    n.node; out.at(-1).push(st.length);
  }, leave: () => { st.pop(); } });
  if (opt.full) { const op = []; out.forEach((o, i) => { while (op.length && out[op.at(-1)][4] >= o[4]) out[op.pop()][3] = i; op.push(i); }); while (op.length) out[op.pop()][3] = out.length; }
  return out.map(o => opt.full ? `${o[0]}\t${o[1]}\t${o[2]}\t${o[3]}` : `${o[0]}\t${o[1]}\t${o[2]}`);
}
let seed = +(opt.seed ?? 1); const rnd = n => { seed = (seed + 0x6d2b79f5) | 0; let t = Math.imul(seed ^ (seed >>> 15), 1 | seed); t = (t + Math.imul(t ^ (t >>> 7), 61 | t)) ^ t; return ((t ^ (t >>> 14)) >>> 0) % n; };
const frag = ['- ','-','* ','+ ','1. ','2) ','10. ','1.','> ','>','>  ','    ','  ',' ','\t','   ','\n','\n','\n','\n\n','\n\n','# ','## ','#','###### ','####### ',' #',' ##','```','``` js','~~~','````','---','***','___','- - -','===','==','--','|','| ','|-|-|','-|-','|:-:|--:|','a|b','| a | b |','\n|---|---|\n','\\|','\\','[a]: ','[a]','[','](','](b)',']:',']',' "t"','"',"'",'(',')','<div>','</div>','<script>','</script>','<pre','<!--','-->','<?','?>','<!A','<![CDATA[',']]>','<a b=c>','<a b="c" d>','<b>','</b >','<br/>','<','>','/','[ ] ','[x] ','[ ]\t','a','b','foo','bar baz','é','漢','😀','\u00a0','\u2003','\u3000','x','0','`','``','`c`','*','**','_','__','~~','~','^','*a*','**b**','_c_',':smile:',':','!','![','&amp;','&','www.a.com','http://b.c/d','a@b.co','https://','.',' .','  \n','\\\n','-\n','- \n','>\n','- a\n','1. a\n','> a\n','  a\n','    a\n','\ta\n','- [ ] a\n','<table>\n','<foo>\n','\f','\v'];
const topics = [
  ['[a','b','\\]','\\',']: ',']:',']:\n','[','u','<u v>','<u','>','\n','\n','\n> ','> ',' "t"',' "t','"',"'t'",'(t','(t)',')',' ','  ','x','漢','\n- ','(','\n\n','[a]: u','[b]: <u> "t"\n','\n   '],
  ['|','|','|','a','b',' ','\\','\n','\n','\n|-|-|\n','\n-|-\n',':-:','-','--','\n> ','> ','- ','\n  ','\n| a | b |\n|---|:-:|\n| c | d |','| x | y |','\\|','`|`','\u00a0','\n>|-|-|','é','\n\n','===','\n[a]: '],
  ['<div','<script','<PRE','</p','<x','>',' ','/','=','"',"'",'a','b:c','-','_','.','\n','\n','\n\n','\n> ','\n- ','</script>','-->','<!--','<!','<!X','<![CDATA[',']]>','<?','?>','\u2028','\u00a0','\u3000','\ufeff','`','<h1','<h7','<blockquote','<textarea','</StYle>','é'],
  ['- ','-   ','-\t','- ','1. ','12) ','> ','>\t','>','    ','  ','\t',' ','a','\n','\n','\n','\n\n','```\n','~~~','---','# x','é😀','*','+ ','-\n','\n\n\n','      '],
  ['*','**','***','_','__','~~','~','^','`','``','[','![',']','](u)','](<u v> "t")','][r]',':a:',':','a','b','é','😀','—','«',' ','  \n','\n','\\','\n> ','&lt;','&#x41;','<b>','<!-- c -->','<http://a.b>','<a@b.c>','http://a.b/c_d','www.x.y',"a@b.cd",'mailto:','xmpp:a@b.c/d','.',')','(','!','\u00a0','\u2003','<?x?>','<!X y>','<![CDATA[z]]>','_a_','*b*','\n- ','|'],
];
const cases = [];
for (const f of files) cases.push([f, normalize(readFileSync(f, 'utf8'))]);
const N = +(opt.count ?? (files.length || opt.special ? 0 : 5000)), ML = +(opt.maxlen ?? 25);
for (let i = 0; i < N; i++) {
  let s = ''; const T = rnd(3) ? topics[rnd(topics.length)] : null, k = 1 + rnd(ML), sub = rnd(3) ? null : Array.from({ length: 6 }, () => frag[rnd(frag.length)]);
  for (let j = 0; j < k; j++) s += T ? T[rnd(T.length)] : sub && rnd(5) ? sub[rnd(6)] : frag[rnd(frag.length)];
  cases.push([`rnd${i}`, s]);
}
if (opt.special) {   // limits and names that random text does not reach
  const add = (n, s) => cases.push([n, s]);
  for (const c of ['a', 'é', '漢', '😀', '\\a', ' ', 'a\n', '\\😀']) for (let n = 1000 / [...c].length - 3 | 0; n < 1004; n += n < 495 || n > 508 && n < 994 ? 1 + (n > 508 ? 485 : 0) : 1) for (const p of ['', 'x', '> ']) add(`label ${c} ${n}`, `${p === 'x' ? '' : p}[${p === 'x' ? 'x' : ''}${c.repeat(n)}]: u`);
  for (let n = 980; n < 1010; n++) for (const c of ['a', 'é', '😀']) { add('label', `[${c.repeat(n)}]: u`); add('label', `[${c.repeat(n >> 1)}]: u`); add('label', `[${'a\n'.repeat(n >> 1)}b]: u`); }
  const names = 'address article aside base basefont blockquote body caption center col colgroup dd details dialog dir div dl dt fieldset figcaption figure footer form frame frameset h1 h2 h3 h4 h5 h6 h0 h7 head header hr html iframe legend li link main menu menuitem nav noframes ol optgroup option p param section source summary table tbody td tfoot th thead title tr track ul script pre style textarea tablex divv scriptscriptscript abcdefghijklmnopqrstuvwxyz a b svg'.split(' ');
  for (const t of names) for (const u of [t, t.toUpperCase()]) for (const e of ['', '>', ' ', '/>', '/', '\u00a0', '\u200b', 'é', '>x', ' a="1"> ', ' a>b']) for (const o of ['<', '</']) { add('tag', o + u + e + '\nx\n\ny'); add('tag', 'p\n' + o + u + e + '\nx</' + u + '>\ny\n\ny'); }
  for (const w of [9, 10, 11, 12, 32, 0x85, 0xa0, 0x1680, 0x180e, 0x1fff, 0x2000, 0x2005, 0x200a, 0x200b, 0x2027, 0x2028, 0x2029, 0x202a, 0x202f, 0x205f, 0x2060, 0x3000, 0xfeff, 0xff0c, 0]) { const c = String.fromCharCode(w); add('ws', `<a${c}b${c}=${c}c${c}>${c}\nz`); add('ws', `<a b=x${c}y>\nz`); add('ws', `|a|b|\n${c}|${c}-${c}|${c}-|\n|c|d`); add('ws', `x\n|a|b|\n${c}|${c}-${c}|${c}-|\n|c|d`); add('ws', `- x\n  |a|b|\n${c}${c}|${c}-|-|\n|c|d`); add('ws', `${c}a\n${c}# b\n${c}- c`); }
  for (const d of [100, 1000]) { add('deep >', '>'.repeat(d) + 'a\n' + '> '.repeat(d) + 'b\nc\n\n> d'); add('deep -', '- '.repeat(d) + 'a\n\n' + ' '.repeat(2 * d) + 'b'); add('deep 1.', '1. '.repeat(d) + 'a'); add('deep mix', '> - '.repeat(d) + 'a\n' + '>   '.repeat(d >> 1) + 'b'); }
  add('empty', ''); for (const x of ['\n', '\n\n', ' ', '\t', '-', '>', '#', '```', '\0', 'a\0b', '\ufeff# a', '    ', '    a', '    a\n', '-     a\n\n>     b\n   > é😀c\n']) add('tiny', x);
  for (let k = 0; k < 9; k++) for (const c of ['é', '漢', '😀', 'a\t', '\t']) add('col', `>     a\n${' '.repeat(k % 4)}>${' '.repeat(k)}${c.repeat(6)}\n>      x`);
}
if (opt.mutate) {    // pieces of real files, cut and joined at random
  const src = files.map(f => normalize(readFileSync(f, 'utf8')).split(/(?<=\s)/)); cases.length = 0;
  for (let i = 0; i < +opt.mutate; i++) { let s = ''; for (let k = 1 + rnd(4); k--;) { const w = src[rnd(src.length)], a = rnd(w.length); s += w.slice(a, a + rnd(60)).join(''); if (!rnd(3)) s += frag[rnd(frag.length)]; if (!rnd(3)) s = s.slice(0, s.length - rnd(5)); } cases.push([`mut${i}`, s.toWellFormed()]); }
}
const enc = cases.map(([, s]) => Buffer.from(s)), parts = [];
for (const b of enc) { const h = Buffer.alloc(4); h.writeUInt32LE(b.length); parts.push(h, b); }
const inp = `${opt.tmp ?? tmpdir()}/in-${process.pid}.bin`; writeFileSync(inp, Buffer.concat(parts));
const r = spawnSync(bin, [inp], { maxBuffer: 2 ** 31, timeout: 100000 });
const o = r.stdout; let at = 0, bad = 0, done = 0, nodes = 0; const hist = {};
for (let i = 0; i < cases.length; i++) {
  if (at + 4 > o.length) { console.log(`CRASH near case ${i} signal=${r.signal} status=${r.status} stderr=${String(r.stderr).slice(-60)}`); console.log(JSON.stringify(cases[+String(r.stderr).split('\r').at(-1).match(/^\d+/)?.[0]]?.[1]?.slice(0, 600))); bad++; break; }
  const c = o.readUInt32LE(at); at += 4; const got = []; nodes += c;
  for (let j = 0; j < c; j++, at += 16) { const e = [o.readUInt32LE(at), o.readUInt32LE(at + 4), kinds[o.readUInt32LE(at + 8)]]; if (opt.full) e.push(o.readUInt32LE(at + 12)); hist[e[2]] = (hist[e[2]] ?? 0) + 1; got.push(e.join('\t')); }
  const want = oracle(cases[i][1]); done++;
  if (got.join('\n') !== want.join('\n')) {
    if (bad++ < +(opt.show ?? 3)) { let d = 0; while (got[d] === want[d]) d++;
      console.log(`MISMATCH ${cases[i][0]} ${JSON.stringify(cases[i][1].slice(0, 400))}\n first diff at node ${d}\n want ${JSON.stringify(want.slice(Math.max(0, d - 1), d + 4))}\n got  ${JSON.stringify(got.slice(Math.max(0, d - 1), d + 4))}`); }
  }
}
console.log(`${done} cases, ${nodes} nodes, ${bad} bad`); if (opt.hist) console.log(Object.entries(hist).map(e => e.join(' ')).join(', ')); process.exitCode = bad ? 1 : 0;
