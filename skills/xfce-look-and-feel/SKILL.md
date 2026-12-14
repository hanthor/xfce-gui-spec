---
name: xfce-look-and-feel
description: Make a new GTK3 app indistinguishable in style from Xfce's own core apps (Thunar, Terminal, Mousepad, Ristretto, Settings, Panel, Whisker, appfinder, xfdesktop): spacing, dialog layout, chrome defaults, icons, shortcuts. Use when a new Xfce app, preferences dialog or panel plugin must look and behave like the core apps, or when reviewing style fidelity.
---

# Skill: Xfce look and feel

Numbers and evidence: [core-app-conventions](../../reference/core-app-conventions.md) (house style table, HIG-vs-practice) and one file per app in [reference/core-apps/](../../reference/core-apps/). Spacing tokens: [tokens/spacing.md](../../tokens/spacing.md). This skill only says how to apply them.

## Recipe

1. Window: plain `GtkWindow`, server-side decorations, menubar visible, toolbar optional (core apps split 2/2), statusbar only if the app has status. Remember size in Xfconf; default about 640x480. Header bar only behind a default-off preference ([window-chrome](../window-chrome/SKILL.md)).
2. Commands: one `XfceGtkActionEntry` table feeding menubar, toolbar and accelerators ([action-entry](../../components/action-entry.md)); accel map persisted per app.
3. Preferences: `XfceTitledDialog`, instant apply, buttons Help (optional) + Close, no subtitle, `GtkNotebook` pages ([preferences-dialog](../preferences-dialog/SKILL.md)).
   - notebook border 6; each page box `border-width 12`, `spacing 18` between groups;
   - each group = `GtkFrame` (shadow none, border 0) with a bold label; body `GtkGrid` column spacing 12, row spacing 6, margin-start 12, margin-top 6.
4. Icons: freedesktop names, non-symbolic in menus and toolbars, `-symbolic` only for tiny chrome (tab close); app icon reverse-DNS `org.xfce.*`-style with hicolor fallback ([tokens/icons.md](../../tokens/icons.md)).
5. Colour and type: no hard-coded colours, no `GtkHeaderBar`, no libadwaita style classes; emphasis through bold Pango markup; secondary text via `alpha` span or theme.
6. Shortcuts: plain Ctrl+letter for document apps, Ctrl+Shift for terminal-like apps; avoid keys the desktop grabs ([tokens/shortcuts.md](../../tokens/shortcuts.md)).
7. Storage: Xfconf channel named like the app ([settings-storage](../settings-storage/SKILL.md)).
8. Panel plugin / Whisker-style popups: 6 px inside popups; derive icon size from the panel via `xfce_panel_plugin_get_icon_size`, do not compute.

## Checklist

- [ ] 12/6 grid and 6/12/18 spacing only (3 is tolerated); `scripts/lint-app.sh` clean
- [ ] Group headings are bold frame labels, not custom widgets
- [ ] Preferences apply instantly; Close, never OK/Apply (Apply only for slow/simultaneous changes such as display)
- [ ] Destructive confirmations: action-named button and the safe choice as default (the core apps are inconsistent here; do better). Core apps do not use the `destructive-action` class; a new app MAY add it to the confirming button (Greybird defines it) but never instead of the action name or the safe default ([rule](../../reference/core-app-conventions.md))
- [ ] Menus: Title Case with mnemonics, ASCII `...` for dialogs as the core apps do ([tokens/strings.md](../../tokens/strings.md))
- [ ] Compare against the nearest core app file before inventing a value
