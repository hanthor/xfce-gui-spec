# Message and confirm dialogs (libxfce4ui)

`libxfce4ui/libxfce4ui/xfce-dialogs.h`: one-liner helpers; prefer them to
hand-built `GtkMessageDialog`.

| Function | Use |
|----------|-----|
| `xfce_dialog_show_info / _warning (parent, secondary_text, primary_format, ...)`, `xfce_dialog_show_error (parent, const GError *error, primary_format, ...)` | blocking message; error variant shows the `GError` message as secondary text |
| `xfce_dialog_confirm (parent, stock_id, confirm_label, secondary_text, primary_format, ...)` -> `gboolean` | confirm with a custom affirmative button (`stock_id` is an icon name such as `"edit-delete"`) |
| `xfce_dialog_confirm_close_tabs (parent, num_tabs, show_confirm_box, &checked)` | "close N tabs?" (Thunar, Terminal) |
| `xfce_dialog_show_help (parent, component, page, offset)` and `_with_version` | opens docs.xfce.org page for the component (xfce4-settings appearance-settings/main.c:2763) |
| `xfce_message_dialog (parent, title, icon, primary, secondary, first_button_text, ..., NULL)` | full control (varargs: buttons as text/response pairs, NULL-terminated) |

Rules from the HIG wiki: avoid modal windows unless interaction elsewhere is
harmful; always give a way out (Cancel); no system-modal windows.
Short text, passive voice, no exclamation marks (`tokens/strings.md`).
Help buttons: put a `Help` button in the preferences dialog and hand its
response to `xfce_dialog_show_help` (settings desktop entries declare
`X-XfceHelpPage=appearance`, appearance `.desktop.in`).
