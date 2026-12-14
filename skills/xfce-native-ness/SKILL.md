---
name: xfce-native-ness
description: What makes an app feel native on Xfce versus a GNOME/KDE port, and a checklist to apply to any GTK3 app. Use when building, porting, or reviewing an app that must fit Xfce, when deciding between Xfconf and GSettings, header bar versus menubar, libadwaita or not, or when the user asks "does this feel like Xfce".
---

# Skill: Xfce native-ness

Xfce's identity is: **lightweight, GTK3, traditional, user-configurable,
X11-first**. Apps feel native when they follow the rules below. Each rule
names the evidence so you can verify it (commits in `reference/sources.md`).

| # | Rule | Native Xfce | Foreign (GNOME/KDE port) |
|---|------|-------------|--------------------------|
| 1 | Toolkit | GTK 3.24 + libxfce4ui; no libadwaita, no Qt. Every audited app depends on `gtk+-3.0` (meson.build) | libadwaita/GTK4/Qt pull their own look and a second toolkit into memory |
| 2 | Window chrome | server-side decorations, `GtkMenuBar` (+ optional `GtkToolbar`); CSD only as a user pref default-off (`components/header-bar-csd.md`) | always-on `GtkHeaderBar`, hamburger menu, no menubar |
| 3 | Keyboard | menu mnemonics (`_File`), accelerators visible in menus, rebindable via accel map (`components/action-entry.md`); terminal-like apps use Ctrl+Shift | shortcut-only commands, shortcut overlay, GtkApplication actions without menu entries |
| 4 | Settings storage | **Xfconf** channel, instant-apply, `xfconf_g_property_bind` (`skills/settings-storage/SKILL.md`) | GSettings/dconf schema, KConfig; Apply/OK buttons |
| 5 | Settings UI | `XfceTitledDialog` with subtitle, notebook pages, Close (+Help) buttons only | libadwaita preferences window, sidebar pages |
| 6 | Theme/icon/fonts | read GTK theme, icon theme, fonts from xsettings (xfsettingsd) -- never hard-code colours; app icon `org.xfce.<app>` style rDNS, flat Xfce-palette icon | custom CSS colour overrides, bundled icon theme, `-symbolic` assumptions from Adwaita |
| 7 | Launching | `xfce_spawn`/`xfce_spawn_command_line`; open help with `xfce_dialog_show_help` | `g_app_info_launch_default_for_uri`/portals only |
| 8 | Dependencies | libxfce4util, libxfce4ui, xfconf, (garcon for menus), no GNOME/KDE daemons as hard deps | requires gnome-keyring, dconf, kio, akonadi... |
| 9 | Display server | works on X11, degrades gracefully on Wayland (`skills/wayland-x11/SKILL.md`) | X11 calls without guards |
| 10 | Integration | desktop file `Categories`, `StartupNotify=true`, `OnlyShowIn=XFCE;` for XFCE-only tools; panel plugin / Thunar extension for deep integration | tray icon via legacy `GtkStatusIcon` (deprecated; taskmanager main.c:80 still has it) |
| 11 | Strings | Title Case windows/menus, sentence case controls, colon labels, passive voice (`tokens/strings.md`) | libadwaita sentence-case titles |
| 12 | i18n | gettext domain via `xfce_textdomain`; translations via Transifex (`skills/i18n/SKILL.md`) | - |

## Hard facts to remember

- There is **no official Xfce HIG for apps**. Official sources are three wiki pages: `dev/hig/general` (defers to GNOME HIG 2.0 plus a checklist), `dev/hig/panel-plugins`, `style/strings`, and `design/start` for icons. See `reference/hig-wiki.md`.
- Xfce is GTK3 today and the 4.22 cycle (feature freeze scheduled 2026-12-15) does not plan GTK4. Target GTK3 (`reference/version-status.md`).
- Mousepad shows the exception allowed: GSettings with a **keyfile backend** (mousepad-settings-store.c:210) because it also ships as a Flatpak; a self-contained backend is acceptable, dconf is not an Xfce dependency.

## Next

Build: `QUICKSTART.md`. Audit: `skills/hig-audit/SKILL.md`. Chrome details: `skills/window-chrome/SKILL.md`.
