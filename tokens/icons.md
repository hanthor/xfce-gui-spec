# Icon tokens

## Naming

| Kind | Rule | Evidence |
|------|------|----------|
| Application icon | reverse-DNS: `org.xfce.thunar`, `org.xfce.terminal`, `org.xfce.mousepad`, `org.xfce.screenshooter`, `org.xfce.taskmanager`, `org.xfce.settings.appearance`, `org.xfce.panel.whiskermenu` | wiki `design/start` ("Icon Naming"); thunar-preferences-dialog.c:266, terminal main.c:347, taskmanager main.c:70, appearance `.desktop.in` |
| Action / status / device icons in code | freedesktop Icon Naming Spec names (`document-open`, `edit-undo`, `view-refresh`, `application-exit`, `window-close`) | same wiki page; thunar-window.c:670+ action table |
| Symbolic | append `-symbolic` only for names the theme ships; Thunar offers a toolbar toggle `misc-symbolic-icons-in-toolbar` | thunar-window.c:1246 |
| Non-spec names Xfce apps use | `tab-new`, `view-dual`, `open-menu` are **not** in the freedesktop list (Thunar uses them, thunar-window.c:670-720); `window-new`, `preferences-system`, `help-browser` are. `scripts/check-icons.sh` reports non-spec names as notes: verify them in your theme and give a fallback |

The freedesktop-name allow list shipped here is `reference/freedesktop-icon-names.txt`
(288 names, extracted from specifications.freedesktop.org/icon-naming-spec on 2026-12-14).
Default xsettings icon theme is `Adwaita` (`xfce4-settings/xfsettingsd/xsettings.xml:11`).
Elementary-xfce / Papirus: both are freedesktop-compliant themes users install;
their exact coverage was not verified here, so never rely on a name that is
only in one of them.

## Application icon design (wiki `design/start`)

- flat, solid colours from the Xfce palette, no gradients; 1px border at every size except 128 (0)
- grid-aligned at each size (do not just scale)
- content size inside the canvas: 16->16, 24->20, 32->28, 48->40, 64->56, 96->80, 128->104
- corner radius: 16->2, 24->3, 32->3, 48->4, 64->6, 96->8, 128->8

Palette (icons only, never hard-code in widgets; use the GTK theme): Blue 3 `#00aade`,
Blue 4 `#006888`, Green 3 `#6acc0a`, Yellow 3 `#f9da02`, Red-Orange 3 `#e6461d`,
Purple 3 `#9c41bf`, Midnight 3 `#344958`, Grey 2 `#d2d8dc`.
Full table: https://gitlab.xfce.org/artwork/xfce-color-palette
