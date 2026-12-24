#!/usr/bin/env python3
"""Write fixtures/expected.jsonl from the oracle: one line {"name","args","out"} per case.
name is a file in md/ (without .md) or an example in spec-examples.json. Rerun after a fixture or oracle change."""
import json, os, random, sys, zlib
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(os.path.dirname(HERE), "eval"))
from lib import KINDS, Oracle, needle, selections, subsequence

oracle, lines = Oracle(), []
def add(name, data, args):
    lines.append(json.dumps({"name": name, "args": [str(a) for a in args], "out": oracle(args, data).decode()}, ensure_ascii=False))

for file in sorted(os.listdir(HERE + "/md")):
    name = file[:-3]
    data = open(f"{HERE}/md/{file}", "rb").read()
    rng = random.Random(zlib.crc32(name.encode()))
    add(name, data, ["tokens"]); add(name, data, ["toc"])
    for mode in ("detect", "lf", "crlf", "cr"): add(name, data, ["eol", mode])
    finds = {needle(rng, data) for _ in range(4)} | ({"", "aa", "aB"} if name.startswith("find") else set())
    for n in sorted(finds): add(name, data, ["find", n])
    queries = {subsequence(rng, data) for _ in range(4)} | ({"", "qsc", "QSC", "漢字", "abc", "ec", "abab"} if name.startswith("fuzzy") else set())
    for q in sorted(queries): add(name, data, ["fuzzy", q])
    for kind in KINDS:
        for a, b in dict.fromkeys(selections(rng, data, 12 if name.startswith("fmt") else 3)): add(name, data, ["fmt", kind, a, b])
        if name.startswith("fmt"): add(name, data, ["fmt", kind, 0, len(data)])
for e in json.load(open(HERE + "/spec-examples.json"))["examples"]:
    data = e["text"].encode()
    rng = random.Random(zlib.crc32(e["name"].encode()))
    add(e["name"], data, ["tokens"]); add(e["name"], data, ["toc"])
    for kind in rng.sample(KINDS[:4], 2): add(e["name"], data, ["fmt", kind, *selections(rng, data, 1)[0]])
oracle.close()
open(HERE + "/expected.jsonl", "w").write("\n".join(lines) + "\n")
print(len(lines), "cases")
