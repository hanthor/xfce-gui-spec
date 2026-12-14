// Correct Vala.
void build () {
    var box = new Gtk.Box (Gtk.Orientation.VERTICAL, 6);
    box.margin_top = 12;
    var label = new Gtk.Label (_("Hello"));
    var btn = new Gtk.Button.with_mnemonic (_("_Next"));
    box.pack_start (label, false, false, 0);
}
