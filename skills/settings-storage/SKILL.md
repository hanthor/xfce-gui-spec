---
name: settings-storage
description: Choose and implement persistent settings and window state for an Xfce app: Xfconf channels and bindings, xfce_rc legacy files, GSettings keyfile exception, panel-plugin property bases. Use when adding preferences persistence, migrating from rc files or GSettings, or naming Xfconf channels and properties.
---

# Skill: Settings storage

Decision:

| Situation | Use |
|-----------|-----|
| New Xfce-native app, panel plugin, daemon | **Xfconf** (`components/xfconf-binding.md`) |
| Reading an old `~/.config/xfce4/...rc` | `xfce_rc_*` read-only, migrate to Xfconf (Whiskermenu plugin.cpp:68-81 is the model) |
| App also shipped outside Xfce (Flatpak, other DEs) and heavy GSettings use | GSettings with `g_keyfile_settings_backend_new` (Mousepad mousepad-settings-store.c:210; file `$XDG_CONFIG_HOME/Mousepad/settings.conf`) |
| Needs to follow desktop-wide look/behaviour | **read** channel `xsettings` (theme, fonts, DPI) instead of copying |

Steps for Xfconf:

1. Channel name = app name (`tokens/xfconf-naming.md`). `xfconf_init` at startup, `xfconf_shutdown` at exit.
2. Provide defaults in every getter; the app must run without `xfconfd`.
3. Store window width/height/maximised and bar visibility (`/window/width`, `/window/maximized`...). Thunar restores `last-window-width` default 640x480 (thunar-preferences.c:639-652); taskmanager stores `/window-width|height|maximized` (settings.h:24-26).
4. Preferences UI binds directly: `xfconf_g_property_bind (ch, "/show-toolbar", G_TYPE_BOOLEAN, check, "active")`. No Apply button (wiki `dev/hig/general`: "Instantly apply settings").
5. Wrap many properties in a GObject (`ThunarPreferences`, `TerminalPreferences`, ristretto `RsttoSettings`) whose property names are the Xfconf keys; map with `"/%s"` (thunar-preferences.c:1747). This gives `notify::` signals for free.
6. System-wide defaults: ship `xfconf/xfce-perchannel-xml/<channel>.xml` in `$datadir`/`$sysconfdir/xdg/xfce4/...`; the per-user file overrides.
7. Lockdown: Xfconf supports per-property locking (`xfconf/docs/spec/lockdown-behavior.txt`); `xfce_kiosk_new ("myapp")` for kiosk feature gating.

GSettings redirect: xfconf builds a GIO module (`-Dgsettings-backend`, default true, meson_options.txt:51-55) that registers the backend name `xfconf` (xfconf-giomodule.c:34) and stores every key in channel `gsettings` (xfconf-gsettings-backend.c:317). A GSettings app can therefore be pointed at Xfconf with the standard GIO selector `GSETTINGS_BACKEND=xfconf` (GIO mechanism; running it end to end was not tested here). Do not depend on it: it is opt-in per process.

Anti-patterns: GSettings/dconf as the only store in an Xfce-only app; storing paths without `g_get_user_config_dir`; reading Xfconf in a tight loop instead of caching via `notify`.
