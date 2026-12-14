/* Minimal Xfce panel plugin (API 2.0): button + label, per-plugin Xfconf settings,
 * configure dialog via XfceTitledDialog. Pattern sources:
 * panel-plugins/xfce4-sample-plugin/panel-plugin/sample.c, xfce4-pulseaudio-plugin. */
#include <gtk/gtk.h>
#include <glib/gi18n-lib.h>
#include <libxfce4panel/libxfce4panel.h>
#include <libxfce4ui/libxfce4ui.h>
#include <libxfce4util/libxfce4util.h>
#include <xfconf/xfconf.h>

typedef struct
{
  XfcePanelPlugin *plugin;
  XfconfChannel *channel;   /* channel "xfce4-panel", property base /plugins/plugin-N */
  GtkWidget *ebox;
  GtkWidget *box;
  GtkWidget *label;
  GtkWidget *dialog;        /* config dialog while open, else NULL */
  gchar *text;
} Hello;

static void hello_construct (XfcePanelPlugin *plugin);
XFCE_PANEL_PLUGIN_REGISTER (hello_construct);

static void
hello_free (XfcePanelPlugin *plugin G_GNUC_UNUSED, Hello *hello)
{
  g_object_unref (hello->channel);
  g_free (hello->text);
  g_free (hello);
}

static gboolean
hello_size_changed (XfcePanelPlugin *plugin, gint size, Hello *hello)
{
  /* HIG: 1px border below 26px panel size, 2px otherwise. Divide by rows for multi-row panels. */
  gtk_container_set_border_width (GTK_CONTAINER (hello->box), size < 26 ? 1 : 2);
  size /= xfce_panel_plugin_get_nrows (plugin);
  gtk_widget_set_size_request (GTK_WIDGET (plugin),
                               xfce_panel_plugin_get_orientation (plugin) == GTK_ORIENTATION_HORIZONTAL ? -1 : size,
                               xfce_panel_plugin_get_orientation (plugin) == GTK_ORIENTATION_HORIZONTAL ? size : -1);
  return TRUE;
}

static void
hello_orientation_changed (XfcePanelPlugin *plugin, GtkOrientation orientation, Hello *hello)
{
  gtk_orientable_set_orientation (GTK_ORIENTABLE (hello->box), orientation);
  gtk_label_set_angle (GTK_LABEL (hello->label),
                       orientation == GTK_ORIENTATION_VERTICAL ? 270 : 0);
  hello_size_changed (plugin, xfce_panel_plugin_get_size (plugin), hello);
}

static void
hello_configure_response (GtkWidget *dialog, gint response, Hello *hello)
{
  (void) response;
  gtk_widget_destroy (dialog);
  hello->dialog = NULL;
}

static void
hello_configure (XfcePanelPlugin *plugin, Hello *hello)
{
  GtkWidget *dialog, *grid, *label, *entry;

  /* One dialog per plugin: present it again instead of blocking the menu
     (xfce_panel_plugin_block_menu is deprecated since 4.21.1, panel issue #937). */
  if (hello->dialog != NULL)
    {
      gtk_window_present (GTK_WINDOW (hello->dialog));
      return;
    }

  dialog = xfce_titled_dialog_new_with_mixed_buttons (
    _("Hello Plugin"), GTK_WINDOW (gtk_widget_get_toplevel (GTK_WIDGET (plugin))),
    GTK_DIALOG_DESTROY_WITH_PARENT, "window-close-symbolic", _("_Close"), GTK_RESPONSE_CLOSE, NULL);
  xfce_titled_dialog_set_subtitle (XFCE_TITLED_DIALOG (dialog), _("Configure the greeting"));
  gtk_window_set_icon_name (GTK_WINDOW (dialog), "help-about");

  grid = gtk_grid_new ();
  gtk_container_set_border_width (GTK_CONTAINER (grid), 12);
  gtk_grid_set_row_spacing (GTK_GRID (grid), 6);
  gtk_grid_set_column_spacing (GTK_GRID (grid), 12);
  gtk_box_pack_start (GTK_BOX (gtk_dialog_get_content_area (GTK_DIALOG (dialog))), grid, TRUE, TRUE, 0);

  label = gtk_label_new_with_mnemonic (_("_Text:"));   /* label before control: colon, no space */
  gtk_widget_set_halign (label, GTK_ALIGN_START);
  entry = gtk_entry_new ();
  gtk_label_set_mnemonic_widget (GTK_LABEL (label), entry);
  gtk_grid_attach (GTK_GRID (grid), label, 0, 0, 1, 1);
  gtk_grid_attach (GTK_GRID (grid), entry, 1, 0, 1, 1);

  /* Instant-apply: edits land in Xfconf immediately; the plugin reacts via notify::text */
  xfconf_g_property_bind (hello->channel, "/text", G_TYPE_STRING, entry, "text");

  hello->dialog = dialog;
  g_signal_connect (dialog, "response", G_CALLBACK (hello_configure_response), hello);
  gtk_widget_show_all (dialog);
}

static void
hello_channel_changed (XfconfChannel *channel, const gchar *property, const GValue *value, Hello *hello)
{
  (void) channel; (void) value;
  if (g_strcmp0 (property, "/text") == 0 || property == NULL)
    {
      g_free (hello->text);
      hello->text = xfconf_channel_get_string (hello->channel, "/text", "Hello");
      gtk_label_set_text (GTK_LABEL (hello->label), hello->text);
    }
}

static void
hello_construct (XfcePanelPlugin *plugin)
{
  Hello *hello;
  GtkWidget *image;

  xfce_textdomain (GETTEXT_PACKAGE, PACKAGE_LOCALE_DIR, "UTF-8");

  hello = g_new0 (Hello, 1);
  hello->plugin = plugin;
  hello->channel = xfce_panel_plugin_xfconf_channel_new (plugin);   /* needs xfconf_init() done by the panel */

  hello->ebox = gtk_event_box_new ();
  gtk_event_box_set_visible_window (GTK_EVENT_BOX (hello->ebox), FALSE);   /* HIG: invisible eventbox */
  gtk_event_box_set_above_child (GTK_EVENT_BOX (hello->ebox), TRUE);
  gtk_container_add (GTK_CONTAINER (plugin), hello->ebox);

  hello->box = gtk_box_new (GTK_ORIENTATION_HORIZONTAL, 2);
  gtk_container_add (GTK_CONTAINER (hello->ebox), hello->box);
  image = gtk_image_new_from_icon_name ("help-about", GTK_ICON_SIZE_BUTTON);
  gtk_box_pack_start (GTK_BOX (hello->box), image, FALSE, FALSE, 0);
  hello->label = gtk_label_new (NULL);
  gtk_box_pack_start (GTK_BOX (hello->box), hello->label, FALSE, FALSE, 2);   /* HIG: labels get 2px padding */
  gtk_widget_show_all (hello->ebox);

  xfce_panel_plugin_add_action_widget (plugin, hello->ebox);   /* right-click menu works on the whole plugin */
  g_signal_connect (hello->channel, "property-changed", G_CALLBACK (hello_channel_changed), hello);
  hello_channel_changed (hello->channel, "/text", NULL, hello);

  g_signal_connect (plugin, "free-data", G_CALLBACK (hello_free), hello);
  g_signal_connect (plugin, "size-changed", G_CALLBACK (hello_size_changed), hello);
  g_signal_connect (plugin, "orientation-changed", G_CALLBACK (hello_orientation_changed), hello);

  xfce_panel_plugin_menu_show_configure (plugin);
  g_signal_connect (plugin, "configure-plugin", G_CALLBACK (hello_configure), hello);
}
