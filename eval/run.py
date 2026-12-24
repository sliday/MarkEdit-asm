#!/usr/bin/env python3
"""Gate: run.py BIN --name X [--only SUBSTRING] [--show N] [--jobs 4]. Exit 0 only when every case is byte exact."""
import argparse, collections, json, os, sys, tempfile
from concurrent.futures import ThreadPoolExecutor
from lib import ROOT, SCRATCH, first_difference, run_bin, shown

p = argparse.ArgumentParser()
p.add_argument("bin"); p.add_argument("--name", default="bin"); p.add_argument("--only", default="", help="substring of 'NAME ARGS'")
p.add_argument("--show", type=int, default=20); p.add_argument("--jobs", type=int, default=4); p.add_argument("--timeout", type=float, default=10)
o = p.parse_args()
binary, fixtures = os.path.abspath(o.bin), os.path.join(ROOT, "fixtures")

cases = [json.loads(l) for l in open(fixtures + "/expected.jsonl", encoding="utf-8").read().split("\n") if l]
cases = [c for c in cases if o.only in c["name"] + " " + shown(c["args"])]
if not cases:
    sys.exit("no case selected")
with tempfile.TemporaryDirectory(dir=SCRATCH) as tmp:
    paths = {e["name"]: f"{tmp}/{e['name']}.md" for e in json.load(open(fixtures + "/spec-examples.json", encoding="utf-8"))["examples"]}
    for e in json.load(open(fixtures + "/spec-examples.json", encoding="utf-8"))["examples"]:
        open(paths[e["name"]], "wb").write(e["text"].encode())
    path = lambda c: paths.get(c["name"]) or f"{fixtures}/md/{c['name']}.md"

    def check(c):
        r, want = run_bin(binary, c["args"], path(c), o.timeout), c["out"].encode()
        if r.code != 0:
            return r.state + " " + r.err[:100].decode(errors="replace").strip()
        return None if r.out == want else first_difference(want, r.out)
    with ThreadPoolExecutor(o.jobs) as pool:
        problems = list(pool.map(check, cases))

total, passed = collections.Counter(), collections.Counter()
for c, bad in zip(cases, problems):
    total[c["args"][0]] += 1
    passed[c["args"][0]] += bad is None
failures = [(c, b) for c, b in zip(cases, problems) if b]
for c, b in failures[:o.show]:
    print(f"FAIL {c['name']}: {shown(c['args'])}\n     {b}")
if len(failures) > o.show:
    print(f"... {len(failures) - o.show} more")
for cmd in total:
    print(f"{cmd:8}{passed[cmd]:6}/{total[cmd]}")
print(f"{o.name}: {sum(passed.values())}/{len(cases)} exact, gate {'PASS' if not failures and not o.only else 'part only' if not failures else 'FAIL'}")
json.dump({"name": o.name, "passed": sum(passed.values()), "total": len(cases), "by_command": {k: [passed[k], total[k]] for k in total}, "only": o.only,
           "failures": [{"name": c["name"], "args": c["args"], "problem": b} for c, b in failures]},
          open(os.path.join(ROOT, "eval", f"gate-{o.name}.json"), "w"), indent=1, ensure_ascii=False)
sys.exit(1 if failures else 0)
