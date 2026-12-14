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
Coverage measured 2026-12-14 by file-name match (any size, any context, `-symbolic` counted) against the 288 freedesktop names: elementary-xfce (shimmerproject/elementary-xfce `ce92f51`) lacks 1 (`flag-aa`); Papirus (`e37bfc31`) lacks 5 (`accessories-screenshot-tool`, `emblem-synchronized`, `flag-aa`, `sync-error`, `sync-synchronizing`); the Adwaita copy on the test host (Ubuntu package, version not recorded) lacks 24 (`applications-accessories|development|internet|office|other`, `preferences-desktop` + `-multimedia|-peripherals|-personal|-theme`, `mail-mark-read|unread`, `mail-signed(-verified)`, `emblem-downloads|mail|synchronized`, `sync-error|synchronizing`, `accessories-screenshot-tool`, `system-software-update`, `text-x-generic-template`, `utilities-system-monitor`, `flag-aa`). Of 122 strings extracted from core-app source (`*icon_name*` call sites and glade `icon_name` properties in thunar, terminal, mousepad, ristretto, settings, panel, xfdesktop, appfinder, screenshooter, whiskermenu, libxfce4ui; 6 are not icons: `icon`, `info`, `menu`, `sensitive`, `symbolic`, `thunar-custom-icon-name`), Adwaita lacks the `org.xfce.*` application/panel icons (they come from hicolor installed by each Xfce package), elementary-xfce lacks `org.xfce.panel.systray`, `org.xfce.panel.whiskermenu`, `org.xfce.settings.preferred-applications`, `xfce4-color-settings`, `xfce4-logo`, `xfce4-whiskermenu`, and Papirus only `org.xfce.settings.preferred-applications`. Provide a hicolor fallback for your own app icon and use freedesktop names for everything else. Not checked: pixel rendering, symbolic recolouring.

## Application icon design (wiki `design/start`)

- flat, solid colours from the Xfce palette, no gradients; 1px border at every size except 128 (0)
- grid-aligned at each size (do not just scale)
- content size inside the canvas: 16->16, 24->20, 32->28, 48->40, 64->56, 96->80, 128->104
- corner radius: 16->2, 24->3, 32->3, 48->4, 64->6, 96->8, 128->8

Palette (icons only, never hard-code in widgets; use the GTK theme): Blue 3 `#00aade`,
Blue 4 `#006888`, Green 3 `#6acc0a`, Yellow 3 `#f9da02`, Red-Orange 3 `#e6461d`,
Purple 3 `#9c41bf`, Midnight 3 `#344958`, Grey 2 `#d2d8dc`.
Full table: https://gitlab.xfce.org/artwork/xfce-color-palette
