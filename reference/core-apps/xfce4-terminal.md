# Core app: Xfce Terminal
> **Repo**: gitlab.xfce.org/apps/xfce4-terminal · **Commit**: `99e6491` · **Version at commit**: 1.2.0-dev · App id / icon: `Icon=org.xfce.terminal` (xfce4-terminal.desktop.in:8), settings entry `Icon=org.xfce.terminal-settings` (xfce4-terminal-settings.desktop.in:7). No appdata/metainfo file in the clone (`find -name '*appdata*' -o -name '*metainfo*'` empty), so appdata id: unverified. Paths are under `terminal/` unless noted. Counts via `grep -c`/`grep -n`.

## Window
- Size is not stored in pixels: it is a character grid. Default geometry pref `misc-default-geometry` = `"80x24"` (terminal-preferences.c:903); fallback `width = 80, height = 24` (terminal-app.c:1000); parsed at terminal-app.c:1137-1140 and applied via `vte_terminal_set_size` (terminal-screen.c:2155) and `gtk_window_set_geometry_hints` (terminal-screen.c:2380). `misc-inherit-geometry` default FALSE (terminal-preferences.c:913). Window size is not remembered across runs (no width/height keys; unverified beyond grep of `terminal-preferences.c` property list). No explicit min size on the window (no `set_size_request` in terminal-window.c; grep).
- Title: `terminal_screen_get_title` result of the active tab (terminal-window.c:2157); initial title default `_("Terminal")` (terminal-preferences.c:1228); modes in prefs: "Replaces initial title / Goes before / Goes after / Isn't displayed" (terminal-preferences-dialog.c:290-293).
- Chrome: plain GtkWindow, vbox spacing 0 (terminal-window.c:1144) packing menubar, toolbar, notebook (terminal-window.c:1191-1193). No headerbar, no statusbar, no sidebar, no paned. Menubar default visible (terminal-preferences.c:923), toolbar default hidden (terminal-preferences.c:963), borders (decorations) default on (terminal-preferences.c:862); read at terminal-window.c:3317-3319 and `gtk_window_set_decorated` at terminal-window.c:3335.
- Notebook: `scrollable TRUE, show-border FALSE, show-tabs = misc-always-show-tabs` (terminal-window.c:1158-1160; default FALSE, terminal-preferences.c:832) so a single tab shows no tab bar. `XfceNotebook` when libxfce4ui >= 4.21.1 (terminal-window.c:1154). Tab position pref `misc-tab-position`.
- Separate drop-down window class (terminal-window-dropdown.c) resized with `gtk_window_resize` (terminal-window-dropdown.c:910,972,1185).

## Toolbar & menus
- Menubar order (terminal-window.c:1113-1118): File, Edit, View, Terminal, Tabs, Help (labels at terminal-window.c:402,492,592,662,752,812 `_File`, `_Edit`, `_View`, `_Terminal`, `T_abs`, `_Help`; ids from the action table starting terminal-window.c:395).
- Toolbar (hidden by default) items in order, with separators (terminal-window.c:1122-1141): New Tab, New Window | Copy, Paste | Find | Previous Tab, Next Tab | Preferences | Help(Contents) | expanding invisible separator (terminal-window.c:1136-1140) | Fullscreen. Items are built from the same action entries as the menus (`xfce_gtk_tool_button_new_from_action_entry`), so toolbar icons = menu icons. Toolbar style/icon-size not set in code (no `gtk_toolbar_set_style`/`set_icon_size` in terminal-window.c; grep): theme defaults.
- Menu items w/ icons: Open _Tab `tab-new` (terminal-window.c:414), Open T_erminal `window-new` (terminal-window.c:424), Open File Manager Here `folder-open` (terminal-window.c:434), Undo Close Tab `document-revert` (terminal-window.c:444), Close Tab `window-close` (terminal-window.c:464), Close Other Tabs `edit-clear` (terminal-window.c:474), Close Window `application-exit` (terminal-window.c:484), Copy/Paste `edit-copy`/`edit-paste` (terminal-window.c:504,terminal-window.c:524), Select All `edit-select-all` (terminal-window.c:564), Preferences `preferences-system` (terminal-window.c:584), zoom `zoom-in`/`zoom-out`/`zoom-original` (terminal-window.c:604,terminal-window.c:624,terminal-window.c:644), Find `edit-find` (terminal-window.c:694), Save Contents `document-save-as` (terminal-window.c:724), tabs `go-previous`/`go-next` (terminal-window.c:764,terminal-window.c:774), Fullscreen `view-fullscreen` (terminal-window.c:894), Contents `help-browser` (terminal-window.c:824), About `help-about` (terminal-window.c:834). Zoom/Paste "Alt" duplicates carry `*-alt` icon names (e.g. `zoom-in-alt`, terminal-window.c:614).
- Wording: "Open _Tab" / "Open T_erminal" (not "New") (terminal-window.c:412,terminal-window.c:422 via N_ labels); ASCII "..." suffix: "Pr_eferences...", "_Find...", "_Set Title..." (terminal-window.c:582,692,672). Encoding menu is a separate GtkAction (terminal-window.c:361 per existing audit).

## Layout metrics
Main window: only the vbox spacing 0 (terminal-window.c:1144); tab label hbox spacing 0 / border 2 (terminal-screen.c:2810-2811), label margin-start 2 (terminal-screen.c:2814), vertical tab label min height 30 (terminal-screen.c:1824), close image `GTK_ICON_SIZE_MENU` (terminal-screen.c:2837). Optional slim-tabs CSS: tab `padding 1px; margin 0; min-height 0`, tab button `padding 1px` (terminal-window.c:71-87; enabled by `misc-slim-tabs`, default FALSE, terminal-preferences.c:1064; loaded at terminal-window.c:1646).
Preferences dialog (terminal-preferences-dialog.c):
- Notebook border 6 (terminal-preferences-dialog.c:249). 7 tab pages, each `border-width 12, spacing 18` (x7 at terminal-preferences-dialog.c:259,terminal-preferences-dialog.c:536,terminal-preferences-dialog.c:770,terminal-preferences-dialog.c:1151,terminal-preferences-dialog.c:1383,terminal-preferences-dialog.c:1510,terminal-preferences-dialog.c:1699; grep -c = 7).
- Section helper `terminal_preferences_dialog_new_section` (terminal-preferences-dialog.c:1734-1759) is used x21 (grep -c `new_section (&`): frame border 0 + SHADOW_NONE, bold label, grid column 12 / row 6 / margin-top 6 / margin-start 12 (terminal-preferences-dialog.c:1741,terminal-preferences-dialog.c:1755-1758). 2 more hand-built grids use identical values (terminal-preferences-dialog.c:898-907,terminal-preferences-dialog.c:933-942). One SHADOW_IN frame for the shortcuts tree (terminal-preferences-dialog.c:1704). Compat infobar border 1 (terminal-preferences-dialog.c:1391). No inline hboxes/size_requests in this file (`GTK_TYPE_BOX` appears only for the 7 page boxes; grep).
Other dialogs:
| Dialog | Metric |
|---|---|
| Close confirm | hbox spacing 6 + border 8 (terminal-window.c:1521-1522), vbox spacing 6 (terminal-window.c:1530), `dialog-warning` at `GTK_ICON_SIZE_DIALOG` (terminal-window.c:1525) |
| Find | default width 400 (terminal-search-dialog.c:108); vbox spacing 6 border 6 (terminal-search-dialog.c:133,terminal-search-dialog.c:135); hbox spacing 12 (terminal-search-dialog.c:137); opacity row spacing 6 margin-start 6 (terminal-search-dialog.c:175-176) |
| Unsafe paste | box spacing 8 (terminal-screen.c:1903); content area border 0 (terminal-screen.c:1921); text margins 6 x4 (terminal-screen.c:1938-1941); default size 75% of parent clamped 300..1050 x 200..700 (terminal-screen.c:1944-1946) |
| Set Title popover | box spacing 6 border 6 (terminal-window.c:2829-2830) |

## Typography & colour
- Bold section headers via local `terminal_pango_attr_list_bold` = `pango_attr_weight_new (PANGO_WEIGHT_BOLD)` (terminal-preferences-dialog.c:1720-1726), applied in `new_section` (terminal-preferences-dialog.c:1747).
- Close-confirm uses Pango markup `<span weight="bold" size="larger">title</span>\n\n message` (terminal-window.c:1533); the only `size="larger"` in the app (grep).
- CSS classes: `suggested-action`/`destructive-action`/`dim-label` x0 (grep over terminal/*.c). `GTK_STYLE_CLASS_BACKGROUND` on the window vbox to avoid transparent menubar/tabs (terminal-window.c:1149).
- Only shipped CSS = the slim-tabs string above (terminal-window.c:70-88, inline, keyed on widget name `<package>-notebook`, terminal-window.c:1170). No .css file.
- Hard-coded colours are the terminal defaults: foreground `#ffffff` (terminal-preferences.c:412), background `#000000` (terminal-preferences.c:422), font `Monospace 12` (terminal-preferences.c:812); palettes in terminal-preferences.c from terminal-preferences.c:412 and `colorschemes/` dir.
- Tab label colour can be user-set (`custom_title_color`, terminal-screen.c:1685,terminal-screen.c:1741) via a Pango foreground attribute (terminal-screen.c:1875).

## Icons
- All symbolic-agnostic names, passed through `xfce_gtk_*_new_from_action_entry`; the only explicit `-symbolic` icons are tab close `window-close-symbolic` (terminal-screen.c:2837). Button icons use legacy stock-style names `gtk-cancel`, `gtk-ok` (terminal-window.c:1467, terminal-screen.c:1928,terminal-screen.c:1931) next to modern `window-close`, `go-previous`, `go-next` (terminal-search-dialog.c:115-123).
- Sizes: `GTK_ICON_SIZE_BUTTON` for prefs buttons (terminal-preferences-dialog.c:234,terminal-preferences-dialog.c:242), `GTK_ICON_SIZE_MENU` for tab close, `GTK_ICON_SIZE_DIALOG` for the close warning (terminal-window.c:1525). Title popover Help button `help-browser` BUTTON (terminal-window.c:2850: `gtk_button_new_from_icon_name ("help-browser", GTK_ICON_SIZE_BUTTON)`).

## Dialogs
- Preferences: `XfceTitledDialog`, non-resizable (terminal-preferences-dialog.c:225), title "Terminal Preferences" (terminal-preferences-dialog.c:226), icon `org.xfce.terminal` (terminal-preferences-dialog.c:224), buttons Close (`window-close`, terminal-preferences-dialog.c:232-236) then Help (`help-browser`, terminal-preferences-dialog.c:240-244); `xfce_titled_dialog_create_action_area` guarded for libxfce4ui < 4.19.3 (terminal-preferences-dialog.c:228-230). Plain `gtk_notebook_new` (terminal-preferences-dialog.c:248), not XfceNotebook. Tabs (terminal-preferences-dialog.c:258,terminal-preferences-dialog.c:535,terminal-preferences-dialog.c:769,terminal-preferences-dialog.c:1150,terminal-preferences-dialog.c:1382,terminal-preferences-dialog.c:1509,terminal-preferences-dialog.c:1698): General, Drop-down, Appearance, Colors, Compatibility, Advanced, Shortcuts. No subtitle set (no `set_subtitle`; grep).
- Close confirm: plain `gtk_dialog_new`, title "Warning" (terminal-window.c:1465), question lines "Close all tabs?" / "Close tab?" / "Close window?" (terminal-window.c:1487,terminal-window.c:1496,terminal-window.c:1503), buttons `_Cancel`, "Close T_ab", "Close _Window" via `xfce_gtk_button_new_mixed` (terminal-window.c:1467,terminal-window.c:1509,terminal-window.c:1516), initial focus on the destructive button (`gtk_widget_grab_focus`, terminal-window.c:1511,terminal-window.c:1518), checkbox "Do _not ask me again" (terminal-window.c:1545). Pref `misc-confirm-close` default TRUE (terminal-preferences.c:973).
- Find: `XfceTitledDialog` titled "Find" (terminal-search-dialog.c:107), buttons Close, Previous, Next (terminal-search-dialog.c:115-124), default response Previous if text else Close (terminal-search-dialog.c:264-265). Options: "C_ase sensitive", "Match as _regular expression", etc. (terminal-search-dialog.c:154,terminal-search-dialog.c:159).
- Unsafe paste: `XfceTitledDialog` "Warning: Potentially Unsafe Paste" (terminal-screen.c:1910), infobar text, buttons `_Cancel` / `_Paste`, focus on Paste (terminal-screen.c:1928-1936). Pref default TRUE (terminal-preferences.c:1104).
- Set Title: GtkPopover anchored on tab label or menubar (terminal-window.c:2820, terminal-window.c:2825), tooltip "Enter the title for the current terminal tab" (terminal-window.c:2837 region), Help and Close icon buttons with tooltips "Help"/"Close".
- File chooser: `gtk_file_chooser_dialog_new` "Save contents..." SAVE, overwrite confirmation on (terminal-window.c:3016-3023); x1 in app besides the background-image `GtkFileChooserButton` in prefs. Colour: `gtk_color_chooser_dialog_new` "Choose title color" with extra `_Reset` button (terminal-window.c:2881-2882).
- Error dialogs via `xfce_dialog_show_error`: "Failed to execute child" (terminal-screen.c:2115,terminal-screen.c:2193), "Failed to open directory" (terminal-window.c:2258), "Failed to save terminal contents" (terminal-window.c:3057), "Failed to open the URL '%s'" (terminal-widget.c:940).

## Empty / error states
- No empty state widget: a blank terminal is the content. Spawn failure reported only by modal error dialogs above. "Unable to determine your login shell." (terminal-screen.c:832).
- Compatibility tab warning infobar `GTK_MESSAGE_WARNING`: "These options may cause some applications to behave incorrectly..." (terminal-preferences-dialog.c:1392-1394,terminal-preferences-dialog.c:1400).

## Keyboard shortcuts
Action table terminal-window.c:395 (accel is 2 lines after the id line). Pattern: every terminal-owned command is Ctrl+Shift+key so plain Ctrl+letter reaches the child.
| Action | Accel | Line |
|---|---|---|
| Open Tab / Open Terminal | Ctrl+Shift+T / Ctrl+Shift+N | terminal-window.c:410, terminal-window.c:420 |
| Undo close tab | Ctrl+Shift+D | terminal-window.c:440 |
| Close tab / window | Ctrl+Shift+W / Ctrl+Shift+Q | terminal-window.c:460, terminal-window.c:480 |
| Copy / Paste / Paste Alt / Select all | Ctrl+Shift+C / V / Insert / A | terminal-window.c:500, terminal-window.c:520, terminal-window.c:530, terminal-window.c:560 |
| Find | Ctrl+Shift+F | terminal-window.c:690 |
| Set Title | Ctrl+Shift+S | terminal-window.c:670 |
| Zoom in / out / reset | Ctrl+plus / minus / 0 (+KP aliases) | terminal-window.c:600, terminal-window.c:620, terminal-window.c:640 (KP: terminal-window.c:610,terminal-window.c:630,terminal-window.c:650) |
| Prev / next tab | Ctrl+PgUp / Ctrl+PgDn | terminal-window.c:760, terminal-window.c:770 |
| Move tab left/right | Ctrl+Shift+PgUp / PgDn | terminal-window.c:790, terminal-window.c:800 |
| Go to tab 1..9 | Alt+1..Alt+9 | terminal-window.c:921 ... terminal-window.c:1001 |
| Fullscreen / menubar peek / help | F11 / F10 / F1 | terminal-window.c:890, terminal-window.c:850, terminal-window.c:820 |
- Note zoom uses plain Ctrl (not Shift) and tab switching plain Ctrl+PgUp/PgDn: a deliberate exception to Ctrl+Shift. Accel map persisted at `xfce4/terminal/accels.scm` (terminal-app.c:50).

## Settings storage
- Xfconf channel `xfce4-terminal` (terminal-preferences.c:1314); skipped if `xfconf_init` fails (terminal-preferences.c:1306). Legacy `terminalrc` migration via `xfce_resource_lookup` (terminal-preferences.c:1464,terminal-preferences.c:1468). Keys mirror property names: `misc-default-geometry`, `misc-menubar-default`, `misc-toolbar-default`, `misc-borders-default`, `misc-always-show-tabs`, `misc-confirm-close`, `font-name`, `color-foreground`, `scrolling-lines` (default 1000, terminal-preferences.c:1156).

## Notable disagreements with the written Xfce wiki rules / GNOME-HIG habits
- Prefs dialog matches wiki except page spacing 18 (x7) and a mandatory 6 notebook border; indentation 12 left, row 6, col 12 exactly as wiki (terminal-preferences-dialog.c:1755-1758).
- Close-confirm dialog is a hand-built plain GtkDialog with markup title, 6/8 spacing, "Warning" title, and a destructive default focus (terminal-window.c:1511-1518); wiki/HIG would use `GtkMessageDialog` style with Cancel as default.
- Stock icon names `gtk-cancel`/`gtk-ok` still used (terminal-window.c:1467, terminal-screen.c:1931) and button label "_Paste" uses `gtk-ok` icon: icon/label mismatch.
- Menu verbs "Open Tab"/"Open Terminal" instead of "New ..."; Alt duplicates ("Zoom In Alt", "_Paste Alt") appear as labelled entries (terminal-window.c:612,terminal-window.c:532).
- Toolbar default hidden (terminal-preferences.c:963) while menubar visible: the reverse of most Xfce apps (Thunar/Ristretto show toolbar).
- Window size expressed as columns x rows, not pixels; no saved window state.
