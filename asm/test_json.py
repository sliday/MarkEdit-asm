#!/usr/bin/env python3
"""test_json.py [BIN] [SECONDS] [SEED]: json.s against a plain Python model of FORMATS.md and against Python's json.
Calls _j_scan and _j_tidy in a dylib made from json.s and rt.s (text and cls end at an unmapped page), then BIN."""
import ctypes, json, mmap, os, random, re, subprocess, sys, time

HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(HERE, '..', 'out')                    # temporary files, one set per process
os.makedirs(OUT, exist_ok=True)
CASE = os.path.join(OUT, 'case%d.json' % os.getpid())
BIN = sys.argv[1] if len(sys.argv) > 1 else os.path.join(HERE, 'bin', 'medit')
SECONDS = float(sys.argv[2]) if len(sys.argv) > 2 else 20
SEED = int(sys.argv[3]) if len(sys.argv) > 3 else 1
NAMES = 'BAD Punct Key String Number Word Comment Escape Tag Attr Decl Raw Error'.split()
PUNCT, KEY, STRING, NUMBER, WORD, COMMENT, ESCAPE, ERROR = 1, 2, 3, 4, 5, 6, 7, 12
WORDISH = set(b'0123456789abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ_+-.')
HEX = set(b'0123456789abcdefABCDEF')
DIGIT = set(b'0123456789')


def scalar(t, i):
    """(class or None, end or place of the bad byte)"""
    n = len(t)
    at = lambda k: t[k] if k < n else -1
    j = i
    if at(j) in DIGIT or at(j) == 45:
        if at(j) == 45:
            j += 1
        if at(j) not in DIGIT:
            return None, j
        if at(j) == 48:
            j += 1
        else:
            while at(j) in DIGIT:
                j += 1
        if at(j) == 46:
            j += 1
            if at(j) not in DIGIT:
                return None, j
            while at(j) in DIGIT:
                j += 1
        if at(j) in (69, 101):
            j += 1
            if at(j) in (43, 45):
                j += 1
            if at(j) not in DIGIT:
                return None, j
            while at(j) in DIGIT:
                j += 1
        return (None, j) if at(j) in WORDISH else (NUMBER, j)
    for w in (b'true', b'false', b'null'):
        if w[0] == at(j):
            for c in w:
                if at(j) != c:
                    return None, j
                j += 1
            return (None, j) if at(j) in WORDISH else (WORD, j)
    return None, j


def scan(t):
    """-> error, classes, outline, tokens (kind, from, to) up to the first error"""
    n = len(t)
    cls = bytearray(n)
    errs, stack, toc, toks = [], [], [], []
    key = None                                          # from, to, end of title
    err = errs.append

    def paint(a, b, c):
        cls[a:b] = bytes([c]) * (b - a)

    def string(i, c, esc):
        """-> next place, end of the title"""
        paint(i, i + 1, c)
        j = i + 1
        while True:
            if j >= n or t[j] == 10:
                err(j)
                cls[i] = ERROR
                return j, j
            b = t[j]
            if b == 34:
                cls[j] = c
                return j + 1, j
            if b < 32:
                err(j)
                cls[j] = ERROR
                j += 1
            elif b == 92:
                k = j + 1
                good = False
                if k < n and t[k] in b'"\\/bfnrt':
                    k += 1
                    good = True
                elif k < n and t[k] == 117:
                    k += 1
                    while k < n and k < j + 6 and t[k] in HEX:
                        k += 1
                    good = k == j + 6
                if not good:
                    err(k)
                paint(j, k, esc if good else ERROR)
                j = k
            else:
                cls[j] = c
                j += 1

    def add(depth):
        title = t[key[0] + 1:key[2]].replace(b'\t', b' ')
        toc.append((depth, key[0], key[1], t.count(b'\n', 0, key[0]) + 1, title))

    after = lambda: 'T' if not stack else 'EO' if stack[-1] == 123 else 'EA'
    i = 3 if t[:3] == b'\xef\xbb\xbf' else 0
    s = 'T'
    while i < n:
        b = t[i]
        if b in b' \t\n\r':
            i += 1
            continue
        if t[i:i + 2] == b'//':
            j = t.find(b'\n', i)
            j = n if j < 0 else j
            paint(i, j, COMMENT)
            i = j
            toks.append(('/', i, j))
            continue
        if t[i:i + 2] == b'/*':
            j = t.find(b'*/', i + 2)
            if j < 0:
                err(n)
            j = n if j < 0 else j + 2
            paint(i, j, COMMENT)
            i = j
            toks.append(('/', i, j))
            continue
        value = s in ('T', 'VA0', 'VA', 'VO')
        if b == 34:
            i0 = i
            if s in ('KO0', 'KO'):
                i, e = string(i, KEY, ESCAPE)
                key = (i0, i, e)
                if len(stack) == 1:
                    add(1)
                s = 'CO'
            elif value:
                i, e = string(i, STRING, ESCAPE)
                s = after()
            else:
                err(i)
                i, e = string(i, ERROR, ERROR)
                key = None
                s = {'CO': 'EO', 'EO': 'CO', 'EA': 'EA'}[s]
            toks.append(('s', i0, i))
        elif b in WORDISH:
            c, j = scalar(t, i)
            if not value:
                err(i)
                c = None
                key = None
                s = {'KO0': 'CO', 'KO': 'CO', 'CO': 'EO', 'EO': 'EO', 'EA': 'EA'}[s]
            else:
                if c is None:
                    err(j)
                s = after()
            while j < n and t[j] in WORDISH:
                j += 1
            paint(i, j, c or ERROR)
            toks.append(('n', i, j))
            i = j
        elif b in b'{[':
            if value:
                cls[i] = PUNCT
                if s == 'VO' and key and len(stack) in (2, 3):
                    add(len(stack))
            else:
                err(i)
                cls[i] = ERROR
            stack.append(b)
            s = 'KO0' if b == 123 else 'VA0'
            i += 1
        elif b in b'}]':
            good = s in (('KO0', 'EO') if b == 125 else ('VA0', 'EA'))
            cls[i] = PUNCT if good else ERROR
            if not good:
                err(i)
            if stack:
                stack.pop()
                s = after()
            i += 1
        elif b == 44:
            good = s in ('EO', 'EA')
            cls[i] = PUNCT if good else ERROR
            if not good:
                err(i)
            if stack:
                s = 'KO' if stack[-1] == 123 else 'VA'
            i += 1
        elif b == 58:
            good = s == 'CO'
            cls[i] = PUNCT if good else ERROR
            if not good:
                err(i)
                if stack and stack[-1] == 123:
                    key = None
            if stack and stack[-1] == 123:
                s = 'VO'
            i += 1
        else:
            err(i)
            cls[i] = ERROR
            i += 1
    if s != 'T':
        err(n)
    lines = b''.join(b'%d\t%d\t%d\t%d\t%s\n' % x for x in toc[:5000])
    return errs[0] if errs else -1, bytes(cls), lines, toks


def bad_const(_):
    raise ValueError


def tidy(t, toks):
    """Python's json does the grammar and the layout. Strings go in as place holders. None: not valid."""
    strings, part, last = [], [], 0
    for k, a, b in toks:
        if k == 's':
            try:
                json.loads(t[a:b].decode())
            except ValueError:
                return None
            part += [t[last:a], b'"@S%d@"' % len(strings)]
            strings.append(t[a:b])
            last = b
    s = b''.join(part + [t[last:]]).decode()
    s = s[1:] if s[:1] == '\ufeff' else s
    dec = json.JSONDecoder(parse_float=lambda x: '@N' + x + '@', parse_int=lambda x: '@N' + x + '@', parse_constant=bad_const)
    out, i = [], 0
    while True:
        while i < len(s) and s[i] in ' \t\r\n':
            i += 1
        if i == len(s):
            break
        try:
            v, j = dec.raw_decode(s, i)
        except ValueError:
            return None
        if s[i] not in '{["' and j < len(s) and ord(s[j]) in WORDISH:
            return None
        i = j
        x = json.dumps(v, indent=2, ensure_ascii=False) + '\n'
        out.append(re.sub(r'(?m)^ {81,}', ' ' * 80, x))
    x = re.sub(r'"@N([^@]*)@"', r'\1', ''.join(out)).encode()
    return re.sub(rb'"@S(\d+)@"', lambda m: strings[int(m[1])], x)


# ---- the routines, with guard pages
libc = ctypes.CDLL(None, use_errno=True)
libc.mmap.restype = ctypes.c_void_p
libc.mmap.argtypes = [ctypes.c_void_p, ctypes.c_size_t, ctypes.c_int, ctypes.c_int, ctypes.c_int, ctypes.c_long]
libc.mprotect.argtypes = [ctypes.c_void_p, ctypes.c_size_t, ctypes.c_int]
PAGE = mmap.PAGESIZE


def region(n):
    """n bytes that end at an unmapped page -> address of that page"""
    n = (n + 2 * PAGE - 1) // PAGE * PAGE
    p = libc.mmap(None, n + PAGE, 3, 0x1042, -1, 0)
    assert p and p != 2 ** 64 - 1
    assert libc.mprotect(p + n, PAGE, 0) == 0
    return p + n


class Lib:
    def __init__(self, cap):
        so = os.path.join(OUT, 'test_json%d.dylib' % os.getpid())
        subprocess.run(['clang', '-dynamiclib', '-arch', 'arm64', '-mcpu=apple-m4', '-I', HERE, os.path.join(HERE, 'json.s'),
                        os.path.join(HERE, 'rt.s'), '-o', so], check=True)
        self.l = ctypes.CDLL(so)
        os.remove(so)
        for f in (self.l.j_scan, self.l.j_tidy):
            f.restype = ctypes.c_int64
        self.cap = cap
        self.text = region(cap + 64)
        self.cls = region(cap + 64)
        self.big = region(160 * cap + (1 << 20))
        self.scr = region(64 * cap + (1 << 20))
        ctypes.memset(self.big - 200000, 0xAA, 200000)

    def arena(self, end, size):
        a = (ctypes.c_uint64 * 3)(*[(end - size) & ~15] * 2, end)
        if size < 3 << 20:                              # not zero at the call
            ctypes.memset(a[0], 0xAA, min(size, 4096))
        return a

    def put(self, t):
        n = len(t)
        p = self.text - n - 64
        ctypes.memset(self.text - 64, 0, 64)
        ctypes.memmove(p, t, n)
        return p

    def scan(self, t):
        n = len(t)
        p, c = self.put(t), self.cls - n - 64
        ctypes.memset(c, 0, n + 64)
        toc, scr = self.arena(self.big, 160 * n + (1 << 20)), self.arena(self.scr, 64 * n + (1 << 20))
        t0 = time.perf_counter()
        r = self.l.j_scan(ctypes.c_void_p(p), ctypes.c_size_t(n), ctypes.c_void_p(c), toc, scr)
        self.t = time.perf_counter() - t0
        assert scr[1] - scr[0] <= n + 64
        return r, ctypes.string_at(c, n), ctypes.string_at(toc[0], toc[1] - toc[0])

    def tidy(self, t):
        n = len(t)
        p = self.put(t)
        out, scr = self.arena(self.big, 160 * n + (1 << 20)), self.arena(self.scr, 64 * n + (1 << 20))
        t0 = time.perf_counter()
        r = self.l.j_tidy(ctypes.c_void_p(p), ctypes.c_size_t(n), out, scr)
        self.t = time.perf_counter() - t0
        assert out[1] - out[0] <= 82 * n
        return r, ctypes.string_at(out[0], out[1] - out[0])


# ---- random input
R = random.Random(SEED)
CHARS = list('abc xyz0189/*:,{}[]') + ['é', '漢', '😀', '\x7f', '\u2028', '\\n', '\\"', '\\\\', '\\/', '\\u00e9', '\\ud800', '\\uDFFF', '\\t']
NUMS = ['0', '-0', '1', '-12', '123456789012345678901234567890', '0.5', '1.25', '-1e5', '1E+10', '2.5e-3', '0e0', '9' * 15, '9' * 16, '9' * 17,
        '1.' + '3' * 16, '-122.41941550000001']
BAD = ['-', '01', '1.', '1e+', '1e', '.5', '+1', '--1', '0x1f', 'tru', 'truex', 'nul', 'fals', 'falsee', 'NaN', 'Infinity', '-Infinity', 'True', 'nope',
       '1.2.3', '1-2', '"', "'a'", '\\', '\\u', '\\u12', '\\x', '"\\u12G4"', '"\\é"', '"a\tb"', '"a\x00b"', '"a\x01"', '\x00', '\x0b', '\x1f', '\ufeff', '$', 'é', '😀',
       '//', '/*', '*/', '/', '/**/', '// c\n', '/* a\n * é */', '/*/', '"a\n', '"abc\\"', ',', ',,', ':', '::', '{', '}', '[', ']', '{}', '[]', '{]', '[}', '\n', '\t', ' ',
       '"k":', '"k" :[', '"k":{', '"\t\t":[', '\r', 'a' * 20, '"' + 'q' * 14 + '"', '"' + 'q' * 15 + '"', '"' + 'q' * 16 + '"', '"' + 'q' * 40 + '"']


def rstr():
    return '"' + ''.join(R.choice(CHARS) for _ in range(R.choice((0, 1, 3, 8, 13, 14, 15, 16, 17, 30, 70)))) + '"'


def ws():
    return R.choice(('', '', '', ' ', '\n', '\t', ' \r\n', '\n' + ' ' * R.randrange(40)))


def value(d):
    k = R.randrange(10)
    if d <= 0 or k < 5:
        return R.choice((rstr(), R.choice(NUMS), str(R.randrange(10 ** R.randrange(1, 20))), 'true', 'false', 'null'))
    n = R.choice((0, 1, 2, 3, 5))
    if k < 8:
        return '{' + ws() + (ws() + ',' + ws()).join(rstr() + ws() + ':' + ws() + value(d - 1) for _ in range(n)) + ws() + '}'
    return '[' + ws() + (ws() + ',' + ws()).join(value(d - 1) for _ in range(n)) + ws() + ']'


def make():
    k = R.randrange(10)
    if k == 0:
        return ''.join(R.choice(BAD) for _ in range(R.randrange(1, 30)))
    if k == 1:
        return ''.join(R.choice('{}[]:,"\\ \nat1-0.eu/*') for _ in range(R.randrange(60)))
    if k == 2:
        d = R.randrange(30, 60)
        return ''.join(R.choice(('[', '{"k":', '[1,')) for _ in range(d)) + R.choice(('', '1', '[]', '"x"')) + ''.join(R.choice('}]') for _ in range(d))
    s = R.choice(('', '', '', '\ufeff')) + ws() + ws().join(value(R.randrange(6)) for _ in range(R.choice((1, 1, 1, 2, 5)))) + ws()
    if k == 3:
        return s[:R.randrange(len(s) + 1)]
    if k > 6:
        for _ in range(R.choice((1, 1, 2, 5))):
            i = R.randrange(len(s) + 1)
            s = s[:i] + R.choice(BAD + ['']) + s[i + R.choice((0, 0, 1, 2)):]
    return s


def nest(d):
    """correctly closed nest, mixed kinds, deeper than the 40 levels of indent"""
    o, c = '', ''
    for _ in range(d):
        a, b = R.choice((('[', ']'), ('{"k":', '}'), ('[1,', ']'), ('[', ',2]')))
        o += a
        c = b + c
    return o + '0' + c


COUNT = [0, 0, 0]


def check(lib, t):
    e, cls, toc, toks = scan(t)
    got = lib.scan(t)
    for what, a, b in zip(('error', 'classes', 'outline'), (e, cls, toc), got):
        if a != b:
            fail(t, 'scan ' + what, a, b)
    r, out = lib.tidy(t)
    comment = next((a for k, a, b in toks if k == '/'), None)
    if comment is None:
        want = tidy(t, toks)
        if (want is None) != (e >= 0):
            fail(t, 'model against json', want, e)
        if r != e:
            fail(t, 'tidy error', e, r)
        if r < 0 and out != want:
            fail(t, 'tidy text', want, out)
        COUNT[1] += r < 0
    elif r < 0:
        fail(t, 'tidy took a comment', '', out)
    else:                                               # the first comment or an error before it
        i = min(x for x in (t.find(b'/*'), t.find(b'//')) if x >= 0) if e < 0 else None
        if i is not None and t[r:r + 1] != b'/':
            fail(t, 'tidy offset at a comment', 'a slash', r)
    COUNT[0] += 1
    return e, cls, toc, out


def fail(t, what, a, b):
    if isinstance(a, bytes) and isinstance(b, bytes):
        i = next((i for i, (x, y) in enumerate(zip(a, b)) if x != y), min(len(a), len(b)))
        a, b = ('at %d: ' % i, a[max(0, i - 20):i + 40]), ('at %d: ' % i, b[max(0, i - 20):i + 40])
    print('FAIL', what, '\n text', t[:600], '\n want', a, '\n got ', b)
    sys.exit(1)


def cli(cmd, path):
    return subprocess.run([BIN, cmd, path], capture_output=True, timeout=60)


def check_cli(t, want):
    p = CASE
    with open(p, 'wb') as f:
        f.write(t)
    e, cls, toc, out = want
    marks, i = [], 0
    for m in re.finditer(rb'(?s)(.)\1*', cls):
        if m[1] != b'\0':
            marks.append('%d\t%d\t%s\n' % (m.start(), m.end(), NAMES[m[1][0]]))
    for cmd, w in (('marks', ''.join(marks).encode()), ('outline', toc)):
        r = cli(cmd, p)
        if r.returncode or r.stdout != w:
            fail(t, 'command ' + cmd, w, r.stdout)
    r = cli('tidy', p)
    good = r.returncode == 0
    if good != (e < 0 and COMMENT not in cls) or good and r.stdout != out:
        fail(t, 'command tidy', out, r.stdout)
    COUNT[2] += 1


def main():
    lib = Lib(1 << 16)
    fixed = [b'', b' \n', b'\xef\xbb\xbf', b'\xef\xbb\xbf ', b'1\n2\n{"a":1}\n', b'{"a":1,}', b'[1,]', b'1' * 50000, b'"' + b'a' * 50000,
             b'\n'.join([b'{"a":{"b":{"c":{"d":{}}}}}'] * 50), b'{' + b','.join(b'"k%d":1\n' % i for i in range(5200)) + b'}',
             b'{"a\\"', b'{"a\\', b'{:[1]}', b'{"a":{"b"::[1]}}', b'[{"a":{"b":[{"c":{}}]}}]'] + [x.encode() for x in BAD]
    for n in range(70):                                 # each special byte at each place of a vector
        for x in ('', '\\n', '\\u00e9', '\\u00', '\\q', '\x01', '\n', '\x00', '"', 'é', '\t'):
            fixed.append((' ' * (n % 7) + '{"' + 'a' * n + x + 'b' * (n % 5) + '":"' + 'c' * n + x + '"}').encode())
        fixed += [b'9' * n, b'-' + b'9' * n + b'.' + b'1' * n, b'/*' + b'*' * n + b'/', b'//' + b'x' * n + b'\n1', b' ' * n + b'1', b'[' * n + b']' * n]
    for t in fixed:
        check(lib, t)
    end = time.time() + SECONDS
    while time.time() < end:
        t = (nest(R.randrange(100)) if R.random() < .05 else make()).encode()
        check(lib, t)
        if COUNT[0] % 400 == 0:
            t = t.replace(b'\r', b'')                    # medit turns CR into LF before the scan
            check_cli(t, check(lib, t))
    for t in fixed[:40]:
        check_cli(t, check(lib, t))
    print('ok: %d texts, %d of them tidy, %d through the command line, seed %d' % (*COUNT, SEED))
    hostile()


def hostile():
    M = 10_000_000
    big = Lib(12_000_000)
    rows = [                                            # name, text, scan error, tidy error (None: the same)
        ('[ x 10M', b'[' * M, M, None),
        ('[ x 5M ] x 5M', b'[' * (M // 2) + b']' * (M // 2), -1, None),
        ('{"a": x 2M', b'{"a":' * (M // 5), M, None),
        ('[ x 5M } x 5M', b'[' * (M // 2) + b'}' * (M // 2), M // 2, None),
        ('] x 10M', b']' * M, 0, None),
        ('string without end', b'"' + b'a' * M, M + 1, None),
        ('key without end', b'{"' + b'a' * M, M + 2, None),
        ('key of tabs', b'{"' + b'\t' * M + b'":1}', 2, None),
        ('backslashes', b'"' + b'\\' * M, M + 1, None),
        ('backslashes, bare', b'\\' * M, 0, None),
        ('quotes', b'"' * M, -1, None),
        ('commas', b',' * M, 0, None),
        ('[ then commas', b'[' + b',' * M, 1, None),
        ('colons', b'{' + b':' * M, 1, None),
        ('lone surrogates', b'"' + b'\\ud800' * (M // 6) + b'"', -1, None),
        ('\\u cut', b'"' + b'\\u12' * (M // 4) + b'"', 5, None),
        ('control bytes', b'"' + b'\x01' * M + b'"', 1, None),
        ('NUL', b'\0' * M, 0, None),
        ('NUL in a string', b'"' + b'\0' * M, 1, None),
        ('NUL in a comment', b'/*' + b'\0' * M + b'*/', -1, 0),
        ('digits', b'9' * M, -1, None),
        ('letters', b'a' * M, 0, None),
        ('minus', b'-' * M, 1, None),
        ('1 per line', b'1\n' * (M // 2), -1, None),
        ('{} x 5M', b'{}' * (M // 2), -1, None),
        ('/*', b'/*' + b'* ' * (M // 2), M + 2, 0),
        ('/**/', b'/**/' * (M // 4), -1, 0),
        ('/ ', b'/ ' * (M // 2), 0, None),
        ('// lines', b'//\n' * (M // 3), -1, 0),
        ('blanks', b' ' * M, -1, None),
        ('LF', b'\n' * M, -1, None),
        ('flat keys', b'{' + b','.join([b'"a":1'] * (M // 6)) + b'}', -1, None),
        ('keys of objects', b'{"x":{' + b',\n'.join([b'"a":[]'] * (M // 9)) + b'}}', -1, None),
        ('open strings', b'"\n' * (M // 2), 1, None),
    ]
    worst = 0
    for name, t, e, te in rows:
        r = big.scan(t)[0]
        a = big.t
        q = big.tidy(t)[0]
        b = big.t
        worst = max(worst, a, b)
        if r != e or q != (e if te is None else te):
            fail(t[:60], 'hostile ' + name, (e, te), (r, q))
        if a > 1.5 or b > 1.5:                          # ordinary speed is 0.01 s, first touch of 820 MB is most of the slowest
            fail(t[:60], 'hostile %s is slow' % name, '1.5 s', (a, b))
        if '-v' in sys.argv:
            print('%-22s scan %7.1f ms  tidy %7.1f ms' % (name, a * 1e3, b * 1e3))
    print('ok: %d hostile texts of 10 MB, slowest %.0f ms' % (len(rows), worst * 1e3))


try:
    main()
finally:
    if os.path.exists(CASE):
        os.remove(CASE)
