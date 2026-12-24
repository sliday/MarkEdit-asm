"""Random Markdown for the fuzzer: a block grammar, token soup, and mutations of the fixtures and spec examples."""
import json, os
from lib import ROOT

ATOMS = ["*", "**", "***", "_", "__", "~", "~~", "^", "`", "``", "```", "[", "]", "(", ")", "![", "](", "](x)", "][", "<", ">", "<b>", "</b>", "<!--", "-->", "<a b='c'>", "<?", "?>",
         "&amp;", "&#35;", "&#x1f;", "&x", "\\", "\\*", "\\\n", "  \n", "\n", "\n", "\n\n", " ", " ", "  ", "    ", "\t", "|", "|-", ":", ":-:", ":smile:", ":+1:", "- ", "-", "* ", "+ ", "1. ", "2) ",
         "- [ ] ", "- [x] ", "[ ] ", "# ", "## ", "#", "=", "===", "---", "***\n", "~~~", "```js\n", "```\n", "> ", ">", "<div>\n", "</div>", "<script>", "[a]: /u", "[a]: /u \"t\"\n", "\"", "'", "!", ".", ",",
         "http://a.b", "https://x.org/a_b?c=d", "www.a.com", "a@b.c", "mailto:a@b.c", "xmpp:a@b.c/d", "a", "b", "foo", "bar baz", "é", "ü", "漢字", "、", "。", "“", "”", "😀", "👨‍👩‍👧", "\u00a0", "\u2003", "\u2028", "\ufeff", "0", "9"]
WORDS = ["a", "b", "foo", "bar", "word", "x y", "漢字", "é", "😀", "it's", "a_b", "2*3", "C:", "end."]


def inline(r, depth=0):
    out = []
    for _ in range(r.randint(1, 5)):
        k = r.random()
        if depth > 4 or k < 0.35: out.append(r.choice(WORDS))
        elif k < 0.55:
            m = r.choice(["*", "**", "_", "__", "~~", "~", "^", "***", "`", "``"])
            out.append(m + inline(r, depth + 1) + (m if r.random() < 0.9 else r.choice(ATOMS)))
        elif k < 0.68:
            out.append(r.choice(["", "!"]) + "[" + inline(r, depth + 1) + "]" + r.choice(["(x)", "(<a b> 't')", "[a]", "[]", "", "(x \"t\")", "(a(b)c)", "(", ": x"]))
        elif k < 0.80: out.append(r.choice(["<b>", "</b>", "<a href=\"x\">", "<br/>", "<!-- c -->", "<http://a.b>", "<a@b.c>", "&amp;", "&#35;", ":smile:", "https://a.b/c_d", "www.a.com.", "a@b.c", "\\*", "\\", "  \n", "\\\n", "\n"]))
        else: out.append(r.choice(ATOMS))
        if r.random() < 0.6: out.append(" ")
    return "".join(out)


def block(r, depth=0):
    k = r.random()
    if depth < 5 and k < 0.30:
        mark = r.choice(["- ", "* ", "+ ", "1. ", "2. ", "10) ", "-\t", "- [ ] ", "- [x] ", "-   ", "> ", "> ", ">", ">\t"])
        body = "\n".join(block(r, depth + 1) for _ in range(r.randint(1, 3)))
        if mark[0] == ">":
            return "\n".join((mark if r.random() < 0.9 else r.choice(["", " > ", "    "])) + l for l in body.split("\n"))
        pad = " " * r.choice([len(mark)] * 5 + [0, 1, 2, 3, 4, 5])
        return "\n".join((mark if i == 0 else pad if l or r.random() < 0.2 else "") + l for i, l in enumerate(body.split("\n")))
    if k < 0.40: return " " * r.choice([0, 0, 0, 1, 3, 4]) + "#" * r.randint(1, 7) + r.choice([" ", " ", "  ", "\t", ""]) + inline(r) + r.choice(["", "", " #", " ##  ", "#"])
    if k < 0.46: return inline(r) + "\n" + " " * r.choice([0, 0, 1, 3, 4]) + r.choice("=-") * r.randint(1, 5) + r.choice(["", " ", " x"])
    if k < 0.54:
        f = r.choice(["```", "~~~", "````", "~~~~"])
        return " " * r.choice([0, 0, 0, 2, 4]) + f + r.choice(["", "js", " js a=b", " `x"]) + "\n" + "\n".join(r.choice(["", " ", "    "]) + inline(r) for _ in range(r.randint(0, 3))) + "\n" + r.choice([f, f, f + "`", f[:2], "   " + f, ""])
    if k < 0.60: return "\n".join(r.choice(["    ", "\t", "     ", "  \t"]) + inline(r) for _ in range(r.randint(1, 3)))
    if k < 0.70:
        n = r.randint(1, 4)
        row = lambda c: r.choice(["| ", "|", ""]) + " | ".join(c) + r.choice([" |", "|", ""])
        rows = [row([inline(r).replace("\n", " ") for _ in range(n)]), row([r.choice(["---", ":-", "-:", ":-:", "-"]) for _ in range(n if r.random() < 0.9 else n + 1)])]
        return "\n".join(rows + [row([inline(r).replace("\n", " ") for _ in range(r.randint(1, n + 1))]) for _ in range(r.randint(0, 3))])
    if k < 0.75: return r.choice(["***", "---", "* * *", " - - -", "___", "--", "==="])
    if k < 0.82: return r.choice(["<div>\n", "</div>\n", "<script>\n", "<pre>", "<!-- ", "<?php\n", "<!X\n", "<![CDATA[", "<a>\n", "<x-y z='1'>\n"]) + inline(r) + r.choice(["", "\n</div>", "</script>", "-->", "?>", ">", "]]>", "\n\n</pre>"])
    if k < 0.87: return "[" + r.choice(["a", "b c", "漢", "a\\]"]) + "]:" + r.choice([" ", "\n", ""]) + r.choice(["/u", "<a b>", "", "/ü"]) + r.choice(["", " \"t\"", "\n'x\ny'", " (z) w"])
    return inline(r)


def grammar(r):
    out = ""
    for _ in range(r.choice([1, 1, 2, 3, 5, 9])): out += block(r) + r.choice(["\n", "\n\n", "\n\n", "\n\n\n", "\n \n"])
    return out if r.random() < 0.7 else out.rstrip("\n")


def soup(r):
    return "".join(r.choice(ATOMS) for _ in range(r.choice([3, 6, 12, 25, 60])))


def load_corpus():
    md = os.path.join(ROOT, "fixtures", "md")
    docs = [open(os.path.join(md, f), "rb").read().decode() for f in sorted(os.listdir(md))]
    return [d for d in docs if 0 < len(d) < 6000] + [e["text"] for e in json.load(open(os.path.join(ROOT, "fixtures", "spec-examples.json"), encoding="utf-8"))["examples"]]


def mutate(r, corpus):
    s = r.choice(corpus)
    for _ in range(r.randint(1, 6)):
        k, n = r.random(), len(s)
        a = r.randrange(n + 1)
        b = min(n, a + r.choice([1, 1, 2, 5, 20]))
        if k < 0.25: s = s[:a] + s[b:]
        elif k < 0.60: s = s[:a] + r.choice(ATOMS) + s[a:]
        elif k < 0.70: s = s[:b] + s[a:]
        elif k < 0.80:
            o = r.choice(corpus)
            c = r.randrange(len(o) + 1)
            s = s[:a] + o[c:c + r.choice([5, 40, 200])] + s[a:]
        else:
            lines = s.split("\n")
            i, j = r.randrange(len(lines)), r.randrange(len(lines))
            if k < 0.87: lines[i], lines[j] = lines[j], lines[i]
            elif k < 0.95: lines[i] = r.choice(["> ", "  ", "    ", "- ", "\t", "1. ", "# "]) + lines[i]
            else: lines = [r.choice(["> ", "  ", "   ", "    "]) + l for l in lines]
            s = "\n".join(lines)
    return s


def document(r, corpus):
    k = r.random()
    s = grammar(r) if k < 0.40 else soup(r) if k < 0.60 else mutate(r, corpus) if k < 0.98 else "\n\n".join(r.choice([grammar(r), mutate(r, corpus)]) for _ in range(r.randint(20, 120)))
    k = r.random()
    if k < 0.06: s = s.replace("\n", "\r\n")
    elif k < 0.09: s = s.replace("\n", "\r")
    elif k < 0.13: s = "".join(r.choice(["\n", "\r\n", "\r"]) if c == "\n" else c for c in s)
    return s.encode("utf-8", "ignore")
