# Xfconf naming

Rules (verbatim source: `xfconf/docs/spec/general.txt`):

- Channel and property names use only `A-Z a-z 0-9 - _` (property names may
  also contain `<` `>`). **Case-insensitive.** Properties are `/slash/separated/paths`.
- A channel is the first level (one per app/daemon); everything below is a property.
- Storage (default backend `xfce-perchannel-xml`): `~/.config/xfce4/xfconf/xfce-perchannel-xml/<channel>.xml`
  (`xfconfd/xfconf-backend-perchannel-xml.c:64`, `xfconfd/main.c:56`).
- System defaults go in `$XDG_CONFIG_DIRS/xfce4/xfconf/xfce-perchannel-xml/`.

## Conventions seen in real apps

| Convention | Example | Where |
|------------|---------|-------|
| channel = lowercase app name | `thunar`, `ristretto`, `parole`, `xfce4-terminal`, `xfce4-screenshooter`, `xfce4-taskmanager`, `xfce4-appfinder` | thunar-preferences.c:1693; ristretto settings.c:154; parole-conf.c:959; screenshooter-custom-actions.c:86 |
| property = `/` + GObject property name (kebab-case) | `/misc-use-csd`, `/last-window-width`, `/misc-menubar-default` | thunar-preferences.c:1747 (`g_snprintf "/%s"`), terminal-preferences.c:1364 |
| grouped sub-paths for structured state | `/window/width`, `/window/toolbar/show`, `/file/current-uri` | ristretto settings.c:189-194; taskmanager `/interface/show-legend` |
| X Settings mirror channel `xsettings` uses CamelCase registry names | `/Net/ThemeName`, `/Xft/DPI`, `/Gtk/DialogsUseHeader` | xfsettingsd/xsettings.xml; appearance-settings/main.c:1711 |
| panel plugins share channel `xfce4-panel`, property base `/plugins/plugin-N` | `xfce_panel_plugin_get_property_base()` | libxfce4panel/xfce-panel-plugin.c:1848; pulseaudio-config.c:1051 |
| GSettings bridge | `xfconf` GIO module maps GSettings onto channel `gsettings` | xfconf/gsettings-backend/xfconf-gsettings-backend.c:317, xfconf-giomodule.c:34 |

## Rules for new apps

1. One channel named after the app binary (`my-app`).
2. Kebab-case properties; group by slash only when you have 3+ related keys.
3. Always pass defaults to getters (`xfconf_channel_get_int (ch, "/window/width", 480)`).
4. Bind widgets with `xfconf_g_property_bind` instead of read/apply code (instant-apply is the Xfce norm, see `tokens/strings.md` and `reference/hig-wiki.md`).
5. Never store secrets in Xfconf (plain XML, readable by the user).
