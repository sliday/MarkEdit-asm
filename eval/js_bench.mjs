// The original JS parser with the same clock as `medit bench`: js_bench.mjs parse|tokens|toc N FILE -> median ns.
// parse = @lezer/markdown only; tokens and toc add the output text. Runs before the clock let the JIT settle.
import { readFileSync } from 'node:fs';
import { md, normalize, tokens, toc } from '../oracle/core.mjs';
const [cmd, count, file] = process.argv.slice(2), text = readFileSync(file, 'utf8');
const work = { parse: s => md.parse(normalize(s)).length, tokens: s => tokens(s).length, toc: s => toc(s).length }[cmd];
const until = performance.now() + 1000;
let sink = 0, times = [];
for (let i = 0; i < 3 || (i < 50 && performance.now() < until); i++) sink += work(text);
for (let i = 0; i < +count; i++) { const t = process.hrtime.bigint(); sink += work(text); times.push(Number(process.hrtime.bigint() - t)); }
times.sort((a, b) => a - b);
if (sink < 0) console.error(sink);
console.log(times[times.length >> 1]);
