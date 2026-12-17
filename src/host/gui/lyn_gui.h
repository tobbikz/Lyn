/* lyn-gui — desktop host primitives (Linux GTK4). Product API: std/gui.lyn */
#ifndef LYN_GUI_H
#define LYN_GUI_H

#ifdef __cplusplus
extern "C" {
#endif

typedef struct {
  char type[32];   /* clicked | changed | selected | activated | quit */
  int id;
  char detail[256];
} LynGuiEvent;

int lyn_gui_init(void);
void lyn_gui_shutdown(void);

int lyn_gui_window_open(const char *title, int w, int h);
void lyn_gui_window_close(int id);
void lyn_gui_window_title(int id, const char *title);

/* Layout: parent 0 = window body. Returns widget id. */
int lyn_gui_box(int parent, int vertical /*1=vbox*/);
int lyn_gui_label(int parent, const char *text);
int lyn_gui_button(int parent, const char *text);
int lyn_gui_entry(int parent, const char *placeholder);
int lyn_gui_text(int parent /* multiline */);
int lyn_gui_table(int parent, const char *columns_csv);

/* Studio chrome */
int lyn_gui_menubar(int parent);
int lyn_gui_menu(int menubar, const char *label);
int lyn_gui_menu_item(int menu, const char *label);
int lyn_gui_toolbar(int parent);
int lyn_gui_tool_button(int toolbar, const char *label);
int lyn_gui_notebook(int parent);
int lyn_gui_tab(int notebook, const char *title); /* returns page box id */
int lyn_gui_paned(int parent, int horizontal /*1=h*/);
int lyn_gui_paned_box(int paned, int which /*0=start 1=end*/);
int lyn_gui_tree(int parent, const char *columns_csv);
int lyn_gui_tree_add(int tree, int parent_row /*-1=root*/, const char *cells_csv);
int lyn_gui_check(int parent, const char *label, int checked);
int lyn_gui_combo(int parent, const char *items_csv);
int lyn_gui_progress(int parent);
void lyn_gui_progress_set(int id, double frac /*0..1*/);
int lyn_gui_status(int parent, const char *text);

/* Dialogs — dump returns canned ok/path; interactive uses GTK dialogs. */
int lyn_gui_alert(const char *title, const char *msg); /* 1=ok */
char *lyn_gui_file_open(const char *title); /* malloc'd path; "" if cancel */
char *lyn_gui_file_save(const char *title);

void lyn_gui_set_text(int id, const char *text);
char *lyn_gui_get_text(int id); /* malloc'd; caller free */
int lyn_gui_get_active(int id); /* check/combo index or 0/1 */
void lyn_gui_set_active(int id, int active);
void lyn_gui_table_clear(int id);
void lyn_gui_table_add_row(int id, const char *cells_csv);

int lyn_gui_style(const char *css);
void lyn_gui_add_class(int id, const char *klass);
void lyn_gui_remove_class(int id, const char *klass);

int lyn_gui_run(void);
/* Process GTK + drain up to max events into out. Returns live (1) or quit (0). */
int lyn_gui_poll(LynGuiEvent *out, int max, int *n_out);

int lyn_gui_is_dump(void);

#ifdef __cplusplus
}
#endif
#endif
