#!/bin/bash
# check-scripts.sh — assert the exit codes and messages of scripts/validate-repo.py and scripts/counts.sh.
# Each case copies the scripts into a throwaway tree (both locate the repo root relative to themselves),
# builds a minimal valid library, breaks one thing, and checks the one expected error appears.
# Usage: tests/check-scripts.sh        Exit: 0 = all assertions hold
set -uo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
work=$(mktemp -d); trap 'rm -rf "$work"' EXIT
fails=0
ok() { printf '  ok   %s\n' "$1"; }
bad() { printf '  FAIL %s\n' "$1"; fails=$((fails+1)); }

# mk NAME: a minimal library that validate-repo.py and counts.sh accept; prints its path
mk() {
  local d="$work/$1"
  mkdir -p "$d/scripts" "$d/skills/alpha" "$d/components" "$d/tokens" "$d/audits" "$d/reference" "$d/templates/python"
  cp "$ROOT/scripts/validate-repo.py" "$ROOT/scripts/counts.sh" "$d/scripts/"
  printf -- '---\nname: root\ndescription: Router. Use when starting.\n---\n# root\n' > "$d/SKILL.md"
  printf -- '---\nname: alpha\ndescription: Alpha. Use for alpha work.\n---\n# alpha\n' > "$d/skills/alpha/SKILL.md"
  echo '# button' > "$d/components/button.md"
  echo '# components' > "$d/components/README.md"
  echo '# spacing' > "$d/tokens/spacing.md"
  echo 'icon-a' > "$d/reference/icons.txt"
  # shellcheck disable=SC2016
  printf '# audit\n## Window architecture\n## Key patterns\n## Vitals\n## Novel findings\n**Commit**: `abc1234`\n' > "$d/audits/app.md"
  echo '# audits' > "$d/audits/README.md"; echo '# template' > "$d/audits/TEMPLATE.md"
  printf '%s\n' skills/alpha/SKILL.md components/button.md tokens/spacing.md audits/app.md reference/icons.txt > "$d/INDEX.md"
  printf '# readme\n<!-- counts:start -->\nold\n<!-- counts:end -->\ntail\n' > "$d/README.md"
  echo "$d"
}
validate() { python3 -I "$1/scripts/validate-repo.py" 2>&1; }
# expect_err NAME DIR PATTERN: validate-repo exits 1 and prints PATTERN
expect_err() {
  local out rc; out=$(validate "$2"); rc=$?
  if [ "$rc" = 1 ] && printf '%s\n' "$out" | grep -qF -- "$3"; then ok "validate-repo: $1"; else bad "validate-repo: $1 (rc=$rc, want 1 with '$3')"; fi
}

# --- validate-repo.py ---
d=$(mk valid); out=$(validate "$d"); rc=$?
if [ "$rc" = 0 ] && printf '%s\n' "$out" | grep -qF "validate-repo: ok (2 SKILL.md, 5 indexed files)"; then ok "validate-repo: minimal library passes"; else bad "validate-repo: minimal library (rc=$rc): $out"; fi

d=$(mk no-fm); echo '# no frontmatter' > "$d/skills/alpha/SKILL.md"
expect_err "missing frontmatter" "$d" "skills/alpha/SKILL.md: missing YAML frontmatter"

d=$(mk no-trigger); printf -- '---\nname: alpha\ndescription: Alpha only.\n---\n' > "$d/skills/alpha/SKILL.md"
expect_err "description without trigger phrase" "$d" "description has no trigger phrase"

d=$(mk dup-name); printf -- '---\nname: root\ndescription: Dup. Use when dup.\n---\n' > "$d/skills/alpha/SKILL.md"
expect_err "duplicate skill name" "$d" "duplicate skill name root"

d=$(mk long-router); for i in $(seq 1 80); do echo "line $i" >> "$d/SKILL.md"; done
expect_err "root SKILL.md over 80 lines" "$d" "SKILL.md exceeds 80 lines"

d=$(mk broken-link); echo '[gone](missing.md)' >> "$d/components/button.md"
expect_err "broken relative link" "$d" "components/button.md: broken link -> missing.md"

# shellcheck disable=SC2016
d=$(mk ok-links); printf '[web](https://example.org) [anchor](#x) [self](button.md#top)\n```\n[fenced](nowhere.md)\n```\n' >> "$d/components/button.md"
out=$(validate "$d"); rc=$?
if [ "$rc" = 0 ]; then ok "validate-repo: URLs, anchors and fenced links are not checked"; else bad "validate-repo: valid links rejected: $out"; fi

d=$(mk unindexed); echo '# extra' > "$d/tokens/sizing.md"
expect_err "file missing from INDEX.md" "$d" "INDEX.md does not list tokens/sizing.md"

d=$(mk audit-heading); sed -i '/## Vitals/d' "$d/audits/app.md"
expect_err "audit missing a required heading" "$d" "audits/app.md: missing heading '## Vitals'"

d=$(mk audit-commit); sed -i '/Commit/d' "$d/audits/app.md"
expect_err "audit missing commit line" "$d" "audits/app.md: missing '**Commit**"

d=$(mk audit-cites); echo 'see foo.c:1 and bar.c:2' >> "$d/audits/app.md"
expect_err "audit with 1-4 citations" "$d" "audits/app.md: fewer than 5 file:line citations"

d=$(mk template-no-meson); mkdir "$d/templates/c-app"
expect_err "template dir without meson.build" "$d" "templates/c-app: no meson.build"

# --- counts.sh ---
d=$(mk counts); out=$("$d/scripts/counts.sh"); rc=$?
want=$'skills=1\ncomponents=1\ntokens=1\naudits=1\nreference=1\ntemplates=1\nscripts=2'
if [ "$rc" = 0 ] && [ "$out" = "$want" ]; then ok "counts: key=value output excludes README/TEMPLATE"; else bad "counts: output (rc=$rc): $out"; fi

out=$("$d/scripts/counts.sh" --check 2>&1); rc=$?
if [ "$rc" = 1 ] && printf '%s\n' "$out" | grep -qF "README.md is stale"; then ok "counts --check: stale table exits 1"; else bad "counts --check stale (rc=$rc): $out"; fi

out=$("$d/scripts/counts.sh" --write 2>&1); rc=$?
if [ "$rc" = 0 ] && grep -qF '| Skills | 1 |' "$d/README.md" && grep -qx 'tail' "$d/README.md" && grep -qx '# readme' "$d/README.md" && ! grep -qx 'old' "$d/README.md"; then ok "counts --write: rewrites only the marked table"; else bad "counts --write (rc=$rc): $out"; fi

out=$("$d/scripts/counts.sh" --check 2>&1); rc=$?
if [ "$rc" = 0 ] && printf '%s\n' "$out" | grep -qF "up to date"; then ok "counts --check: fresh table exits 0"; else bad "counts --check fresh (rc=$rc): $out"; fi

echo '# more' > "$d/tokens/sizing.md"
"$d/scripts/counts.sh" --check >/dev/null 2>&1; rc=$?
if [ "$rc" = 1 ]; then ok "counts --check: new token file makes README stale"; else bad "counts --check after adding a token (rc=$rc)"; fi

d2=$(mk counts-nomarkers); echo '# readme' > "$d2/README.md"
out=$("$d2/scripts/counts.sh" --check 2>&1); rc=$?
if [ "$rc" = 2 ] && printf '%s\n' "$out" | grep -qF "lacks counts markers"; then ok "counts: README without markers exits 2"; else bad "counts no markers (rc=$rc): $out"; fi

out=$("$d/scripts/counts.sh" --bogus 2>&1); rc=$?
if [ "$rc" = 2 ] && printf '%s\n' "$out" | grep -qF "usage:"; then ok "counts: unknown flag prints usage, exits 2"; else bad "counts --bogus (rc=$rc): $out"; fi

echo
if [ "$fails" = 0 ]; then echo "check-scripts: all assertions hold"; else echo "check-scripts: $fails failure(s)"; exit 1; fi
