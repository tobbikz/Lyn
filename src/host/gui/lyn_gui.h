/* lyn-gui — own-drawn desktop host. GTK4 is only the Linux window/input shell;
 * cairo + pango paint every pixel. Product API: std/gui.lyn + std/ui.lyn.
 *
 * Wire: one op per line (flat JSON object). Free text that must not be escaped is
 * framed raw:   @<nbytes> {"op":"draw_text",...}\n<nbytes raw bytes>\n
 * The raw bytes become the op's "text" field verbatim (quotes/newlines/unicode safe).
 */
#ifndef LYN_GUI_H
#define LYN_GUI_H

#include <stddef.h>

#ifdef __cplusplus
extern "C" {
#endif

int lyn_gui_init(void);
void lyn_gui_shutdown(void);
int lyn_gui_is_dump(void); /* headless: no window, same logic, PNG snapshot works */

/* Execute one op. Returns 1 ok / 0 error. *reply = malloc'd cell for query ops
 * (or the error text when ok==0), else NULL. *is_query tells the caller whether
 * the op yields a result cell. */
int lyn_gui_exec(const char *json, const char *raw, size_t rawlen, char **reply,
                 int *is_query);

/* Sink for scripts: called once per op. */
typedef void (*LynGuiSink)(void *ud, int op_index, int is_query, int ok,
                           const char *reply);

/* Run a request buffer (framed ops). Returns 0 when `shutdown` was requested. */
int lyn_gui_run_script(const char *buf, size_t len, LynGuiSink sink, void *ud);

/* Pump the native event loop without blocking. */
void lyn_gui_pump(void);

#ifdef __cplusplus
}
#endif
#endif
