project(
  'hello-demo',
  'c',
  version: '0.1.0',
  license: 'GPL-2.0-or-later',
  meson_version: '>= 0.56.0',
  default_options: ['c_std=gnu11', 'warning_level=2'],
)

i18n = import('i18n')

# Floor chosen so the template builds on Xfce 4.18 .. 4.20 and master (4.21.x).
# XfceGtkActionEntry and xfce_titled_dialog_new_with_mixed_buttons are 4.16+.
xfce_version = '>= 4.16.0'
gtk = dependency('gtk+-3.0', version: '>= 3.24.0')
libxfce4util = dependency('libxfce4util-1.0', version: xfce_version)
libxfce4ui = dependency('libxfce4ui-2', version: xfce_version)
xfconf = dependency('libxfconf-0', version: xfce_version)

add_project_arguments(
  '-DGETTEXT_PACKAGE="@0@"'.format(meson.project_name()),
  '-DLOCALEDIR="@0@"'.format(get_option('prefix') / get_option('localedir')),
  language: 'c',
)

subdir('src')
subdir('data')
subdir('po')
