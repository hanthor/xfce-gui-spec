---
name: quick-start
description: Scaffold a new Xfce GTK3 application in C with meson from the verified template and get it running. Use when asked to create, bootstrap or "hello world" an Xfce app.
---

# Skill: Scaffold a new Xfce app

1. Copy `templates/c-app/` to the new project; rename in one pass: app id `org.example.HelloDemo`, binary and Xfconf channel `hello-demo`, display name "Hello Demo" (no "Xfce"/"GTK" in the name).
2. Install dev packages (names from Fedora 45, verified: `meson gcc gtk3-devel libxfce4ui-devel xfconf-devel libxfce4util-devel gettext`; Debian/Ubuntu, verified: `meson gcc gettext libgtk-3-dev libxfce4ui-2-dev libxfce4util-dev libxfconf-0-dev`; panel plugin `libxfce4panel-2.0-dev`, Thunar extension `libthunarx-3-dev`).
3. Build and run: `meson setup build && meson compile -C build && ./build/src/hello-demo`. Xfconf needs a session bus (`dbus-run-session`) or it falls back to defaults.
4. Template already shows: `XfceGtkActionEntry` menubar and toolbar from one table, Xfconf-bound toggle, window size persistence, `XfceTitledDialog` preferences with Close button, gettext wiring, desktop file.
5. Add features by pattern, not by invention: [intent-map](../../reference/intent-map.md).
6. Before first commit: `scripts/lint-app.sh .`, `scripts/check-icons.sh .`.

Other lanes (Python, Vala, panel plugin, Thunar extension): [language-lanes](../language-lanes/SKILL.md).
Verification status: built and smoke-run in a Fedora 45 container against Xfce 4.20.x by `scripts/verify-templates.sh --smoke`; not run on GitHub runners or other distros.
