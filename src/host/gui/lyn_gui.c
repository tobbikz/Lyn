/* lyn-gui Linux backend — GTK4 + CssProvider (styles/animations). */
#include "lyn_gui.h"

#include <gtk/gtk.h>
#include <stdlib.h>
#include <string.h>
#include <stdio.h>
#include <stdarg.h>

#define LYN_GUI_MAX 256

typedef enum {
  W_NONE = 0,
  W_WINDOW,
  W_BOX,
  W_LABEL,
  W_BUTTON,
  W_ENTRY,
  W_TEXT,
  W_TABLE
} WKind;

typedef struct {
  WKind kind;
  GtkWidget *w;
  GtkWidget *child; /* scrolled / view for text/table */
  GtkListStore *store;
  int ncols;
} Slot;

static Slot g_slots[LYN_GUI_MAX];
static int g_next = 1;
static int g_inited = 0;
static int g_dump = 0;
static int g_quit = 0;
static GtkCssProvider *g_css = NULL;

static void dumpf(const char *fmt, ...) {
  if (!g_dump) return;
  va_list ap;
  va_start(ap, fmt);
  fputs("gui:", stdout);
  vfprintf(stdout, fmt, ap);
  fputc('\n', stdout);
  va_end(ap);
}

static int alloc_slot(WKind k, GtkWidget *w) {
  if (g_next >= LYN_GUI_MAX) return 0;
  int id = g_next++;
  g_slots[id].kind = k;
  g_slots[id].w = w;
  g_slots[id].child = NULL;
  g_slots[id].store = NULL;
  g_slots[id].ncols = 0;
  return id;
}

static Slot *slot(int id) {
  if (id <= 0 || id >= g_next) return NULL;
  if (g_slots[id].kind == W_NONE) return NULL;
  return &g_slots[id];
}

static GtkWidget *parent_box(int parent) {
  if (parent == 0) {
    /* first window content */
    for (int i = 1; i < g_next; i++) {
      if (g_slots[i].kind == W_WINDOW && g_slots[i].child)
        return g_slots[i].child;
    }
    return NULL;
  }
  Slot *s = slot(parent);
  if (!s) return NULL;
  if (s->kind == W_BOX) return s->w;
  if (s->kind == W_WINDOW) return s->child;
  return NULL;
}

static void on_destroy(GtkWidget *w, gpointer data) {
  (void)w;
  (void)data;
  g_quit = 1;
}

int lyn_gui_is_dump(void) { return g_dump; }

int lyn_gui_init(void) {
  if (g_inited) return 1;
  const char *env = getenv("LYN_GUI");
  if (env && strcmp(env, "dump") == 0) g_dump = 1;
  if (!g_dump) {
    gtk_init();
    g_css = gtk_css_provider_new();
    gtk_style_context_add_provider_for_display(
        gdk_display_get_default(),
        GTK_STYLE_PROVIDER(g_css),
        GTK_STYLE_PROVIDER_PRIORITY_APPLICATION);
  }
  g_inited = 1;
  g_quit = 0;
  dumpf("init");
  return 1;
}

void lyn_gui_shutdown(void) {
  if (!g_inited) return;
  dumpf("shutdown");
  g_inited = 0;
}

int lyn_gui_window_open(const char *title, int w, int h) {
  lyn_gui_init();
  if (g_dump) {
    int id = alloc_slot(W_WINDOW, NULL);
    dumpf("window_open id=%d title=%s %dx%d", id, title ? title : "", w, h);
    return id;
  }
  GtkWidget *win = gtk_window_new();
  gtk_window_set_title(GTK_WINDOW(win), title ? title : "Lyn");
  gtk_window_set_default_size(GTK_WINDOW(win), w > 0 ? w : 960, h > 0 ? h : 640);
  GtkWidget *box = gtk_box_new(GTK_ORIENTATION_VERTICAL, 8);
  gtk_widget_set_margin_start(box, 10);
  gtk_widget_set_margin_end(box, 10);
  gtk_widget_set_margin_top(box, 10);
  gtk_widget_set_margin_bottom(box, 10);
  gtk_window_set_child(GTK_WINDOW(win), box);
  g_signal_connect(win, "destroy", G_CALLBACK(on_destroy), NULL);
  gtk_widget_set_visible(win, TRUE);
  int id = alloc_slot(W_WINDOW, win);
  g_slots[id].child = box;
  dumpf("window_open id=%d", id);
  return id;
}

void lyn_gui_window_close(int id) {
  Slot *s = slot(id);
  if (!s || s->kind != W_WINDOW) return;
  dumpf("window_close id=%d", id);
  if (!g_dump && s->w) gtk_window_destroy(GTK_WINDOW(s->w));
  s->kind = W_NONE;
  s->w = NULL;
  g_quit = 1;
}

void lyn_gui_window_title(int id, const char *title) {
  Slot *s = slot(id);
  if (!s || s->kind != W_WINDOW) return;
  dumpf("window_title id=%d %s", id, title ? title : "");
  if (!g_dump && s->w) gtk_window_set_title(GTK_WINDOW(s->w), title ? title : "");
}

int lyn_gui_box(int parent, int vertical) {
  lyn_gui_init();
  if (g_dump) {
    int id = alloc_slot(W_BOX, NULL);
    dumpf("box id=%d parent=%d vert=%d", id, parent, vertical);
    return id;
  }
  GtkWidget *p = parent_box(parent);
  if (!p) return 0;
  GtkWidget *box = gtk_box_new(
      vertical ? GTK_ORIENTATION_VERTICAL : GTK_ORIENTATION_HORIZONTAL, 6);
  gtk_widget_set_hexpand(box, TRUE);
  gtk_widget_set_vexpand(box, TRUE);
  gtk_box_append(GTK_BOX(p), box);
  return alloc_slot(W_BOX, box);
}

int lyn_gui_label(int parent, const char *text) {
  lyn_gui_init();
  if (g_dump) {
    int id = alloc_slot(W_LABEL, NULL);
    dumpf("label id=%d %s", id, text ? text : "");
    return id;
  }
  GtkWidget *p = parent_box(parent);
  if (!p) return 0;
  GtkWidget *lab = gtk_label_new(text ? text : "");
  gtk_widget_set_halign(lab, GTK_ALIGN_START);
  gtk_box_append(GTK_BOX(p), lab);
  return alloc_slot(W_LABEL, lab);
}

int lyn_gui_button(int parent, const char *text) {
  lyn_gui_init();
  if (g_dump) {
    int id = alloc_slot(W_BUTTON, NULL);
    dumpf("button id=%d %s", id, text ? text : "");
    return id;
  }
  GtkWidget *p = parent_box(parent);
  if (!p) return 0;
  GtkWidget *btn = gtk_button_new_with_label(text ? text : "OK");
  gtk_box_append(GTK_BOX(p), btn);
  return alloc_slot(W_BUTTON, btn);
}

int lyn_gui_entry(int parent, const char *placeholder) {
  lyn_gui_init();
  if (g_dump) {
    int id = alloc_slot(W_ENTRY, NULL);
    dumpf("entry id=%d", id);
    return id;
  }
  GtkWidget *p = parent_box(parent);
  if (!p) return 0;
  GtkWidget *e = gtk_entry_new();
  if (placeholder)
    gtk_entry_set_placeholder_text(GTK_ENTRY(e), placeholder);
  gtk_widget_set_hexpand(e, TRUE);
  gtk_box_append(GTK_BOX(p), e);
  return alloc_slot(W_ENTRY, e);
}

int lyn_gui_text(int parent) {
  lyn_gui_init();
  if (g_dump) {
    int id = alloc_slot(W_TEXT, NULL);
    dumpf("text id=%d", id);
    return id;
  }
  GtkWidget *p = parent_box(parent);
  if (!p) return 0;
  GtkWidget *view = gtk_text_view_new();
  gtk_text_view_set_monospace(GTK_TEXT_VIEW(view), TRUE);
  gtk_widget_set_vexpand(view, TRUE);
  gtk_widget_set_hexpand(view, TRUE);
  GtkWidget *scroll = gtk_scrolled_window_new();
  gtk_scrolled_window_set_child(GTK_SCROLLED_WINDOW(scroll), view);
  gtk_widget_set_vexpand(scroll, TRUE);
  gtk_box_append(GTK_BOX(p), scroll);
  int id = alloc_slot(W_TEXT, view);
  g_slots[id].child = scroll;
  return id;
}

int lyn_gui_table(int parent, const char *columns_csv) {
  lyn_gui_init();
  int ncols = 1;
  char *copy = columns_csv ? strdup(columns_csv) : strdup("col");
  for (char *c = copy; *c; c++)
    if (*c == ',') ncols++;
  if (g_dump) {
    int id = alloc_slot(W_TABLE, NULL);
    g_slots[id].ncols = ncols;
    dumpf("table id=%d cols=%s", id, copy);
    free(copy);
    return id;
  }
  GtkWidget *p = parent_box(parent);
  if (!p) {
    free(copy);
    return 0;
  }
  GType *types = calloc((size_t)ncols, sizeof(GType));
  for (int i = 0; i < ncols; i++) types[i] = G_TYPE_STRING;
  GtkListStore *store = gtk_list_store_newv(ncols, types);
  free(types);
  GtkWidget *tree = gtk_tree_view_new_with_model(GTK_TREE_MODEL(store));
  g_object_unref(store);
  char *save = copy;
  int col = 0;
  for (char *tok = strtok(copy, ","); tok; tok = strtok(NULL, ","), col++) {
    GtkCellRenderer *r = gtk_cell_renderer_text_new();
    GtkTreeViewColumn *c =
        gtk_tree_view_column_new_with_attributes(tok, r, "text", col, NULL);
    gtk_tree_view_append_column(GTK_TREE_VIEW(tree), c);
  }
  free(save);
  GtkWidget *scroll = gtk_scrolled_window_new();
  gtk_scrolled_window_set_child(GTK_SCROLLED_WINDOW(scroll), tree);
  gtk_widget_set_vexpand(scroll, TRUE);
  gtk_box_append(GTK_BOX(p), scroll);
  int id = alloc_slot(W_TABLE, tree);
  g_slots[id].child = scroll;
  g_slots[id].store = store;
  g_slots[id].ncols = ncols;
  /* store was reffed by tree; keep pointer — tree holds ref */
  g_slots[id].store = GTK_LIST_STORE(gtk_tree_view_get_model(GTK_TREE_VIEW(tree)));
  return id;
}

void lyn_gui_set_text(int id, const char *text) {
  Slot *s = slot(id);
  if (!s) return;
  dumpf("set_text id=%d", id);
  if (g_dump) return;
  if (s->kind == W_LABEL)
    gtk_label_set_text(GTK_LABEL(s->w), text ? text : "");
  else if (s->kind == W_ENTRY)
    gtk_editable_set_text(GTK_EDITABLE(s->w), text ? text : "");
  else if (s->kind == W_BUTTON)
    gtk_button_set_label(GTK_BUTTON(s->w), text ? text : "");
  else if (s->kind == W_TEXT) {
    GtkTextBuffer *buf = gtk_text_view_get_buffer(GTK_TEXT_VIEW(s->w));
    gtk_text_buffer_set_text(buf, text ? text : "", -1);
  }
}

char *lyn_gui_get_text(int id) {
  Slot *s = slot(id);
  if (!s) return strdup("");
  if (g_dump) return strdup("");
  if (s->kind == W_ENTRY)
    return strdup(gtk_editable_get_text(GTK_EDITABLE(s->w)));
  if (s->kind == W_TEXT) {
    GtkTextBuffer *buf = gtk_text_view_get_buffer(GTK_TEXT_VIEW(s->w));
    GtkTextIter a, b;
    gtk_text_buffer_get_bounds(buf, &a, &b);
    return gtk_text_buffer_get_text(buf, &a, &b, FALSE);
  }
  if (s->kind == W_LABEL)
    return strdup(gtk_label_get_text(GTK_LABEL(s->w)));
  return strdup("");
}

void lyn_gui_table_clear(int id) {
  Slot *s = slot(id);
  if (!s || s->kind != W_TABLE) return;
  dumpf("table_clear id=%d", id);
  if (!g_dump && s->store) gtk_list_store_clear(s->store);
}

void lyn_gui_table_add_row(int id, const char *cells_csv) {
  Slot *s = slot(id);
  if (!s || s->kind != W_TABLE) return;
  dumpf("table_add_row id=%d %s", id, cells_csv ? cells_csv : "");
  if (g_dump || !s->store) return;
  char *copy = cells_csv ? strdup(cells_csv) : strdup("");
  GtkTreeIter iter;
  gtk_list_store_append(s->store, &iter);
  int col = 0;
  for (char *tok = strtok(copy, ","); tok && col < s->ncols;
       tok = strtok(NULL, ","), col++) {
    gtk_list_store_set(s->store, &iter, col, tok, -1);
  }
  free(copy);
}

int lyn_gui_style(const char *css) {
  lyn_gui_init();
  dumpf("style bytes=%zu", css ? strlen(css) : 0);
  if (g_dump) return 1;
  if (!g_css) return 0;
  gtk_css_provider_load_from_string(g_css, css ? css : "");
  return 1;
}

void lyn_gui_add_class(int id, const char *klass) {
  Slot *s = slot(id);
  if (!s || !klass) return;
  dumpf("add_class id=%d %s", id, klass);
  if (g_dump || !s->w) return;
  gtk_widget_add_css_class(s->w, klass);
}

void lyn_gui_remove_class(int id, const char *klass) {
  Slot *s = slot(id);
  if (!s || !klass) return;
  dumpf("remove_class id=%d %s", id, klass);
  if (g_dump || !s->w) return;
  gtk_widget_remove_css_class(s->w, klass);
}

int lyn_gui_run(void) {
  lyn_gui_init();
  dumpf("run");
  if (g_dump) return 0;
  while (!g_quit) {
    g_main_context_iteration(NULL, TRUE);
  }
  return 0;
}

int lyn_gui_poll(void) {
  lyn_gui_init();
  if (g_dump) {
    dumpf("poll");
    return 0; /* one-shot quit in dump */
  }
  while (g_main_context_pending(NULL))
    g_main_context_iteration(NULL, FALSE);
  return g_quit ? 0 : 1;
}
