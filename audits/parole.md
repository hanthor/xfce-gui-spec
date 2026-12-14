# Audit: Parole

> **Repo**: gitlab.xfce.org/apps/parole · **Commit**: `4f7404e` (2026-11-30) · **Language**: C (GStreamer 1.x) · **Version at commit**: 4.20.0-dev
> **Audited**: 2026-12-14 · **UI**: 8 GtkBuilder files in `data/interfaces/`

## Window architecture

```
GtkWindow (parole.ui)
├── <child type="titlebar"><placeholder/></child>   (parole.ui:47)  -- slot for an optional titlebar
└── GtkBox
    ├── GtkMenuBar "menubar" (:56)   _Media ...  (item "_Open..." :73)
    ├── video area (ParoleGst / GStreamer sink)
    ├── playlist side pane (playlist.ui)
    └── control bar (parole-button.c custom buttons)
```
Plugins live in `src/parole-plugins-manager.c` (GModule).

## Key patterns

### Menubar-first media player with a titlebar hook
- `parole.ui:47` placeholder + `:56` `GtkMenuBar`: SSD by default.

### Honour the user's dialog-header setting by hand
- **Where**: `parole-mediachooser.c:259`, `parole-open-location.c:190`: `g_object_get (settings, "gtk-dialogs-use-header", &use_header, ...)` before constructing `GtkDialog` with `use-header-bar`.
- **Copy it when**: you build `GtkDialog` yourself (see [components/header-bar-csd.md](../components/header-bar-csd.md)).

### Xfconf binding through GObject property nicks
- `parole-conf.c:959` channel `parole`; `:159-170` copies GObject property values into Xfconf using the property nick as key.

### Builder-driven UI
- 8 `.ui` files; custom CSS widget name `ParoleScale` (`parole-player.c:3532`).

## Vitals

| Property | Value |
|----------|-------|
| Toolkit | gtk+-3.0 >= 3.24.0, GStreamer >= 1.0 (base/video/audio/pbutils/tag), dbus-glib, libnotify, optional taglib (`meson.build:21-56`) |
| Settings store | Xfconf `parole` |
| Chrome | menubar, no header bar by default |
| Settings dialog | `parole-settings.ui` GtkDialog, **no** XfceTitledDialog in source (grep) |
| Wayland / X11 | 8 `GDK_IS_X11` guards, 7 raw X11 calls |
| Flatpak | not on Flathub (API 404) |

## Novel findings

- `dbus-glib` is still a hard dependency (deprecated upstream); an example of legacy to avoid in new apps.
- Menu strings use ASCII `...` (`parole.ui:73`).
- Lint: 8 hard-coded colour hits (custom drawing / CSS), 9 deprecated API hits.

## Integration checklist

- [x] Header-bar setting pattern in components/header-bar-csd.md
