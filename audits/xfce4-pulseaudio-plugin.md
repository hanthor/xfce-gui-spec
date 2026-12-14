# Audit: xfce4-pulseaudio-plugin

> **Repo**: gitlab.xfce.org/panel-plugins/xfce4-pulseaudio-plugin · **Commit**: `460dc31` (2026-11-30) · **Language**: C · **Version at commit**: 0.5.1-dev
> **Audited**: 2026-12-14 · **UI**: `pulseaudio-dialog.glade`

## Window architecture

```
PulseaudioPlugin (object-style plugin, pulseaudio-plugin.c:138)  -> PulseaudioButton (icon, scroll/click)
└── popup PulseaudioMenu (pulseaudio-menu.c): ScaleMenuItem (volume), DeviceMenuItem, MprisMenuItem
Config dialog: XfceTitledDialog "dialog" from glade (pulseaudio-dialog.glade:64) with GtkNotebook "sections" (:120)
```

## Key patterns

### Object-style plugin
- **Where**: `XFCE_PANEL_DEFINE_PLUGIN (PulseaudioPlugin, pulseaudio_plugin)` `pulseaudio-plugin.c:138`; vfuncs `free_data` `:149`, `configure_plugin` `:151`.

### Rows/size maths and icon padding
- `size /= xfce_panel_plugin_get_nrows` `:300`; `XFCE_PANEL_PLUGIN_ICON_PADDING` `:336`; `xfce_panel_plugin_set_small (FALSE/TRUE)` `:361,365`.

### Xfconf per-plugin keys on the shared panel channel
- **Where**: `pulseaudio-config.c:1049-1061`: `xfconf_init`, channel `xfce4-panel`, key = `property_base + "/enable-keyboard-shortcuts"` bound with `xfconf_g_property_bind`.

### Glade dialog loaded from GResource
- **Where**: `pulseaudio-dialog.c:220-235` (`gtk_builder_add_from_resource`), guard `xfce_titled_dialog_get_type ()` `:227`; glade `<requires lib="libxfce4ui-2" version="4.11"/>` `:5`.

### Media-player control over D-Bus
- `pulseaudio-mpris.c:90-92` MPRIS2 via GDBus (no GNOME dependency).

## Vitals

| Property | Value |
|----------|-------|
| Toolkit | gtk+-3.0, libxfce4panel-2.0, libxfce4ui, xfconf, libpulse-mainloop-glib; optional keybinder-3.0, libnotify, libcanberra, libxfce4windowing (`meson.build:41-47`) |
| Settings store | Xfconf (panel channel, plugin base) |
| Wayland / X11 | 1 `GDK_IS_X11` guard; libxfce4windowing dependency (`meson.build:47`) |
| Spacing | glade `spacing 6` x6, 18 x2, 12 x1, `row_spacing 6` |

## Novel findings

- Lint: clean (0 findings): a good reference for the panel-plugin rules.
- Keyboard shortcut handling (multimedia keys) lives in the plugin (`PROP_ENABLE_MULTIMEDIA_KEYS`, `pulseaudio-config.c:106-109`), a pattern that does not carry over to Wayland without a global-shortcut protocol (not verified).

## Integration checklist

- [x] components/panel-plugin.md object style
