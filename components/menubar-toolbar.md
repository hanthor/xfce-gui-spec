# Traditional window: menubar + toolbar + statusbar

The dominant Xfce main-window structure (Thunar, xfce4-terminal, Parole,
Mousepad, Ristretto, Task Manager all have a menubar; most have a toolbar).

```
GtkWindow (server-side decorations, set by xfwm4/compositor)
└── GtkBox/GtkGrid (vertical)
    ├── GtkMenuBar          File  Edit  View  [Go/Terminal/Tabs]  Help
    ├── GtkToolbar          (optional; Thunar: location bar toolbar)
    ├── content             GtkPaned / GtkNotebook / app widget
    └── GtkStatusbar        (optional)
```

- Thunar: `gtk_grid_attach (grid, menubar, 0,0,1,1); ... location_toolbar 0,1` (thunar-window.c:1237-1238); menubar hideable, state in Xfconf `last-menubar-visible`, toggle `<Primary>m` (thunar-window.c:1062, action table).
- Terminal: menubar+toolbar both user-hideable (`misc-menubar-default`, `misc-toolbar-default`), terminal-window.c:1112,1121.
- Parole: `GtkMenuBar` in `parole.ui:56`; Mousepad defines menus as GMenuModel XML (`resources/gtk/menus.ui:16`) and builds the bar with `gtk_menu_bar_new_from_model` (mousepad-window.c:1087).
- Standard menus: `_File`, `_Edit`, `_View`, `_Help` (+ app-specific). Window title: document name; `*` prefix for unsaved (wiki `dev/hig/general`).
- Tabs: `GtkNotebook` (Thunar uses `XfceNotebook`, a libxfce4ui subclass: `xfce-notebook.h`). New tab `<Primary>t`, close tab `<Primary>w`, new window `<Primary>n`, quit `<Primary>q`.
- Window geometry and menubar/statusbar visibility are persisted (Xfconf or GSettings); see `tokens/sizing.md`.

Use `GtkMenuBar`+`GtkToolbar`, not `GtkHeaderBar`, unless you implement the opt-in described in [header-bar-csd](header-bar-csd.md).
