// Deliberately wrong Vala.
void build () {
    var box = new Gtk.Box (Gtk.Orientation.VERTICAL, 7);
    box.margin_top = 10;
    box.set_spacing (9);
    var label = new Gtk.Label ("Untranslated Vala text");
    var btn = new Gtk.Button.with_label ("Next");
    btn.override_background_color (Gtk.StateFlags.NORMAL, null);
    var c = Gdk.RGBA () { red = 1.0 };
    box.pack_start (label, false, false, 5);
}
