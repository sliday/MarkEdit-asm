// All JS oracles in one long process.
// stdin: JSON lines {"args":["tokens"] | ["toc"] | ["eol",MODE] | ["find",NEEDLE] | ["fmt",KIND,FROM,TO], "b64": text}
// stdout: JSON lines {"b64": output} or {"error": message}
import { createInterface } from 'node:readline';
import { tokens, toc, eol, find } from './core.mjs';
import { fmt, writeAll } from './fmt.mjs';
const decoder = new TextDecoder('utf-8', { fatal: true, ignoreBOM: true });
for await (const line of createInterface({ input: process.stdin, crlfDelay: Infinity })) {
  if (!line) continue;
  let reply;
  try {
    const { args: [cmd, ...a], b64 } = JSON.parse(line), s = decoder.decode(Buffer.from(b64, 'base64'));
    const out = cmd === 'tokens' ? tokens(s) : cmd === 'toc' ? toc(s) : cmd === 'eol' ? eol(a[0], s) : cmd === 'find' ? find(a[0], s)
      : cmd === 'fmt' ? fmt(a[0], a[1], a[2], s).out : (() => { throw new Error('unknown ' + cmd); })();
    reply = { b64: Buffer.from(out).toString('base64') };
  } catch (error) { reply = { error: String(error.message) }; }
  writeAll(JSON.stringify(reply) + '\n');
}
process.exit(0);
