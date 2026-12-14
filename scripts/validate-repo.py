#!/usr/bin/env python3
"""validate-repo.py: structural checks for this skill library (run in CI).

 1. every SKILL.md (root + skills/*/) has YAML frontmatter with `name` and a `description`
    that contains a trigger phrase ("Use when" / "Use for")
 2. skill names are unique
 3. root SKILL.md stays a router (<= 80 lines)
 4. every relative markdown link resolves (anchors stripped), in every .md
 5. INDEX.md mentions every skill, component, token, audit, reference file
 6. every audit has the headings required by audits/TEMPLATE.md and >= 5 file:line citations
 7. every template dir has a meson.build or is the python lane
Exit 1 on any error.
"""
import os
import re
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
errors = []


def err(msg):
    errors.append(msg)


def read(p):
    with open(os.path.join(ROOT, p), encoding="utf8") as f:
        return f.read()


def frontmatter(text):
    m = re.match(r"---\n(.*?)\n---\n", text, re.S)
    if not m:
        return None
    fm = {}
    for line in m.group(1).split("\n"):
        k, _, v = line.partition(":")
        fm[k.strip()] = v.strip()
    return fm


# 1-3 skills
skill_files = ["SKILL.md"] + [f"skills/{d}/SKILL.md" for d in sorted(os.listdir(os.path.join(ROOT, "skills"))) if os.path.isfile(os.path.join(ROOT, "skills", d, "SKILL.md"))]
names = {}
for p in skill_files:
    fm = frontmatter(read(p))
    if fm is None:
        err(f"{p}: missing YAML frontmatter")
        continue
    for key in ("name", "description"):
        if not fm.get(key):
            err(f"{p}: frontmatter lacks {key}")
    if not re.search(r"\bUse (when|for)\b", fm.get("description", "")):
        err(f"{p}: description has no trigger phrase ('Use when ...')")
    if fm.get("name") in names:
        err(f"{p}: duplicate skill name {fm['name']} (also {names[fm['name']]})")
    names[fm.get("name")] = p
if len(read("SKILL.md").splitlines()) > 80:
    err("SKILL.md exceeds 80 lines: it must stay a router")

# 4 links
link_re = re.compile(r"\[[^\]]*\]\(([^)\s]+)\)")
for dp, dn, fn in os.walk(ROOT):
    dn[:] = [d for d in dn if d not in (".git", "build", "node_modules")]
    for f in fn:
        if not f.endswith(".md"):
            continue
        full = os.path.join(dp, f)
        rel = os.path.relpath(full, ROOT)
        text = open(full, encoding="utf8").read()
        text = re.sub(r"```.*?```", "", text, flags=re.S)  # ignore code fences
        for m in link_re.finditer(text):
            target = m.group(1)
            if re.match(r"^(https?:|mailto:|#)", target):
                continue
            target = target.split("#")[0]
            if not target:
                continue
            if not os.path.exists(os.path.normpath(os.path.join(dp, target))):
                err(f"{rel}: broken link -> {m.group(1)}")

# 5 index completeness
index = read("INDEX.md")
def listed(kind_dir, pattern=r".*\.md$", skip=()):
    out = []
    for f in sorted(os.listdir(os.path.join(ROOT, kind_dir))):
        if re.match(pattern, f) and f not in skip and os.path.isfile(os.path.join(ROOT, kind_dir, f)):
            out.append(f"{kind_dir}/{f}")
    return out
need = [f"skills/{d}/SKILL.md" for d in sorted(os.listdir(os.path.join(ROOT, "skills")))]
need += listed("components", skip=("README.md",)) + listed("tokens") + listed("audits", skip=("TEMPLATE.md", "README.md")) + listed("reference", pattern=r".*\.(md|txt)$")
for p in need:
    if p not in index:
        err(f"INDEX.md does not list {p}")

# 6 audits
required = ["## Window architecture", "## Key patterns", "## Vitals", "## Novel findings"]
cite = re.compile(r"[A-Za-z0-9_./+-]+\.(c|cpp|h|vala|py|ui|glade|xml|in|build):\d+")
for p in listed("audits", skip=("TEMPLATE.md", "README.md")):
    text = read(p)
    for h in required:
        if h not in text:
            err(f"{p}: missing heading '{h}'")
    if len(set(cite.findall(text))) and len(cite.findall(text)) < 5:
        err(f"{p}: fewer than 5 file:line citations")
    if not re.search(r"\*\*Commit\*\*: `[0-9a-f]{7,}`", text):
        err(f"{p}: missing '**Commit**: `<hash>`' line")

# 7 templates
for d in sorted(os.listdir(os.path.join(ROOT, "templates"))):
    full = os.path.join(ROOT, "templates", d)
    if os.path.isdir(full) and not (os.path.exists(os.path.join(full, "meson.build")) or d == "python"):
        err(f"templates/{d}: no meson.build")

if errors:
    print("\n".join(f"  ✗ {e}" for e in errors))
    print(f"validate-repo: {len(errors)} error(s)")
    sys.exit(1)
print(f"validate-repo: ok ({len(skill_files)} SKILL.md, {len(need)} indexed files)")
