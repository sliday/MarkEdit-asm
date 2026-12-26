#!/usr/bin/env python3
"""csv.s against Python: test_csv.py [BIN] [SECONDS] [SEED]    (build.sh first; default bin/medit 20 1)

Cells: csv.reader. Tidy: json.dumps of its rows. Marks, separator, row starts: the byte-at-a-time model below, whose
cells must equal csv.reader too. test_csv.c calls the routines with guard pages; some cases also go through BIN."""
import csv, io, json, os, random, re, struct, subprocess, sys, tempfile, time

HERE = os.path.dirname(os.path.abspath(__file__))
BIN = os.path.abspath(sys.argv[1]) if len(sys.argv) > 1 else os.path.join(HERE, "bin/medit")
SECONDS = float(sys.argv[2]) if len(sys.argv) > 2 else 20
SEED = int(sys.argv[3]) if len(sys.argv) > 3 else 1
OBJ = os.path.join(HERE, "obj", os.path.basename(BIN))
csv.field_size_limit(1 << 30)
PUNCT, KEY, STRING, NUMBER, ESCAPE, ERROR = 1, 2, 3, 4, 7, 12
NAMES = {PUNCT: "Punct", KEY: "Key", STRING: "String", NUMBER: "Number", ESCAPE: "Escape", ERROR: "Error"}
NUM = re.compile(rb"-?[0-9]+(\.[0-9]+)?([eE][+-]?[0-9]+)?")
BOM = b"\xef\xbb\xbf"
SEPS = b",;\t|"


def separator(t, i):
    count, rows, start, quoted, field = dict.fromkeys(SEPS, 0), 0, i, False, True
    while i < len(t) and rows < 10:
        c = t[i]
        if quoted:
            if c == 34:
                if t[i + 1:i + 2] == b'"':
                    i += 1
                else:
                    quoted = False
        elif c == 34 and field:
            quoted, field = True, False
        elif c in count:
            count[c] += 1
            field = True
        elif c == 10:
            rows += i > start
            start, field = i + 1, True
        else:
            field = False
        i += 1
    return max(SEPS, key=lambda s: count[s])        # the first of equals


def model(t):
    """separator, row starts, rows, class bytes, offset of an open quote"""
    i = 3 if t.startswith(BOM) else 0
    sep, n, cls, starts, rows, err = separator(t, i), len(t), bytearray(len(t)), [], [], -1
    while i < n:
        starts.append(i)
        row = []
        while not (t[i:i + 1] == b"\n" and not row):
            a, esc, out = i, [], bytearray()
            if t[i:i + 1] == b'"':
                i += 1
                while True:
                    q = t.find(b'"', i)
                    if q < 0:
                        err = a
                        out += t[i:]
                        i = n
                        break
                    out += t[i:q]
                    i = q + 1
                    if t[i:i + 1] != b'"':
                        break
                    esc.append(q)
                    out.append(34)
                    i += 1
                colour = STRING
            else:
                colour = 0
            b = i
            while i < n and t[i] != sep and t[i] != 10:
                i += 1
            out += t[b:i]
            if not colour and NUM.fullmatch(t, a, i):
                colour = NUMBER
            if len(starts) == 1:
                colour = KEY
            cls[a:i] = bytes([colour]) * (i - a)
            for q in esc:
                cls[q:q + 2] = bytes([ESCAPE]) * 2
            if err == a:
                cls[a] = ERROR
            row.append(bytes(out))
            if i < n and t[i] == sep:
                cls[i] = PUNCT
                i += 1
                continue
            break
        i += 1
        rows.append(row)
    return sep, starts + [n], rows, bytes(cls), err


def expect(t):
    sep, starts, rows, cls, err = model(t)
    body = t[3:] if t.startswith(BOM) else t
    text = [[c.decode() for c in r] for r in rows]
    if b"\0" not in t:
        got = list(csv.reader(io.StringIO(body.decode(), newline=""), delimiter=chr(sep), lineterminator="\n"))
        assert got == text, ("the model is wrong", t[:200], got[:5], text[:5])
    tidy = "".join(json.dumps(r, ensure_ascii=False, separators=(",", ":")) + "\n" for r in text).encode()
    return sep, starts, rows, cls, err, tidy


def marks(cls):
    return "".join(f"{m.start()}\t{m.end()}\t{NAMES[m[0][0]]}\n" for m in re.finditer(rb"([^\0])\1*", cls, re.S)).encode()


class Harness:
    def __init__(self, exe):
        self.p = subprocess.Popen([exe], stdin=subprocess.PIPE, stdout=subprocess.PIPE)

    def take(self, n):
        b = self.p.stdout.read(n)
        if len(b) != n:
            raise EOFError(f"harness ended with {self.p.wait()}")
        return b

    def num(self):
        return struct.unpack("<q", self.take(8))[0]

    def check(self, t, want, some=0):
        """None, or what is wrong"""
        sep, starts, rows, cls, err, tidy = want
        self.p.stdin.write(struct.pack("<II", len(t), some) + t)
        self.p.stdin.flush()
        n, cols, s = self.num(), self.num(), self.num()
        got = list(struct.unpack(f"<{n + 1}I", self.take(4 * n + 4)))
        bad = []
        if s != sep:
            bad.append(f"separator {s} not {sep}")
        if got != starts:
            bad.append("row starts")
        if cols != max(map(len, rows), default=0):
            bad.append(f"columns {cols}")
        for k in range(0, n, n // some + 1 if some else 1):
            j = 0
            while (size := self.num()) >= 0:
                cell = self.take(size)
                if not bad and (j >= len(rows[k]) or cell != rows[k][j]):
                    bad.append(f"cell {k},{j}: {cell[:60]}")
                j += cols // some + 1 if some else 1
            if not bad and j < len(rows[k]):
                bad.append(f"row {k} stops at cell {j}")
        if (e := self.num()) != err:
            bad.append(f"scan {e} not {err}")
        if (c := self.take(len(t))) != cls:
            i = next(i for i in range(len(t)) if c[i] != cls[i])
            bad.append(f"class at {i}: {c[i]} not {cls[i]}")
        if (e := self.num()) != -1:
            bad.append(f"tidy {e}")
        if self.take(self.num()) != tidy:
            bad.append("tidy text")
        return "; ".join(bad) or None


def cli(t, want, folder):
    p = os.path.join(folder, "case.csv")
    with open(p, "wb") as f:
        f.write(t)
    for cmd, w in (("marks", marks(want[3])), ("tidy", want[5])):
        r = subprocess.run([BIN, cmd, p], capture_output=True, timeout=60)
        if r.returncode or r.stdout != w:
            return f"medit {cmd}: exit {r.returncode} {r.stderr[:80]}"


def shrink(t, fails):
    size = len(t) // 2
    while size:
        i = 0
        while i < len(t):
            u = t[:i] + t[i + size:]
            if fails(u):
                t = u
            else:
                i += size
        size //= 2
    return t


WORDS = ["a", "word", "12", "-3.5", "1e9", "2E-7", "-", "1.", ".5", "1e", "1e+", "--1", "007", "0x1", "1.2.3", " 1", "",
         "é", "日本", "😀", "\\", "\x01", "\x1f", "\x7f", "\b\f", "a b", "123456789012345", "1234567890123456",
         "12345678901234567890.1234567890123456789", "x" * 15, "x" * 16, "x" * 17, "y" * 63, "z" * 130, "\u2028", "\x85"]


def case(r):
    kind = r.randrange(6)
    if kind == 0:                                   # bytes from a small set
        chars = r.choice(['",\n', '",\na', '"a', '",;\t|\na1', '"\n', ',\n', '"";,\n-1.e+', 'aé",\n\\\x02', '"a,\0\n'])
        t = "".join(r.choices(chars, k=r.randrange(1, r.choice([12, 70, 200, 600]))))
    elif kind == 1:                                 # few marks in much text, near the block edges
        t = list("abcdefg1" * r.randrange(1, 40))
        for _ in range(r.randrange(1, 12)):
            i = min(len(t) - 1, max(0, r.randrange(1 + len(t) // 64) * 64 + r.randrange(-3, 4)))
            t[i] = r.choice(['"', '"', '""', '","', ',', '\n', '",\n"'])
        t = "".join(t)
    else:                                           # a table
        s = r.choice(",,;\t|")
        rows = []
        for _ in range(r.choice([0, 1, 2, 5, 14, 40])):
            row = []
            for _ in range(r.choice([0, 1, 1, 2, 5, 9, 30])):
                w = "".join(r.choices(WORDS, k=r.choice([1, 1, 1, 2, 4])))
                k = r.randrange(10)
                if k < 3 or kind == 2:
                    w = '"' + w.replace('"', '""') + r.choice(["", "", ",", "\n", '""', '""""', s + s]) + '"'
                elif k == 3:
                    w = r.choice(['"' + w, w + '"', '"' + w + '"' + w, w + '""' + w, '"a"b"c"', '"a"b""', '""x""'])
                row.append(w)
            rows.append(s.join(row))
            if r.random() < .05:
                s = r.choice(",;\t|")               # separators that change
        t = "\n".join(rows) + r.choice(["", "\n", "\n\n"])
    if r.random() < .05:
        t = "\ufeff" + t
    return t.encode()


FIXED = [b"", b"\n", b"\n\n", b"a", b",", b",\n", b'"', b'""', b'"""', b'""""', b'"a"b,c', b'"a"b"c,d"\n', b'a,"b', b"a,b\n",
         BOM, BOM + b"\n", BOM + b"a,b\n1,2", BOM + b'"a",b', "\ufffd\ufeff,".encode(), b"1\n1\n", b"a;b,c\n", b'"a;b;c",d\n', b"\0,\0\n\0",
         b'x\n"' + b"\n" * 200, b"a,b\n" * 9 + b"\n" * 80 + b"a,b\n" + b";;;;;;;;;;\n" * 9]


def hostile():
    n = 10 << 20                                    # less where the model is slow
    few = n // 5
    yield "only quotes", b'"' * n
    yield "only quotes, odd", b'"' * (n + 1)
    yield "one quote at the start", b'"' + b"abcdefg," * (n // 8)
    yield "only separators", b"," * (few // 2)
    yield "only LF", b"\n" * (few // 2)
    yield "one cell", b"a" * n
    yield "digits", b"x\n" + b"7" * n
    yield "plain quotes", b'a",' * (few // 3)
    yield "plain quotes, one cell", b'a' + b'"' * n
    yield "text after a quote", b'"a"b,c\n' * (few // 7)
    yield "control bytes", b"\1" * (few // 4)
    yield "short rows", b"1\n" * (few // 2)
    yield "multi-byte", "é日,😀\n".encode() * (few // 11)
    yield "8-byte cells", b"abcdefgh,12345678,-1234.56,qwertyui\n" * (n // 36)
    yield "quoted cells", b'"abcdef","12,456","q""rtyu"\n' * (n // 29)


def main():
    folder = tempfile.mkdtemp(prefix="csv-", dir=os.environ.get("TMPDIR"))
    exe, r, bad = os.path.join(folder, "tc"), random.Random(SEED), 0
    subprocess.run(["clang", "-O1", os.path.join(HERE, "test_csv.c"), OBJ + "/rt.o", OBJ + "/csv.o", "-o", exe], check=True)
    h = Harness(exe)

    def run(t, some=0, want=None):
        nonlocal h
        try:
            t.decode()
        except UnicodeDecodeError:                  # shrink cut a character
            return None
        try:
            return h.check(t, want or expect(t), some)
        except (EOFError, BrokenPipeError) as e:
            h = Harness(exe)
            return str(e) or "harness died"

    count, end = 0, time.time() + SECONDS
    for t in FIXED:
        e = run(t) or cli(t, expect(t), folder)
        if e:
            bad += 1
            print("FAIL", t[:80], e)
    while time.time() < end and bad < 3:
        t = case(r)
        count += 1
        e = run(t)
        if e:
            t = shrink(t, run)
            print("FAIL", t, run(t))
            bad += 1
        elif count % 200 == 0 and (e := cli(t, expect(t), folder)):
            print("FAIL", t, e)
            bad += 1
    print(f"{len(FIXED)} fixed and {count} random cases, seed {SEED}: {bad} bad")
    for name, t in hostile():
        want = expect(t)
        e = run(t, 40, want) or cli(t, want, folder)
        p = os.path.join(folder, "case.csv")
        speed = subprocess.run([exe, "bench", p], capture_output=True, text=True).stdout.strip()
        print("FAIL" if e else "ok  ", f"{name}: {e or speed}", flush=True)
        bad += bool(e)
    h.p.stdin.close()
    for f in os.listdir(folder):
        os.unlink(os.path.join(folder, f))
    os.rmdir(folder)
    sys.exit(bad > 0)


main()
