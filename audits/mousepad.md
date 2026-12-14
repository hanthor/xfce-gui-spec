# Audit: Mousepad

> **Repo**: gitlab.xfce.org/apps/mousepad · **Commit**: `d435076` (2026-12-01) · **Language**: C · **Version at commit**: 0.7.0-dev
> **Audited**: 2026-12-14 · **UI**: GtkBuilder `mousepad-prefs-dialog.ui`, GMenuModel `menus.ui` / `menus-common.ui`

## Window architecture

```
MousepadWindow (GtkApplicationWindow, mousepad-window.c:680)
└── GtkBox (:1307)
    ├── menubar_box (:1312) -> gtk_menu_bar_new_from_model (:1087)   GMenuModel from resources/gtk/menus.ui:16
    ├── toolbar_box (:1316)  (items taken from the same GMenuModel, mousepad-window.c:870 update_toolbar_item)
    ├── GtkNotebook          one MousepadDocument (GtkSourceView) per tab
    └── MousepadStatusbar (:1236)
```
`MousepadApplication` is a `GtkApplication` (mousepad-application.c:290).

## Key patterns

### GApplication + GMenuModel, but a classic menubar
- **What**: GNOME-style action/menu-model plumbing producing a traditional menubar; tooltips added by hand to menu items.
- **Where**: `mousepad-window.c:1057-1087` (`gtk_menu_new_from_model`, `gtk_menu_bar_new_from_model`, with a comment about GTK3); `resources/gtk/menus.ui:16`; tooltip code `mousepad-window.c:1600`.
- **Copy it when**: you want declarative menus and GAction accelerators yet keep the Xfce chrome.

### Settings: GSettings with a private keyfile backend
- **What**: full GSettings schema tree (`org.xfce.mousepad`, `.preferences`, `.state`, ...) stored in `$XDG_CONFIG_HOME/Mousepad/settings.conf` instead of dconf.
- **Where**: `mousepad-settings-store.c:209-211`, `mousepad-private.h:48` (`settings.conf`), schemas `org.xfce.mousepad.gschema.xml:48,53,59,317`.
- **Copy it when**: the app must also run well outside Xfce (Flatpak) and already has a schema; otherwise use Xfconf ([skills/settings-storage](../skills/settings-storage/SKILL.md)).

### Opt-in client-side decorations
- **What**: `client-side-decorations` boolean (also honours `GTK_CSD=1`); when off dialogs get no custom header bar.
- **Where**: `org.xfce.mousepad.gschema.xml:482`; `mousepad-util.c:454-504` (`mousepad_util_set_titlebar`, builds `gtk_header_bar_new` at :483); called by prefs/replace/encoding dialogs (`mousepad-prefs-dialog.c:111`, `mousepad-replace-dialog.c:190`, `mousepad-encoding-dialog.c:240`).

### Menubar visibility is a persisted preference
- `menubar-visible` and `menubar-visible-in-fullscreen` (`mousepad/org.xfce.mousepad.gschema.xml:426,447`).

### Plugins as loadable modules
- `meson.build:13` plugin directory `$libdir/mousepad/plugins`; `plugins/shortcuts-plugin/shortcuts-plugin.c:485` uses libxfce4ui's `xfce_shortcuts_editor_new_array` for rebindable shortcuts.

## Vitals

| Property | Value |
|----------|-------|
| Toolkit | gtk+-3.0, gtksourceview-4 (3 supported: `meson.build:24-25,37`), optional gspell |
| Settings store | GSettings (keyfile backend) |
| Chrome | menubar + toolbar (GMenuModel), statusbar; CSD opt-in |
| Settings dialog | `GtkDialog` + GtkBuilder `.ui` with `GtkNotebook` (`mousepad-prefs-dialog.c:88`, `.ui:218`), **not** XfceTitledDialog |
| Wayland / X11 | 1 `GDK_IS_X11` guard, 0 raw X11 calls |
| Flatpak | yes: `org.xfce.mousepad`, `org.freedesktop.Platform//26.08`, `--filesystem=host`, builds libxfce4ui itself |

## Novel findings

- Deliberate exception to "Xfconf for settings"; the app is the best template for dual-distribution (Xfce + Flatpak).
- Its preferences dialog does not use `XfceTitledDialog`; the lint's dialog check does not flag it because it is `GtkDialog` + builder.
- Spacing off-scale count 2, hard-coded colour 1 (lint 2026-12-14).

## Integration checklist

- [x] GSettings keyfile exception in skills/settings-storage
- [x] Flatpak details in skills/packaging
