/* lyn-gui stub backend — macOS/Windows until native ports (#531). */
#include "lyn_gui.h"
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

static int g_next = 1;

int lyn_gui_is_dump(void) { return 1; }
int lyn_gui_init(void) {
  printf("gui:stub_platform init\n");
  return 1;
}
void lyn_gui_shutdown(void) { printf("gui:stub_platform shutdown\n"); }
int lyn_gui_window_open(const char *title, int w, int h) {
  int id = g_next++;
  printf("gui:stub window_open id=%d %s %dx%d\n", id, title ? title : "", w, h);
  return id;
}
void lyn_gui_window_close(int id) { printf("gui:stub window_close %d\n", id); }
void lyn_gui_window_title(int id, const char *title) {
  (void)id;
  printf("gui:stub title %s\n", title ? title : "");
}
int lyn_gui_box(int parent, int vertical) {
  int id = g_next++;
  printf("gui:stub box %d parent=%d v=%d\n", id, parent, vertical);
  return id;
}
int lyn_gui_label(int parent, const char *text) {
  int id = g_next++;
  (void)parent;
  printf("gui:stub label %d %s\n", id, text ? text : "");
  return id;
}
int lyn_gui_button(int parent, const char *text) {
  int id = g_next++;
  (void)parent;
  printf("gui:stub button %d %s\n", id, text ? text : "");
  return id;
}
int lyn_gui_entry(int parent, const char *placeholder) {
  int id = g_next++;
  (void)parent;
  (void)placeholder;
  printf("gui:stub entry %d\n", id);
  return id;
}
int lyn_gui_text(int parent) {
  int id = g_next++;
  (void)parent;
  printf("gui:stub text %d\n", id);
  return id;
}
int lyn_gui_table(int parent, const char *columns_csv) {
  int id = g_next++;
  (void)parent;
  printf("gui:stub table %d %s\n", id, columns_csv ? columns_csv : "");
  return id;
}
int lyn_gui_menubar(int parent) {
  int id = g_next++;
  printf("gui:stub menubar %d p=%d\n", id, parent);
  return id;
}
int lyn_gui_menu(int menubar, const char *label) {
  int id = g_next++;
  printf("gui:stub menu %d bar=%d %s\n", id, menubar, label ? label : "");
  return id;
}
int lyn_gui_menu_item(int menu, const char *label) {
  int id = g_next++;
  printf("gui:stub menu_item %d m=%d %s\n", id, menu, label ? label : "");
  return id;
}
int lyn_gui_toolbar(int parent) {
  int id = g_next++;
  printf("gui:stub toolbar %d p=%d\n", id, parent);
  return id;
}
int lyn_gui_tool_button(int toolbar, const char *label) {
  int id = g_next++;
  printf("gui:stub tool_button %d tb=%d %s\n", id, toolbar, label ? label : "");
  return id;
}
int lyn_gui_notebook(int parent) {
  int id = g_next++;
  printf("gui:stub notebook %d p=%d\n", id, parent);
  return id;
}
int lyn_gui_tab(int notebook, const char *title) {
  int id = g_next++;
  printf("gui:stub tab %d nb=%d %s\n", id, notebook, title ? title : "");
  return id;
}
int lyn_gui_paned(int parent, int horizontal) {
  int id = g_next++;
  printf("gui:stub paned %d p=%d h=%d\n", id, parent, horizontal);
  return id;
}
int lyn_gui_paned_box(int paned, int which) {
  int id = g_next++;
  printf("gui:stub paned_box %d paned=%d which=%d\n", id, paned, which);
  return id;
}
int lyn_gui_tree(int parent, const char *columns_csv) {
  int id = g_next++;
  (void)parent;
  printf("gui:stub tree %d %s\n", id, columns_csv ? columns_csv : "");
  return id;
}
int lyn_gui_tree_add(int tree, int parent_row, const char *cells_csv) {
  int id = g_next++;
  printf("gui:stub tree_add %d t=%d pr=%d %s\n", id, tree, parent_row,
         cells_csv ? cells_csv : "");
  return id;
}
int lyn_gui_check(int parent, const char *label, int checked) {
  int id = g_next++;
  (void)parent;
  printf("gui:stub check %d %s %d\n", id, label ? label : "", checked);
  return id;
}
int lyn_gui_combo(int parent, const char *items_csv) {
  int id = g_next++;
  (void)parent;
  printf("gui:stub combo %d %s\n", id, items_csv ? items_csv : "");
  return id;
}
int lyn_gui_progress(int parent) {
  int id = g_next++;
  (void)parent;
  printf("gui:stub progress %d\n", id);
  return id;
}
void lyn_gui_progress_set(int id, double frac) {
  printf("gui:stub progress_set %d %f\n", id, frac);
}
int lyn_gui_status(int parent, const char *text) {
  int id = g_next++;
  (void)parent;
  printf("gui:stub status %d %s\n", id, text ? text : "");
  return id;
}
int lyn_gui_alert(const char *title, const char *msg) {
  printf("gui:stub alert %s %s\n", title ? title : "", msg ? msg : "");
  return 1;
}
char *lyn_gui_file_open(const char *title) {
  (void)title;
  return strdup("/tmp/lyn_gui_dump_open.sql");
}
char *lyn_gui_file_save(const char *title) {
  (void)title;
  return strdup("/tmp/lyn_gui_dump_save.sql");
}
void lyn_gui_set_text(int id, const char *text) {
  printf("gui:stub set_text %d\n", id);
  (void)text;
}
char *lyn_gui_get_text(int id) {
  (void)id;
  return strdup("");
}
int lyn_gui_get_active(int id) {
  (void)id;
  return 0;
}
void lyn_gui_set_active(int id, int active) {
  printf("gui:stub set_active %d %d\n", id, active);
}
void lyn_gui_table_clear(int id) { printf("gui:stub table_clear %d\n", id); }
void lyn_gui_table_add_row(int id, const char *cells_csv) {
  printf("gui:stub table_add_row %d %s\n", id, cells_csv ? cells_csv : "");
}
int lyn_gui_style(const char *css) {
  printf("gui:stub style bytes=%zu\n", css ? strlen(css) : 0);
  return 1;
}
void lyn_gui_add_class(int id, const char *klass) {
  printf("gui:stub add_class %d %s\n", id, klass ? klass : "");
}
void lyn_gui_remove_class(int id, const char *klass) {
  printf("gui:stub remove_class %d %s\n", id, klass ? klass : "");
}
int lyn_gui_run(void) { return 0; }
int lyn_gui_poll(LynGuiEvent *out, int max, int *n_out) {
  if (n_out) *n_out = 0;
  (void)out;
  (void)max;
  return 0;
}
