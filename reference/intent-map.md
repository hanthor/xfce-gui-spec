# Intent map: "how do I ... in Xfce?"

| Intent | Read | Real example (file:line at commit in `sources.md`) |
|--------|------|-----------------------------------------------|
| Persist window size | `tokens/sizing.md` | ristretto `src/settings.c:189-190`; taskmanager `src/settings.h:24-26` |
| Persist a boolean pref and show it live | `components/xfconf-binding.md` | taskmanager `settings.c:168-181`; pulseaudio `pulseaudio-config.c:1057` |
| Settings dialog | `skills/preferences-dialog/SKILL.md` | thunar `thunar-preferences-dialog.c:266-296`; terminal `terminal-preferences-dialog.c:225-262` |
| Settings dialog from Glade | `components/settings-dialog.md` | xfce4-settings `appearance-dialog.glade:110`; taskmanager `settings-dialog.ui:47` |
| Menu + toolbar + accelerators from one table | `components/action-entry.md` | thunar `thunar-window.c:669`; terminal `terminal-window.c:395` |
| Rebindable shortcuts | `skills/keyboard-accelerators/SKILL.md` | thunar `thunar-application.c:850-873`; mousepad shortcuts plugin `shortcuts-plugin.c:485` |
| Optional header bar | `components/header-bar-csd.md` | thunar `thunar-window.c:1229`; mousepad `mousepad-util.c:454` |
| Respect "dialogs use header bar" | `components/header-bar-csd.md` | parole `parole-mediachooser.c:259` |
| Declarative menus | `components/menubar-toolbar.md` | mousepad `mousepad-window.c:1087`, `resources/gtk/menus.ui:16` |
| Tabs | `components/menubar-toolbar.md` | thunar `XfceNotebook` (`thunar-preferences-dialog.c:285`), mousepad notebook |
| Panel plugin skeleton | `skills/panel-plugin/SKILL.md` | sample plugin `sample.c:44`; pulseaudio `pulseaudio-plugin.c:138` |
| Panel popup window | `components/panel-plugin.md` | whiskermenu `window.cpp:70-88`, `plugin.cpp:245` |
| Context-menu extension for Thunar | `skills/thunar-extension/SKILL.md` | archive plugin `tap-provider.c:419` |
| Spawn a program | `components/spawn.md` | libxfce4ui `xfce-spawn.h:56` |
| Open help | `components/message-dialogs.md` | appearance `main.c:2763` |
| Settings migration rc -> Xfconf | `skills/settings-storage/SKILL.md` | whiskermenu `plugin.cpp:68-81`; thunar `thunar-preferences.c:1862-1885` |
| X11/Wayland backend split | `skills/wayland-x11/SKILL.md` | screenshooter `screenshooter-capture.c:42`; settings `xfsettingsd/displays-{x11,wayland}.c` |
| Single instance / app class | - | thunar `thunar-application.c:292` (GtkApplication); terminal `terminal-gdbus.c` |
| Flatpak an Xfce app | `skills/packaging/SKILL.md` | flathub `org.xfce.mousepad` manifest |
| Translations | `skills/i18n/SKILL.md` | `po/LINGUAS` header in any Xfce repo |
