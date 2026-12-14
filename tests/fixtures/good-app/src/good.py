# Correct Python: theme colours, scale spacing, translated strings.
import gettext
import gi
gi.require_version("Gtk", "3.0")
from gi.repository import Gtk

gettext.bindtextdomain("hello-demo")
gettext.textdomain("hello-demo")
_ = gettext.gettext


def draw(widget, cr):
    fg = widget.get_style_context().get_color(Gtk.StateFlags.NORMAL)
    cr.set_source_rgba(fg.red, fg.green, fg.blue, 0.25)
    return False


def build():
    box = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=6, margin=12)
    box.set_margin_top(18)
    box.pack_start(Gtk.Label(label=_("Hello")), False, False, 0)
    btn = Gtk.Button(label=_("_Back"), use_underline=True)
    btn.set_tooltip_text(_("Go to the previous page"))
    btn.get_style_context().add_class("suggested-action")
    # a deliberate data-plot hue, documented
    PLOT = (0x2E / 255, 0xC4 / 255, 0xB6 / 255)  # lint-ignore: colour
    return box, PLOT


def icons(entry, shown):
    entry.set_icon_from_icon_name(
        Gtk.EntryIconPosition.SECONDARY,
        "go-next-symbolic" if shown else "view-refresh-symbolic")
    return Gtk.Image.new_from_icon_name("document-save", Gtk.IconSize.MENU)
