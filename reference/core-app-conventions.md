# Core-app house style (measured, 10 core apps)

Evidence: [reference/core-apps/](core-apps/) (one file per app, each fact cited `file:line` at the commits in [sources.md](sources.md); apps: Thunar, xfce4-terminal, Mousepad, Ristretto, xfce4-settings, xfce4-appfinder, xfce4-screenshooter, xfce4-panel + plugins, Whisker menu, xfdesktop). Counts are `grep` counts stated in those files. Confidence: **H** = 4+ apps agree, **M** = 3 apps, **L** = 1-2 apps (do not generalise). Source is static code only: nothing was measured on a running desktop or from screenshots.

## The house style

| # | Convention | Numbers | Apps agreeing | Conf |
|---|-----------|---------|---------------|------|
| 1 | Settings grid: label column, control column | column spacing 12, row spacing 6 | Thunar 17/17 grids (thunar-preferences-dialog.c:310-313), xfce4-terminal `new_section` x21 (terminal-preferences-dialog.c:1755-1758), xfce4-settings (appearance-settings/main.c:2435-2436), Whisker, xfdesktop | H |
| 2 | Group heading = frame, no border, bold label | `GtkFrame` shadow NONE, border 0; body indent margin-start 12, margin-top 6 | Thunar x18, terminal x21, xfce4-settings (37 alignments, left_padding 12), appfinder, Whisker | H |
| 3 | Notebook-style preferences, not a sidebar | notebook border 6, page border 12 | Thunar (thunar-preferences-dialog.c:286), terminal (terminal-preferences-dialog.c:249), xfce4-settings, Whisker (5 tabs), xfdesktop (5 tabs), panel (Mousepad: page border 6) | H |
| 4 | Gap between groups on a page | 18 (page `border-width 12, spacing 18`) | Thunar x5, terminal x7, xfce4-settings x11, Whisker, panel | H |
| 5 | Preferences apply instantly; buttons Help + Close only, no OK/Apply | - | Thunar, xfce4-settings (Display is the one exception with Apply), panel, Whisker, Mousepad (no buttons), xfdesktop | H |
| 6 | No subtitle on preferences dialogs | 0 `set_subtitle` calls in xfce4-settings dialogs and panel plugin dialogs | xfce4-settings, panel, Thunar prefs, Whisker | H |
| 7 | Server-side decorations; header bar never default | `GtkHeaderBar` opt-in or absent | Thunar `misc-use-csd` FALSE, Mousepad `client-side-decorations`, panel 0 files, xfce4-settings, terminal, Ristretto; exception: Whisker countdown dialog forces one (command.cpp:280) | H |
| 8 | Document/utility main window = menubar visible by default | menubar default TRUE | Thunar, terminal, Mousepad, Ristretto | H |
| 9 | Toolbar default | shown in Thunar, Ristretto; **hidden** in terminal (terminal-preferences.c:963) and Mousepad (org.xfce.mousepad.gschema.xml:434) | split 2/2 | L |
| 10 | Main window default size | 640x480 Thunar, Mousepad (state defaults), xfdesktop prefs; 640x500 settings manager; 600x440 Ristretto; 580x422 appfinder; 450x500 Whisker popup; terminal 80x24 characters | restored from saved state in all that persist | M |
| 11 | Toolbar icons | non-symbolic freedesktop names, `GTK_ICON_SIZE_LARGE_TOOLBAR` (Thunar default, Mousepad `small-toolbar`); symbolic only for small chrome (tab close `window-close-symbolic`) | Thunar, Mousepad, Ristretto, terminal | M |
| 12 | Application commands in one action table with accel path | `XfceGtkActionEntry` | Thunar, terminal, (Ristretto, Mousepad use GtkUIManager/GAction) | M |
| 13 | Terminal-hosting apps use Ctrl+Shift for own commands | Ctrl+Shift+T/N/W/Q/C/V/F/S; zoom and tab-switch stay plain Ctrl | terminal only (Thunar uses plain Ctrl) | L (code only) |
| 14 | CSS classes `suggested-action`, `destructive-action`, `dim-label` essentially unused | Thunar `suggested-action` x1; all others 0 | Thunar, Ristretto, xfce4-settings | M |

**One rule for `destructive-action` (resolves the earlier conflict with `skills/xfce-look-and-feel`):** the core apps do not use it, so a finding against *a core app or a patch to one* is never "missing destructive-action". A **new app MAY use it** on the confirming button of an irreversible action, because the theme the Xfce default ships supports it (verified 2026-12-14: `greybird-gtk-theme 3.23.3` `gtk-3.0/gtk.css` has 22 `destructive-action` rules; Adwaita defines it too) and it adds a second cue beyond the label. Never rely on it alone: the button must still be named for the action ("_Delete", not "OK") and the safe choice must be the default, and on a theme that does not define the class the button is merely plain, so nothing breaks. `scripts/lint-app.sh` neither requires nor flags it.
| 15 | Secondary text via Pango markup, not theme class | `<span alpha="70%">` (appfinder), bold `weight` spans (settings 31, screenshooter 7) | appfinder, settings, screenshooter, terminal | M |
| 16 | Panel icon size | auto from `size/nrows`: <20 -> 12, <28 -> 16, <36 -> 24, <42 -> 32, else width-4 (xfce-panel-plugin.c:2118-2127); default panel 26 px with 16 px icons | panel + plugins | M |
| 17 | Popup menus (Whisker) | 6 px everywhere, 6 px resize ring, icons 32 launcher / 24 category | Whisker, appfinder (border 6, spacing 6) | M |
| 18 | Window/dialog icons in dialogs | `GTK_ICON_SIZE_DIALOG` for the message icon, `GTK_ICON_SIZE_MENU` for tab close | Thunar, terminal, Ristretto | M |
| 19 | Settings storage | Xfconf channel = app name (Thunar, Ristretto, panel, xfdesktop); GSettings keyfile only in Mousepad; rc file in screenshooter | - | H (Xfconf) |

Off-scale values really present in core apps: 3 (Thunar x9, Mousepad, settings, xfdesktop), 4, 5, 8, 10 (Thunar x15, screenshooter x3), 15, 24, 25, 40, 100 (screenshooter grid). The lint allow-list now includes 3; 10 is Thunar plus screenshooter only, so it still warns.

## HIG vs practice (where the apps disagree with the written rules)

| Written rule | Source | What the core apps do |
|--------------|--------|-----------------------|
| vbox spacing 6 inside dialogs | wiki `style/dialog-spacing` | page-level spacing is 18 in 5 of 5 apps that have notebook pages; 6 is used inside groups |
| Indent: padding-bottom 6, left 12 | same | top 6 instead of bottom 6 in xfce4-settings (25 uses) and in `new_section`; bottom 6 in screenshooter |
| hbox spacing 12 | same | appfinder and Whisker popups use 6; Mousepad dialogs 8 |
| Panel plugin container border 1px (<26) / 2px | wiki `dev/hig/panel-plugins` | not implemented in xfce4-panel or Whisker: panel CSS gives every plugin button `padding: 1px` and min 16x16 (xfce-panel-convenience.c:67); default panel size is 26 |
| Plugin label padding 2px | same | 2 px only in the applications-menu box |
| Utility windows: apply instantly (no OK/Apply) | wiki `dev/hig/general` | followed, except xfce4-settings Display (explicit Apply plus 10 s revert) and screenshooter (OK/Cancel wizard) |
| Destructive actions: safe default | GNOME HIG 2.0 (wiki defers to it) | Thunar delete and terminal close-confirm default to the destructive button; no `destructive-action` styling anywhere (rule for new apps: see the note under row 14) |
| Dialog titles describe the action | GNOME HIG | Thunar "Attention"/"Error"; Mousepad "Save Changes" for a reload |
| Hard-coded colours never | `tokens/icons.md` palette note | Mousepad root warning `#b4254b`/`#fefefe` (mousepad-window.c:1175), Ristretto thumbnail bar `#c1d2ee`/`#316ac5`, xfdesktop label plate (opt-in) |
| Stock icon names removed from GTK 3 | GTK | `gtk-cancel`/`gtk-ok`/`gtk-apply` still used by terminal, Ristretto and others (lint treats `GTK_STOCK` as a finding, not these strings) |

## Least certain
Defaults taken from saved-state code paths (Ristretto 600x440 vs 600x400 conflict, settings.c:173-174 vs :235), runtime effect of hidden xfdesktop rows, GTK_ICON_SIZE pixel values (theme-dependent), and everything that depends on the user's theme or Xfconf defaults at install time.
