#!/usr/bin/env python3
"""Test of markup.s: python3 test_markup.py [BIN] [SECONDS] [SEED]      (Python 3 stdlib, clang)

Three oracles, none made from the assembly:
  1. a slow model of FORMATS.md in this file (regular expressions): colours, outline, first error, tidy text
  2. expat: the same verdict "well formed" for XML, and the same events before and after tidy (blank text apart)
  3. html.parser: the same places of tags, comments and declarations for HTML
markup.s and rt.s are built as a library and called in this process, with the text right before an unmapped page (64 zero
bytes between) and with small arenas, so that a read or write too far, or an arena over its limit, ends the test.
BIN (default bin/medit) then gives the same bytes for a few files.

Where expat and the contract differ, by design (the generator stays away from these):
  expat also refuses control bytes and other bytes that no name may hold, names that start with a digit, "-" or ".",
  &#0; and other numbers that are no character, unknown entities, wrong DTD rules, a wrong `<?xml ...?>` line.
Where html.parser and WHATWG differ (not compared): `<x/>` starts no raw text there; text at the end of a cut tag;
  `<![CDATA[`; NUL bytes; `<script><!-- <script></script>`, where html.parser stops too early.
"""
import ctypes, os, random, re, subprocess, sys, tempfile, time
from html.parser import HTMLParser
from xml.parsers import expat

HERE = os.path.dirname(os.path.abspath(__file__))
BIN = sys.argv[1] if len(sys.argv) > 1 else os.path.join(HERE, 'bin', 'medit')
SECONDS = float(sys.argv[2]) if len(sys.argv) > 2 else 20
SEED = int(sys.argv[3]) if len(sys.argv) > 3 else random.SystemRandom().randrange(1 << 32)
NAMES = 'None Punct Key String Number Word Comment Escape Tag Attr Decl Raw Error'.split()
PUNCT, STRING, COMMENT, ESCAPE, TAG, ATTR, DECL, RAW, ERROR = 1, 3, 6, 7, 8, 9, 10, 11, 12

# ------------------------------------------------------------------ the code under test
libc = ctypes.CDLL(None, use_errno=True)
libc.mmap.restype = ctypes.c_void_p
libc.mmap.argtypes = [ctypes.c_void_p, ctypes.c_size_t, ctypes.c_int, ctypes.c_int, ctypes.c_int, ctypes.c_longlong]
libc.mprotect.argtypes = [ctypes.c_void_p, ctypes.c_size_t, ctypes.c_int]
libc.munmap.argtypes = [ctypes.c_void_p, ctypes.c_size_t]
PAGE = 16384


class Arena(ctypes.Structure):
    _fields_ = [('base', ctypes.c_uint64), ('cur', ctypes.c_uint64), ('limit', ctypes.c_uint64)]


class Block:
    """n usable bytes that end at an unmapped page"""
    def __init__(self, n, fill=0):
        self.size = (n + PAGE - 1) // PAGE * PAGE + PAGE
        self.map = libc.mmap(None, self.size, 3, 0x1002, -1, 0)
        assert self.map not in (None, ctypes.c_void_p(-1).value), 'mmap'
        libc.mprotect(self.map + self.size - PAGE, PAGE, 0)
        self.end = self.map + self.size - PAGE
        self.at = self.end - n
        if fill:
            ctypes.memset(self.map, fill, self.size - PAGE)

    def free(self):
        libc.munmap(self.map, self.size)


class Code:
    CAP = 1 << 16

    def __init__(self):
        self.dir = tempfile.TemporaryDirectory()
        lib = os.path.join(self.dir.name, 'markup.dylib')
        subprocess.run(['clang', '-arch', 'arm64', '-mmacosx-version-min=26.0', '-mcpu=apple-m4', '-I', HERE, '-dynamiclib',
                        os.path.join(HERE, 'markup.s'), os.path.join(HERE, 'rt.s'), '-o', lib], check=True)
        self.lib = ctypes.CDLL(lib)
        p = ctypes.c_void_p
        self.lib.x_scan.restype = self.lib.x_tidy.restype = ctypes.c_int64
        self.lib.x_scan.argtypes = [p, p, p, p, p, ctypes.c_int]
        self.lib.x_tidy.argtypes = [p, p, p, p]
        self.small = self.blocks(self.CAP)
        self.peak = {'scan scratch': 0, 'tidy scratch': 0, 'out': 0, 'toc': 0}

    def blocks(self, n):
        mb = 1 << 20
        return n, Block(n + 64), Block(n + 64), Block(64 * n + mb, 0xa5 if n <= self.CAP else 0), \
            Block(160 * n + mb, 0xa5 if n <= self.CAP else 0)

    def call(self, t, what, raw=False):
        """what: 0 XML scan, 1 HTML scan, 2 tidy -> (result, classes, outline) or (result, tidy text)"""
        n = len(t)
        own = None if n <= self.CAP else self.blocks(n)
        cap, text, cls, scr, out = own or self.small
        at = text.end - 64 - n
        ctypes.memset(text.end - 64, 0, 64)
        ctypes.memmove(at, t, n)
        # the limits of FORMATS.md, plus 1 MB
        sa = Arena(scr.end - 64 * n - (1 << 20) & ~15, 0, scr.end)
        oa = Arena(out.end - 160 * n - (1 << 20), 0, out.end)
        sa.cur, oa.cur = sa.base, oa.base
        t0 = time.perf_counter()
        if what == 2:
            r = self.lib.x_tidy(at, n, ctypes.byref(oa), ctypes.byref(sa))
        else:
            c = cls.end - 64 - n
            ctypes.memset(c, 0, n + 64)
            r = self.lib.x_scan(at, n, c, ctypes.byref(oa), ctypes.byref(sa), what)
        self.time = time.perf_counter() - t0
        used = oa.cur - oa.base
        if n >= 100000:
            k = 'tidy scratch' if what == 2 else 'scan scratch'
            self.peak[k] = max(self.peak[k], (sa.cur - sa.base) / n)
            k = 'out' if what == 2 else 'toc'
            self.peak[k] = max(self.peak[k], used / n)
        o = ctypes.string_at(oa.base, used)
        assert ctypes.string_at(at, n) == t and ctypes.string_at(text.end - 64, 64) == bytes(64), 'text was changed'
        res = (r, o) if what == 2 else (r, ctypes.string_at(c, n), o)
        if own:
            for b in own[1:]:
                b.free()
        return res


# ------------------------------------------------------------------ the model
BLANK = b' \t\n\r'
XSTOP = rb'\0\t\n\r "&\'/<=>'
XNAME = re.compile(rb'[^' + XSTOP + rb']+')
XREF = re.compile(rb'&(?:#[0-9]+|#x[0-9A-Fa-f]+|[^#;' + XSTOP + rb'][^;' + XSTOP + rb']*);')
XBL = re.compile(rb'[ \t\n\r]*')


class Marks:
    def __init__(self, t):
        self.t, self.c = t, bytearray(len(t))

    def put(self, a, b, k):
        b = min(b, len(self.t))
        self.c[a:b] = bytes([k]) * (b - a)

    def first(self):
        return self.c.find(ERROR)


def line(t, at):
    return t.count(b'\n', 0, at) + 1


def toc_line(level, a, b, ln, title):
    return b'%d\t%d\t%d\t%d\t%s\n' % (level, a, b, ln, title.replace(b'\t', b' ').replace(b'\n', b' '))


def xml_model(t):
    """-> classes, outline, has a root"""
    m, n, put = Marks(t), len(t), None
    put = m.put
    toc, stack = [], []
    root = typed = False
    p = start = 3 if t.startswith(b'\xef\xbb\xbf') else 0

    def text(a, b):
        s = t[a:b]
        for x in re.finditer(rb'\]\]>', s):
            put(a + x.start(), a + x.end(), ERROR)
        if not stack and s.strip(BLANK):
            a += len(s) - len(s.lstrip(BLANK))
            for x in re.finditer(rb'[^>]*[^> \t\n\r]|>', t[a:a + len(s.strip(BLANK))]):   # '>' parts the text
                g = x.group()
                put(a + x.start() + len(g) - len(g.lstrip(BLANK)), a + x.end(), ERROR)

    while p < n:
        c = t[p:p + 1]
        if c == b'&':
            r = XREF.match(t, p)
            e = r.end() if r else p + 1
            put(p, e, ESCAPE if r and stack else ERROR)
            p = e
        elif c != b'<':
            e = re.compile(rb'[<&]').search(t, p)
            e = e.start() if e else n
            text(p, e)
            p = e
        elif t.startswith(b'<!--', p):
            d = t.find(b'--', p + 4)
            e = t.find(b'-->', p + 4)
            put(p, n if e < 0 else e + 3, COMMENT)
            if e < 0:
                put(p, p + 4, ERROR)
                p = n
            else:
                if d != e:
                    put(d, d + 2, ERROR)
                p = e + 3
        elif t.startswith(b'<![CDATA[', p):
            e = t.find(b']]>', p + 9)
            put(p, n if e < 0 else e + 3, RAW)
            if e < 0 or not stack:
                put(p, p + 9, ERROR)
            p = n if e < 0 else e + 3
        elif t.startswith(b'<!DOCTYPE', p):
            e, r = doctype(t, p + 9)
            put(p, e, DECL)
            if not r or stack or root or typed:
                put(p, p + 2, ERROR)
            if not (stack or root or typed):
                typed = True
            p = e
        elif t.startswith(b'<?', p):
            e = t.find(b'?>', p + 2)
            put(p, n if e < 0 else e + 2, DECL)
            r = re.compile(rb'([^?' + XSTOP + rb'\x01-\x1f]+)(?:[ \t\n\r]|\?>)').match(t, p + 2)
            if e < 0 or not r or r[1].lower() == b'xml' and (r[1] != b'xml' or p != start):
                put(p, p + 2, ERROR)
            p = n if e < 0 else e + 2
        elif t.startswith(b'</', p):
            r = XNAME.match(t, p + 2)
            if not r:
                put(p, p + 2, ERROR)
                p += 2
                continue
            put(p, p + 2, PUNCT)
            names = [t[a:b] for a, b in stack]
            hit = len(names) - 1 - names[::-1].index(r[0]) if r[0] in names else -1
            put(r.start(), r.end(), ERROR if hit < 0 else TAG)
            q = XBL.match(t, r.end()).end()
            e = re.compile(rb'[<>]').search(t, q)
            e = e.start() if e else n
            put(q, e, ERROR)
            if t[e:e + 1] == b'>':
                put(e, e + 1, PUNCT)
                e += 1
            else:
                put(p, p + 1, ERROR)
            if hit >= 0:
                for a, b in stack[hit + 1:]:
                    put(a, b, ERROR)
                del stack[hit:]
            p = e
        elif t.startswith(b'<!', p):
            put(p, p + 2, ERROR)
            p += 2
        elif not XNAME.match(t, p + 1):
            put(p, p + 1, ERROR)
            p += 1
        else:
            name = XNAME.match(t, p + 1)
            put(p, p + 1, PUNCT)
            put(name.start(), name.end(), TAG)
            q, seen, ident, called, empty = name.end(), set(), b'', b'', False
            while True:
                b = XBL.match(t, q).end()
                if b >= n or t[b:b + 1] == b'<':
                    put(p, p + 1, ERROR)
                    q = b
                    break
                if t[b:b + 1] == b'>':
                    put(b, b + 1, PUNCT)
                    q = b + 1
                    break
                if t[b:b + 2] == b'/>':
                    put(b, b + 2, PUNCT)
                    q, empty = b + 2, True
                    break
                a = XNAME.match(t, b)
                if not a:
                    put(b, b + 1, ERROR)
                    q = b + 1
                    continue
                eq = XBL.match(t, a.end()).end()
                if t[eq:eq + 1] != b'=':
                    put(b, a.end(), ERROR)
                    q = a.end()
                    continue
                put(b, a.end(), ERROR if b == q else ATTR)
                v = XBL.match(t, eq + 1).end()
                if t[v:v + 1] not in (b'"', b"'"):
                    put(eq, eq + 1, ERROR)
                    q = eq + 1
                    continue
                put(eq, eq + 1, PUNCT)
                e = re.compile(rb'[<' + t[v:v + 1] + rb']').search(t, v + 1)
                whole = e and e[0] != b'<'
                e = e.start() if e else n
                put(v, e + 1 if whole else e, STRING)
                w = v + 1
                while (w := t.find(b'&', w, e)) >= 0:
                    r = XREF.match(t, w)
                    put(w, r.end() if r else w + 1, ESCAPE if r else ERROR)
                    w = r.end() if r else w + 1
                if not whole:
                    put(v, v + 1, ERROR)
                    q = e
                    continue
                if a[0] in seen:
                    put(b, a.end(), ERROR)
                seen.add(a[0])
                if a[0] == b'id':
                    ident = ident or t[v + 1:e]
                if a[0] == b'name':
                    called = called or t[v + 1:e]
                q = e + 1
            if not stack:
                if root:
                    put(name.start(), name.end(), ERROR)
                root = True
            if len(stack) < 3 and len(toc) < 5000:
                x = ident or called
                toc.append(toc_line(len(stack) + 1, p, q, line(t, p), name[0] + (b' ' + x if x else b'')))
            if not empty:
                stack.append(name.span())
            p = q
    for a, b in stack:
        put(a, b, ERROR)
    return m, b''.join(toc), root


def doctype(t, p):
    """-> its end, whole; without its '>' it stops at a '<' outside of quotes and of the subset, or at the end"""
    sub, n = False, len(t)
    while p < n:
        c = t[p:p + 1]
        if c in (b'"', b"'"):
            p = t.find(c, p + 1)
            if p < 0:
                return n, False
        elif c == b'<':
            if not sub:
                return p, False
            for a, b in ((b'<!--', b'-->'), (b'<?', b'?>')):
                if t.startswith(a, p):
                    p = t.find(b, p + len(a))
                    if p < 0:
                        return n, False
                    p += len(b) - 1
        elif c == b'[':
            sub = True
        elif c == b']':
            sub = False
        elif c == b'>' and not sub:
            return p + 1, True
        p += 1
    return n, False


def xml_tidy(t):
    """tidy text of a well-formed text"""
    tok = re.compile(rb'''<!--.*?-->|<!\[CDATA\[.*?\]\]>|<\?.*?\?>|<!DOCTYPE|</[^>]*>|<(?:[^"'>]|"[^"]*"|'[^']*')*>|[^<]+''', re.S)
    if t.startswith(b'\xef\xbb\xbf'):
        t = t[3:]
    top = [None, None, [], False, 0]                    # start tag, end tag, children, keep, from
    stack, p = [top], 0
    while p < len(t):
        x = tok.match(t, p)
        s, e = x[0], x.end()
        if s == b'<!DOCTYPE':
            e = doctype(t, p + 9)[0]
            stack[-1][2].append(t[p:e])
        elif s.startswith(b'</'):
            node = stack.pop()
            node[1] = s
            node.append(t[node[4]:e])
        elif s.startswith((b'<!--', b'<?')):
            stack[-1][2].append(s)
        elif s.startswith(b'<!['):
            stack[-1][3] = True
        elif s.startswith(b'<'):
            if s.endswith(b'/>'):
                stack[-1][2].append(s)
            else:
                node = [s, None, [], bool(re.search(rb'''[ \t\n\r]xml:space[ \t\n\r]*=[ \t\n\r]*(["'])preserve\1''', re.sub(
                    rb'''=[ \t\n\r]*("[^"]*"|'[^']*')''', lambda y: y[0] if y[0].strip(b'= \t\n\r')[1:-1] == b'preserve' else b'=""', s))), p]
                stack[-1][2].append(node)
                stack.append(node)
        elif s.strip(BLANK):
            stack[-1][3] = True
        p = e
    out, todo = [], [(x, 0) for x in reversed(top[2])]
    while todo:
        x, d = todo.pop()
        ind = b'  ' * min(d, 40)
        if isinstance(x, bytes):
            out.append(ind + x + b'\n')
        elif x[3] or not x[2]:
            out.append(ind + x[5] + b'\n')
        else:
            out.append(ind + x[0] + b'\n')
            todo.append((x[1], d))
            todo += [(y, d + 1) for y in reversed(x[2])]
    return b''.join(out)


HBL = rb' \t\n\f\r'
HREF = re.compile(rb'&(?:#[0-9]+|#[xX][0-9A-Fa-f]+|[0-9A-Za-z]+);')
HB = re.compile(rb'[' + HBL + rb']*')


def html_model(t):
    m, n = Marks(t), len(t)
    put, toc = m.put, []
    p = 3 if t.startswith(b'\xef\xbb\xbf') else 0
    head = None                                         # level, from, pieces of text
    m.tags = []

    def refs(a, b):
        while (a := t.find(b'&', a, b)) >= 0:
            r = HREF.match(t, a, b)
            if r:
                put(a, r.end(), ESCAPE)
            a = r.end() if r else a + 1

    def close(at):
        nonlocal head
        if head:
            s = re.sub(rb'[' + HBL + rb']+', b' ', b''.join(head[2])).strip(b' ')
            if s and len(toc) < 5000:
                toc.append(toc_line(head[0], head[1], at, line(t, head[1]), s))
        head = None

    while p < n:
        if t[p:p + 1] != b'<':
            e = t.find(b'<', p)
            e = n if e < 0 else e
            refs(p, e)
            if head:
                head[2].append(t[p:e])
            p = e
            continue
        tag = re.compile(rb'<(/?)([A-Za-z][^' + HBL + rb'/>]*)').match(t, p)
        if tag:
            put(p, tag.start(2), PUNCT)
            put(tag.start(2), tag.end(), TAG)
            q, done = tag.end(), False
            while True:
                q = HB.match(t, q).end()
                if q >= n:
                    break
                if t[q:q + 1] == b'>' or t[q:q + 2] == b'/>':
                    e = q + 1 if t[q:q + 1] == b'>' else q + 2
                    put(q, e, PUNCT)
                    q, done = e, True
                    break
                if t[q:q + 1] == b'/':
                    put(q, q + 1, ERROR)
                    q += 1
                    continue
                a = re.compile(rb'[^' + HBL + rb'/>][^' + HBL + rb'/>=]*').match(t, q)
                put(q, a.end(), ATTR)
                eq = HB.match(t, a.end()).end()
                q = a.end()
                if t[eq:eq + 1] != b'=':
                    continue
                put(eq, eq + 1, PUNCT)
                v = HB.match(t, eq + 1).end()
                q = v
                k = t[v:v + 1]
                if k == b'>':
                    put(eq, eq + 1, ERROR)
                elif k in (b'"', b"'"):
                    e = t.find(k, v + 1)
                    put(v, n if e < 0 else e + 1, STRING)
                    refs(v, n if e < 0 else e)
                    if e < 0:
                        put(v, v + 1, ERROR)
                    q = n if e < 0 else e + 1
                elif k:
                    e = re.compile(rb'[^' + HBL + rb'>]*').match(t, v).end()
                    put(v, e, STRING)
                    refs(v, e)
                    q = e
            if not done:
                put(p, p + 1, ERROR)
                p = n
                continue
            name, end = tag[2].lower(), bool(tag[1])
            m.tags.append(('/' if end else '') + name.decode('utf8', 'replace') + ' %d' % p)
            h = re.fullmatch(rb'h([1-6])', name)
            if h and end:
                if head and head[0] == int(h[1]):
                    close(q)
            elif h:
                close(p)
                head = (int(h[1]), p, [])
            elif not end and name in (b'script', b'style', b'textarea', b'title'):
                e = raw_end(t, q, name)
                put(q, e, RAW)
                if name in (b'textarea', b'title'):
                    refs(q, e)
                q = e
            p = q
            continue
        c = re.compile(rb'<!--(?:-?>|.*?--!?>)', re.S).match(t, p)
        if t.startswith(b'<!--', p):
            put(p, c.end() if c else n, COMMENT)
            if not c:
                put(p, p + 4, ERROR)
            else:
                m.tags.append('! %d' % p)
            p = c.end() if c else n
        elif t.startswith(b'</>', p):
            put(p, p + 3, ERROR)
            p += 3
        elif t[p + 1:p + 2] in (b'!', b'?') or t[p + 1:p + 2] == b'/' and p + 2 < n:
            e = t.find(b'>', p + 2)
            decl = t[p + 1:p + 2] == b'?' or t[p:p + 9].lower() == b'<!doctype'
            put(p, n if e < 0 else e + 1, DECL if decl else COMMENT)
            if e < 0:
                put(p, p + 2, ERROR)
            p = n if e < 0 else e + 1
        else:                                           # text
            e = p + (2 if t[p + 1:p + 2] == b'/' else 1)
            put(p, e, ERROR)
            if head:
                head[2].append(t[p:e])
            p = e
    close(n)
    return m, b''.join(toc)


def raw_end(t, p, name):
    """WHATWG: where the raw text from p ends; for script with its "escaped" states"""
    end = re.compile(rb'</' + name + rb'(?=[' + HBL + rb'/>])', re.I)
    if name != b'script':
        e = end.search(t, p)
        return e.start() if e else len(t)
    step = re.compile(rb'(?P<end></script(?=[ \t\n\f\r/>]))|(?P<open><!--)|(?P<start><script(?=[ \t\n\f\r/>]))|(?P<shut>-->)', re.I)
    state = 0
    while x := step.search(t, p):
        p = x.end()
        k = x.lastgroup
        if k == 'end':
            if state < 2:
                return x.start()
            state = 1
        elif k == 'open' and state == 0:
            state = 1
            p -= 2                                      # "<!-->" is whole
        elif k == 'start' and state == 1:
            state = 2
        elif k == 'shut':
            state = 0
        elif k == 'open':
            p -= 2
    return len(t)


# ------------------------------------------------------------------ expat and html.parser
def events(t):
    """events of expat with joined text, or None if not well formed"""
    ev, txt = [], []

    def flush():
        if txt:
            ev.append(('text', ''.join(txt)))
            txt.clear()

    def on(kind):
        def f(*a):
            flush()
            ev.append((kind,) + tuple(tuple(x) if isinstance(x, list) else x for x in a))
        return f
    x = expat.ParserCreate()
    x.ordered_attributes = True
    x.buffer_text = True
    x.StartElementHandler, x.EndElementHandler = on('start'), on('end')
    x.CommentHandler, x.ProcessingInstructionHandler = on('comment'), on('pi')
    x.StartDoctypeDeclHandler, x.XmlDeclHandler = on('doctype'), on('xml')
    x.StartCdataSectionHandler, x.EndCdataSectionHandler = on('cdata'), on('/cdata')
    x.CharacterDataHandler = txt.append
    x.SkippedEntityHandler = on('entity')
    try:
        x.Parse(t, True)
    except (expat.ExpatError, LookupError):
        return None
    flush()
    return ev


def no_blank(ev):
    return [e for e in ev if e[0] != 'text' or e[1].strip(' \t\n\r')]


class Html(HTMLParser):
    def __init__(self, t):
        super().__init__(convert_charrefs=False)
        self.ev, self.t = [], t
        self.starts = [0]
        for x in re.finditer('\n', t):
            self.starts.append(x.end())
        self.feed(t)
        self.close()

    def at(self):
        a, b = self.getpos()
        return len(self.t[:self.starts[a - 1] + b].encode())

    def handle_starttag(self, tag, attrs):
        self.ev.append('%s %d' % (tag, self.at()))

    def handle_endtag(self, tag):
        self.ev.append('/%s %d' % (tag, self.at()))

    def handle_startendtag(self, tag, attrs):
        self.ev.append('%s %d' % (tag, self.at()))

    def handle_comment(self, data):
        if self.t.encode().startswith(b'<!--', self.at()):
            self.ev.append('! %d' % self.at())


# ------------------------------------------------------------------ input
R = random.Random(SEED)
WORDS = ['a', 'b', 'ab', 'item', 'n:x', 'é', 'abcdefgh', 'abcdefghi', 'abcdefghj', 'a-very-long-element-name-1', 'a-very-long-element-name-2',
         'id', 'name', 'xml:space', 'x' * 40]


def good_xml():
    """well formed for expat too"""
    ws = lambda: R.choice(['', '', '', ' ', '\n  ', '\t', '\r\n', ' ' * 20])
    ref = lambda: R.choice(['&amp;', '&lt;', '&#10;', '&#xE9;', '&quot;'])

    def text():
        return ''.join(R.choice(['x', 'word ', 'é', '>', ' ', '\n', '] ', '"', "'", '=', ref(), 'long text ' * 4]) for _ in range(R.randint(1, 4)))

    def attrs():
        s = ''
        ks = R.sample(WORDS, R.choice([0, 0, 1, 1, 2, 3, 5]))
        if R.random() < .02:
            ks = ['k%d' % i for i in range(R.randint(14, 80))]
        for k in ks:
            q = R.choice('"\'')
            v = R.choice(['preserve', 'default']) if k == 'xml:space' else ''.join(
                R.choice(['v', ' ', '>', '/>', 'é', "'" if q == '"' else '"', ref(), 'some longer value ', '\n', '\t']) for _ in range(R.randint(0, 4)))
            s += R.choice([' ', '\n', '  ']) + k + R.choice(['=', '=', ' = ', '=\n']) + q + v + q
        return s

    def misc():
        return R.choice(['<!---->', '<!-- c -->', '<!-- <a> & - -->', '<?pi?>', '<?pi a > b ?>', '<?p-i\n??>'])

    def element(d):
        n = R.choice(WORDS)
        if R.random() < .25:
            return '<' + n + attrs() + ws() + '/>'
        kind = R.random()
        s = '<' + n + attrs() + ws() + '>'
        if d < 7:
            for _ in range(R.choice([0, 1, 1, 2, 3, 5])):
                k = R.random()
                if kind > .3 or k < .5:
                    s += ws() + (element(d + 1) if k < .8 else misc())
                elif k < .9:
                    s += text()
                else:
                    s += '<![CDATA[' + R.choice(['', ']', 'a<b&c', ']]', '>', '\n']) + ']]>'
        return s + ws() + '</' + n + ws() + '>'
    s = R.choice(['', '', '\ufeff']) + R.choice(['', '<?xml version="1.0"?>', "<?xml version='1.0' encoding='UTF-8'?>\n"])
    s += ws() + R.choice(['', misc()]) + ws()
    s += R.choice(['', '', '', '<!DOCTYPE a>', '<!DOCTYPE a SYSTEM "x>y">', '<!DOCTYPE a [<!-- ]> \' " --><!ELEMENT a ANY><!ENTITY e "]>">\n<?q ]> \' ?>] >'])
    deep = R.random() < .05
    if deep:
        k = R.randint(35, 60)
        s += '<d>' * k + element(5) + '</d>' * k
    else:
        s += ws() + element(0)
    return (s + ws() + R.choice(['', misc()]) + ws()).encode()


BITS = ['<', '>', '/', '=', '"', "'", '&', ';', ' ', '\n', '\t', '\r', '-', '--', '!', '?', '[', ']', ']]>', '<!--', '-->', '--!>', '<!-->', '<!--->', '<![CDATA[',
        '<!DOCTYPE', '<!doctype html>', '<?', '?>', '<?xml ', '</', '/>', '</a>', '<a>', '<a', '<b c="', '&amp;', '&#1', '&#x', '&#xaF;', '\0', '\f', 'é', 'a', 'b', 'x',
        '<script>', '</script>', '<SCRIPT ', '</script', '<script', '</scrip', '<style>', '</style>', '<title>', '</title >', '<textarea>', '</textarea/', '<h1>',
        '</h1>', '<H2 id=x>', '</h2>', '<h3', '</h7>', ' id="q"', " name='z\n'", ' a=b', ' xml:space="preserve"', '\ufeff', 'text', '      ', 'longer text here ', '<abcdefgh>',
        '<abcdefghi>', '</abcdefghj>', '</abcdefghi>', ' abcdefghi=""', ' abcdefghj=""']


def soup():
    return ''.join(R.choice(BITS) for _ in range(R.choice([1, 2, 3, 5, 8, 13, 40, 200]))).encode()


def broken(t):
    """1 to 3 small changes"""
    for _ in range(R.randint(1, 3)):
        s = t.decode('utf8')
        a = R.randint(0, len(s))
        k = R.random()
        if k < .4:
            s = s[:a] + R.choice(BITS) + s[a:]
        elif k < .7:
            s = s[:a] + s[a + R.choice([1, 1, 2, 5]):]
        elif k < .85:
            s = s[:a]
        else:
            b = R.randint(0, len(s))
            s = s[:a] + s[b:b + R.randint(1, 30)] + s[a:]
        t = s.encode()
    return t


def good_html():
    s = ''
    for _ in range(R.randint(1, 12)):
        s += R.choice([
            lambda: '<h%d>%s</h%d>' % ((k := R.randint(1, 6)), R.choice(['One', ' a  <b>b</b>\n c ', '<!-- x --> ', 'A &amp; B', 'é\t<br>']), k),
            lambda: '<p class=%s>text %s</p>\n' % (R.choice(['a', '"b c"', "'d>e'", 'x/y', 'a&amp;b']), R.choice(['&copy;', '&nope', 'a & b', '1 < 2'])),
            lambda: '<script>%s</script>' % R.choice(['if (a<b) x();', '"</scrip>"', '<!-- a --> b', '<!-- <script> </script> -->', '&amp;']),
            lambda: '<style>a > b { c: "%s" }</style>' % R.choice(['&amp;', '</p>', '<!--']),
            lambda: '<%s>%s</%s>' % ((k := R.choice(['title', 'textarea'])), R.choice(['a &lt; <b>', '&', '<!-- x -->']), k),
            lambda: '<img src="a.png" alt=\'x > y\' data-long-attribute-name hidden/>',
            lambda: '<!-- c%s-->' % R.choice(['', ' > ', '--', '<p>']),
            lambda: '<!DOCTYPE html>\n', lambda: '<br/>\n', lambda: 'plain text ' * R.randint(1, 5)])()
    return s.encode()


# ------------------------------------------------------------------ checks
class Fail(Exception):
    pass


def runs(c):
    return [(x.start(), x.end(), NAMES[x[0][0]]) for x in re.finditer(rb'([^\0])\1*', bytes(c), re.S)]


def same(what, got, want, t):
    if got != want:
        raise Fail('%s\n  text %r\n  got  %r\n  want %r' % (what, t[:3000], got if len(got) < 3000 else got[:3000], want[:3000]))


count = dict.fromkeys(['xml', 'well formed', 'expat', 'html', 'html.parser'], 0)
ODD = re.compile(rb'[\0-\x08\x0b\x0c\x0e-\x1f]|<!DOCTYPE')
XMLDECL = re.compile(rb'''(?:\xef\xbb\xbf)?<\?xml(?: version=["']1.0["'](?: encoding='UTF-8')?\?>|(?![ \t\r\n?]))''')
NAMESTART = re.compile(rb'(?:</?|<\?|&)(?![a-zA-Z_:!?#/\xc3])|[ \t\r\n"\'/](?=[^= \t\r\n<>"\'&/a-zA-Z_:\xc3])')


def expat_can(t):
    """does the text stay away from what only expat checks? Else only one direction is compared"""
    if ODD.search(t) or b'\xef\xbb\xbf' in t[1:] or re.search(rb'&(?!amp;|lt;|gt;|quot;|apos;|#10;|#xE9;)[^&]*;', t):
        return False
    if t.lstrip(b'\xef\xbb\xbf').startswith(b'<?xml') and not XMLDECL.match(t):
        return False
    bad = re.compile(rb'[^A-Za-z0-9_:.\-\x80-\xff]')
    for x in re.finditer(rb'<(?:\?([^ \t\r\n<>"\'&/=?]+)|/?([^ \t\r\n<>"\'&/=?][^ \t\r\n<>"\'&/=]*))|[ \t\r\n]([^ \t\r\n<>"\'&/=]+)[ \t\r\n]*=', t):
        name = x[1] or x[2] or x[3]
        if x[2] and name.startswith(b'!'):
            continue
        if bad.search(name) or not re.match(rb'[A-Za-z_:\xc3]', name):
            return False
    return True


def check_xml(code, t, must=False):
    r, c, toc = code.call(t, 0)
    m, mtoc, root = xml_model(t)
    same('xml colours', runs(c), runs(m.c), t)
    same('xml outline', toc, mtoc, t)
    same('xml error', [r], [m.first()], t)
    count['xml'] += 1
    r2, out = code.call(t, 2)
    same('tidy result', [r2], [r if r >= 0 else -1 if root else len(t)], t)
    ev = events(t)
    if must:
        same('generator', [ev is not None], [True], t)
    if ev is not None:                                  # expat takes it: so must we
        same('expat: well formed', [r2], [-1], t)
    elif r2 == -1 and expat_can(t):
        same('expat: not well formed', ['well formed'], ['error'], t)
    if r2 == -1:
        count['well formed'] += 1
        same('tidy text', out, xml_tidy(t), t)
        if ev is not None:
            count['expat'] += 1
            same('expat events', no_blank(events(out) or []), no_blank(ev), t)
        r3, again = code.call(out, 2)
        same('tidy twice', again, out, t)


def check_html(code, t):
    r, c, toc = code.call(t, 1)
    m, mtoc = html_model(t)
    same('html colours', runs(c), runs(m.c), t)
    same('html outline', toc, mtoc, t)
    same('html error', [r], [m.first()], t)
    count['html'] += 1
    return m


def check_parser(m, t):
    if b'<!-- <script>' in t:
        return
    count['html.parser'] += 1
    same('html.parser', m.tags, Html(t.decode()).ev, t)


def one(code, i):
    if i % 3 == 0:
        t = good_xml()
        check_xml(code, t, must=True)
        check_html(code, t)
    elif i % 3 == 1:
        t = broken(good_xml()) if R.random() < .7 else soup()
        check_xml(code, t)
        check_html(code, t)
    else:
        t = good_html()
        check_parser(check_html(code, t), t)
        t = broken(t)
        check_html(code, t)
        check_xml(code, t)


CASES = [b'', b' \n', b'\xef\xbb\xbf', b'\xef\xbb\xbf<a/>', b'<', b'</', b'<a', b'<a ', b'<a b', b'<a b=', b'<a b="', b'<a b=""', b'<a b="c" b="d"/>', b'<a><b></a></b>',
         b'<a></b></a>', b'<a>]]></a>', b'<a>x]]&gt;</a>', b'<!DOCTYPE a [<!ENTITY x ">]"> <!-- \' ]> --> <?p " ?>]><a>&x;</a>', b'<!DOCTYPE a', b'<!DOCTYPE a <b/>', b'<a/><b/>',
         b'<a/>x', b'x<a/>', b'<a/><!DOCTYPE a>', b'<a><?xml version="1.0"?></a>', b' <?xml version="1.0"?><a/>', b'<?XML ?><a/>', b'<a><![CDATA[]]]]></a>', b'<![CDATA[]]><a/>',
         b'<a b="x<y">z</a>', b'<a b=c/>', b"<a b='\"'/>", b'<a\0b/>', b'<a>\0</a>', b'\0', b'<!---->', b'<!--->', b'<!-- -- --><a/>', b'<!-- a ---><a/>', b'<a id="" name="n\tm"/>',
         b'<a name="n" id="i"/>', b'<a id="1" id="2"/>', b'<a> <!-- c --> </a>', b'<a>  </a>', b'<a xml:space="preserve"> <b/> </a>', b'<a xml:space="default"> <b/> </a>',
         b'<h1>a</h2>b</h1>', b'<h1>a<h2>b', b'<h1> <b> </b> </h1>', b'<h1>a &amp; <!-- x -->b</H1 >', b'<h1>a < b </ c></h1>', b'<!--!>-->', b'<!---!>-->', b'<!--a--!>b',
         b'<script><!--<script></script>--></script>x', b'<script><!--><script></script>x', b'<script><!--<script></script>x</script>y', b'<script></scrip</SCRIPT\n>', b'<title>&amp;</titl</title>',
         b'<style>&amp;<!--</style>-->', b'</>', b'</ a>', b'<a =b=c d= >', b'<a/b/>', b'<a "b">', b"<a b='>'c>", b'<p a=&amp;b&#1;>', b'<p a=b/>', b'<svg><![CDATA[a>b]]></svg>', b'a & b &# &#x; &#65; &#X41;']


def big(n):
    many = ' '.join('k%d=""' % i for i in range(n // 10))
    deep = 'common-prefix-of-a-very-long-name-' * 8
    names = [deep + '%d' % i for i in range(n // 600)]
    return {
        'open tags': b'<a>' * (n * 3 // 10), 'unfinished tags': b'<a' * (n // 2), 'less-than': b'<' * n, 'comments': b'<!--' * (n // 5), 'comment ends': b'<!-- --' + b'-' * n,
        'open value': b'<a b="' + b'x' * n, 'open values': b'<a b="' * (n // 6), 'ampersands': b'&' * n, 'ampersand names': b'<a>' + b'&abc' * (n // 4),
        'cdata': b'<![CDATA[' * (n // 9), 'cdata in': b'<a>' + b'<![CDATA[]]>' * (n // 12), 'end tags': b'</a>' * (n // 4), 'headings': b'<h1>' * (n // 4), 'headings with text': b'<h1>x' * (n // 5),
        'script': b'<script>' + b'</scrip' * (n // 7), 'script escapes': b'<script>' + b'<!--<script></script>' * (n // 21), 'attributes': b'<a ' + many.encode() + b'/>',
        'attributes twice': b'<a ' + many.encode() + b' ' + many.encode() + b'/>', 'long names': ''.join('<%s>' % x for x in names).encode() + ''.join('</%s>' % x for x in reversed(names)).encode(),
        'long names, wrong order': ''.join('<%s>' % x for x in names).encode() + ''.join('</%s>' % x for x in names).encode(),
        'no such end tag': b'<b>' * (n // 8) + b''.join(b'</c%d>' % i for i in range(n // 12)), 'one name': b'<b>' * (n // 8) + b'</c>' * (n // 8),
        'long attributes': b'<a ' + b' '.join(b'q' * (n // 40) + b'%d=""' % i for i in range(30)) + b'/>',
        'deep': b'<a>' * (n // 7) + b'</a>' * (n // 7), 'NUL': b'\0' * n, 'blanks': b' ' * n, 'blanks in a tag': b'<a' + b' ' * n + b'>', 'right angles': b'>' * n, 'quotes in a tag': b'<a ' + b'"' * n,
        'slashes': b'<a ' + b'/' * n, 'empty values': b'<a>' + b'<b c=""/>' * (n // 9) + b'</a>', 'doctype': b'<!DOCTYPE a [' + b'<!-- \' --><!ENTITY x ">">' * (n // 26) + b']><a/>',
        'processing': b'<?a?>' * (n // 5), 'title': b'<title>' + b'&amp;<' * (n // 6), 'one name of n bytes': b'<' + b'a' * n, 'heading text': b'<h1>' + b'a \n' * (n // 3)}


def main():
    print('seed %d' % SEED)
    code = Code()
    for t in CASES:
        check_xml(code, t)
        check_html(code, t)
        for i in range(len(t)):
            check_xml(code, t[:i])
            check_html(code, t[:i])
    for t in big(3000).values():                        # against the model, small
        check_xml(code, t)
        check_html(code, t)
    many = b'<r>' + b''.join(b'<x id="%d"/>\n' % i for i in range(6000)) + b'</r>'
    check_xml(code, many)
    check_html(code, b'\n<h2>x</h2>' * 5003)
    end, i = time.time() + SECONDS, 0
    while time.time() < end:
        one(code, i)
        i += 1
    print(', '.join('%s %d' % x for x in count.items()))
    slow = []
    n = 10_000_000
    for k, t in big(n).items():                         # time and arenas; twice, the first call pays for the pages
        for what in (0, 1, 2):
            code.call(t, what)
            slow.append((code.time * 1e9 / len(t), k, ('xml', 'html', 'tidy')[what]))
    slow.sort(reverse=True)
    print('hostile, 10 MB, first call, slowest in ns a byte: ' + ', '.join('%s %s %.1f' % (b, c, a) for a, b, c in slow[:4]))
    if slow[0][0] > 300:                                # a busy machine gives up to 45; quadratic work gives thousands
        raise Fail('hostile input takes too long')
    print('arenas, most bytes per text byte: ' + ', '.join('%s %.1f' % x for x in code.peak.items()))
    if os.path.exists(BIN):
        with tempfile.TemporaryDirectory() as d:
            for i in range(40):
                t = [good_xml, good_html, soup][i % 3]().replace(b'\r', b'')
                for ext, model in (('xml', xml_model), ('html', html_model)):
                    f = os.path.join(d, 'f.' + ext)
                    open(f, 'wb').write(t)
                    run = lambda *a: subprocess.run([BIN, *a, f], capture_output=True, timeout=20)
                    x = model(t)
                    same('medit marks', run('marks').stdout, b''.join(b'%d\t%d\t%s\n' % (a, b, k.encode()) for a, b, k in runs(x[0].c)), t)
                    same('medit outline', run('outline').stdout, x[1], t)
                    y = run('tidy')
                    ok = ext == 'xml' and x[0].first() < 0 and x[2]
                    same('medit tidy', [y.returncode, y.stdout], [0, xml_tidy(t)] if ok else [2, b''], t)
        print('command line: 40 texts')
    else:
        print('command line: SKIPPED, no ' + BIN)
    print('ok')


try:
    main()
except Fail as e:
    print('FAIL ' + str(e))
    sys.exit(1)
