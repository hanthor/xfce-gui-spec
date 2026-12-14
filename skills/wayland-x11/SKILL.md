---
name: wayland-x11
description: Write Xfce GTK3 code that works on X11 and degrades correctly on Wayland: display guards, libxfce4windowing, gtk-layer-shell, features that do not exist on Wayland. Use when an app calls gdk_x11_*, XID, GtkPlug/GtkSocket, global grabs, or when reviewing Wayland support.
---

# Skill: X11-first, Wayland-aware

Status (verified 2026-12-14, `reference/version-status.md`): Xfce 4.20 shipped
**experimental** Wayland support; 4.22 is "stabilization", not X11 parity.
xfwm4 stays X11-only; the Wayland compositor is a new project, **xfwl4**.

Rules:

1. Never call `gdk_x11_*`, `GDK_WINDOW_XID`, `XQueryTree`... without a guard. Pattern: `if (GDK_IS_X11_DISPLAY (gdk_display_get_default ())) { ... }` (taskmanager task-manager.c:81, process-window.c:349; xfce4-settings: 41 guards vs 161 raw X11 calls, i.e. still X11-heavy).
2. Window/workspace/monitor queries go through **libxfce4windowing** (`XfwScreen`, `XfwWindow`, `XfwMonitor`, `XfwWorkspace`; headers in `libxfce4windowing/libxfce4windowing/`), not libwnck/Xlib. Adopted so far by the panel tasklist, ristretto, pulseaudio plugin (meson dependency). It is a `libxfce4windowing-0` pkg.
3. Panel-like or popup-at-position windows on Wayland need `gtk-layer-shell` (panel sets a layer-shell namespace; whiskermenu optional dependency meson.build:44). Plain apps do not.
4. `GtkPlug`/`GtkSocket` embedding (Settings Manager) is X11 only; provide a stand-alone path (`components/settings-dialog.md`).
5. Clipboard/screenshots/global shortcuts differ: libxfce4ui 4.21.10 gained an `XfceClipboardManager` with Wayland backend and a D-Bus interface (NEWS); screenshooter ships Wayland protocol code (`protocols/meson.build`) and 4.20 lists "screenshots of a selected area or the active window" as missing on Wayland.
6. Do not set window position/stacking hints and expect them to work on Wayland (`gtk_window_move`, keep-above are ignored or compositor-controlled; panel NEWS: "Make 'Keep Below' option Wayland exclusive").
7. Set `StartupNotify=true`; libxfce4ui now uses `GdkAppLaunchContext` for activation tokens on Wayland.
8. Test both: `startxfce4 --wayland` (4.20 tour) with labwc or wayfire; on X11 just run. Features absent in 4.20 Wayland session (tour420): workspaces, some systray icons, keyboard/mouse settings.
9. Flatpak: `--socket=fallback-x11 --socket=wayland` (org.xfce.mousepad manifest).
