# XfceTitledDialog

`libxfce4ui/libxfce4ui/xfce-titled-dialog.h`. A `GtkDialog` with a title plus
a **subtitle** line and an icon, used for every Xfce settings dialog (wiki
`style/strings`: "Unless there's a good reason not to, XfceTitledDialog should
be used for settings dialogs"). Not for transient question dialogs.

```c
GtkWidget *dialog = xfce_titled_dialog_new_with_mixed_buttons (
    _("Preferences"), parent, GTK_DIALOG_DESTROY_WITH_PARENT,
    "window-close-symbolic", _("_Close"), GTK_RESPONSE_CLOSE, NULL);
xfce_titled_dialog_set_subtitle (XFCE_TITLED_DIALOG (dialog), _("Configure the application"));
gtk_window_set_icon_name (GTK_WINDOW (dialog), "preferences-system");
gtk_window_set_resizable (GTK_WINDOW (dialog), FALSE);
```

- `xfce_titled_dialog_new_with_buttons()` is deprecated since 4.16; use
  `..._with_mixed_buttons (title, parent, flags, icon_name, text, response, ..., NULL)`
  (icon name `""` = no icon). Both are varargs: **not available from
  Python/Vala**; construct with properties and `xfce_titled_dialog_add_button()`.
- Extra buttons: `xfce_titled_dialog_add_button` / `_add_action_widget`
  (Thunar Close+Help: thunar-preferences-dialog.c:274-282). `xfce_titled_dialog_create_action_area` is deprecated; guard with `LIBXFCE4UI_CHECK_VERSION (4, 19, 3)` if you must support older (xfce4-terminal does: terminal-preferences-dialog.c:228).
- It honours the user's "dialogs use header bar" setting (see
  [header-bar-csd](header-bar-csd.md)): `xfce-titled-dialog.c:176-202`. Do not
  pack widgets assuming a classic action area when `use-header-bar` may be on;
  use the `add_*` helpers above.
- Subtitle describes the dialog; never an instruction (`tokens/strings.md`).
- Glade/GtkBuilder: `<requires lib="libxfce4ui-2" version="4.13"/>` then
  `<object class="XfceTitledDialog" id="dialog">` (xfce4-settings appearance-dialog.glade:5,110).
  Call `xfce_titled_dialog_get_type ()` before `gtk_builder_add_from_*` so the type is registered (appearance-settings/main.c:2830).
- Whiskermenu (C++) uses it too: settings-dialog.cpp:84.
