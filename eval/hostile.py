#!/usr/bin/env python3
"""Hostile input: hostile.py BIN --name X [--quick] [--only SUBSTRING] [--no-growth]
Output is compared when the oracle can answer in time; otherwise only crash and hang count.
Speed: CPU time at n and 4n. Ratio over 8 on `normal` text fails. On pathological patterns it is a note, with the oracle's own ratio beside it."""
import argparse, hashlib, json, os, random, subprocess, sys, tempfile, time
from lib import ROOT, SCRATCH, Oracle, OracleError, first_difference, realistic_doc, run_bin, shown

p = argparse.ArgumentParser()
p.add_argument("bin"); p.add_argument("--name", default="bin"); p.add_argument("--quick", action="store_true", help="smaller sizes")
p.add_argument("--only", default=""); p.add_argument("--timeout", type=float, default=60); p.add_argument("--no-growth", action="store_true", help="skip the n against 4n part")
o = p.parse_args()
binary, oracle = os.path.abspath(o.bin), Oracle(60)
results, tmp_dir = [], tempfile.TemporaryDirectory(dir=SCRATCH)
tmp = tmp_dir.name


def record(name, verdict, detail=""):
    results.append({"name": name, "verdict": verdict, "detail": detail})
    if verdict != "ok": print(f"{verdict.upper():5}{name}: {detail}", flush=True)


def wanted(name): return o.only in name and not (o.no_growth and name.startswith("scale"))


def expected(args, data):
    """Oracle answer, kept on disk because both binaries need it. None = the oracle is unusable here."""
    key = os.path.join(SCRATCH, "hostile-" + hashlib.sha256(json.dumps(args).encode() + b"\0" + data + str(os.path.getmtime(os.path.join(ROOT, "oracle", "core.mjs"))).encode()).hexdigest()[:24])
    if os.path.exists(key): return open(key, "rb").read()
    if os.path.exists(key + ".none"): return None
    try: out = oracle(args, data)
    except OracleError: out = None
    open(key if out is not None else key + ".none", "wb").write(out or b"")
    return out


def compare(name, args, data):
    if not wanted(name): return
    path = f"{tmp}/in.md"
    open(path, "wb").write(data)
    want, r = expected(args, data), run_bin(binary, args, path, o.timeout)
    if r.code is None: record(name, "note" if want is None else "fail", f"over {o.timeout:.0f} s" + (" (the oracle too)" if want is None else ""))
    elif r.code != 0: record(name, "fail", r.state + " " + r.err[:100].decode(errors="replace").strip())
    elif want is not None and r.out != want: record(name, "fail", first_difference(want, r.out))
    else: record(name, "ok", f"{r.seconds:.2f} s" + ("" if want is not None else ", crash and hang check only"))


def refused(name, args, path=None, soft=False):
    """Exit 2, empty stdout, one line on stderr. soft: SPEC does not say it clearly, so only a crash or hang fails."""
    if not wanted(name): return
    r = run_bin(binary, args, path, 20)
    if r.code is None or r.code < 0: return record(name, "fail", r.state)
    one_line = r.err.endswith(b"\n") and r.err.count(b"\n") == 1 and len(r.err) > 1
    good = r.code == 2 and not r.out and one_line
    record(name, "ok" if good else "note" if soft else "fail", f"{r.state}, stdout {len(r.out)} bytes, stderr {r.err[:80]!r}; want exit 2, no stdout, one stderr line")


COMMANDS = [["tokens"], ["toc"], ["eol", "detect"], ["eol", "lf"], ["eol", "crlf"], ["eol", "cr"], ["find", "a"], ["fuzzy", "a"], ["fmt", "bold", "0", "0"], ["bench", "tokens", "1"]]
good = f"{tmp}/good.md"
open(good, "wb").write("aé漢😀 b\n".encode())
# 1. Files that must be refused
for args in COMMANDS:
    refused(f"file missing: {args[0]}", args, f"{tmp}/no-such-file")
    refused(f"file directory: {args[0]}", args, tmp)
locked = f"{tmp}/locked.md"
open(locked, "w").write("x")
os.chmod(locked, 0)
if os.geteuid(): refused("file unreadable", ["tokens"], locked)
refused("file empty name", ["tokens"], "")
refused("file under a file", ["tokens"], good + "/x")
BAD = {"lone continuation": b"a\x80b", "overlong 2": b"\xc0\x80", "overlong 2b": b"\xc1\xbf", "overlong 3": b"\xe0\x80\x80", "overlong 3b": b"\xe0\x9f\xbf", "overlong 4": b"\xf0\x8f\xbf\xbf", "surrogate": b"\xed\xa0\x80",
       "surrogate low": b"x\xed\xbf\xbf", "above 10ffff": b"\xf4\x90\x80\x80", "f5": b"\xf5\x80\x80\x80", "ff": b"\xff", "utf-16": "# a".encode("utf-16"), "cut 2": b"abc\xc3", "cut 3": b"abc\xe6\xbc", "cut 4": b"abc\xf0\x9f\x98",
       "cut then ascii": b"\xe6\xbca\n", "late": b"a" * 100003 + b"\xff" + b"b" * 77, "3 of 4 then newline": b"\xf0\x9f\x98\n"}
for n in range(1, 70): BAD[f"at offset {n}"] = b"a" * n + b"\xc3" + b"b" * (69 - n)
for name in ("sample-korean-euc", "sample-japanese-euc", "sample-gb18030"):
    f = os.path.join(ROOT, "..", "MarkEditCore", "Tests", "Files", name + ".md")
    if os.path.exists(f): BAD[name] = open(f, "rb").read()
for name, data in BAD.items():
    try: data.decode(); continue
    except UnicodeDecodeError: pass
    open(f"{tmp}/bad.md", "wb").write(data)
    for args in COMMANDS if not name.startswith("at ") else [["tokens"]]: refused(f"utf-8 {name}: {args[0]}", args, f"{tmp}/bad.md")
compare("utf-8 limits accepted", ["tokens"], "\x7f\x80\u07ff\u0800\ud7ff\ue000\uffff\U00010000\U0010ffff *a*".encode())
# 2. Arguments
for args in ([], ["nope"], ["tokens"], ["toc"], ["eol"], ["eol", "lf"], ["find"], ["find", "a"], ["fuzzy", "a"], ["fmt"], ["fmt", "bold"], ["fmt", "bold", "0", "0"], ["bench"], ["bench", "tokens"], ["bench", "tokens", "3"], ["app-snapshot"], [""]):
    refused(f"args too few or unknown: {shown(args)}", args)
for args in (["eol", "LF"], ["eol", "nope"], ["eol", ""], ["nope"], ["fmt", "nope", "0", "0"], ["fmt", "h7", "0", "0"], ["fmt", "h0", "0", "0"], ["fmt", "", "0", "0"], ["fmt", "bold", "1", "0"], ["fmt", "bold", "0", "99"],
             ["fmt", "bold", "2", "2"], ["fmt", "bold", "0", "5"], ["fmt", "h1", "8", "8"], ["fmt", "bold", "-1", "0"], ["fmt", "bold", "x", "1"], ["fmt", "bold", "", "1"], ["fmt", "bold", "1x", "1"], ["fmt", "bold", "0", "18446744073709551616"],
             ["fmt", "bold", "18446744073709551616", "18446744073709551617"], ["fmt", "bold", "0", "9" * 400], ["bench", "nope", "1"], ["bench", "tokens", "x"], ["bench", "tokens", "-1"], ["bench", "fmt", "1", "nope", "0", "0"]):
    refused(f"args bad: {shown(args)[:60]}", args, good)
for args in (["bench", "tokens", "0"], ["tokens", "extra"], ["toc", "extra"], ["find", "a", "extra"], ["bench", "bench", "1"], ["app-snapshot"]):
    refused(f"args unclear in SPEC: {shown(args)}", args, good, soft=True)
compare("args long needle", ["find", "a" * 200000], b"a" * 500000)
compare("args long query", ["fuzzy", "ab" * 3000], b"ab" * 4000 + b"\n" + b"xab" * 4000)
# 3. Closed pipes
big = f"{tmp}/big.md"
open(big, "wb").write(realistic_doc(5, 2_000_000))
for args in (["tokens"], ["toc"], ["eol", "crlf"], ["find", "e"], ["fuzzy", "e"], ["fmt", "bold", "0", "0"]):
    for take in (0, 100):
        name = f"closed pipe after {take} bytes: {args[0]}"
        if not wanted(name): continue
        q = subprocess.Popen([binary, *args, big], stdout=subprocess.PIPE, stderr=subprocess.DEVNULL, bufsize=0)
        if take: q.stdout.read(take)
        q.stdout.close()
        try:
            code = q.wait(20)
            record(name, "ok" if code >= 0 or code == -13 else "fail", f"code {code}")  # SIGPIPE is the normal Unix end
        except subprocess.TimeoutExpired:
            q.kill(); q.wait(); record(name, "fail", "hang")
if wanted("closed stdout"):
    q = subprocess.run(["/bin/sh", "-c", 'exec "$0" tokens "$1" >&-', binary, good], stderr=subprocess.DEVNULL, timeout=20)
    record("closed stdout", "ok" if q.returncode >= 0 or q.returncode == -13 else "fail", f"code {q.returncode}")
# 4. Depth and pathological repetition
n = 20_000 if o.quick else 100_000
REPEAT = {"quote": ">", "quote space": "> ", "bracket": "[", "close bracket": "]", "star": "*", "star a": "*a ", "star open close": "*a* ", "underscore": "_", "image": "![", "list one line": "- + ", "hr or list": "- ", "backtick a": "`a", "less than": "<", "tilde a": "~a", "caret": "^a", "escape": "\\",
          "pipe": "|a", "comment": "<!--", "cdata": "<![CDATA[", "pi": "<?", "declaration": "<!X ", "tag": "<a ", "tag attr": "<a b='", "www": "www.", "colon": ":a", "fence": "```\n", "definitions": "[a]: /u\n", "definition open": "[a]: ", "ampersand": "&", "paren": "(", "strong mix": "*a **b ", "at": "a@", "lazy": "> a\nb\n",
          "newline": "\n", "cr": "\r", "crlf": "\r\n", "space": " ", "tab": "\t", "hash": "#", "headings": "# a\n", "equals": "a\n=\n", "dash": "-", "nul": "\0", "astral": "😀", "html lines": "<div>\n", "table rows": "|a|\n|-|\n"}
for name, piece in REPEAT.items(): compare(f"deep {name}", ["tokens"], (piece * n).encode())
SLOW = {"link open": "[a](", "links shortcut": "[a]", "strong inside word": "a**b", "ordered one line": "1. "}  # the oracle is quadratic here
for name, piece in SLOW.items():
    compare(f"deep small {name}", ["tokens"], (piece * 8000).encode())
    if not o.quick: compare(f"deep {name}", ["tokens"], (piece * n).encode())
SHAPES = {"brackets balanced": "[" * n + "a" + "]" * n, "stars balanced": "*" * n + "a" + "*" * n, "link nest": "[" * (n // 10) + "a" + "](b)" * (n // 10), "star nest": "*a " * (n // 10) + "b* " * (n // 10), "backtick runs": " ".join("`" * i for i in range(1, 600)),
          "list stairs": "".join(" " * (2 * i) + "- a\n" for i in range(700)), "quote stairs": "".join(">" * i + " a\n" for i in range(1, 700)), "table wide": "|a" * 20000 + "|\n" + "|-" * 20000 + "|\n" + "|b" * 20000 + "|\n",
          "table long": "|a|b|\n|-|-|\n" + "|c|*d*|\n" * 20000, "quote in list": "- > " * (n // 10) + "a", "setext long": "a\n" * n + "===\n", "deep then text": ">" * (n // 10) + "a\n" + "lazy\n" * 2000, "deep list then text": "- + " * 5000 + "a\n\nb\n"}
for name, text in SHAPES.items():
    compare(f"shape {name}", ["tokens"], text.encode())
    compare(f"shape {name} toc", ["toc"], text.encode())
for kind in ("bold", "h2", "bullet", "number", "todo"): compare(f"deep fmt {kind}", ["fmt", kind, "0", str(n)], (">" * n).encode())
compare("lines fmt number", ["fmt", "number", "0", str(2 * n)], b"a\n" * n)
compare("lines fmt h3", ["fmt", "h3", "0", str(2 * 5000)], b"a\n" * 5000)
# 5. One huge line
size = 5_000_000 if o.quick else 50_000_000
huge = b"a" * size
for args in (["tokens"], ["toc"], ["eol", "detect"], ["eol", "crlf"], ["find", "aaa"], ["find", "ab"], ["fuzzy", "ab"], ["fuzzy", "aaa"], ["fmt", "bold", "5", "9"]): compare(f"huge line a: {shown(args)}", args, huge)
words = (b"word *em* `c` " * (size // 14 + 1))[:size].rstrip(b"*`")
compare("huge line words: tokens", ["tokens"], words)
compare("huge crlf: eol lf", ["eol", "lf"], b"\r\n" * (size // 2))
compare("huge cr: eol crlf", ["eol", "crlf"], b"\r" * size)


# 6. Growth: CPU time at n and 4n
def cpu(args, data):
    path = f"{tmp}/scale.md"
    open(path, "wb").write(data)
    best = None
    for _ in range(3):
        r = run_bin(binary, args, path, o.timeout)
        if r.code is None: return None
        best = r.cpu if best is None else min(best, r.cpu)
    return best


def growth(name, args, make, normal):
    if not wanted(name): return
    base = cpu(args, b"") or 0
    n, small = 20_000, None
    while n <= (1_300_000 if o.quick else 6_000_000):
        t = cpu(args, make(n))
        if t is None: return record(name, "fail" if normal else "note", f"over {o.timeout:.0f} s at {n} bytes")
        if t - base > 0.03:
            small = t - base
            break
        n *= 4
    if small is None: return record(name, "ok", f"under 30 ms CPU at {n // 4} bytes")
    large = cpu(args, make(4 * n))
    ratio = float("inf") if large is None else (large - base) / small
    text = f"{n} -> {4 * n} bytes: {small * 1000:.0f} -> {'timeout' if large is None else f'{(large - base) * 1000:.0f}'} ms CPU, ratio {ratio:.1f} (linear 4, quadratic 16)"
    if ratio > 8:
        times = []
        for k in (n, 4 * n):
            t = time.perf_counter()
            try: oracle(args, make(k)); times.append(time.perf_counter() - t)
            except OracleError: times.append(None)
        text += f"; oracle ratio {times[1] / times[0]:.1f}" if None not in times else "; oracle unusable"
    record(name, "ok" if ratio <= 8 else "fail" if normal else "note", text)


doc = realistic_doc(11, 5_500_000 if o.quick else 21_000_000)
cut = lambda k: doc[:k].decode(errors="ignore").encode()
for args in (["tokens"], ["toc"], ["eol", "detect"], ["eol", "crlf"], ["find", "the"], ["fuzzy", "doc"], ["fmt", "bold", "0", "0"]): growth(f"scale normal {shown(args)}", args, cut, True)
growth("scale normal fmt h2 all lines", ["fmt", "h2", "0", "15000"], cut, True)
long_line = lambda k: (b"plain words with *some* `marks` and [links](u) " * (k // 47 + 1))[:k]
growth("scale one long paragraph line", ["tokens"], long_line, True)
growth("scale fuzzy long line", ["fuzzy", "pwm"], long_line, True)
for name, piece in {**REPEAT, **SLOW}.items(): growth(f"scale pattern {name}", ["tokens"], lambda k, u=piece.encode(): u * (k // len(u)), False)

oracle.close()
os.chmod(locked, 0o600)
tmp_dir.cleanup()
count = {v: sum(r["verdict"] == v for r in results) for v in ("ok", "note", "fail")}
unusable = sum("hang check only" in r["detail"] or "oracle too" in r["detail"] for r in results)
print(f"{o.name}: {count['ok']} ok, {count['fail']} fail, {count['note']} notes of {len(results)}; {unusable} without an oracle answer")
json.dump({"name": o.name, **count, "quick": o.quick, "only": o.only, "results": results}, open(os.path.join(ROOT, "eval", f"hostile-{o.name}.json"), "w"), indent=1, ensure_ascii=False)
sys.exit(1 if count["fail"] or not results else 0)
