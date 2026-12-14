# Core app: Whisker Menu (xfce4-whiskermenu-plugin)
> **Repo**: gitlab.xfce.org/panel-plugins/xfce4-whiskermenu-plugin · **Commit**: `932bda9` · **Version at commit**: 2.10.0-dev (`meson.build:5`) · **App id / icon**: `org.xfce.panel.whiskermenu` (`whiskermenu.desktop.in:6`, `settings.cpp:50`)
Paths below are under `panel-plugin/` unless noted. Counts were made with `grep -n` on the named file.

## Surface
- Panel button: `xfce_panel_create_toggle_button()` named `whiskermenu-button` (`plugin.cpp:100-101`); only button 1 press toggles the popup (`plugin.cpp:106`). Icon-only by default: `show-button-icon` true, `show-button-title` false, `button-single-row` false (`settings.cpp:51-53`); default title "Applications" (`settings.cpp:36`).
- Popup: undecorated toplevel, type hint MENU (`window.cpp:75,78`); modal only when layer-shell is unsupported (`window.cpp:70-73`); layer-shell client otherwise (`window.cpp:85`).
- Default size 450 x 500, each clamped 10..SHRT_MAX (`settings.cpp:101-102`); applied with `gtk_widget_set_size_request` and clamped to the monitor (`window.cpp:1053,1059`); resizing from any edge/corner persists `menu-width/height` (`window.cpp:657`). Eight `Resizer` drawing areas of 6x6 px surround the content grid (`resizer.cpp:39`, `window.cpp:259-267`), so there is a 6 px resize ring inside the frame.
- Default view mode list (`settings.cpp:65`), default category Favorites (`settings.cpp:67`), categories sidebar on the right: CSS class `right` is added at build (`window.cpp:344`); `position-*-alternate` flags all false (`settings.cpp:72-76`).
- Layout order top to bottom: title box (profile picture, user name, commands), search entry, contents (pages + category sidebar) (`window.cpp:285-300`). Search results replace contents via a stack page `search` (`window.cpp:302`).
- Orientation: panel icon/label orientation follows panel mode; deskbar puts the title beside the icon only if `label_size.width <= size - icon_size - 4` (`plugin.cpp:510`).

## Layout metrics
| Where | Value | Cite |
|---|---|---|
| Content vbox spacing / border | 6 / 0 | `window.cpp:271-272` |
| Title box spacing; search box spacing | 6; 6 | `window.cpp:285,292` |
| Contents grid column / row spacing (categories at side) | 6 / 0 | `window.cpp:299-300` |
| Same grid when categories are horizontal | col 0, row 6 | `window.cpp:1298-1299` |
| Category sidebar vbox spacing; separator padding under Favorites/Recent/All | 0; 4 | `window.cpp:319,323` |
| Commands box spacing | 0 | `window.cpp:276` |
| Category button inner box (icon+label) | spacing 4 | `category-button.cpp:73` |
| Panel-button inner box | spacing 2, border 0 | `plugin.cpp:124,126` |
| Popup frame | `GTK_SHADOW_OUT` | `window.cpp:166` |
| Profile picture | 32 px, round by default | `profile.cpp:128`, `settings.cpp:79` |
| Icon-view item padding by launcher size: Smallest/Smaller 2, Small/Normal/Large 4, Larger/Largest 6 | 2/4/6 | `launcher-icon-view.cpp:251,257,262` |
| Panel button made square only if title hidden and single row | `size_request(size,size)` | `plugin.cpp:492` |
- Padding/margin calls: `gtk_container_set_border_width` x3 in window.cpp (2) and plugin.cpp (1), all value 0 (`window.cpp:256,272`, `plugin.cpp:126`); `gtk_widget_set_margin*` x0 in window.cpp, plugin.cpp, category-button.cpp, command.cpp (`grep -c`). Whisker therefore delegates all hit-area padding to the theme and to GtkIconView item padding.
- The panel-button path does not implement the wiki 1px/2px border rule; it relies on libxfce4panel's toggle-button CSS (`padding: 1px; min 16x16`, see xfce4-panel.md).

## Typography & colour
- No shipped CSS and no `GtkCssProvider` in `panel-plugin/*.cpp` (grep `css\|CssProvider` returned 0 hits). Themers hook CSS classes: `whiskermenu` (`window.cpp:336`), `search-area` (`:337`), `title-area` (`:338`), `commands-area` (`:339`), `contents` (`:340`), `categories` + `right|left|top|bottom` (`:343-344`, toggled `:1276-1308`), `category-button` (`category-button.cpp:82`), `command-button` (`command.cpp:113`), `launchers` (`launcher-icon-view.cpp:58`, `launcher-tree-view.cpp:67`), `launchers-pane` (`page.cpp:66`), `profile-picture` (`profile.cpp:40`), `profile-username` (`profile.cpp:69`).
- List/tree rows with descriptions: Pango markup `<b>Name</b>\nDescription` (`launcher.cpp:93`); icon view and "show descriptions" off: name only (`launcher.cpp:97`). Tree text ellipsized END (`launcher-tree-view.cpp:295`). Name is preceded by an LRM/RLM mark for direction (`launcher.cpp:91`).
- Menu opacity setting 0..100, default 100 (`settings.cpp:103`); only honoured when the screen is composited (`window.cpp:947-957`). No hard-coded colours.

## Icons
- Size names map to px: None -> 1 (hidden), Very Small 16, Smaller 24, Small 32, Normal 48, Large 64, Larger 96, Very Large 128 (`icon-size.cpp:43-50`, labels `:62`). Defaults: launcher icons Small = 32 (`settings.cpp:58`), category icons Smaller = 24 (`settings.cpp:63`). A size <= 1 hides the icon (`category-button.cpp:102`).
- Category icons: `gtk_image_set_pixel_size` (`category-button.cpp:101`). Category icon names: `user-bookmarks` Favorites (`favorites-page.cpp:37`), `document-open-recent` Recently Used (`recent-page.cpp:37`), `applications-other` All Applications (`applications-page.cpp:35`).
- Command buttons use `GTK_ICON_SIZE_LARGE_TOOLBAR` (`command.cpp:110`; pixel value comes from the theme, unverified here). Pairs (primary, fallback): `xfsm-lock`/`system-lock-screen`, `xfsm-logout`/`system-log-out`, `xfsm-shutdown`/`system-shutdown` (`settings.cpp:111,121,135`), settings `org.xfce.settings.manager`/`preferences-desktop` (`settings.cpp:106`). Non-symbolic names throughout.
- Panel icon: `xfce_panel_plugin_get_icon_size` x nrows unless single-row (`plugin.cpp:456-459`); file icons are rasterised at up to 6x width/height (`plugin.cpp:471`).

## Dialogs / preferences
- `xfce_titled_dialog_new_with_mixed_buttons("Whisker Menu", ...)` with Help (`help-browser`) and Close (`window-close-symbolic`) (`settings-dialog.cpp:84-88`); type hint NORMAL, centred (`:90,92`). No subtitle, no `set_default_size` (grep 0 hits).
- Structure: one GtkNotebook with 5 tabs: General, Appearance, Behavior, Commands, Search Actions (`settings-dialog.cpp:102-106`), inside vbox spacing 8 / border 6 (`:109-110`).
- Page padding: border 12 on every page (grid pages `:321`, box pages `:615,807,979,999`). Grid pages: column spacing 12, row spacing 6 (`:322-323`, `:625-626`, `:718-719`, `:913-914`, `:1088-1089`); box pages: spacing 18 between frames (`:614,806`) and 6 on commands page (`:978`).
- Group headings: `make_aligned_frame` = GtkFrame, no shadow, label widget bold via `<b>` markup, content `margin_start 12`, `margin_top 6` (`:56-71`). Used for Menu, Panel Button, Default Category, Recently Used, Session Commands, Details (e.g. `:628,721,812,873,916,956,1090`).
- Label+control: mnemonic labels with trailing colon ("Application icon si_ze:", "Menu _width:", "Background opacit_y:" `:492,549,585`) in a 2-col grid; label column aligned with `GtkSizeGroup` on Behavior and Commands pages (`:619,980`). View mode choice is a centred `GtkButtonBox` with `GTK_BUTTONBOX_EXPAND` (`:327-330`) with margin_bottom 12 (`:436`).
- Controls: icon-size combos list the 8 names; width/height are spin buttons 10..SHRT_MAX (`:553,571`); opacity a `GtkScale` 0..100 value at right (`:589`). Instant-apply, no OK/Apply.
- Destructive confirm for search action delete via `xfce_dialog_confirm` ("Remove action \"%s\"?", "The action will be deleted permanently.") (`:227-230`).
- Countdown confirm dialog (Log Out/Restart/Shut Down/Suspend/Hibernate): `GtkMessageDialog` QUESTION + CANCEL, kept above, sticky, non-deletable (`command.cpp:269-278`), unconditional `GtkHeaderBar` without subtitle/close (`command.cpp:280-283`), 60 s countdown (`command.cpp:300`).

## Menus & context menus
- Panel right-click: standard About + Properties via `menu_show_about/configure` (`plugin.cpp:193-194`) and an extra command item "_Edit Applications" inserted (`plugin.cpp:195`, `settings.cpp:162`).
- Launcher context menu (`page.cpp:452-523`): Add to Favorites / Remove from Favorites, Add to Desktop, Add to Panel, Add to Autostart / Remove from Autostart, separator, Edit Application..., Hide Application. Icons: bookmark-new, list-remove, list-add (x3), gtk-edit, edit-delete (`page.cpp:452,463,473,481,491,515,523`). "Hide Application" asks `xfce_dialog_confirm` (`launcher.cpp:210`).
- Favorites page extra: Move Up/Move Down (go-up/go-down), Sort Alphabetically A-Z / Z-A (`favorites-page.cpp:152,164,180,188`). Recent page: "Clear Recently Used" (`recent-page.cpp:147`).
- Search actions shipped (name, trigger): Man Pages `#`, Search the Web `?`, Search for Files `-`, Wikipedia `!w`, Run in Terminal `!`, Open URI regex (`settings.cpp:85-90`).
- Commands row defaults: visible Settings Manager, Lock Screen, Log Out ("Log Ou_t..."), Edit Applications, Edit Profile; hidden Switch User, Log Out User, Restart, Shut Down, Suspend, Hibernate (`settings.cpp:108,113,158,163,168` true; `:118,123,130,137,144,151` false).

## Empty / error states
- No results: `GtkInfoBar` type INFO with label "No applications found" above the results list (`search-page.cpp:69-72`).
- Command failure strings, e.g. "Failed to open settings manager.", "Failed to lock screen.", "Failed to log out." (`settings.cpp:109,114,124`). Loading: centred `GtkSpinner` while menu builds (`window.cpp:174-176`). No Whisker-specific empty Favorites/Recent text found (unverified: grep of `_("` in favorites-page.cpp/recent-page.cpp shows only menu items).

## Keyboard & pointer behaviour
- Escape: cancels an in-progress resize, else hides when search is empty, else clears the entry (`window.cpp:771-795`). Up/Down from search move into the list (`window.cpp:825-830`); Left/Right switch categories (`:802-817`); PageUp/PageDown focus the view (`:857-865`). Any unhandled key is forwarded to the search entry (`window.cpp:878`).
- Single-click activates rows/icons (`launcher-icon-view.cpp:51`, `launcher-tree-view.cpp:50`). Hover selection enabled (`launcher-icon-view.cpp:61`, `launcher-tree-view.cpp:59`).
- Category hover switching optional (default off, `settings.cpp:60`), 150 ms delay (`category-button.cpp:56`).
- Focus-out hides the window unless `stay-on-focus-out` (default false, `settings.cpp:77`), deferred with an idle so the panel button can toggle (`window.cpp:126`).

## Settings storage
- Xfconf under the panel plugin property base (`plugin.cpp:80`) with legacy rc import (`plugin.cpp:71-79`). Keys/defaults: `/menu-width` 450, `/menu-height` 500, `/menu-opacity` 100, `/launcher-icon-size` Small, `/category-icon-size` Smaller, `/view-mode` list, `/default-category` favorites, `/recent-items-max` 10 (0..100), `/hover-switch-category` false, `/sort-categories` true, `/category-show-name` true, `/launcher-show-name|description|tooltip` true, `/profile-shape` round, `/button-icon` `org.xfce.panel.whiskermenu`, `/favorites` = web browser, mail reader, file manager, terminal desktop files (`settings.cpp:39-44`).

## Notable disagreements with the written wiki / GNOME HIG
- Wiki border 1px/2px by panel size is not implemented in the plugin; no size-based branch exists (only `size_request(size,size)` `plugin.cpp:492`).
- Wiki dialog spacing (notebook page 12, vbox 6, grid col 12/row 6, indent 12) is followed exactly on General/Appearance/Behavior; deviations: inter-frame spacing 18 (`settings-dialog.cpp:614,806`), outer vbox spacing 8 (`:109`), search-actions grid column 6 (`:1000`).
- Popup content spacing is 6 everywhere (hbox 6, not wiki's hbox 12) because it is a menu surface, not a dialog.
- Mixed window chrome: the confirm dialog forces a header bar (`command.cpp:280`) while the settings dialog is a classic titled dialog (`settings-dialog.cpp:84`).
- GNOME habit mismatch: `GtkFrame` + bold label headings instead of section titles; Close button only, no subtitle; tab notebook rather than sidebar.
