# Desktop-level default shortcuts (what apps must not steal)

Source: the default Xfconf channel `xfce4-keyboard-shortcuts`, shipped in libxfce4ui `cf31155`
(`libxfce4ui/libxfce4kbd-private/xfce4-keyboard-shortcuts.xml`). Provider `commands` runs a command; provider `xfwm4` names a window-manager action.
These are defaults only: users rebind them in Settings > Keyboard. Wayland (xfwl4) parity is unverified.

| Keys | Action | Line |
|------|--------|------|
| `<Alt>F1` | `xfce4-popup-applicationsmenu` (Whisker/Applications menu) | xfce4-keyboard-shortcuts.xml:6 |
| `<Alt>F2` / `<Alt>F3` / `<Super>r` | `xfce4-appfinder --collapsed` / `xfce4-appfinder` / `xfce4-appfinder -c` | xfce4-keyboard-shortcuts.xml:7,10,29 |
| `<Primary><Alt>Delete`, `<Super>l` | `xfce4-session-logout`, `xflock4` | xfce4-keyboard-shortcuts.xml:13,14 |
| `<Primary><Alt>t` | `xfce-open --launch TerminalEmulator` | xfce4-keyboard-shortcuts.xml:15 |
| `<Primary>Escape` | `xfdesktop --menu` | xfce4-keyboard-shortcuts.xml:18 |
| `Print`, `<Alt>Print`, `<Shift>Print` | `xfce4-screenshooter` (whole screen dialog), `-w` window, `-r` region | xfce4-keyboard-shortcuts.xml:22-24 |
| `<Super>e` | `thunar` | xfce4-keyboard-shortcuts.xml:25 |
| `<Primary><Shift>Escape` | `xfce4-taskmanager` | xfce4-keyboard-shortcuts.xml:28 |
| `<Alt><Super>s` | `orca` | xfce4-keyboard-shortcuts.xml:32 |
| `<Alt>Tab`, `<Super>Tab` | `cycle_windows_key`, `switch_window_key` | xfce4-keyboard-shortcuts.xml:43,76 |
| `<Alt>F4`, `<Alt>F6`, `<Alt>F7`, `<Alt>F8` | `close_window_key`, `stick_window_key`, `move_window_key`, `resize_window_key` | xfce4-keyboard-shortcuts.xml:49-52 |
| `<Alt>F9`, `<Alt>F10`, `<Alt>F11`, `<Alt>F12` | `hide_window_key`, `maximize_window_key`, `fullscreen_key`, `above_key` | xfce4-keyboard-shortcuts.xml:53-56 |
| `<Alt>space` | `popup_menu_key` (window menu) | xfce4-keyboard-shortcuts.xml:71 |
| `<Super>d` | `show_desktop_key` | xfce4-keyboard-shortcuts.xml:74 |
| `<Primary>F1` ... `<Primary>F12` | `workspace_1_key` ... `workspace_12_key` | xfce4-keyboard-shortcuts.xml:77 |
| `<Super>KP_*` | `tile_*_key` (numpad tiling) | xfce4-keyboard-shortcuts.xml:89 |

Consequences for apps: do not bind `<Alt>F1`-`<Alt>F12`, `<Alt>Tab`, `<Alt>space`, `<Super>`+letter, `Ctrl+Alt+arrows/Delete/t/f`, `Ctrl+F1..F12` as application accelerators (the window manager grabs them first). `Ctrl+Shift+Escape` and `Print` are taken by session commands.
