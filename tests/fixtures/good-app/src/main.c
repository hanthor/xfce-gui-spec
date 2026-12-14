/* Minimal Xfce-native GTK3 app: menubar + toolbar from XfceGtkActionEntry,
 * state in Xfconf, settings in an XfceTitledDialog. Verified pattern sources:
 * thunar/thunar-window.c (action entries), thunar-preferences-dialog.c. */
#include <gtk/gtk.h>
#include <glib/gi18n-lib.h>
#include <libxfce4ui/libxfce4ui.h>
#include <libxfce4util/libxfce4util.h>
#include <xfconf/xfconf.h>

#define HELLO_CHANNEL_NAME "hello-demo"

typedef struct
{
  GtkWindow *window;
  XfconfChannel *channel;
  GtkAccelGroup *accel_group;
} Hello;

enum { ACTION_FILE_MENU, ACTION_QUIT, ACTION_EDIT_MENU, ACTION_PREFERENCES, ACTION_HELP_MENU, ACTION_ABOUT };

static void action_quit (Hello *hello);
static void action_preferences (Hello *hello);
static void action_about (Hello *hello);

/* accel_path, default accelerator, item type, label (N_ + mnemonic), tooltip, icon, callback */
static XfceGtkActionEntry action_entries[] = {
  { ACTION_FILE_MENU,   "<Actions>/HelloDemo/file-menu",   "",           XFCE_GTK_MENU_ITEM,       N_ ("_File"), NULL, NULL, NULL },
  { ACTION_QUIT,        "<Actions>/HelloDemo/quit",        "<Primary>q", XFCE_GTK_IMAGE_MENU_ITEM, N_ ("_Quit"), N_ ("Close the application"), "application-exit", G_CALLBACK (action_quit) },
  { ACTION_EDIT_MENU,   "<Actions>/HelloDemo/edit-menu",   "",           XFCE_GTK_MENU_ITEM,       N_ ("_Edit"), NULL, NULL, NULL },
  { ACTION_PREFERENCES, "<Actions>/HelloDemo/preferences", "",           XFCE_GTK_IMAGE_MENU_ITEM, N_ ("Pr_eferences…"), N_ ("Edit the preferences"), "preferences-system", G_CALLBACK (action_preferences) },
  { ACTION_HELP_MENU,   "<Actions>/HelloDemo/help-menu",   "",           XFCE_GTK_MENU_ITEM,       N_ ("_Help"), NULL, NULL, NULL },
  { ACTION_ABOUT,       "<Actions>/HelloDemo/about",       "",           XFCE_GTK_IMAGE_MENU_ITEM, N_ ("_About"), N_ ("Display information about the application"), "help-about", G_CALLBACK (action_about) },
};
#define N_ENTRIES G_N_ELEMENTS (action_entries)

static void
action_quit (Hello *hello)
{
  gtk_window_close (hello->window);
}

/* Persist the window size on close, while the GdkWindow still exists. */
static gboolean
window_delete (GtkWidget *widget, GdkEvent *event G_GNUC_UNUSED, Hello *hello)
{
  gint width, height;
  gtk_window_get_size (GTK_WINDOW (widget), &width, &height);
  xfconf_channel_set_int (hello->channel, "/window/width", width);
  xfconf_channel_set_int (hello->channel, "/window/height", height);
  return FALSE; /* continue with destroy */
}

static void
action_about (Hello *hello)
{
  const gchar *authors[] = { "Example Author", NULL };
  gtk_show_about_dialog (hello->window,
                         "program-name", _("Hello Demo"),
                         "logo-icon-name", "org.example.HelloDemo",
                         "comments", _("Minimal Xfce-native GTK3 application"),
                         "license-type", GTK_LICENSE_GPL_2_0,
                         "authors", authors,
                         NULL);
}

static void
action_preferences (Hello *hello)
{
  GtkWidget *dialog, *grid, *check;

  dialog = xfce_titled_dialog_new_with_mixed_buttons (_("Preferences"), hello->window,
                                                      GTK_DIALOG_DESTROY_WITH_PARENT,
                                                      "window-close-symbolic", _("_Close"),
                                                      GTK_RESPONSE_CLOSE, NULL);
  xfce_titled_dialog_set_subtitle (XFCE_TITLED_DIALOG (dialog), _("Configure the application"));
  gtk_window_set_icon_name (GTK_WINDOW (dialog), "preferences-system");
  gtk_window_set_resizable (GTK_WINDOW (dialog), FALSE);

  grid = gtk_grid_new ();
  gtk_container_set_border_width (GTK_CONTAINER (grid), 12);
  gtk_widget_set_margin_top (grid, 3);   /* 3 is used by Thunar, Mousepad, xfce4-settings, xfdesktop (reference/core-app-conventions.md) */
  gtk_grid_set_row_spacing (GTK_GRID (grid), 6);
  gtk_grid_set_column_spacing (GTK_GRID (grid), 12);
  gtk_box_pack_start (GTK_BOX (gtk_dialog_get_content_area (GTK_DIALOG (dialog))), grid, TRUE, TRUE, 0);

  /* Instant-apply: bind the widget straight to the Xfconf property, no OK/Apply button. */
  check = gtk_check_button_new_with_mnemonic (_("Show the _toolbar"));
  xfconf_g_property_bind (hello->channel, "/show-toolbar", G_TYPE_BOOLEAN, check, "active");
  gtk_grid_attach (GTK_GRID (grid), check, 0, 0, 1, 1);

  gtk_widget_show_all (dialog);
  gtk_dialog_run (GTK_DIALOG (dialog));
  gtk_widget_destroy (dialog);
}

static void
build_menus (Hello *hello, GtkWidget *menubar)
{
  static const guint menus[][3] = {
    { ACTION_FILE_MENU, ACTION_QUIT, 0 },
    { ACTION_EDIT_MENU, ACTION_PREFERENCES, 0 },
    { ACTION_HELP_MENU, ACTION_ABOUT, 0 },
  };
  for (guint i = 0; i < G_N_ELEMENTS (menus); i++)
    {
      GtkWidget *menu = gtk_menu_new ();
      GtkWidget *top = xfce_gtk_menu_item_new_from_action_entry (
        xfce_gtk_get_action_entry_by_id (action_entries, N_ENTRIES, menus[i][0]), G_OBJECT (hello->window), GTK_MENU_SHELL (menubar));
      gtk_menu_item_set_submenu (GTK_MENU_ITEM (top), menu);
      gtk_menu_set_accel_group (GTK_MENU (menu), hello->accel_group);
      xfce_gtk_menu_item_new_from_action_entry (
        xfce_gtk_get_action_entry_by_id (action_entries, N_ENTRIES, menus[i][1]), G_OBJECT (hello->window), GTK_MENU_SHELL (menu));
    }
}

int
main (int argc, char **argv)
{
  Hello hello = { 0 };
  GError *error = NULL;
  GtkWidget *vbox, *menubar, *toolbar, *label;
  gint width, height;

  xfce_textdomain (GETTEXT_PACKAGE, LOCALEDIR, "UTF-8");
  gtk_init (&argc, &argv);
  if (!xfconf_init (&error))
    {
      g_warning ("Xfconf unavailable: %s", error->message);
      g_clear_error (&error);
    }
  hello.channel = xfconf_channel_get (HELLO_CHANNEL_NAME);

  xfce_gtk_translate_action_entries (action_entries, N_ENTRIES);
  xfce_gtk_accel_map_add_entries (action_entries, N_ENTRIES);

  hello.window = GTK_WINDOW (gtk_window_new (GTK_WINDOW_TOPLEVEL));
  gtk_window_set_title (hello.window, _("Hello Demo"));
  gtk_window_set_icon_name (hello.window, "org.example.HelloDemo");
  width = xfconf_channel_get_int (hello.channel, "/window/width", 480);
  height = xfconf_channel_get_int (hello.channel, "/window/height", 320);
  gtk_window_set_default_size (hello.window, width, height);
  g_signal_connect (hello.window, "delete-event", G_CALLBACK (window_delete), &hello);
  g_signal_connect (hello.window, "destroy", G_CALLBACK (gtk_main_quit), NULL);

  hello.accel_group = gtk_accel_group_new ();
  xfce_gtk_accel_group_connect_action_entries (hello.accel_group, action_entries, N_ENTRIES, &hello);
  gtk_window_add_accel_group (hello.window, hello.accel_group);

  vbox = gtk_box_new (GTK_ORIENTATION_VERTICAL, 0);
  gtk_container_add (GTK_CONTAINER (hello.window), vbox);
  menubar = gtk_menu_bar_new ();
  build_menus (&hello, menubar);
  gtk_box_pack_start (GTK_BOX (vbox), menubar, FALSE, FALSE, 0);

  toolbar = gtk_toolbar_new ();
  xfce_gtk_tool_button_new_from_action_entry (
    xfce_gtk_get_action_entry_by_id (action_entries, N_ENTRIES, ACTION_PREFERENCES), G_OBJECT (hello.window), GTK_TOOLBAR (toolbar));
  gtk_box_pack_start (GTK_BOX (vbox), toolbar, FALSE, FALSE, 0);
  gtk_widget_set_no_show_all (toolbar, TRUE); /* visibility is owned by the Xfconf binding */
  xfconf_g_property_bind (hello.channel, "/show-toolbar", G_TYPE_BOOLEAN, toolbar, "visible");

  label = gtk_label_new (_("Hello from Xfce"));
  gtk_box_pack_start (GTK_BOX (vbox), label, TRUE, TRUE, 0);

  gtk_widget_show_all (GTK_WIDGET (hello.window));
  gtk_main ();

  xfconf_shutdown ();
  return 0;
}
