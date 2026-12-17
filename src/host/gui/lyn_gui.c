/* lyn-gui Linux backend — GTK4 Studio chrome + event queue. */
#include "lyn_gui.h"

#include <gtk/gtk.h>
#include <stdlib.h>
#include <string.h>
#include <stdio.h>
#include <stdarg.h>
#include <stdint.h>

#define LYN_GUI_MAX 512
#define LYN_GUI_EVQ 128

typedef enum {
  W_NONE = 0,
  W_WINDOW,
  W_BOX,
  W_LABEL,
  W_BUTTON,
  W_ENTRY,
  W_TEXT,
  W_TABLE,
  W_MENUBAR,
  W_MENU,
  W_MENU_ITEM,
  W_TOOLBAR,
  W_TOOL_BTN,
  W_NOTEBOOK,
  W_TAB,
  W_PANED,
  W_TREE,
  W_CHECK,
  W_COMBO,
  W_PROGRESS,
  W_STATUS
} WKind;

typedef struct {
  WKind kind;
  GtkWidget *w;
  GtkWidget *child; /* body / scroll / popover box */
  GtkListStore *store;
  GtkTreeStore *tstore;
  GtkTreeIter titer;
  int has_titer;
  int ncols;
  int paned_next; /* 0=start 1=end for next pack helper */
} Slot;

static Slot g_slots[LYN_GUI_MAX];
static int g_next = 1;
static int g_inited = 0;
static int g_dump = 0;
static int g_quit = 0;
static GtkCssProvider *g_css = NULL;
static LynGuiEvent g_evq[LYN_GUI_EVQ];
static int g_ev_head = 0, g_ev_tail = 0;

static void dumpf(const char *fmt, ...) {
  if (!g_dump) return;
  va_list ap;
  va_start(ap, fmt);
  fputs("gui:", stdout);
  vfprintf(stdout, fmt, ap);
  fputc('\n', stdout);
  va_end(ap);
}

static void push_ev(const char *type, int id, const char *detail) {
  int next = (g_ev_tail + 1) % LYN_GUI_EVQ;
  if (next == g_ev_head) g_ev_head = (g_ev_head + 1) % LYN_GUI_EVQ; /* drop oldest */
  LynGuiEvent *e = &g_evq[g_ev_tail];
  snprintf(e->type, sizeof e->type, "%s", type ? type : "");
  e->id = id;
  snprintf(e->detail, sizeof e->detail, "%s", detail ? detail : "");
  g_ev_tail = next;
  dumpf("event type=%s id=%d %s", type, id, detail ? detail : "");
}

static int alloc_slot(WKind k, GtkWidget *w) {
  if (g_next >= LYN_GUI_MAX) return 0;
  int id = g_next++;
  memset(&g_slots[id], 0, sizeof(Slot));
  g_slots[id].kind = k;
  g_slots[id].w = w;
  return id;
}

static Slot *slot(int id) {
  if (id <= 0 || id >= g_next) return NULL;
  if (g_slots[id].kind == W_NONE) return NULL;
  return &g_slots[id];
}

static GtkWidget *parent_box(int parent) {
  if (parent == 0) {
    for (int i = 1; i < g_next; i++) {
      if (g_slots[i].kind == W_WINDOW && g_slots[i].child)
        return g_slots[i].child;
    }
    return NULL;
  }
  Slot *s = slot(parent);
  if (!s) return NULL;
  switch (s->kind) {
  case W_BOX:
  case W_TAB:
  case W_MENUBAR:
  case W_TOOLBAR:
  case W_MENU:
    return s->w;
  case W_WINDOW:
    return s->child;
  default:
    return NULL;
  }
}

static void on_destroy(GtkWidget *w, gpointer data) {
  (void)w;
  (void)data;
  g_quit = 1;
  push_ev("quit", 0, "");
}

static void on_clicked(GtkButton *btn, gpointer data) {
  (void)btn;
  int id = (int)(intptr_t)data;
  push_ev("clicked", id, "");
}

static void on_check_toggled(GtkCheckButton *b, gpointer data) {
  int id = (int)(intptr_t)data;
  int on = gtk_check_button_get_active(b) ? 1 : 0;
  char d[16];
  snprintf(d, sizeof d, "%d", on);
  push_ev("changed", id, d);
}

static void on_entry_changed(GtkEditable *e, gpointer data) {
  (void)e;
  push_ev("changed", (int)(intptr_t)data, "");
}

static void on_combo_selected(GObject *obj, GParamSpec *pspec, gpointer data) {
  (void)obj;
  (void)pspec;
  int id = (int)(intptr_t)data;
  Slot *s = slot(id);
  int idx = 0;
  if (s && s->w) idx = gtk_drop_down_get_selected(GTK_DROP_DOWN(s->w));
  char d[16];
  snprintf(d, sizeof d, "%d", idx);
  push_ev("changed", id, d);
}

static void on_tree_sel(GtkTreeSelection *sel, gpointer data) {
  int id = (int)(intptr_t)data;
  GtkTreeModel *model = NULL;
  GtkTreeIter iter;
  char path[64] = "";
  if (gtk_tree_selection_get_selected(sel, &model, &iter)) {
    GtkTreePath *p = gtk_tree_model_get_path(model, &iter);
    char *s = gtk_tree_path_to_string(p);
    if (s) {
      snprintf(path, sizeof path, "%s", s);
      g_free(s);
    }
    gtk_tree_path_free(p);
  }
  push_ev("selected", id, path);
}

int lyn_gui_is_dump(void) { return g_dump; }

int lyn_gui_init(void) {
  if (g_inited) return 1;
  const char *env = getenv("LYN_GUI");
  if (env && strcmp(env, "dump") == 0) g_dump = 1;
  if (!g_dump) {
    gtk_init();
    g_css = gtk_css_provider_new();
    /* USER beats Adwaita so product themes (e.g. Zap iOS-clean) actually stick. */
    gtk_style_context_add_provider_for_display(
        gdk_display_get_default(), GTK_STYLE_PROVIDER(g_css),
        GTK_STYLE_PROVIDER_PRIORITY_USER);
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
  gtk_window_set_default_size(GTK_WINDOW(win), w > 0 ? w : 1100, h > 0 ? h : 720);
  gtk_widget_add_css_class(win, "lyn-app");
  GtkWidget *root = gtk_box_new(GTK_ORIENTATION_VERTICAL, 18);
  gtk_widget_add_css_class(root, "lyn-root");
  gtk_widget_set_margin_start(root, 28);
  gtk_widget_set_margin_end(root, 28);
  gtk_widget_set_margin_top(root, 24);
  gtk_widget_set_margin_bottom(root, 22);
  gtk_window_set_child(GTK_WINDOW(win), root);
  g_signal_connect(win, "destroy", G_CALLBACK(on_destroy), NULL);
  gtk_widget_set_visible(win, TRUE);
  int id = alloc_slot(W_WINDOW, win);
  g_slots[id].child = root;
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
  push_ev("quit", id, "");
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
      vertical ? GTK_ORIENTATION_VERTICAL : GTK_ORIENTATION_HORIZONTAL, 10);
  gtk_widget_set_hexpand(box, TRUE);
  gtk_widget_set_vexpand(box, TRUE);
  gtk_widget_set_margin_start(box, 6);
  gtk_widget_set_margin_end(box, 6);
  gtk_widget_set_margin_top(box, 4);
  gtk_widget_set_margin_bottom(box, 4);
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
  int id = alloc_slot(W_BUTTON, btn);
  g_signal_connect(btn, "clicked", G_CALLBACK(on_clicked), (gpointer)(intptr_t)id);
  gtk_box_append(GTK_BOX(p), btn);
  return id;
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
  if (placeholder) gtk_entry_set_placeholder_text(GTK_ENTRY(e), placeholder);
  gtk_widget_set_hexpand(e, TRUE);
  int id = alloc_slot(W_ENTRY, e);
  g_signal_connect(e, "changed", G_CALLBACK(on_entry_changed), (gpointer)(intptr_t)id);
  gtk_box_append(GTK_BOX(p), e);
  return id;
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
  g_slots[id].ncols = ncols;
  g_slots[id].store = GTK_LIST_STORE(gtk_tree_view_get_model(GTK_TREE_VIEW(tree)));
  GtkTreeSelection *sel = gtk_tree_view_get_selection(GTK_TREE_VIEW(tree));
  g_signal_connect(sel, "changed", G_CALLBACK(on_tree_sel), (gpointer)(intptr_t)id);
  return id;
}

/* ---- Studio chrome ---- */

int lyn_gui_menubar(int parent) {
  lyn_gui_init();
  if (g_dump) {
    int id = alloc_slot(W_MENUBAR, NULL);
    dumpf("menubar id=%d parent=%d", id, parent);
    return id;
  }
  GtkWidget *p = parent_box(parent);
  if (!p) return 0;
  GtkWidget *bar = gtk_box_new(GTK_ORIENTATION_HORIZONTAL, 6);
  gtk_widget_add_css_class(bar, "menubar");
  gtk_box_append(GTK_BOX(p), bar);
  return alloc_slot(W_MENUBAR, bar);
}

int lyn_gui_menu(int menubar, const char *label) {
  lyn_gui_init();
  if (g_dump) {
    int id = alloc_slot(W_MENU, NULL);
    dumpf("menu id=%d bar=%d %s", id, menubar, label ? label : "");
    return id;
  }
  Slot *mb = slot(menubar);
  if (!mb || mb->kind != W_MENUBAR || !mb->w) return 0;
  GtkWidget *box = gtk_box_new(GTK_ORIENTATION_VERTICAL, 0);
  GtkWidget *pop = gtk_popover_new();
  gtk_popover_set_child(GTK_POPOVER(pop), box);
  GtkWidget *btn = gtk_menu_button_new();
  gtk_menu_button_set_label(GTK_MENU_BUTTON(btn), label ? label : "Menu");
  gtk_menu_button_set_popover(GTK_MENU_BUTTON(btn), pop);
  gtk_widget_add_css_class(btn, "flat");
  gtk_box_append(GTK_BOX(mb->w), btn);
  int id = alloc_slot(W_MENU, box);
  g_slots[id].child = btn;
  return id;
}

int lyn_gui_menu_item(int menu, const char *label) {
  lyn_gui_init();
  if (g_dump) {
    int id = alloc_slot(W_MENU_ITEM, NULL);
    dumpf("menu_item id=%d menu=%d %s", id, menu, label ? label : "");
    return id;
  }
  Slot *m = slot(menu);
  if (!m || m->kind != W_MENU || !m->w) return 0;
  GtkWidget *btn = gtk_button_new_with_label(label ? label : "Item");
  gtk_widget_add_css_class(btn, "flat");
  int id = alloc_slot(W_MENU_ITEM, btn);
  g_signal_connect(btn, "clicked", G_CALLBACK(on_clicked), (gpointer)(intptr_t)id);
  gtk_box_append(GTK_BOX(m->w), btn);
  return id;
}

int lyn_gui_toolbar(int parent) {
  lyn_gui_init();
  if (g_dump) {
    int id = alloc_slot(W_TOOLBAR, NULL);
    dumpf("toolbar id=%d parent=%d", id, parent);
    return id;
  }
  GtkWidget *p = parent_box(parent);
  if (!p) return 0;
  GtkWidget *bar = gtk_box_new(GTK_ORIENTATION_HORIZONTAL, 10);
  gtk_widget_add_css_class(bar, "toolbar");
  gtk_widget_set_margin_start(bar, 0);
  gtk_widget_set_margin_end(bar, 0);
  gtk_widget_set_margin_top(bar, 8);
  gtk_widget_set_margin_bottom(bar, 8);
  gtk_box_append(GTK_BOX(p), bar);
  return alloc_slot(W_TOOLBAR, bar);
}

int lyn_gui_tool_button(int toolbar, const char *label) {
  lyn_gui_init();
  if (g_dump) {
    int id = alloc_slot(W_TOOL_BTN, NULL);
    dumpf("tool_button id=%d tb=%d %s", id, toolbar, label ? label : "");
    return id;
  }
  Slot *tb = slot(toolbar);
  if (!tb || tb->kind != W_TOOLBAR || !tb->w) return 0;
  GtkWidget *btn = gtk_button_new_with_label(label ? label : "Go");
  int id = alloc_slot(W_TOOL_BTN, btn);
  g_signal_connect(btn, "clicked", G_CALLBACK(on_clicked), (gpointer)(intptr_t)id);
  gtk_box_append(GTK_BOX(tb->w), btn);
  return id;
}

int lyn_gui_notebook(int parent) {
  lyn_gui_init();
  if (g_dump) {
    int id = alloc_slot(W_NOTEBOOK, NULL);
    dumpf("notebook id=%d parent=%d", id, parent);
    return id;
  }
  GtkWidget *p = parent_box(parent);
  if (!p) return 0;
  GtkWidget *nb = gtk_notebook_new();
  gtk_widget_set_hexpand(nb, TRUE);
  gtk_widget_set_vexpand(nb, TRUE);
  gtk_box_append(GTK_BOX(p), nb);
  return alloc_slot(W_NOTEBOOK, nb);
}

int lyn_gui_tab(int notebook, const char *title) {
  lyn_gui_init();
  if (g_dump) {
    int id = alloc_slot(W_TAB, NULL);
    dumpf("tab id=%d nb=%d %s", id, notebook, title ? title : "");
    return id;
  }
  Slot *nb = slot(notebook);
  if (!nb || nb->kind != W_NOTEBOOK || !nb->w) return 0;
  GtkWidget *page = gtk_box_new(GTK_ORIENTATION_VERTICAL, 4);
  gtk_widget_set_hexpand(page, TRUE);
  gtk_widget_set_vexpand(page, TRUE);
  GtkWidget *lab = gtk_label_new(title ? title : "Tab");
  gtk_notebook_append_page(GTK_NOTEBOOK(nb->w), page, lab);
  return alloc_slot(W_TAB, page);
}

int lyn_gui_paned(int parent, int horizontal) {
  lyn_gui_init();
  if (g_dump) {
    int id = alloc_slot(W_PANED, NULL);
    dumpf("paned id=%d parent=%d h=%d", id, parent, horizontal);
    return id;
  }
  GtkWidget *p = parent_box(parent);
  if (!p) return 0;
  GtkWidget *paned = gtk_paned_new(horizontal ? GTK_ORIENTATION_HORIZONTAL
                                              : GTK_ORIENTATION_VERTICAL);
  gtk_widget_set_hexpand(paned, TRUE);
  gtk_widget_set_vexpand(paned, TRUE);
  gtk_box_append(GTK_BOX(p), paned);
  int id = alloc_slot(W_PANED, paned);
  g_slots[id].paned_next = 0;
  return id;
}

int lyn_gui_paned_box(int paned, int which) {
  lyn_gui_init();
  if (g_dump) {
    int id = alloc_slot(W_BOX, NULL);
    dumpf("paned_box id=%d paned=%d which=%d", id, paned, which);
    return id;
  }
  Slot *pn = slot(paned);
  if (!pn || pn->kind != W_PANED || !pn->w) return 0;
  GtkWidget *box = gtk_box_new(GTK_ORIENTATION_VERTICAL, 4);
  gtk_widget_set_hexpand(box, TRUE);
  gtk_widget_set_vexpand(box, TRUE);
  if (which == 0)
    gtk_paned_set_start_child(GTK_PANED(pn->w), box);
  else
    gtk_paned_set_end_child(GTK_PANED(pn->w), box);
  return alloc_slot(W_BOX, box);
}

int lyn_gui_tree(int parent, const char *columns_csv) {
  lyn_gui_init();
  int ncols = 1;
  char *copy = columns_csv ? strdup(columns_csv) : strdup("name");
  for (char *c = copy; *c; c++)
    if (*c == ',') ncols++;
  if (g_dump) {
    int id = alloc_slot(W_TREE, NULL);
    g_slots[id].ncols = ncols;
    dumpf("tree id=%d cols=%s", id, copy);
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
  GtkTreeStore *store = gtk_tree_store_newv(ncols, types);
  free(types);
  GtkWidget *view = gtk_tree_view_new_with_model(GTK_TREE_MODEL(store));
  g_object_unref(store);
  char *save = copy;
  int col = 0;
  for (char *tok = strtok(copy, ","); tok; tok = strtok(NULL, ","), col++) {
    GtkCellRenderer *r = gtk_cell_renderer_text_new();
    GtkTreeViewColumn *c =
        gtk_tree_view_column_new_with_attributes(tok, r, "text", col, NULL);
    gtk_tree_view_append_column(GTK_TREE_VIEW(view), c);
  }
  free(save);
  GtkWidget *scroll = gtk_scrolled_window_new();
  gtk_scrolled_window_set_child(GTK_SCROLLED_WINDOW(scroll), view);
  gtk_widget_set_vexpand(scroll, TRUE);
  gtk_box_append(GTK_BOX(p), scroll);
  int id = alloc_slot(W_TREE, view);
  g_slots[id].child = scroll;
  g_slots[id].ncols = ncols;
  g_slots[id].tstore = GTK_TREE_STORE(gtk_tree_view_get_model(GTK_TREE_VIEW(view)));
  GtkTreeSelection *sel = gtk_tree_view_get_selection(GTK_TREE_VIEW(view));
  g_signal_connect(sel, "changed", G_CALLBACK(on_tree_sel), (gpointer)(intptr_t)id);
  return id;
}

int lyn_gui_tree_add(int tree, int parent_row, const char *cells_csv) {
  Slot *s = slot(tree);
  if (!s || s->kind != W_TREE) return 0;
  dumpf("tree_add tree=%d parent_row=%d %s", tree, parent_row, cells_csv ? cells_csv : "");
  if (g_dump) {
    int id = alloc_slot(W_TREE, NULL); /* synthetic row id in dump */
    return id;
  }
  if (!s->tstore) return 0;
  GtkTreeIter parent_iter, iter;
  GtkTreeIter *pp = NULL;
  if (parent_row > 0) {
    Slot *pr = slot(parent_row);
    if (pr && pr->has_titer) {
      parent_iter = pr->titer;
      pp = &parent_iter;
    }
  }
  gtk_tree_store_append(s->tstore, &iter, pp);
  char *copy = cells_csv ? strdup(cells_csv) : strdup("");
  int col = 0;
  for (char *tok = strtok(copy, ","); tok && col < s->ncols;
       tok = strtok(NULL, ","), col++) {
    gtk_tree_store_set(s->tstore, &iter, col, tok, -1);
  }
  free(copy);
  int id = alloc_slot(W_TREE, NULL);
  g_slots[id].tstore = s->tstore;
  g_slots[id].titer = iter;
  g_slots[id].has_titer = 1;
  g_slots[id].ncols = s->ncols;
  return id;
}

int lyn_gui_check(int parent, const char *label, int checked) {
  lyn_gui_init();
  if (g_dump) {
    int id = alloc_slot(W_CHECK, NULL);
    dumpf("check id=%d %s checked=%d", id, label ? label : "", checked);
    return id;
  }
  GtkWidget *p = parent_box(parent);
  if (!p) return 0;
  GtkWidget *c = gtk_check_button_new_with_label(label ? label : "");
  gtk_check_button_set_active(GTK_CHECK_BUTTON(c), checked ? TRUE : FALSE);
  int id = alloc_slot(W_CHECK, c);
  g_signal_connect(c, "toggled", G_CALLBACK(on_check_toggled), (gpointer)(intptr_t)id);
  gtk_box_append(GTK_BOX(p), c);
  return id;
}

int lyn_gui_combo(int parent, const char *items_csv) {
  lyn_gui_init();
  if (g_dump) {
    int id = alloc_slot(W_COMBO, NULL);
    dumpf("combo id=%d %s", id, items_csv ? items_csv : "");
    return id;
  }
  GtkWidget *p = parent_box(parent);
  if (!p) return 0;
  int n = 1;
  char *copy = items_csv ? strdup(items_csv) : strdup("a");
  for (char *c = copy; *c; c++)
    if (*c == ',') n++;
  const char **strs = calloc((size_t)n + 1, sizeof(char *));
  int i = 0;
  for (char *tok = strtok(copy, ","); tok && i < n; tok = strtok(NULL, ","), i++)
    strs[i] = tok;
  GtkWidget *dd = gtk_drop_down_new_from_strings(strs);
  free(strs);
  free(copy);
  int id = alloc_slot(W_COMBO, dd);
  g_signal_connect(dd, "notify::selected", G_CALLBACK(on_combo_selected),
                   (gpointer)(intptr_t)id);
  gtk_box_append(GTK_BOX(p), dd);
  return id;
}

int lyn_gui_progress(int parent) {
  lyn_gui_init();
  if (g_dump) {
    int id = alloc_slot(W_PROGRESS, NULL);
    dumpf("progress id=%d", id);
    return id;
  }
  GtkWidget *p = parent_box(parent);
  if (!p) return 0;
  GtkWidget *pb = gtk_progress_bar_new();
  gtk_widget_set_hexpand(pb, TRUE);
  gtk_box_append(GTK_BOX(p), pb);
  return alloc_slot(W_PROGRESS, pb);
}

void lyn_gui_progress_set(int id, double frac) {
  Slot *s = slot(id);
  if (!s || s->kind != W_PROGRESS) return;
  if (frac < 0) frac = 0;
  if (frac > 1) frac = 1;
  dumpf("progress_set id=%d %f", id, frac);
  if (!g_dump && s->w) gtk_progress_bar_set_fraction(GTK_PROGRESS_BAR(s->w), frac);
}

int lyn_gui_status(int parent, const char *text) {
  lyn_gui_init();
  if (g_dump) {
    int id = alloc_slot(W_STATUS, NULL);
    dumpf("status id=%d %s", id, text ? text : "");
    return id;
  }
  GtkWidget *p = parent_box(parent);
  if (!p) return 0;
  GtkWidget *lab = gtk_label_new(text ? text : "Ready");
  gtk_widget_set_halign(lab, GTK_ALIGN_START);
  gtk_widget_add_css_class(lab, "statusbar");
  gtk_box_append(GTK_BOX(p), lab);
  return alloc_slot(W_STATUS, lab);
}

int lyn_gui_alert(const char *title, const char *msg) {
  lyn_gui_init();
  dumpf("alert %s %s", title ? title : "", msg ? msg : "");
  if (g_dump) return 1;
  GtkAlertDialog *d = gtk_alert_dialog_new("%s", msg ? msg : "");
  gtk_alert_dialog_set_modal(d, TRUE);
  if (title) gtk_alert_dialog_set_detail(d, title);
  /* Best-effort sync-ish: show and return ok without blocking forever in CI. */
  gtk_alert_dialog_show(d, NULL);
  g_object_unref(d);
  return 1;
}

char *lyn_gui_file_open(const char *title) {
  lyn_gui_init();
  dumpf("file_open %s", title ? title : "");
  if (g_dump) return strdup("/tmp/lyn_gui_dump_open.sql");
  (void)title;
  /* Interactive file dialogs are async in GTK4; Studio apps can deepen later. */
  return strdup("");
}

char *lyn_gui_file_save(const char *title) {
  lyn_gui_init();
  dumpf("file_save %s", title ? title : "");
  if (g_dump) return strdup("/tmp/lyn_gui_dump_save.sql");
  (void)title;
  return strdup("");
}

void lyn_gui_set_text(int id, const char *text) {
  Slot *s = slot(id);
  if (!s) return;
  dumpf("set_text id=%d", id);
  if (g_dump) return;
  if (s->kind == W_LABEL || s->kind == W_STATUS)
    gtk_label_set_text(GTK_LABEL(s->w), text ? text : "");
  else if (s->kind == W_ENTRY)
    gtk_editable_set_text(GTK_EDITABLE(s->w), text ? text : "");
  else if (s->kind == W_BUTTON || s->kind == W_TOOL_BTN || s->kind == W_MENU_ITEM)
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
  if (s->kind == W_LABEL || s->kind == W_STATUS)
    return strdup(gtk_label_get_text(GTK_LABEL(s->w)));
  return strdup("");
}

int lyn_gui_get_active(int id) {
  Slot *s = slot(id);
  if (!s || g_dump) return 0;
  if (s->kind == W_CHECK)
    return gtk_check_button_get_active(GTK_CHECK_BUTTON(s->w)) ? 1 : 0;
  if (s->kind == W_COMBO)
    return (int)gtk_drop_down_get_selected(GTK_DROP_DOWN(s->w));
  return 0;
}

void lyn_gui_set_active(int id, int active) {
  Slot *s = slot(id);
  if (!s) return;
  dumpf("set_active id=%d %d", id, active);
  if (g_dump) return;
  if (s->kind == W_CHECK)
    gtk_check_button_set_active(GTK_CHECK_BUTTON(s->w), active ? TRUE : FALSE);
  else if (s->kind == W_COMBO)
    gtk_drop_down_set_selected(GTK_DROP_DOWN(s->w), (guint)active);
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
  while (!g_quit) g_main_context_iteration(NULL, TRUE);
  return 0;
}

int lyn_gui_poll(LynGuiEvent *out, int max, int *n_out) {
  lyn_gui_init();
  if (!g_dump) {
    while (g_main_context_pending(NULL))
      g_main_context_iteration(NULL, FALSE);
  } else {
    dumpf("poll");
  }
  int n = 0;
  if (out && max > 0) {
    while (g_ev_head != g_ev_tail && n < max) {
      out[n++] = g_evq[g_ev_head];
      g_ev_head = (g_ev_head + 1) % LYN_GUI_EVQ;
    }
  } else {
    g_ev_head = g_ev_tail; /* drain */
  }
  if (n_out) *n_out = n;
  if (g_dump) return 0;
  return g_quit ? 0 : 1;
}
