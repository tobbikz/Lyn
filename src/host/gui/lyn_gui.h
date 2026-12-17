/* lyn-gui — desktop host primitives (Linux GTK4). Product API: std/gui.lyn */
#ifndef LYN_GUI_H
#define LYN_GUI_H

#ifdef __cplusplus
extern "C" {
#endif

int lyn_gui_init(void);
void lyn_gui_shutdown(void);

/* Returns window id (>=1), or 0 on failure. */
int lyn_gui_window_open(const char *title, int w, int h);
void lyn_gui_window_close(int id);
void lyn_gui_window_title(int id, const char *title);

/* Layout: parent 0 = window content. Returns widget id. */
int lyn_gui_box(int parent, int vertical /*1=vbox*/);
int lyn_gui_label(int parent, const char *text);
int lyn_gui_button(int parent, const char *text);
int lyn_gui_entry(int parent, const char *placeholder);
int lyn_gui_text(int parent /* multiline console */);
int lyn_gui_table(int parent, const char *columns_csv);

void lyn_gui_set_text(int id, const char *text);
char *lyn_gui_get_text(int id); /* malloc'd; caller free */
void lyn_gui_table_clear(int id);
void lyn_gui_table_add_row(int id, const char *cells_csv);

/* Style = GTK CSS. Animate = add CSS class (use transitions in CSS). */
int lyn_gui_style(const char *css);
void lyn_gui_add_class(int id, const char *klass);
void lyn_gui_remove_class(int id, const char *klass);

/* Blocking run until window closed. Returns 0. */
int lyn_gui_run(void);
/* Non-blocking: process events; returns 0 if should quit. */
int lyn_gui_poll(void);

/* LYN_GUI=dump → no display; log ops to stdout. */
int lyn_gui_is_dump(void);

#ifdef __cplusplus
}
#endif
#endif
