# Core app: Thunar
> **Repo**: gitlab.xfce.org/xfce/thunar · **Commit**: `a7451b0` · **Version at commit**: 4.21.8-dev · App id / icon: `Icon=org.xfce.thunar` (thunar.desktop.in:7), appdata `<id>org.xfce.thunar</id>` (org.xfce.thunar.appdata.xml.in:5). Paths are basenames under `thunar/` unless noted. Counts: `grep -c` on the named file.

## Window
- Default size 640x480: pref defaults `last-window-width` min 1 default 640 (thunar-preferences.c:652), `last-window-height` 480 (thunar-preferences.c:639); applied with `gtk_window_set_default_size` (thunar-window.c:1047). Maximized state restored (thunar-window.c:1050-1051), pref `last-window-maximized`. No min size set on the window (no `set_size_request` on `window` in thunar-window.c; grep).
- Title: `"<folder> - Thunar"` (thunar-window.c:5570) or just `"<folder>"` (thunar-window.c:5568), selected by `misc-window-title-style`, default FOLDER_NAME_WITH_THUNAR_SUFFIX (thunar-preferences.c:865). Full-path variant uses `g_file_get_parse_name`.
- Window icon: `folder` fallback (thunar-window.c:3508); follows current folder icon if `misc-change-window-icon` (default TRUE, thunar-preferences.c:1140).
- Chrome: menubar (default visible, thunar-preferences.c:471) + GtkToolbar below it (menubar thunar-window.c:1062, toolbar thunar-window.c:7187; attached rows 0/1 at thunar-window.c:1237-1238). Statusbar visible by default (thunar-preferences.c:601). CSD (GtkHeaderBar) is opt-in `misc-use-csd` default FALSE (thunar-preferences.c:1518; headerbar branch thunar-window.c:1229). Root-user warning GtkInfoBar `GTK_MESSAGE_WARNING` (thunar-window.c:1096).
- Side pane: GtkPaned `window->paned` border 0 (thunar-window.c:1109), position `last-separator-position` default 170 px (thunar-preferences.c:484, applied thunar-window.c:1129); saved on `accept-position` and button-release (thunar-window.c:1130-1131). Side pane default type SHORTCUTS (thunar-preferences.c:564); alternative Tree. Split view (F3) separator default -1 (thunar-preferences.c:497). Optional embedded VTE terminal pane (thunar-window.c:3126, F4).
- Image-preview side widget default hidden (thunar-preferences.c:613); preview image margin 10 top/bottom (thunar-window.c:1122-1123), width request 276 (thunar-window.c:1157).
- Tabs: `last-restore-tabs` default FALSE (thunar-preferences.c:304). Directory-specific view settings default FALSE (thunar-preferences.c:551).
- Per-view default zoom: icon view 100% = 64 px (thunar-preferences.c:445; map thunar-enum-types.c:529-530), details 38% = 24 px (thunar-preferences.c:432; thunar-enum-types.c:523-524), compact 25% = 16 px (thunar-preferences.c:367; thunar-enum-types.c:521-522).

## Toolbar & menus
- Menubar order (thunar-window.c:1062-1067): File, Edit, View, Go, Bookmarks, Help. Menu items are mnemonic "_File" etc. (thunar-window.c:671-734), no icons on the top-level entries.
- Toolbar built as GtkToolbar, style `GTK_TOOLBAR_ICONS` (thunar-window.c:7188), icon size `small ? SMALL_TOOLBAR : LARGE_TOOLBAR` (thunar-window.c:7189-7190), default LARGE since `misc-small-toolbar-icons` default FALSE (thunar-preferences.c:1037). Symbolic variants by suffixing `-symbolic` (thunar-window.c:6911-6912), pref default TRUE (thunar-preferences.c:1482).
- Toolbar is user-configurable; default order+visibility string: `menu:0,back:1,forward:1,open-parent:1,open-home:1,new-tab:0,new-window:0,toggle-split-view:0,undo:0,redo:0,zoom-out:0,zoom-in:0,zoom-reset:0,view-as-icons:0,view-as-detailed-list:0,view-as-compact-list:0,view-switcher:0,show-hidden:0,location-bar:1,reload:0,search:1` (thunar-preferences.c:716-720). So visible by default: Back, Forward, Open Parent, Home, location bar, Search.
- Icon names: back `go-previous` (thunar-window.c:738), forward `go-next` (thunar-window.c:741), parent `go-up` (thunar-window.c:726), home `go-home` (thunar-window.c:721), reload `view-refresh` (thunar-window.c:685), search `system-search` (thunar-window.c:748), new tab `tab-new` (thunar-window.c:672), new window `window-new` (thunar-window.c:673), split `view-dual` (thunar-window.c:688), views `view-grid`/`view-list`/`view-compact` (thunar-window.c:715-717), menu `open-menu` (thunar-window.c:752), hidden files `image-red-eye` (thunar-window.c:706), zoom `zoom-in`/`zoom-out`/`zoom-original` (thunar-window.c:708,711,713), close `window-close` (thunar-window.c:675), quit `application-exit` (thunar-window.c:676), prefs `preferences-system` (thunar-window.c:682), terminal `utilities-terminal` (thunar-window.c:701).
- Location bar margin: 5 px (`DEFAULT_LOCATION_BAR_MARGIN`, thunar-window.c:72); 15 px when menubar hidden to act as drag area (thunar-window.c:2115-2116).
- Menu label style: ASCII `...` suffix on dialog-opening items e.g. "Pr_eferences..." (thunar-window.c:682), "_Search for Files..." (thunar-window.c:748), "_Open Location..." (thunar-window.c:727).

## Layout metrics
Main window (thunar-window.c; counted by `grep -n` on spacing/margin calls):
| Value | Where |
|---|---|
| right_pane_box spacing 10, margin-bottom 10 | thunar-window.c:1151-1152 |
| right pane image label margins 10/10 | thunar-window.c:1169-1170 |
| tab label margins 3 x4 | thunar-window.c:3092-3095 |
| tab label box spacing 0 | thunar-window.c:3084 |
| notebook border 0 | thunar-window.c:3217 |
| statusbar margin top/bottom 0 ("make the status thinner") | thunar-statusbar.c:154-155 |
| location button inner hbox spacing 2 | thunar-location-button.c:279 |
| "About Templates" dialog: hbox spacing 6 border 8, vbox spacing 18, default width 600, OK-only | thunar-window.c:5024-5025,thunar-window.c:5035,thunar-window.c:5063 |
Preferences dialog (thunar-preferences-dialog.c):
- Notebook border 6 (thunar-preferences-dialog.c:286). Top-level tab page box: `border-width 12, spacing 18` x5 (grep -c = 5; e.g. thunar-preferences-dialog.c:295,thunar-preferences-dialog.c:656,thunar-preferences-dialog.c:983,thunar-preferences-dialog.c:1247,thunar-preferences-dialog.c:1586). Frames `border-width 0, shadow NONE` x18 (grep -c) + 1 `SHADOW_IN` (thunar-preferences-dialog.c:1591).
- Every settings grid: column spacing 12 x17, row spacing 6 x17, margin-top 6 x17, margin-start 12 x17 (grep -c of exact calls; e.g. thunar-preferences-dialog.c:310-313). Indented sub-labels margin-start 24 (thunar-preferences-dialog.c:750,thunar-preferences-dialog.c:796); inline hbox spacing 5 (thunar-preferences-dialog.c:755,thunar-preferences-dialog.c:801) and 6 (thunar-preferences-dialog.c:1064,thunar-preferences-dialog.c:1482); infobar border 12 (thunar-preferences-dialog.c:1568).
Other dialogs:
| Dialog | Metric |
|---|---|
| Properties | default 400x450 (thunar-properties-dialog.c:347); notebook border 6 (thunar-properties-dialog.c:350); grids col 12 / row 6 / border 12 (thunar-properties-dialog.c:356-358, thunar-properties-dialog.c:826-828); icon boxes spacing 6; fs vboxes spacing 4 (thunar-properties-dialog.c:732,thunar-properties-dialog.c:754,thunar-properties-dialog.c:778); free-space bar height 10 (thunar-properties-dialog.c:794) |
| Create file/folder | default width 300 (thunar-dialogs.c:118); grid col 6 / row 3 / border 6 (thunar-dialogs.c:121-123) |
| Replace-file confirm | grid col 5 / row 6 / border 10 (thunar-dialogs.c:863-865) |
| Progress | default 450x10 (thunar-progress-dialog.c:102); content box spacing 12, border 12 (thunar-progress-dialog.c:115-116); per-job vbox 6, hbox 12 (thunar-progress-view.c:217,thunar-progress-view.c:221) |
| Bulk rename | mbox spacing 12, border 6 (thunar-renamer-dialog.c:444-445); remembers size `last_dialog_width/height` (thunar-renamer-dialog.c:402) |
| Open With | vbox border 6, spacing 12 (thunar-chooser-dialog.c:208); header label width 350 (thunar-chooser-dialog.c:226); list height 270 (thunar-chooser-dialog.c:237) |

## Typography & colour
- Bold via `thunar_pango_attr_list_bold()` (not markup) on all frame headings: 18 call sites in preferences dialog (grep -c `gtk_label_set_attributes (GTK_LABEL (label), thunar_pango_attr_list_bold`), and on the active location button (thunar-location-button.c:915).
- CSS classes: `suggested-action` x1, on Apply in Properties (thunar-properties-dialog.c:909). `dim-label` x0 (grep). `destructive-action` x0 (grep). Window gets class `thunar` (thunar-window.c:1055); `shortcuts-pane` (thunar-shortcuts-pane.c:191); `location-button`, `path-bar-button` (thunar-location-button.c:301-302).
- Shipped CSS: none as a file (no *.css in repo). Inline providers: disk-usage bar `.disk-space-usage-bar--warning/--error` using `@warning_color`/`@error_color` theme colours (thunar-shortcuts-name-renderer.c:441-446), folder-highlight example box `#example {background-color; color}` from user-chosen colours (thunar-properties-dialog.c:2204-2215).
- Hard-coded palette only for the embedded terminal widget (thunar-terminal-widget.c:93-98).

## Icons
- Menu/toolbar icons come from the action table (see above); not all items have icons (Trash `NULL` at thunar-window.c:725, Stop search `""` at thunar-window.c:750).
- Sizes: toolbar LARGE_TOOLBAR/SMALL_TOOLBAR (thunar-window.c:7189-7190), menu images `GTK_ICON_SIZE_MENU` (thunar-window.c:3113 tab close `window-close-symbolic`), dialogs `GTK_ICON_SIZE_DIALOG` (thunar-window.c:5029 `dialog-information`) and fixed 48 px `THUNAR_ICON_SIZE_DIALOG` (thunar-enum-types.h:175) used for dialog icons (thunar-dialogs.c:136, thunar-properties-dialog.c:376). Sidebar icon sizes: shortcuts default 24 (thunar-preferences.c:1234), tree default 16 (thunar-preferences.c:1299). Zoom steps 16/24/32/48/64/96/128/... px (thunar-enum-types.h:162-172).
- Dialog button icons: prefs Close `window-close-symbolic`, Help `help-browser`, both `GTK_ICON_SIZE_BUTTON` (thunar-preferences-dialog.c:272,thunar-preferences-dialog.c:280). Progress pause/resume/stop `media-playback-pause|start|stop-symbolic` (thunar-progress-view.c:248,thunar-progress-view.c:255,thunar-progress-view.c:262). Mixed: non-symbolic `help-browser`, `stock_folder-copy` (thunar-dialogs.c:869).

## Dialogs
- Preferences: `XfceTitledDialog` (thunar-preferences-dialog.c:67), non-resizable (thunar-preferences-dialog.c:267), title "Thunar Preferences" (thunar-preferences-dialog.c:268), no subtitle (no `xfce_titled_dialog_set_subtitle` in file; grep). Buttons: Close (RESPONSE_CLOSE, thunar-preferences-dialog.c:274) then Help (thunar-preferences-dialog.c:282), both with explicit images. Content: `xfce_notebook_new` (thunar-preferences-dialog.c:285) with 5 top-level tabs: Display (thunar-preferences-dialog.c:294), Side Pane (thunar-preferences-dialog.c:655), Behavior (thunar-preferences-dialog.c:982), Advanced (thunar-preferences-dialog.c:1246), Shortcuts (thunar-preferences-dialog.c:1585); each tab = vbox of titled frames (e.g. Display > Window Settings, View Settings, Thumbnails, Icon View, Date).
- Properties: plain `GtkDialog` subclass of ThunarAbstractDialog (thunar-properties-dialog.c:214), buttons Help, Close (thunar-properties-dialog.c:343-345), title "Properties" (thunar-properties-dialog.c:1658). Create dialog: Cancel + "C_reate" default OK, OK insensitive until name valid (thunar-dialogs.c:104-117).
- Confirm delete (thunar-application.c:2754-2757): title "Attention", buttons "_Cancel" then `_Delete` or "Move to Trash" (no mnemonic on latter), default response is the destructive YES (thunar-application.c:2759); secondary text "If you delete a file, it is permanently lost." (thunar-application.c:2762). Empty Trash: "Remove all files and folders from the Trash?" + `_Cancel`/`_Empty Trash`, default YES (thunar-application.c:3002, thunar-application.c:3011-3012, default thunar-application.c:3014). Neither uses `destructive-action`.
- Error dialog: `gtk_message_dialog_new` ERROR + `GTK_BUTTONS_CLOSE`, title "Error", primary text ends with "." (thunar-dialogs.c:506-513). Generic question dialog: title "Attention", buttons built per choice (_Yes, Copy _Anyway), Cancel last and made default (thunar-dialogs.c:621,thunar-dialogs.c:704-718).
- Executable-script dialog buttons "Run In _Terminal", "_Execute", "_Open" (thunar-dialogs.c:1345-1355). Untrusted launcher: "_Launch Anyway", "Mark As _Secure And Launch", "_Cancel" default CANCEL (thunar-dialogs.c:1109-1113).
- File choosers: `gtk_file_chooser_dialog_new` x3 (thunar-chooser-dialog.c:899, thunar-renamer-dialog.c:1104, thunar-uca-editor.c:202; grep). Native chooser x0.

## Empty / error states
- No folder-empty placeholder found in views (grep "folder is empty|This" in standard/icon/details view: no match; unverified for GtkIconView internals).
- Trash: shortcuts entry text "Trash is empty" (thunar-shortcuts-model.c:726); trash GtkInfoBar with buttons "Restore Selected Items" (insensitive until selection, thunar-window.c:1290-1291) and "Empty Trash" (thunar-window.c:1292, sensitivity = item count > 0, thunar-window.c:2586).
- Loading: statusbar text "Loading folder content..." (thunar-standard-view.c:2069), "Loading selection information..." (thunar-standard-view.c:2806). Search: optional "Search with Catfish..." button when catfish is in PATH (thunar-window.c:1278).
- Missing gvfs: bold "Missing dependencies" + infobar (thunar-preferences-dialog.c:1562,thunar-preferences-dialog.c:1568); Shortcuts tab without window: "The Shortcuts Editor requires a Thunar window to be present." (thunar-preferences-dialog.c:1612).

## Keyboard shortcuts
Table-driven (`XfceGtkActionEntry`, thunar-window.c:669, thunar-action-manager.c:325). Defaults:
- Tabs/windows: New tab Ctrl+T (thunar-window.c:672), new window Ctrl+N (thunar-window.c:673), close tab Ctrl+W (thunar-window.c:675), close window Ctrl+Q (thunar-window.c:676, note: Ctrl+Q only closes window), close all Ctrl+Shift+W (thunar-window.c:677), next/prev tab Ctrl+PgDn/PgUp (thunar-window.c:745,thunar-window.c:743) plus Ctrl+Tab (thunar-window.c:746).
- View: Ctrl+1/2/3 icon/list/compact (thunar-window.c:715-717), Ctrl+H hidden (thunar-window.c:706), Ctrl+M menubar (thunar-window.c:699), F9 toggle side pane (thunar-window.c:696), Ctrl+B shortcuts / Ctrl+E tree (thunar-window.c:694-695), F3 split (thunar-window.c:688), F4 terminal (thunar-window.c:701), zoom Ctrl+plus/minus/0 plus KP and `equal` aliases (thunar-window.c:708-714), reload Ctrl+R / F5 (thunar-window.c:685-686).
- Nav: Alt+Left/Right/Up/Home (thunar-window.c:738,thunar-window.c:741,thunar-window.c:726,thunar-window.c:721), BackSpace also Back (thunar-window.c:739), Ctrl+L and Alt+D location (thunar-window.c:727-728), Ctrl+F search (thunar-window.c:748), Escape stops search (thunar-window.c:750), F1 help (thunar-window.c:735).
- Files: Ctrl+O open (thunar-action-manager.c:325), Ctrl+Shift+P/O open in tab/window (thunar-action-manager.c:328-329), Ctrl+D add bookmark (thunar-action-manager.c:337), Alt+Return properties (thunar-action-manager.c:339), F2 rename (thunar-action-manager.c:342), Ctrl+Shift+N new folder (thunar-action-manager.c:345), Delete trash (thunar-action-manager.c:351), Shift+Delete permanent (thunar-action-manager.c:354), Ctrl+C/X/V (thunar-action-manager.c:360,thunar-action-manager.c:362,thunar-action-manager.c:356) with Ctrl+Insert/Shift+Insert aliases (thunar-action-manager.c:361,thunar-action-manager.c:357).
- Accel map persisted `Thunar/accels.scm` (thunar-application.c:78); UCA shortcuts handled by hand on key-press (thunar-window.c:1252-1253).

## Settings storage
- Xfconf channel `thunar` (thunar-preferences.c:1693); each GObject property = key `/<name>`; legacy `Thunar/thunarrc` migrated (thunar-preferences.c:1878). Keys: `last-window-width`, `last-window-height`, `last-window-maximized`, `last-separator-position`, `last-toolbar-items`, `last-view`, `misc-use-csd`, `misc-small-toolbar-icons`, `shortcuts-icon-size`.
- Custom actions `Thunar/uca.xml` (thunar-uca-model.c:253).

## Notable disagreements with the written Xfce wiki rules / GNOME-HIG habits
- Preferences follow the wiki closely: notebook border 6, grid col 12 / row 6, indentation margin-start 12 (17 of 17 grids). Deviations: page border 12 matches, but page `spacing 18` (x5, wiki says 6/12) and a separate top margin 6 on each grid.
- Off-scale values in dialogs: 3 (thunar-dialogs.c:122), 4 (thunar-properties-dialog.c:732), 5 (thunar-dialogs.c:863, thunar-window.c:72), 8 (thunar-window.c:5025), 10 (thunar-window.c:1151, thunar-dialogs.c:865), 15 (thunar-window.c:2115), 24 (thunar-preferences-dialog.c:750), 40 (thunar-dialogs.c:1145).
- Destructive confirm makes "_Delete"/"Move to Trash" the default response with no `destructive-action` styling (thunar-application.c:2759): HIG would default to Cancel.
- Delete button label "Move to Trash" has no mnemonic while sibling buttons do (thunar-application.c:2757).
- Dialog titles are generic ("Attention", thunar-dialogs.c:621; "Error", thunar-dialogs.c:513) rather than action-specific.
- Prefs dialog has no subtitle and a Close+Help pair rather than only Close; button order Close then Help is the reverse of properties dialog (Help, Close; thunar-properties-dialog.c:344-345).
- Menus use ASCII "..." not U+2026 (thunar-window.c:682).
