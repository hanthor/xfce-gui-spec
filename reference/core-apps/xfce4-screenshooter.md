# Core app: Screenshot (xfce4-screenshooter)
> **Repo**: gitlab.xfce.org/apps/xfce4-screenshooter · **Commit**: `c314228` · **Version at commit**: 1.11.4-dev (meson.build:4) · App id / icon: `Icon=org.xfce.screenshooter` (src/xfce4-screenshooter.desktop.in:5), appdata id `org.xfce.screenshooter` (src/xfce4-screenshooter.appdata.xml.in:7); panel plugin desktop shares the icon (panel-plugin/screenshooter.desktop.in:5 via `Icon=`)
Paths relative to clone root (lib/ files are `lib/screenshooter-*.c`, plugin is `panel-plugin/screenshooter-plugin.c`); all UI is code-built (no .glade/.ui files in the repo). Dialog code: `lib/screenshooter-dialogs.c`.

## Window
- No persistent main window. Flow: CLI parse -> if no region/action flags, `screenshooter_region_dialog_show` (main.c:327) -> capture -> action dialog (`screenshooter_actions_dialog_new`, screenshooter-actions.c:50) -> optional file chooser. "Back" in the action dialog returns to the region dialog (screenshooter-actions.c:71-76).
- All three dialogs are `XfceTitledDialog` titled "Screenshot" (screenshooter-dialogs.c:878, screenshooter-dialogs.c:887, screenshooter-dialogs.c:1129), never call `set_subtitle` (grep over all sources: 0 hits), non-resizable (`set_resizable FALSE`, screenshooter-dialogs.c:897, screenshooter-dialogs.c:1138), centered (screenshooter-dialogs.c:896, screenshooter-dialogs.c:1137), icon `org.xfce.screenshooter` (screenshooter-dialogs.c:899, screenshooter-dialogs.c:1140), outer `border_width 0` (screenshooter-dialogs.c:898, screenshooter-dialogs.c:1139), default response OK (screenshooter-dialogs.c:900, screenshooter-dialogs.c:1141). No saved size/position.
- Region dialog button sets: standalone = Help, Preferences, Cancel, OK (screenshooter-dialogs.c:887-892); panel-plugin mode = Preferences, Help, Close (screenshooter-dialogs.c:878-882). Actions dialog = Help, Back, Cancel, OK (screenshooter-dialogs.c:1129-1134). Preferences dialog = modal, only Close, default width 380 / height -1 (screenshooter-dialogs.c:1484-1490), default response Close (screenshooter-dialogs.c:1493).
- Region dialog body: a two-column `GtkGrid` (column spacing 100) - left "Region to capture" (radio group) + options checkboxes, right "Delay before capturing" (screenshooter-dialogs.c:914-915, screenshooter-dialogs.c:919-1076). Actions dialog body: grid column spacing 20: left "Action", right "Preview" 200x125 thumbnail (screenshooter-dialogs.c:1156, screenshooter-dialogs.c:1160-1311, THUMB_X_SIZE/Y_SIZE at screenshooter-dialogs.c:36-37).
- Title format: constant "Screenshot" (the temp-transfer dialog is titled "Transfer", screenshooter-dialogs.c:617).
- Panel plugin (brief): single-row button, `xfce_panel_plugin_set_small (TRUE)` (screenshooter-plugin.c:371), size request `size / nrows` square (screenshooter-plugin.c:116,screenshooter-plugin.c:119), image pixel size = panel icon size (screenshooter-plugin.c:121-122), icon `org.xfce.screenshooter` (screenshooter-plugin.c:38), scroll wheel on the button cycles region mode with tooltip updates (screenshooter-plugin.c:169-201,screenshooter-plugin.c:311-329).

## Layout metrics
| Where | Value | Cite |
|---|---|---|
| Region/Actions/Prefs content wrapper | vbox spacing 10, border 12, margin-top 6, margin-start 12, margin-end 12, margin-bottom 0 | screenshooter-dialogs.c:903-910, screenshooter-dialogs.c:1144-1151, screenshooter-dialogs.c:1496-1503 (one wrapper per dialog, x3) |
| Section box (label + indented body) | vbox spacing 6 | screenshooter-dialogs.c:919, screenshooter-dialogs.c:1055, screenshooter-dialogs.c:1160, screenshooter-dialogs.c:1309 |
| Section body indent | `margin_start 12`, `margin_bottom 6`, margin_top 0, border 0 (x4 boxes; `grep -c 'gtk_widget_set_margin_start (.*, 12)'` = 9 in file incl. wrappers) | screenshooter-dialogs.c:932-941, screenshooter-dialogs.c:1008-1017, screenshooter-dialogs.c:1068-1076, screenshooter-dialogs.c:1163-1166 |
| Radio/check list inside body | spacing 6 (vertical) | screenshooter-dialogs.c:932-933, screenshooter-dialogs.c:1008-1009 |
| Delay spinner row | hbox spacing 4: spin 0..60 step 1 + "seconds" label | screenshooter-dialogs.c:1079-1088 |
| Actions inner grid | row 6, col 6, border 0 | screenshooter-dialogs.c:1182-1184 |
| Sub-option indent ("Show in Folder") | `margin_start 25` | screenshooter-dialogs.c:1199 |
| Preferences intro grid | margin 6/0/12/12, row 6, col 6 | screenshooter-dialogs.c:1517-1525; edit grid same margins screenshooter-dialogs.c:1589-1598 |
| Preferences list | `GtkFrame` margin-top 6; scrolled min content height 200; vertical icon toolbar (small-toolbar size) | screenshooter-dialogs.c:1538-1539, screenshooter-dialogs.c:1549, screenshooter-dialogs.c:1569 |
| Transfer dialog | border 20, content spacing 12, non-resizable, not deletable | screenshooter-dialogs.c:631-635 |
| Grid column gaps | 100 (region dialog), 20 (actions dialog) | screenshooter-dialogs.c:915, screenshooter-dialogs.c:1156 |
- Rubber-band size tooltip window: popup 100x50 (screenshooter-select-x11.c:314-315), label margin 6/6 (screenshooter-select-x11.c:328-329).

## Typography & colour
- Every section heading is Pango markup `<span weight="bold" stretch="semiexpanded">...</span>` (7 occurrences: screenshooter-dialogs.c:638, screenshooter-dialogs.c:925, screenshooter-dialogs.c:1001, screenshooter-dialogs.c:1061, screenshooter-dialogs.c:1172, screenshooter-dialogs.c:1316, screenshooter-dialogs.c:1509; counted with `grep -c 'weight=\\"bold\\" stretch=\\"semiexpanded\\"'`). Headings are plain labels, halign START, valign START/CENTER; no frames, no `dim-label`, no `title` class.
- Error text uses `<b>` markup in a message dialog (screenshooter-utils.c:360, screenshooter-utils.c:442). Help text via tooltips, not secondary labels.
- Preferences intro is a plain `GtkLabel` with a link (`<a href=...>documentation</a>`) beside an info icon (screenshooter-dialogs.c:1527-1534).
- Hard-coded colours only in the capture overlay: dim layer black alpha 0.4 (`BACKGROUND_TRANSPARENCY`, screenshooter-select-x11.c:31, screenshooter-select-x11.c:169, screenshooter-select-x11.c:192), selection fill white alpha 0.1 (screenshooter-select-x11.c:184), size label CSS `label { font-family: monospace; color: #fff; text-shadow: 1px 1px 0px black; }` (screenshooter-select-x11.c:333-334), drawn with RGBA visual (screenshooter-select-x11.c:322). Wayland overlay repeats (screenshooter-select-wayland.c:162, screenshooter-select-wayland.c:193, screenshooter-select-wayland.c:239, screenshooter-select-wayland.c:243).

## Icons
- Button icons via `xfce_titled_dialog_new_with_mixed_buttons`: Help = `help-browser-symbolic` (screenshooter-dialogs.c:881, screenshooter-dialogs.c:889, screenshooter-dialogs.c:1131), Close = `window-close-symbolic` (screenshooter-dialogs.c:882) - but Preferences/Cancel/OK/Back/Close(prefs) pass `""` i.e. no icon (screenshooter-dialogs.c:880, screenshooter-dialogs.c:890-892, screenshooter-dialogs.c:1132-1134, screenshooter-dialogs.c:1486). Result: only Help (and plugin Close) carry icons.
- Preferences toolbar `list-add-symbolic` / `list-remove-symbolic` at `GTK_ICON_SIZE_SMALL_TOOLBAR` (screenshooter-dialogs.c:1569-1580); info icon `dialog-information` (non-symbolic) at `GTK_ICON_SIZE_DND` (screenshooter-dialogs.c:1527). Window icons: `org.xfce.screenshooter`, transfer dialog `document-save-symbolic` (screenshooter-dialogs.c:634), error dialog `dialog-error-symbolic` (screenshooter-utils.c:441). Transfer cancel uses legacy stock name `"gtk-cancel"` (screenshooter-dialogs.c:620; file chooser screenshooter-dialogs.c:1394).
- "Open with:" combobox: application icons loaded at `ICON_SIZE 16` (screenshooter-dialogs.c:35, screenshooter-dialogs.c:309, screenshooter-dialogs.c:316); fallback icon name `exec` (screenshooter-dialogs.c:316).
- Empty-state icons: none.

## Dialogs
- Structure: no notebook/sidebar; each dialog = bold heading + indented body, two columns. Region dialog: radios "Entire screen" / "Active window" / "Select a region" (screenshooter-dialogs.c:947, screenshooter-dialogs.c:961, screenshooter-dialogs.c:984), checks "Capture the mouse pointer" / "Capture the window border" (screenshooter-dialogs.c:1021, screenshooter-dialogs.c:1032), delay spinner. Actions dialog: radios "Save", "Copy to the clipboard", "Open with:" (+ app combobox), "Custom Action:" (+ combobox) (screenshooter-dialogs.c:1187, screenshooter-dialogs.c:1216, screenshooter-dialogs.c:1232, screenshooter-dialogs.c:1273), sub-check "Show in Folder" (screenshooter-dialogs.c:1197).
- Explanations are tooltips, long (e.g. region tooltip with drag/Ctrl instructions screenshooter-dialogs.c:987-991; border tooltip screenshooter-dialogs.c:1037-1038).
- Enter on a radio activates the dialog default via `cb_radiobutton_activate` (function screenshooter-dialogs.c:156-159, handlers screenshooter-dialogs.c:956, screenshooter-dialogs.c:968, screenshooter-dialogs.c:995). Focus starts on the radio of the saved region (screenshooter-dialogs.c:1099-1105).
- Response handling: OK destroys and captures; Help stops emission and opens docs; Preferences runs modal prefs on top; anything else cancels (screenshooter-dialogs.c:734-756).
- Preferences dialog: single "Custom Actions" heading + info text + frame with list/toolbar + edit grid with "Name", "Command" rows and a placeholder hint "Use %f as a placeholder for location of the screenshot captured" (screenshooter-dialogs.c:1509, screenshooter-dialogs.c:1601, screenshooter-dialogs.c:1611, screenshooter-dialogs.c:1619). Label text has no colons or mnemonics here, unlike the other dialogs ("Open with:", "Custom Action:").
- Save: native `GtkFileChooserDialog` "Save screenshot as...", default response ACCEPT, overwrite confirmation on, extra widget = format combo, thumbnail preview via libxfce4ui helper (screenshooter-dialogs.c:1391; overwrite confirm screenshooter-dialogs.c:1401; default response screenshooter-dialogs.c:1404; format combo screenshooter-dialogs.c:1416-1418; thumbnail preview screenshooter-dialogs.c:1422, screenshooter-dialogs.c:1424).
- Transfer dialog (remote saves): label + URI + progress bar, Cancel only, `gtk_dialog_new_with_buttons` (screenshooter-dialogs.c:617-664).

## Empty / error states
- All runtime errors go through `screenshooter_error` : always stderr `Error: ...`; in interactive mode additionally a modal `GtkMessageDialog` (type ERROR, OK only), title "Error", markup message (screenshooter-utils.c:413-446; interactive set at main.c:316, main.c:325). Non-interactive exit code non-zero (main.c:347).
- Wayland degradation: "Active window" radio insensitive with tooltip "Not supported in Wayland" (screenshooter-dialogs.c:972-973), border checkbox forced off + insensitive (screenshooter-dialogs.c:1046-1052), and runtime error "The selected mode is not supported in Wayland" (screenshooter-capture-wayland.c:837); compositor errors e.g. "Compositor does not support zwlr_layer_shell_v1" (screenshooter-select-wayland.c:426).
- Custom action problems: warning "Invalid custom action selected" / "Unable to execute the custom action" (screenshooter-custom-actions.c:212); launch failure "The application could not be launched." (screenshooter-utils.c:360).
- Clipboard radio only exists if clipboard persistence is supported (screenshooter-dialogs.c:1208-1210).
- Empty custom-action list: no placeholder text (unverified beyond absence of strings in screenshooter-dialogs.c:1536-1625).

## Keyboard shortcuts
- F1 opens help on region, action and plugin dialogs (screenshooter-utils.c:574; wired screenshooter-dialogs.c:861, screenshooter-actions.c:56, screenshooter-plugin.c:303). No accelerator group; mnemonics: _Preferences, _Help, _Close, _Cancel, _OK, _Back (screenshooter-dialogs.c:880-892, screenshooter-dialogs.c:1131-1134).
- Overlay: Escape cancels region selection (screenshooter-select-x11.c:109-113; screenshooter-select-wayland.c:120); holding Ctrl while dragging moves the rectangle (screenshooter-select-x11.c:116-118; tooltip text screenshooter-dialogs.c:991).
- CLI flags: `-c` clipboard, `-d` delay, `-f` fullscreen, `-m` mouse, `--no-border`, `-o` open with (main.c:43-112).

## Settings storage
- No Xfconf for options: plain rc file `xfce4/xfce4-screenshooter` under XDG config (main.c:248). Keys and defaults: `delay` 0, `region` FULLSCREEN, `action` SAVE, `show_mouse` 1, `show_border` 1, `timestamp` TRUE, `show_in_folder` FALSE, `app` "none", last extension "png" (screenshooter-utils.c:166-178 defaults, screenshooter-utils.c:190-196 reads).
- Custom actions in Xfconf channel `xfce4-screenshooter`: `/actions/actions` (max id), `/actions/action-N/{name,command}` (screenshooter-custom-actions.c:86-87, screenshooter-custom-actions.c:103-104, screenshooter-custom-actions.c:151-165).

## Notable disagreements with the written Xfce wiki rules / GNOME-HIG habits
- Metrics deviate from wiki: wrapper border 12 + margin 12/12/6 on top = effectively 24 px left/right (screenshooter-dialogs.c:906-910), vbox spacing 10 (not 6/12), column gaps 100 and 20 (not 12), indent 12 left / 6 BOTTOM (matches wiki's "6 bottom" unlike xfce4-settings which uses top), sub-option indent 25.
- Headings are Pango bold+semiexpanded spans (an unusual `stretch`), not frame labels.
- Standalone dialog uses OK/Cancel with Help and Preferences leading, mixing buttons without icons - icons only on Help/Close; HIG would drop all or use none.
- Info-only explanations live in tooltips (hidden), not visible hint labels.
- Uses one dialog chain (Region -> Action -> file chooser) instead of a main window or portal-style overlay; errors always modal.
