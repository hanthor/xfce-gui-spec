/* Minimal Xfce-native GTK3 app in Vala: menubar + toolbar, Xfconf settings, XfceTitledDialog.
 * Vapis come from the Xfce libraries themselves (built with -Dvala=enabled/auto). */
using Gtk;

public class Hello : Gtk.Window {
    private Xfconf.Channel channel;
    private Gtk.Toolbar toolbar;

    public Hello (Xfconf.Channel channel) {
        this.channel = channel;
        title = _("Hello Demo");
        icon_name = "org.example.HelloDemo";
        set_default_size (channel.get_int ("/window/width", 480), channel.get_int ("/window/height", 320));

        var accel = new Gtk.AccelGroup ();
        add_accel_group (accel);

        var box = new Gtk.Box (Gtk.Orientation.VERTICAL, 0);
        add (box);

        var menubar = new Gtk.MenuBar ();
        var file_menu = new Gtk.Menu ();
        var quit = new Gtk.MenuItem.with_mnemonic (_("_Quit"));
        quit.add_accelerator ("activate", accel, Gdk.Key.q, Gdk.ModifierType.CONTROL_MASK, Gtk.AccelFlags.VISIBLE);
        quit.activate.connect (() => close ());
        file_menu.append (quit);
        var file_item = new Gtk.MenuItem.with_mnemonic (_("_File"));
        file_item.submenu = file_menu;
        menubar.append (file_item);
        var edit_menu = new Gtk.Menu ();
        var prefs = new Gtk.MenuItem.with_mnemonic (_("Pr_eferences…"));
        prefs.activate.connect (show_preferences);
        edit_menu.append (prefs);
        var edit_item = new Gtk.MenuItem.with_mnemonic (_("_Edit"));
        edit_item.submenu = edit_menu;
        menubar.append (edit_item);
        box.pack_start (menubar, false, false, 0);

        toolbar = new Gtk.Toolbar ();
        var button = new Gtk.ToolButton (null, _("Preferences"));
        button.icon_name = "preferences-system";
        button.tooltip_text = _("Edit the preferences");
        button.clicked.connect (show_preferences);
        toolbar.insert (button, 0);
        box.pack_start (toolbar, false, false, 0);
        toolbar.no_show_all = true;   // visibility is owned by the Xfconf binding
        Xfconf.property_bind (channel, "/show-toolbar", typeof (bool), (void*) toolbar, "visible");

        box.pack_start (new Gtk.Label (_("Hello from Xfce")), true, true, 0);

        delete_event.connect (() => {
            int w, h;
            get_size (out w, out h);
            this.channel.set_int ("/window/width", w);
            this.channel.set_int ("/window/height", h);
            return false;
        });
        destroy.connect (Gtk.main_quit);
        show_all ();
    }

    private void show_preferences () {
        var dialog = new Xfce.TitledDialog ();
        dialog.title = _("Preferences");
        dialog.transient_for = this;
        dialog.destroy_with_parent = true;
        dialog.subtitle = _("Configure the application");
        dialog.resizable = false;
        dialog.add_button (_("_Close"), Gtk.ResponseType.CLOSE);

        var grid = new Gtk.Grid ();
        grid.border_width = 12;
        grid.row_spacing = 6;
        grid.column_spacing = 12;
        var check = new Gtk.CheckButton.with_mnemonic (_("Show the _toolbar"));
        Xfconf.property_bind (channel, "/show-toolbar", typeof (bool), (void*) check, "active");
        grid.attach (check, 0, 0, 1, 1);
        dialog.get_content_area ().pack_start (grid, true, true, 0);
        dialog.show_all ();
        dialog.run ();
        dialog.destroy ();
    }

    public static int main (string[] args) {
        Gtk.init (ref args);
        try {
            Xfconf.init ();
        } catch (Error e) {
            warning ("Xfconf unavailable: %s", e.message);
        }
        new Hello (new Xfconf.Channel.get ("hello-demo"));   // named constructor wraps xfconf_channel_get()
        Gtk.main ();
        Xfconf.shutdown ();
        return 0;
    }
}
