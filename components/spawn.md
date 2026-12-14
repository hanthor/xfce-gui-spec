# xfce_spawn: launching other programs

`libxfce4ui/libxfce4ui/xfce-spawn.h`. Handles startup notification, the
correct `DISPLAY`/`WAYLAND_DISPLAY`, working directory and optional child watch.

```c
GError *error = NULL;
gchar *argv[] = { "xfce4-terminal", NULL };
if (!xfce_spawn (gtk_widget_get_screen (widget), g_get_home_dir (), argv, NULL,
                 G_SPAWN_SEARCH_PATH, TRUE /* startup_notify */,
                 gtk_get_current_event_time (), NULL /* icon */, TRUE /* child_process */, &error))
  xfce_dialog_show_error (parent, error, _("Failed to launch the program"));
```

Signature as in `xfce-spawn.h:56`: `(GdkScreen*, working_directory, argv, envp, flags, startup_notify, startup_timestamp, startup_icon_name, child_process, GError**)`. In master (4.21.x) libstartup-notification was dropped for `GdkAppLaunchContext` and `WAYLAND_DISPLAY` is propagated (libxfce4ui NEWS 4.21.10); the C signature is unchanged.

- `xfce_spawn_command_line (screen, cmdline, in_terminal, startup_notify, child_process, &error)` parses a shell-ish string; `in_terminal` wraps in the user's preferred terminal.
- `xfce_spawn_on_screen*` variants are deprecated aliases.
- Prefer these over `g_spawn_command_line_async` for anything the user launches (so the panel shows a launch feedback and Wayland gets an activation token).
