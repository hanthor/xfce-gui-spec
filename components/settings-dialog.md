# Settings dialog for xfce4-settings (Settings Manager plug)

Pattern used by every dialog in `xfce4-settings/dialogs/*`:

1. UI in a **Glade/GtkBuilder `.glade` file** compiled into a GResource
   (`xfce4-settings/common/resources/appearance-dialog.glade`, 10 such files).
   Root object is an `XfceTitledDialog` (`appearance-dialog.glade:110`) with
   a `GtkNotebook` child named `plug-child` (`:169`); header declares
   `<requires lib="libxfce4ui-2" version="4.13"/>` (`:5`).
2. `main.c` loads it, binds widgets to Xfconf with `xfconf_g_property_bind`
   (appearance `main.c:1696` `/Xfce/SyncThemes` -> `GtkSwitch`), and reacts
   to external changes through the channel's `property-changed` signal (appearance `main.c:2856`).
3. Embeddable: the same `main.c` takes `--socket-id` and, on X11, reparents
   `plug-child` into a `GtkPlug` so the Settings Manager can show it inline
   (`main.c:92-95, 2863-2870`); otherwise it shows the stand-alone dialog.
   **X11-only** (`GDK_IS_X11_DISPLAY` guard). On Wayland dialogs run stand-alone.
4. `.desktop` entry: `Categories=XFCE;GTK;Settings;DesktopSettings;X-XFCE-SettingsDialog;X-XFCE-PersonalSettings;`,
   `OnlyShowIn=XFCE;`, `X-XfcePluggable=true`, `X-XfceHelpPage=appearance`, `Icon=org.xfce.settings.appearance`
   (`dialogs/appearance-settings/xfce4-appearance-settings.desktop.in`).
5. Help button -> `xfce_dialog_show_help_with_version (parent, "xfce4-settings", "appearance", NULL, ...)` (`main.c:2763`).

Third-party apps should not try to join the Settings Manager. Ship your own
`XfceTitledDialog` preferences (see `skills/preferences-dialog/SKILL.md`) and
a `.desktop` file in `Categories=Settings;` if it is a pure settings tool.

Layout inside a page: group header (bold, Title Case) -> indented (12px) rows
of `label: control`, 6px row spacing, 18px between groups (`tokens/spacing.md`).
