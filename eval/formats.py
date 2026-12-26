#!/usr/bin/env python3
"""Independent check of `medit kind|marks|outline|tidy` against reference models written from asm/FORMATS.md.
formats.py BIN [--seconds 60] [--seed N] [--jobs 4] [--only json,xml,html,csv,kind] [--hostile]
formats.py --selftest [--seconds 20]      models against json, expat, csv and html.parser; needs no binary

The section "Readings, fixed after the build" is strict here: one answer for each of its points.
A model gives each byte the SET of classes that the contract permits. Where the contract is silent the set is wide, or
the strict part ends (`stop`); `needs` are places where at least one byte must be Error. So a failure is a clear breach."""
import argparse, collections, csv as pycsv, hashlib, io, json, multiprocessing, os, random, re, signal, sys, tempfile, time
from html.parser import HTMLParser
from xml.parsers import expat

HERE = os.path.dirname(os.path.abspath(__file__))
FAILURES = os.path.join(HERE, "failures")
NAMES = ["", "Punct", "Key", "String", "Number", "Word", "Comment", "Escape", "Tag", "Attr", "Decl", "Raw", "Error"]
ID = {n: i for i, n in enumerate(NAMES)}
NONE, PUNCT, KEY, STRING, NUMBER, WORD, COMMENT, ESCAPE, TAG, ATTR, DECL, RAW, ERROR = (1 << i for i in range(13))
ANY = (1 << 13) - 1
BOM = b"\xef\xbb\xbf"
EXT = {"markdown": "md markdown mdown mkd mkdn mdx qmd", "text": "txt text log", "json": "json jsonl ndjson geojson jsonc webmanifest ipynb",
       "xml": "xml svg plist rss atom xsd xsl xslt kml gpx xhtml", "html": "html htm", "csv": "csv tsv tab"}


def normal(raw): return raw.replace(b"\r\n", b"\n").replace(b"\r", b"\n")
def clean(b): return b.replace(b"\t", b" ").replace(b"\n", b" ")


class Model:
    def __init__(self, t):
        self.t, self.n = t, len(t)
        self.mask = [NONE] * self.n
        self.stop = self.ostop = self.n          # strict part of marks and of the outline
        self.needs, self.outline = [], []        # needs: lists of ranges; outline: (level, from, to, line, {titles})
        self.tidy, self.status = None, "ok"      # ok: must be equal; gray: equal or refused; bad: must be refused
        self.unsure = False
        self.start = 3 if t.startswith(BOM) else 0
        self._lp = self._ln = 0

    def put(self, a, b, m):
        self.mask[a:b] = [m] * (b - a)

    def allow(self, a, b, m=ERROR):
        for i in range(a, min(b, self.n)): self.mask[i] |= m

    def need(self, *ranges): self.needs.append([(a, min(b, self.n)) for a, b in ranges])
    def gray(self): self.status = "gray" if self.status == "ok" else self.status
    def bad(self): self.status = "bad"

    def halt(self, at, status="bad"):
        self.stop = min(self.stop, at); self.ostop = min(self.ostop, at)
        if status == "bad": self.bad()
        else: self.gray()

    def entry(self, level, a, b, *titles):
        self._ln += self.t.count(b"\n", self._lp, a); self._lp = a
        self.outline.append((level, a, b, self._ln + 1, {clean(x) for x in titles}))


# ---------------------------------------------------------------- JSON
J_NUM = re.compile(rb"-?(?:0|[1-9][0-9]*)(?:\.[0-9]+)?(?:[eE][+-]?[0-9]+)?")
J_WORD = re.compile(rb"true|false|null")
J_JUNK = re.compile(rb'[^ \t\n{}\[\],:"/]+')
J_ESC = re.compile(rb'\\(?:["\\/bfnrt]|u[0-9a-fA-F]{4})')
J_BL = b" \t\n"


def j_string(m, p, base):
    """p at the quote. Returns end; closed or not; marks the classes."""
    t, i, faults = m.t, p + 1, False
    m.put(p, p + 1, base)
    while i < m.n:
        c = t[i]
        if c == 34:
            m.put(i, i + 1, base); i += 1
            if faults: m.allow(p, i, base | ESCAPE | ERROR); m.need((p, i)); m.bad()
            return i, True
        if c == 10: break
        if c == 92:
            e = J_ESC.match(t, i)
            if e: m.put(i, e.end(), ESCAPE); i = e.end(); continue
            faults = True
            m.put(i, i + 1, base); i += 1
            if i < m.n and t[i] != 10:           # the byte after a backslash cannot close the string
                m.put(i, i + 1, base); i += 1
            continue
        if c < 32: faults = True
        m.put(i, i + 1, base); i += 1
    if faults: m.allow(p + 1, i, base | ESCAPE | ERROR)
    m.put(p, p + 1, ERROR)                       # only the opening quote of a string without end is red
    return i, False


def j_token(t, p):
    """(kind, end) for the token at p, strings and comments excluded; kind '?' = not a token"""
    c = t[p:p + 1]
    if c in (b"{", b"}", b"[", b"]", b",", b":"): return c.decode(), p + 1
    run = J_JUNK.match(t, p)
    if not run: return "?", p + 1                # a lone slash
    for rx, k in ((J_NUM, "n"), (J_WORD, "w")):
        x = rx.match(t, p)
        if x and x.end() == run.end(): return k, x.end()
    return "?", run.end()


def j_loose(m, p):
    """After an error only the tokens count: the scanner must be in step again."""
    t = m.t
    for i in range(p, m.n): m.mask[i] = ANY
    end = m.n
    while p < m.n:
        c = t[p]
        if c in J_BL: p += 1; continue
        if c == 34:
            e, closed = j_string(m, p, STRING | KEY)
            if not closed: end = p; break
            m.allow(p, e); p = e; continue
        if t[p:p + 2] == b"//":
            e = t.find(b"\n", p); e = m.n if e < 0 else e
            m.put(p, e, COMMENT); p = e
            m.allow(p, p + 1, COMMENT); continue
        if t[p:p + 2] == b"/*":
            e = t.find(b"*/", p + 2)
            if e < 0: end = p; break
            m.put(p, e + 2, COMMENT); p = e + 2; continue
        k, e = j_token(t, p)
        if k == "?": end = p; break
        m.put(p, e, {"n": NUMBER, "w": WORD}.get(k, PUNCT) | ERROR); p = e
    return end


def json_model(t):
    m = Model(t); p = m.start; stack = []; state = "top"; toks = []; keytok = None
    def fail(a, b, resync):
        m.needs.append([(a, b)]); m.bad(); m.ostop = min(m.ostop, a)
        for i in range(a, b): m.mask[i] = ANY
        m.stop = j_loose(m, resync) if resync is not None else a
    while True:
        while p < m.n and t[p] in J_BL: p += 1
        if p >= m.n: break
        a = p
        if t[p:p + 2] == b"//":
            p = t.find(b"\n", p); p = m.n if p < 0 else p
            m.put(a, p, COMMENT); m.allow(p, p + 1, COMMENT); m.bad(); continue
        if t[p:p + 2] == b"/*":
            e = t.find(b"*/", p + 2); m.bad()
            if e < 0: m.put(a, m.n, COMMENT | ERROR); return m
            p = e + 2; m.put(a, p, COMMENT); continue
        if t[p] == 34:
            iskey = state in ("key", "key_or_end")
            p, closed = j_string(m, a, KEY if iskey else STRING); k = "s"
            if not closed:
                if state in ("colon", "after"): m.allow(a, p)          # no string can stand here: all of it may be red
                m.bad(); m.ostop = min(m.ostop, a); m.stop = j_loose(m, p); return m
        else:
            k, p = j_token(t, a)
            if k == "?":
                q = p if p >= m.n or t[p] in J_BL + b",]}" else None      # else its extent is not clear
                fail(a, p, q)
                word = q is not None and re.fullmatch(rb"[A-Za-z0-9-][A-Za-z0-9.+-]*", t[a:p])
                if word: m.put(a, p, ERROR)               # tru, 01, 1true: red from the start, all of it
                elif not re.match(rb"[A-Za-z0-9-]", t[a:p]): m.put(a, a + 1, ERROR)      # a stray byte; in 1\\ only the second one has to be red
                return m
            m.put(a, p, {"n": NUMBER, "w": WORD}.get(k, PUNCT))
        # grammar
        scalar = k in "nws"
        ok = {"top": scalar or k in "{[", "value": scalar or k in "{[", "value_or_end": scalar or k in "{[]", "key": k == "s",
              "key_or_end": k in "s}", "colon": k == ":", "after": k == "," or bool(stack) and k == {"{": "}", "[": "]"}[stack[-1]]}[state]
        if not ok and k in "}]":                 # after a comma, or the wrong bracket: red, and it still closes one level
            m.put(a, p, ERROR); m.bad(); state = "top"
            if stack: stack.pop(); state = "after" if stack else "top"
            toks.append((k, a, p)); keytok = None; continue
        if not ok:
            fail(a, p, p); return m
        if state in ("key", "key_or_end") and k == "s":
            d = len(stack); keytok = (d, a, p)
            if d == 1: m.entry(1, a, p, t[a + 1:p - 1])
            state = "colon"
        elif k == ":": state = "value"
        elif k in "{[":
            if stack and stack[-1] == "{" and keytok and keytok[0] in (2, 3): m.entry(keytok[0], keytok[1], keytok[2], t[keytok[1] + 1:keytok[2] - 1])
            stack.append(k); state = "key_or_end" if k == "{" else "value_or_end"; keytok = None
        elif k in "}]": stack.pop(); state = "after" if stack else "top"
        elif k == ",": state = "key" if stack[-1] == "{" else "value"
        else: state = "after" if stack else "top"
        toks.append((k, a, p))
    if stack: m.bad()
    if m.status == "ok": m.tidy = j_layout(t, toks)
    return m


def j_layout(t, toks):
    out, d = [], 0
    nl = lambda: b"\n" + b"  " * min(d, 40)
    for i, (k, a, b) in enumerate(toks):
        prev = toks[i - 1][0] if i else ""
        if k in "}]":
            d -= 1
            if prev not in ("{", "["): out.append(nl())
        elif d and (prev in ("{", "[", ",")): out.append(nl())
        out.append(t[a:b])
        if k == ":": out.append(b" ")
        if k in "{[": d += 1
        if d == 0: out.append(b"\n")
    return b"".join(out)


# ---------------------------------------------------------------- shared: entities
ENT = re.compile(rb"&(?:[A-Za-z][A-Za-z0-9]{0,30}|#[0-9]{1,7}|#[xX][0-9a-fA-F]{1,6});")
ENT_ODD = re.compile(rb"&[^\s<>&\"'=;]*;?")
from html.entities import html5 as HTML5


def entities(m, a, b, base, xml):
    """Marks & in [a, b). True when each one is well formed."""
    good, i, t = True, a, m.t
    while True:
        i = t.find(b"&", i, b)
        if i < 0: return good
        e = ENT.match(t, i, b)
        if e and (xml and e[0][1:3] != b"#X" or not xml and (e[0][1:2] == b"#" or e[0][1:].decode() in HTML5)):
            m.put(i, e.end(), ESCAPE); i = e.end(); continue
        e = ENT_ODD.match(t, i, b); m.allow(i, e.end(), ESCAPE | ERROR)
        if xml and (e[0][-1:] != b";" or e[0] in (b"&;", b"&#;")): m.bad(); m.need((i, e.end()))    # a bare &
        else: good = False
        i = e.end()


# ---------------------------------------------------------------- XML
X_BL = b" \t\n"
X_DECLARATION = re.compile(rb"""<\?xml\s+version\s*=\s*("1.0"|'1.0')(\s+encoding\s*=\s*("UTF-8"|'UTF-8'))?(\s+standalone\s*=\s*["'](yes|no)["'])?\s*\?>$""", re.I)
X_NAME = re.compile(rb"[^ \t\n<>/=\"'&]+")


class Node:
    __slots__ = "lo hi a b kids solid preserve elem".split()
    def __init__(s, lo, hi, elem): s.lo, s.hi, s.elem, s.kids, s.solid, s.preserve, s.a, s.b = lo, hi, elem, [], False, False, hi, hi


def x_doctype(t, p):
    """End of <!DOCTYPE at p, None if it does not close or is odd."""
    i, n = p + 9, len(t)
    if not re.compile(rb"[ \t\n]+[A-Za-z_]").match(t, i): return None
    while i < n:
        c = t[i]
        if c in b"\"'":
            i = t.find(t[i:i + 1], i + 1)
            if i < 0: return None
        elif c == 62: return i + 1
        elif c == 60: return None
        elif c == 91:
            i += 1; decl = False
            while True:
                if i >= n: return None
                if decl:
                    if t[i] in b"\"'":
                        i = t.find(t[i:i + 1], i + 1)
                        if i < 0: return None
                    elif t[i] == 62: decl = False
                    elif t[i] in b"<[]" or t.startswith(b"--", i): return None
                    i += 1; continue
                if t.startswith(b"<!--", i):
                    e = t.find(b"--", i + 4)
                    if e < 0 or t[e + 2:e + 3] != b">": return None
                    i = e + 3
                elif t.startswith(b"<?", i):
                    e = t.find(b"?>", i + 2)
                    if e < 0: return None
                    i = e + 2
                elif re.compile(rb"<![A-Z]").match(t, i): decl = True; i += 2
                elif t[i] == 93: break
                elif t[i] in X_BL or re.compile(rb"%[a-z]+;").match(t, i): i += 1
                elif t[i] in b"abcdefghijklmnopqrstuvwxyz;": i += 1
                else: return None
        i += 1
    return None


def xml_model(t):
    m = Model(t); stack = []; xml_walk(m, t, stack)
    for s in stack: m.put(s[2], s[3], ERROR if m.stop == m.n and not m.unsure else TAG | ERROR)      # no end tag; or the strict part ended too soon, or the text ends in an end tag
    return m


def xml_walk(m, t, stack):
    p = m.start; top = []; roots = 0
    here = lambda: stack[-1][1] if stack else None
    while p < m.n:
        a = p
        if t[p] != 60:
            p = t.find(b"<", p); p = m.n if p < 0 else p
            text = t[a:p]
            if text.strip(X_BL):
                if not stack: m.halt(a + len(text) - len(text.lstrip(X_BL))); return m
                here().solid = True
                if not entities(m, a, p, NONE, True): m.gray()
                for x in re.finditer(rb"]]>", text): m.allow(a + x.start(), a + x.end()); m.need((a + x.start(), a + x.end())); m.bad()
            continue
        if t.startswith(b"<!--", p):
            e = t.find(b"-->", p + 4)
            if e < 0: m.put(p, m.n, COMMENT | ERROR); m.bad(); return m
            p = e + 3; m.put(a, p, COMMENT)
            k = t.find(b"--", a + 4)
            if k < e: m.bad(); m.allow(k, p); m.need((k, p))
            (here().kids if stack else top).append(Node(a, p, False)); continue
        if t.startswith(b"<![CDATA[", p):
            e = t.find(b"]]>", p + 9)
            if e < 0: m.put(p, m.n, RAW | ERROR); m.bad(); return m
            p = e + 3; m.put(a, p, RAW)
            if stack: here().solid = True
            else: m.bad()
            if not stack: m.allow(a, p)
            continue
        if t.startswith(b"<?", p):
            e = t.find(b"?>", p + 2)
            if e < 0 or t[p + 2:p + 3] == b">": m.halt(p, "gray"); return m
            p = e + 2; m.put(a, p, DECL)
            if t[a:a + 5] == b"<?xml" and t[a + 5:a + 6] in (b" ", b"\t", b"\n", b"?") and a > m.start: m.bad(); m.allow(a, p); m.need((a, p))
            elif not re.compile(rb"<\?[^ \t\n<>/=\"'&?]+(?:[ \t\n]|\?>)").match(t, a) or t[a:a + 5] == b"<?xml" and not X_DECLARATION.match(t[a:p]): m.gray(); m.allow(a, p)
            (here().kids if stack else top).append(Node(a, p, False)); continue
        if t.startswith(b"<!", p):
            e = x_doctype(t, p) if t.startswith(b"<!DOCTYPE", p) else None
            if e is None: m.halt(p, "gray"); return m
            m.put(a, e, DECL); p = e
            if stack or roots or any(t[x.lo:x.lo + 9] == b"<!DOCTYPE" for x in top): m.bad(); m.allow(a, p); m.need((a, p))
            (here().kids if stack else top).append(Node(a, p, False)); continue
        if t.startswith(b"</", p):
            m.put(p, p + 2, PUNCT)
            x = X_NAME.match(t, p + 2)
            if not x:
                m.halt(a)
                if p + 2 < m.n: m.need((a, p + 3))
                return m
            name = x[0]; p = x.end(); lo = a + 2; hi = p; m.put(lo, hi, TAG)
            while p < m.n and t[p] in X_BL: p += 1
            if p >= m.n: m.allow(a, m.n); m.bad(); m.unsure = True; m.ostop = min(m.ostop, a); return m
            if t[p] != 62: m.halt(a); m.need((a, p + 1)); return m
            m.put(p, p + 1, PUNCT); p += 1
            if stack and stack[-1][0] == name:
                node = stack.pop()[1]; node.b = a; node.hi = p; continue
            m.bad()
            if name in {s[0] for s in stack}:                # <a><b></a>: b has no end tag, </a> is right
                while stack[-1][0] != name: x = stack.pop(); m.put(x[2], x[3], ERROR)
                node = stack.pop()[1]; node.b = a; node.hi = p
            else: m.put(lo, hi, ERROR)                       # closes nothing
            continue
        x = X_NAME.match(t, p + 1)
        if not x:
            m.halt(p)
            if p + 1 < m.n: m.need((p, p + 2))
            return m
        name = x[0]; lo, hi = x.span(); p = hi
        m.put(a, lo, PUNCT); m.put(lo, hi, TAG)
        attrs = {}; closed = None
        while closed is None:
            q = p
            while p < m.n and t[p] in X_BL: p += 1
            if p >= m.n: m.allow(a, m.n); m.bad(); m.ostop = min(m.ostop, a); return m
            if t[p] == 62: m.put(p, p + 1, PUNCT); p += 1; closed = False; break
            if t.startswith(b"/>", p): m.put(p, p + 2, PUNCT); p += 2; closed = True; break
            end = t.find(b">", p); end = m.n if end < 0 else end + 1
            x = X_NAME.match(t, p)
            if not x:
                m.halt(p); m.allow(a, p); m.ostop = min(m.ostop, a)
                if p + 1 < m.n: m.need((a, end))
                return m
            na, nb = x.span(); m.put(na, nb, ATTR); p = nb
            if q == na: m.bad(); m.allow(na, nb); m.need((na, nb))
            while p < m.n and t[p] in X_BL: p += 1
            if p >= m.n: m.allow(a, m.n); m.bad(); m.ostop = min(m.ostop, a); return m
            if t[p] != 61: m.halt(na); m.allow(a, na); m.ostop = min(m.ostop, a); m.need((a, end)); return m
            m.put(p, p + 1, PUNCT); eq = p; p += 1
            while p < m.n and t[p] in X_BL: p += 1
            if p >= m.n: m.allow(a, m.n); m.bad(); m.ostop = min(m.ostop, a); return m
            if t[p] not in b"\"'": m.halt(eq); m.allow(a, eq); m.ostop = min(m.ostop, a); m.need((a, end)); return m
            e = t.find(t[p:p + 1], p + 1)
            if e < 0: m.halt(p); m.allow(a, p); m.ostop = min(m.ostop, a); return m
            if b"<" in t[p:e]: m.halt(p); m.allow(a, p); m.need((a, e + 1)); m.ostop = min(m.ostop, a); return m
            m.put(p, e + 1, STRING)
            if not entities(m, p + 1, e, STRING, True): m.gray()
            if x[0] in attrs: m.bad(); m.allow(na, e + 1)
            else: attrs[x[0]] = t[p + 1:e]
            p = e + 1
        node = Node(a, p, True); node.a = p; node.preserve = attrs.get(b"xml:space") == b"preserve"
        if not stack:
            roots += 1
            if roots > 1: m.bad(); m.allow(a, p); m.ostop = min(m.ostop, a)
        depth = len(stack) + 1
        if depth <= 3:
            tail = attrs.get(b"id") or attrs.get(b"name")
            titles = [name + (b" " + tail if tail else b"")]
            if attrs.get(b"id") == b"" and tail: titles.append(name)
            m.entry(depth, a, p, *titles)
        (here().kids if stack else top).append(node)
        if not closed: stack.append((name, node, lo, hi))
    if stack:
        m.bad()
    if not roots: m.bad()
    if m.status != "bad": m.tidy = x_layout(t, top)
    return m


def x_layout(t, top):
    out, work = [], [(x, 0) for x in reversed(top)]
    while work:
        x, d = work.pop(); pad = b"  " * min(d, 40)
        if isinstance(x, tuple): out.append(pad + t[x[0]:x[1]] + b"\n"); continue
        if not x.elem or x.preserve or x.solid or not x.kids: out.append(pad + t[x.lo:x.hi] + b"\n"); continue
        out.append(pad + t[x.lo:x.a] + b"\n")
        work.append(((x.b, x.hi), d)); work.extend((k, d + 1) for k in reversed(x.kids))
    return b"".join(out)


# ---------------------------------------------------------------- HTML
H_BL = b" \t\n\x0c"
H_TAGNAME = re.compile(rb"[^ \t\n\x0c/>]+")
H_ATTR = re.compile(rb"=?[^ \t\n\x0c/>=]*")
H_BARE = re.compile(rb"[^ \t\n\x0c>]+")
H_HEAD = re.compile(rb"h[1-6]$")
H_OTHER_RAW = {b"xmp", b"iframe", b"noembed", b"noframes", b"noscript", b"plaintext"}


def h_script_end(t, p):
    """Place of the </script that ends a script whose content starts at p, or None. WHATWG 13.2.5.15 to 13.2.5.33."""
    rx = re.compile(rb"<!--|-->|<(/?)script(?=[ \t\n\x0c/>])", re.I); mode = 0; i = p; opened = 0
    while True:
        x = rx.search(t, i)
        if not x: return None
        s = x[0]
        if s == b"<!--":
            if mode == 0: mode = 1; i = x.start() + 2          # its two dashes can be part of -->
            else: i = x.end() - 2
            continue
        if s == b"-->": mode = 0
        elif x[1]:
            if mode < 2: return x.start()
            mode = 1
        elif mode == 1: mode = 2
        i = x.end()


def html_model(t):
    m = Model(t); m.status = "bad"; p = m.start; m.events = events = []
    head = None                                   # [level, from, title parts]
    def close(end):
        nonlocal head
        title = re.sub(rb"[ \t\n]+", b" ", b"".join(head[2])).strip(b" ")
        if title: m.entry(head[0], head[1], end, title)
        head = None
    def text(a, b):
        if a < b:
            events.append(("t", t[a:b])); entities(m, a, b, NONE, False)
            if head: head[2].append(t[a:b])
            if head and b"\x0c" in t[a:b]: m.ostop = min(m.ostop, head[1])
    from_ = p
    while True:
        a = t.find(b"<", p)
        if a < 0: text(from_, m.n); break
        c = t[a + 1:a + 2]
        if c == b"!" or c == b"?" or c == b"/" and a + 2 < m.n and not t[a + 2:a + 3].isalpha():
            text(from_, a)
            if t.startswith(b"<!--", a):
                if t.startswith(b">", a + 4): e = a + 5
                elif t.startswith(b"->", a + 4): e = a + 6
                else:
                    x = re.compile(rb"--!?>").search(t, a + 4); e = x.end() if x else m.n
                m.put(a, e, COMMENT)
                if not t[a:e].endswith(b">") or e == m.n: m.allow(a, e)
                events.append(("c",))
            else:
                e = t.find(b">", a); e = m.n if e < 0 else e + 1
                if t[a:a + 9].lower() == b"<!doctype": m.put(a, e, DECL); events.append(("d",))
                elif t.startswith(b"</>", a): m.put(a, e, ANY)
                elif t.startswith(b"<![CDATA[", a): m.put(a, e, COMMENT); events.append(("c",))
                else: m.put(a, e, COMMENT | DECL | ERROR); events.append(("c",))
                if e == m.n: m.allow(a, e)
            p = from_ = e; continue
        end = c == b"/"
        if not t[a + 1 + end:a + 2 + end].isalpha() or t[a + 1 + end] > 127:
            m.put(a, a + 1, ERROR); m.allow(a + 1, a + 1 + end, ERROR | PUNCT)        # "<" that starts no tag
            p = a + 1; continue
        text(from_, a)
        x = H_TAGNAME.match(t, a + 1 + end); name = x[0].lower()
        m.put(a, x.start(), PUNCT); m.put(*x.span(), TAG); p = x.end(); attrs = []; done = False; selfclose = False
        while p < m.n:
            if t[p] in H_BL: p += 1; continue
            if t[p] == 62: m.put(p, p + 1, PUNCT); p += 1; done = True; break
            if t[p] == 47:
                if t.startswith(b"/>", p): m.put(p, p + 2, PUNCT); p += 2; done = selfclose = True; break
                m.put(p, p + 1, NONE | PUNCT | ERROR); p += 1; continue
            x = H_ATTR.match(t, p); m.put(p, x.end(), ATTR | (ERROR if re.search(rb"[=\"'<]", x[0]) else 0)); attrs.append(x[0].lower())
            if x[0][:1] == b"=": m.allow(p, p + 1, PUNCT)
            p = q = x.end()
            while q < m.n and t[q] in H_BL: q += 1
            if t[q:q + 1] != b"=": continue
            m.put(q, q + 1, PUNCT); p = q + 1
            while p < m.n and t[p] in H_BL: p += 1
            if p >= m.n or t[p] == 62: m.allow(q, p + 1); continue         # a= > is a parse error
            if t[p] in b"\"'":
                e = t.find(t[p:p + 1], p + 1)
                if e < 0: p = m.n; break
                m.put(p, e + 1, STRING); entities(m, p + 1, e, STRING, False); p = e + 1
            else:
                x = H_BARE.match(t, p); m.put(p, x.end(), STRING); entities(m, p, x.end(), STRING, False)
                if re.search(rb"[\"'<=`]", x[0]): m.allow(*x.span())
                p = x.end()
        if not done:                              # the text ends in a tag: no tag by WHATWG, unfinished text by the contract
            m.halt(a); 
            if head: m.ostop = min(m.ostop, head[1])
            return m
        from_ = p
        if end: events.append(("e", name))
        else: events.append(("s", name, attrs))
        if H_HEAD.match(name):
            if not end:
                if head: close(a)
                head = [name[1] - 48, a, []]
            elif head and name[1] - 48 == head[0]: close(p)
        if end: continue
        if name in H_OTHER_RAW: m.halt(p); m.ostop = min(m.ostop, head[1] if head else p); return m
        if name in (b"script", b"style", b"textarea", b"title"):
            if head: m.ostop = min(m.ostop, head[1])
            if name == b"script": e = h_script_end(t, p)
            else:
                x = re.compile(rb"</" + name + rb"(?=[ \t\n\x0c/>])", re.I).search(t, p); e = x and x.start()
            e = m.n if e is None else e
            m.put(p, e, RAW)
            if name in (b"textarea", b"title"): entities(m, p, e, RAW, False)
            if p < e: events.append(("r", t[p:e]))
            p = from_ = e
    if head: close(m.n)
    return m


# ---------------------------------------------------------------- CSV
C_SEPS = b",;\t|"
C_NUM = re.compile(rb"-?[0-9]+(?:\.[0-9]+)?(?:[eE][+-]?[0-9]+)?$")


def c_rows(t, start, sep):
    """Rows of cells (from, to, quoted end or 0, closed). A row = (start, cells)."""
    p, n, rows = start, len(t), []
    while p < n:
        row, cells = p, []
        if t[p] == 10: rows.append((row, cells)); p += 1; continue
        while True:
            a, q, closed = p, 0, True
            if p < n and t[p] == 34:
                p += 1
                while True:
                    e = t.find(b'"', p)
                    if e < 0: p = q = n; closed = False; break
                    if t[e + 1:e + 2] == b'"': p = e + 2; continue
                    p = q = e + 1; break
            while p < n and t[p] != 10 and t[p] != sep: p += 1
            cells.append((a, p, q, closed))
            if p < n and t[p] == sep: p += 1; continue
            p += 1; break
        rows.append((row, cells))
    return rows


def c_cell(t, cell):
    a, b, q, closed = cell
    if not q: return t[a:b]
    return t[a + 1:q - 1 if closed else q].replace(b'""', b'"') + t[q:b]


def c_seps(t, start):
    """Separator under each reading of "outside quotes in the first 10 non-empty lines"."""
    def best(count): return max(C_SEPS, key=lambda s: (count[s], -C_SEPS.index(s)))
    def walk(opens, physical, only=None):
        count = collections.Counter(); quoted = False; begin = True; line = lines = 0; i = start
        while i < len(t) and lines < 10:
            c = t[i]
            if quoted:
                if c == 34:
                    if opens != "toggle" and t[i + 1:i + 2] == b'"': i += 1; line += 1
                    else: quoted = False
                    line += 1
                elif c == 10 and physical: lines += line > 0; line = 0
                else: line += 1
            elif c == 10: lines += line > 0; line = 0; begin = True; i += 1; continue
            else:
                line += 1
                if c == 34 and (begin or opens == "toggle"): quoted = True
                begin = c == only if only else c in C_SEPS
                if c in C_SEPS: count[c] += 1
                i += 1; continue
            begin = False; i += 1
        return count
    out = {}
    for ph in (False, True):
        tag = " physical lines" if ph else " records"
        out["each separator alone" + tag] = best({s: walk("start", ph, s)[s] for s in C_SEPS})
        out["quote after any separator" + tag] = best(walk("start", ph))
        out["quote toggles" + tag] = best(walk("toggle", ph))
    return out


def csv_model(t, sep):
    m = Model(t); rows = c_rows(t, m.start, sep); out = []
    for i, (_, cells) in enumerate(rows):
        base = KEY if i == 0 else STRING
        for a, b, q, closed in cells:
            if b < m.n and t[b] == sep: m.put(b, b + 1, PUNCT)
            if q:
                m.put(a, b, base)
                k = a + 1; stop = q - 1 if closed else q
                while True:
                    k = t.find(b'""', k, stop)
                    if k < 0: break
                    m.put(k, k + 2, ESCAPE); k += 2
                if not closed: m.put(a, a + 1, ERROR); pass
            elif i == 0: m.put(a, b, KEY)
            elif C_NUM.match(t[a:b]) and b"\n" not in t[a:b]: m.put(a, b, NUMBER)
        out.append(json.dumps([c_cell(t, c).decode() for c in cells], ensure_ascii=False, separators=(",", ":")).encode() + b"\n")
    m.tidy = b"".join(out)
    return m


# ---------------------------------------------------------------- run and compare
def run(binary, args, path, timeout=20):
    """(code or None after a timeout, stdout, stderr, cpu seconds, peak bytes)"""
    o, e = path + ".o", path + ".e"
    flags = os.O_WRONLY | os.O_CREAT | os.O_TRUNC
    pid = os.posix_spawn(binary, [binary, *args, path], os.environ, file_actions=[(os.POSIX_SPAWN_OPEN, 1, o, flags, 0o600), (os.POSIX_SPAWN_OPEN, 2, e, flags, 0o600)], setpgroup=0)
    end = time.monotonic() + timeout; nap = 0.0002
    old = None
    while True:
        got, st, ru = os.wait4(pid, os.WNOHANG)
        if got: break
        if time.monotonic() > end:
            os.kill(pid, signal.SIGKILL); _, st, ru = os.wait4(pid, 0); old = "timeout"; break
        time.sleep(nap); nap = min(nap * 1.3, 0.02)
    with open(o, "rb") as f: out = f.read()
    with open(e, "rb") as f: err = f.read()
    return None if old else os.waitstatus_to_exitcode(st), out, err, ru.ru_utime + ru.ru_stime, ru.ru_maxrss


def expand(out, n):
    cls = bytearray(n); last = 0
    for line in out.split(b"\n")[:-1]:
        f = line.split(b"\t")
        if len(f) != 3 or not f[0].isdigit() or not f[1].isdigit() or f[2].decode("latin1") not in NAMES[1:]: return None, f"line {line!r} is not from, to, Class"
        a, b = int(f[0]), int(f[1]); k = ID[f[2].decode()]
        if a >= b: return None, f"empty run {line!r}"
        if a < last: return None, f"run {line!r} starts before the end of the one before"
        if b > n: return None, f"run {line!r} goes past the text ({n})"
        if a == last and a and cls[a - 1] == k: return None, f"run {line!r} should be one run with the one before"
        cls[a:b] = bytes([k]) * (b - a); last = b
    if out and not out.endswith(b"\n"): return None, "no LF at the end"
    return cls, None


def cut_char(t, i): return 0 < i < len(t) and t[i] & 0xC0 == 0x80


def show(t, a, b, pad=24): return repr(t[max(0, a - pad):a])[1:] + ">>>" + repr(t[a:b])[1:] + "<<<" + repr(t[b:b + pad])[1:]


def classes(mask): return "|".join((NAMES[i] or "none") for i in range(13) if mask >> i & 1) if mask != ANY else "any"


def check_marks(m, out):
    t = m.t; cls, bad = expand(out, m.n)
    if bad: return "format: " + bad
    for i in range(1, m.n):
        if cls[i] != cls[i - 1] and cut_char(t, i): return f"cut: the class changes inside a UTF-8 character at {i}"
    for i in range(m.stop):
        if not m.mask[i] >> cls[i] & 1:
            e = i + 1
            while e < m.stop and cls[e] == cls[i] and m.mask[e] == m.mask[i]: e += 1
            return f"class: bytes {i} to {e}: want {classes(m.mask[i])}, got {NAMES[cls[i]] or 'none'}: {show(t, i, e)}"
    for ranges in m.needs:
        if not any(ID["Error"] in cls[a:b] for a, b in ranges):
            a, b = ranges[0]; return f"no-error: want an Error in {ranges[:4]}, got {[NAMES[c] or 'none' for c in sorted(set(cls[a:b]))]}: {show(t, a, b)}"
    return None


def parse_outline(m, out, kind):
    got = []
    for line in out.split(b"\n")[:-1]:
        f = line.split(b"\t")
        if len(f) != 5 or not all(x.isdigit() for x in f[:4]): return None, f"line {line!r} is not level, from, to, line, title"
        l, a, b, ln = map(int, f[:4])
        if not 1 <= l <= 6 or not a < b <= m.n: return None, f"level or range of {line!r}"
        if cut_char(m.t, a) or cut_char(m.t, b): return None, f"{line!r} cuts a character"
        if m.t[a:a + 1] != (b'"' if kind == "json" else b"<"): return None, f"{line!r} does not start at a {'key' if kind == 'json' else 'tag'}"
        if m.t.count(b"\n", 0, a) + 1 != ln and len(got) < 50: return None, f"line number of {line!r}, want {m.t.count(b'\n', 0, a) + 1}"
        if got and a < got[-1][1]: return None, f"{line!r} is not in order"
        got.append((l, a, b, ln, f[4]))
    if out and not out.endswith(b"\n"): return None, "no LF at the end"
    if len(got) > 5000: return None, f"{len(got)} lines, the limit is 5000"
    return got, None


def check_outline(m, out, kind):
    got, bad = parse_outline(m, out, kind)
    if bad: return "format: " + bad
    want = m.outline[:5000]
    if m.ostop < m.n:                             # only what ends before the error counts, and its last line may be missing
        want = [x for x in want if x[2] <= m.ostop]; got = [x for x in got if x[2] <= m.ostop]
        if abs(len(want) - len(got)) == 1 and max(want, got, key=len)[-1][2] > m.ostop - 200:
            k = min(len(want), len(got)); want, got = want[:k], got[:k]
    for i in range(max(len(want), len(got))):
        w = want[i] if i < len(want) else None; g = got[i] if i < len(got) else None
        if w is None or g is None or w[:4] != g[:4] or g[4] not in w[4]: return f"outline: line {i + 1}: want {w}, got {g}"
    return None


def j_values(t):
    text = (t[3:] if t.startswith(BOM) else t).decode(); d = json.JSONDecoder(object_pairs_hook=lambda x: ("obj", x), parse_float=str, parse_int=str, parse_constant=lambda x: 1 / 0); i = 0; out = []
    while True:
        while i < len(text) and text[i] in " \t\n": i += 1
        if i >= len(text): return out
        v, i = d.raw_decode(text, i); out.append(v)


def x_tree(t):
    """Canonical tree by expat, blank text dropped where the contract lets it go."""
    root = ["", {}, [], False]; stack = [root]; q = expat.ParserCreate(); q.buffer_text = True
    def start(n, a): e = [n, a, [], False]; stack[-1][2].append(e); stack.append(e)
    def end(n): stack.pop()
    def text(s):
        k = stack[-1][2]
        if k and isinstance(k[-1], str): k[-1] += s
        else: k.append(s)
    q.StartElementHandler, q.EndElementHandler, q.CharacterDataHandler = start, end, text
    q.CommentHandler = lambda s: stack[-1][2].append(("c", s)); q.ProcessingInstructionHandler = lambda a, b: stack[-1][2].append(("p", a, b))
    def cd(): stack[-1][3] = True
    q.StartCdataSectionHandler = cd
    q.Parse(t, True)
    work = [root]
    while work:
        e = work.pop()
        if e[1].get("xml:space") == "preserve" or e[3] or any(isinstance(k, str) and k.strip(" \t\n") for k in e[2]) or all(isinstance(k, str) for k in e[2]): continue
        e[2] = [k for k in e[2] if not isinstance(k, str)]; work.extend(k for k in e[2] if isinstance(k, list))
    return root


def differ(a, b):
    i = next((i for i in range(min(len(a), len(b))) if a[i] != b[i]), min(len(a), len(b)))
    return f"at {i}: want {a[max(0, i - 30):i + 40]!r}, got {b[max(0, i - 30):i + 40]!r}"


def check_tidy(m, r, kind):
    code, out, err = r[:3]
    if code == 2:
        if b"not well formed" not in err and m.status != "x": return f"refused: stderr {err[:100]!r}"
        return "refused: exit 2 for a well formed text" if m.status == "ok" else None
    if m.status == "bad": return f"accepted: exit 0 for a text that is not well formed; output {out[:80]!r}"
    if m.tidy is not None and out != m.tidy: return "tidy: " + differ(m.tidy, out)
    return None


def one_line_error(r):
    code, out, err = r[:3]
    if code is None: return "hang: time limit"
    if code not in (0, 2): return f"crash: exit {code} {err[:100]!r}"
    if code == 2 and (out or err.count(b"\n") != 1 or not err.endswith(b"\n")): return f"error-format: exit 2, stdout {len(out)} bytes, stderr {err[:100]!r}"
    if code == 0 and err: return f"error-format: exit 0 with stderr {err[:100]!r}"
    return None


def examine(binary, kind, raw, path, tally=None):
    """First failure of each command as (command, text), for one document."""
    with open(path, "wb") as f: f.write(raw)
    t = normal(raw); bad = []; res = {}
    for cmd in ("marks", "outline", "tidy"):
        r = res[cmd] = run(binary, [cmd], path); e = one_line_error(r)
        if e or cmd != "tidy" and r[0] != 0: bad.append((cmd, e or f"refused: exit 2 {r[2][:100]!r}")); res[cmd] = None
    if kind == "csv":
        sep = c_seps(t, 3 if t.startswith(BOM) else 0)["quote after any separator records"]; m = csv_model(t, sep)
        for cmd in ("marks", "tidy"):
            e = res[cmd] and (check_marks(m, res[cmd][1]) if cmd == "marks" else check_tidy(m, res[cmd], kind))
            if e: bad.append((cmd, e + f" (separator {bytes([sep])!r})"))
        if res["outline"] and res["outline"][1]: bad.append(("outline", "outline: csv has none"))
        return bad
    m = {"json": json_model, "xml": xml_model, "html": html_model}[kind](t)
    if res["marks"]:
        e = check_marks(m, res["marks"][1])
        if e: bad.append(("marks", e))
    if res["outline"]:
        e = check_outline(m, res["outline"][1], kind)
        if e: bad.append(("outline", e))
    r = res["tidy"]
    if not r: return bad
    if kind == "html":
        if r[0] != 2: bad.append(("tidy", "accepted: html has no tidy text"))
        return bad
    e = check_tidy(m, r, kind)
    if tally is not None and m.status == "gray" and not e: tally[f"{kind} unclear text: tidy exit {r[0]}"] += 1
    if not e and r[0] == 0:
        with open(path + ".2" + os.path.splitext(path)[1], "wb") as f: f.write(r[1])
        r2 = run(binary, ["tidy"], f.name)
        if r2[0] != 0 and r[1].strip() or r2[1] != r[1]: e = "idempotent: tidy of tidy: " + (differ(r[1], r2[1]) if r2[0] == 0 else f"exit {r2[0]}")
        try:
            if kind == "json" and len(t) < 100000 and j_values(t) != j_values(r[1]): e = "data: json reads other data from the tidy text"
            if kind == "xml" and len(t) < 100000 and x_tree(t) != x_tree(r[1]): e = "data: expat reads other data from the tidy text"
        except (ValueError, RecursionError, ZeroDivisionError, LookupError, expat.ExpatError): pass
    if e: bad.append(("tidy", e))
    return bad


# ---------------------------------------------------------------- documents
CHARS = list("abcxyzABC0129 _-.é漢😀ßЖ\u2028\u00a0\x7f𝒳") + ["the quick brown fox", "//", "/*", "a, b"]


class Gen:
    def __init__(s, r): s.r = r
    def pick(s, *a): return s.r.choice(a)
    def word(s, n=6, extra=()): return "".join(s.r.choice(CHARS + list(extra)) for _ in range(s.r.randint(0, n)))
    def ws(s): return s.r.choice(["", "", "", " ", "\n", "  ", "\n    ", "\t", " \n\n "])

    # JSON
    def jstr(s):
        esc = ["\\n", "\\\"", "\\\\", "\\/", "\\u00e9", "\\ud83d\\ude00", "\\uD800", "\\t", "\\b\\f\\r", "{", "}", "[", "]", ":", ",", "'", "<", "&"]
        return '"' + s.word(s.pick(2, 5, 9, 40), esc) + '"'
    def jnum(s): return s.pick("0", "-0", "1", "-12", "3.25", "0.5e10", "1E+9", "1e-7", "123456789012345678901234567890", "-0.0", "9.99", "2e0")
    def jval(s, d):
        k = s.r.random()
        if d <= 0 or k < .35: return s.pick(s.jstr(), s.jstr(), s.jnum(), s.jnum(), "true", "false", "null")
        n = s.pick(0, 0, 1, 2, 3, 6); w = s.ws
        if k < .7: return "{" + w() + ",".join(w() + s.jstr() + w() + ":" + w() + s.jval(d - 1) + w() for _ in range(n)) + "}"
        return "[" + w() + ",".join(w() + s.jval(d - 1) + w() for _ in range(n)) + "]"
    def json(s, big):
        d = s.pick(1, 2, 3, 4, 6); k = s.r.random()
        if k < .06: n = s.pick(5, 38, 39, 40, 41, 42, 60, 200); doc = "".join(s.pick("[", '{"k":') for _ in range(n)); doc += s.jval(1) + "".join("]" if c == "[" else "}" for c in reversed(re.findall(r"[\[{]", doc)))
        elif k < .3: doc = "\n".join(s.jval(d) for _ in range(s.pick(0, 1, 2, 5, 60 if big else 7)))
        elif big: doc = "[" + ",\n".join(s.jval(4) for _ in range(300)) + "]"
        else: doc = s.ws() + s.jval(d) + s.ws()
        if s.r.random() < .15:
            parts = re.split(r"([,\[]\n?)(?=[^\"]*$)", doc); parts.insert(s.r.randrange(len(parts) + 1), s.pick("// c \" {\n", "/* x } \n \" */", "/**/", "/* * / */", "//\n")); doc = "".join(parts)
        return doc
    NOISE = {"json": ["{", "}", "[", "]", ",", ":", '"', '"', '"a"', '"k":', "\\", "\\u12", "\\u00e9", "1", "0", "-", ".", "e", "true", "null", "nul", "//", "/*", "*/", "/", " ", "\n", "\t", "é", "😀", "'", "\0", "\ufeff", '{"a":{"b":[', "\x01"],
             "xml": ["<", ">", "</", "/>", "<a>", "</a>", "<b>", "</b>", "<a", "=", '"', "'", ' id="x"', " name='y'", ' a="1"', "<!--", "-->", "--", "<![CDATA[", "]]>", "<?", "?>", "<?p q?>", "<!DOCTYPE a", "[", "]", "<!ENTITY e 'v'>", "&", "&amp;", "&#10;", ";", " ", "\n", "x", "é", "😀", "/", "!", "\t"],
             "html": ["<", ">", "</", "/>", "<p>", "</p>", "<h1>", "</h1>", "<h2 class=a>", "</h2>", "<H3>", "</H3 >", "<script>", "</script>", "<script", "</script", "<style>", "</style>", "<title>", "</title>", "<textarea>", "</textarea>", "<!--", "-->", "--!>", "--", "-", "!", "<!DOCTYPE html>", "<!doctype", "<!x", "<?x", "</ ", "=", '"', "'", " a=b", ' c="d"', " e", "&", "&amp;", "&#10;", "&lt", ";", " ", "\n", "x", "é", "😀", "/", "\f", "\0", "`", "<br/>"],
             "csv": [",", ",", ";", "\t", "|", '"', '"', '""', "\n", "\n", " ", "a", "1", "-2.5", "3e4", "1E5", "é", "😀", "x y", "\\", "\0", "\x08", "'", "\ufeff", "-", "."]}

    # XML
    def xattrs(s, names=("id", "name", "class", "x:y", "é", "data-a", "xml:space")):
        out = ""
        for n in s.r.sample(names, s.pick(0, 0, 0, 1, 2, 3)):
            q = s.pick('"', "'"); v = s.pick("preserve", "default") if n == "xml:space" else s.word(4, ["&amp;", "&#x1F600;", ">", "/", "=", "\n", "\t", "'" if q == '"' else '"'])
            out += s.pick(" ", " ", "\n  ", "\t") + n + s.pick("=", "=", " = ") + q + v + q
        return out + s.pick("", "", " ", "\n")
    def xmisc(s): return s.pick("<!-- " + s.word(5, ["<a>", "'", '"', "&", ">", "- -"]).rstrip("-").replace("--", "- ") + " -->", "<?pi " + s.word(3, ["<", ">", "?"]).replace("?>", "") + " ?>", "<!---->")
    def xel(s, d):
        n = s.pick("a", "b", "item", "x:y", "é", "long-name.1", "g"); at = s.xattrs(); k = s.r.random()
        if k < .2: return f"<{n}{at}/>"
        end = f"</{n}{s.pick('', '', '', ' ', chr(10))}>"
        if d <= 0 or k < .45: return f"<{n}{at}>" + s.pick("", " ", "\n", s.word(9, ["&lt;", "&#10;", "&#xA;", "<![CDATA[ <x> ]] & ]]>", ">", '"', "'"]), "<![CDATA[]]>") + end
        kids = [s.xel(d - 1) if s.r.random() < .85 else s.xmisc() for _ in range(s.pick(1, 2, 3, 5))]
        gap = (lambda: s.ws()) if s.r.random() < .8 else (lambda: s.pick("", "x", " &amp; ", "\n"))
        return f"<{n}{at}>" + gap() + "".join(k + gap() for k in kids) + end
    def xml(s, big):
        out = s.pick("", '<?xml version="1.0"?>', '<?xml version="1.0" encoding="UTF-8"?>\n')
        if s.r.random() < .3: out += s.xmisc() + s.ws()
        if s.r.random() < .3: out += s.pick("<!DOCTYPE a>", '<!DOCTYPE plist PUBLIC "-//A//DTD > 1.0//EN" "http://x/y.dtd">', "<!DOCTYPE a [\n <!ENTITY e \"]>\">\n <!-- it's ]> -->\n <?p ]> ?>\n <!ELEMENT a (b|c)*>\n]>", "<!DOCTYPE a [ ] >") + s.ws()
        k = s.r.random()
        if k < .06: n = s.pick(38, 39, 40, 41, 42, 90); out += "<d>" * n + "<e/>" + "</d>" * n
        elif big: out += "<r>" + "".join(s.xel(3) + s.ws() for _ in range(150)) + "</r>"
        else: out += s.xel(s.pick(0, 1, 2, 3, 5))
        return out + s.ws() + (s.xmisc() if s.r.random() < .2 else "") + s.ws()

    # HTML
    def hattrs(s):
        out = ""
        for _ in range(s.pick(0, 0, 0, 1, 2, 4)):
            n = s.pick("id", "CLASS", "data-x", "@click", ":é", "href", "disabled")
            out += s.pick(" ", " ", "\n ", "\f") + n + s.pick("", '="' + s.word(4, ["&amp;", ">", "'", "<b>", "\n", "/", "="]) + '"', "='" + s.word(4, ['"', ">"]) + "'", "=" + s.pick("a", "a/b", "http://x/?q&amp;y", "1", "é😀"), " = x")
        return out + s.pick("", "", " ")
    def hnode(s, d):
        k = s.r.random(); w = s.word(6, [" ", "\n", "&nbsp;", "&#8212;", "<", "< ", "a<1", "&", "&copy", ">", '"', "'"])
        if k < .25 or d <= 0: return w.replace("<", "< ") if s.r.random() < .5 else w.replace("<", "")
        if k < .45:
            n = s.r.randint(1, 6); t = s.pick("h", "H"); body = "".join(s.pick(s.word(4, ["\n  ", " ", "&amp;"]), "<b>x</b>", "<a href='#q>'> t </a>", "<!-- <h1>c</h1> -->", "<br>") for _ in range(s.pick(0, 1, 2, 3)))
            return f"<{t}{n}{s.hattrs()}>{body}" + s.pick(f"</{t}{n}>", f"</{t}{n}>", f"</{t.lower()}{n} >", "")
        if k < .52: return "<!--" + s.pick("", ">", "->", " a -- b ", "<p>", "- ", "x--!", "<!-- ") + s.pick("-->", "-->", "--!>", "-->")
        if k < .58: return "<script" + s.hattrs() + ">" + s.pick("", "if (a<b && c>d) x('</p>');", "<!--\n x \n-->", "<!-- <script> a </script> b -->", "'</scriptx>'", "// é </style>", "<!-- </script", "<!--><script>") + s.pick("</script>", "</SCRIPT >", "</script\n>")
        if k < .62: return "<style>" + s.pick("a > b { c: d }", "/* </styl */", "<!-- x -->", "") + "</style>"
        if k < .66: n = s.pick("title", "textarea"); return f"<{n}>" + s.word(5, ["&amp;", "<b>", "</", "<!--"]) + f"</{n}>"
        if k < .7: return s.pick("<!DOCTYPE html>", "<br/>", "<img src=a.png />", "<!ELEMENT x>", "<?php echo 1 ?>", "</ x>", "<hr>", "<p/ a>")
        n = s.pick("div", "p", "SPAN", "my-el", "ul", "a", "h", "h7", "head", "header"); return f"<{n}{s.hattrs()}>" + "".join(s.hnode(d - 1) for _ in range(s.pick(1, 2, 4))) + s.pick(f"</{n}>", f"</{n}>", f"</{n} x=1>", "")
    def html(s, big): return s.pick("", "<!DOCTYPE html>\n", "<!doctype HTML PUBLIC '-//W3C//DTD'>") + "".join(s.hnode(3) for _ in range(300 if big else s.pick(1, 2, 5)))

    # CSV
    def csv(s, big):
        sep = s.pick(",", ",", ";", "\t", "|"); cols = s.pick(1, 2, 3, 5, 12); rows = 1500 if big else s.pick(1, 2, 4, 14)
        def cell():
            k = s.r.random()
            if k < .3: return s.pick("1", "-2", "3.5", "007", "1e5", "2.5e-3", "1.", ".5", "+1", "1e", "--1", "1,5", " 1", "1 ").replace(",", "" if sep == "," else ",")
            if k < .55: return '"' + s.word(5, ['""', sep, "\n", "\\", "\t", "\x01", ",", ";"]) + '"' + s.pick("", "", "", "", "x", ' "y"')
            if k < .6: return ""
            return s.word(4, ["\\", "\x08", "\x1f", "'", '"']).lstrip('"').replace(sep, "")
        return "\n".join("" if s.r.random() < .05 else sep.join(cell() for _ in range(max(1, cols + s.pick(0, 0, 0, 0, 1, -1)))) for _ in range(rows)) + s.pick("", "\n", "\n", "\n\n")

    def mutate(s, kind, doc):
        for _ in range(s.pick(1, 1, 1, 2, 4)):
            n = len(doc); a = s.r.randint(0, n); b = min(n, a + s.pick(1, 1, 2, 5, 30)); k = s.r.random()
            if k < .2: doc = doc[:a]
            elif k < .5: doc = doc[:a] + doc[b:]
            elif k < .85: doc = doc[:a] + s.r.choice(s.NOISE[kind]) + doc[a:]
            else: c = s.r.randint(b, n); e = min(n, c + s.pick(1, 3, 9)); doc = doc[:a] + doc[c:e] + doc[b:c] + doc[a:b] + doc[e:]
        return doc

    def document(s, kind):
        k = s.r.random(); big = s.r.random() < .01
        if k < .25: doc = "".join(s.r.choice(s.NOISE[kind]) for _ in range(s.pick(1, 2, 3, 5, 8, 15, 30, 70)))
        else:
            doc = getattr(s, kind)(big)
            if k < .6: doc = s.mutate(kind, doc)
        if s.r.random() < .03: doc = "\ufeff" + doc
        if s.r.random() < .05: doc = doc.replace("\n", s.pick("\r\n", "\r"))
        return doc.encode("utf-8", "surrogatepass").decode("utf-8", "ignore").encode()


# more outline lines than the limit of 5000, then a last one that must not show
LIMIT = {"json": b'{"k":{"a":[]}}\n' * 2600 + b'{"last":1}', "xml": b"<r>" + b"<a id='1'>\n<b/></a>" * 2600 + b"<last/></r>", "html": b"<h1>a</h1>\n<h2>b<h3>c" * 1700 + b"<h1>last</h1>", "csv": b'a,"b\n""c",1\n' * 9000}


def check_kind(binary, r, folder):
    """Names decide; clear content decides for unknown names. Contents whose kind the contract does not settle are left out."""
    known = r.random() < .6; body = r.choice(['{"a": 1}', '[{"a":1}]', '[["x"]]', " \n{\n \"a\":[]}", '<?xml version="1.0"?><a/>', "<!DOCTYPE html><p>", "<!doctype HTML>\n", "<html lang=en>", "plain text", "", "# head", "[main]\nkey=1\n", "[2026-01-02] start\n", "a,b\n1,2\n", "key: value"])
    if known: want, exts = r.choice(list(EXT.items())); ext = r.choice(exts.split()); name = r.choice(["a", "a.json", "é x", "b.csv", "x.tar"]) + "." + "".join(r.choice([c, c.upper()]) for c in ext)
    else:
        name = r.choice(["README", "a.unknown", "a.jsonx", "a.js", "a.htmlx", "a.xm", "conf", "a.webmanifests", "x.geojson.bak", "a.", "Makefile"]); b = body.strip()
        want = "json" if b[:1] == "{" or b[:2] in ("[{", "[[") else "xml" if b.startswith("<?xml") else "html" if b[:5].lower() in ("<html", "<!doc") else "text"
    path = os.path.join(folder, name)
    with open(path, "w") as f: f.write(body)
    q = run(binary, ["kind"], path); os.unlink(path)
    if q[0] != 0 or q[1] != want.encode() + b"\n": return name, body, f"kind: want {want}, got exit {q[0]} {q[1]!r}"
    return None


def shrink(binary, kind, raw, cmd, cat, path):
    """Shorter text with the same command and the same sort of failure; about 8 s at most."""
    end = time.monotonic() + 8; s = raw.decode()
    def fails(x): return any(c == cmd and e.split(":")[0] == cat for c, e in examine(binary, kind, x.encode(), path))
    size = max(1, len(s) // 2)
    while time.monotonic() < end:
        i, hit = 0, False
        while i < len(s) and time.monotonic() < end:
            x = s[:i] + s[i + size:]
            if fails(x): s, hit = x, True
            else: i += size
        if size == 1 and not hit: break
        size = max(1, size // 2) if not hit or size > 1 else 1
    return s.encode()


def worker(job):
    binary, kinds, seed, index, seconds, folder = job
    folder = tempfile.mkdtemp(dir=folder); end = time.monotonic() + seconds; n = collections.Counter(); size = 0; fails = {}; tally = collections.Counter(); i = 0
    while time.monotonic() < end:
        s = f"{seed}:{index}:{i}"; r = random.Random(s); kind = kinds[i % len(kinds)]; i += 1; n[kind] += 1
        if kind == "kind":
            e = check_kind(binary, r, folder)
            if e and ("kind", "kind") not in fails: fails["kind", "kind"] = [1, s, e[1].encode(), f"file name {e[0]!r}: {e[2]}"]
            elif e: fails["kind", "kind"][0] += 1
            continue
        raw = Gen(r).document(kind) if index or i > len(kinds) else LIMIT[kind]; size += len(raw); path = f"{folder}/c.{kind}"
        for cmd, e in examine(binary, kind, raw, path, tally):
            cat = e.split(":")[0]; key = (kind, cmd, cat)
            if key in fails: fails[key][0] += 1; continue
            small = shrink(binary, kind, raw, cmd, cat, path + "s." + kind)
            again = [x for c, x in examine(binary, kind, small, path + "s." + kind) if c == cmd and x.split(":")[0] == cat]
            fails[key] = [1, s, small if again else raw, again[0] if again else e]
    return n, size, fails, tally


# ---------------------------------------------------------------- hostile
def hostile_list():
    """name, kind, f(n) -> about n bytes"""
    rep = lambda s: (lambda n: s * max(1, n // len(s)))
    L = [("json " + a, "json", f) for a, f in {
        "deep [": rep(b"["), "deep [ closed": lambda n: b"[" * (n // 2) + b"]" * (n // 2), 'deep {"a":': rep(b'{"a":'), "deep object closed": lambda n: b'{"a":' * (n // 6) + b"1" + b"}" * (n // 6),
        "] only": rep(b"]"), "quotes": rep(b'"'), "open strings": rep(b'"\n'), "one string": lambda n: b'"' + b"a" * n + b'"', "one string, no end": lambda n: b'"' + b"a" * n, "backslashes": lambda n: b'"' + b"\\" * n + b'"', "escapes": lambda n: b'"' + b"\\n" * (n // 2) + b'"',
        "bad escapes": lambda n: b'"' + b"\\x" * (n // 2) + b'"', "\\u": lambda n: b'"' + b"\\u" * (n // 2), "one number": rep(b"1"), "minus": rep(b"-"), "1e1e": rep(b"1e"), "/*": rep(b"/*"), "/* /": rep(b"/ "), "//": rep(b"//\n"), "commas": rep(b","), "[,": rep(b"[,"),
        "[1,]": rep(b"[1,]"), "colons": rep(b":"), "one row": lambda n: b"[" + b"1," * (n // 2) + b"1]", "keys depth 1": lambda n: b"{" + b'"a":1,' * (n // 6) + b'"a":1}', "empty pairs": lambda n: b"[" + b"[]," * (n // 3) + b"{}]", "key with no value": lambda n: b"{" + b'"a",' * (n // 4),
        "words": rep(b"true "), "bad words": rep(b"tru "), "one bad word": rep(b"x"), "é": rep("é".encode()), "NUL": rep(b"\0"), "BOM": rep(BOM), "blanks": rep(b" "), "LF": rep(b"\n"), "CR": rep(b"\r"), "CRLF rows": rep(b'{"a":1}\r\n'), "rows": rep(b'{"a":{"b":[1,"\\n"]}}\n'), "long key titles": lambda n: b'{"' + b"k" * n + b'":{}}', "deep keys": rep(b'[{"a":'),
        "deep long lines": lambda n: b"[" * 1000 + b"1," * (n // 2) + b"1" + b"]" * 1000}.items()]
    L += [("xml " + a, "xml", f) for a, f in {
        "deep <a>": rep(b"<a>"), "deep closed": lambda n: b"<a>" * (n // 7) + b"</a>" * (n // 7), "deep long names": lambda n: b"".join(b"<" + b"n" * 1000 + b">" for _ in range(n // 1002)), "</a>": rep(b"</a>"), "wrong ends": lambda n: b"<a>" * (n // 7) + b"</b>" * (n // 7), "<": rep(b"<"), "<!--": rep(b"<!--"), "<!-- -": rep(b"<!-- -"), "<![CDATA[": rep(b"<![CDATA["), "]]": lambda n: b"<a><![CDATA[" + b"]" * n,
        "<?": rep(b"<?"), "<!DOCTYPE": rep(b"<!DOCTYPE "), "<!DOCTYPE a[": rep(b"<!DOCTYPE a[<!"), "doctype quotes": lambda n: b"<!DOCTYPE a [" + b"<!E '>'>" * (n // 8), "attributes": lambda n: b"<a " + b"".join(b"a%d='' " % i for i in range(n // 11)) + b"/>", "same attributes": lambda n: b"<a " + b"a='' " * (n // 5) + b"/>", "attributes, no value": lambda n: b"<a " + b"b " * (n // 2) + b">",
        "attribute names, one prefix": lambda n: b"<a " + b"".join(b"x" * 200 + b"%07d='' " % i for i in range(n // 211)) + b"/>", "colliding short names": lambda n: b"<r>" + b"".join(b"<a b='' c='' d='' e=''/>" for i in range(n // 25)) + b"</r>",
        "one name": lambda n: b"<" + b"a" * n, "one attribute name": lambda n: b"<a " + b"b" * n + b"='1'/>", "one value": lambda n: b"<a b='" + b"c" * n + b"'/>", "value, no end": rep(b"<a b='"), "value \" no end": lambda n: b"<a b=\"'" + b"<a b='" * (n // 6), "&": lambda n: b"<a>" + b"&" * n + b"</a>", "&amp;": lambda n: b"<a>" + b"&amp;" * (n // 5) + b"</a>", "& no ;": lambda n: b"<a>&" + b"a" * n + b"</a>",
        "children": lambda n: b"<r>" + b"<a/>" * (n // 4) + b"</r>", "ids": lambda n: b"<r>" + b"<a id='x'/>\n" * (n // 12) + b"</r>", "roots": rep(b"<a/>"), "comments": lambda n: b"<r>" + b"<!--c-->" * (n // 8) + b"</r>", "text": rep(b"x"), "NUL": rep(b"\0"), "BOM": rep(BOM), "LF": rep(b"\n"), "CR": rep(b"\r"), "CRLF": lambda n: b"<r>\r\n" + b"<a>x</a>\r\n" * (n // 10) + b"</r>",
        "long root name": lambda n: b"<" + b"r" * (n // 3) + b">" + b"</" + b"r" * (n // 3) + b">", "deep, wide lines": lambda n: b"<d>" * 500 + b"<a/>" * (n // 4) + b"</d>" * 500, "id long": lambda n: b"<a id='" + b"\t" * n + b"'/>", "4 byte": lambda n: b"<a>" + "😀".encode() * (n // 4) + b"</a>", "same end name": lambda n: b"<a>" + b"</b>" * (n // 4)}.items()]
    # f(4n) has n attributes, so the default is a million. (unique): tidy must accept; (twice): the last name is the first one again
    many = lambda form, twice: (lambda n: b"<a" + b"".join(b" " + form(i) + b"=''" for i in range(n // 4)) + (b" " + form(0) + b"=''" if twice else b"") + b"/>")
    forms = {"long prefix": lambda i: b"attribute-with-a-long-common-prefix-%07d" % i, "long suffix": lambda i: b"a%07d-attribute-with-a-long-common-suffix" % i, "middle": lambda i: b"attribute-with-%07d-in-the-middle" % i, "short": lambda i: b"a%x" % i,
             }
    def apart(n, twice):                         # each name differs from the base in one byte only: 255 places, 25 letters
        names = [b"a" * k + c + b"a" * (255 - k) for k in range(1, 255) for c in (bytes([x]) for x in b"bcdefghijklmnopqrstuvwxyz")][:n // 256]
        return b"<a" + b"".join(b" " + x + b"=''" for x in names + names[:1] * twice) + b"/>"
    for tw in (False, True):
        tag = " (twice)" if tw else " (unique)"
        L += [("xml million attributes, " + k + tag, "xml", many(f, tw)) for k, f in forms.items()]
        L.append(("xml attributes one byte apart" + tag, "xml", lambda n, tw=tw: apart(n, tw)))
    L += [("html " + a, "html", f) for a, f in {
        "<": rep(b"<"), "</": rep(b"</"), "<h1>": rep(b"<h1>"), "<h1>x": rep(b"<h1>x"), "heading, no end": lambda n: b"<h1>" + b"x <b>y</b>" * (n // 10), "heading of blanks": lambda n: b"<h1>" + b" " * n + b"x</h1>", "wrong heading ends": lambda n: b"<h1>x" + b"</h2>" * (n // 5), "<!--": rep(b"<!--"), "<!--->": rep(b"<!--->"), "dashes": lambda n: b"<!--" + b"-" * n, "--!": lambda n: b"<!--" + b"--!" * (n // 3), "<script>": rep(b"<script>"), "script <!--<script": lambda n: b"<script>" + b"<!--<script>" * (n // 12),
        "script </script": lambda n: b"<script>" + b"</script" * (n // 8), "script </": lambda n: b"<script>" + b"</" * (n // 2), "script closed": rep(b"<script></script>"), "title &": lambda n: b"<title>" + b"&" * n, "title </title": rep(b"<title>&lt;</title"), "textarea": rep(b"<textarea></textarea>"), "style <": lambda n: b"<style>" + b"<" * n, "<a ": rep(b"<a "), "attributes": lambda n: b"<a" + b" b" * (n // 2) + b">", "attributes =": lambda n: b"<a" + b" b=c" * (n // 4) + b">", "a = = =": lambda n: b"<a " + b"= " * (n // 2) + b">",
        "value, no end": rep(b"<a b='"), 'value " and \'': rep(b"<a b=\"<a c='"), "/": lambda n: b"<a" + b"/" * n + b">", "&": rep(b"&"), "&a": rep(b"&a"), "&amp;": rep(b"&amp;"), "& long": lambda n: b"&" + b"a" * n, "<!": rep(b"<!"), "<?": rep(b"<?"), "<!doctype": rep(b"<!doctype "), "one name": lambda n: b"<" + b"a" * n, "text": rep(b"x"), "NUL": rep(b"\0"), "BOM": rep(BOM), "CR": rep(b"\r"), "FF": rep(b"\x0c"), "<![CDATA[": rep(b"<![CDATA["), "svg cdata": lambda n: b"<svg>" + b"<![CDATA[" * (n // 9), "h tabs": rep(b"<h2>\t\n</h2>\n"), "nested tags in heading": lambda n: b"<h1>" + b"<b>" * (n // 3) + b"</h1>"}.items()]
    L += [("csv " + a, "csv", f) for a, f in {
        "commas": rep(b","), "quotes": rep(b'"'), "one quoted, no end": lambda n: b'"' + b"a" * n, "a,\" no end": rep(b'a,"\n'), '""': lambda n: b'"' + b'""' * (n // 2) + b'"', "one cell": rep(b"a"), "one row": rep(b"a,1,"), "LF": rep(b"\n"), "CR": rep(b"\r"), "CRLF": rep(b"a,1\r\n"), "rows of 1": rep(b"1\n"), "digits": rep(b"1"), "1e": rep(b"1e"), "1.": rep(b"1."), "-": rep(b"-,"), "all separators": rep(b",;\t|"), "quoted rows": rep(b'"a\n""b",2\n'), "NUL": rep(b"\0"), "control bytes": rep(b"\x01"), "BOM": rep(BOM), "4 byte": rep("😀,".encode()),
        "blank, then rows": lambda n: b"\n" * (n // 2) + b"a;b\n" * (n // 8), "quote after text": rep(b'a"b,'), "quote after quote": rep(b'"a"b"c",'), "10 long lines": lambda n: (b"a|" * (n // 24) + b"\n") * 12, "\\": rep(b"\\")}.items()]
    small = {"empty": b"", "one byte": b"<", "one quote": b'"', "BOM only": BOM, "BOM + LF": BOM + b"\n", "one CR": b"\r", "NUL": b"\0"}
    for kind in ("json", "xml", "html", "csv"): L += [(f"{kind} {a}", kind, b) for a, b in small.items()]
    return L


def hostile_one(job):
    binary, name, kind, cmd, n, limit, folder = job; make = dict((x[0], x[2]) for x in hostile_list())[name]; folder = tempfile.mkdtemp(dir=folder); path = f"{folder}/h.{kind}"; got = []; peak = 0
    if isinstance(make, bytes): sizes = [make]
    else: sizes = [make(n), make(4 * n)]
    for data in sizes:
        with open(path, "wb") as f: f.write(data)
        best = None; must = {"(unique)": 0, "(twice)": 2}.get(name.split()[-1]) if cmd == "tidy" else None
        for _ in range(3 if len(sizes) == 2 else 1):
            r = run(binary, [cmd], path, limit); e = one_line_error(r)
            if e: return name, cmd, got, r[4], len(data), e
            if r[0] == 2 and (cmd != "tidy" or b"well formed" not in r[2] and b"no tidy text" not in r[2]): return name, cmd, got, r[4], len(data), f"refused: exit 2 {r[2][:90]!r}"
            if must is not None and r[0] != must: return name, cmd, got, r[4], len(data), f"attributes: tidy exit {r[0]}, want {must}"
            best = r[3] if best is None else min(best, r[3])
            if best > 2: break
        got.append(best); peak = r[4]
        e = None
        if cmd == "marks": e = expand(r[1], len(normal(data)))[1]
        if cmd == "outline" and kind != "csv": e = parse_outline(Model(normal(data)), r[1], kind)[1]
        if e: return name, cmd, got, peak, len(data), "format: " + e
    for p in os.listdir(folder): os.unlink(f"{folder}/{p}")
    # under 20 ms at 4n the clock says nothing about growth
    if len(got) == 2 and got[1] > .02 and got[1] / max(got[0], .001) > 6: return name, cmd, got, peak, len(sizes[-1]), f"growth: {got[1] / got[0]:.1f} times the time for 4 times the text"
    return name, cmd, got, peak, len(sizes[-1]), None


def save(name, kind, data, text):
    os.makedirs(FAILURES, exist_ok=True); base = f"{FAILURES}/{re.sub('[^a-z0-9]+', '-', name.lower())}-{hashlib.sha256(data).hexdigest()[:8]}"
    with open(f"{base}.{kind}", "wb") as f: f.write(data)
    with open(base + ".why", "w") as f: f.write(text + "\n")
    return f"{base}.{kind}"


# ---------------------------------------------------------------- models against the stdlib
class Parse(HTMLParser):
    def __init__(s): super().__init__(convert_charrefs=False); s.ev = []
    def handle_starttag(s, n, a): s.ev.append(("s", n, [x[0] for x in a]))
    def handle_endtag(s, n): s.ev.append(("e", n))
    def handle_startendtag(s, n, a): s.handle_starttag(n, a)
    def handle_comment(s, d): s.ev.append(("c",))
    def handle_decl(s, d): s.ev.append(("d",))
    def unknown_decl(s, d): s.ev.append(("c",))
    def handle_pi(s, d): s.ev.append(("c",))


def selftest(seconds, seed):
    end = time.monotonic() + seconds; n = collections.Counter(); bad = collections.Counter(); i = 0; pycsv.field_size_limit(1 << 30)
    def miss(kind, why, doc, s):
        bad[kind, why] += 1
        if bad[kind, why] <= 3: print(f"MISMATCH {kind} {why} seed {s}: {doc[:300]!r}")
    while time.monotonic() < end:
        s = f"{seed}:self:{i}"; kind = ("json", "xml", "html", "csv")[i % 4]; i += 1; t = normal(Gen(random.Random(s)).document(kind)); n[kind] += 1
        if kind == "json":
            m = json_model(t)
            try: v = j_values(t); good = True
            except (ValueError, ZeroDivisionError): good = False
            except RecursionError: continue
            joined = re.search(rb"(?:[0-9]|true|false|null)(?:-?[0-9]|true|false|null)", t)       # 01 and 1true: json reads two values, the contract says error
            if m.status != "gray" and good != (m.status == "ok") and not (good and joined): miss(kind, f"json says {good}, model {m.status}", t, s)
            n["json " + m.status] += 1
            if m.status == "ok":
                if j_values(m.tidy) != v: miss(kind, "other data", t, s)
                if json_model(m.tidy).tidy != m.tidy: miss(kind, "tidy of tidy", t, s)
                def twice(x): return isinstance(x, tuple) and (len({k for k, _ in x[1]}) < len(x[1]) or any(twice(y) for _, y in x[1])) or isinstance(x, list) and any(map(twice, x))
                if len(v) == 1 and b"\\" not in t and b"  " * 40 not in m.tidy and not twice(v[0]) and not re.search(rb"[eE][+]?[0-9]{3}", t):   # the layout by json.dumps itself, number bytes left out
                    n["json layout compared"] += 1; bare = lambda b: re.sub(rb"[-+.0-9eE]", b"", b)
                    if bare(json.dumps(json.loads(t.decode("utf-8-sig")), indent=2, ensure_ascii=False).encode() + b"\n") != bare(m.tidy): miss(kind, "layout", t, s)
        elif kind == "xml":
            m = xml_model(t); n["xml " + m.status] += 1
            try: v = x_tree(t); good = True
            except (expat.ExpatError, LookupError, ValueError) as e: good = False; why = str(e)
            if good and m.status == "bad": miss(kind, "expat takes it, the model does not", t, s)
            if not good and m.status == "ok" and not re.search(r"undefined entity|invalid token|XML or text decl|reference to invalid char|syntax error|illegal character|unbound prefix|illegal parameter", why): miss(kind, "expat: " + why.split(":")[0], t, s)
            if good and m.tidy is not None:
                if x_tree(m.tidy) != v: miss(kind, "other data", t, s)
                if xml_model(m.tidy).tidy != m.tidy: miss(kind, "tidy of tidy", t, s)
        elif kind == "html":
            m = html_model(t)
            if m.stop < m.n or re.search(rb"<script[^>]*>(?:(?!</script).)*<!--|<(?:script|style|title|textarea)[^>]*/>|&#x?[0-9a-f]*(?![0-9a-f;])|</(?:script|style|title|textarea)(?![\s/>])", t, re.I | re.S): continue     # html.parser has no script escape states, takes <script/> as empty, and waits at a cut &#1
            q = Parse(); q.feed(t[m.start:].decode()); q.close(); n["html compared"] += 1
            want = [x if len(x) < 2 else (x[0], x[1].decode("utf-8", "replace").lower(), *([[a.decode("utf-8", "replace").lower() for a in x[2]]] if len(x) > 2 else [])) for x in m.events if x[0] not in "tr"]
            got = [(x[0], x[1].lower(), *([[a.lower() for a in x[2]]] if len(x) > 2 else [])) if len(x) > 1 else x for x in q.ev]
            if want != got:
                k = next((k for k in range(min(len(want), len(got))) if want[k] != got[k]), min(len(want), len(got)))
                miss(kind, "events", t, s)
                if bad[kind, "events"] <= 3: print("   model", want[k:k + 2], "html.parser", got[k:k + 2])
        else:
            for sep in set(c_seps(t, 0).values()):
                m = csv_model(t, sep); u = t[m.start:].decode()
                want = [x for x in pycsv.reader(io.StringIO(u, newline="\n"), delimiter=chr(sep))]
                got = [json.loads(x) for x in m.tidy.decode().split("\n")[:-1]]
                if want != got: miss(kind, "rows", t, s)
    print("cases", dict(n)); print("mismatches", dict(bad) or "none")
    return 1 if bad else 0


def main():
    p = argparse.ArgumentParser(); p.add_argument("bin", nargs="?"); p.add_argument("--seconds", type=float, default=60); p.add_argument("--seed", type=int); p.add_argument("--jobs", type=int, default=4)
    p.add_argument("--only", default="json,xml,html,csv,kind"); p.add_argument("--hostile", action="store_true"); p.add_argument("--selftest", action="store_true")
    p.add_argument("--size", type=int, default=1 << 20, help="hostile: n in bytes"); p.add_argument("--limit", type=float, default=10, help="hostile: seconds for one run"); p.add_argument("--case", default="", help="hostile: only names with this text"); p.add_argument("--file", help="check one file and stop")
    o = p.parse_args(); seed = o.seed if o.seed is not None else random.SystemRandom().randrange(10 ** 6)
    if o.selftest: sys.exit(selftest(o.seconds, seed))
    if not o.bin: p.error("BIN is missing")
    binary = os.path.abspath(o.bin); kinds = o.only.split(",")
    if not os.access(binary, os.X_OK): sys.exit(f"no binary at {binary}")
    with tempfile.TemporaryDirectory(prefix="formats-", dir=os.environ.get("MEDIT_SCRATCH")) as folder, multiprocessing.Pool(o.jobs) as pool:
        ready = []
        for k in kinds:
            if k == "kind": ready.append(k); continue
            path = f"{folder}/p.{k}"; open(path, "w").write({"json": "1", "csv": "1"}.get(k, "<a/>")); r = run(binary, ["marks"], path)
            if b"is not built" in r[2]: print(f"{k}: the module is not built, left out")
            else: ready.append(k)
        if o.file:
            kind = kinds[0]; raw = open(o.file, "rb").read(); bad = examine(binary, kind, raw, f"{folder}/f.{kind}")
            for c, e in bad: print(f"{c}: {e}")
            sys.exit(1 if bad else 0)
        if not ready: sys.exit("nothing to check")
        if o.hostile:
            jobs = [(binary, n, k, c, o.size, o.limit, folder) for n, k, _ in hostile_list() if k in ready and o.case in n for c in ("marks", "outline", "tidy") if not (c == "tidy" and k == "html" or c == "outline" and k == "csv")]
            rows = []; bad = 0
            for name, cmd, got, peak, size, e in pool.imap_unordered(hostile_one, jobs):
                rows.append((got[-1] if got else 0, name, cmd, got, peak, size, e))
                if e:
                    bad += 1; print(f"FAIL {name} / {cmd} at {size} bytes: {e}", flush=True)
                    if size < 100: save(f"hostile {name} {cmd}", name.split()[0], dict((x[0], x[2]) for x in hostile_list())[name], e)
            rows.sort(key=lambda x: -x[0]); big = [r for r in rows if r[5] > 100000]
            print(f"\n{len(rows)} hostile runs, {bad} failures, n = {o.size} and 4n. Slowest:")
            for t, name, cmd, got, peak, size, e in rows[:6]: print(f"  {t:7.3f} s  {' -> '.join(f'{x:.3f}' for x in got):16} {name} / {cmd}")
            print("Most memory for each text byte:")
            for r in sorted(big, key=lambda r: -r[4] / r[5])[:6]: print(f"  {r[4] / r[5]:6.0f} B/B  {r[4] / 1e6:6.0f} MB  {r[1]} / {r[2]}")
            sys.exit(1 if bad else 0)
        start = time.monotonic(); total = collections.Counter(); size = 0; fails = {}; tally = collections.Counter()
        for n, z, f, y in pool.imap_unordered(worker, [(binary, ready, seed, j, o.seconds, folder) for j in range(o.jobs)]):
            total += n; size += z; tally += y
            for k, v in f.items():
                if k in fails: v[0] += fails[k][0]; v = v if len(v[2]) < len(fails[k][2]) else [v[0], *fails[k][1:]]
                fails[k] = v
    print(f"seed {seed}, {sum(total.values())} documents ({size / 1e6:.1f} MB) in {time.monotonic() - start:.0f} s: " + ", ".join(f"{k} {total[k]}" for k in ready))
    for k, v in tally.items(): print(f"  note: {k}: {v}")
    for k, (count, s, raw, e) in sorted(fails.items(), key=lambda x: str(x[0])):
        path = save("-".join(k), k[0] if k[0] != "kind" else "txt", raw, f"seed {s}\n{e}"); print(f"FAIL {' '.join(k)}: {count} times, seed {s}\n     {raw[:160]!r}\n     {e[:700]}\n     {path}")
    print("PASS" if not fails else f"{len(fails)} kinds of failure")
    sys.exit(1 if fails else 0)


if __name__ == "__main__": main()
