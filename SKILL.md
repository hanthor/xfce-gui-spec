---
name: xfce-gui
description: Router for building, auditing and improving native Xfce apps (GTK3, libxfce4ui, Xfconf, panel plugins, Thunar extensions). Use when building an Xfce app or panel plugin, adding Xfce-style GUI features, auditing Xfce conventions, or when the user mentions Xfce, libxfce4ui, Xfconf, XfceTitledDialog, thunarx or xfce4-panel.
---

# Xfce GUI router

This file only routes. Each target teaches one thing; read it, not this file.
Xfce has no formal HIG: rules are derived from wiki pages and real apps ([reference/hig-wiki.md](reference/hig-wiki.md)).
Target: GTK 3.24 + libxfce4ui-2, Xfce 4.20 API ([reference/version-status.md](reference/version-status.md)). Never GTK4/libadwaita.

## Pick a task

| I want to... | Go to |
|--------------|-------|
| Start a new app | [skills/quick-start](skills/quick-start/SKILL.md), [skills/language-lanes](skills/language-lanes/SKILL.md) |
| Audit/review an app | [skills/hig-audit](skills/hig-audit/SKILL.md), `scripts/lint-app.sh` |
| Match the core apps' look exactly | [skills/xfce-look-and-feel](skills/xfce-look-and-feel/SKILL.md), [reference/core-app-conventions.md](reference/core-app-conventions.md) |
| Be "native" (the philosophy) | [skills/xfce-native-ness](skills/xfce-native-ness/SKILL.md) |
| Window chrome / menus / toolbar / CSD | [skills/window-chrome](skills/window-chrome/SKILL.md) |
| Shortcuts | [skills/keyboard-accelerators](skills/keyboard-accelerators/SKILL.md) |
| Store settings | [skills/settings-storage](skills/settings-storage/SKILL.md) |
| Build a preferences dialog | [skills/preferences-dialog](skills/preferences-dialog/SKILL.md) |
| Panel plugin | [skills/panel-plugin](skills/panel-plugin/SKILL.md) |
| Thunar context-menu extension | [skills/thunar-extension](skills/thunar-extension/SKILL.md) |
| X11 vs Wayland | [skills/wayland-x11](skills/wayland-x11/SKILL.md) |
| Package / Flatpak / meson | [skills/packaging](skills/packaging/SKILL.md) |
| Translations | [skills/i18n](skills/i18n/SKILL.md) |
| Accessibility | [skills/accessibility](skills/accessibility/SKILL.md) |

## Look things up

- Every file: [INDEX.md](INDEX.md). Intent-to-example table: [reference/intent-map.md](reference/intent-map.md).
- Values (spacing, sizes, icons, Xfconf names, strings): `tokens/`. Widgets and APIs: `components/`. Real-app evidence: `audits/`.
- Anti-patterns and release checklist: [reference/anti-patterns.md](reference/anti-patterns.md).

## Rules for agents

- Do not invent API, widget or icon names. If a name is not in `components/`, a header, or `reference/freedesktop-icon-names.txt`, check the source or write "unverified".
- Run the scripts instead of claiming compliance; counts come from `scripts/counts.sh`.
- Setup for agents: [AGENTS.md](AGENTS.md), [ONBOARD.md](ONBOARD.md).
