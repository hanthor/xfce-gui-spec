#!/bin/bash
# counts.sh — single source of truth for every number quoted in this repo.
#   scripts/counts.sh            print counts as key=value
#   scripts/counts.sh --write    rewrite the table between <!-- counts:start --> and <!-- counts:end --> in README.md
#   scripts/counts.sh --check    exit 1 if README.md's table is out of date (used by CI)
set -uo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT" || exit 2

n() { find "$@" 2>/dev/null | wc -l | tr -d ' '; }
skills=$(n skills -mindepth 2 -maxdepth 2 -name SKILL.md)
components=$(n components -maxdepth 1 -name '*.md' -not -name README.md)
tokens=$(n tokens -maxdepth 1 -name '*.md')
audits=$(n audits -maxdepth 1 -name '*.md' -not -name TEMPLATE.md -not -name README.md)
reference=$(n reference -maxdepth 1 -type f)
templates=$(n templates -mindepth 1 -maxdepth 1 -type d)
scripts=$(n scripts -maxdepth 1 -type f)

table() {
  cat <<TBL
| Layer | Count | Where |
|-------|-------|-------|
| Skills | $skills | \`skills/*/SKILL.md\` |
| Components | $components | \`components/\` |
| Token files | $tokens | \`tokens/\` |
| Real-app audits | $audits | \`audits/\` |
| Reference files | $reference | \`reference/\` |
| Compiling templates | $templates | \`templates/\` |
| Scripts | $scripts | \`scripts/\` |
TBL
}

case "${1:-}" in
  "")
    printf 'skills=%s\ncomponents=%s\ntokens=%s\naudits=%s\nreference=%s\ntemplates=%s\nscripts=%s\n' "$skills" "$components" "$tokens" "$audits" "$reference" "$templates" "$scripts" ;;
  --write|--check)
    start='<!-- counts:start -->'; end='<!-- counts:end -->'
    if ! grep -q "$start" README.md || ! grep -q "$end" README.md; then echo "README.md lacks counts markers" >&2; exit 2; fi
    new=$(mktemp)
    awk -v s="$start" -v e="$end" -v t="$(table)" '
      $0 == s { print; print t; skip=1; next }
      $0 == e { skip=0 }
      !skip { print }' README.md > "$new"
    if [ "$1" = "--write" ]; then cp "$new" README.md; rm -f "$new"; echo "README.md counts updated"
    else
      if cmp -s "$new" README.md; then rm -f "$new"; echo "counts: README.md is up to date"
      else diff -u README.md "$new" | head -20; rm -f "$new"; echo "counts: README.md is stale; run scripts/counts.sh --write" >&2; exit 1; fi
    fi ;;
  *) echo "usage: $0 [--write|--check]" >&2; exit 2 ;;
esac
