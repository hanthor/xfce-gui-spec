#!/bin/bash
# verify-templates.sh — build the four template lanes and import-check the Python one.
# Needs: meson, ninja, gcc, Xfce 4.16+ dev packages (libxfce4ui-2, libxfconf-0,
# libxfce4panel-2.0, thunarx-3), valac for the Vala lane, PyGObject + Xfconf/Libxfce4ui typelibs for Python.
# Each lane is skipped (not failed) when its toolchain is absent; at least one must build.
# Fedora:  dnf install meson ninja-build gcc vala gettext python3-gobject gtk3-devel libxfce4ui-devel xfconf-devel xfce4-panel-devel Thunar-devel
# Usage:   scripts/verify-templates.sh [--smoke]   (--smoke also runs under xvfb-run + dbus-run-session if present)
set -uo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
SMOKE=0; [ "${1:-}" = "--smoke" ] && SMOKE=1
work=$(mktemp -d); trap 'rm -rf "$work"' EXIT
built=0; failed=0

lane() { # name, dir, pkg-config deps...
  local name="$1" dir="$2"; shift 2
  if ! command -v meson >/dev/null 2>&1 || ! pkg-config --exists "$@" 2>/dev/null; then
    echo "skip  $name (missing: meson or pkg-config deps: $*)"; return
  fi
  if meson setup "$work/$name" "$ROOT/templates/$dir" >"$work/$name.log" 2>&1 && ninja -C "$work/$name" >>"$work/$name.log" 2>&1; then
    echo "ok    $name"; built=$((built+1))
  else
    echo "FAIL  $name"; tail -20 "$work/$name.log"; failed=$((failed+1))
  fi
}

lane c-app c-app gtk+-3.0 libxfce4ui-2 libxfconf-0 libxfce4util-1.0
lane panel-plugin panel-plugin gtk+-3.0 libxfce4panel-2.0 libxfce4ui-2 libxfconf-0
lane thunarx-extension thunarx-extension gtk+-3.0 thunarx-3 libxfce4util-1.0
# Debian/Ubuntu (noble, trixie) do not ship libxfce4ui-2.vapi / libxfconf-0.vapi: skip instead of fail.
have_vapi() { find /usr/share/vala* /usr/local/share/vala* -name 'libxfce4ui-2.vapi' 2>/dev/null | grep -q .; }
if command -v valac >/dev/null 2>&1 && have_vapi; then
  lane vala vala gtk+-3.0 libxfce4ui-2 libxfconf-0
else echo "skip  vala (valac or the Xfce .vapi files missing; Debian/Ubuntu do not package them)"; fi

if python3 -I -c 'import gi; gi.require_version("Gtk","3.0"); gi.require_version("Xfconf","0"); gi.require_version("Libxfce4ui","2.0")' 2>/dev/null; then
  if python3 -I -m py_compile "$ROOT/templates/python/hello_demo.py"; then echo "ok    python (compiles, typelibs present)"; built=$((built+1)); else echo "FAIL  python"; failed=$((failed+1)); fi
else echo "skip  python (PyGObject or Xfconf/Libxfce4ui typelibs missing)"; fi

if [ "$SMOKE" = 1 ] && [ -x "$work/c-app/src/hello-demo" ] && command -v xvfb-run >/dev/null 2>&1 && command -v dbus-run-session >/dev/null 2>&1; then
  if timeout 20 xvfb-run -a dbus-run-session -- sh -c "'$work/c-app/src/hello-demo' & pid=\$!; sleep 3; kill -0 \$pid && kill \$pid" >/dev/null 2>&1; then
    echo "ok    c-app smoke (window stayed up 3s)"; else echo "FAIL  c-app smoke"; failed=$((failed+1)); fi
fi

echo "verify-templates: $built built, $failed failed"
[ "$failed" = 0 ] && [ "$built" -gt 0 ]
