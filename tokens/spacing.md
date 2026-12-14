# Spacing tokens (GTK3, Xfce)

Xfce has **no spacing spec**. The numbers below are measured from the audited
apps (see `reference/sources.md` for commits) and from the two official wiki
pages. Rule: use the 6/12 pair everywhere, 18 between groups, panel plugins
are the exception.

| Token | px | Use | Evidence (count in audited source) |
|-------|----|-----|------------------------------------|
| `tight` | 2 | panel-plugin label padding, children spacing in a plugin box | wiki `dev/hig/panel-plugins` ("Labels ... 2px padding"); Mousepad `<property name="spacing">2` x7 |
| `row` | 6 | grid row spacing, box spacing between related controls, notebook border | Thunar `gtk_grid_set_row_spacing (_, 6)` x30, `gtk_box_new (_, 6)` x24; xfce4-settings glade `spacing 6` x33 |
| `column` | 12 | grid column spacing (label to control), dialog `border_width`, indent of a sub-option (`margin_start`) | Thunar `gtk_grid_set_column_spacing (_, 12)` x27, `gtk_widget_set_margin_start (_, 12)` x18, `gtk_container_set_border_width (_, 12)` x11 |
| `group` | 18 | vertical spacing between settings groups in a page | xfce4-settings glade `spacing 18` x11; xfce4-terminal prefs page `"border-width", 12, "spacing", 18` (terminal-preferences-dialog.c:259) |

## Panel plugins (different rules)

From `wiki.xfce.org/dev/hig/panel-plugins` ("Widgets padding/size"):

- plugin container border: **1px** when panel size < 26, **2px** otherwise
  (`gtk_container_set_border_width`, adjust in the `size-changed` handler)
- frame around the plugin: border 0 below 26, 1 otherwise
- labels packed with 2px padding; progress bars, images, buttons with 0
- progress bar: 8px thick, `-1` for the other axis
- monitor plugins: box border 0, child spacing 2
- libxfce4panel exports `XFCE_PANEL_PLUGIN_ICON_PADDING` = 4 (button minus icon)
  since 4.19.6 (`libxfce4panel/xfce-panel-plugin.h:92`)

## Not a token

`XFCE_GTK_PADDING` does not exist in libxfce4ui/libxfce4util/xfce4-panel
(grepped all three at the commits in `reference/sources.md`). Do not use it.

## Deprecation note

All measured values are GTK3 container APIs (`gtk_container_set_border_width`,
`gtk_box_pack_start` with padding). They are correct for GTK3; there is no
GTK4 equivalent in Xfce code today (see `reference/version-status.md`).
