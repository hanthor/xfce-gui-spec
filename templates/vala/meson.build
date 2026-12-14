project('hello-demo-vala', ['c', 'vala'], version: '0.1.0', license: 'GPL-2.0-or-later', meson_version: '>= 0.56.0')

xfce_version = '>= 4.16.0'
deps = [
  dependency('glib-2.0'),
  dependency('gobject-2.0'),
  dependency('gtk+-3.0', version: '>= 3.24.0'),
  dependency('libxfce4util-1.0', version: xfce_version),
  dependency('libxfce4ui-2', version: xfce_version),   # ships libxfce4ui-2.vapi (namespace Xfce)
  dependency('libxfconf-0', version: xfce_version),    # ships libxfconf-0.vapi (namespace Xfconf)
]

add_project_arguments('-DGETTEXT_PACKAGE="hello-demo"', language: 'c')   # Vala's _() pulls in glib/gi18n-lib.h

executable('hello-demo-vala', 'main.vala', dependencies: deps, install: true)
