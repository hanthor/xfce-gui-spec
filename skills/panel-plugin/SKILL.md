---
name: panel-plugin
description: Create an Xfce panel plugin (libxfce4panel-2.0) in C with meson: registration, desktop file, sizing for rows and orientation, Xfconf settings, configure dialog. Use when asked to write, port, or audit an Xfce panel plugin or applet.
---

# Skill: Panel plugin

1. Copy `templates/panel-plugin/` (compiles against 4.16+; verified 4.20.x). Rename module (`'hello'` in `panel-plugin/meson.build` and `X-XFCE-Module=` must match).
2. Component reference: [panel-plugin](../../components/panel-plugin.md). UI rules: wiki panel HIG, summarised there and in `tokens/spacing.md`.
3. Required behaviours (audit list):
   - [ ] `XFCE_PANEL_PLUGIN_REGISTER` present; module exports `xfce_panel_module_construct` (`nm -D lib<name>.so`)
   - [ ] `size-changed` handler divides by `xfce_panel_plugin_get_nrows`; uses `get_icon_size` for icons (do not hard-code 16)
   - [ ] `orientation-changed` rotates labels in vertical mode (270)
   - [ ] eventbox invisible, `add_action_widget` set, container border 1/2px
   - [ ] settings in Xfconf property base, not a private dotfile (sample plugin's rc approach is legacy)
   - [ ] configure dialog = `XfceTitledDialog`, one dialog (present it again if open; `block_menu` is deprecated since 4.21.1), instant apply, no modal
   - [ ] no About item unless useful; no Help context-menu item
   - [ ] translations: `xfce_textdomain` in construct
   - [ ] no X11-only calls without `GDK_IS_X11_DISPLAY` guard (`skills/wayland-x11/SKILL.md`)
4. Install paths: module `$libdir/xfce4/panel/plugins/`, desktop `$datadir/xfce4/panel/plugins/`. Restart: `xfce4-panel -r`.
5. Test without installing: `meson devenv`, or install to a prefix and set `XDG_DATA_DIRS`/`LD_LIBRARY_PATH`; unverified here beyond compile and symbol check.
6. Popup windows (menus, calendars): position with `xfce_panel_plugin_position_widget`, block autohide while visible (whiskermenu plugin.cpp:208,245).
7. C++ is fine (Whiskermenu) as long as the registration lives in a C translation unit.
