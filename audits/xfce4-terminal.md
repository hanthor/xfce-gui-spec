# Audit: xfce4-terminal

> **Repo**: gitlab.xfce.org/apps/xfce4-terminal · **Commit**: `99e6491` (2026-12-02) · **Language**: C (VTE) · **Version at commit**: 1.2.0-dev
> **Audited**: 2026-12-14 · **UI**: code-built (no .ui/.glade)

## Window architecture

```
TerminalWindow (GtkWindow, terminal-window.c:1014)
└── GtkBox
    ├── GtkMenuBar (:1112)   File Edit View Terminal Tabs Help
    ├── GtkToolbar (:1121)   new tab, new window, copy, paste ... (from action entries)
    └── GtkNotebook          one TerminalScreen (VTE) per tab
```
Separate `TerminalWindowDropdown` (drop-down mode) with a legacy `GtkStatusIcon`.

## Key patterns

### Ctrl+Shift accelerators for apps that host programs
- **Where**: action table `terminal-window.c:395`; new tab `<control><shift>t` (:410), copy `<control><shift>c` (:500), find `<control><shift>f` (:690), zoom `<control>plus` (:600).
- **Copy it when**: the app forwards plain Ctrl+letter to a child ([skills/keyboard-accelerators](../skills/keyboard-accelerators/SKILL.md)).

### Menubar and toolbar both user-hideable
- **Where**: `misc-menubar-default` / `misc-toolbar-default` properties, `terminal-preferences.c:917-960`; widgets built at `terminal-window.c:1112,1121`; "Show/hide window decorations" action `:883`, implemented with `gtk_window_set_decorated` (`:2584`).

### Preferences: XfceTitledDialog + notebook, built in code
- **Where**: `terminal-preferences-dialog.c:142` (type), `:225` (not resizable), `:229` (guarded `create_action_area` for libxfce4ui < 4.19.3), `:248` notebook, `:259` page box `"border-width", 12, "spacing", 18`.
- **Copy it when**: you prefer code over Glade.

### Xfconf with graceful failure
- **Where**: `terminal-preferences.c:1306` (`xfconf_init`, "don't set a channel if xfconf init failed" comment at :1305), channel `xfce4-terminal` `:1314`, key naming `"/%s"` `:1364`.

### Version-guarded API use
- **Where**: `terminal-preferences-dialog.c:113,228` (`LIBXFCE4UI_CHECK_VERSION (4, 21, 8)`, `(4, 19, 3)`).

## Vitals

| Property | Value |
|----------|-------|
| Toolkit | gtk+-3.0, libxfce4ui-2, libxfce4util, xfconf, VTE |
| Settings store | Xfconf `xfce4-terminal`; accel map `xfce4/terminal/accels.scm` (doc/xfce4-terminal.xml:709) |
| Chrome | menubar + toolbar, both optional |
| Settings dialog | `XfceTitledDialog`, notebook, Close + Help |
| Wayland / X11 | 4 `GDK_IS_X11` guards, 18 raw X11 calls (grep) |
| Flatpak | not on Flathub (API 404) |

## Novel findings

- Still on deprecated `GtkAction` for the encoding menu (`terminal-window.c:361`) and `GtkStatusIcon` for dropdown (`terminal-window-dropdown.c:146,660`).
- Colour-scheme palettes are hex literals by design (`terminal-preferences.c:412+`): the hard-coded colour lint is a false positive for terminal palettes.
- `xfce4-terminal-settings.desktop.in` Name contains "Xfce" (violates wiki `dev/hig/general`).

## Integration checklist

- [x] Ctrl+Shift rule in skills/keyboard-accelerators
- [x] Listed in INDEX.md and reference/sources.md
