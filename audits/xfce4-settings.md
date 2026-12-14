# Audit: xfce4-settings (dialogs, manager, xfsettingsd)

> **Repo**: gitlab.xfce.org/xfce/xfce4-settings · **Commit**: `ae53dc7` (2026-12-13) · **Language**: C · **Version at commit**: 4.21.3-dev
> **Audited**: 2026-12-14 · **UI**: 10 `.glade` files in `common/resources/`

## Window architecture

```
Settings Manager: XfceSettingsManagerDialog (XfceTitledDialog, xfce-settings-manager-dialog.c:125)
├── GtkSearchEntry filter (:230)
├── GtkScrolledWindow category list (:243, entries from garcon_menu_new_for_path :202)
└── GtkSocket area (:60-62, :266-272) hosting an individual dialog's plug
Individual dialog (e.g. Appearance): XfceTitledDialog "dialog" (appearance-dialog.glade:110)
└── GtkNotebook "plug-child" (:169)  (the part reparented into the manager via GtkPlug)
```

## Key patterns

### Glade/GtkBuilder + GResource + XfceTitledDialog
- **Where**: `appearance-dialog.glade:5` (`<requires lib="libxfce4ui-2" version="4.13"/>`), `:110`; loaded with `gtk_builder_add_from_resource` (`appearance-settings/main.c:2853`) after `xfce_titled_dialog_get_type ()` registers the type (`:2830`).

### Instant-apply via `xfconf_g_property_bind`
- **Where**: `main.c:1696` (`/Xfce/SyncThemes` -> `GtkSwitch`), `:1711` (`/Gtk/DialogsUseHeader`); 43 `xfconf_g_property_bind` calls across the module.

### Embeddable dialog (X11)
- **Where**: `--socket-id` option `main.c:92-95`; `GDK_IS_X11_DISPLAY` + `GtkPlug` path `:2863-2870`; `X-XfcePluggable=true` in `xfce4-appearance-settings.desktop.in`.

### Settings daemon reads Xfconf and publishes X Settings
- **Where**: defaults `xfsettingsd/xsettings.xml:9-41` (`/Net/ThemeName` = Adwaita, `/Xft/...`, `DialogsUseHeader=false`), module `xfsettingsd/gtk-settings-module.c:39`; `xfsettingsd/` has `*-x11.c` and `*-wayland.c` pairs (displays, keyboard layout) and private protocols in `protocols/meson.build:6-8`.

### Help integration
- **Where**: `X-XfceHelpPage=appearance` in the desktop file and `xfce_dialog_show_help_with_version` at `main.c:2763`.

## Vitals

| Property | Value |
|----------|-------|
| Toolkit | gtk+-3.0, libxfce4ui-2, libxfce4util, xfconf, garcon-1 |
| Settings store | Xfconf channels `xsettings`, `xfwm4`, `pointers`, `keyboards`, `displays`... |
| Chrome | no menubar; dialog with Close/Help; manager has "All Settings" back button (`xfce-settings-manager-dialog.c:211-215`) |
| Spacing | glade `spacing 6` x33, `12` x19, `18` x11 |
| Wayland / X11 | 41 `GDK_IS_X11` guards vs 161 raw X11 calls: X11-heavy, Wayland paths added per module |

## Novel findings

- The only audited code that still depends on `GtkPlug`/`GtkSocket`; any GTK4 move would force redesign.
- `theme-schedule.c:330` mentions "GTK4, libadwaita and the settings portals": it publishes colour-scheme hints for foreign toolkits, it does not target GTK4.
- `.desktop` categories include `X-XfceSettingsDialog`, `OnlyShowIn=XFCE;`.

## Integration checklist

- [x] components/settings-dialog.md
- [x] tokens/spacing (6/12/18)
