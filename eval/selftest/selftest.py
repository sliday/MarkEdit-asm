#!/usr/bin/env python3
"""Checks the judge: a correct fake must pass, every planted bug must be caught. selftest.py [gate|fuzz|hostile|bench ...]"""
import os, shutil, subprocess, sys, tempfile
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
from server import serve, stop
EVAL, parts = os.path.dirname(HERE), sys.argv[1:] or ["gate", "fuzz", "hostile", "bench"]
bad = 0
with tempfile.TemporaryDirectory(prefix="fk") as tmp:  # a short path: a socket path has a 104 byte limit
    os.environ["FAKE_SOCKET"] = tmp + "/s"
    subprocess.run(["cc", "-O1", HERE + "/fake.c", "-o", tmp + "/good"], check=True)
    names = ["good", "bug-token", "bug-utf16", "bug-crash", "bug-hang", "bug-accept", "bug-quad", "slow"]
    for n in names[1:]: shutil.copy(tmp + "/good", f"{tmp}/{n}")
    server = serve(tmp + "/s")

    def expect(ok, script, name, *args):
        global bad
        r = subprocess.run([sys.executable, f"{EVAL}/{script}", f"{tmp}/{name}", *args, "--name", "selftest-" + name], stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True)
        right = (r.returncode == 0) == ok and r.returncode in (0, 1)
        bad += not right
        print(f"{'ok   ' if right else 'WRONG'} {script} {name}: exit {r.returncode}; {r.stdout.strip().splitlines()[-1]}", flush=True)
        if not right: print(r.stdout[-3000:])
    if "gate" in parts:
        expect(True, "run.py", "good")
        for n in ("bug-token", "bug-utf16", "bug-crash"): expect(False, "run.py", n)
        expect(False, "run.py", "bug-hang", "--timeout", "1", "--only", "code-span")
    if "fuzz" in parts:
        expect(True, "fuzz.py", "good", "--cases", "4000", "--seed", "99")
        for n in ("bug-token", "bug-utf16", "bug-crash"): expect(False, "fuzz.py", n, "--cases", "3000", "--seed", "99", "--save", "2")
        expect(False, "fuzz.py", "bug-hang", "--cases", "2000", "--seed", "99", "--save", "1", "--timeout", "1")
    if "hostile" in parts:
        expect(True, "hostile.py", "good", "--quick", "--no-growth")
        expect(False, "hostile.py", "bug-accept", "--quick", "--no-growth")
        expect(False, "hostile.py", "bug-quad", "--only", "scale normal")
    if "bench" in parts:
        r = subprocess.run([sys.executable, EVAL + "/bench.py", tmp + "/good", tmp + "/slow", "--name-a", "fake", "--name-b", "fake+10ms", "--rounds", "3", "--sizes", "100000,1000000", "--out", tmp + "/r"], text=True)
        print(open(tmp + "/r.md").read())
        bad += r.returncode != 0
    stop(server)
for f in os.listdir(EVAL):
    if "selftest-" in f: os.remove(f"{EVAL}/{f}")
for f in os.listdir(EVAL + "/failures") if os.path.isdir(EVAL + "/failures") else []:
    if f.startswith("selftest-"): shutil.rmtree(f"{EVAL}/failures/{f}")
print("selftest", "FAILED" if bad else "ok")
sys.exit(bad > 0)
