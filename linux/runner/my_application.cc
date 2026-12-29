#include "my_application.h"

#include <flutter_linux/flutter_linux.h>
#ifdef GDK_WINDOWING_X11
#include <gdk/gdkx.h>
#endif

#include "flutter/generated_plugin_registrant.h"

struct _MyApplication {
  GtkApplication parent_instance;
  char** dart_entrypoint_arguments;
  FlMethodChannel* desktop_transfer_channel;
  gboolean is_dragging_files;
};

G_DEFINE_TYPE(MyApplication, my_application, GTK_TYPE_APPLICATION)

static FlValue* extract_local_paths_from_uris(gchar** uris) {
  if (!uris) return nullptr;
  g_autoptr(FlValue) list = fl_value_new_list();
  for (gsize i = 0; uris[i] != nullptr; ++i) {
    g_autofree gchar* filename = g_filename_from_uri(uris[i], nullptr, nullptr);
    if (filename && filename[0] != '\0') {
      fl_value_append_take(list, fl_value_new_string(filename));
    }
  }
  if (fl_value_get_length(list) == 0) {
    return nullptr;
  }
  return fl_value_ref(list);
}

static void desktop_transfer_method_call_cb(FlMethodChannel* /*channel*/,
                                            FlMethodCall* method_call,
                                            gpointer /*user_data*/) {
  const gchar* method = fl_method_call_get_name(method_call);
  if (g_strcmp0(method, "readClipboardAttachments") != 0) {
    g_autoptr(FlMethodResponse) response =
        FL_METHOD_RESPONSE(fl_method_not_implemented_response_new());
    fl_method_call_respond(method_call, response, nullptr);
    return;
  }

  GtkClipboard* clipboard = gtk_clipboard_get(GDK_SELECTION_CLIPBOARD);
  g_autoptr(FlValue) result_value = nullptr;

  if (clipboard) {
    // 1. 优先读取文件管理器复制的本地文件 URI
    gchar** uris = gtk_clipboard_wait_for_uris(clipboard);
    if (uris) {
      FlValue* files = extract_local_paths_from_uris(uris);
      g_strfreev(uris);
      if (files) {
        result_value = fl_value_new_map();
        fl_value_set_string_take(result_value, "files", files);
      }
    }

    // 2. 读取剪贴板截图/图片并编码为 PNG
    if (!result_value) {
      g_autoptr(GdkPixbuf) pixbuf = gtk_clipboard_wait_for_image(clipboard);
      if (pixbuf) {
        gchar* buffer = nullptr;
        gsize buffer_size = 0;
        if (gdk_pixbuf_save_to_buffer(pixbuf, &buffer, &buffer_size, "png",
                                      nullptr, nullptr) &&
            buffer && buffer_size > 0) {
          result_value = fl_value_new_map();
          fl_value_set_string_take(
              result_value, "imageBytes",
              fl_value_new_uint8_list(
                  reinterpret_cast<const uint8_t*>(buffer), buffer_size));
          fl_value_set_string_take(result_value, "imageExtension",
                                   fl_value_new_string("png"));
        }
        g_free(buffer);
      }
    }
  }

  g_autoptr(FlMethodResponse) response =
      FL_METHOD_RESPONSE(fl_method_success_response_new(result_value));
  fl_method_call_respond(method_call, response, nullptr);
}

static gboolean on_view_drag_motion(GtkWidget* /*widget*/,
                                    GdkDragContext* /*context*/,
                                    gint /*x*/,
                                    gint /*y*/,
                                    guint /*time*/,
                                    gpointer user_data) {
  MyApplication* self = MY_APPLICATION(user_data);
  if (!self->is_dragging_files && self->desktop_transfer_channel) {
    self->is_dragging_files = TRUE;
    fl_method_channel_invoke_method(self->desktop_transfer_channel,
                                    "onDragEntered", nullptr, nullptr, nullptr,
                                    nullptr);
  }
  return FALSE;
}

static void on_view_drag_leave(GtkWidget* /*widget*/,
                               GdkDragContext* /*context*/,
                               guint /*time*/,
                               gpointer user_data) {
  MyApplication* self = MY_APPLICATION(user_data);
  if (self->is_dragging_files && self->desktop_transfer_channel) {
    self->is_dragging_files = FALSE;
    fl_method_channel_invoke_method(self->desktop_transfer_channel,
                                    "onDragExited", nullptr, nullptr, nullptr,
                                    nullptr);
  }
}

static void on_view_drag_data_received(GtkWidget* /*widget*/,
                                       GdkDragContext* /*context*/,
                                       gint /*x*/,
                                       gint /*y*/,
                                       GtkSelectionData* data,
                                       guint /*info*/,
                                       guint /*time*/,
                                       gpointer user_data) {
  MyApplication* self = MY_APPLICATION(user_data);
  self->is_dragging_files = FALSE;
  if (!self->desktop_transfer_channel) return;

  gchar** uris = gtk_selection_data_get_uris(data);
  g_autoptr(FlValue) files = extract_local_paths_from_uris(uris);
  g_strfreev(uris);

  if (files) {
    fl_method_channel_invoke_method(self->desktop_transfer_channel,
                                    "onFilesDropped", files, nullptr, nullptr,
                                    nullptr);
  } else {
    fl_method_channel_invoke_method(self->desktop_transfer_channel,
                                    "onDragExited", nullptr, nullptr, nullptr,
                                    nullptr);
  }
}

// Called when first Flutter frame received.
static void first_frame_cb(MyApplication* self, FlView* view) {
  gtk_widget_show(gtk_widget_get_toplevel(GTK_WIDGET(view)));
}

// Implements GApplication::activate.
static void my_application_activate(GApplication* application) {
  MyApplication* self = MY_APPLICATION(application);
  GtkWindow* window =
      GTK_WINDOW(gtk_application_window_new(GTK_APPLICATION(application)));

  // Use a header bar when running in GNOME as this is the common style used
  // by applications and is the setup most users will be using (e.g. Ubuntu
  // desktop).
  // If running on X and not using GNOME then just use a traditional title bar
  // in case the window manager does more exotic layout, e.g. tiling.
  // If running on Wayland assume the header bar will work (may need changing
  // if future cases occur).
  gboolean use_header_bar = TRUE;
#ifdef GDK_WINDOWING_X11
  GdkScreen* screen = gtk_window_get_screen(window);
  if (GDK_IS_X11_SCREEN(screen)) {
    const gchar* wm_name = gdk_x11_screen_get_window_manager_name(screen);
    if (g_strcmp0(wm_name, "GNOME Shell") != 0) {
      use_header_bar = FALSE;
    }
  }
#endif
  if (use_header_bar) {
    GtkHeaderBar* header_bar = GTK_HEADER_BAR(gtk_header_bar_new());
    gtk_widget_show(GTK_WIDGET(header_bar));
    gtk_header_bar_set_title(header_bar, "LumenFlow");
    gtk_header_bar_set_show_close_button(header_bar, TRUE);
    gtk_window_set_titlebar(window, GTK_WIDGET(header_bar));
  } else {
    gtk_window_set_title(window, "LumenFlow");
  }

  gtk_window_set_default_size(window, 1280, 720);

  g_autoptr(FlDartProject) project = fl_dart_project_new();
  fl_dart_project_set_dart_entrypoint_arguments(
      project, self->dart_entrypoint_arguments);

  FlView* view = fl_view_new(project);
  GdkRGBA background_color;
  // Background defaults to black, override it here if necessary, e.g. #00000000
  // for transparent.
  gdk_rgba_parse(&background_color, "#000000");
  fl_view_set_background_color(view, &background_color);
  gtk_widget_show(GTK_WIDGET(view));
  gtk_container_add(GTK_CONTAINER(window), GTK_WIDGET(view));

  // Show the window when Flutter renders.
  // Requires the view to be realized so we can start rendering.
  g_signal_connect_swapped(view, "first-frame", G_CALLBACK(first_frame_cb),
                           self);
  gtk_widget_realize(GTK_WIDGET(view));

  fl_register_plugins(FL_PLUGIN_REGISTRY(view));

  g_autoptr(FlStandardMethodCodec) codec = fl_standard_method_codec_new();
  g_clear_object(&self->desktop_transfer_channel);
  self->desktop_transfer_channel = fl_method_channel_new(
      fl_engine_get_binary_messenger(fl_view_get_engine(view)),
      "me.huanmeng.lumenflow/desktop_transfer", FL_METHOD_CODEC(codec));
  fl_method_channel_set_method_call_handler(
      self->desktop_transfer_channel, desktop_transfer_method_call_cb, self,
      nullptr);

  static GtkTargetEntry kDropTargets[] = {
      {const_cast<gchar*>("text/uri-list"), 0, 0},
  };
  gtk_drag_dest_set(GTK_WIDGET(view), GTK_DEST_DEFAULT_ALL, kDropTargets, 1,
                    GDK_ACTION_COPY);
  g_signal_connect(view, "drag-motion", G_CALLBACK(on_view_drag_motion), self);
  g_signal_connect(view, "drag-leave", G_CALLBACK(on_view_drag_leave), self);
  g_signal_connect(view, "drag-data-received",
                   G_CALLBACK(on_view_drag_data_received), self);

  gtk_widget_grab_focus(GTK_WIDGET(view));
}

// Implements GApplication::local_command_line.
static gboolean my_application_local_command_line(GApplication* application,
                                                  gchar*** arguments,
                                                  int* exit_status) {
  MyApplication* self = MY_APPLICATION(application);
  // Strip out the first argument as it is the binary name.
  self->dart_entrypoint_arguments = g_strdupv(*arguments + 1);

  g_autoptr(GError) error = nullptr;
  if (!g_application_register(application, nullptr, &error)) {
    g_warning("Failed to register: %s", error->message);
    *exit_status = 1;
    return TRUE;
  }

  g_application_activate(application);
  *exit_status = 0;

  return TRUE;
}

// Implements GApplication::startup.
static void my_application_startup(GApplication* application) {
  // MyApplication* self = MY_APPLICATION(object);

  // Perform any actions required at application startup.

  G_APPLICATION_CLASS(my_application_parent_class)->startup(application);
}

// Implements GApplication::shutdown.
static void my_application_shutdown(GApplication* application) {
  // MyApplication* self = MY_APPLICATION(object);

  // Perform any actions required at application shutdown.

  G_APPLICATION_CLASS(my_application_parent_class)->shutdown(application);
}

// Implements GObject::dispose.
static void my_application_dispose(GObject* object) {
  MyApplication* self = MY_APPLICATION(object);
  g_clear_object(&self->desktop_transfer_channel);
  g_clear_pointer(&self->dart_entrypoint_arguments, g_strfreev);
  G_OBJECT_CLASS(my_application_parent_class)->dispose(object);
}

static void my_application_class_init(MyApplicationClass* klass) {
  G_APPLICATION_CLASS(klass)->activate = my_application_activate;
  G_APPLICATION_CLASS(klass)->local_command_line =
      my_application_local_command_line;
  G_APPLICATION_CLASS(klass)->startup = my_application_startup;
  G_APPLICATION_CLASS(klass)->shutdown = my_application_shutdown;
  G_OBJECT_CLASS(klass)->dispose = my_application_dispose;
}

static void my_application_init(MyApplication* self) {}

MyApplication* my_application_new() {
  // Set the program name to the application ID, which helps various systems
  // like GTK and desktop environments map this running application to its
  // corresponding .desktop file. This ensures better integration by allowing
  // the application to be recognized beyond its binary name.
  g_set_prgname(APPLICATION_ID);

  return MY_APPLICATION(g_object_new(my_application_get_type(),
                                     "application-id", APPLICATION_ID, "flags",
                                     G_APPLICATION_NON_UNIQUE, nullptr));
}
