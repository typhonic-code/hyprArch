/* Waybar CFFI ABI v2. The worker owns the TCP history for this widget. */
#include <gtk/gtk.h>
#include <unistd.h>
#include <string.h>

const size_t wbcffi_version = 2;
typedef struct {
    void *obj;
    const char *waybar_version;
    GtkContainer *(*get_root_widget)(void *);
    void (*queue_update)(void *);
} InitInfo;

typedef struct {
    GtkWidget *label;
    int worker_input;
    guint watch;
    char *tooltip;
    guint64 generation;
    gboolean acknowledged;
} Eye;

static void set_state(Eye *eye, const char *state) {
    GtkStyleContext *css = gtk_widget_get_style_context(eye->label);
    gtk_style_context_remove_class(css, "idle");
    gtk_style_context_remove_class(css, "active");
    gtk_style_context_remove_class(css, "unavailable");
    gtk_style_context_add_class(css, state);
}

static gboolean receive(GIOChannel *channel, GIOCondition condition, gpointer data) {
    Eye *eye = data;
    gchar *line = NULL;
    if (g_io_channel_read_line(channel, &line, NULL, NULL, NULL) != G_IO_STATUS_NORMAL) {
        eye->watch = 0;
        g_free(eye->tooltip);
        eye->tooltip = g_strdup("TCP session monitor unavailable");
        set_state(eye, "unavailable");
        return G_SOURCE_REMOVE;
    }
    gchar *body = strchr(line, '\t');
    gchar *generation = body ? body + 1 : NULL;
    gchar *tooltip = generation ? strchr(generation, '\t') : NULL;
    if (tooltip) {
        *tooltip++ = '\0';
        *body = '\0';
        g_strchomp(tooltip);
        g_free(eye->tooltip);
        eye->tooltip = g_strcompress(tooltip);
        set_state(eye, line);
        guint64 number = g_ascii_strtoull(generation, NULL, 10);
        if (eye->generation != number) {
            eye->acknowledged = FALSE;
            eye->generation = number;
        }
    }
    g_free(line);
    return G_SOURCE_CONTINUE;
}

static gboolean show_tooltip(GtkWidget *widget, gint x, gint y, gboolean keyboard,
                             GtkTooltip *tooltip, gpointer data) {
    Eye *eye = data;
    gtk_tooltip_set_text(tooltip, eye->tooltip);
    if (!eye->acknowledged && eye->watch &&
        gtk_style_context_has_class(gtk_widget_get_style_context(eye->label), "active")) {
        char reply[32];
        int length = g_snprintf(reply, sizeof(reply), "%" G_GUINT64_FORMAT "\n", eye->generation);
        eye->acknowledged = write(eye->worker_input, reply, length) == length;
    }
    return TRUE;
}

void *wbcffi_init(const InitInfo *info, const void *entries, size_t count) {
    Eye *eye = g_new0(Eye, 1);
    eye->worker_input = -1;
    eye->label = gtk_label_new("");
    gtk_widget_set_name(eye->label, "custom-incoming-sessions");
    gtk_container_add(info->get_root_widget(info->obj), eye->label);
    gtk_widget_set_has_tooltip(eye->label, TRUE);
    g_signal_connect(eye->label, "query-tooltip", G_CALLBACK(show_tooltip), eye);
    gtk_widget_show(eye->label);
    eye->tooltip = g_strdup("Starting TCP session monitor");
    set_state(eye, "unavailable");

    gchar *script = g_build_filename(g_get_user_config_dir(), "waybar", "incoming-sessions.py", NULL);
    gchar *argv[] = {"python3", script, NULL};
    gint output;
    GError *error = NULL;
    if (g_spawn_async_with_pipes(NULL, argv, NULL, G_SPAWN_SEARCH_PATH, NULL, NULL, NULL,
                                &eye->worker_input, &output, NULL, &error)) {
        GIOChannel *channel = g_io_channel_unix_new(output);
        g_io_channel_set_close_on_unref(channel, TRUE);
        eye->watch = g_io_add_watch(channel, G_IO_IN | G_IO_HUP | G_IO_ERR, receive, eye);
        g_io_channel_unref(channel);
    } else {
        g_free(eye->tooltip);
        eye->tooltip = g_strdup(error->message);
        g_error_free(error);
    }
    g_free(script);
    return eye;
}

void wbcffi_deinit(void *instance) {
    Eye *eye = instance;
    if (eye->watch)
        g_source_remove(eye->watch);
    if (eye->worker_input >= 0)
        close(eye->worker_input);
    g_signal_handlers_disconnect_by_data(eye->label, eye);
    g_free(eye->tooltip);
    g_free(eye);
}
