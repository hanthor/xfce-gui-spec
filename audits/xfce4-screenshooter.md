# Audit: xfce4-screenshooter

> **Repo**: gitlab.xfce.org/apps/xfce4-screenshooter · **Commit**: `c314228` (2026-12-13) · **Language**: C · **Version at commit**: 1.11.4-dev
> **Audited**: 2026-12-14 · **UI**: code-built

## Window architecture

```
App (src/main.c) -- CLI options (GOptionEntry, :43) -> capture -> action dialogs
Settings dialog: XfceTitledDialog "Screenshot" (screenshooter-dialogs.c:878,887,1129)
└── GtkGrid: radio buttons (:947,960,983 "Entire screen" / active window / region), delay spin button (:247), checkboxes
Panel plugin: panel-plugin/screenshooter-plugin.c (button; size-changed :409)
```

## Key patterns

### One dialog, two modes (standalone vs panel plugin)
- **Where**: `screenshooter-dialogs.c:878-890`: plugin variant gets buttons Preferences/Help/Close, standalone gets Help/Preferences/Cancel/OK, all via `xfce_titled_dialog_new_with_mixed_buttons` with icon names (`"help-browser-symbolic"`, `"window-close-symbolic"`).

### Runtime backend dispatch X11 vs Wayland
- **Where**: `screenshooter-capture.c:42-43` (`GDK_IS_X11_DISPLAY` -> `screenshooter_capture_screenshot_x11`), files `screenshooter-capture-wayland.c`, `screenshooter-select-wayland.c`, `-x11.c` variants; protocol XML in `protocols/meson.build`.

### Split persistence: rc file for last-used options, Xfconf for actions
- **Where**: `screenshooter-utils.c:172-194` (`xfce_rc_simple_open`, keys `delay`, `region`, `action`, `show_mouse`), `screenshooter-custom-actions.c:86-106` (channel `xfce4-screenshooter`, `/actions/actions`).

### Plugin: panel size handling
- `screenshooter-plugin.c:116` divides by `xfce_panel_plugin_get_nrows`, `:121` icon size, `:371` `xfce_panel_plugin_set_small`, `:231,246` rc lookup/save location.

### Native file chooser preview
- `xfce_gtk_file_chooser_add_thumbnail_preview` at `screenshooter-dialogs.c:1422`.

## Vitals

| Property | Value |
|----------|-------|
| Toolkit | gtk+-3.0, libxfce4ui, libxfce4panel, xfconf |
| Settings store | mixed: xfce_rc + Xfconf |
| Wayland / X11 | 10 `GDK_IS_X11` guards, 24 raw X11 calls; separate Wayland capture/select sources |
| Desktop file | `Categories=GTK;Utility;` (`src/xfce4-screenshooter.desktop.in`) |
| Flatpak | not on Flathub (API 404) |

## Novel findings

- Uses `xfce_gtk_file_chooser_add_thumbnail_preview`, a libxfce4ui helper few apps know.
- Good worked example for the "degrade on Wayland" rule: 4.20 tour lists area/active-window capture as missing on Wayland.
- Uses `gtk_dialog_new_with_buttons` for a transfer dialog (`screenshooter-dialogs.c:617`).

## Integration checklist

- [x] skills/wayland-x11, components/titled-dialog
