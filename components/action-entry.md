# XfceGtkActionEntry

`libxfce4ui/libxfce4ui/xfce-gtk-extensions.h:70`. Replacement (since 4.16) for
the deprecated `GtkAction`/`GtkActionEntry`/`GtkUIManager` trio. One static
table drives menu items, toolbar buttons, accelerators and tooltips, and the
accelerator is user-rebindable through GTK's accel map.

```c
enum { ACTION_QUIT, /* ... */ };
static XfceGtkActionEntry entries[] = {
  { ACTION_QUIT, "<Actions>/MyApp/quit", "<Primary>q", XFCE_GTK_IMAGE_MENU_ITEM,
    N_ ("_Quit"), N_ ("Close the application"), "application-exit", G_CALLBACK (action_quit) },
};
/* once: */
xfce_gtk_translate_action_entries (entries, G_N_ELEMENTS (entries));   /* N_() -> translated */
xfce_gtk_accel_map_add_entries (entries, G_N_ELEMENTS (entries));      /* register defaults */
/* per window: */
xfce_gtk_accel_group_connect_action_entries (accel_group, entries, G_N_ELEMENTS (entries), window);
gtk_window_add_accel_group (GTK_WINDOW (window), accel_group);
GtkWidget *item = xfce_gtk_menu_item_new_from_action_entry (
    xfce_gtk_get_action_entry_by_id (entries, G_N_ELEMENTS (entries), ACTION_QUIT), G_OBJECT (window), GTK_MENU_SHELL (menu));
xfce_gtk_tool_button_new_from_action_entry (entry, G_OBJECT (window), GTK_TOOLBAR (toolbar));
```

Field order (struct at `.h:70`): `id, accel_path, default_accelerator,
menu_item_type, menu_item_label_text, menu_item_tooltip_text,
menu_item_icon_name, callback`. Item types: `XFCE_GTK_MENU_ITEM`,
`_IMAGE_MENU_ITEM`, `_CHECK_MENU_ITEM`, `_RADIO_MENU_ITEM`.

- Callbacks are connected **swapped**: the callback receives the
  `callback_param`/`callback_data` object as its first argument
  (`xfce-gtk-extensions.c:533`, `g_cclosure_new_swap`).
- Accelerator paths use the form `<Actions>/<AppName>/<action>`; persist the
  user's rebinds with `gtk_accel_map_save` (Thunar: `Thunar/accels.scm`,
  thunar-application.c:78,850).
- Entries with `accel_path == ""` are skipped (menu titles such as `_File`).
- Real tables: thunar-window.c:669, terminal-window.c:395.
- Ristretto still uses deprecated `GtkActionEntry` (main_window.c:343): both
  generations exist in the wild; write new code with XfceGtkActionEntry.
