#!/usr/bin/env python3
"""Rank QOL.md in place. RICE = reach * impact * confidence / effort. Usage: qol.py [--check]
The table in QOL.md is the only copy of the list: edit a row or add one with the next free id, then run this."""
import pathlib, sys
f = pathlib.Path(__file__).resolve().parent.parent / "QOL.md"
text = f.read_text()
head, table = text.split("<!-- list -->\n")
rows = [[c.strip() for c in l.strip().strip("|").split("|")] for l in table.splitlines()[2:] if l.startswith("|")]
ids = [r[1] for r in rows]
assert len(set(ids)) == len(ids), "an id is there twice"
assert len({r[2].lower() for r in rows}) == len(rows), "an idea is there twice"
for r in rows:
    assert len(r) == 9 and r[8].split()[0] in ("done", "open", "no"), r
    reach, impact, conf, effort = map(float, r[3:7])
    assert 0 < reach <= 10 and impact in (.25, .5, 1, 2, 3) and conf in (.5, .8, 1) and effort > 0, r
    r[7] = f"{reach * impact * conf / effort:.1f}"
rows.sort(key=lambda r: (-float(r[7]), int(r[1])))
out = head + "<!-- list -->\n| Rank | Id | Idea | R | I | C | E | RICE | State |\n|---|---|---|---|---|---|---|---|---|\n"
for n, r in enumerate(rows, 1):
    r[0] = str(n)
    out += "| " + " | ".join(r) + " |\n"
if "--check" in sys.argv:
    sys.exit(out != text)
f.write_text(out)
print(len(rows), "ideas,", sum(r[8].startswith("done") for r in rows), "done")
