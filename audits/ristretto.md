# Audit: Ristretto

> **Repo**: gitlab.xfce.org/apps/ristretto · **Commit**: `27196bf` (2026-12-02) · **Language**: C · **Version at commit**: 0.14.0-dev
> **Audited**: 2026-12-14 · **UI**: GtkUIManager XML resource `main_window_ui.xml`, code-built widgets

## Window architecture

```
RsttoMainWindow (GtkWindow, main_window.c:888)
├── menubar + toolbar from GtkUIManager (gtk_ui_manager_add_ui_from_resource, :1091)
├── image viewer + icon bar (rstto_icon_bar, thumbnails via Tumbler thumbnailer.c)
└── statusbar (toggle action "show-statusbar", :660)
```

## Key patterns

### Settings as a bound GObject
- **What**: `RsttoSettings` GObject properties bound to Xfconf keys, grouped paths.
- **Where**: `settings.c:154` (channel `ristretto`), `:189-203` (`/window/width`, `/window/height`, `/window/toolbar/show`, `/slideshow/timeout`, `/window/bgcolor-override`), `rstto_xfconf_ensure_gdkrgba` `:203`.

### Deprecated action stack still alive
- **Where**: `static GtkActionEntry action_entries[]` `main_window.c:343`, `GtkUIManager` at `:1091`. Both generations (GtkAction vs `XfceGtkActionEntry`) coexist in the wild.

### Window geometry restore
- `gtk_window_set_default_size (window, window_width, window_height)` `main_window.c:1226`.

### libxfce4windowing adoption
- `meson.build:26` requires `libxfce4windowing >= 4.20.0`; used in `image_viewer.c:333,368,373` (`xfw_screen_get_default`, `xfw_screen_get_windows`, `xfw_window_get_class_ids`) to find its own windows without X11 calls.

### Preferences dialog
- `GtkDialog` subclass, `GtkNotebook` pages (`preferences_dialog.c:153,227,262`), not XfceTitledDialog.

## Vitals

| Property | Value |
|----------|-------|
| Toolkit | gtk+-3.0 >= 3.24.0 (`meson.build:21`) |
| Settings store | Xfconf `ristretto` |
| Chrome | menubar + toolbar (UI manager), icon bar, statusbar |
| Wayland / X11 | 2 `GDK_IS_X11` guards, 10 raw X11 calls |
| Flatpak | yes `org.xfce.ristretto` (Platform//26.08, `--filesystem=host`, `--socket=session-bus` for Tumbler) |
| Spacing | `gtk_box_new (_, 0)` x17; 4px used in places |

## Novel findings

- Lint reports 85 deprecated-API hits (GtkAction/UIManager/stock), the highest of the audited apps: use it as a *migration* example, not a template.
- 4px spacing appears (`gtk_grid_set_row_spacing (_, 4)`): tolerated by the lint.

## Integration checklist

- [x] Deprecation note in components/action-entry.md
- [x] Flatpak finish-args in skills/packaging
