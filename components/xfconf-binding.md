# Xfconf channel + property binding

```c
#include <xfconf/xfconf.h>
GError *error = NULL;
if (!xfconf_init (&error)) { g_warning ("%s", error->message); g_clear_error (&error); }
XfconfChannel *ch = xfconf_channel_get ("my-app");        /* shared, not owned */
gint w = xfconf_channel_get_int (ch, "/window/width", 480);
xfconf_channel_set_bool (ch, "/show-toolbar", TRUE);
xfconf_g_property_bind (ch, "/show-toolbar", G_TYPE_BOOLEAN, toolbar, "visible");  /* two-way */
/* at exit */ xfconf_shutdown ();
```

Functions verified in `xfconf/xfconf/*.h`: `xfconf_init`, `xfconf_shutdown`,
`xfconf_channel_get`, `xfconf_channel_new`, `xfconf_channel_new_with_property_base`,
`xfconf_channel_{get,set}_{string,bool,int,...}`, `xfconf_g_property_bind`
(`xfconf-binding.h:33`; the `_gdkcolor` / `_gdkrgba` variants are deprecated in
favour of it).

- Bound widgets give instant-apply preferences with zero glue code (xfce4-settings: 43 binds; ristretto settings.c:189-203; taskmanager settings.c:168-181).
- Listen with `g_signal_connect (ch, "property-changed", ...)`; pass `property == NULL` handling for reset-all.
- Without a running `xfconfd` (no D-Bus session) `xfconf_init` fails or writes go nowhere: always keep defaults in getters.
- **Python**: `gi.require_version ("Xfconf", "0")`. `Xfconf.property_bind` cannot be called (gpointer arg); sync by hand with `property-changed::/key` + `notify::prop` (templates/python/xfce_hello.py `bind_bool`). Verified on Xfce 4.20.
- **Vala**: `Xfconf.property_bind (ch, "/k", typeof (bool), (void*) widget, "active")` works; get the channel with `new Xfconf.Channel.get ("name")`.
- Per-plugin panel settings: `xfce_panel_plugin_xfconf_channel_new (plugin)` -> channel `xfce4-panel`, base `/plugins/plugin-N`.
- GSettings apps can be redirected to Xfconf: xfconf ships a GIO module registered as the `xfconf` GSettings backend (channel `gsettings`; xfconf/gsettings-backend/xfconf-giomodule.c:34, xfconf-gsettings-backend.c:317). End-to-end activation (env var / module path) was not tested here. Mousepad instead ships its own keyfile GSettings backend (`mousepad-settings-store.c:210`).
