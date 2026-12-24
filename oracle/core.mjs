// Oracle for: tokens, toc, eol, frontmatter, find. Semantics come from MarkEdit's own sources.
import { parser, GFM, Subscript, Superscript, Emoji } from '@lezer/markdown';
import { readFileSync } from 'node:fs';
export const md = parser.configure([GFM, Subscript, Superscript, Emoji]);
export const kinds = md.nodeSet.types.map(t => t.name).filter(Boolean);
export const normalize = s => s.replace(/\r\n/g, '\n').replace(/\r/g, '\n');
// UTF-16 index -> UTF-8 byte offset
export function byteMap(s) {
  const m = new Uint32Array(s.length + 1); let b = 0;
  for (let i = 0; i < s.length; i++) {
    m[i] = b; const c = s.charCodeAt(i);
    if (c < 0x80) b += 1; else if (c < 0x800) b += 2;
    else if (c >= 0xd800 && c < 0xdc00) { b += 4; m[++i] = b - 2; } else b += 3;
  }
  m[s.length] = b; return m;
}
export function tokens(raw) {
  const s = normalize(raw), m = byteMap(s), out = [];
  md.parse(s).iterate({ enter: n => { out.push(`${m[n.from]}\t${m[n.to]}\t${n.name}\n`); } });
  return out.join('');
}
export function toc(raw) {
  const s = normalize(raw), m = byteMap(s), out = []; let line = 1, at = 0;
  md.parse(s).iterate({ enter: n => {
    const k = /^(ATX|Setext)Heading(\d)$/.exec(n.name); if (!k) return;
    const text = s.slice(n.from, n.to);
    const title = k[1] === 'Setext' ? text.split('\n')[0].trim() : text.replace(/ {0,3}#+ +/, '');
    for (; at < n.from; at++) if (s.charCodeAt(at) === 10) line++;
    out.push(`${k[2]}\t${m[n.from]}\t${m[n.to]}\t${line}\t${title}\n`);
  } });
  return out.join('');
}
export function detect(s) {
  const b = s.match(/(?:\r?\n|\r)/g) ?? [];
  const lf = b.filter(c => c === '\n').length, crlf = b.filter(c => c === '\r\n').length, cr = b.filter(c => c === '\r').length;
  const most = Math.max(lf, crlf, cr);
  return most === 0 ? 'none' : crlf === most ? 'crlf' : cr === most ? 'cr' : 'lf';
}
export function eol(mode, s) {
  if (mode === 'detect') return detect(s) + '\n';
  const n = normalize(s); return mode === 'lf' ? n : n.replace(/\n/g, mode === 'crlf' ? '\r\n' : '\r');
}
const lower = s => s.replace(/[A-Z]/g, c => c.toLowerCase());
export function find(needle, raw) {
  const s = Buffer.from(lower(normalize(raw))), q = Buffer.from(lower(needle)); if (!q.length) return '';
  let out = '', i = 0; while ((i = s.indexOf(q, i)) >= 0) { out += `${i}\t${i + q.length}\n`; i += q.length; } return out;
}
if (process.argv[1] === new URL(import.meta.url).pathname || process.argv[1]?.endsWith('core.mjs')) {
  const [cmd, ...a] = process.argv.slice(2);
  if (cmd === 'kinds') { kinds.forEach((k, i) => console.log(`${i}\t${k}`)); }
  else {
    const s = new TextDecoder('utf-8', { fatal: true, ignoreBOM: true }).decode(readFileSync(a.at(-1)));
    process.stdout.write(cmd === 'tokens' ? tokens(s) : cmd === 'toc' ? toc(s) : cmd === 'eol' ? eol(a[0], s) : cmd === 'find' ? find(a[0], s) : (() => { throw new Error('unknown ' + cmd) })());
  }
}
