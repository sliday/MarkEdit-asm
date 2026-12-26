#!/usr/bin/env python3
"""Small real-looking files against expected bytes: formats_gate.py BIN [--only json,csv]
fixtures/formats/expected/NAME.{kind,marks,outline,tidy}. No .tidy = the binary must refuse (exit 2, one line on stderr).
No .marks or .outline = the contract leaves that answer open; only exit 0 is asked."""
import argparse, os, subprocess, sys

p = argparse.ArgumentParser(); p.add_argument("bin"); p.add_argument("--only", default=""); o = p.parse_args()
folder = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "fixtures", "formats"); want_dir = os.path.join(folder, "expected")
binary, checks, bad, off = os.path.abspath(o.bin), 0, 0, set()


def read(path):
    if not os.path.exists(path): return None
    with open(path, "rb") as f: return f.read()


for name in sorted(os.listdir(folder)):
    if name == "expected": continue
    kind = read(f"{want_dir}/{name}.kind")
    if kind is None: sys.exit(f"no expected kind for {name}")
    k = kind.decode().strip()
    if o.only and k not in o.only.split(","): continue
    for cmd in ("kind", "marks", "outline", "tidy"):
        want = read(f"{want_dir}/{name}.{cmd}")
        try: r = subprocess.run([binary, cmd, f"{folder}/{name}"], capture_output=True, timeout=20)
        except subprocess.TimeoutExpired: print(f"FAIL {cmd} {name}: over 20 s"); checks += 1; bad += 1; continue
        if b"is not built" in r.stderr: off.add(k); continue
        checks += 1; why = None
        if cmd == "tidy" and want is None:
            if r.returncode != 2 or r.stdout or r.stderr.count(b"\n") != 1: why = f"must be refused; exit {r.returncode}, stdout {r.stdout[:80]!r}, stderr {r.stderr[:80]!r}"
        elif r.returncode: why = f"exit {r.returncode} {r.stderr[:100]!r}"
        elif want is not None and r.stdout != want:
            a, b = want.split(b"\n"), r.stdout.split(b"\n"); i = next((i for i in range(min(len(a), len(b))) if a[i] != b[i]), min(len(a), len(b)))
            why = f"line {i + 1}: want {a[i:i + 1]}, got {b[i:i + 1]}"
        if why: bad += 1; print(f"FAIL {cmd} {name}: {why}")
print(f"{checks} checks, {bad} failures" + (f"; not built: {', '.join(sorted(off))}" if off else ""))
sys.exit(1 if bad or not checks else 0)
