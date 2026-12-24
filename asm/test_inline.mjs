// Case writer for test_inline.c: node test_inline.mjs OUT COUNT SEED [mode]   (mode: all | doc)
// Oracle: the configured parser of ../oracle/core.mjs, its own parseInline on the raw text; with block marks: whole
// documents (single paragraph, sometimes in a blockquote) through md.parse, content rebuilt as lezer's scrub does.
import { md, byteMap } from '../oracle/core.mjs';
import { readFileSync, writeFileSync } from 'node:fs';
const [, , outFile, countArg, seedArg] = process.argv; let seed = +seedArg >>> 0 || 1;
const rnd = n => { seed = (seed + 0x6d2b79f5) >>> 0; let t = Math.imul(seed ^ seed >>> 15, 1 | seed); t = t + Math.imul(t ^ t >>> 7, 61 | t) ^ t; return ((t ^ t >>> 14) >>> 0) % n; };
const pick = a => a[rnd(a.length)];
const special = [...'\\&`<*_~[]!^:@ \n().;#/>"\'=-+?,'];
const words = ['a', 'b', 'foo', 'w', 'x1', '0', 'é', '中', '😀', '—', '«', '\u00a0', '\u2003', '€', '\u3000', '\ufeff', '\0', '\t', '  ', '  \n', '   \n ', 'ß', '。', '\u2028', '\u1680', '\u202f', '\u205f', '\v', '\f', '\u{1F1E6}', '\u{1D7D8}'];
const bits = ['www.', 'http://', 'https://', 'mailto:', 'xmpp:', 'www.a.b', 'http://a.b/c', 'https://x-y.co:80/(a)', 'a@b.c', 'a.b+c@d-e.f.g', '/res@x.1', '&amp;', '&#12;', '&#x1F;', '&#x1f;', '&lt', ';', '<a', '</a>', '<br/>', '<a b="c">', "<a b='c' d=e f>", '<b c = d/>', '<!--', '-->', '->', '<!-->', '<?', '?>', '<!X', '<![CDATA[', ']]>', '<http:', '<a@b.c>', '<x:y>', '<ab:', '](', '[a]((b)', '[a](b(', '(b) c', '![', '````', '`` `', '[]', '[](', '][', '[a]', '[a](b)', '[a](<b c>)', '[a](b "t")', "[a](b 't')", '[a](b (t))', '[a][b]', '**', '***', '~~', '~~~', '__', '___', '``', '```', '`a`', '^a^', '~b~', '\\\\', '\\*', '\\\n', '\\[', '\\)', ':a:', ':smile:', ':+1:', '_a_', '*a*', '**a**', 'a_b@c.d', 'a.www.b@c.d', 'wwww.', 'www.a_b.c', 'www.a.b_c', 'www.a.b.', 'www.a.b)', 'www.a.b/(x)', 'www.a.b/&amp;', '<a href="', '" ', 'b=', '\\', '\\a', '^', '~', '((', '))'];
const letters = [...'abwhtp.@_-+:/'];
function text() {
  const mode = rnd(10), n = 1 + rnd(rnd(8) ? 24 : rnd(30) ? 160 : 4000); let s = '';
  const own = Array.from({ length: 2 + rnd(4) }, () => pick([special, bits, words][rnd(3)]));
  for (let i = 0; i < n; i++) s += mode < 3 ? pick(own) : mode == 3 ? pick(letters) : mode == 4 ? pick(['*', '_', '**', 'a', ' ', '*', '_', '~~', '.']) : mode == 5 ? pick(['[', ']', '(', ')', '![', '<', '>', ' ', 'a', '"', '\\']) : [special, special, words, bits][rnd(4)][0] === undefined ? '' : pick([special, special, words, bits, bits][rnd(5)]);
  if (!rnd(6)) s = 'x'.repeat(rnd(70)) + s; if (!rnd(6)) s = s.repeat(1 + rnd(6)); if (!rnd(40)) s = s.replace(/ /g, () => 'q'.repeat(rnd(130)) + ' ');
  if (!rnd(60)) s = '[a][' + pick(['b', 'é', '😀', '中', '\\]', '\\😀']).repeat(495 + rnd(510)) + ']' + s;
  // the numeric limits: address start 100 before @, entity 30, host label 63
  if (!rnd(12)) { const a = '-'.repeat(rnd(2)) + 'a.'.repeat(rnd(3)) + pick(['a', 'b', '1']).repeat(94 + rnd(10)); s = pick([' ', '.', '-', '']) + a + '@b.c ' + s; }
  if (!rnd(12)) s = pick(['&', '&#', '&#x', '&#X']) + pick(['a', '1', 'F']).repeat(23 + rnd(9)) + ';' + s;
  if (!rnd(12)) s = '<a@' + pick(['', 'b.', 'b-c.']) + pick(['a', '1']).repeat(60 + rnd(6)) + pick(['', '-', '.d', '_']) + '>' + s;
  return s;
}
const chunks = [];
function put(s, base, marks, nodes) {
  const buf = Buffer.from(s), h = Buffer.alloc(16 + 16 * (marks.length + nodes.length)); let o = 0;
  for (const v of [buf.length, base, marks.length, nodes.length]) o = h.writeUInt32LE(v, o);
  for (const r of [...marks, ...nodes]) for (const v of r) o = h.writeUInt32LE(v, o);
  chunks.push(h, buf);
}
export function inlineCase(s, base) {
  const m = byteMap(s), nodes = [];
  const walk = e => { const r = [m[e.from] + base, m[e.to] + base, e.type - 1, 0]; nodes.push(r); e.children.forEach(walk); r[3] = nodes.length; };
  md.parseInline(s, 0).forEach(walk); put(s, base, [], nodes);
}
let docs = 0;
function docCase() {
  const deep = rnd(4), lines = text().split('\n').map(l => l.replace(/\0/g, 'z')), pre = pick(['> ', '>', ' > ', '>> ', '> > ']);
  const doc = lines.map((l, i) => (deep ? pre : '') + (rnd(3) || !i ? '' : pick([' ', '  '])) + l).join('\n');
  const tree = md.parse(doc), m = byteMap(doc); let para = null;
  tree.iterate({ enter: n => { if (n.name == 'Paragraph' && !para) para = n.node; } });
  if (!para) return; const up = para.parent.name; if (up != 'Document' && up != 'Blockquote') return;
  // block marks inside: QuoteMark nodes; the scrubbed content has spaces up to the text of each line
  const marks = [], nodes = [], base = m[para.from]; let c = [...doc.slice(para.from, para.to).split('')];
  let depth = 0; for (let p = para.parent; p; p = p.parent) if (p.name == 'Blockquote') depth++;
  const walk = n => { const r = [m[n.from], m[n.to], n.type.id - 1, 0]; if (n.name == 'QuoteMark') { marks.push([m[n.from], m[n.to], n.type.id - 1, 0]); for (let i = n.from; i < n.to; i++) c[i - para.from] = ' '; } nodes.push(r); for (let k = n.firstChild; k; k = k.nextSibling) walk(k); r[3] = nodes.length; };
  for (let k = para.firstChild; k; k = k.nextSibling) walk(k);
  put(c.join(''), base, marks, nodes); docs++;
}
if (outFile == 'one') { inlineCase(JSON.parse(countArg), 0); writeFileSync(seedArg, Buffer.concat(chunks)); }
else if (outFile == 'files') { // node test_inline.mjs files LIST OUT: each file whole, then each of its blocks, as one leaf
  for (const f of readFileSync(countArg, 'utf8').split('\n').filter(Boolean)) {
    const t = readFileSync(f, 'utf8').replace(/\r\n?/g, '\n'); if (t.includes('\ufffd')) continue;
    if (t.length < 60000) inlineCase(t, 0); for (const b of t.split(/\n\n+/)) if (b) inlineCase(b, 7);
  }
  writeFileSync(seedArg, Buffer.concat(chunks));
} else if (outFile) {
  for (let i = 0; i < +countArg; i++) rnd(4) ? inlineCase(text(), rnd(2) ? 0 : rnd(100000)) : docCase();
  writeFileSync(outFile, Buffer.concat(chunks)); console.log(`${countArg} tries, ${docs} documents`);
}
