// Oracle for fmt: MarkEdit's real toggle functions (fmt-bundle.mjs, built from fmt-src/).
//   node fmt.mjs KIND FROM TO FILE     output as SPEC
//   node fmt.mjs --batch               stdin: JSON lines {"kind","from","to","text"} (or "file" in place of "text")
//                                      stdout: JSON lines {"out"} or {"error"}; "threw" is set when MarkEdit's toggle threw
// Facts that surprise:
// - Selection arithmetic is in UTF-16 units, as in MarkEdit; only the final positions become bytes. A position inside a
//   surrogate pair prints as scalar start + 2 bytes.
// - A toggle can throw (selection past the new end, or several lines that are all empty for bullet/number/todo).
//   The document and selection then stay as they were, and that is the expected output.
import { readFileSync, writeSync } from 'node:fs';
import { createInterface } from 'node:readline';
import { byteMap, normalize } from './core.mjs';
import { kinds, toggle } from './fmt-bundle.mjs';

export { kinds };
export function fmt(kind, from, to, raw) {
  const text = normalize(raw), bytes = Buffer.from(text);
  if (!kinds.includes(kind)) throw new Error(`bad KIND ${kind}`);
  const index = value => {
    if (!/^\d+$/.test(String(value))) throw new Error(`bad offset ${value}`);
    const at = Number(value);
    if (at > bytes.length || (bytes[at] & 0xc0) === 0x80) throw new Error(`offset ${value} not on a scalar boundary`);
    return bytes.toString('utf8', 0, at).length;
  };
  const a = index(from), b = index(to);
  if (a > b) throw new Error('FROM > TO');
  const result = toggle(kind, text, a, b), map = byteMap(result.text);
  return { out: `${map[result.anchor]}\t${map[result.head]}\n${result.text}`, threw: result.threw };
}
export const readText = file => new TextDecoder('utf-8', { fatal: true, ignoreBOM: true }).decode(readFileSync(file));
export function writeAll(data) {
  const bytes = Buffer.from(data);
  for (let at = 0; at < bytes.length;) {
    try { at += writeSync(1, bytes, at); } catch (error) { if (error.code !== 'EAGAIN') throw error; }
  }
}

if (process.argv[1]?.endsWith('/fmt.mjs') || process.argv[1] === 'fmt.mjs') {
  const args = process.argv.slice(2);
  if (args[0] === '--batch') {
    for await (const line of createInterface({ input: process.stdin, crlfDelay: Infinity })) {
      if (!line) continue;
      let reply;
      try { const c = JSON.parse(line); reply = fmt(c.kind, c.from, c.to, c.text ?? readText(c.file)); } catch (error) { reply = { error: error.message }; }
      writeAll(JSON.stringify(reply) + '\n');
    }
  } else {
    try {
      if (args.length !== 4) throw new Error('usage: fmt.mjs KIND FROM TO FILE | fmt.mjs --batch');
      writeAll(fmt(args[0], args[1], args[2], readText(args[3])).out);
    } catch (error) { process.stderr.write(error.message + '\n'); process.exit(2); }
  }
  process.exit(0);
}
