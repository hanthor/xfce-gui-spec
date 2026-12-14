# Panel plugin (libxfce4panel-2.0, API 2.0)

Full compiling skeleton: `templates/panel-plugin/` (built on Xfce 4.20.x, loads as
`libhello.so` exporting `xfce_panel_module_construct`). Reference plugin:
`gitlab.xfce.org/panel-plugins/xfce4-sample-plugin`.

## Moving parts

| Part | Detail |
|------|--------|
| Registration | Function style: `XFCE_PANEL_PLUGIN_REGISTER (construct_func);` (`libxfce4panel/xfce-panel-macros.h:276`; variants `_WITH_CHECK`, `_FULL`; C++ plugins call it from a `.c` file, whiskermenu `register-plugin.c:20`). Object style: `XFCE_PANEL_DEFINE_PLUGIN (TypeName, type_name)` (`xfce-panel-macros.h:123`) with class vfuncs `free_data`, `configure_plugin`, `size_changed` (pulseaudio-plugin.c:138-151). Same module entry point either way. |
| Module file | `shared_module('<name>', ...)` installed to `$libdir/xfce4/panel/plugins` (panel loads `lib<name>.so`) |
| Desktop file | `$datadir/xfce4/panel/plugins/<name>.desktop`: `Type=X-XFCE-PanelPlugin`, `X-XFCE-Module=<name>`, `X-XFCE-Internal=false`, `X-XFCE-Unique=`, `X-XFCE-API=2.0` (sample.desktop.in) |
| Signals | `free-data`, `size-changed`, `orientation-changed`, `mode-changed`, `nrows-changed`, `save`, `configure-plugin`, `about`, `remote-event`, `removed` |
| Menu items | `xfce_panel_plugin_menu_show_configure (plugin)`, `_show_about`; skip About (wiki: discouraged) |
| Settings | `xfce_panel_plugin_xfconf_channel_new (plugin)` (channel `xfce4-panel`, base `/plugins/plugin-N`); legacy `xfce_panel_plugin_save_location` rc files |
| Sizing | `size /= xfce_panel_plugin_get_nrows (plugin)`; `xfce_panel_plugin_get_icon_size`; `xfce_panel_plugin_set_small (plugin, TRUE)` only for single-row plugins (pulseaudio-plugin.c:300,361) |
| Right-click | `xfce_panel_plugin_add_action_widget (plugin, widget)` on the main container |
| Config dialog | `xfce_titled_dialog`; keep one dialog pointer and `gtk_window_present()` it if open. `xfce_panel_plugin_block_menu` / `_unblock_menu` are `G_DEPRECATED` since 4.21.1 (xfce-panel-plugin.c:2438-2475, panel issue #937) and are absent from developer.xfce.org |
| Popup placement | `xfce_panel_plugin_position_widget` (whiskermenu plugin.cpp:245); `block_autohide` while a popup is open |
| Wayland | panel is a layer-shell client; popups from plugins must not assume X11 (`gtk-layer-shell` dependency in whiskermenu meson.build:44; panel NEWS 4.21.3 "wayland: Set layer-shell namespace") |

## UI rules (wiki `dev/hig/panel-plugins`, Xfce panel HIG)

- Three archetypes: **button** (opens a window/menu; toggle button while menu shown; icon left/top plus optional short, properly capitalised label), **input** (optional icon button + `GtkEntry`), **monitor** (icon + value label + meter).
- Orientations: horizontal, vertical (labels rotated 270), deskbar (vertical, labels not rotated).
- Border 1px when size < 26 else 2px; labels 2px padding; progress bars 8px; invisible `GtkEventBox` with `above_child` (`tokens/spacing.md`).
- Properties dialog: instant-apply, not modal, `XfceTitledDialog`, window icon set; context menu blocked while open.
- Tooltips: `gtk_widget_set_tooltip_text`; one sentence.

## Python panel plugins

`xfce4-sample-plugin/README.md` points at an experimental
`itsManjeet/sample-python-plugin`. Not verified here; prefer C for plugins.
Libxfce4panel has GIR (`Libxfce4panel-2.0.typelib`, present on Fedora 45) and a vapi, so Vala is viable.
