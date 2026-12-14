# Core app: Application Finder
> **Repo**: gitlab.xfce.org/xfce/xfce4-appfinder · **Commit**: `17a49c1` · **Version at commit**: 4.21.2-dev (meson.build:4) · App id / icon: `Icon=org.xfce.appfinder` (data/xfce4-appfinder.desktop.in:4), appdata `org.xfce.xfce4-appfinder` (data/org.xfce.xfce4-appfinder.appdata.xml.in:5); second entry "Run Program..." runs `xfce4-appfinder --collapsed` (data/xfce4-run.desktop.in:4)
Paths relative to the clone root; `src/` files abbreviated by basename. No prior audit existed for this app.

## Window
- Plain `GtkWindow` subclass (not a dialog, no XfceTitledDialog, no subtitle) (appfinder-window.c:189, appfinder-window.c:136); decorated by default, `/hide-window-decorations` FALSE (appfinder-window.c:255-256).
- Title "Application Finder", icon `org.xfce.appfinder` (appfinder-window.c:247, appfinder-window.c:250). Centered unless `/always-center` = FALSE (default TRUE) (appfinder-window.c:252-253).
- Default size: width 580 / height 422 (appfinder-window.c:48-49), width restored from `/last/window-width` (appfinder-window.c:248-249); `default_size (w, -1)` so height comes from content; height remembered separately in `last_window_height` (appfinder-window.c:236). All three saved on unmap: width, height, pane position (appfinder-window.c:505-507).
- Two modes via `set_expanded`: collapsed (Run-dialog style: entry only, window resized to width x 80 "corrected by wm", vertical resize prevented via `max_height = -1`) and expanded (restores `last_window_height`) (appfinder-window.c:2327-2347). Maximize/fullscreen are undone in collapsed mode (appfinder-window.c:645-655). `xfrun4` argv[0] forces collapsed (main.c:269-270).
- Toggle: secondary entry icon `go-down-symbolic` (collapsed) / `go-up-symbolic` (expanded), tooltip "Toggle view mode" (appfinder-window.c:295-300, appfinder-window.c:2350-2351); click handled at appfinder-window.c:1857. Pressing Down in collapsed entry also expands (appfinder-window.c:1659-1662).
- Expanded body: `GtkPaned` horizontal at `/last/pane-position` default 180 (DEFAULT_PANED_POSITION, appfinder-window.c:50, appfinder-window.c:323-325). Left = category tree (no headers, appfinder-window.c:337), shown only if `/hide-category-pane` FALSE; default is hidden (TRUE, appfinder-window.c:333-334). Right = items view. Both scrolled windows: shadow etched-in, policy NEVER/AUTOMATIC (appfinder-window.c:329-330, appfinder-window.c:370-371).
- Bottom bar: "_Preferences" button left (icon `preferences-system-symbolic`), "La_unch" right (`system-run-symbolic`, insensitive until text/selection), both `always_show_image` (appfinder-window.c:381-402). No Close button; closes with Esc, launch, or focus loss if `/close-on-focus-lost` (default FALSE) (appfinder-window.c:481-486).
- Header row: 48x48 icon (current item icon, CSS class `application-icon`) + expanding entry, hbox spacing 6 (appfinder-window.c:266-278). Entry top-pad aligned so the entry centres on the 48 px icon: `(48 - entry_height)/2` as margin-top (appfinder-window.c:1438-1442).
- Items view: tree view (default) or `GtkIconView` per `/icon-view` (default FALSE) (appfinder-window.c:862). Tree: one column, icon + ellipsized markup text, column spacing 2, headers hidden (appfinder-window.c:906-943). Icon view: item orientation vertical, or horizontal with `/text-beside-icons`; row spacing 0 (appfinder-window.c:719-725, appfinder-window.c:895).

## Layout metrics
| Where | Value | Cite |
|---|---|---|
| main vbox | spacing 6, border 6 | appfinder-window.c:261-263 |
| header hbox | spacing 6 | appfinder-window.c:266 |
| header icon | size_request 48x48 | appfinder-window.c:275 |
| bottom hbox | spacing 0 | appfinder-window.c:377 |
| popup menu item boxes | hbox spacing 6, icon `GTK_ICON_SIZE_MENU` (x7 uses) | appfinder-window.c:1273, appfinder-window.c:1296, appfinder-window.c:1326, appfinder-window.c:1344, appfinder-window.c:1358, appfinder-window.c:1375, appfinder-window.c:1390 (counted with `grep -n 'gtk_box_new (GTK_ORIENTATION_HORIZONTAL, 6)'` in the menu function) |
| item icon sizes | enum 16/24/32/48/64/96/128; default item = SMALL (32), default category = SMALLER (24) | appfinder-model.h:54-67 |
| icon-view cell width per size | 16:`16*3.75`, 24:`24*3`, 32:`32*2.5`, 48:`48*2`, 64:`64*1.5`, 96:`96*1.75`, 128:`128*1.25`; x2 when text beside icons | appfinder-window.c:681-721 |
| icon-view item padding | 2 (16,24) / 4 (32,48) / 6 (64,96,128) | appfinder-window.c:683-715 |
- Preferences dialog (glade, `XfceTitledDialog` "Application Finder", default 385x425, icon `gtk-preferences`): appfinder-preferences.glade:81-84. Counts (`grep -ho` of the property, hyphen/underscore merged): `spacing 6` x5, `spacing 18` x1 (appfinder-preferences.glade:147), `spacing 2` x1 (appfinder-preferences.glade:90), `border_width 12` x2 (appfinder-preferences.glade:146,appfinder-preferences.glade:585), `border_width 6` x1 notebook (appfinder-preferences.glade:141), `left_padding 12` x2 + `top_padding 6` x2 (appfinder-preferences.glade:158-159,appfinder-preferences.glade:318-319), `margin-top 6`+`margin-left 12` (appfinder-preferences.glade:522-523), grid `column_spacing 12` x2 / `row_spacing 6` x2 (appfinder-preferences.glade:326-327,appfinder-preferences.glade:753-754).

## Typography & colour
- Item text is Pango markup built in the model: `<b>Name</b>` + `<span alpha="70%">Comment</span>`; on one line separated by an em dash (`&#8212;`) when icon size < SMALL (32), otherwise two lines (appfinder-model.c:604-610). Commands without a desktop item: plain escaped command (appfinder-model.c:614). Alpha 70% is the only "dim" mechanism; no `dim-label` class.
- Tooltip: five `<b>Label:</b> value` lines for Name/Comment/Command/Categories/Filename (appfinder-model.c:699-708).
- Preferences group headings: glade bold weight attributes x3 on frame labels Behaviour/Appearance/History (appfinder-preferences.glade:297, appfinder-preferences.glade:500, appfinder-preferences.glade:557).
- Only CSS: class `application-icon` on header image (appfinder-window.c:274); no shipped stylesheet (no `.css` file under src/ or data/).

## Icons
- All UI icon names are symbolic and centralized: `bookmark-new-symbolic`, `edit-clear-symbolic`, `edit-delete-symbolic`, `dialog-error-symbolic`, `document-properties-symbolic`, `system-run-symbolic`, `edit-find-symbolic`, `go-down/up-symbolic`, `preferences-system-symbolic`, `document-revert-symbolic`, `list-remove-symbolic` (appfinder-private.h:55-66). Idle header icon = `edit-find-symbolic` at 32 px (appfinder-window.c:270-273).
- Category icons: "All Applications" = `applications-other` (appfinder-category-model.c:152-153), "Commands History" = `system-run-symbolic` (appfinder-model.c:3186-3187), "Favorites" = `user-bookmarks` (non-symbolic) (appfinder-model.c:3210-3211).
- Preferences dialog button icons `window-close-symbolic`, `help-browser-symbolic` (appfinder-preferences.glade:67, appfinder-preferences.glade:72); add/remove `list-add-symbolic`, `edit-delete-symbolic` (appfinder-preferences.glade:700, appfinder-preferences.glade:721).
- Item icons rendered as cairo surfaces/pixbufs at model icon size; menu icons set to `""` then filled per action (appfinder-window.c:1275, appfinder-window.c:1298, appfinder-window.c:1392).

## Dialogs
- Preferences: `XfceTitledDialog`, notebook (border 6) with two tabs "_General" and "Custom _Actions" (appfinder-preferences.glade:138, appfinder-preferences.glade:574, appfinder-preferences.glade:914). General tab: border 12, spacing 18, three `GtkFrame` (shadow none) headed Behaviour / Appearance / History (appfinder-preferences.glade:149-153,appfinder-preferences.glade:309-313,appfinder-preferences.glade:512-516), body indent top 6 / left 12 (alignment or margin), sub-spacing 6. History frame uses `margin-top 6, margin-left 12, spacing 6` on a box (appfinder-preferences.glade:521-523) - the same idiom as xfce4-settings mime window.
- Actions tab: `GtkInfoBar` "Custom actions are only available in collapsed mode." (appfinder-preferences.glade:588, appfinder-preferences.glade:598), tree with Name/Pattern columns (appfinder-preferences.glade:647, appfinder-preferences.glade:659), add/remove icon buttons (appfinder-preferences.glade:700, appfinder-preferences.glade:721), detail grid col 12 / row 6 with "_Name:", "Co_mmand:", "Patte_rn:", "_Type:" and a "_Save match in command history" check (appfinder-preferences.glade:753-754, appfinder-preferences.glade:805-860).
- Buttons: Close (response 0) and Help (-11), Help secondary side (appfinder-preferences.glade:931-934); no OK/Cancel/Apply: all options instant-apply with `xfconf_g_property_bind` (appfinder-preferences.c:123-189). Close/other responses refocus the main window (appfinder-preferences.c:249-263). No `set_default_response` anywhere (`grep set_default_response src/` returned nothing).
- Confirmations use `xfce_dialog_confirm`: revert = "Confirm" with `document-revert-symbolic`, secondary "This will permanently remove the custom desktop file from your home directory." (appfinder-window.c:1109-1111); hide = "_Hide" button, text explains how to unhide manually (appfinder-window.c:1154-1160).
- Context menu on an item: Add to / Remove From Favorites, La_unch, _Edit, _Revert, _Hide (appfinder-window.c:1327, appfinder-window.c:1345, appfinder-window.c:1359, appfinder-window.c:1376, appfinder-window.c:1391); Edit spawns `xfce-desktop-item-edit` (appfinder-window.c:1076-1085).
- Sample action names: "Open URI", "Terminal command", "Wikipedia search", "Man page", "Open in file manager" (appfinder-actions.c:158-182).

## Empty / error states
- Launch failure: no dialog; the entry gets a primary icon `dialog-error-symbolic` with the error text as tooltip and a line on stderr (appfinder-window.c:2255-2259, appfinder-window.c:2263-2264; cleared at appfinder-window.c:1545-1546).
- Editor/removal failures: `xfce_dialog_show_error` "Failed to launch desktop item editor" / "Failed to remove desktop file" (appfinder-window.c:1083-1084, appfinder-window.c:1120-1121).
- Empty result list: no placeholder widget or label (unverified beyond absence: no `_("` string in appfinder-window.c for "no results"; full list of window strings at appfinder-window.c:247-1391 contains none).
- Model error: "Application or action has no command" (appfinder-model.c:2675).

## Keyboard shortcuts
| Key | Action | Cite |
|---|---|---|
| Esc | destroy window | appfinder-window.c:522-526 |
| Tab / Shift+Tab | move selection next/previous in items view (entry keeps focus) | appfinder-window.c:528-585 |
| Ctrl+L | focus + select entry text | appfinder-window.c:592-598 |
| Ctrl+1 / Ctrl+2 | icon view / tree view (writes `/icon-view`) | appfinder-window.c:600-605 |
| Ctrl++ / Ctrl+- (and keypad) | item icon size up/down through the 7 sizes | appfinder-window.c:607-622 |
| Ctrl+0 / KP_0 | reset item icon size to default (SMALL) | appfinder-window.c:624-627 (local var initialised to DEFAULT_ITEM at appfinder-window.c:520) |
| Down/Up, Ctrl+N / Ctrl+P | navigate items; Down in collapsed mode expands | appfinder-window.c:2492-2503, appfinder-window.c:1659-1662 |
| Left/Right in category tree | move between tree and view | appfinder-window.c:1751-1805 |
- No accelerator group, no menubar; all handled in `key_press_event`.

## Settings storage
- Xfconf channel `xfce4-appfinder` (appfinder-window.c:235, appfinder-preferences.c:110): window `/last/window-width|window-height|pane-position|category`; options `/always-center`, `/icon-view`, `/text-beside-icons`, `/item-icon-size`, `/category-icon-size`, `/hide-category-pane`, `/hide-window-decorations`, `/generic-names`, `/sort-by-frecency`, `/single-click-execute`, `/close-on-focus-lost`, `/remember-category`, `/enable-service`, `/single-window`, `/disable-completion` (appfinder-preferences.c:123-189; appfinder-window.c:318). Custom actions: `/actions` array + `/actions/action-N/{name,pattern,command,type}` (appfinder-actions.c:272-314).

## Notable disagreements with the written Xfce wiki rules / GNOME-HIG habits
- Main window: border 6 + vbox/hbox spacing 6 (appfinder-window.c:261-266): the wiki says toplevel 6 but hbox 12; header hbox uses 6.
- Collapsed mode keeps a Run-box (entry with inline completion, completion popup, no list) in the same window as a full launcher; GNOME-style launchers are overlays. Window height is deliberately locked in collapsed mode (appfinder-window.c:2340).
- Preferences repeat the legacy frame idiom (bold label, shadow none, 12 left / 6 top) rather than margin-only groups.
- Errors reported inline in the entry (error icon + tooltip) instead of a modal dialog - differs from settings dialogs which use `xfce_dialog_show_error`.
- Dimmed secondary text via `alpha="70%"` span, not a theme class.
