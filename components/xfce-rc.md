# xfce_rc: legacy key-file config (libxfce4util)

`libxfce4util/libxfce4util/xfce-rc.h`. INI-style files under
`$XDG_CONFIG_HOME/xfce4/...`, resolved by `xfce_resource_*`
(`xfce_resource_lookup (XFCE_RESOURCE_CONFIG, "Thunar/thunarrc")`, `xfce_resource_save_location (..., TRUE)`).

```c
gchar *file = xfce_resource_lookup (XFCE_RESOURCE_CONFIG, "myapp/myapprc");
XfceRc *rc = xfce_rc_simple_open (file, TRUE /* readonly */);
if (rc) { gint n = xfce_rc_read_int_entry (rc, "count", 3); xfce_rc_close (rc); }
```

Functions: `xfce_rc_simple_open`, `xfce_rc_config_open (type, resource, readonly)`,
`xfce_rc_set_group`, `xfce_rc_has_group`, `xfce_rc_read_entry/_int_/_bool_entry`,
`xfce_rc_write_entry/_int_/_bool_entry`, `xfce_rc_close`.

When to use: only to read legacy files or when Xfconf is unavailable.
Panel plugin sample still uses it (`xfce4-sample-plugin/panel-plugin/sample.c:65-113`);
Whiskermenu **migrated from rc to Xfconf** and keeps rc as the defaults/legacy
source (`plugin.cpp:68-81`); xfce4-screenshooter reads an rc file for last-used
options (`screenshooter-utils.c:172-194`) and Xfconf for custom actions.
New code: use Xfconf ([xfconf-binding](xfconf-binding.md)).
