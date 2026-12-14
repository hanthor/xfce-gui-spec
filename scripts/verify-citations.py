#!/usr/bin/env python3
"""verify-citations.py: re-check every `file:line` citation against shallow clones.

Usage: python3 -I scripts/verify-citations.py CLONES_DIR [--strict] [--verbose]

CLONES_DIR holds one directory per project (git clone --depth 1 of the commits in
reference/sources.md). For each markdown file in audits/, tokens/, components/,
skills/, reference/ and the root, every `name.ext:N`, `name.ext:N-M` and bare
`:N` (continuing the previous file on the same line) is resolved and checked:

  ERROR   file not found in any clone, or line beyond end of file
  MISMATCH  the same markdown line quotes identifiers in backticks/quotes and none
            appears within +-WINDOW lines of the cited line (claim probably moved)
  ok      resolved, and at least one quoted identifier found nearby
  nocheck resolved, nothing quotable on the line (only existence/range verified)

In audits/ the project is taken from the `**Repo**:` header; elsewhere all clones
are searched and the citation passes if any candidate matches.
Exit 1 on ERROR (or on MISMATCH with --strict). Not run in CI (needs the clones).
"""
import os
import re
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
WINDOW = 6
args = [a for a in sys.argv[1:] if not a.startswith("--")]
STRICT = "--strict" in sys.argv
VERBOSE = "--verbose" in sys.argv
if not args:
    print(__doc__)
    sys.exit(2)
CLONES = args[0]

EXT = r"(?:c|h|cpp|ui|glade|vala|build|xml|in|py|desktop|css|txt|gresource|xcf|md)"
CITE = re.compile(r"([A-Za-z0-9_./+-]+\." + EXT + r"):(\d+)(?:-(\d+))?")
BARE = re.compile(r"(?<![\w.])(?::)(\d+)(?:-(\d+))?(?![\w:])")
TOK = re.compile(r"`([^`]+)`")
IDENT = re.compile(r"[A-Za-z_][A-Za-z0-9_-]{3,}")

_index = {}
_cache = {}


def build_index():
    for proj in sorted(os.listdir(CLONES)):
        base = os.path.join(CLONES, proj)
        if not os.path.isdir(base):
            continue
        for d, dirs, files in os.walk(base):
            dirs[:] = [x for x in dirs if x != ".git"]
            for f in files:
                _index.setdefault(f, []).append((proj, os.path.join(d, f)))


def lines_of(path):
    if path not in _cache:
        with open(path, encoding="utf8", errors="replace") as fh:
            _cache[path] = fh.read().split("\n")
    return _cache[path]


def candidates(cite, proj):
    base = os.path.basename(cite)
    out = _index.get(base, [])
    if "/" in cite:
        out = [c for c in out if c[1].endswith("/" + cite)] or out
    if proj:
        pc = [c for c in out if c[0] == proj]
        if pc:
            return pc
    return out


def idents(mdline, citepos_end):
    toks = []
    for m in TOK.finditer(mdline):
        t = m.group(1) or m.group(2)
        if CITE.search(t) or t.startswith(":"):
            continue
        toks += [i for i in IDENT.findall(t) if not i.isdigit()]
    return toks


def check(cands, a, b, toks):
    """Return (status, detail) for the best candidate."""
    best = ("ERROR", "no candidate")
    for proj, path in cands:
        n = len(lines_of(path))
        if a > n or (b and b > n):
            best = ("ERROR", f"{proj}: line {b or a} beyond EOF ({n})") if best[0] == "ERROR" else best
            continue
        if not toks:
            return ("nocheck", proj)
        lo, hi = max(1, a - WINDOW), min(n, (b or a) + WINDOW)
        window = "\n".join(lines_of(path)[lo - 1:hi])
        if any(t in window for t in toks):
            return ("ok", proj)
        best = ("MISMATCH", f"{proj}: none of {toks[:4]} within {lo}-{hi}")
    return best


def repo_of(text):
    m = re.search(r"\*\*Repo\*\*: gitlab\.xfce\.org/[^/]+/([A-Za-z0-9._-]+)", text)
    return m.group(1) if m else None


def md_files():
    for sub in ("audits", "tokens", "components", "skills", "reference"):
        for d, _, fs in os.walk(os.path.join(ROOT, sub)):
            for f in fs:
                if f.endswith(".md") and f != "TEMPLATE.md":
                    yield os.path.join(d, f)
    for f in os.listdir(ROOT):
        if f.endswith(".md"):
            yield os.path.join(ROOT, f)


build_index()
tot = {"ok": 0, "nocheck": 0, "MISMATCH": 0, "ERROR": 0, "unresolved-bare": 0}
bad = []
for md in sorted(md_files()):
    rel = os.path.relpath(md, ROOT)
    with open(md, encoding="utf8") as fh:
        text = fh.read()
    proj = repo_of(text) if rel.startswith("audits/") else None
    skip_tokens = rel == "reference/intent-map.md"  # backticks there name docs, not code
    for ln, line in enumerate(text.split("\n"), 1):
        events = [(m.start(), "c", m) for m in CITE.finditer(line)]
        cite_spans = [(m.start(), m.end()) for m in CITE.finditer(line)]
        for m in BARE.finditer(line):
            if not any(s <= m.start() < e for s, e in cite_spans):
                events.append((m.start(), "b", m))
        events.sort(key=lambda e: e[0])
        cur = None
        prev_end = 0
        for pos, kind, m in events:
            # identifiers quoted between the previous citation and this one
            toks = [] if skip_tokens else idents(line[prev_end:pos], 0)
            prev_end = m.end()
            if kind == "c":
                cur = m.group(1)
                a, b = int(m.group(2)), m.group(3)
            else:
                if cur is None:
                    tot["unresolved-bare"] += 1
                    continue
                a, b = int(m.group(1)), m.group(2)
            b = int(b) if b else None
            cands = candidates(cur, proj)
            if not cands:
                st, det = "ERROR", "file not in any clone"
            else:
                st, det = check(cands, a, b, [t for t in toks if t not in cur])
            tot[st] += 1
            if st in ("ERROR", "MISMATCH") or VERBOSE:
                bad.append(f"{st:8} {rel}:{ln}  {cur}:{a}{'-' + str(b) if b else ''}  {det}")
print("\n".join(bad))
print("summary: " + ", ".join(f"{k}={v}" for k, v in tot.items()))
sys.exit(1 if tot["ERROR"] or (STRICT and tot["MISMATCH"]) else 0)
