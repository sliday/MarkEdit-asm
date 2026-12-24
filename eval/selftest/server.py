"""Oracle-backed answers for selftest/fake.c. The program name picks a planted bug: good, bug-token, bug-utf16, bug-crash, bug-hang, bug-accept (bug-quad lives in fake.c)."""
import os, re, socketserver, struct, sys, threading, time
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from lib import KINDS, Oracle, OracleError, normalise
local = threading.local()
pool, lock = [], threading.Lock()


def answer(name, a):
    fail = lambda m: (2, b"", (m + "\n").encode())
    want = {"tokens": 2, "toc": 2, "eol": 3, "find": 3, "fuzzy": 3, "fmt": 5}
    if a and a[0] == "bench":
        if len(a) < 4 or not a[2].isdigit() or a[2] == "0": return fail("bad bench")
        times = []
        for _ in range(int(a[2])):
            t = time.perf_counter_ns()
            r = answer(name, [a[1], *a[3:]])
            if name == "slow": time.sleep(0.01)
            times.append(time.perf_counter_ns() - t)
            if r[0]: return r
        return 0, f"{sorted(times)[len(times) // 2]}\n".encode(), b""
    if not a or len(a) != want.get(a[0]) or a[0] == "eol" and a[1] not in ("detect", "lf", "crlf", "cr"): return fail("usage")
    try:
        data = open(a[-1], "rb").read()
        if name != "bug-accept": data.decode()
        data = data.decode(errors="replace").encode()
    except (OSError, UnicodeDecodeError) as e: return fail(type(e).__name__)
    if name == "bug-crash" and b"\r" in data: return 99, b"", b""
    if name == "bug-hang" and data.count(b"`") >= 7: return 98, b"", b""
    with lock: oracle = pool.pop() if pool else Oracle(120)
    try: out = oracle(a[:-1], data)
    except OracleError as e: return fail(str(e).replace("\n", " "))
    finally:
        with lock: pool.append(oracle)
    if name == "bug-token" and a[0] == "tokens" and b"~~" in data: out = out.replace(b"StrikethroughMark", b"EmphasisMark", 1)
    if name == "bug-utf16" and a[0] == "find" and re.search(rb"[\xf0-\xf4]", data): out = out.replace(b"4", b"5", 1)
    return 0, out, b""


class Handler(socketserver.StreamRequestHandler):
    def handle(self):
        n = struct.unpack("<I", self.rfile.read(4))[0]
        argv = [self.rfile.read(struct.unpack("<I", self.rfile.read(4))[0]).decode(errors="surrogateescape") for _ in range(n)]
        code, out, err = answer(argv[0], argv[1:])
        try: self.wfile.write(struct.pack("<III", code, len(out), len(err)) + out + err)
        except BrokenPipeError: pass


class Server(socketserver.ThreadingMixIn, socketserver.UnixStreamServer):
    daemon_threads, request_queue_size = True, 64


def serve(path):
    server = Server(path, Handler)
    threading.Thread(target=server.serve_forever, daemon=True).start()
    return server


def stop(server):
    server.shutdown()
    for oracle in pool: oracle.close()
