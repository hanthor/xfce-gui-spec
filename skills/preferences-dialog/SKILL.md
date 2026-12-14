---
name: preferences-dialog
description: Build an Xfce preferences/settings dialog with XfceTitledDialog, instant-apply Xfconf bindings, notebook pages and Close/Help buttons. Use when adding a Preferences window, settings page, or when auditing one for HIG compliance (Apply/OK buttons, wrong spacing, missing subtitle).
---

# Skill: Preferences dialog

Recipe (matches Thunar thunar-preferences-dialog.c:250-290, xfce4-terminal terminal-preferences-dialog.c:224-262):

1. `XfceTitledDialog` ([component](../../components/titled-dialog.md)); title "App Preferences" (Title Case); subtitle says what the dialog does; window icon set to the app icon; `resizable = FALSE`.
2. Buttons: **Close** (`GTK_RESPONSE_CLOSE`) and optionally **Help** (`GTK_RESPONSE_HELP` -> `xfce_dialog_show_help`). No OK/Cancel/Apply: changes are applied live.
3. Content: `GtkNotebook` (or `XfceNotebook`) with `border_width 6`; one page per topic (General, Appearance, ...). Each page a vertical box with `border_width 12`, `spacing 18` between groups.
4. Group: bold Title Case label, then an indented (`margin_start 12`) `GtkGrid` with `row_spacing 6`, `column_spacing 12`. Labels `Name:` left, controls right; checkboxes alone in column 0 spanning.
5. Bind every control to Xfconf (`skills/settings-storage/SKILL.md`). Use `GtkSwitch` only where on/off is the whole setting (xfce4-settings appearance uses `GtkSwitch` for "Sync themes", appearance-dialog.glade:273); checkboxes elsewhere.
6. Changes that need >1s or must be atomic (e.g. display layout) are the only place an Apply button is allowed (wiki).
7. If the dialog depends on a feature missing on Wayland, hide it rather than leaving it dead (`skills/wayland-x11/SKILL.md`).
8. One instance: present the existing dialog (`gtk_window_present`), do not open a second.

Do not use: `GtkAssistant` for settings, libadwaita `AdwPreferencesWindow`, per-page Apply.
GtkBuilder alternative: `.glade` with `<requires lib="libxfce4ui-2" version="4.13"/>` ([settings-dialog component](../../components/settings-dialog.md)).
