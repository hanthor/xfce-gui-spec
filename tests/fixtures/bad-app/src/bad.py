# Deliberately wrong Python: every line below should trip a lint rule.
import gettext
import gi
gi.require_version("Gtk", "3.0")
from gi.repository import Gtk, Gdk

_ = gettext.gettext

SONAR = (0x2E / 255, 0xC4 / 255, 0xB6 / 255)
ACCENT = "#2EC4B6"
WARN_COLOR = (0.9, 0.2, 0.1)


def build(cr):
    box = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=8, margin=10)
    box.set_border_width(5)
    box.set_margin_top(10)
    box.pack_start(Gtk.Label(label="Hardcoded untranslated"), False, False, 4)
    btn = Gtk.Button(label="Back")
    btn.set_tooltip_text("Go to the previous page")
    btn.override_color(Gtk.StateFlags.NORMAL, Gdk.RGBA(1, 0, 0, 1))
    btn.modify_font(None)
    cr.set_source_rgb(0.1, 0.2, 0.3)
    return box


def icons(entry, shown):
    entry.set_icon_from_icon_name(
        Gtk.EntryIconPosition.SECONDARY,
        "view-conceal-symbolic" if shown else "view-reveal-symbolic")
    return Gtk.Image.new_from_icon_name("docment-save", Gtk.IconSize.MENU)
