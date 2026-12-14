# Quickstart

Environment used for verification: Fedora 45 container, Xfce 4.20.x dev packages, GTK 3.24.52, meson 1.12.1, Vala 0.56.19.
Install (Fedora): `dnf install meson gcc gettext gtk3-devel libxfce4ui-devel libxfce4util-devel xfconf-devel xfce4-panel-devel Thunar-devel vala python3-gobject`.
Install (Debian/Ubuntu, verified on ubuntu:24.04 with Xfce 4.18.4): `apt install meson ninja-build gcc gettext libgtk-3-dev libxfce4ui-2-dev libxfce4util-dev libxfconf-0-dev libxfce4panel-2.0-dev libthunarx-3-dev python3-gi gir1.2-xfconf-0 gir1.2-libxfce4ui-2.0`. The Vala lane needs the Xfce `.vapi` files, which Debian/Ubuntu do not ship (Fedora does). Everything below is automated by `scripts/verify-templates.sh --smoke`.

## Lane 1: C + meson (primary)

```sh
cp -r templates/c-app ~/hello && cd ~/hello
meson setup build && meson compile -C build
dbus-run-session ./build/src/hello-demo      # Xfconf needs a session bus
```
Shows: action table -> menubar + toolbar, Xfconf-bound toggle, `XfceTitledDialog` preferences, saved window size.

## Lane 2: Python (PyGObject + GTK3 + Xfconf)

```sh
dbus-run-session python3 templates/python/hello_demo.py
```
Needs typelibs `Xfconf-0`, `Libxfce4ui-2.0`. Gotchas: [language-lanes](skills/language-lanes/SKILL.md).

## Lane 3: Vala

```sh
cd templates/vala && meson setup build && meson compile -C build && dbus-run-session ./build/hello-demo-vala
```

## Extras (compile-verified only)

- Panel plugin: `templates/panel-plugin` ([skills/panel-plugin](skills/panel-plugin/SKILL.md)); module must export `xfce_panel_module_construct`. Not loaded in a live panel here.
- Thunar extension: `templates/thunarx-extension` ([skills/thunar-extension](skills/thunar-extension/SKILL.md)); exports `thunar_extension_{initialize,shutdown,list_types}`. Not loaded in Thunar here.

## Check your work

```sh
scripts/lint-app.sh path/to/your/src
scripts/check-icons.sh path/to/your/src
```
