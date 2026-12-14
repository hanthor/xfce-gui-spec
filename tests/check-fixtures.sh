#!/bin/bash
# check-fixtures.sh — assert what scripts/lint-app.sh and scripts/check-icons.sh report on the fixtures:
# every rule must fire on bad-app (at least N hits) and stay silent on good-app.
# Usage: tests/check-fixtures.sh        Exit: 0 = all assertions hold
set -uo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT" || exit 2
fails=0
ok() { printf '  ok   %s\n' "$1"; }
bad() { printf '  FAIL %s\n' "$1"; fails=$((fails+1)); }

bad_out=$(scripts/lint-app.sh tests/fixtures/bad-app 2>&1); bad_rc=$?
good_out=$(scripts/lint-app.sh tests/fixtures/good-app 2>&1); good_rc=$?
if [ "$bad_rc" = 1 ]; then ok "bad-app fails the lint"; else bad "bad-app exit code $bad_rc (want 1)"; fi
if [ "$good_rc" = 0 ]; then ok "good-app passes the lint"; else bad "good-app exit code $good_rc (want 0)"; fi

# hits for a rule = sum of its lines in the "hits per rule" summary
hits() { printf '%s\n' "$1" | awk -v r="$2" '/^== Summary ==/ { s=1; next } s && index($0, r) { n+=$1 } END { print n+0 }'; }
want() { # rule min
  local n; n=$(hits "$bad_out" "$1")
  if [ "$n" -ge "$2" ]; then ok "bad-app: '$1' >= $2 hit(s) (got $n)"; else bad "bad-app: '$1' wanted >= $2 hit(s), got $n"; fi
}
quiet() { # rule
  local n; n=$(hits "$good_out" "$1")
  if [ "$n" = 0 ]; then ok "good-app: '$1' silent"; else bad "good-app: '$1' has $n hit(s)"; fi
}
flagged() { # needle in bad-app output (use --all so the cap does not hide it)
  if printf '%s\n' "$all_bad" | grep -qF -- "$1"; then ok "bad-app flags: $1"; else bad "bad-app does not flag: $1"; fi
}
notflagged() { # needle absent from good-app output
  if printf '%s\n' "$all_good" | grep -qF -- "$1"; then bad "good-app wrongly flags: $1"; else ok "good-app does not flag: $1"; fi
}
all_bad=$(scripts/lint-app.sh --all tests/fixtures/bad-app 2>&1)
all_good=$(scripts/lint-app.sh --all tests/fixtures/good-app 2>&1)

want "Hardcoded colours" 6
want "Spacing off" 11
want "Deprecated" 4
want "Strings and i18n" 6
quiet "Hardcoded colours"; quiet "Spacing off"; quiet "Deprecated"; quiet "Strings and i18n"

# colour: Python tuple constant, hex string, float tuple, numeric set_source_rgb are hits; theme-derived channels are not
flagged "src/bad.py:9:SONAR = (0x2E / 255"
flagged 'src/bad.py:10:ACCENT = "#2EC4B6"'
flagged "src/bad.py:11:WARN_COLOR"
flagged "src/bad.py:23:    cr.set_source_rgb(0.1"
flagged "src/bad.vala:9:"
notflagged "set_source_rgba(fg.red"   # theme-derived channels, only the alpha is literal
notflagged "PLOT = (0x2E"            # lint-ignore: colour
# spacing: Python and Vala shapes
flagged "bad.py:15:spacing=8"
flagged "bad.py:16:set_border_width(5)"
flagged "bad.py:17:set_margin_top(10)"
flagged "bad.py:18:pack_start("
flagged "bad.vala:3:Box (Gtk.Orientation.VERTICAL, 7)"
flagged "bad.vala:4:margin_top = 10"
# deprecated GTK3 style API family
flagged "bad.py:21:    btn.override_color"
flagged "bad.py:22:    btn.modify_font"
flagged "bad.vala:8:    btn.override_background_color"
# i18n
flagged 'bad.py:19:    btn = Gtk.Button(label="Back")'
flagged "bad.py:20:    btn.set_tooltip_text"
flagged 'bad.vala:6:    var label = new Gtk.Label ("Untranslated Vala text")'
flagged 'bad.vala:7:    var btn = new Gtk.Button.with_label ("Next")'

# icons: multi-line and conditional calls are extracted; GNOME-only names are noted; typos get a hint
flagged "bad.py:30: 'view-reveal-symbolic' exists only in GNOME Adwaita"
flagged "bad.py:30: 'view-conceal-symbolic' exists only in GNOME Adwaita"
flagged "'docment-save' not in freedesktop list (did you mean 'document-save'?)"
notflagged "exists only in GNOME Adwaita"

# metainfo: a screenshot named in a raw URL must exist in the tree; --net HEAD-checks URLs (.invalid never resolves)
want "AppStream metainfo" 1
quiet "AppStream metainfo"
flagged "data/bad.metainfo.xml:7: screenshot 'main-window.png'"
net_out=$(scripts/lint-app.sh --net tests/fixtures/bad-app 2>&1)
if printf '%s\n' "$net_out" | grep -qF "example.invalid/bad -> HTTP 000"; then ok "--net flags an unresolvable URL"; else bad "--net did not flag example.invalid"; fi
if printf '%s\n' "$all_bad" | grep -qF "skipped: pass --net"; then ok "URL check is off by default"; else bad "URL check ran without --net"; fi
# StartupWMClass: advisory note when absent, silent when present
flagged "bad.desktop.in: no StartupWMClass="
notflagged "StartupWMClass="

printf '\n%s\n' "$([ "$fails" = 0 ] && echo "fixtures: all assertions hold" || echo "fixtures: $fails assertion(s) FAILED")"
[ "$fails" = 0 ]
