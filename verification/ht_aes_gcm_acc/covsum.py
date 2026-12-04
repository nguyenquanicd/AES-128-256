"""Merge Verilator coverage .dat files and print per-file line/branch coverage.
Usage: covsum.py [--lines FILE_SUBSTR] <dat> [<dat> ...]
A source point counts as covered when any instance of it, in any run, was hit."""
import re
import sys
from collections import defaultdict

args = sys.argv[1:]
show = None
if args and args[0] == "--lines":
    show = args[1]
    args = args[2:]
pts = {}  # (file, line, col, type, comment) -> hits
for fn in args:
    for raw in open(fn, encoding="utf-8", errors="replace"):
        if not raw.startswith("C '"):
            continue
        body, _, cnt = raw.rstrip("\r\n").rpartition("' ")
        body = body[3:]
        d = {}
        for item in body.split("\x01"):
            if "\x02" in item:
                k, v = item.split("\x02", 1)
                d[k] = v
        f = d.get("f", "").replace("\\", "/")
        key = (f, int(d.get("l", 0)), d.get("n", ""), d.get("t", ""), d.get("o", ""))
        pts[key] = pts.get(key, 0) + int(cnt)

per = defaultdict(lambda: {"line": [0, 0], "branch": [0, 0], "toggle": [0, 0]})
miss = defaultdict(list)
for (f, l, n, t, o), h in pts.items():
    if t not in ("line", "branch", "toggle"):
        continue
    e = per[f][t]
    e[1] += 1
    if h > 0:
        e[0] += 1
    else:
        miss[f].append((l, t, o))
rows = []
for f, e in per.items():
    if "/AES-128-256/rtl/" not in f and "/rtl_cells/" not in f and "common_rtl" not in f:
        continue
    rows.append((f.split("/rtl/")[-1] if "/rtl/" in f else f.split("/")[-1], e))
rows.sort()
tl = [0, 0]
tb = [0, 0]
print("%-58s %12s %12s" % ("file", "line", "branch"))
for name, e in rows:
    ln, br = e["line"], e["branch"]
    print("%-58s %5d/%-5d %3.0f%% %4d/%-4d %3.0f%%" % (
        name[:58], ln[0], ln[1], 100.0 * ln[0] / max(ln[1], 1), br[0], br[1], 100.0 * br[0] / max(br[1], 1)))
    if "/rtl_cells/" in name or name.startswith("..") or "VLSIT_CELL" in name:
        continue
    tl[0] += ln[0]; tl[1] += ln[1]; tb[0] += br[0]; tb[1] += br[1]
print("TOTAL (AES rtl files, no cells): line %d/%d = %.1f%%, branch %d/%d = %.1f%%" % (
    tl[0], tl[1], 100.0 * tl[0] / max(tl[1], 1), tb[0], tb[1], 100.0 * tb[0] / max(tb[1], 1)))
if show:
    for f, lst in miss.items():
        if show in f:
            print("MISSED in", f)
            for l, t, o in sorted(lst):
                print("  ", l, t, o)
