plugin_install_subdir = 'xfce4' / 'panel' / 'plugins'

shared_module(
  'hello',                              # must match X-XFCE-Module in the .desktop file
  'hello.c',
  gnu_symbol_visibility: 'hidden',      # XFCE_PANEL_PLUGIN_REGISTER exports the entry point itself
  dependencies: [gtk, libxfce4util, libxfce4ui, libxfce4panel, xfconf],
  install: true,
  install_dir: get_option('prefix') / get_option('libdir') / plugin_install_subdir,
)

i18n.merge_file(
  input: 'hello.desktop.in',
  output: 'hello.desktop',
  po_dir: meson.project_source_root() / 'po',
  type: 'desktop',
  install: true,
  install_dir: get_option('prefix') / get_option('datadir') / plugin_install_subdir,
)
