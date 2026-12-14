# Header bars and CSD: the actual Xfce convention

Server-side decorations are the default. Client-side decorations exist only as
**user opt-in**, via two switches, both default **off**:

| Switch | Default | Scope | Evidence |
|--------|---------|-------|----------|
| xsettings `/Gtk/DialogsUseHeader` (GTK `gtk-dialogs-use-header`) | `false` | every GtkDialog; XfceTitledDialog reads it | `xfce4-settings/xfsettingsd/xsettings.xml:41`; `libxfce4ui/xfce-titled-dialog.c:176-202`; appearance-settings/main.c:1711 (checkbox) |
| Thunar `misc-use-csd` | `FALSE` | Thunar's main window: menubar+toolbar move into a `GtkHeaderBar` | `thunar-preferences.c:1510-1519`; `thunar-window.c:1015, 1231, 2079` |

Consequences for a new app:

1. Ship menubar+toolbar by default. Offer a header bar only behind a pref.
2. For dialogs, read the setting rather than hard-coding:
   ```c
   gboolean use_header = FALSE;
   g_object_get (gtk_settings_get_default (), "gtk-dialogs-use-header", &use_header, NULL);
   ```
   (Parole: parole-mediachooser.c:259, parole-open-location.c:190; Thunar UCA editor: thunar-uca-editor.c:767). Or use `XfceTitledDialog`, which does it for you.
3. When using a header bar, do not draw your own window borders (wiki: "Do not
   draw your own window borders, instead provide hints ... to the window manager").
4. Parole leaves an empty titlebar slot in its GtkBuilder file
   (`parole.ui:47`, `<child type="titlebar"><placeholder/>`): a hook, not a header bar.
5. Terminal and Appfinder expose "hide window decorations" toggles instead
   (terminal-window.c:883, appfinder-window.c:2000): that is the WM-border
   switch, unrelated to CSD.
