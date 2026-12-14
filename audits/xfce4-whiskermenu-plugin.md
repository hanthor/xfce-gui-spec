# Audit: xfce4-whiskermenu-plugin

> **Repo**: gitlab.xfce.org/panel-plugins/xfce4-whiskermenu-plugin · **Commit**: `932bda9` (2026-12-02) · **Language**: C++ (GTK3 C API, no gtkmm) · **Version at commit**: 2.10.0-dev
> **Audited**: 2026-12-14 · **UI**: code-built

## Window architecture

```
Plugin (plugin.cpp) -- XfcePanelPlugin with a GtkToggleButton + icon/label
└── Window (window.cpp): undecorated popup (set_decorated false :75, type hint MENU :78)
    ├── search entry, category buttons, favorites/recent/applications pages (search-page.cpp, favorites-page.cpp, applications-page.cpp)
    └── command buttons (logout, settings, lock) from command.cpp
Settings dialog (settings-dialog.cpp:84): XfceTitledDialog "Whisker Menu"
```

## Key patterns

### Plugin registered from C
- `register-plugin.c:20` holds `XFCE_PANEL_PLUGIN_REGISTER(whiskermenu_construct)` so the C++ code needs no macro tricks.

### Settings migration: rc -> Xfconf
- **Where**: `plugin.cpp:68-81`: load packaged defaults (`xfce4/whiskermenu/defaults.rc`), then the old rc file if it differs from the save location, then Xfconf via `xfce_panel_plugin_get_property_base`.
- **Copy it when**: changing storage of an existing plugin.

### Panel integration details
- `xfce_panel_plugin_add_action_widget` `plugin.cpp:154`; About+Configure items `:193-194`, custom menu item `:195`; `block_autohide` while open `:208`; `xfce_panel_plugin_position_widget` `:245`; `size_changed` `:439` divides by rows `:454`, `set_small` `:502,517`.

### Wayland via gtk-layer-shell
- **Where**: `meson.build:44` (optional `gtk-layer-shell-0`), `window.cpp:70-88` (`gtk_layer_is_supported`, `gtk_layer_init_for_window`, exclusive zone -1), fallback to a type-hinted X11 popup otherwise.

### Settings dialog
- `settings-dialog.cpp:84` mixed-button titled dialog, normal type hint `:90`, icon `org.xfce.panel.whiskermenu` `:91`, centered `:92`.

## Vitals

| Property | Value |
|----------|-------|
| Toolkit | gtk+-3.0, libxfce4panel-2.0, libxfce4ui, xfconf, optional gtk-layer-shell |
| Settings store | Xfconf under panel property base (+ legacy rc) |
| Wayland / X11 | layer-shell when supported, else X11 popup; 0 `GDK_IS_X11` guards |
| Flatpak | n/a (panel plugin) |

## Novel findings

- `command.cpp:280-284` puts a `GtkHeaderBar` on the countdown confirmation dialog (`m_timeout_details`, a `GTK_MESSAGE_QUESTION` dialog kept above and sticky): unconditional header bar, bypassing the user's `gtk-dialogs-use-header` choice (lint flags it).
- Largest real-world panel plugin; C++ is acceptable when the panel boundary stays C.

## Integration checklist

- [x] components/panel-plugin.md (migration + layer-shell)
