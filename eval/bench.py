#!/usr/bin/env python3
"""Interleaved A/B speed: bench.py BIN_A BIN_B [--name-a blood --name-b asm] [--rounds 15] [--sizes 100000,1000000,10000000] [--out eval/results]
Each round runs A then B, or B then A, on the same file, so load hits both. Ratio = A time / B time of the same round (under 1: A is faster),
median over rounds, bootstrap 95% interval. Checks: the output is right on the bench files, and the time the binary reports agrees with an outside clock."""
import argparse, json, math, os, platform, random, statistics, subprocess, sys, tempfile, time
from lib import ROOT, SCRATCH, Oracle, OracleError, realistic_doc, run_bin

p = argparse.ArgumentParser()
p.add_argument("a"); p.add_argument("b"); p.add_argument("--name-a", default="blood"); p.add_argument("--name-b", default="asm")
p.add_argument("--rounds", type=int, default=15); p.add_argument("--sizes", default="100000,1000000,10000000"); p.add_argument("--out", default=os.path.join(ROOT, "eval", "results"))
o = p.parse_args()
names, bins, rng = (o.name_a, o.name_b), (os.path.abspath(o.a), os.path.abspath(o.b)), random.Random(1)
sizes, load_before = [int(s) for s in o.sizes.split(",")], os.getloadavg()
COMMANDS = {"tokens": ["tokens"], "toc": ["toc"], "eol detect": ["eol", "detect"], "eol lf": ["eol", "lf"], "eol crlf": ["eol", "crlf"], "find": ["find", "Markdown"], "fuzzy": ["fuzzy", "edwin"], "fmt bold": ["fmt", "bold", "0", "4"], "fmt h2": ["fmt", "h2", "0", "4"], "fmt bullet": ["fmt", "bullet", "0", "4"]}


def interval(values, stat=statistics.median, times=2000):
    boot = sorted(stat(rng.choices(values, k=len(values))) for _ in range(times))
    return boot[int(times * 0.025)], boot[int(times * 0.975) - 1]


def bench(i, args, n, path):
    r = run_bin(bins[i], ["bench", args[0], n, *args[1:]], path, 300)
    if r.code != 0 or not r.out.strip().isdigit(): raise RuntimeError(f"{names[i]} bench {args}: {r.state} {r.out[:60]!r} {r.err[:100]!r}")
    return int(r.out), r.seconds, r.cpu


def pair(f, k): return [f(i) for i in (0, 1)] if k % 2 == 0 else [f(i) for i in (1, 0)][::-1]


rows, wrong, warnings, js, rss, oracle = [], [], [], [], [], Oracle(200)
with tempfile.TemporaryDirectory(dir=SCRATCH) as tmp:
    for size in sizes:
        path, data = f"{tmp}/{size}.md", realistic_doc(size, size)
        open(path, "wb").write(data)
        four = next(k for k in range(4, 8) if data[k] & 0xC0 != 0x80)  # a scalar boundary for the fmt selection
        for label, args in COMMANDS.items():
            if args[0] == "fmt": args = [*args[:3], str(four)]
            try: want = oracle(args, data)
            except OracleError as e: want = None; warnings.append(f"no oracle answer for {label} at {size}: {e}")
            for i in (0, 1):
                r = run_bin(bins[i], args, path, 300)
                if want is not None and (r.code != 0 or r.out != want): wrong.append(f"{names[i]} {label} {size}")
            row, usable = {"command": label, "size": size}, True
            try:
                counts = []  # runs per process: about 0.2 s of work
                for i in (0, 1):
                    ns = bench(i, args, 3, path)[0]
                    counts.append(max(3, min(5001, int(2e8 / max(ns, 1)))) | 1)
                samples = [pair(lambda i: bench(i, args, counts[i], path), k) for k in range(o.rounds)]
            except RuntimeError as e:
                wrong.append(str(e)); continue
            ns = [[s[i][0] for s in samples] for i in (0, 1)]
            for i in (0, 1):  # outside clock: extra time of a longer process, per run
                many = counts[i] * 3
                long, short = ([bench(i, args, n, path) for _ in range(3)] for n in (many, counts[i]))
                # wall time and CPU time; the smaller one, since load inflates wall time and threads inflate CPU time
                slope = min(min(x[k] for x in long) - min(x[k] for x in short) for k in (1, 2)) / (many - counts[i]) * 1e9
                row[f"outside_{'ab'[i]}"] = slope
                if slope > 1000 and min(ns[i]) < 0.5 * slope: warnings.append(f"{names[i]} {label} {size}: reports {min(ns[i])} ns, the outside clock says {slope:.0f} ns")
            ratios = [a / max(b, 1) for a, b in zip(*ns)]
            row.update(a_median=statistics.median(ns[0]), a_min=min(ns[0]), a_ci=interval(ns[0]), b_median=statistics.median(ns[1]), b_min=min(ns[1]), b_ci=interval(ns[1]), ratio=max(statistics.median(ratios), 1e-9), ratio_ci=interval(ratios), runs=counts)
            rows.append(row)
            print(f"{size:>9} {label:11} {row['a_median']:>12.0f} {row['b_median']:>12.0f} ns  ratio {row['ratio']:.3f} [{row['ratio_ci'][0]:.3f}, {row['ratio_ci'][1]:.3f}]", flush=True)
        for cmd in ("parse", "tokens", "toc"):
            t = [int(subprocess.run(["node", os.path.join(ROOT, "eval", "js_bench.mjs"), cmd, "3" if size > 5e6 else "15", path], capture_output=True, check=True).stdout) for _ in range(3)]
            js.append({"command": cmd, "size": size, "median": statistics.median(t), "min": min(t)})
        peak = [pair(lambda i: run_bin(bins[i], ["tokens"], path, 300).rss, k) for k in range(5)]
        rss.append({"size": size, "a": statistics.median(x[0] for x in peak), "b": statistics.median(x[1] for x in peak)})
    open(f"{tmp}/empty.md", "wb").close()
    starts = [pair(lambda i: run_bin(bins[i], ["eol", "detect"], f"{tmp}/empty.md", 60).seconds * 1000, k) for k in range(max(40, o.rounds))]
oracle.close()
start = {k: {"median": statistics.median(x[i] for x in starts), "min": min(x[i] for x in starts), "ci": interval([x[i] for x in starts])} for i, k in enumerate("ab")}
gm = lambda v: math.exp(sum(map(math.log, v)) / len(v)) if v else None
per_command = {c: gm([r["ratio"] for r in rows if r["command"] == c]) for c in COMMANDS if any(r["command"] == c for r in rows)}
overall = gm(list(per_command.values()))
load_after, sizes_bin = os.getloadavg(), [os.path.getsize(b) for b in bins]
result = {"names": names, "machine": platform.platform(), "rounds": o.rounds, "load_before": load_before, "load_after": load_after, "geomean_ratio_a_over_b": overall, "per_command": per_command, "rows": rows, "js": js, "rss_bytes": rss, "start_ms": start, "binary_bytes": sizes_bin, "wrong_output": wrong, "warnings": warnings}
json.dump(result, open(o.out + ".json", "w"), indent=1)

A, B = names
t = lambda ns: f"{ns / 1e6:.2f} ms" if ns >= 1e6 else f"{ns / 1e3:.1f} us" if ns >= 1e3 else f"{ns:.0f} ns"
z = lambda s: f"{s // 1000} KB" if s < 1e6 else f"{s / 1e6:g} MB"
j = {(x["command"], x["size"]): x["median"] for x in js}
md = [f"# Speed: {A} against {B}", "", f"Load average {load_before[0]:.0f} before, {load_after[0]:.0f} after ({os.cpu_count()} cores). {o.rounds} interleaved rounds. Ratio = {A} time / {B} time; under 1 means {A} is faster. Median [bootstrap 95%].", "",
      f"**Geometric mean over commands: {overall:.3f}**" if overall else "**No usable timing**", "", f"| Command | Size | {A} median (min) | {B} median (min) | Ratio | JS original |", "|---|---|---|---|---|---|"]
for r in rows:
    base = j.get((r["command"], r["size"]))
    md.append(f"| {r['command']} | {z(r['size'])} | {t(r['a_median'])} ({t(r['a_min'])}) | {t(r['b_median'])} ({t(r['b_min'])}) | {r['ratio']:.3f} [{r['ratio_ci'][0]:.3f}, {r['ratio_ci'][1]:.3f}] | {t(base) if base else ''} |")
md += ["", "JS parse only, no output text: " + ", ".join(f"{z(x['size'])} {t(x['median'])}" for x in js if x["command"] == "parse"), "", f"| | {A} | {B} |", "|---|---|---|",
       f"| Process start, empty file | {start['a']['median']:.2f} ms (min {start['a']['min']:.2f}) | {start['b']['median']:.2f} ms (min {start['b']['min']:.2f}) |"]
md += [f"| Peak memory, tokens {z(x['size'])} | {x['a'] / 1e6:.1f} MB | {x['b'] / 1e6:.1f} MB |" for x in rss] + [f"| Binary size | {sizes_bin[0]:,} bytes | {sizes_bin[1]:,} bytes |", ""]
if wrong: md += ["## Wrong output or failed run on bench files (these times do not count as valid)", "", *(f"- {w}" for w in wrong), ""]
if warnings: md += ["## Warnings", "", *(f"- {w}" for w in warnings), ""]
open(o.out + ".md", "w").write("\n".join(md))
print(f"geomean {overall}, wrong {len(wrong)}, warnings {len(warnings)}; load {load_before[0]:.0f} -> {load_after[0]:.0f}; {o.out}.json .md")
sys.exit(1 if wrong else 0)
