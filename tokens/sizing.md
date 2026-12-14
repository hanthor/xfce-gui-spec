# Sizing tokens

| Property | Value | Source |
|----------|-------|--------|
| Thunar default window | 640 x 480, remembered (`last-window-width/height`) | `thunar/thunar-preferences.c:639,652` |
| Window geometry persistence | every audited main window restores its last size | thunar-window.c:1047, ristretto main_window.c:1226, mousepad-window.c:835, taskmanager process-window.c:333 |
| Settings dialogs | not resizable (`gtk_window_set_resizable (..., FALSE)`) | thunar-preferences-dialog.c:267 |
| Panel size | 16 to 128 px per row, times number of rows | wiki `dev/hig/panel-plugins` |
| Panel icon size | `xfce_panel_plugin_get_icon_size (plugin)` (rounded, do not compute) | whiskermenu plugin.cpp:456 |
| Application icon sizes | 16, 24, 32, 48, 64, 96, 128 px | wiki `design/start` |
| Settings dialog min footprint | none specified; keep notebook pages short enough for a 1366x768 screen | unverified convention |

There is no minimum window width rule (Xfce does not target phones; do not
add adaptive breakpoints). Minimum practical window: keep the main toolbar
usable at ~480 px wide (Ristretto and Mousepad default-size around 640).
