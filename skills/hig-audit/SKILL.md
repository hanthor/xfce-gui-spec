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
| Dialogs | `XfceTitledDialog`, Help button if docs exist, parent set, not modal without exit. Exempt: a Flatpak built on `org.gnome.Platform` cannot link libxfce4ui (absent from the runtime, see `skills/packaging`); use `Gtk.Dialog` there and say so. | `components/titled-dialog.md`, `components/message-dialogs.md` |
| Destructive actions | action-named button, safe default. Rate against the **one rule** in `reference/core-app-conventions.md` (row 14 note): core apps do not use `destructive-action`; new apps may; never a finding for its absence | `skills/xfce-look-and-feel` |
| Wizard / installer | see the section below | `skills/hig-audit` |
| Naming | no "Xfce"/"GTK" in menu name; unique window titles; `*`/Unsaved conventions | `reference/hig-wiki.md` |
| Strings | whole sentences, sentence case per guide, no negated checkboxes | `tokens/strings.md` |
| Spacing | 6/12/18 scale | `tokens/spacing.md` |
| Icons | freedesktop names, symbolic for toolbars, rDNS app id | `tokens/icons.md` |
| Display server | no unguarded X11 calls; degrade features on Wayland | `skills/wayland-x11` |
| Keyboard/a11y | every action reachable by keyboard; labels for icon-only buttons | `skills/accessibility` |
| Packaging | desktop file, metainfo, i18n wiring | `skills/packaging`, `skills/i18n` |
| Panel plugin / Thunar ext | extra lists | `skills/panel-plugin`, `skills/thunar-extension` |

## Wizards and assistants (installer-style apps)

The "no menubar" lint note is skipped for these: a linear task window with Back/Next replaces the menubar. The Xfce wiki has no wizard rule and the core apps have one (screenshooter's OK/Cancel flow), so everything here is derived from GTK3 behaviour and the generic dialog rules, not an Xfce spec; say so in the report. Check:

- [ ] **Button order and placement.** Back and Next together at the end of the action row (Back left of Next), Cancel on the opposite side or left of both; Finish/Install replaces Next on the last page. Prefer `GtkAssistant`, which lays this out and follows `gtk-alternative-button-order`; a custom wizard must match it. (GtkAssistant's exact layout was not run here, unverified.)
- [ ] **Mnemonics on every button**, unique per page: `_Back`, `_Next`, `_Cancel`, `_Install`; the lint cannot see this, grep the labels. Icon-only buttons get an accessible name.
- [ ] **One default button per page** (`can-default` plus `grab_default`; Enter activates it), the forward action by default, never the destructive one. On a destructive page (erase disk) the default is the safe choice (Back/Cancel), the confirming button is named for the act ("_Erase and Install"), and `destructive-action` is optional.
- [ ] **Back works and loses nothing**; Next is insensitive (with a visible reason) until the page is valid; no auto-advance on a timer.
- [ ] **Cancel during commit**: once irreversible work runs, Cancel is either removed or asks for confirmation and says what state it leaves; the window close button follows the same rule.
- [ ] **Progress/tour pager** (dots, step list, stack switcher): each page has an accessible name ("Step 3 of 7: Partitioning"), the current page is announced, and it is not the only way to move (keyboard Back/Next works).
- [ ] **High-contrast fallback**: state shown by colour or a custom-drawn widget (progress animation, step marker) also has a text or shape cue, and the drawing reads the theme foreground (style-context colour) so HighContrast themes work; test once with `HighContrast` selected.
- [ ] Window title names the task ("Install TunaOS"), not the app; the wizard is not modal over a parent window it does not need.

## Report skeleton

```
App: <name> @ <commit>   Target: GTK3 / Xfce 4.20+   Lint: <n findings, m notes>
| Sev | Where | Problem | Fix | Ref |
```

Calibration: Thunar and Ristretto show that mature apps keep deprecated widgets for years (`audits/thunar.md`, `audits/ristretto.md`); rate deprecated API "should", never "blocker", unless it removes a user-visible feature.
