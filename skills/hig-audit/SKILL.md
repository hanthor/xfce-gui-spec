---
name: hig-audit
description: Audit an existing Xfce/GTK3 app, panel plugin or Thunar extension against Xfce conventions and produce a prioritised fix list. Use when asked to review, audit, lint or "make this feel native on Xfce".
---

# Skill: Audit against Xfce conventions

Xfce has no formal HIG ([reference/hig-wiki.md](../../reference/hig-wiki.md)); this audit applies the wiki checklist plus conventions derived from real apps (`audits/`). Say so in the report.

## Loop

1. Run the automated pass: `scripts/lint-app.sh <app-src>`. Findings (x) must be fixed or justified; notes (.) are advisory. Icon names: `scripts/check-icons.sh <app-src>`.
2. Do the manual pass below (the lint cannot judge these).
3. Report as a table: severity (blocker / should / nice), file:line, rule, fix, reference file.
4. Fix blockers, re-run the lint, repeat until clean. Do not claim a pass for anything you did not run.

## Manual checklist (maps to lint sections)

| Area | Check | Rule lives in |
|------|-------|---------------|
| Toolkit | GTK3 + libxfce4ui; no libadwaita/GTK4; no hard GNOME/KDE deps | `skills/xfce-native-ness` |
| Chrome | menubar + toolbar default; header bar only behind a default-off pref or `gtk-dialogs-use-header` | `skills/window-chrome` |
| Menus | mnemonics, accelerators shown, `...` for dialogs, Quit `Ctrl+Q` | `skills/keyboard-accelerators` |
| Settings | Xfconf (or documented exception), instant apply, Close not OK/Cancel | `skills/settings-storage`, `skills/preferences-dialog` |
| Dialogs | `XfceTitledDialog`, Help button if docs exist, parent set, not modal without exit | `components/titled-dialog.md`, `components/message-dialogs.md` |
| Naming | no "Xfce"/"GTK" in menu name; unique window titles; `*`/Unsaved conventions | `reference/hig-wiki.md` |
| Strings | whole sentences, sentence case per guide, no negated checkboxes | `tokens/strings.md` |
| Spacing | 6/12/18 scale | `tokens/spacing.md` |
| Icons | freedesktop names, symbolic for toolbars, rDNS app id | `tokens/icons.md` |
| Display server | no unguarded X11 calls; degrade features on Wayland | `skills/wayland-x11` |
| Keyboard/a11y | every action reachable by keyboard; labels for icon-only buttons | `skills/accessibility` |
| Packaging | desktop file, metainfo, i18n wiring | `skills/packaging`, `skills/i18n` |
| Panel plugin / Thunar ext | extra lists | `skills/panel-plugin`, `skills/thunar-extension` |

## Report skeleton

```
App: <name> @ <commit>   Target: GTK3 / Xfce 4.20+   Lint: <n findings, m notes>
| Sev | Where | Problem | Fix | Ref |
```

Calibration: Thunar and Ristretto show that mature apps keep deprecated widgets for years (`audits/thunar.md`, `audits/ristretto.md`); rate deprecated API "should", never "blocker", unless it removes a user-visible feature.
