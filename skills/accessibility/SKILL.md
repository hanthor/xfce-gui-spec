---
name: accessibility
description: Make an Xfce GTK3 app accessible: keyboard reachability, ATK names and label relations, mnemonics, tooltips on icon buttons, high contrast via themes, and the Xfce accessibility settings. Use when auditing accessibility or adding accessible names to custom widgets.
---

# Skill: Accessibility (GTK3 + ATK/AT-SPI)

Xfce has no a11y policy page; follow GTK3's ATK API and the checks below.
Evidence of practice: Thunar makes ~89 ATK/a11y calls in source (grep
`atk_object_set|a11y_relation|atk_relation` at the verified commit), xfce4-terminal 14, xfce4-settings 15; Mousepad, Ristretto, Parole, screenshooter: 0. Treat those as audit candidates.

Checklist:

- [ ] Every action reachable by keyboard: menus have mnemonics; toolbar buttons also exist as menu items; dialogs have a default response (`xfce_titled_dialog_set_default_response`).
- [ ] Icon-only buttons/tool buttons: tooltip **and** accessible name: `atk_object_set_name (gtk_widget_get_accessible (w), _("Name"))`.
- [ ] Label-for-control relations: `gtk_label_set_mnemonic_widget`, or `xfce_gtk_label_set_a11y_relation (label, widget)` (`xfce-gtk-extensions.h:224`) when the label is not a mnemonic label.
- [ ] Custom drawing widgets (`GtkDrawingArea`, icon bars) expose a role/name via ATK (libxfce4ui's `xfce-icon-view-accessible.c` is a worked example).
- [ ] Focus visible and ordered; no keyboard traps in popups.
- [ ] Colour is not the only carrier of meaning; never hard-code colours; use theme colours so high-contrast themes work.
- [ ] Do not rely on hover only (tooltips repeat info already in labels).
- [ ] Panel/status icons: default action on Space/double-click, menu on Shift+F10 (wiki `dev/hig/general`).
- [ ] Desktop-wide features users enable: Xfce Accessibility settings (sticky/slow/bounce keys, `xfce4-accessibility-settings`; implemented in xfsettingsd `accessibility.c`; on Wayland via the `xfce-accessibility-v1` private protocol, xfce4-settings/protocols/meson.build:6). Do not re-implement those inside an app.
- [ ] Session side: the Accessibility dialog's "Assistive Technologies" toggle writes Xfconf `xfce4-session` `/general/StartAssistiveTechnologies` and warns "No AT-SPI provider was found" when no `autostart/at-spi-*.desktop` exists (xfce4-settings/dialogs/accessibility-settings/main.c:87-91,112); default shortcut `<Alt><Super>s` launches `orca` (libxfce4ui/libxfce4kbd-private/xfce4-keyboard-shortcuts.xml:29). Orca is not an Xfce component; behaviour with it is unverified.
- [ ] Test with Orca on X11 and with `accerciser`/`gtk-inspector` (GTK_DEBUG=interactive): not run in this repo.
