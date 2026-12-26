#!/usr/bin/env python3
"""test_nodes.py [BIN] [SECONDS] [SEED]: `medit tree` against models: JSON a tokenizer in Python, XML expat, HTML fixed cases and rules
that each tree must keep. Then hostile texts with a time limit."""
import json, os, random, re, subprocess, sys, tempfile, time
import xml.parsers.expat as expat

HERE = os.path.dirname(os.path.abspath(__file__))
BIN = sys.argv[1] if len(sys.argv) > 1 else os.path.join(HERE, 'bin', 'medit')
SECONDS = float(sys.argv[2]) if len(sys.argv) > 2 else 15
R = random.Random(int(sys.argv[3]) if len(sys.argv) > 3 else 1)
OBJ, ARR, VAL, ELEM, TEXT, NOTE = 1, 2, 3, 4, 5, 6
TMP = tempfile.mkdtemp()


def tree(data, ext, bench=False):
    p = os.path.join(TMP, 'case.' + ext)
    open(p, 'wb').write(data)
    r = subprocess.run([BIN] + (['bench', 'tree', '1', p] if bench else ['tree', p]), capture_output=True)
    if r.returncode:
        return r.returncode if r.returncode < 0 else None
    return [tuple(map(int, l.split(b'\t'))) for l in r.stdout.splitlines()]


def json_model(t):
    out, stack, key = [], [], None
    tokens = re.compile(rb'"(?:[^"\\]|\\.)*"|//[^\n]*|/\*.*?\*/|[{}\[\],:]|[^\s{}\[\],:"/]+', re.S)
    for m in tokens.finditer(t, 3 if t[:3] == b'\xef\xbb\xbf' else 0):
        s, a, b = m.group(), m.start(), m.end()
        if s[:1] == b'/' or s in (b',', b':'):
            continue
        if s in (b'}', b']'):
            out[stack.pop()][4] = b
            continue
        if s[:1] == b'"' and key is None and stack and out[stack[-1]][1] == OBJ:
            key = a
            continue
        kind = {b'{': OBJ, b'[': ARR}.get(s, VAL)
        if stack:
            out[stack[-1]][5] += 1
        out.append([min(len(stack), 255), kind, a if key is None else key, a, b, 0])
        key = None
        if kind != VAL:
            stack.append(len(out) - 1)
    return [tuple(x) for x in out]


def xml_model(t):
    """nodes from the events of expat: it gives the place of each event"""
    out, stack, ev = [], [], []
    p = expat.ParserCreate()
    p.buffer_text = False
    p.StartElementHandler = lambda n, a: ev.append(('s', p.CurrentByteIndex))
    p.EndElementHandler = lambda n: ev.append(('e', p.CurrentByteIndex))
    p.CharacterDataHandler = lambda d: ev.append(('t', p.CurrentByteIndex))
    p.StartCdataSectionHandler = lambda: ev.append(('c', p.CurrentByteIndex))
    p.EndCdataSectionHandler = lambda: ev.append(('C', p.CurrentByteIndex))
    p.CommentHandler = lambda d: ev.append(('n', p.CurrentByteIndex))
    p.ProcessingInstructionHandler = lambda a, b: ev.append(('n', p.CurrentByteIndex))
    p.XmlDeclHandler = lambda *a: ev.append(('n', p.CurrentByteIndex))
    p.Parse(t, True)
    def tag_end(a):
        return re.compile(rb'<(?:[^"\'>]|"[^"]*"|\'[^\']*\')*>').match(t, a).end()
    def add(kind, a, v, b):
        if stack:
            out[stack[-1]][5] += 1
        out.append([min(len(stack), 255), kind, a, v, b, 0])
    i = 0
    text = None
    def flush(end):
        nonlocal text
        if text is not None:
            s = t[text:end]
            if s.strip():
                a = text + len(s) - len(s.lstrip())
                add(TEXT, a, a, text + len(s.rstrip()))
            text = None
    in_c = False
    for i, (k, a) in enumerate(ev):
        if k == 't':
            if not in_c and text is None:
                text = a
            continue
        if k == 'C':
            in_c = False
            out[-1][4] = a + 3
            continue
        flush(a)
        if k == 's':
            e = tag_end(a)
            add(ELEM, a, e, e)
            stack.append(len(out) - 1)
        elif k == 'e':
            n = stack.pop()
            x = out[n]
            x[4] = x[3] if t[x[3] - 2:x[3]] == b'/>' else tag_end(a)
            if x[5] == 1 and n == len(out) - 2 and out[-1][1] == TEXT:
                out.pop()
                x[5] = 0
        elif k == 'c':
            add(TEXT, a, a, 0)
            in_c = True
        else:
            end = {b'<!': b'-->', b'<?': b'?>'}[t[a:a + 2]]
            add(NOTE, a, a, t.index(end, a) + len(end))
    return [tuple(x) for x in out]


STR = ['', 'a', 'key', 'é😀', '"', '\\', '\n', '}{][,:', '//', '/*', 'x' * 15, 'y' * 16, 'z' * 40]


def rjson(d=0):
    k = R.random()
    if d > 5 or k < .45:
        return R.choice([None, True, False, 0, -1.5e30, 12345678901234567890, R.choice(STR), R.choice(STR) + R.choice(STR)])
    n = R.choice([0, 1, 1, 2, 3, 9])
    return [rjson(d + 1) for _ in range(n)] if k < .7 else {R.choice(STR) + str(i): rjson(d + 1) for i in range(n)}


def json_case():
    s = '\n'.join(json.dumps(rjson(), ensure_ascii=R.random() < .5, indent=R.choice([None, None, 1, 4, '\t']),
                             separators=R.choice([None, (',', ':'), (' , ', ' : ')])) for _ in range(R.choice([1, 1, 1, 2, 5])))
    if R.random() < .1:
        s = '/* "a": [ */ ' + s + ' // }'
    return R.choice([b'', b'', b'\xef\xbb\xbf']) + s.encode()


def rxml(d=0):
    n = R.choice(['a', 'b', 'li', 'p', 'long-name.x:y', 'é'])
    at = ''.join(' %s=%s' % (k, R.choice(['"1"', "'>'", '"/>"', '""', "' \" '"])) for k in R.sample(['x', 'y', 'id', 'zz'], R.choice([0, 0, 1, 3])))
    if d > 6 or R.random() < .2:
        return '<%s%s%s/>' % (n, at, R.choice(['', ' ', '\n']))
    kid = lambda: R.choice([lambda: rxml(d + 1)] * 3 + [lambda: R.choice([' ', '\n  ', 'text', ' t &amp; u ', '&lt;', 'é' * 9, '>'])] * 3 +
                           [lambda: R.choice(['<!---->', '<!-- <a> > -->', '<?pi?>', '<?pi a>b?>', '<![CDATA[]]>', '<![CDATA[<a>]]]>', '<![CDATA[x]]>'])])()
    return '<%s%s>%s</%s%s>' % (n, at, ''.join(kid() for _ in range(R.choice([0, 1, 1, 2, 5]))), n, R.choice(['', ' ']))


def xml_case():
    return (R.choice(['', '\ufeff', '<?xml version="1.0"?>\n']) + R.choice(['', '<!--a--><!--b-->', '<?p?>\n']) + rxml() + R.choice(['', '\n', '<!--z-->'])).encode()


def html_case():
    names = ['p', 'li', 'ul', 'td', 'tr', 'table', 'div', 'b', 'br', 'IMG', 'script', 'style', 'title', 'textarea', 'dd', 'option', 'body', 'head', 'blockquote', 'x']
    out = []
    for _ in range(R.randrange(40)):
        n = R.choice(names)
        out.append(R.choice(['<%s>' % n] * 6 + ['</%s>' % n] * 5 + ['<%s a="<b>">' % n, '<%s x=/>' % n, '<%s/>' % n, 'text', ' ', '<', '<<p', '</', '</>', '<!--', '-->', '--!>',
                                                                  '<!-->', '<!--a-->', '<!x>', '<?x>', '<!doctype html>', '<![CDATA[a]]>', '&amp;', '"', 'é']))
    return ''.join(out).encode()


def rules(t, n):
    """what each tree keeps, whatever the text: order, children inside parents, counts, all text but blanks and end tags is in a node"""
    stack, kids, last = [], [0] * len(n), -1
    for i, (d, k, a, v, b, c) in enumerate(n):
        assert a > last and a <= v <= b <= len(t), ('order', i)
        last = a
        del stack[min(d, len(stack)):]
        assert d == len(stack) or d == 255, ('depth', i)
        if stack:
            p = stack[-1]
            kids[p] += 1
            assert n[p][3] <= a and b <= n[p][4], ('inside', i)
            if i and n[i - 1][0] >= d:
                j = i - 1
                while n[j][0] > d:
                    j -= 1
                assert n[j][4] <= a, ('siblings', i)
        stack.append(i)
    assert kids == [x[5] for x in n], 'counts'


HTML = [
    ('<p>a<p>b', 'p[a] p[b]'),
    ('<ul><li>a<li>b<ul><li>c</ul><li>d</ul>', 'ul(li[a] li("b" ul(li[c])) li[d])'),
    ('<table><tr><td>1<td>2<tr><th>3</table>x', 'table(tr(td[1] td[2]) tr(th[3])) "x"'),
    ('<table><caption>c</caption><thead><tr><td>1<tbody><tr><td>2</table>', 'table(caption[c] thead(tr(td[1])) tbody(tr(td[2])))'),
    ('<dl><dt>a<dd>b<dt>c</dl>', 'dl(dt[a] dd[b] dt[c])'),
    ('<select><option>a<option selected>b</select>', 'select(option[a] option[b])'),
    ('<DIV>a<BR>b</div>c', 'DIV("a" BR[] "b") "c"'),
    ('a</b>c</i>', '"a" "c"'),
    ('<b><i>x</b>y', 'b(i[x]) "y"'),
    ('<html><head><title>t</title><body>x</html>', 'html(head(title[t]) body[x])'),
    ('<script>if (a < b) "</p>"; "<!--x-->"</script><p>z', 'script[if (a < b) "</p>"; "<!--x-->"] p[z]'),
    ('<style>a>b{}</style><textarea><b>x</textarea>', 'style[a>b{}] textarea[<b>x]'),
    ('<svg><path d="M0"/><path/></svg>', 'svg(path[] path[])'),
    ('<p>a<div>b</div>c</p>d', 'p[a] div[b] "c" "d"'),
    ('<!-->a<!--b--!>c<!x>d', '# "a" # "c" # "d"'),
    ('<!--a--><!--b--><!-- > -- > -->', '# # #'),
    ('<a href="x>y" title=\'<b>\'>z</a>', 'a[z]'),
    ('<p', '"<p"'),
    ('<div><table><tr><td></div>x</td></tr></table>y</div>', 'div(table(tr(td[</div>x])) "y")'),
    ('<table><tr><td><b>x</table>y', 'table(tr(td(b[x]))) "y"'),
    ('<table><tr><td><table><tr><td>x</tr></td></table></tr></table>y', 'table(tr(td(table(tr(td[x]))))) "y"'),
    ('x < y', '"x < y"'),
    ('<blockquote>a<p>b</blockquote>c', 'blockquote("a" p[b]) "c"'),
    ('', ''),
    (' \n\t ', ''),
]


def show(t, n):
    """the tree in the short form of the table above"""
    out, depth = [], 0
    for i, (d, k, a, v, b, c) in enumerate(n):
        while depth > d:
            out.append(') ')
            depth -= 1
        if k == ELEM:
            out.append(re.match(r'<([^\s/>]+)', t[a:]).group(1))
            if c:
                out.append('(')
                depth += 1
            else:
                out.append('[%s] ' % re.sub(r'</[^<>]*>$', '', t[v:b]))
        else:
            out.append('# ' if k == NOTE else '"%s" ' % t[a:b])
    out.append(')' * depth)
    return re.sub(r' +\)', ')', re.sub(r'\) *(?=[^)\s])', ') ', ''.join(out))).strip()


bad = 0


def fail(what, t, *more):
    global bad
    bad += 1
    if bad < 6:
        print('FAIL', what, t[:200], *more, sep='\n  ')


for t, want in HTML:
    n = tree(t.encode(), 'html')
    got = show(t, n) if isinstance(n, list) else n
    if got != want:
        fail('html', t, 'want ' + want, 'got  ' + str(got))
for t, ext in ((b'{"a":1', 'json'), (b'<a>', 'xml'), (b'# x', 'md'), (b'x', 'txt'), (b'a,b', 'csv')):
    if tree(t, ext) is not None:
        fail('must refuse', t)
end = time.time() + SECONDS
count = 0
while time.time() < end:
    count += 1
    for make, model, ext in ((json_case, json_model, 'json'), (xml_case, xml_model, 'xml'), (html_case, None, 'html')):
        t = make()
        got = tree(t, ext)
        if model:
            want = model(t)
            if got != want:
                k = next((i for i, (x, y) in enumerate(zip(got or [], want)) if x != y), min(len(got or []), len(want)))
                fail(ext, t, 'node %d' % k, 'want %s' % want[k:k + 3], 'got  %s' % (got or [])[k:k + 3])
        else:
            try:
                rules(t, got)
            except (AssertionError, TypeError) as e:
                fail(ext, t, e, got)
for t, want in (
    ('<!DOCTYPE a><?pi x?><a/>', '# # a[]'),
    ('<!DOCTYPE a [<!ELEMENT a ANY><!--] > don\'t --><?p ]>" ?><!ENTITY b "]>">]><!--c--><a/>', '# # a[]'),
    ('<!DOCTYPE a SYSTEM ">"><a/>', '# a[]'),
):
    got = show(t, tree(t.encode(), 'xml'))
    if got != want:
        fail('xml', t, 'want ' + want, 'got  ' + got)
print('%d texts of each kind' % count)

M = 1 << 20
for name, ext, data in (
    ('[ and ] 4 MB deep', 'json', b'[' * 2 * M + b']' * 2 * M),
    ('1,1,1', 'json', b'[' + b'1,' * 8 * M + b'1]'),
    ('escapes', 'json', b'"' + b'\\"' * 8 * M + b'"'),
    ('<a> deep', 'xml', b'<a>' * 2 * M + b'</a>' * 2 * M),
    ('<a> deep, never closed', 'html', b'<a>' * 5 * M),
    ('end tags of no element', 'html', b'<a>' * M + b'</b>' * 3 * M),
    ('end tags with the hash of another', 'html', b'<b>' + b'<a>' * M + b'</b>' + b'</a>' * 3 * M),
    ('end tags that climb and miss', 'html', b'<b>' + b'<i>' * 1001 + b'</b>' * 4 * M),
    ('comments side by side', 'html', b'<!---->' * 2 * M),
    ('comments side by side', 'xml', b'<!---->' * 2 * M + b'<a/>'),
    ('CDATA side by side', 'xml', b'<a>' + b'<![CDATA[]]>' * M + b'</a>'),
    ('comment full of >', 'html', b'<!--' + b'>' * 16 * M),
    ('only <', 'html', b'<' * 16 * M),
    ('<p> without end', 'html', b'<p>x' * 4 * M),
    ('a long name', 'html', b'<' + b'x' * 8 * M + b'></' + b'x' * 8 * M + b'>'),
    ('blanks', 'html', b' ' * 16 * M),
):
    p = os.path.join(TMP, 'big.' + ext)
    open(p, 'wb').write(data)
    ms = 9e9
    for _ in range(3):                                   # the best of up to three: the machine may be busy
        r = subprocess.run([BIN, 'bench', 'tree', '1', p], capture_output=True)
        ms = min(ms, int(r.stdout or 0) / 1e6)
        if r.returncode or ms <= 3000:
            break
    print('%-36s %-4s %3d MB %7.0f ms' % (name, ext, len(data) >> 20, ms))
    if r.returncode or ms > 3000:
        fail('hostile ' + name, data[:40], r.returncode, r.stderr)
    os.remove(p)
for f in os.listdir(TMP):
    os.remove(os.path.join(TMP, f))
os.rmdir(TMP)
print('%d failed' % bad)
sys.exit(bad > 0)
