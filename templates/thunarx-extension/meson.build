project(
  'thunar-hello-plugin',
  'c',
  version: '0.1.0',
  license: 'GPL-2.0-or-later',
  meson_version: '>= 0.56.0',
  default_options: ['c_std=gnu11', 'warning_level=2'],
)

gtk = dependency('gtk+-3.0', version: '>= 3.24.0')
libxfce4util = dependency('libxfce4util-1.0', version: '>= 4.16.0')
thunarx = dependency('thunarx-3', version: '>= 4.16.0')

add_project_arguments(
  '-DGETTEXT_PACKAGE="@0@"'.format(meson.project_name()),
  '-DPACKAGE_LOCALE_DIR="@0@"'.format(get_option('prefix') / get_option('localedir')),
  language: 'c',
)

shared_module(
  'thunar-hello-plugin',
  'hello-plugin.c',
  gnu_symbol_visibility: 'hidden',
  dependencies: [gtk, libxfce4util, thunarx],
  name_prefix: '',                                   # file must be thunar-hello-plugin.so
  install: true,
  install_dir: get_option('prefix') / get_option('libdir') / 'thunarx-3',
)
