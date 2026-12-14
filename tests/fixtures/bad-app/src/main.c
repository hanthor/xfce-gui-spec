#include <gtk/gtk.h>
#include <libxfce4ui/libxfce4ui.h>

static void
build (GtkWidget *parent)
{
  /* deliberately wrong everywhere */
  GtkWidget *hb = gtk_header_bar_new ();
  GtkWidget *box = gtk_box_new (GTK_ORIENTATION_VERTICAL, 7);
  GtkWidget *label = gtk_label_new ("Hardcoded untranslated text");
  GtkWidget *dlg = gtk_dialog_new_with_buttons (_("Bad Preferences"), NULL, 0, "_Apply", GTK_RESPONSE_APPLY, NULL);
  GtkWidget *tdlg = xfce_titled_dialog_new_with_buttons (_("Prefs"), NULL, 0, NULL);
  GtkStatusIcon *icon = gtk_status_icon_new_from_icon_name ("tab-old-icon-name");
  XfconfChannel *ch = xfconf_channel_get ("Bad Channel!");
  GtkWidget *img = gtk_image_new_from_icon_name ("document-opn", GTK_ICON_SIZE_BUTTON);
  GdkWindow *w; Window xid = GDK_WINDOW_XID (w);
  gtk_container_set_border_width (GTK_CONTAINER (box), 13);
  gtk_widget_set_margin_top (box, 5);
  xfconf_channel_set_bool (ch, "no-slash", TRUE);
  gtk_widget_set_tooltip_text (img, "Open a document");
  (void) _("Enable the thing");
}
