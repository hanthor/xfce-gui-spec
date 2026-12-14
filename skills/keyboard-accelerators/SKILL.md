---
name: keyboard-accelerators
description: Define menus, toolbars and rebindable keyboard accelerators in an Xfce app with XfceGtkActionEntry, mnemonics and accel maps; standard shortcut table from Thunar and xfce4-terminal. Use when adding shortcuts, fixing conflicts, or making accelerators user-configurable.
---

# Skill: Keyboard model

Mechanism: [action-entry component](../../components/action-entry.md). Mnemonics on every
menu title and item (`_File`, `Close Ta_b`) and unique within a menu.

Observed defaults (Thunar thunar-window.c:669-735; Terminal terminal-window.c:395+):

| Action | Thunar | xfce4-terminal |
|--------|--------|----------------|
| New tab / window | `<Primary>t` / `<Primary>n` | `<control><shift>t` / `<control><shift>n` |
| Close tab / window | `<Primary>w` / `<Primary>q` (close window) | `<control><shift>w` / `<control><shift>q` |
| Copy / Paste | clipboard standard | `<control><shift>c` / `<control><shift>v` |
| Find | -- (location entry) | `<control><shift>f` |
| Zoom in/out/reset | -- | `<control>plus/minus/0` |
| Reload | `<Primary>r`, `F5` | -- |
| Undo / Redo | `<Primary>z` / `<Primary><shift>z` | -- |
| Toggle menubar | `<Primary>m` | -- |
| Help contents | `F1` | -- |
| Side pane | `F9`, `<Primary>b`, `<Primary>e` | -- |

Rules:

1. Document-style apps use plain Ctrl+letter. **Apps that host programs that need Ctrl+letter (terminals, emulators, remote desktops) use Ctrl+Shift+letter** (Terminal).
2. Provide aliases through extra entries with the same callback (Thunar `reload-alt-1` = F5, `reload-alt-2` = `Reload` key).
3. Persist user rebinding: `gtk_accel_map_save`/`_load` to `$XDG_CONFIG_HOME/<App>/accels.scm` (thunar-application.c:850-873).
4. Status-icon/notification area: default action on double-click or Space; menu on right-click or Shift+F10; Alt+Enter opens Properties (wiki `dev/hig/general`).
5. Do not define a GNOME-style shortcuts overlay (`GtkShortcutsWindow`); Parole has a shortcuts dialog (`parole-shortcuts.c`) and Mousepad has a shortcuts plugin, both optional.
6. Check conflicts with the window manager and with user-defined global shortcuts (xfce4-keyboard-shortcuts channel, xfsettingsd keyboard-shortcuts.c). Typical WM bindings (Alt+Tab, Alt+F4, Ctrl+Alt+arrows) are xfwm4 defaults that were not re-verified here; leave Super alone.
