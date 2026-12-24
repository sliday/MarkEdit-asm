#!/usr/bin/env python3
"""Held-out differential fuzz: fuzz.py BIN --seed S (--seconds T | --cases N) [--name X] [--only CMD] [--jobs 4]
Use --cases to give two binaries the same cases. Case streams depend on the seed only, never on results.
Failures are minimised and saved in eval/failures/NAME/*.json with a ready .md; summary in eval/fuzz-NAME.json."""
import argparse, collections, json, os, random, sys, tempfile, threading, time
from gen import document, load_corpus
from lib import KINDS, ROOT, SCRATCH, Oracle, OracleError, first_difference, needle, normalise, run_bin, selections, shown, subsequence

p = argparse.ArgumentParser()
p.add_argument("bin"); p.add_argument("--seed", type=int, default=1); p.add_argument("--seconds", type=float, default=0); p.add_argument("--cases", type=int, default=0)
p.add_argument("--name", default="bin"); p.add_argument("--only", default=""); p.add_argument("--jobs", type=int, default=4)
p.add_argument("--timeout", type=float, default=10); p.add_argument("--save", type=int, default=12, help="failures to minimise and save per command")
o = p.parse_args()
if not o.seconds and not o.cases: o.seconds = 30
binary, corpus = os.path.abspath(o.bin), load_corpus()
folder = os.path.join(ROOT, "eval", "failures", o.name)
lock, ran, failed, skipped, saved, states = threading.Lock(), collections.Counter(), collections.Counter(), collections.Counter(), collections.Counter(), collections.Counter()
started = time.monotonic()


def cases_for(r, data):
    yield ["tokens"]
    if r.random() < 0.35: yield ["toc"]
    if r.random() < 0.25: yield ["eol", r.choice(["detect", "lf", "crlf", "cr"])]
    if r.random() < 0.3: yield ["find", needle(r, data)]
    if r.random() < 0.4: yield ["fuzzy", subsequence(r, data)]
    if r.random() < 0.7:
        for a, b in selections(r, data, r.choice([1, 2])): yield ["fmt", r.choice(KINDS), str(a), str(b)]


def compare(oracle, args, data, path):
    """(problem, want, got) or None when equal; OracleError when there is no reference."""
    want = oracle(args, data)
    open(path, "wb").write(data)
    r = run_bin(binary, args, path, o.timeout)
    if r.code != 0: return r.state, want, r.out + r.err
    return None if r.out == want else ("diff", want, r.out)


def minimise(oracle, args, data, path, budget=12):
    """Delete lines, then scalars, while some failure stays. Selections move with the text."""
    end = time.monotonic() + budget
    best = (args, data.decode())
    if args[0] == "fmt":
        text = normalise(data)
        best = (["fmt", args[1], len(text[:int(args[2])].decode()), len(text[:int(args[3])].decode())], text.decode())

    def real(a, s):
        return ["fmt", a[1], str(len(s[:a[2]].encode())), str(len(s[:a[3]].encode()))] if a[0] == "fmt" else a

    def fails(a, s):
        try: return compare(oracle, real(a, s), s.encode(), path) is not None
        except OracleError: return False

    def without(a, i, j):
        return [*a[:2], *(x if x <= i else max(i, x - (j - i)) for x in a[2:])] if a[0] == "fmt" else a
    if not fails(*best): return args, data
    changed = True
    while changed and time.monotonic() < end:
        changed = False
        size = max(1, len(best[1]) // 2)
        while size and time.monotonic() < end:
            i = 0
            while i < len(best[1]) and time.monotonic() < end:
                a, s = best
                j = min(len(s), i + size)
                trial = (without(a, i, j), s[:i] + s[j:])
                if fails(*trial): best, changed = trial, True
                else: i = j
            size //= 2
        if best[0][0] in ("find", "fuzzy"):
            q, i = best[0][1], 0
            while i < len(q):
                if fails([best[0][0], q[:i] + q[i + 1:]], best[1]): q, changed = q[:i] + q[i + 1:], True
                else: i += 1
                best = ([best[0][0], q], best[1])
    return real(*best), best[1].encode()


def save(oracle, args, data, path):
    args, data = minimise(oracle, args, data, path)
    try: found = compare(oracle, args, data, path)
    except OracleError: found = None
    problem, want, got = found or ("not reproduced (flaky?)", b"", b"")
    with lock:
        os.makedirs(folder, exist_ok=True)
        base = f"{folder}/{args[0]}-s{o.seed}-{saved[args[0]]}"
        saved[args[0]] += 1
        open(base + ".md", "wb").write(data)
        json.dump({"args": args, "file": os.path.basename(base) + ".md", "problem": problem, "text": data.decode(), "want": want.decode(), "got": got.decode(errors="replace")}, open(base + ".json", "w"), indent=1, ensure_ascii=False)
        why = first_difference(want, got) if problem == "diff" else problem
        print(f"FAIL {shown(args)} on {data[:160]!r}\n     {why}\n     {base}.json", flush=True)


def worker(index, tmp):
    oracle, path = Oracle(), f"{tmp}/{index}.md"
    r, done, quota = random.Random(f"{o.seed}/{index}"), 0, (o.cases + o.jobs - 1 - index) // o.jobs if o.cases else None
    while (quota is None or done < quota) and (not o.seconds or time.monotonic() - started < o.seconds):
        data = document(r, corpus)
        for args in list(cases_for(r, data)):
            if o.only and args[0] != o.only: continue
            if quota is not None and done >= quota: break
            done += 1
            try: bad = compare(oracle, args, data, path)
            except OracleError as error:
                with lock: skipped[f"{args[0]}: {error}"[:80]] += 1
                continue
            with lock:
                ran[args[0]] += 1
                if bad:
                    failed[args[0]] += 1
                    states[bad[0]] += 1
                keep = bad and saved[args[0]] + pending[args[0]] < o.save
                if keep: pending[args[0]] += 1
            if keep:
                save(oracle, args, data, path)
                with lock: pending[args[0]] -= 1
    oracle.close()


pending = collections.Counter()
errors = []
def guarded(i, tmp):
    try: worker(i, tmp)
    except BaseException as error: errors.append(repr(error)); raise
with tempfile.TemporaryDirectory(dir=SCRATCH) as tmp:
    threads = [threading.Thread(target=guarded, args=(i, tmp)) for i in range(o.jobs)]
    for t in threads: t.start()
    for t in threads: t.join()
total, bad = sum(ran.values()), sum(failed.values())
for cmd in sorted(ran): print(f"{cmd:8}{ran[cmd] - failed[cmd]:7}/{ran[cmd]}")
print(f"{o.name} seed {o.seed}: {total - bad}/{total} exact in {time.monotonic() - started:.0f} s; problems {dict(states)}; oracle unusable {dict(skipped)}")
json.dump({"name": o.name, "seed": o.seed, "jobs": o.jobs, "requested_cases": o.cases, "cases": total, "failed": bad, "problems": states, "by_command": {c: [ran[c] - failed[c], ran[c]] for c in ran}, "oracle_unusable": skipped, "harness_errors": errors},
          open(os.path.join(ROOT, "eval", f"fuzz-{o.name}.json"), "w"), indent=1)
sys.exit(3 if errors or not total else 1 if bad else 0)
