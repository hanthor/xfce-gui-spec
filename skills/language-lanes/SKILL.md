---
name: language-lanes
description: Choose and set up the C, Python (PyGObject) or Vala lane for an Xfce app and avoid each lane's binding gotchas. Use when the user wants to write an Xfce app or plugin in Python or Vala, or asks which language to use.
---

# Skill: Language lanes

| Lane | Template | GIR / vapi | Verified (Fedora 45, Xfce 4.20.x) |
|------|----------|-----------|----------------------------------|
| C + meson (primary) | `templates/c-app`, `panel-plugin`, `thunarx-extension` | n/a | built; c-app run under Xvfb+dbus; plugin/extension: compile + exported symbols only |
| Python | `templates/python/hello_demo.py` | `Xfconf-0`, `Libxfce4ui-2.0`, `Libxfce4util-1.0` | ran under Xvfb+dbus |
| Vala | `templates/vala` | `libxfce4ui-2`, `libxfconf-0` (namespace `Xfce` for libxfce4ui) | built and ran under Xvfb |

Rule of thumb: apps may use any lane; **panel plugins and Thunar extensions must be C (or C++)**. Python panel plugin loading and Python thunarx bindings were not verified.

## Python gotchas (hit while verifying)

- `gi.require_version` for `Gtk`, **`Gdk`** ("3.0", else GDK 4 autoloads and errors), `Xfconf` ("0"), `Libxfce4ui` ("2.0").
- `Xfconf.init()` first. `Xfconf.property_bind` is unusable from Python (gpointer argument): connect `property-changed::/key` and `notify::` by hand.
- `Libxfce4ui.TitledDialog` varargs constructor is not introspectable: construct with `Libxfce4ui.TitledDialog()`, then `add_button` / `set_subtitle`.
- Accelerators: `Gdk.KEY_q` with `Gdk.ModifierType.CONTROL_MASK`.

## Vala gotchas

- `new Xfconf.Channel.get ("name")`, call `Xfconf.init ()` first.
- `_()` needs `-DGETTEXT_PACKAGE=...` via `add_project_arguments`.
- libxfce4ui types live in namespace `Xfce`.

## C gotchas

- Use `glib/gi18n-lib.h` (plain `gi18n.h` redefines `C_`); name macros `<APP>_CHANNEL_NAME` (avoid `XFCONF_CHANNEL`).
- Persist size in `delete-event`; `gtk_window_get_size` after the main loop is invalid.
- Toolbar visibility vs `gtk_widget_show_all`: `gtk_widget_set_no_show_all`.
