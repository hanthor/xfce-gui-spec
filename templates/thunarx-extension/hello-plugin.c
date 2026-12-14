/* Minimal Thunar extension (thunarx-3): adds "Say Hello" to the context menu of files.
 * Pattern source: thunar-plugins/thunar-archive-plugin (tap-provider.c, thunar-archive-plugin.c). */
#include <gtk/gtk.h>
#include <glib/gi18n-lib.h>
#include <libxfce4util/libxfce4util.h>
#include <thunarx/thunarx.h>

typedef struct { GObject __parent__; } HelloProvider;
typedef struct { GObjectClass __parent__; } HelloProviderClass;

static GList *hello_provider_get_file_menu_items (ThunarxMenuProvider *provider, GtkWidget *window, GList *files);
static void hello_provider_menu_provider_init (ThunarxMenuProviderIface *iface);

/* Generates hello_provider_register_type (ThunarxProviderPlugin *): the type lives in a GTypeModule. */
THUNARX_DEFINE_TYPE_WITH_CODE (HelloProvider, hello_provider, G_TYPE_OBJECT,
                               THUNARX_IMPLEMENT_INTERFACE (THUNARX_TYPE_MENU_PROVIDER, hello_provider_menu_provider_init));
#define HELLO_TYPE_PROVIDER (hello_provider_get_type ())

static void hello_provider_class_init (HelloProviderClass *klass) { (void) klass; }
static void hello_provider_init (HelloProvider *self) { (void) self; }

static void
hello_provider_menu_provider_init (ThunarxMenuProviderIface *iface)
{
  iface->get_file_menu_items = hello_provider_get_file_menu_items;
}

static void
hello_activate (ThunarxMenuItem *item G_GNUC_UNUSED, GtkWidget *window)
{
  GtkWidget *dialog = gtk_message_dialog_new (GTK_WINDOW (gtk_widget_get_toplevel (window)),
                                              GTK_DIALOG_DESTROY_WITH_PARENT, GTK_MESSAGE_INFO, GTK_BUTTONS_CLOSE,
                                              "%s", _("Hello from a Thunar extension"));
  gtk_dialog_run (GTK_DIALOG (dialog));
  gtk_widget_destroy (dialog);
}

static GList *
hello_provider_get_file_menu_items (ThunarxMenuProvider *provider G_GNUC_UNUSED, GtkWidget *window, GList *files)
{
  ThunarxMenuItem *item;
  guint n_files = g_list_length (files);

  if (n_files == 0)
    return NULL;

  /* name must be unique across extensions; icon is a freedesktop icon name (or NULL) */
  item = thunarx_menu_item_new ("Hello::say-hello", _("Say _Hello"),
                                dngettext (GETTEXT_PACKAGE, "Greet from the selected file", "Greet from the selected files", n_files),
                                "help-about");
  g_signal_connect (item, "activate", G_CALLBACK (hello_activate), window);
  return g_list_append (NULL, item);
}

/* ---- the three entry points Thunar dlsym()s from the module ---- */
G_MODULE_EXPORT void thunar_extension_initialize (ThunarxProviderPlugin *plugin);
G_MODULE_EXPORT void thunar_extension_shutdown (void);
G_MODULE_EXPORT void thunar_extension_list_types (const GType **types, gint *n_types);

static GType type_list[1];

void
thunar_extension_initialize (ThunarxProviderPlugin *plugin)
{
  const gchar *mismatch = thunarx_check_version (THUNARX_MAJOR_VERSION, THUNARX_MINOR_VERSION, THUNARX_MICRO_VERSION);
  if (mismatch != NULL)
    {
      g_warning ("Version mismatch: %s", mismatch);
      return;
    }
  xfce_textdomain (GETTEXT_PACKAGE, PACKAGE_LOCALE_DIR, "UTF-8");
  hello_provider_register_type (plugin);
  type_list[0] = HELLO_TYPE_PROVIDER;
}

void thunar_extension_shutdown (void) {}

void
thunar_extension_list_types (const GType **types, gint *n_types)
{
  *types = type_list;
  *n_types = G_N_ELEMENTS (type_list);
}
