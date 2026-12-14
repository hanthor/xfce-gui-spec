# Audit: Thunar

> **Repo**: gitlab.xfce.org/xfce/thunar · **Commit**: `a7451b0` (2026-12-14) · **Language**: C · **Version at commit**: 4.21.8-dev
> **Audited**: 2026-12-14 · **UI**: code-built, plus `thunar-uca-editor.ui`

## Window architecture

```
ThunarWindow (GtkWindow, thunar-window.c:763)
└── GtkGrid (window->grid)
    ├── GtkMenuBar (thunar-window.c:1062)            File Edit View Go Bookmarks Help
    ├── location GtkToolbar (:1237-1238)             (or GtkHeaderBar when misc-use-csd, :1229)
    ├── GtkPaned (:1108)                             side pane (shortcuts/tree) | right pane
    │   └── GtkPaned (:1196) of two XfceNotebook sets (split view, F3)
    └── ThunarStatusbar (:1300)
```

## Key patterns

### One action table drives menus, toolbar, accelerators
- **What**: `static XfceGtkActionEntry thunar_window_action_entries[]` (id, accel path, default accel, item type, label, tooltip, icon, callback).
- **Where**: `thunar/thunar-window.c:669` (e.g. new tab `<Primary>t` at :672 with icon `tab-new`; menubar toggle `<Primary>m` in the same table); accel map persisted to `Thunar/accels.scm` (`thunar-application.c:78,850,873`).
- **Copy it when**: any app with more than ~10 commands ([components/action-entry.md](../components/action-entry.md)).

### CSD is a default-off preference
- **What**: `misc-use-csd` (default `FALSE`) moves menubar+toolbar into a `GtkHeaderBar`.
- **Where**: `thunar-preferences.c:1510-1519`, read at `thunar-window.c:1015`, branch at `:1229-1238`, `thunar_window_csd_update` `:2079`.
- **Copy it when**: you want header bars without breaking Xfce users ([components/header-bar-csd.md](../components/header-bar-csd.md)).

### Preferences object mirrors Xfconf
- **What**: `ThunarPreferences` GObject; every GObject property is an Xfconf key `"/%s"`; channel `thunar`.
- **Where**: `thunar-preferences.c:1693` (channel), `:1747` (key building), defaults like `last-window-width` 640 / `last-window-height` 480 at `:639-652`; legacy `Thunar/thunarrc` migration at `:1878-1883`.
- **Copy it when**: many settings with `notify::` consumers ([skills/settings-storage](../skills/settings-storage/SKILL.md)).

### Preferences dialog = XfceTitledDialog + XfceNotebook
- **Where**: `thunar-preferences-dialog.c:266-285` (icon, non-resizable, title, Close + Help buttons via `xfce_titled_dialog_add_action_widget`), `xfce_notebook_new` at `:285`, `border_width 6` notebook.
- **Copy it when**: standard Xfce settings dialog ([skills/preferences-dialog](../skills/preferences-dialog/SKILL.md)).

### Extensibility: thunarx + in-tree UCA module
- **Where**: `thunarx/thunarx.h:45,91` macros; custom actions in `thunar-uca/` with `Thunar/uca.xml` (`thunar-uca-model.c:253`); archive plugin audited separately ([thunar-archive-plugin](thunar-archive-plugin.md)).

### Deprecated GTK3 widgets still present
- `GtkHBox`/`GtkVBox` subclasses: `thunar-location-entry.c:97`, `thunar-size-label.c:98`, `thunar-progress-view.c:108` (lint `scripts/lint-app.sh` flags them).

## Vitals

| Property | Value |
|----------|-------|
| Toolkit / min versions | gtk+-3.0 >= 3.24.41, glib >= 2.80, Xfce libs >= 4.20 (`meson.build:22-26`) |
| Settings store | Xfconf channel `thunar` (+ legacy rc) |
| Chrome | menubar + toolbar (default); header bar opt-in |
| Default size | 640x480, remembered |
| Settings dialog | `XfceTitledDialog` (Close/Help), not resizable |
| Wayland / X11 | few guards (2 `GDK_IS_X11`), 9 raw X11 calls (grep) |
| Flatpak | not on Flathub (API 404, 2026-12-14) |

## Novel findings

- Application class is `GtkApplication` (`thunar-application.c:292`) while window stays `GtkWindow`: single-instance via GApplication/D-Bus without adopting GMenuModel.
- Spacing is the 6/12 pair plus off-scale values (3, 10, 15): the lint finds 35 off-scale calls.
- Menu text uses ASCII `...` ("Pr_eferences...", `thunar-window.c:682`).

## Integration checklist

- [x] Action table, CSD pref, preferences object in components/tokens
- [x] Listed in INDEX.md and reference/sources.md
