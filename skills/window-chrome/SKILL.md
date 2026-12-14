---
name: window-chrome
description: Decide and build the main window structure of an Xfce app: menubar, toolbar, statusbar, tabs, window title rules, and the opt-in header-bar path. Use when scaffolding a main window, converting a GNOME header-bar app, or auditing titles, menus and toolbars.
---

# Skill: Window chrome

Default structure and the opt-in variant: [menubar-toolbar](../../components/menubar-toolbar.md), [header-bar-csd](../../components/header-bar-csd.md).

Checklist (wiki `dev/hig/general` plus audited apps):

- Title: document basename or "Application Name"; `*` prefix when modified; "Unsaved <type>" before first save; no version numbers (wiki).
- Menus: `_File _Edit _View _Help` minimum; `Preferences` under Edit (Thunar, Terminal, Mousepad); `Quit`/`Close Window` under File; About under Help. Menu items that open dialogs end with `...`.
- Menubar can be hidden by the user, and the pref persists (`last-menubar-visible`, `<Primary>m`).
- Toolbar: icon buttons from freedesktop names, always with tooltips; user-hideable.
- Statusbar: optional; show full path or selection summary (Thunar). Persist visibility.
- Tabs: `GtkNotebook`/`XfceNotebook`, `<Primary>t/w`, `<Primary>Page_Up/Down` (Terminal: `<control>Page_Up` terminal-window.c:760). Single Document Interface windows unless there is reason (wiki).
- Do not draw your own window borders; hints only.
- Windows appear in the panel task list (primary windows), utility windows do not.
- Show the window early, load content after (wiki).
- Header-bar opt-in: a boolean pref, default **FALSE**, as in Thunar `misc-use-csd`; when on, move menubar+toolbar into a `GtkHeaderBar` (thunar-window.c:1231) and keep all actions reachable via accelerators.
- Window geometry persistence: see `tokens/sizing.md`.
