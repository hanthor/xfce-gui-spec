#!/bin/bash
# check-icons.sh — check icon names used in an Xfce/GTK3 source tree against the
# freedesktop Icon Naming Spec list (reference/freedesktop-icon-names.txt).
#
# Usage: scripts/check-icons.sh [--strict] [path]     (default path: .)
# Exit : 0 = no problems (non-spec names are notes), 1 = problems
#        with --strict, non-spec names also fail.
# What is extracted: literals passed to *icon_name* APIs, "icon-name"/"icon_name"
# properties, XML <property name="icon_name"> values, Icon= in .desktop files, and
# quoted hyphenated names on XfceGtkActionEntry lines.
set -uo pipefail

STRICT=0
if [ "${1:-}" = "--strict" ]; then STRICT=1; shift; fi
TARGET="${1:-.}"
SPEC_DIR="$(cd "$(dirname "$0")/.." && pwd)"
LIST="$SPEC_DIR/reference/freedesktop-icon-names.txt"
[ -f "$LIST" ] || { echo "missing $LIST" >&2; exit 2; }

cd "$TARGET" || exit 2

src_files=(--include='*.c' --include='*.cpp' --include='*.h' --include='*.vala' --include='*.py' --include='*.ui' --include='*.glade' --include='*.in' --include='*.desktop')
excl=(--exclude-dir=build --exclude-dir=_build --exclude-dir=.git --exclude-dir=po --exclude-dir=node_modules)

# Each pipeline prints file:line:name
lastq() { # keep only the last "quoted" literal of the match
  awk -F: '{ f=$1; l=$2; sub(/^[^:]*:[^:]*:/, ""); n=split($0, q, "\""); if (n >= 3) print f ":" l ":" q[n-1] }'
}
extract() {
  {
    # API calls: ..._icon_name ("name"   (also gtk_image_new_from_icon_name (name_var, ...) is skipped: not a literal)
    grep -rnoE "icon_name[a-z_]* *\( *([A-Za-z_>()-]+ *, *)?\"[A-Za-z0-9][A-Za-z0-9_.-]*\"" "${src_files[@]}" "${excl[@]}" . 2>/dev/null | lastq
    # GObject property style: "icon-name", "name"
    grep -rnoE "\"(icon-name|icon_name)\" *, *\"[A-Za-z0-9][A-Za-z0-9_.-]*\"" "${src_files[@]}" "${excl[@]}" . 2>/dev/null | lastq
    # GtkBuilder XML: <property name="icon_name">value</property>
    grep -rnoE "name=\"(icon[-_]name)\"[^>]*>[A-Za-z0-9][A-Za-z0-9_.-]*<" "${src_files[@]}" "${excl[@]}" . 2>/dev/null \
      | sed -E 's/^([^:]*:[0-9]+):.*>([A-Za-z0-9][A-Za-z0-9_.-]*)<$/\1:\2/'
    # .desktop Icon=
    grep -rnoE "^Icon=[A-Za-z0-9][A-Za-z0-9_.-]*" --include='*.desktop' --include='*.desktop.in' "${excl[@]}" . 2>/dev/null \
      | sed -E 's/^([^:]*:[0-9]+):Icon=(.*)$/\1:\2/'
    # action entry tables: quoted hyphenated names on XFCE_GTK_*_MENU_ITEM lines
    grep -rnE "XFCE_GTK_(IMAGE_)?(MENU|CHECK_MENU|RADIO_MENU)_ITEM" --include='*.c' "${excl[@]}" . 2>/dev/null \
      | awk -F: '{ f=$1; l=$2; rest=$0; sub(/^[^:]*:[^:]*:/, "", rest);
                   while (match(rest, /"[a-z][a-z0-9]*(-[a-z0-9]+)+"/)) { n=substr(rest, RSTART+1, RLENGTH-2); print f ":" l ":" n; rest=substr(rest, RSTART+RLENGTH) } }'
  } | sed -E 's#^\./##'
}

problems=0; notes=0; checked=0
declare -A seen
while IFS=: read -r file line name; do
  [ -n "$name" ] || continue
  [[ "$name" == "icon-name" || "$name" == "icon_name" ]] && continue
  key="$file:$line:$name"; [ -n "${seen[$key]:-}" ] && continue; seen[$key]=1
  checked=$((checked+1))
  base="${name%-symbolic}"
  # Reverse-DNS application icon: at least three dot-separated parts
  if [[ "$name" =~ ^[a-zA-Z0-9_-]+(\.[a-zA-Z0-9_-]+){2,}$ ]]; then continue; fi
  if grep -qxF "$base" "$LIST"; then continue; fi
  # Names that are plain words with no hyphen and no dot are likely app icons or unrelated strings
  if [[ "$name" != *-* && "$name" != *.* ]]; then continue; fi
  # Legacy-style rDNS typo: org.xfce without three parts
  if [[ "$name" == org.* ]]; then
    echo "  ✗ $file:$line: '$name' looks like an incomplete rDNS icon name (need org.<vendor>.<App>)"
    problems=$((problems+1)); continue
  fi
  hint=""
  if command -v python3 >/dev/null 2>&1; then
    hint=$(python3 -I -c 'import sys,difflib
n=sys.argv[1].removesuffix("-symbolic"); l=[x.strip() for x in open(sys.argv[2])]
m=difflib.get_close_matches(n,l,1,0.8)
print(" (did you mean \x27%s\x27?)"%m[0] if m else "")' "$name" "$LIST" 2>/dev/null)
  fi
  if [ "$STRICT" = 1 ]; then
    echo "  ✗ $file:$line: '$name' is not in the freedesktop naming list$hint"
    problems=$((problems+1))
  else
    echo "  · $file:$line: '$name' not in freedesktop list$hint (note: verify in your icon theme, give a fallback)"
    notes=$((notes+1))
  fi
done < <(extract | sort -u)

echo "check-icons: $checked icon literal(s) checked, $problems problem(s), $notes note(s)"
[ "$problems" = 0 ]
