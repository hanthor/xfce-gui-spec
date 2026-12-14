# Audit: xfce4-taskmanager

> **Repo**: gitlab.xfce.org/apps/xfce4-taskmanager · **Commit**: `67dc1fd` (2026-12-12) · **Language**: C · **Version at commit**: 1.6.0-dev
> **Audited**: 2026-12-14 · **UI**: 2 GtkBuilder files (`process-window.ui`, `settings-dialog.ui`)

## Window architecture

```
GtkWindow "process-window" (process-window.ui:5)
├── GtkToolbar "filter-searchbar" (:16) with GtkSearchEntry (:61)
├── GtkInfoBar "root-warning-box" (:84)
├── GtkPaned "mainview-vpaned" (:152): process tree view | graphs/legend
└── statusbar (process-statusbar.c)
```
A tray `GtkStatusIcon` is optional (main.c:80).

## Key patterns

### Declarative UI with Xfce widgets in GtkBuilder
- **Where**: `settings-dialog.ui:47` (`<object class="XfceTitledDialog" id="settings-dialog">`), title `:49`, `GtkCheckButton` rows (`:138,152`).

### Settings object bound to Xfconf, key names as macros
- **Where**: `settings.h:22-31` (`/show-status-icon`, `/prompt-terminate-task`, `/window-width`, `/interface/show-filter`, `/interface/show-legend`), binds `settings.c:168-181`, init order `main.c:256-269` (`xfconf_init` then `xtm_settings_bind_xfconf`).

### Dialog behaviour
- Settings dialog is run modally with `gtk_dialog_run` and closes on `GTK_RESPONSE_CLOSE` (`settings-dialog.c:165-167,246`), no Apply: matches the instant-apply rule.

### X11 awareness without Xlib
- `GDK_IS_X11_DISPLAY` guards in `task-manager.c:81`, `process-window.c:349`, `settings-dialog.c:183,201` (window picking features only on X11).

## Vitals

| Property | Value |
|----------|-------|
| Toolkit | gtk+-3.0, libxfce4ui, xfconf |
| Settings store | Xfconf `xfce4-taskmanager` |
| Chrome | toolbar-as-filter-bar, no menubar, infobar, paned |
| Wayland / X11 | 5 guards, 0 raw X11 calls |
| Spacing | glade `spacing 6` x6, `margin_left 12`, `border_width 12`, `spacing 18` |
| Platforms | linux/bsd/darwin/solaris backends (`task-manager-*.c`) |

## Novel findings

- Uses `GtkToolbar` as a search/filter bar and `GtkInfoBar` for the "running as root" warning: classic GTK3 patterns, no custom widgets.
- Still uses `GtkStatusIcon` (`main.c:62,70,80`); on Wayland panels the legacy status icon is unreliable (the panel offers StatusNotifier through systray; not tested here).
- `<property name="margin_left">` (deprecated spelling for `margin_start`) appears in the .ui files.

## Integration checklist

- [x] Dialog pattern, Xfconf macros pattern
