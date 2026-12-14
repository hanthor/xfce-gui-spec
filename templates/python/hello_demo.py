#!/usr/bin/env python3
"""Minimal Xfce-native GTK3 app in Python: menubar + toolbar, Xfconf settings, XfceTitledDialog.

Needs: python3-gobject, GTK 3, and the GObject-introspection typelibs for Xfconf and
Libxfce4ui (Fedora: xfconf libxfce4ui; Debian/Ubuntu: gir1.2-xfconf-0 gir1.2-libxfce4ui-2.0).
"""
import gi

gi.require_version("Gtk", "3.0")
gi.require_version("Gdk", "3.0")  # else PyGObject may auto-load Gdk 4.0 and fail
gi.require_version("Xfconf", "0")
gi.require_version("Libxfce4ui", "2.0")
from gi.repository import Gdk, Gtk, Xfconf, Libxfce4ui  # noqa: E402

import gettext

gettext.textdomain("hello-demo")
_ = gettext.gettext


def bind_bool(channel, prop, widget, widget_prop):
    """Two-way Xfconf <-> GObject property sync.

    Xfconf.property_bind() takes a gpointer for the object, which PyGObject cannot pass
    ("Pointer arguments are restricted to integers..."), so wire it by hand.
    """
    widget.set_property(widget_prop, channel.get_bool(prop, True))
    widget.connect(f"notify::{widget_prop}",
                   lambda w, _p: channel.set_bool(prop, w.get_property(widget_prop)))
    channel.connect(f"property-changed::{prop}",
                    lambda _c, _p, value: widget.set_property(widget_prop, value))


class Hello(Gtk.Window):
    def __init__(self, channel):
        super().__init__(title=_("Hello Demo"))
        self.channel = channel
        self.set_icon_name("org.example.HelloDemo")
        self.set_default_size(channel.get_int("/window/width", 480), channel.get_int("/window/height", 320))
        self.connect("delete-event", self._on_delete)
        self.connect("destroy", Gtk.main_quit)

        accel = Gtk.AccelGroup()
        self.add_accel_group(accel)

        box = Gtk.Box(orientation=Gtk.Orientation.VERTICAL)
        self.add(box)

        menubar = Gtk.MenuBar()
        file_menu = Gtk.Menu()
        quit_item = Gtk.MenuItem.new_with_mnemonic(_("_Quit"))
        quit_item.add_accelerator("activate", accel, Gdk.KEY_q, Gdk.ModifierType.CONTROL_MASK, Gtk.AccelFlags.VISIBLE)
        quit_item.connect("activate", lambda *_: self.close())
        file_menu.append(quit_item)
        file_item = Gtk.MenuItem.new_with_mnemonic(_("_File"))
        file_item.set_submenu(file_menu)
        menubar.append(file_item)
        edit_menu = Gtk.Menu()
        prefs_item = Gtk.MenuItem.new_with_mnemonic(_("Pr_eferences…"))
        prefs_item.connect("activate", lambda *_: self.show_preferences())
        edit_menu.append(prefs_item)
        edit_item = Gtk.MenuItem.new_with_mnemonic(_("_Edit"))
        edit_item.set_submenu(edit_menu)
        menubar.append(edit_item)
        box.pack_start(menubar, False, False, 0)

        self.toolbar = Gtk.Toolbar()
        button = Gtk.ToolButton(icon_name="preferences-system", label=_("Preferences"))
        button.set_tooltip_text(_("Edit the preferences"))
        button.connect("clicked", lambda *_: self.show_preferences())
        self.toolbar.insert(button, 0)
        box.pack_start(self.toolbar, False, False, 0)
        self.toolbar.set_no_show_all(True)  # visibility is owned by the Xfconf binding below
        bind_bool(channel, "/show-toolbar", self.toolbar, "visible")

        box.pack_start(Gtk.Label(label=_("Hello from Xfce")), True, True, 0)
        self.show_all()

    def _on_delete(self, *_args):
        width, height = self.get_size()
        self.channel.set_int("/window/width", width)
        self.channel.set_int("/window/height", height)
        return False

    def show_preferences(self):
        # The C constructors are varargs and not introspectable: construct, then add buttons.
        dialog = Libxfce4ui.TitledDialog(title=_("Preferences"), transient_for=self,
                                         destroy_with_parent=True)
        dialog.add_button(_("_Close"), Gtk.ResponseType.CLOSE)
        dialog.set_subtitle(_("Configure the application"))
        dialog.set_resizable(False)
        grid = Gtk.Grid(border_width=12, row_spacing=6, column_spacing=12)
        check = Gtk.CheckButton.new_with_mnemonic(_("Show the _toolbar"))
        bind_bool(self.channel, "/show-toolbar", check, "active")
        grid.attach(check, 0, 0, 1, 1)
        dialog.get_content_area().pack_start(grid, True, True, 0)
        dialog.show_all()
        dialog.run()
        dialog.destroy()


def main():
    Xfconf.init()
    Hello(Xfconf.Channel.get("hello-demo"))
    Gtk.main()
    Xfconf.shutdown()


if __name__ == "__main__":
    main()
