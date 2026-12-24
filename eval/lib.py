"""Shared parts of the judge: oracle processes, binary runner, case picker."""
import base64, json, os, re, select, struct, subprocess, tempfile, threading, time

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ORACLE = os.path.join(ROOT, "oracle")
SCRATCH = os.environ.get("MEDIT_SCRATCH") or os.path.join(os.environ.get("CLAUDE_JOB_DIR", tempfile.gettempdir()), "tmp" if "CLAUDE_JOB_DIR" in os.environ else "", "eval")
os.makedirs(SCRATCH, exist_ok=True)
KINDS = ["bold", "italic", "strike", "code", "h1", "h2", "h3", "h4", "h5", "h6", "quote", "bullet", "number", "todo"]


class OracleError(Exception):
    """The oracle itself gave no usable answer (error, crash or timeout)."""


class Oracle:
    """Long-lived oracle processes. One instance per thread."""

    def __init__(self, timeout=20):
        self.timeout, self.js, self.sw = timeout, None, None

    def _start(self, argv):
        return subprocess.Popen(argv, stdin=subprocess.PIPE, stdout=subprocess.PIPE, stderr=subprocess.DEVNULL, bufsize=0)

    def _write(self, proc, data):
        view = memoryview(data)
        while view:
            view = view[proc.stdin.write(view):]

    def _read(self, proc, done):
        buf, end = bytearray(), time.monotonic() + self.timeout
        while not done(buf):
            left = end - time.monotonic()
            if left <= 0 or not select.select([proc.stdout], [], [], left)[0]:
                raise OracleError("oracle timeout")
            chunk = os.read(proc.stdout.fileno(), 1 << 20)
            if not chunk:
                raise OracleError("oracle died")
            buf += chunk
        return bytes(buf)

    def _ask(self, name, argv, data, done):
        proc = getattr(self, name)
        if proc is None or proc.poll() is not None:
            proc = self._start(argv)
            setattr(self, name, proc)
        try:
            self._write(proc, data)
            return self._read(proc, done)
        except (OracleError, BrokenPipeError) as error:
            proc.kill()
            proc.wait()
            setattr(self, name, None)
            raise OracleError(str(error))

    def __call__(self, args, data):
        """Expected stdout of `medit ARGS FILE` for a FILE holding `data` (valid UTF-8)."""
        if args[0] == "fuzzy":
            q = args[1].encode()
            msg = struct.pack("<I", len(q)) + q + struct.pack("<I", len(data)) + data
            out = self._ask("sw", [os.path.join(ORACLE, "fuzzy"), "--batch"], msg,
                            lambda b: len(b) >= 4 and len(b) >= 4 + struct.unpack_from("<I", b)[0])
            return out[4:]
        msg = json.dumps({"args": args, "b64": base64.b64encode(data).decode()}).encode() + b"\n"
        reply = json.loads(self._ask("js", ["node", "--stack-size=3900", os.path.join(ORACLE, "batch.mjs")], msg, lambda b: b.endswith(b"\n")))
        if "error" in reply:
            raise OracleError(reply["error"])
        return base64.b64decode(reply["b64"])

    def close(self):
        for proc in (self.js, self.sw):
            if proc:
                proc.kill()
                proc.wait()


class Result:
    def __init__(self, code, out, err, seconds, rss=0, cpu=0):
        self.code, self.out, self.err, self.seconds, self.rss, self.cpu = code, out, err, seconds, rss, cpu

    @property
    def state(self):
        return "hang" if self.code is None else f"signal {-self.code}" if self.code < 0 else f"exit {self.code}"


def run_bin(binary, args, path=None, timeout=10):
    """Run `binary ARGS [path]`; code None means killed after the timeout. rss = peak bytes of that process."""
    argv = [binary, *[str(a) for a in args], *([path] if path is not None else [])]
    with tempfile.TemporaryFile(dir=SCRATCH) as out, tempfile.TemporaryFile(dir=SCRATCH) as err:
        start = time.perf_counter()
        proc = subprocess.Popen(argv, stdin=subprocess.DEVNULL, stdout=out, stderr=err)
        killed = threading.Event()
        timer = threading.Timer(timeout, lambda: (killed.set(), proc.kill()))
        timer.start()
        _, status, usage = os.wait4(proc.pid, 0)
        seconds = time.perf_counter() - start
        timer.cancel()
        proc.returncode = code = os.waitstatus_to_exitcode(status)
        out.seek(0)
        err.seek(0)
        return Result(None if killed.is_set() and code == -9 else code, out.read(), err.read(4096), seconds, usage.ru_maxrss, usage.ru_utime + usage.ru_stime)


def normalise(data):
    return data.replace(b"\r\n", b"\n").replace(b"\r", b"\n")


def boundaries(data):
    """Byte offsets of scalar boundaries in normalised text."""
    return [i for i, c in enumerate(data) if c & 0xC0 != 0x80] + [len(data)]


def selections(rng, data, count):
    b = boundaries(normalise(data))
    picks = []
    for _ in range(count):
        a = rng.randrange(len(b))
        mode = rng.random()
        z = a if mode < 0.4 else min(len(b) - 1, a + rng.randint(1, 12)) if mode < 0.8 else rng.randrange(len(b))
        picks.append((b[min(a, z)], b[max(a, z)]))
    return picks


def needle(rng, data):
    """A find/fuzzy argument: mostly taken from the text. No NUL (argv cannot carry it)."""
    text = normalise(data).decode().replace("\0", "")
    if text and rng.random() < 0.85:
        a = rng.randrange(len(text))
        s = text[a:a + rng.choice([1, 1, 2, 3, 5, 9])]
        if rng.random() < 0.3:
            s = "".join(c for c in s if rng.random() < 0.7) or s
        if rng.random() < 0.4:
            s = "".join(chr(ord(c) ^ 32) if c.isascii() and c.isalpha() else c for c in s)
        return s
    return rng.choice(["a", "e", "zq", " ", "\n", "é", "漢", "😀", "ab", "*", "\r"])


def subsequence(rng, data):
    lines = [l for l in normalise(data).decode().replace("\0", "").split("\n") if l]
    if not lines or rng.random() < 0.1:
        return rng.choice(["a", "abc", "", "漢", "é ", "\n"])
    line = rng.choice(lines)
    keep = rng.choice([1.0, 0.7, 0.4, 0.2])
    s = "".join(c for c in line if rng.random() < keep)[:rng.choice([2, 4, 8, 200])] or line[:1]
    return s.swapcase() if rng.random() < 0.3 and s.isascii() else s


def first_difference(want, got):
    n = next((i for i, (a, b) in enumerate(zip(want, got)) if a != b), min(len(want), len(got)))
    line = want.count(b"\n", 0, n)
    at = lambda s: (s.split(b"\n") + [b""] * (line + 1))[line][:120]
    return f"line {line + 1}: want {at(want)!r} got {at(got)!r} (lengths {len(want)}/{len(got)})"


def shown(args):
    return " ".join(repr(a) if re.search(r"[^\w.\-]", str(a)) or a == "" else str(a) for a in map(str, args))


def realistic_doc(seed, size):
    """Prose-heavy Markdown of about `size` bytes, like notes and READMEs; mostly ASCII, some CJK, accents and emoji."""
    import random
    rng = random.Random(seed)
    words = ("the of and to in a is that for it as was with be by on not he his but at are this have from or had an they which one you were all her she there would "
             "their we him been has when who will no more if out so up said what its about than into them can only other time new some could these two may first then do "
             "editor document parser buffer selection window markdown heading release native cursor column history café naïve über résumé").split()
    w = lambda n: " ".join(rng.choice(words) for _ in range(n))
    def span():
        k = rng.random()
        return (w(rng.randint(3, 9)) if k < 0.72 else f"**{w(2)}**" if k < 0.78 else f"*{w(2)}*" if k < 0.83 else f"`{w(1)}()`" if k < 0.90
                else f"[{w(2)}](https://example.com/{w(1)}?q={rng.randint(1, 99)})" if k < 0.95 else rng.choice(["漢字かな交じり文", "😀", ":tada:", "~~old~~", "https://example.org/a", "H~2~O", "&copy;"]))
    para = lambda lines: "\n".join(" ".join(span() for _ in range(rng.randint(2, 4))) for _ in range(lines))
    parts, total = [], 0
    while total < size:
        k = rng.random()
        if k < 0.12: block = "#" * rng.randint(1, 4) + " " + w(4)
        elif k < 0.60: block = para(rng.randint(1, 6))
        elif k < 0.75: block = "\n".join("  " * rng.choice([0, 0, 0, 1, 2]) + rng.choice(["- ", "- ", "- [ ] ", "1. "]) + span() for _ in range(rng.randint(2, 8)))
        elif k < 0.85: block = "```js\n" + "\n".join("  " * rng.randint(0, 3) + f"const {w(1)} = {w(1)}({rng.randint(0, 999)}); // {w(4)}" for _ in range(rng.randint(3, 15))) + "\n```"
        elif k < 0.91: block = "\n".join("> " + span() for _ in range(rng.randint(1, 4)))
        elif k < 0.97: block = "| name | value | note |\n|---|:-:|---|\n" + "\n".join(f"| {w(1)} | {rng.randint(0, 99)} | {span()} |" for _ in range(rng.randint(2, 8)))
        else: block = rng.choice(["---", "<div align=\"center\">\n" + w(3) + "\n</div>", w(3) + "\n======", "[ref]: https://example.com \"title\""])
        parts.append(block)
        total += len(block.encode()) + 2
    return ("\n\n".join(parts) + "\n").encode()
