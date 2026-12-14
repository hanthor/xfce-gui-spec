# Anti-patterns and release checklist

## Do not

| Anti-pattern | Why | Instead |
|--------------|-----|---------|
| libadwaita / GTK4 / Qt | not Xfce platforms; separate theme, memory cost | GTK3 + libxfce4ui (`reference/version-status.md`) |
| Always-on `GtkHeaderBar` with hamburger | overrides SSD default; breaks WM theming | menubar+toolbar; header bar behind a default-off pref |
| OK/Apply/Cancel on a preferences dialog | wiki: apply instantly | `xfconf_g_property_bind`, Close button |
| GSettings/dconf as only store (Xfce-only app) | no dconf on minimal Xfce; Xfconf is the desktop store | Xfconf; or GSettings keyfile backend if dual-distributed |
| `XFCE_GTK_PADDING` | does not exist | 6/12 tokens |
| Hard-coded colours/fonts | ignores theme, high contrast | theme colours, xsettings |
| `GtkStatusIcon` | deprecated since GTK 3.14; X11-era | panel plugin, or StatusNotifier through a library |
| `GtkAction*`/`GtkUIManager`/`GTK_STOCK_*` | deprecated | `XfceGtkActionEntry`, icon names |
| `gdk_x11_*` unguarded | crashes on Wayland | `GDK_IS_X11_DISPLAY` + libxfce4windowing |
| Name "Xfce Something" / "GTK Something" | wiki `dev/hig/general` | functional name |
| Plain Ctrl+letter shortcuts in terminal-like apps | collide with child programs | Ctrl+Shift+letter |
| `g_strconcat` of UI fragments | untranslatable | whole sentences with `%s` |
| Modal/system-modal windows without exit | wiki | non-modal or Cancel |
| Sense-reversing checkboxes ("Disable ...") | wiki strings guide | "Use ..." / "Show ..." |
| Settings dialogs with `GtkAssistant` or sidebar libraries | not Xfce style | notebook |
| Per-plugin dotfiles for new panel plugins | legacy | panel property base in Xfconf |

## Release checklist

- [ ] `scripts/lint-app.sh .` clean or every finding triaged
- [ ] builds on oldest supported Xfce (declare floor in `meson.build`), and on master
- [ ] runs with no `xfconfd` (defaults) and under X11 and a Wayland session
- [ ] desktop file validated; `StartupNotify=true`; rDNS icon in hicolor 16-128
- [ ] metainfo validated (`appstreamcli validate`); not run in this repo
- [ ] `po/POTFILES.in` complete; strings pass `skills/i18n/SKILL.md`
- [ ] accelerators documented in menus; keyboard-only walkthrough done
- [ ] window geometry and bar visibility persisted
- [ ] version bumped from `-dev`; NEWS entry
