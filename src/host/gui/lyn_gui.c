/* lyn-gui host: window/input shell (GTK4, optional) + cairo/pango own-drawn canvas.
 *
 * Immediate-mode paint list + retained interaction state (regions, focus, scroll,
 * edit models). Product layout/theme/logic stays in .lyn; this file is primitives.
 * Build -DLYN_GUI_NO_GTK for the headless backend (same logic, PNG snapshot).
 */
#define _GNU_SOURCE
#include "lyn_gui.h"

#include <cairo.h>
#include <glib.h>
#include <math.h>
#include <pango/pangocairo.h>
#include <stdarg.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <strings.h>

#ifndef LYN_GUI_NO_GTK
#include <gtk/gtk.h>
#endif

#define MAX_SLOTS 16
#define MAX_EDITS 64
#define MAX_SCROLLS 64
#define MAX_CMDS (1 << 17)
#define MAX_TEXT 65536
#define MAX_UNDO 100
#define EVQ 512
#define NAMELEN 48
#define EDGE 6

typedef struct {
  double r, g, b, a;
} Col;

typedef enum {
  D_FILL = 1, D_RECT, D_ROUND, D_CIRCLE, D_LINE, D_GRAD, D_SHADOW, D_TEXT, D_IMAGE,
  D_CLIP, D_UNCLIP, D_EDIT, D_SCROLL_BEGIN, D_SCROLL_END, D_GROUP_BEGIN, D_GROUP_END
} DK;

typedef struct {
  DK kind;
  int x, y, w, h, x2, y2, r, size, filled, mono, width, vertical, blur, weight, align;
  Col c[4]; /* normal, hover, pressed, focus  (grad: stops; edit: text,sel,caret,ph) */
  Col hl[6]; /* edit only: sql keyword, string, number, comment, gutter text, current-line bg */
  int lang, gutter, pw;
  short rx, ry, ra; /* animated register (index+1) added to x / y / group alpha; 0 = none */
  unsigned has;
  char on[NAMELEN];
  char name[NAMELEN];
  char *text;
} Cmd;

typedef enum { R_AREA = 0, R_BUTTON, R_DRAG, R_EDIT, R_SCROLL, R_NONE } RK;

typedef struct {
  char name[NAMELEN];
  int x, y, w, h;
  RK kind;
  int focusable;
  char cursor[24];
  char act[8];
  char in_[NAMELEN];
} Region;

typedef struct {
  char name[NAMELEN];
  int used;
  int x, y, w, h;
  double off, offx;
  int content, contentw;
  Col bar, barh;
} ScrollSt;

typedef struct {
  char *t;
  int caret;
} Snap;

typedef struct {
  char name[NAMELEN];
  int used;
  GString *t;
  int caret, anchor;
  int multiline, readonly, grab;
  double sx, sy;
  int vx, vy, vw, vh;
  int cpx, cpy, cph; /* caret box in canvas coordinates (updated every paint) */
  int size, mono, weight;
  int pw; /* password field: the layout shows one '*' per byte */
  int reveal;
  double pref_x;
  int pref_ok;
  char last_op;
  Snap undo[MAX_UNDO], redo[MAX_UNDO];
  int nundo, nredo;
  char *pre;
  int pre_cursor;
} Edit;

typedef struct {
  int kind; /* 0 none 1 window 2 canvas */
  int win, canvas;
  gpointer w, area, im;
  int decorated, maximized, fullscreen;
  Cmd *cmds;
  int ncmds, cap, dropped, truncated;
  Region *regs;
  int nregs, capr;
  int cw, ch, scale;
  int mx, my, down, btn, mods;
  char hover[NAMELEN], pressed[NAMELEN], focus[NAMELEN], scr_drag[NAMELEN];
  char cursor[24];
  double scr_grab;
  int sel_drag, npress;
  int min_w, min_h;
  unsigned tick, idle_ticks; /* frame-clock tick callback id while animating */
} Slot;

static Slot g_slots[MAX_SLOTS];
static int g_next = 1;
static int g_inited = 0, g_dump = 0, g_shutdown = 0;
static ScrollSt g_scr[MAX_SCROLLS];
static Edit g_edits[MAX_EDITS];
static char g_evq[EVQ][112];
static int g_eh = 0, g_et = 0;
static GString *g_clip = NULL;
static int g_blink = 1;
static PangoContext *g_pctx = NULL;
static char g_sans[200] = "Inter,Noto Sans,Cantarell,DejaVu Sans,Sans";
static char g_mono[200] = "JetBrains Mono,IBM Plex Mono,DejaVu Sans Mono,Monospace";

#ifndef LYN_GUI_NO_GTK
typedef struct {
  GdkDevice *dev;
  guint32 time;
  int button;
  int live;
} PressCtx;
static PressCtx *g_press = NULL;
#endif

/* ------------------------------------------------------------------ util */

static int trace_on(void) {
  const char *e = getenv("LYN_TRACE");
  return e && e[0] && strcmp(e, "0") != 0;
}

static void tracef(const char *fmt, ...) {
  if (!trace_on()) return;
  va_list ap;
  va_start(ap, fmt);
  fputs("lyn_gui: ", stderr);
  vfprintf(stderr, fmt, ap);
  fputc('\n', stderr);
  va_end(ap);
}

static void push_tok(const char *fmt, ...) {
  char tmp[112];
  va_list ap;
  va_start(ap, fmt);
  vsnprintf(tmp, sizeof tmp, fmt, ap);
  va_end(ap);
  int next = (g_et + 1) % EVQ;
  if (next == g_eh) g_eh = (g_eh + 1) % EVQ;
  memcpy(g_evq[g_et], tmp, sizeof tmp);
  g_et = next;
  tracef("event %s", tmp);
}

static void cpy(char *dst, size_t n, const char *src) {
  if (!src) src = "";
  g_strlcpy(dst, src, n);
}

static int streq(const char *a, const char *b) { return strcmp(a, b) == 0; }

static Slot *slot(int id) {
  if (id <= 0 || id >= g_next || id >= MAX_SLOTS) return NULL;
  if (!g_slots[id].kind) return NULL;
  return &g_slots[id];
}

static Slot *canvas_slot(int id) {
  Slot *s = slot(id);
  return s && s->kind == 2 ? s : NULL;
}

static Slot *window_slot(int id) {
  Slot *s = slot(id);
  return s && s->kind == 1 ? s : NULL;
}

static Slot *last_window(void) {
  for (int i = g_next - 1; i >= 1; i--)
    if (g_slots[i].kind == 1) return &g_slots[i];
  return NULL;
}

/* ------------------------------------------------------------- platform */

static void plat_redraw(Slot *s) {
#ifndef LYN_GUI_NO_GTK
  if (!g_dump && s && s->area) gtk_widget_queue_draw(GTK_WIDGET(s->area));
#else
  (void)s;
#endif
}

static void redraw_all(void) {
  for (int i = 1; i < g_next; i++)
    if (g_slots[i].kind == 2) plat_redraw(&g_slots[i]);
}

static void plat_cursor(Slot *s, const char *name) {
  if (!s || streq(s->cursor, name)) return;
  cpy(s->cursor, sizeof s->cursor, name);
#ifndef LYN_GUI_NO_GTK
  if (!g_dump && s->area) gtk_widget_set_cursor_from_name(GTK_WIDGET(s->area), name);
#endif
}

void lyn_gui_pump(void) {
#ifndef LYN_GUI_NO_GTK
  if (g_dump) return;
  int guard = 0;
  while (g_main_context_pending(NULL) && guard++ < 4096)
    g_main_context_iteration(NULL, FALSE);
#endif
}

int lyn_gui_is_dump(void) { return g_dump; }

/* --------------------------------------------------------------- colors */

/* app palette remap (theme switch): "#rrggbb" -> "#rrggbb", applied when colours are parsed */
#define MAX_PAL 128
static char g_pal_from[MAX_PAL][8], g_pal_to[MAX_PAL][8];
static int g_npal;

static void palette_set(const char *text) {
  g_npal = 0;
  const char *p = text;
  while (p && *p && g_npal < MAX_PAL) {
    char a[16] = {0}, b[16] = {0};
    int n = 0;
    if (sscanf(p, " %15s %15s%n", a, b, &n) < 2) break;
    if (a[0] == '#' && b[0] == '#' && strlen(a) >= 7 && strlen(b) >= 7) {
      memcpy(g_pal_from[g_npal], a, 7); g_pal_from[g_npal][7] = 0;
      memcpy(g_pal_to[g_npal], b, 7); g_pal_to[g_npal][7] = 0;
      g_npal++;
    }
    p += n;
  }
}

static Col parse_col(const char *hex, Col def) {
  unsigned R = 0, G = 0, B = 0, A = 255;
  if (!hex || hex[0] != '#') return def;
  size_t n = strlen(hex);
  char mapped[16];
  if (g_npal && n >= 7) {
    for (int i = 0; i < g_npal; i++)
      if (strncasecmp(hex, g_pal_from[i], 7) == 0) {
        snprintf(mapped, sizeof mapped, "%s%s", g_pal_to[i], n >= 9 ? hex + 7 : "");
        hex = mapped;
        n = strlen(hex);
        break;
      }
  }
  if (n >= 9) sscanf(hex + 1, "%02x%02x%02x%02x", &R, &G, &B, &A);
  else if (n >= 7) sscanf(hex + 1, "%02x%02x%02x", &R, &G, &B);
  else if (n >= 4) {
    unsigned r1 = 0, g1 = 0, b1 = 0;
    sscanf(hex + 1, "%1x%1x%1x", &r1, &g1, &b1);
    R = r1 * 17; G = g1 * 17; B = b1 * 17;
  } else return def;
  Col c = {R / 255.0, G / 255.0, B / 255.0, A / 255.0};
  return c;
}

static void set_col(cairo_t *cr, Col c) { cairo_set_source_rgba(cr, c.r, c.g, c.b, c.a); }

/* ----------------------------------------------------------------- json */

typedef struct {
  char *k, *v;
  int is_str;
} KV;

typedef struct {
  KV kv[48];
  int n;
  char *buf;
  const char *raw;
  size_t rawlen;
} J;

static int hexv(int c) {
  if (c >= '0' && c <= '9') return c - '0';
  if (c >= 'a' && c <= 'f') return c - 'a' + 10;
  if (c >= 'A' && c <= 'F') return c - 'A' + 10;
  return -1;
}

static int parse_str(char **pp, char **out) {
  char *p = *pp;
  if (*p != '"') return 0;
  p++;
  char *w = p;
  *out = w;
  while (*p && *p != '"') {
    if (*p == '\\' && p[1]) {
      p++;
      switch (*p) {
      case 'n': *w++ = '\n'; p++; break;
      case 't': *w++ = '\t'; p++; break;
      case 'r': *w++ = '\r'; p++; break;
      case 'b': *w++ = '\b'; p++; break;
      case 'f': *w++ = '\f'; p++; break;
      case 'u': {
        unsigned cp = 0;
        int ok = 1;
        for (int i = 1; i <= 4; i++) {
          int h = hexv(p[i]);
          if (h < 0) { ok = 0; break; }
          cp = cp * 16 + (unsigned)h;
        }
        if (!ok) { *w++ = 'u'; p++; break; }
        p += 5;
        if (cp >= 0xD800 && cp < 0xDC00 && p[0] == '\\' && p[1] == 'u') {
          unsigned lo = 0;
          int ok2 = 1;
          for (int i = 2; i <= 5; i++) {
            int h = hexv(p[i]);
            if (h < 0) { ok2 = 0; break; }
            lo = lo * 16 + (unsigned)h;
          }
          if (ok2 && lo >= 0xDC00 && lo < 0xE000) {
            cp = 0x10000 + ((cp - 0xD800) << 10) + (lo - 0xDC00);
            p += 6;
          }
        }
        w += g_unichar_to_utf8((gunichar)cp, w);
        break;
      }
      default: *w++ = *p++; break;
      }
    } else {
      *w++ = *p++;
    }
  }
  if (*p != '"') return 0;
  *w = 0;
  *pp = p + 1;
  return 1;
}

static int j_parse(J *j, const char *line) {
  memset(j, 0, sizeof *j);
  j->buf = g_strdup(line);
  char *p = j->buf;
  while (*p == ' ' || *p == '\t') p++;
  if (*p != '{') return 0;
  p++;
  for (;;) {
    while (*p == ' ' || *p == '\t' || *p == '\n' || *p == '\r' || *p == ',') p++;
    if (*p == '}' || !*p) break;
    if (j->n >= 48) return 0;
    KV *kv = &j->kv[j->n];
    if (!parse_str(&p, &kv->k)) return 0;
    while (*p == ' ' || *p == '\t') p++;
    if (*p != ':') return 0;
    p++;
    while (*p == ' ' || *p == '\t') p++;
    if (*p == '"') {
      if (!parse_str(&p, &kv->v)) return 0;
      kv->is_str = 1;
    } else {
      kv->v = p;
      while (*p && *p != ',' && *p != '}') p++;
      char d = *p;
      char *e = p;
      while (e > kv->v && (e[-1] == ' ' || e[-1] == '\t' || e[-1] == '\r' || e[-1] == '\n')) e--;
      *e = 0;
      kv->is_str = 0;
      if (d == 0) return 0;
      j->n++;
      if (d == '}') return 1;
      p++;
      continue;
    }
    j->n++;
  }
  return 1;
}

static void j_free(J *j) { g_free(j->buf); }

static const char *j_get(J *j, const char *k) {
  for (int i = 0; i < j->n; i++)
    if (streq(j->kv[i].k, k)) return j->kv[i].v;
  return NULL;
}

static const char *J_str(J *j, const char *k) {
  const char *v = j_get(j, k);
  return v ? v : "";
}

static int J_int(J *j, const char *k, int d) {
  const char *v = j_get(j, k);
  if (!v || !*v) return d;
  if (streq(v, "true")) return 1;
  if (streq(v, "false")) return 0;
  return atoi(v);
}

static int J_has(J *j, const char *k) { return j_get(j, k) != NULL; }

static const char *J_text(J *j) {
  if (j->raw) return j->raw;
  return J_str(j, "text");
}

/* ----------------------------------------------------------------- font */

static PangoFontDescription *fdesc(int size, int mono, int weight) {
  PangoFontDescription *d = pango_font_description_new();
  pango_font_description_set_family(d, mono ? g_mono : g_sans);
  pango_font_description_set_absolute_size(d, (double)(size > 0 ? size : 13) * PANGO_SCALE);
  pango_font_description_set_weight(d, weight > 0 ? (PangoWeight)weight : PANGO_WEIGHT_NORMAL);
  return d;
}

static cairo_font_options_t *g_fopt = NULL;

static PangoLayout *mk_layout(cairo_t *cr, const char *text, int size, int mono, int weight) {
  PangoLayout *l = cr ? pango_cairo_create_layout(cr) : pango_layout_new(g_pctx);
  pango_layout_set_text(l, text ? text : "", -1);
  PangoFontDescription *d = fdesc(size, mono, weight);
  pango_layout_set_font_description(l, d);
  pango_font_description_free(d);
  return l;
}

/* ----------------------------------------------------------------- edit */

static Edit *edit_find(const char *name, int create) {
  for (int i = 0; i < MAX_EDITS; i++)
    if (g_edits[i].used && streq(g_edits[i].name, name)) return &g_edits[i];
  if (!create) return NULL;
  for (int i = 0; i < MAX_EDITS; i++) {
    if (!g_edits[i].used) {
      Edit *e = &g_edits[i];
      memset(e, 0, sizeof *e);
      e->used = 1;
      cpy(e->name, sizeof e->name, name);
      e->t = g_string_new("");
      e->anchor = -1;
      e->size = 13;
      e->weight = 400;
      return e;
    }
  }
  return NULL;
}

static void snap_free(Snap *s) {
  g_free(s->t);
  s->t = NULL;
}

static void stack_push(Snap *st, int *n, const char *t, int caret) {
  if (*n >= MAX_UNDO) {
    snap_free(&st[0]);
    memmove(&st[0], &st[1], sizeof(Snap) * (size_t)(MAX_UNDO - 1));
    (*n)--;
  }
  st[*n].t = g_strdup(t);
  st[*n].caret = caret;
  (*n)++;
}

static void edit_snap(Edit *e) {
  stack_push(e->undo, &e->nundo, e->t->str, e->caret);
  for (int i = 0; i < e->nredo; i++) snap_free(&e->redo[i]);
  e->nredo = 0;
}

static void edit_restore(Edit *e, Snap *st, int *n, Snap *other, int *on) {
  if (*n <= 0) return;
  stack_push(other, on, e->t->str, e->caret);
  Snap s = st[--(*n)];
  g_string_assign(e->t, s.t);
  e->caret = s.caret > (int)e->t->len ? (int)e->t->len : s.caret;
  e->anchor = -1;
  g_free(s.t);
  e->reveal = 1;
  e->last_op = 0;
}

static int u8_next(const char *s, int len, int i) {
  if (i >= len) return len;
  const char *p = g_utf8_next_char(s + i);
  int r = (int)(p - s);
  return r > len ? len : r;
}

static int u8_prev(const char *s, int i) {
  if (i <= 0) return 0;
  const char *p = g_utf8_find_prev_char(s, s + i);
  return p ? (int)(p - s) : 0;
}

static int is_wordc(gunichar c) { return g_unichar_isalnum(c) || c == '_'; }

static int word_next(Edit *e, int i) {
  const char *s = e->t->str;
  int len = (int)e->t->len;
  while (i < len && !is_wordc(g_utf8_get_char(s + i))) i = u8_next(s, len, i);
  while (i < len && is_wordc(g_utf8_get_char(s + i))) i = u8_next(s, len, i);
  return i;
}

static int word_prev(Edit *e, int i) {
  const char *s = e->t->str;
  while (i > 0 && !is_wordc(g_utf8_get_char(s + u8_prev(s, i)))) i = u8_prev(s, i);
  while (i > 0 && is_wordc(g_utf8_get_char(s + u8_prev(s, i)))) i = u8_prev(s, i);
  return i;
}

static void sel_range(Edit *e, int *a, int *b) {
  if (e->anchor < 0 || e->anchor == e->caret) {
    *a = *b = e->caret;
    return;
  }
  *a = e->anchor < e->caret ? e->anchor : e->caret;
  *b = e->anchor < e->caret ? e->caret : e->anchor;
}

static void edit_changed(Edit *e) {
  e->reveal = 1;
  g_blink = 1;
  push_tok("edit:%s", e->name);
  redraw_all();
}

static void edit_move(Edit *e, int pos, int extend) {
  int len = (int)e->t->len;
  if (pos < 0) pos = 0;
  if (pos > len) pos = len;
  if (extend) {
    if (e->anchor < 0) e->anchor = e->caret;
  } else {
    e->anchor = -1;
  }
  e->caret = pos;
  if (e->anchor == e->caret) e->anchor = -1;
  e->reveal = 1;
  e->last_op = 0;
  g_blink = 1;
  redraw_all();
}

static void edit_del_range(Edit *e, int a, int b) {
  if (b <= a) return;
  g_string_erase(e->t, a, b - a);
  e->caret = a;
  e->anchor = -1;
}

static void edit_insert(Edit *e, const char *text) {
  if (!text || !*text || e->readonly) return;
  char *clean = g_utf8_make_valid(text, -1);
  int single_line_strip = !e->multiline;
  if (single_line_strip) {
    for (char *p = clean; *p; p++)
      if (*p == '\n' || *p == '\r') *p = ' ';
  }
  int a, b;
  sel_range(e, &a, &b);
  char op = (b > a || strlen(clean) > 1 || *clean == ' ' || *clean == '\n') ? 'x' : 'i';
  if (op != 'i' || e->last_op != 'i') edit_snap(e);
  e->last_op = op;
  if (b > a) edit_del_range(e, a, b);
  g_string_insert(e->t, e->caret, clean);
  e->caret += (int)strlen(clean);
  e->anchor = -1;
  g_free(clean);
  edit_changed(e);
}

static PangoLayout *edit_layout(cairo_t *cr, Edit *e, int use_pre) {
  const char *base = e->t->str;
  char *joined = NULL;
  int pre_len = 0;
  if (use_pre && e->pre && *e->pre) {
    pre_len = (int)strlen(e->pre);
    joined = g_strdup_printf("%.*s%s%s", e->caret, base, e->pre, base + e->caret);
    base = joined;
  }
  char *stars = NULL;
  if (e->pw) {
    size_t bl = strlen(base);
    stars = g_malloc(bl + 1);
    memset(stars, '*', bl);
    stars[bl] = 0;
    base = stars;
  }
  PangoLayout *l = mk_layout(cr, base, e->size, e->mono, e->weight);
  g_free(stars);
  if (pre_len) {
    PangoAttrList *al = pango_attr_list_new();
    PangoAttribute *u = pango_attr_underline_new(PANGO_UNDERLINE_SINGLE);
    u->start_index = (guint)e->caret;
    u->end_index = (guint)(e->caret + pre_len);
    pango_attr_list_insert(al, u);
    pango_layout_set_attributes(l, al);
    pango_attr_list_unref(al);
  }
  g_free(joined);
  return l;
}

static int edit_index_at(Edit *e, double px, double py) {
  PangoLayout *l = edit_layout(NULL, e, 0);
  int idx = 0, tr = 0;
  pango_layout_xy_to_index(l, (int)(px * PANGO_SCALE), (int)(py * PANGO_SCALE), &idx, &tr);
  int len = (int)e->t->len;
  while (tr-- > 0 && idx < len) idx = u8_next(e->t->str, len, idx);
  g_object_unref(l);
  return idx > len ? len : idx;
}

static void edit_vert(Edit *e, int dir, int extend, int lines) {
  PangoLayout *l = edit_layout(NULL, e, 0);
  PangoRectangle st;
  pango_layout_get_cursor_pos(l, e->caret, &st, NULL);
  int lw, lh;
  pango_layout_get_size(l, &lw, &lh);
  double x = e->pref_ok ? e->pref_x : (double)st.x;
  int h = st.height > 0 ? st.height : PANGO_SCALE * 16;
  int ty = st.y + (dir > 0 ? h * (lines) + h / 2 : -h * (lines) + h / 2);
  int np;
  if (ty < 0) np = 0;
  else if (ty >= lh) np = (int)e->t->len;
  else {
    int idx, tr;
    pango_layout_xy_to_index(l, (int)x, ty, &idx, &tr);
    int len = (int)e->t->len;
    while (tr-- > 0 && idx < len) idx = u8_next(e->t->str, len, idx);
    np = idx;
  }
  g_object_unref(l);
  edit_move(e, np, extend);
  e->pref_ok = 1;
  e->pref_x = x;
}

static void clip_set_text(const char *text) {
  if (!g_clip) g_clip = g_string_new("");
  g_string_assign(g_clip, text ? text : "");
#ifndef LYN_GUI_NO_GTK
  if (!g_dump) {
    GdkDisplay *d = gdk_display_get_default();
    if (d) gdk_clipboard_set_text(gdk_display_get_clipboard(d), g_clip->str);
  }
#endif
}

#ifndef LYN_GUI_NO_GTK
typedef struct {
  GMainLoop *loop;
  char *res;
} ClipWait;

static void clip_read_done(GObject *src, GAsyncResult *res, gpointer data) {
  ClipWait *w = data;
  w->res = gdk_clipboard_read_text_finish(GDK_CLIPBOARD(src), res, NULL);
  if (w->loop) g_main_loop_quit(w->loop);
}

static gboolean clip_timeout(gpointer data) {
  ClipWait *w = data;
  if (w->loop) g_main_loop_quit(w->loop);
  return G_SOURCE_REMOVE;
}
#endif

static char *clip_get_text(void) {
  if (!g_clip) g_clip = g_string_new("");
#ifndef LYN_GUI_NO_GTK
  if (!g_dump) {
    GdkDisplay *d = gdk_display_get_default();
    if (d) {
      ClipWait w = {g_main_loop_new(NULL, FALSE), NULL};
      gdk_clipboard_read_text_async(gdk_display_get_clipboard(d), NULL, clip_read_done, &w);
      guint tid = g_timeout_add(400, clip_timeout, &w);
      g_main_loop_run(w.loop);
      g_source_remove(tid);
      g_main_loop_unref(w.loop);
      w.loop = NULL;
      if (w.res) {
        g_string_assign(g_clip, w.res);
        g_free(w.res);
      }
    }
  }
#endif
  return g_strdup(g_clip->str);
}

static void edit_select_all(Edit *e) {
  e->anchor = 0;
  e->caret = (int)e->t->len;
  if (e->anchor == e->caret) e->anchor = -1;
  e->reveal = 1;
  redraw_all();
}

static char *edit_selected_text(Edit *e) {
  int a, b;
  sel_range(e, &a, &b);
  return g_strndup(e->t->str + a, (gsize)(b - a));
}

static int edit_key(Edit *e, const char *name, int mods, const char *text) {
  int shift = mods & 1, ctrl = mods & 2, alt = mods & 4;
  int len = (int)e->t->len;
  const char *s = e->t->str;
  int a, b;
  sel_range(e, &a, &b);
  int has_sel = b > a;
  if (ctrl && !alt && name[0] && !name[1]) {
    char k = name[0] >= 'A' && name[0] <= 'Z' ? (char)(name[0] + 32) : name[0];
    if (k == 'a') { edit_select_all(e); return 1; }
    if (k == 'c') {
      if (has_sel) { char *t = edit_selected_text(e); clip_set_text(t); g_free(t); }
      return 1;
    }
    if (k == 'x') {
      if (has_sel && !e->readonly) {
        char *t = edit_selected_text(e);
        clip_set_text(t);
        g_free(t);
        edit_snap(e);
        edit_del_range(e, a, b);
        e->last_op = 0;
        edit_changed(e);
      }
      return 1;
    }
    if (k == 'v') {
      char *t = clip_get_text();
      edit_insert(e, t);
      g_free(t);
      return 1;
    }
    if (k == 'z') {
      if (shift) edit_restore(e, e->redo, &e->nredo, e->undo, &e->nundo);
      else edit_restore(e, e->undo, &e->nundo, e->redo, &e->nredo);
      edit_changed(e);
      return 1;
    }
    if (k == 'y') {
      edit_restore(e, e->redo, &e->nredo, e->undo, &e->nundo);
      edit_changed(e);
      return 1;
    }
  }
  if (streq(name, "Left")) {
    if (!shift && has_sel) edit_move(e, a, 0);
    else edit_move(e, ctrl ? word_prev(e, e->caret) : u8_prev(s, e->caret), shift);
    return 1;
  }
  if (streq(name, "Right")) {
    if (!shift && has_sel) edit_move(e, b, 0);
    else edit_move(e, ctrl ? word_next(e, e->caret) : u8_next(s, len, e->caret), shift);
    return 1;
  }
  if (streq(name, "Up")) {
    if (!e->multiline) { edit_move(e, 0, shift); return 1; }
    edit_vert(e, -1, shift, 1);
    return 1;
  }
  if (streq(name, "Down")) {
    if (!e->multiline) { edit_move(e, len, shift); return 1; }
    edit_vert(e, 1, shift, 1);
    return 1;
  }
  if (streq(name, "Page_Up")) { edit_vert(e, -1, shift, 10); return 1; }
  if (streq(name, "Page_Down")) { edit_vert(e, 1, shift, 10); return 1; }
  if (streq(name, "Home") || streq(name, "End")) {
    int home = streq(name, "Home");
    if (ctrl) { edit_move(e, home ? 0 : len, shift); return 1; }
    int p = e->caret;
    if (home) { while (p > 0 && s[p - 1] != '\n') p--; }
    else { while (p < len && s[p] != '\n') p++; }
    edit_move(e, p, shift);
    return 1;
  }
  if (streq(name, "BackSpace")) {
    if (e->readonly) return 1;
    edit_snap(e);
    e->last_op = 0;
    if (has_sel) edit_del_range(e, a, b);
    else if (e->caret > 0) edit_del_range(e, ctrl ? word_prev(e, e->caret) : u8_prev(s, e->caret), e->caret);
    else return 1;
    edit_changed(e);
    return 1;
  }
  if (streq(name, "Delete")) {
    if (e->readonly) return 1;
    edit_snap(e);
    e->last_op = 0;
    if (has_sel) edit_del_range(e, a, b);
    else if (e->caret < len) edit_del_range(e, e->caret, ctrl ? word_next(e, e->caret) : u8_next(s, len, e->caret));
    else return 1;
    edit_changed(e);
    return 1;
  }
  if (streq(name, "Return") || streq(name, "KP_Enter")) {
    if (ctrl && e->multiline) return 0; /* ctrl+Return reaches the app as key:ctrl+Return (run) */
    if (e->multiline) { edit_insert(e, "\n"); return 1; }
    push_tok("submit:%s", e->name);
    return 1;
  }
  if (streq(name, "Escape")) return 0;
  if (text && *text && !ctrl && !alt) {
    edit_insert(e, text);
    return 1;
  }
  return 0;
}

/* -------------------------------------------------------------- regions */

static Region *reg_find(Slot *s, const char *name) {
  for (int i = s->nregs - 1; i >= 0; i--)
    if (streq(s->regs[i].name, name)) return &s->regs[i];
  return NULL;
}

static ScrollSt *scr_find(const char *name, int create) {
  for (int i = 0; i < MAX_SCROLLS; i++)
    if (g_scr[i].used && streq(g_scr[i].name, name)) return &g_scr[i];
  if (!create) return NULL;
  for (int i = 0; i < MAX_SCROLLS; i++) {
    if (!g_scr[i].used) {
      memset(&g_scr[i], 0, sizeof g_scr[i]);
      g_scr[i].used = 1;
      cpy(g_scr[i].name, NAMELEN, name);
      return &g_scr[i];
    }
  }
  return NULL;
}

static double scr_max(ScrollSt *st) {
  double m = (double)(st->content - st->h);
  return m > 0 ? m : 0;
}

static double scr_maxx(ScrollSt *st) {
  double m = (double)(st->contentw - st->w);
  return m > 0 ? m : 0;
}

static void scr_clamp(ScrollSt *st) {
  double m = scr_max(st);
  if (st->off > m) st->off = m;
  if (st->off < 0) st->off = 0;
  m = scr_maxx(st);
  if (st->offx > m) st->offx = m;
  if (st->offx < 0) st->offx = 0;
}

static int in_rect(int px, int py, int x, int y, int w, int h) {
  return px >= x && py >= y && px < x + w && py < y + h;
}

static int reg_hit(Slot *s, Region *r, int px, int py) {
  if (r->in_[0]) {
    ScrollSt *st = scr_find(r->in_, 0);
    if (!st) return 0;
    if (!in_rect(px, py, st->x, st->y, st->w, st->h)) return 0;
    py += (int)st->off;
    px += (int)st->offx;
  }
  (void)s;
  return in_rect(px, py, r->x, r->y, r->w, r->h);
}

static Region *region_at(Slot *s, int px, int py) {
  for (int i = s->nregs - 1; i >= 0; i--) {
    Region *r = &s->regs[i];
    if (r->kind == R_SCROLL) continue;
    if (reg_hit(s, r, px, py)) return r;
  }
  return NULL;
}

static Region *scroll_region_at(Slot *s, int px, int py) {
  for (int i = s->nregs - 1; i >= 0; i--) {
    Region *r = &s->regs[i];
    if (r->kind == R_SCROLL && in_rect(px, py, r->x, r->y, r->w, r->h)) return r;
  }
  return NULL;
}

static void thumb_geom(ScrollSt *st, double *ty, double *th) {
  double m = scr_max(st);
  double h = (double)st->h;
  double t = h * h / (double)st->content;
  if (t < 28) t = 28;
  if (t > h) t = h;
  *th = t;
  *ty = (double)st->y + (m > 0 ? st->off / m * (h - t) : 0);
}

static int set_focus(Slot *s, const char *name) {
  if (streq(s->focus, name)) return 0;
  if (s->focus[0]) push_tok("blur:%s", s->focus);
  cpy(s->focus, sizeof s->focus, name);
  if (name[0]) push_tok("focus:%s", name);
  g_blink = 1;
#ifndef LYN_GUI_NO_GTK
  if (!g_dump && s->im) {
    Region *r = reg_find(s, name);
    if (r && r->kind == R_EDIT) gtk_im_context_focus_in(GTK_IM_CONTEXT(s->im));
    else {
      gtk_im_context_focus_out(GTK_IM_CONTEXT(s->im));
      gtk_im_context_reset(GTK_IM_CONTEXT(s->im));
    }
  }
#endif
  redraw_all();
  return 1;
}

static void focus_move(Slot *s, int dir) {
  int idx[512], n = 0, cur = -1;
  for (int i = 0; i < s->nregs && n < 512; i++) {
    Region *r = &s->regs[i];
    if (!r->focusable) continue;
    if (r->in_[0]) {
      ScrollSt *st = scr_find(r->in_, 0);
      if (!st) continue;
    }
    idx[n] = i;
    if (streq(r->name, s->focus)) cur = n;
    n++;
  }
  if (!n) return;
  int nx = cur < 0 ? (dir > 0 ? 0 : n - 1) : (cur + dir + n) % n;
  set_focus(s, s->regs[idx[nx]].name);
}

static Edit *focused_edit(Slot *s) {
  if (!s->focus[0]) return NULL;
  Region *r = reg_find(s, s->focus);
  if (!r || r->kind != R_EDIT) return NULL;
  return edit_find(s->focus, 0);
}

/* --------------------------------------------------------------- window */

static void win_action(Slot *s, const char *act);

static int edge_of(Slot *s, int x, int y) {
  /* 0 none; 1 N 2 S 3 W 4 E 5 NW 6 NE 7 SW 8 SE */
  if (s->decorated || s->maximized || s->fullscreen) return 0;
  int w = s->cw, h = s->ch;
  int l = x < EDGE, r = x >= w - EDGE, t = y < EDGE, b = y >= h - EDGE;
  if (t && l) return 5;
  if (t && r) return 6;
  if (b && l) return 7;
  if (b && r) return 8;
  if (t) return 1;
  if (b) return 2;
  if (l) return 3;
  if (r) return 4;
  return 0;
}

static const char *edge_cursor(int e) {
  static const char *n[] = {"default", "n-resize", "s-resize", "w-resize", "e-resize",
                            "nw-resize", "ne-resize", "sw-resize", "se-resize"};
  return n[e];
}

static void update_cursor(Slot *s) {
  int e = edge_of(s, s->mx, s->my);
  if (e) { plat_cursor(s, edge_cursor(e)); return; }
  Region *r = s->hover[0] ? reg_find(s, s->hover) : NULL;
  const char *c = "default";
  if (r) {
    if (r->cursor[0]) c = r->cursor;
    else if (r->kind == R_EDIT) c = "text";
    else if (r->kind == R_BUTTON) c = "pointer";
  }
  plat_cursor(s, c);
}

static void win_action(Slot *s, const char *act) {
  Slot *w = s->win ? slot(s->win) : NULL;
  if (!w) return;
  tracef("win_action %s", act);
  if (streq(act, "max")) {
    w->maximized = !w->maximized;
#ifndef LYN_GUI_NO_GTK
    if (!g_dump && w->w) {
      if (w->maximized) gtk_window_maximize(GTK_WINDOW(w->w));
      else gtk_window_unmaximize(GTK_WINDOW(w->w));
    }
#endif
    s->maximized = w->maximized;
  } else if (streq(act, "min")) {
#ifndef LYN_GUI_NO_GTK
    if (!g_dump && w->w) gtk_window_minimize(GTK_WINDOW(w->w));
#endif
  } else if (streq(act, "fs")) {
    w->fullscreen = !w->fullscreen;
#ifndef LYN_GUI_NO_GTK
    if (!g_dump && w->w) {
      if (w->fullscreen) gtk_window_fullscreen(GTK_WINDOW(w->w));
      else gtk_window_unfullscreen(GTK_WINDOW(w->w));
    }
#endif
    s->fullscreen = w->fullscreen;
  } else if (streq(act, "close")) {
#ifndef LYN_GUI_NO_GTK
    if (!g_dump && w->w) gtk_window_destroy(GTK_WINDOW(w->w));
    else
#endif
    {
      push_tok("quit");
    }
  }
}

#ifndef LYN_GUI_NO_GTK
static void live_begin(Slot *s, int move, int edge, int x, int y) {
  if (g_dump || !g_press || !g_press->live || !s->area) return;
  GtkNative *nat = gtk_widget_get_native(GTK_WIDGET(s->area));
  if (!nat) return;
  GdkSurface *surf = gtk_native_get_surface(nat);
  if (!surf || !GDK_IS_TOPLEVEL(surf)) return;
  double tx = 0, ty = 0;
  gtk_native_get_surface_transform(nat, &tx, &ty);
  if (move)
    gdk_toplevel_begin_move(GDK_TOPLEVEL(surf), g_press->dev, g_press->button, x + tx, y + ty,
                            g_press->time);
  else {
    static const GdkSurfaceEdge map[] = {GDK_SURFACE_EDGE_NORTH, GDK_SURFACE_EDGE_NORTH,
                                         GDK_SURFACE_EDGE_SOUTH, GDK_SURFACE_EDGE_WEST,
                                         GDK_SURFACE_EDGE_EAST, GDK_SURFACE_EDGE_NORTH_WEST,
                                         GDK_SURFACE_EDGE_NORTH_EAST, GDK_SURFACE_EDGE_SOUTH_WEST,
                                         GDK_SURFACE_EDGE_SOUTH_EAST};
    gdk_toplevel_begin_resize(GDK_TOPLEVEL(surf), map[edge], g_press->dev, g_press->button,
                              x + tx, y + ty, g_press->time);
  }
}
#else
static void live_begin(Slot *s, int move, int edge, int x, int y) {
  (void)s; (void)move; (void)edge; (void)x; (void)y;
}
#endif

/* --------------------------------------------------------------- events */

static void ev_motion(Slot *s, int x, int y, int mods) {
  s->mx = x;
  s->my = y;
  s->mods = mods;
  if (s->scr_drag[0]) {
    ScrollSt *st = scr_find(s->scr_drag, 0);
    if (st) {
      double ty, th;
      thumb_geom(st, &ty, &th);
      double m = scr_max(st);
      double track = (double)st->h - th;
      if (track > 0) {
        double top = (double)y - s->scr_grab - st->y;
        st->off = top / track * m;
        scr_clamp(st);
        push_tok("scroll:%s", st->name);
        plat_redraw(s);
      }
    }
  }
  if (s->sel_drag) {
    Edit *e = focused_edit(s);
    if (e) {
      int idx = edit_index_at(e, x - e->vx + e->sx, y - e->vy + e->sy);
      edit_move(e, idx, 1);
    }
  }
  Region *r = region_at(s, x, y);
  const char *nh = r ? r->name : "";
  if (!streq(nh, s->hover)) {
    cpy(s->hover, sizeof s->hover, nh);
    push_tok("hover:%s", nh);
    plat_redraw(s);
  }
  update_cursor(s);
}

static void ev_button(Slot *s, int x, int y, int btn, int mods, int pressed, int n_press) {
  s->mx = x;
  s->my = y;
  s->mods = mods;
  s->btn = btn;
  g_blink = 1;
  if (pressed) {
    s->down = 1;
    int edge = edge_of(s, x, y);
    if (edge && btn == 1) {
      live_begin(s, 0, edge, x, y);
      return;
    }
    /* scrollbar */
    Region *sr = scroll_region_at(s, x, y);
    if (sr) {
      ScrollSt *st = scr_find(sr->name, 0);
      if (st && st->content > st->h && x >= st->x + st->w - 12) {
        double ty, th;
        thumb_geom(st, &ty, &th);
        if (y >= ty && y <= ty + th) {
          cpy(s->scr_drag, sizeof s->scr_drag, st->name);
          s->scr_grab = y - ty;
        } else {
          st->off += (y < ty ? -1 : 1) * (double)st->h * 0.9;
          scr_clamp(st);
          push_tok("scroll:%s", st->name);
        }
        plat_redraw(s);
        return;
      }
    }
    if (sr) {
      ScrollSt *hs = scr_find(sr->name, 0);
      if (hs && hs->contentw > hs->w && y >= hs->y + hs->h - 12) {
        double m = (double)hs->w * 0.9;
        hs->offx += (x < hs->x + hs->w / 2 ? -1 : 1) * m;
        scr_clamp(hs);
        push_tok("scroll:%s", hs->name);
        plat_redraw(s);
        return;
      }
    }
    Region *r = region_at(s, x, y);
    if (!r) {
      set_focus(s, "");
      s->pressed[0] = 0;
      return;
    }
    cpy(s->pressed, sizeof s->pressed, r->name);
    if (r->focusable) set_focus(s, r->name);
    if (r->kind == R_EDIT && btn == 1) {
      Edit *e = edit_find(r->name, 1);
      if (e) {
        int idx = edit_index_at(e, x - e->vx + e->sx, y - e->vy + e->sy);
        if (n_press >= 3) {
          int p = idx, q = idx, len = (int)e->t->len;
          while (p > 0 && e->t->str[p - 1] != '\n') p--;
          while (q < len && e->t->str[q] != '\n') q++;
          e->anchor = p;
          e->caret = q;
        } else if (n_press == 2) {
          e->anchor = word_prev(e, word_next(e, idx));
          e->caret = word_next(e, idx);
          if (e->anchor > idx) e->anchor = idx;
        } else {
          edit_move(e, idx, (mods & 1) ? 1 : 0);
          s->sel_drag = 1;
        }
        e->last_op = 0;
        e->pref_ok = 0;
        redraw_all();
      }
    }
    if (r->kind == R_DRAG && btn == 1) {
      if (n_press >= 2) win_action(s, "max");
      else live_begin(s, 1, 0, x, y);
    }
    s->npress = n_press;
    push_tok("down:%s", r->name);
    plat_redraw(s);
  } else {
    s->down = 0;
    s->sel_drag = 0;
    s->scr_drag[0] = 0;
    Region *r = region_at(s, x, y);
    if (s->pressed[0] && r && streq(r->name, s->pressed)) {
      if (btn == 3) push_tok("rclick:%s", r->name);
      else {
        if (r->kind != R_EDIT && r->kind != R_NONE) {
          push_tok("click:%s", r->name);
          if (s->npress >= 2) push_tok("dclick:%s", r->name);
        }
        if (r->act[0]) win_action(s, r->act);
      }
    }
    s->pressed[0] = 0;
    plat_redraw(s);
  }
}

static void ev_scroll(Slot *s, int x, int y, double dx, double dy) {
  if ((s->mods & 1) && dx == 0) { dx = dy; dy = 0; } /* shift+wheel scrolls sideways */
  s->mx = x;
  s->my = y;
  Region *er = region_at(s, x, y);
  if (er && er->kind == R_EDIT) {
    Edit *e = edit_find(er->name, 0);
    if (e && e->multiline) {
      e->sy += dy;
      if (e->sy < 0) e->sy = 0;
      push_tok("scroll:%s", e->name);
      redraw_all();
      return;
    }
  }
  Region *r = scroll_region_at(s, x, y);
  if (!r) return;
  ScrollSt *st = scr_find(r->name, 0);
  if (!st) return;
  st->off += dy;
  st->offx += dx;
  scr_clamp(st);
  push_tok("scroll:%s", st->name);
  plat_redraw(s);
}

static void key_token(char *out, size_t n, const char *name, int mods) {
  snprintf(out, n, "key:%s%s%s%s", (mods & 2) ? "ctrl+" : "", (mods & 4) ? "alt+" : "",
           ((mods & 1) && strlen(name) > 1) ? "shift+" : "", name);
}

static void ev_key(Slot *s, const char *name, int mods, const char *text) {
  g_blink = 1;
  s->mods = mods;
  {
    /* an edit with `grab` set (autocomplete list open) hands navigation keys to the app instead of editing */
    Edit *ge = focused_edit(s);
    if (ge && ge->grab && !(mods & 2) &&
        (streq(name, "Up") || streq(name, "Down") || streq(name, "Return") || streq(name, "KP_Enter") ||
         streq(name, "Tab") || streq(name, "Escape"))) {
      char tok[112];
      key_token(tok, sizeof tok, name, mods);
      push_tok("%s", tok);
      return;
    }
  }
  if (streq(name, "Tab") || streq(name, "ISO_Left_Tab")) {
    focus_move(s, ((mods & 1) || streq(name, "ISO_Left_Tab")) ? -1 : 1);
    return;
  }
  Edit *e = focused_edit(s);
  if (e) {
    if (edit_key(e, name, mods, text)) return;
  } else if (s->focus[0]) {
    Region *r = reg_find(s, s->focus);
    if (r && r->kind == R_BUTTON && (streq(name, "Return") || streq(name, "KP_Enter") || streq(name, "space"))) {
      push_tok("click:%s", r->name);
      if (r->act[0]) win_action(s, r->act);
      return;
    }
  }
  char tok[112];
  key_token(tok, sizeof tok, name, mods);
  push_tok("%s", tok);
}

static void ev_text(Slot *s, const char *text) {
  Edit *e = focused_edit(s);
  if (e) edit_insert(e, text);
}

/* --------------------------------------------------------------- render */

/* Animation registers: Lyn sends `reg_set` (target, optional start value, duration); the host eases the value at
 * display rate and draw commands add it to x / y (rx, ry) or use it as group alpha (ra). Lyn only has to send a
 * frame when a target changes - the in-between frames are the host's. Headless snaps to the target. */
#define MAX_REG 256
typedef struct {
  char name[NAMELEN];
  double cur, from, to;
  gint64 t0;
  int ms, lin, used;
} Reg;
static Reg g_reg[MAX_REG];
static int g_nreg = 0;
static int g_anim_busy;
static int g_snap_anim(void) { /* headless snaps animations unless LYN_GUI_ANIM=1 (used by the timing smoke) */
  static int v = -1;
  if (v < 0) v = getenv("LYN_GUI_ANIM") ? 0 : 1;
  return v;
}

static void reg_eval(Reg *r, gint64 now) {
  if (r->cur == r->to) return;
  double t = r->ms > 0 ? (double)(now - r->t0) / 1000.0 / r->ms : 1;
  if (t >= 1) { r->cur = r->to; return; }
  if (t < 0) t = 0;
  double e = r->lin ? t : 1 - pow(1 - t, 3);
  r->cur = r->from + (r->to - r->from) * e;
  g_anim_busy = 1;
}

static void reg_step(void) {
  gint64 now = g_get_monotonic_time();
  for (int i = 0; i < g_nreg; i++) reg_eval(&g_reg[i], now);
}

static int reg_idx(const char *name, int create) {
  if (!name[0]) return 0;
  for (int i = 0; i < g_nreg; i++)
    if (streq(g_reg[i].name, name)) return i + 1;
  if (!create) return 0;
  int k = g_nreg;
  if (k >= MAX_REG) { /* recycle the oldest settled register */
    gint64 best = G_MAXINT64;
    k = -1;
    for (int i = 0; i < g_nreg; i++)
      if (g_reg[i].cur == g_reg[i].to && g_reg[i].t0 < best) { best = g_reg[i].t0; k = i; }
    if (k < 0) return 0;
  } else g_nreg++;
  memset(&g_reg[k], 0, sizeof g_reg[k]);
  cpy(g_reg[k].name, sizeof g_reg[k].name, name);
  g_reg[k].used = 1;
  return k + 1;
}

static double reg_val(int idx) { return idx > 0 && idx <= g_nreg ? g_reg[idx - 1].cur : 0; }

static void reg_set(const char *name, double to, int has_from, double from, int ms, int lin) {
  int fresh = reg_idx(name, 0) == 0;
  int i = reg_idx(name, 1);
  if (!i) return;
  Reg *r = &g_reg[i - 1];
  gint64 now = g_get_monotonic_time();
  if (fresh) {
    r->cur = has_from ? from : to;
    r->to = r->cur;
  } else reg_eval(r, now);
  if (r->to == to && !fresh) return;
  r->from = r->cur;
  r->to = to;
  r->t0 = now;
  r->ms = ms;
  r->lin = lin;
  if ((g_dump && g_snap_anim()) || ms <= 0) r->cur = to;
  else g_anim_busy = 1;
}

/* Animated hover / press / focus: each named region keeps three 0..1 levels that ease toward their
 * targets; colours are mixed from the command's variants. Headless (dump) snaps instantly. */
#define MAX_ANIM 512
typedef struct {
  char name[NAMELEN];
  double hv, pr, fc;
} Anim;
static Anim g_anim[MAX_ANIM];
static int g_nanim = 0;
static gint64 g_anim_t = 0;

static Anim *anim_of(Slot *s, const char *name) {
  for (int i = 0; i < g_nanim; i++)
    if (streq(g_anim[i].name, name)) return &g_anim[i];
  if (g_nanim >= MAX_ANIM) return NULL;
  Anim *a = &g_anim[g_nanim++];
  cpy(a->name, sizeof a->name, name);
  int h = streq(s->hover, name);
  a->hv = h;
  a->pr = h && streq(s->pressed, name);
  a->fc = streq(s->focus, name);
  return a;
}

static double ease_to(double v, double t, double k) {
  double d = t - v;
  if (d > -0.004 && d < 0.004) return t;
  g_anim_busy = 1;
  return v + d * k;
}

static void anim_step(Slot *s) {
  gint64 now = g_get_monotonic_time();
  double dt = g_anim_t ? (double)(now - g_anim_t) / 1e6 : 0.016;
  g_anim_t = now;
  if (dt > 0.05) dt = 0.05;
  if (dt < 0.001) dt = 0.001;
  g_anim_busy = 0;
  reg_step();
  if (g_nanim > MAX_ANIM - 64) g_nanim = 0; /* names are per-row etc.: recycle; entries restart at their targets */
  double kh = 1 - exp(-dt / 0.075), kp = 1 - exp(-dt / 0.05), kf = 1 - exp(-dt / 0.14);
  for (int i = 0; i < g_nanim; i++) {
    Anim *a = &g_anim[i];
    int h = streq(s->hover, a->name);
    double th = h, tp = h && streq(s->pressed, a->name), tf = streq(s->focus, a->name);
    if (g_dump && g_snap_anim()) { a->hv = th; a->pr = tp; a->fc = tf; continue; }
    a->hv = ease_to(a->hv, th, kh);
    a->pr = ease_to(a->pr, tp, kp);
    a->fc = ease_to(a->fc, tf, kf);
  }
}

static Col mixc(Col a, Col b, double t) {
  return (Col){a.r + (b.r - a.r) * t, a.g + (b.g - a.g) * t, a.b + (b.b - a.b) * t, a.a + (b.a - a.a) * t};
}

static Col pick(Slot *s, Cmd *c) {
  if (c->on[0] && c->has) {
    Anim *a = anim_of(s, c->on);
    if (a) {
      Col k = c->c[0];
      if (c->has & 1) k = mixc(k, c->c[1], a->hv);
      if (c->has & 2) k = mixc(k, c->c[2], a->pr);
      if (c->has & 4) k = mixc(k, c->c[3], a->fc);
      return k;
    }
    int hov = streq(s->hover, c->on);
    if ((c->has & 2) && hov && streq(s->pressed, c->on)) return c->c[2];
    if ((c->has & 4) && streq(s->focus, c->on)) return c->c[3];
    if ((c->has & 1) && hov) return c->c[1];
  }
  return c->c[0];
}

static void round_path(cairo_t *cr, double x, double y, double w, double h, double r) {
  if (r < 0) r = 0;
  if (r * 2 > w) r = w / 2;
  if (r * 2 > h) r = h / 2;
  cairo_new_sub_path(cr);
  cairo_arc(cr, x + w - r, y + r, r, -G_PI / 2, 0);
  cairo_arc(cr, x + w - r, y + h - r, r, 0, G_PI / 2);
  cairo_arc(cr, x + r, y + h - r, r, G_PI / 2, G_PI);
  cairo_arc(cr, x + r, y + r, r, G_PI, 3 * G_PI / 2);
  cairo_close_path(cr);
}

static void stroke_style(cairo_t *cr, int width) {
  cairo_set_line_width(cr, width > 0 ? width : 1);
  cairo_set_line_cap(cr, CAIRO_LINE_CAP_ROUND);
  cairo_set_line_join(cr, CAIRO_LINE_JOIN_ROUND);
}

static void paint_shadow(cairo_t *cr, Cmd *c) {
  int blur = c->blur > 0 ? c->blur : 8;
  if (blur > 32) blur = 32;
  Col k = c->c[0];
  for (int i = blur; i >= 1; i--) {
    double t = (double)i / (double)blur;
    cairo_set_source_rgba(cr, k.r, k.g, k.b, k.a * 0.07 * (1.0 - t * 0.4));
    round_path(cr, c->x - i, c->y - i + 2, c->w + i * 2, c->h + i * 2, c->r + i);
    cairo_fill(cr);
  }
}

static void paint_sel(cairo_t *cr, PangoLayout *l, int a, int b, Col col) {
  PangoLayoutIter *it = pango_layout_get_iter(l);
  set_col(cr, col);
  do {
    PangoLayoutLine *line = pango_layout_iter_get_line_readonly(it);
    PangoRectangle lr;
    pango_layout_iter_get_line_extents(it, NULL, &lr);
    int ls = line->start_index, le = line->start_index + line->length;
    int sa = a > ls ? a : ls, sb = b < le ? b : le;
    int *ranges = NULL, nr = 0;
    if (sb > sa || (a <= le && b > le)) {
      if (sb > sa) pango_layout_line_get_x_ranges(line, sa, sb, &ranges, &nr);
      for (int i = 0; i < nr; i++) {
        double x0 = (double)ranges[2 * i] / PANGO_SCALE, x1 = (double)ranges[2 * i + 1] / PANGO_SCALE;
        cairo_rectangle(cr, x0, (double)lr.y / PANGO_SCALE, x1 - x0, (double)lr.height / PANGO_SCALE);
        cairo_fill(cr);
      }
      g_free(ranges);
      if (b > le && a <= le) {
        double ex = (double)(lr.x + lr.width) / PANGO_SCALE;
        cairo_rectangle(cr, ex, (double)lr.y / PANGO_SCALE, 6, (double)lr.height / PANGO_SCALE);
        cairo_fill(cr);
      }
    }
  } while (pango_layout_iter_next_line(it));
  pango_layout_iter_free(it);
}

/* ---- SQL syntax colouring (pango foreground attributes over the edit layout) ---- */

static const char *k_sql_kw[] = {
  "select","from","where","and","or","not","null","is","in","as","join","left","right","inner","outer",
  "full","cross","on","group","by","order","having","limit","offset","insert","into","values","update",
  "set","delete","create","drop","alter","table","index","unique","database","schema","view","show",
  "describe","explain","distinct","union","all","case","when","then","else","end","primary","key",
  "foreign","references","default","true","false","like","between","exists","asc","desc","begin",
  "commit","rollback","databases","schemas","tables","indexes","metrics","use","with","over","using",
  "int","integer","bigint","text","varchar","real","float","double","boolean","bool","date","timestamp",
  "json","blob","if","add","column","rename","to","truncate","grant","revoke","analyze","vacuum", NULL};

static int sql_is_kw(const char *w, int n) {
  char b[16];
  if (n <= 0 || n >= (int)sizeof b) return 0;
  for (int i = 0; i < n; i++) b[i] = (char)g_ascii_tolower(w[i]);
  b[n] = 0;
  for (int i = 0; k_sql_kw[i]; i++)
    if (streq(b, k_sql_kw[i])) return 1;
  return 0;
}

static void hl_add(PangoAttrList *al, int a, int b, Col col) {
  if (b <= a) return;
  PangoAttribute *at = pango_attr_foreground_new((guint16)(col.r * 65535), (guint16)(col.g * 65535),
                                                 (guint16)(col.b * 65535));
  at->start_index = (guint)a;
  at->end_index = (guint)b;
  pango_attr_list_insert(al, at);
}

static void sql_highlight(PangoLayout *l, const char *s, int n, Col *hl) {
  PangoAttrList *al = pango_attr_list_new();
  int i = 0;
  while (i < n) {
    unsigned char ch = (unsigned char)s[i];
    if (ch == '-' && i + 1 < n && s[i + 1] == '-') {
      int a = i;
      while (i < n && s[i] != '\n') i++;
      hl_add(al, a, i, hl[3]);
    } else if (ch == '/' && i + 1 < n && s[i + 1] == '*') {
      int a = i;
      i += 2;
      while (i + 1 < n && !(s[i] == '*' && s[i + 1] == '/')) i++;
      i = i + 1 < n ? i + 2 : n;
      hl_add(al, a, i, hl[3]);
    } else if (ch == '\'' || ch == '"') {
      int a = i;
      char q = (char)ch;
      i++;
      while (i < n) {
        if (s[i] == q) {
          if (i + 1 < n && s[i + 1] == q) { i += 2; continue; }
          i++;
          break;
        }
        i++;
      }
      hl_add(al, a, i, hl[1]);
    } else if (g_ascii_isdigit((gchar)ch)) {
      int a = i;
      while (i < n && (g_ascii_isalnum((gchar)s[i]) || s[i] == '.')) i++;
      hl_add(al, a, i, hl[2]);
    } else if (g_ascii_isalpha((gchar)ch) || ch == '_') {
      int a = i;
      while (i < n && (g_ascii_isalnum((gchar)s[i]) || s[i] == '_')) i++;
      if (sql_is_kw(s + a, i - a)) hl_add(al, a, i, hl[0]);
    } else {
      i++;
    }
  }
  pango_layout_set_attributes(l, al);
  pango_attr_list_unref(al);
}

static void paint_edit(Slot *s, cairo_t *cr, Cmd *c) {
  Edit *e = edit_find(c->name, 1);
  if (!e) return;
  e->size = c->size > 0 ? c->size : 13;
  e->mono = c->mono;
  e->weight = c->weight > 0 ? c->weight : 400;
  e->pw = c->pw;
  int focused = streq(s->focus, c->name);
  /* gutter width from the number of lines (line numbers drawn in the host, scrolled with the text) */
  int gw = 0, nlines = 1;
  if (c->gutter) {
    for (const char *p = e->t->str; *p; p++)
      if (*p == '\n') nlines++;
    int digits = 2;
    for (int v = nlines; v >= 100; v /= 10) digits++;
    PangoLayout *m = mk_layout(cr, "0", e->size, e->mono, 400);
    int dw, dh;
    pango_layout_get_pixel_size(m, &dw, &dh);
    g_object_unref(m);
    gw = digits * dw + 22;
  }
  int tx = c->x + gw, tw = c->w - gw;
  e->vx = tx; e->vy = c->y; e->vw = tw; e->vh = c->h;
  cairo_save(cr);
  cairo_rectangle(cr, c->x, c->y, c->w, c->h);
  cairo_clip(cr);
  PangoLayout *l = edit_layout(cr, e, 1);
  int pre_off = (e->pre && *e->pre) ? (int)strlen(e->pre) : 0;
  if (c->lang && !pre_off) sql_highlight(l, e->t->str, (int)e->t->len, c->hl);
  int lw, lh;
  pango_layout_get_pixel_size(l, &lw, &lh);
  int cidx = e->caret + (pre_off ? e->pre_cursor : 0);
  PangoRectangle cp;
  pango_layout_get_cursor_pos(l, cidx, &cp, NULL);
  double cx = (double)cp.x / PANGO_SCALE, cy = (double)cp.y / PANGO_SCALE,
         ch = (double)cp.height / PANGO_SCALE;
  if (ch < 4) ch = e->size + 4;
  if (e->reveal) {
    if (cx - e->sx > tw - 3) e->sx = cx - tw + 3;
    if (cx - e->sx < 0) e->sx = cx;
    if (cy + ch - e->sy > c->h) e->sy = cy + ch - c->h;
    if (cy - e->sy < 0) e->sy = cy;
    e->reveal = 0;
  }
  double maxx = (double)lw - tw + 3, maxy = (double)lh - c->h;
  if (e->sx > maxx) e->sx = maxx;
  if (e->sx < 0) e->sx = 0;
  if (!e->multiline) e->sy = 0;
  if (e->sy > maxy) e->sy = maxy;
  if (e->sy < 0) e->sy = 0;
  if (c->gutter) {
    /* current-line band + line numbers (vertical scroll follows the text) */
    int caret_line = 0;
    for (int i = 0; i < e->caret && i < (int)e->t->len; i++)
      if (e->t->str[i] == '\n') caret_line++;
    PangoLayoutIter *it = pango_layout_get_iter(l);
    int ln = 0;
    do {
      PangoLayoutLine *line = pango_layout_iter_get_line_readonly(it);
      PangoRectangle lr;
      pango_layout_iter_get_line_extents(it, NULL, &lr);
      if (!line->is_paragraph_start) continue;
      double ly = c->y - e->sy + (double)lr.y / PANGO_SCALE;
      double lhh = (double)lr.height / PANGO_SCALE;
      if (ly + lhh >= c->y && ly <= c->y + c->h) {
        if (ln == caret_line && focused) {
          set_col(cr, c->hl[5]);
          cairo_rectangle(cr, c->x, ly, c->w, lhh);
          cairo_fill(cr);
        }
        char nb[16];
        g_snprintf(nb, sizeof nb, "%d", ln + 1);
        PangoLayout *nl = mk_layout(cr, nb, e->size, e->mono, 400);
        int nw, nh;
        pango_layout_get_pixel_size(nl, &nw, &nh);
        set_col(cr, ln == caret_line ? c->c[0] : c->hl[4]);
        cairo_move_to(cr, c->x + gw - 12 - nw, ly);
        pango_cairo_show_layout(cr, nl);
        g_object_unref(nl);
      }
      ln++;
    } while (pango_layout_iter_next_line(it));
    pango_layout_iter_free(it);
  }
  cairo_rectangle(cr, tx, c->y, tw, c->h);
  cairo_clip(cr);
  cairo_translate(cr, tx - e->sx, c->y - e->sy);
  int a, b;
  sel_range(e, &a, &b);
  if (b > a && !pre_off && focused) paint_sel(cr, l, a, b, c->c[1]);
  else if (b > a && !pre_off) paint_sel(cr, l, a, b, (Col){c->c[1].r, c->c[1].g, c->c[1].b, c->c[1].a * 0.5});
  if (e->t->len == 0 && !pre_off && c->text && *c->text) {
    PangoLayout *ph = mk_layout(cr, c->text, e->size, e->mono, e->weight);
    set_col(cr, c->c[3]);
    pango_cairo_show_layout(cr, ph);
    g_object_unref(ph);
  } else {
    set_col(cr, c->c[0]);
    cairo_move_to(cr, 0, 0);
    pango_cairo_show_layout(cr, l);
  }
  if (focused && g_blink) {
    set_col(cr, c->c[2]);
    cairo_rectangle(cr, cx, cy, 1.5, ch);
    cairo_fill(cr);
  }
  g_object_unref(l);
  cairo_restore(cr);
  e->cpx = (int)(tx + cx - e->sx);
  e->cpy = (int)(c->y + cy - e->sy);
  e->cph = (int)ch;
#ifndef LYN_GUI_NO_GTK
  if (!g_dump && focused && s->im) {
    GdkRectangle r = {(int)(tx + cx - e->sx), (int)(c->y + cy - e->sy), 2, (int)ch};
    gtk_im_context_set_cursor_location(GTK_IM_CONTEXT(s->im), &r);
  }
#endif
}

static void paint_scrollbar(Slot *s, cairo_t *cr, const char *name) {
  ScrollSt *st = scr_find(name, 0);
  if (!st || st->content <= st->h) return;
  double ty, th;
  thumb_geom(st, &ty, &th);
  int hot = streq(s->scr_drag, name) || in_rect(s->mx, s->my, st->x, st->y, st->w, st->h);
  set_col(cr, hot ? st->barh : st->bar);
  round_path(cr, st->x + st->w - 8, ty + 2, 5, th - 4, 2.5);
  cairo_fill(cr);
}

static void paint_hscrollbar(Slot *s, cairo_t *cr, const char *name) {
  ScrollSt *st = scr_find(name, 0);
  if (!st || st->contentw <= st->w) return;
  double m = scr_maxx(st), t = (double)st->w * st->w / st->contentw;
  if (t < 28) t = 28;
  double tx = st->x + (m > 0 ? st->offx / m * (st->w - t) : 0);
  int hot = streq(s->scr_drag, name) || in_rect(s->mx, s->my, st->x, st->y, st->w, st->h);
  set_col(cr, hot ? st->barh : st->bar);
  round_path(cr, tx + 2, st->y + st->h - 8, t - 4, 5, 2.5);
  cairo_fill(cr);
}

static void render(Slot *s, cairo_t *cr) {
  cairo_set_antialias(cr, CAIRO_ANTIALIAS_BEST);
  cairo_set_font_options(cr, g_fopt);
  cairo_set_source_rgb(cr, 0.07, 0.07, 0.08);
  cairo_paint(cr);
  anim_step(s);
  double galpha[16];
  int gplain[16];
  int ngrp = 0;
  for (int i = 0; i < s->ncmds; i++) {
    Cmd *c = &s->cmds[i];
    Cmd tmp;
    if (c->rx || c->ry) {
      tmp = *c;
      tmp.x += (int)lround(reg_val(c->rx));
      tmp.y += (int)lround(reg_val(c->ry));
      c = &tmp;
    }
    Col col = pick(s, c);
    switch (c->kind) {
    case D_FILL:
      set_col(cr, col);
      cairo_paint(cr);
      break;
    case D_RECT:
      set_col(cr, col);
      if (c->filled) {
        cairo_rectangle(cr, c->x, c->y, c->w, c->h);
        cairo_fill(cr);
      } else {
        stroke_style(cr, c->width);
        cairo_rectangle(cr, c->x + 0.5, c->y + 0.5, c->w - 1, c->h - 1);
        cairo_stroke(cr);
      }
      break;
    case D_ROUND:
      set_col(cr, col);
      if (c->filled) {
        round_path(cr, c->x, c->y, c->w, c->h, c->r);
        cairo_fill(cr);
      } else {
        stroke_style(cr, c->width);
        round_path(cr, c->x + 0.5, c->y + 0.5, c->w - 1, c->h - 1, c->r);
        cairo_stroke(cr);
      }
      break;
    case D_CIRCLE:
      set_col(cr, col);
      cairo_arc(cr, c->x, c->y, c->r > 0 ? c->r : 1, 0, 2 * G_PI);
      if (c->filled) cairo_fill(cr);
      else {
        stroke_style(cr, c->width);
        cairo_stroke(cr);
      }
      break;
    case D_LINE:
      set_col(cr, col);
      stroke_style(cr, c->width);
      cairo_move_to(cr, c->x + 0.5, c->y + 0.5);
      cairo_line_to(cr, c->x2 + 0.5, c->y2 + 0.5);
      cairo_stroke(cr);
      break;
    case D_GRAD: {
      cairo_pattern_t *p = c->vertical ? cairo_pattern_create_linear(c->x, c->y, c->x, c->y + c->h)
                                       : cairo_pattern_create_linear(c->x, c->y, c->x + c->w, c->y);
      cairo_pattern_add_color_stop_rgba(p, 0, c->c[0].r, c->c[0].g, c->c[0].b, c->c[0].a);
      cairo_pattern_add_color_stop_rgba(p, 1, c->c[1].r, c->c[1].g, c->c[1].b, c->c[1].a);
      cairo_set_source(cr, p);
      cairo_rectangle(cr, c->x, c->y, c->w, c->h);
      cairo_fill(cr);
      cairo_pattern_destroy(p);
      break;
    }
    case D_SHADOW:
      paint_shadow(cr, c);
      break;
    case D_TEXT: {
      PangoLayout *l = mk_layout(cr, c->text, c->size, c->mono, c->weight);
      if (c->w > 0) {
        pango_layout_set_width(l, c->w * PANGO_SCALE);
        pango_layout_set_ellipsize(l, PANGO_ELLIPSIZE_END);
        pango_layout_set_single_paragraph_mode(l, TRUE);
        pango_layout_set_alignment(l, c->align == 1 ? PANGO_ALIGN_CENTER
                                                    : c->align == 2 ? PANGO_ALIGN_RIGHT : PANGO_ALIGN_LEFT);
      }
      set_col(cr, col);
      cairo_move_to(cr, c->x, c->y);
      pango_cairo_show_layout(cr, l);
      g_object_unref(l);
      break;
    }
    case D_IMAGE: {
      cairo_surface_t *img = cairo_image_surface_create_from_png(c->text ? c->text : "");
      if (cairo_surface_status(img) == CAIRO_STATUS_SUCCESS) {
        int iw = cairo_image_surface_get_width(img), ih = cairo_image_surface_get_height(img);
        if (iw > 0 && ih > 0) {
          cairo_save(cr);
          cairo_translate(cr, c->x, c->y);
          cairo_scale(cr, (double)c->w / iw, (double)c->h / ih);
          cairo_set_source_surface(cr, img, 0, 0);
          cairo_paint(cr);
          cairo_restore(cr);
        }
      }
      cairo_surface_destroy(img);
      break;
    }
    case D_GROUP_BEGIN: {
      double al = c->ra ? reg_val(c->ra) / 255.0 : (double)c->w / 255.0;
      if (al < 0) al = 0;
      if (al > 1) al = 1;
      cairo_save(cr);
      cairo_translate(cr, c->x, c->y);
      int plain = al >= 0.999;
      if (!plain) cairo_push_group(cr);
      if (ngrp < 16) { galpha[ngrp] = al; gplain[ngrp++] = plain; }
      break;
    }
    case D_GROUP_END:
      if (ngrp > 0) {
        ngrp--;
        if (!gplain[ngrp]) {
          cairo_pop_group_to_source(cr);
          cairo_paint_with_alpha(cr, galpha[ngrp]);
        }
        cairo_restore(cr);
      }
      break;
    case D_CLIP:
      cairo_save(cr);
      cairo_rectangle(cr, c->x, c->y, c->w, c->h);
      cairo_clip(cr);
      break;
    case D_UNCLIP:
      cairo_restore(cr);
      break;
    case D_EDIT:
      paint_edit(s, cr, c);
      break;
    case D_SCROLL_BEGIN: {
      ScrollSt *st = scr_find(c->name, 0);
      cairo_save(cr);
      cairo_rectangle(cr, c->x, c->y, c->w, c->h);
      cairo_clip(cr);
      if (st) cairo_translate(cr, -st->offx, -st->off);
      break;
    }
    case D_SCROLL_END:
      cairo_restore(cr);
      paint_scrollbar(s, cr, c->name);
      paint_hscrollbar(s, cr, c->name);
      break;
    }
  }
}

static int snapshot_png(Slot *s, const char *path) {
  int w = s->cw > 0 ? s->cw : 1280, h = s->ch > 0 ? s->ch : 800;
  cairo_surface_t *sf = cairo_image_surface_create(CAIRO_FORMAT_ARGB32, w, h);
  cairo_t *cr = cairo_create(sf);
  render(s, cr);
  cairo_destroy(cr);
  cairo_status_t st = cairo_surface_write_to_png(sf, path);
  cairo_surface_destroy(sf);
  return st == CAIRO_STATUS_SUCCESS;
}

/* ------------------------------------------------------------ live (GTK) */

#ifndef LYN_GUI_NO_GTK
static int mods_of(GdkModifierType st) {
  int m = 0;
  if (st & GDK_SHIFT_MASK) m |= 1;
  if (st & GDK_CONTROL_MASK) m |= 2;
  if (st & GDK_ALT_MASK) m |= 4;
  if (st & GDK_SUPER_MASK) m |= 8;
  return m;
}

/* Animations are driven by the frame clock: queue_draw() from inside a draw func is not a reliable
 * way to get the next frame (measured: 2-6 draws/s in a real compositor), a tick callback is.
 * The tick exists only while something animates, so an idle window stays idle. */
static gboolean anim_tick(GtkWidget *w, GdkFrameClock *fc, gpointer d) {
  (void)fc;
  Slot *s = slot((int)(intptr_t)d);
  if (!s) return G_SOURCE_REMOVE;
  gtk_widget_queue_draw(w);
  if (g_anim_busy) { s->idle_ticks = 0; return G_SOURCE_CONTINUE; }
  if (++s->idle_ticks > 3) { s->tick = 0; return G_SOURCE_REMOVE; }
  return G_SOURCE_CONTINUE;
}

static void anim_kick(Slot *s) {
  if (!s || !s->area || s->tick) { if (s) s->idle_ticks = 0; return; }
  s->idle_ticks = 0;
  s->tick = gtk_widget_add_tick_callback(GTK_WIDGET(s->area), anim_tick, (gpointer)(intptr_t)(s - g_slots), NULL);
}

static int g_dbg_motion;
static void canvas_draw_cb(GtkDrawingArea *area, cairo_t *cr, int w, int h, gpointer data) {
  (void)area;
  Slot *s = slot((int)(intptr_t)data);
  if (!s) return;
  int sc = gtk_widget_get_scale_factor(GTK_WIDGET(s->area));
  if (s->cw != w || s->ch != h || s->scale != sc) {
    s->cw = w; s->ch = h; s->scale = sc > 0 ? sc : 1;
    push_tok("resize");
  }
  Slot *win = slot(s->win);
  if (win) {
    s->maximized = gtk_window_is_maximized(GTK_WINDOW(win->w)) ? 1 : 0;
    win->maximized = s->maximized;
  }
  static int fps_on = -1;
  if (fps_on < 0) fps_on = getenv("LYN_GUI_FPS") ? 1 : 0;
  gint64 t0 = fps_on ? g_get_monotonic_time() : 0;
  render(s, cr);
  if (fps_on) { /* LYN_GUI_FPS=1: per-second draw count, render cost and frame gap on stderr */
    static gint64 last, win0;
    static int n, over;
    static double sum, mx, gsum, gmx;
    gint64 t1 = g_get_monotonic_time();
    double ms = (t1 - t0) / 1000.0, gap = last ? (t0 - last) / 1000.0 : 0;
    last = t0;
    n++; sum += ms; if (ms > mx) mx = ms;
    gsum += gap; if (gap > gmx) gmx = gap;
    if (ms > 16.6) over++;
    if (!win0) win0 = t1;
    if (t1 - win0 >= 1000000) {
      fprintf(stderr, "gui-fps: %d draws/s, render avg %.1f max %.1f ms (%d > 16.6), gap avg %.1f max %.1f ms, busy=%d, %d cmds, motion=%d\n",
              n, sum / n, mx, over, gsum / n, gmx, g_anim_busy, s->ncmds, g_dbg_motion);
      g_dbg_motion = 0;
      win0 = t1; n = over = 0; sum = mx = gsum = gmx = 0;
    }
  }
  if (g_anim_busy) anim_kick(s);
}

static void cb_motion(GtkEventControllerMotion *ctl, double x, double y, gpointer d) {
  Slot *s = slot((int)(intptr_t)d);
  if (!s) return;
  g_dbg_motion++;
  GdkModifierType st = gtk_event_controller_get_current_event_state(GTK_EVENT_CONTROLLER(ctl));
  ev_motion(s, (int)(x + 0.5), (int)(y + 0.5), mods_of(st));
}

static void cb_leave(GtkEventControllerMotion *ctl, gpointer d) {
  (void)ctl;
  Slot *s = slot((int)(intptr_t)d);
  if (!s) return;
  if (s->hover[0]) {
    s->hover[0] = 0;
    push_tok("hover:");
    plat_redraw(s);
  }
}

static void cb_pressed(GtkGestureClick *g, int n, double x, double y, gpointer d) {
  Slot *s = slot((int)(intptr_t)d);
  if (!s) return;
  PressCtx pc = {gtk_gesture_get_device(GTK_GESTURE(g)),
                 gtk_event_controller_get_current_event_time(GTK_EVENT_CONTROLLER(g)),
                 (int)gtk_gesture_single_get_current_button(GTK_GESTURE_SINGLE(g)), 1};
  GdkModifierType st = gtk_event_controller_get_current_event_state(GTK_EVENT_CONTROLLER(g));
  gtk_widget_grab_focus(GTK_WIDGET(s->area));
  g_press = &pc;
  ev_button(s, (int)(x + 0.5), (int)(y + 0.5), pc.button, mods_of(st), 1, n);
  g_press = NULL;
}

static void cb_released(GtkGestureClick *g, int n, double x, double y, gpointer d) {
  (void)n;
  Slot *s = slot((int)(intptr_t)d);
  if (!s) return;
  GdkModifierType st = gtk_event_controller_get_current_event_state(GTK_EVENT_CONTROLLER(g));
  ev_button(s, (int)(x + 0.5), (int)(y + 0.5),
            (int)gtk_gesture_single_get_current_button(GTK_GESTURE_SINGLE(g)), mods_of(st), 0, 1);
}

static gboolean cb_scroll(GtkEventControllerScroll *ctl, double dx, double dy, gpointer d) {
  Slot *s = slot((int)(intptr_t)d);
  if (!s) return FALSE;
  double k = gtk_event_controller_scroll_get_unit(ctl) == GDK_SCROLL_UNIT_WHEEL ? 48.0 : 1.0;
  ev_scroll(s, s->mx, s->my, dx * k, dy * k);
  return TRUE;
}

static gboolean cb_key(GtkEventControllerKey *ctl, guint keyval, guint keycode,
                       GdkModifierType state, gpointer d) {
  (void)ctl; (void)keycode;
  Slot *s = slot((int)(intptr_t)d);
  if (!s) return FALSE;
  const char *name = gdk_keyval_name(keyval);
  gunichar u = gdk_keyval_to_unicode(keyval);
  char utf[8] = "";
  if (u && g_unichar_isprint(u)) utf[g_unichar_to_utf8(u, utf)] = 0;
  ev_key(s, name ? name : "", mods_of(state), utf);
  return TRUE;
}

static void cb_im_commit(GtkIMContext *im, const char *str, gpointer d) {
  (void)im;
  Slot *s = slot((int)(intptr_t)d);
  if (s) ev_text(s, str);
}

static void cb_im_pre(GtkIMContext *im, gpointer d) {
  Slot *s = slot((int)(intptr_t)d);
  if (!s) return;
  Edit *e = focused_edit(s);
  char *str = NULL;
  int cur = 0;
  gtk_im_context_get_preedit_string(im, &str, NULL, &cur);
  if (e) {
    g_free(e->pre);
    e->pre = (str && *str) ? g_strdup(str) : NULL;
    int bytes = 0;
    if (e->pre) {
      const char *p = e->pre;
      for (int i = 0; i < cur && *p; i++) p = g_utf8_next_char(p);
      bytes = (int)(p - e->pre);
    }
    e->pre_cursor = bytes;
  }
  g_free(str);
  plat_redraw(s);
}

static void cb_destroy(GtkWidget *w, gpointer d) {
  (void)w;
  Slot *s = slot((int)(intptr_t)d);
  if (s) {
    s->w = NULL;
    s->area = NULL;
    if (s->canvas) {
      Slot *c = slot(s->canvas);
      if (c) c->area = NULL;
    }
  }
  push_tok("quit");
}

static gboolean blink_cb(gpointer d) {
  (void)d;
  g_blink = !g_blink;
  for (int i = 1; i < g_next; i++) {
    Slot *s = &g_slots[i];
    if (s->kind == 2 && s->focus[0] && focused_edit(s)) plat_redraw(s);
  }
  return G_SOURCE_CONTINUE;
}
#endif

/* ----------------------------------------------------- slot/cmd helpers */

static Cmd *push_cmd(Slot *s) {
  if (s->ncmds >= MAX_CMDS) {
    s->dropped++;
    return NULL;
  }
  if (s->ncmds >= s->cap) {
    int cap = s->cap ? s->cap * 2 : 256;
    Cmd *n = realloc(s->cmds, (size_t)cap * sizeof(Cmd));
    if (!n) return NULL;
    s->cmds = n;
    s->cap = cap;
  }
  Cmd *c = &s->cmds[s->ncmds++];
  memset(c, 0, sizeof *c);
  c->filled = 1;
  c->width = 1;
  return c;
}

static void cmds_clear(Slot *s) {
  for (int i = 0; i < s->ncmds; i++) g_free(s->cmds[i].text);
  s->ncmds = 0;
  s->dropped = 0;
  s->truncated = 0;
}

static Col DEF_TEXT = {0.93, 0.93, 0.95, 1};

static void variants(Cmd *c, J *j, Col base) {
  c->c[0] = parse_col(J_str(j, "color"), base);
  cpy(c->on, sizeof c->on, J_str(j, "on"));
  if (c->on[0]) {
    if (J_has(j, "hv")) { c->c[1] = parse_col(J_str(j, "hv"), base); c->has |= 1; }
    if (J_has(j, "pr")) { c->c[2] = parse_col(J_str(j, "pr"), base); c->has |= 2; }
    if (J_has(j, "fc")) { c->c[3] = parse_col(J_str(j, "fc"), base); c->has |= 4; }
  }
}

static Region *reg_add(Slot *s) {
  if (s->nregs >= s->capr) {
    int cap = s->capr ? s->capr * 2 : 64;
    Region *n = realloc(s->regs, (size_t)cap * sizeof(Region));
    if (!n) return NULL;
    s->regs = n;
    s->capr = cap;
  }
  Region *r = &s->regs[s->nregs++];
  memset(r, 0, sizeof *r);
  return r;
}

/* ----------------------------------------------------------- dialogs */

#ifndef LYN_GUI_NO_GTK
typedef struct {
  int done;
  int choice;
  char *path;
} DlgWait;

static void alert_done(GObject *src, GAsyncResult *res, gpointer d) {
  DlgWait *w = d;
  w->choice = gtk_alert_dialog_choose_finish(GTK_ALERT_DIALOG(src), res, NULL);
  w->done = 1;
}

static void file_done(GObject *src, GAsyncResult *res, gpointer d) {
  DlgWait *w = d;
  GFile *f = (w->choice == 1) ? gtk_file_dialog_save_finish(GTK_FILE_DIALOG(src), res, NULL)
                              : gtk_file_dialog_open_finish(GTK_FILE_DIALOG(src), res, NULL);
  if (f) {
    w->path = g_file_get_path(f);
    g_object_unref(f);
  }
  w->done = 1;
}

static GtkWindow *dlg_parent(void) {
  Slot *w = last_window();
  return w && w->w ? GTK_WINDOW(w->w) : NULL;
}
#endif

static int do_alert(const char *title, const char *msg, int confirm) {
  (void)title; (void)msg; (void)confirm;
  if (g_dump) return 1;
#ifndef LYN_GUI_NO_GTK
  GtkAlertDialog *d = gtk_alert_dialog_new("%s", title && *title ? title : "Lyn");
  gtk_alert_dialog_set_detail(d, msg ? msg : "");
  gtk_alert_dialog_set_modal(d, TRUE);
  static const char *two[] = {"Cancel", "OK", NULL};
  static const char *one[] = {"OK", NULL};
  gtk_alert_dialog_set_buttons(d, confirm ? two : one);
  gtk_alert_dialog_set_cancel_button(d, confirm ? 0 : -1);
  gtk_alert_dialog_set_default_button(d, confirm ? 1 : 0);
  DlgWait w = {0, -1, NULL};
  gtk_alert_dialog_choose(d, dlg_parent(), NULL, alert_done, &w);
  while (!w.done) g_main_context_iteration(NULL, TRUE);
  g_object_unref(d);
  return confirm ? (w.choice == 1) : 1;
#else
  return 1;
#endif
}

static char *do_file(const char *title, int save) {
  if (g_dump) return g_strdup(save ? "/tmp/lyn_gui_dump_save.sql" : "/tmp/lyn_gui_dump_open.sql");
#ifndef LYN_GUI_NO_GTK
  GtkFileDialog *d = gtk_file_dialog_new();
  gtk_file_dialog_set_title(d, title && *title ? title : (save ? "Save" : "Open"));
  DlgWait w = {0, save ? 1 : 0, NULL};
  if (save) gtk_file_dialog_save(d, dlg_parent(), NULL, file_done, &w);
  else gtk_file_dialog_open(d, dlg_parent(), NULL, file_done, &w);
  while (!w.done) g_main_context_iteration(NULL, TRUE);
  g_object_unref(d);
  return w.path ? w.path : g_strdup("");
#else
  (void)title;
  return g_strdup("");
#endif
}

/* ---------------------------------------------------------- init / ops */

int lyn_gui_init(void) {
  if (g_inited) return 1;
  const char *env = getenv("LYN_GUI");
  if (env && strcmp(env, "dump") == 0) g_dump = 1;
#ifdef LYN_GUI_NO_GTK
  g_dump = 1;
#endif
#ifndef LYN_GUI_NO_GTK
  if (!g_dump) {
    gtk_init();
    g_timeout_add(530, blink_cb, NULL);
  }
#endif
  g_fopt = cairo_font_options_create();
  cairo_font_options_set_hint_metrics(g_fopt, CAIRO_HINT_METRICS_OFF);
  cairo_font_options_set_antialias(g_fopt, CAIRO_ANTIALIAS_GRAY);
  g_pctx = pango_font_map_create_context(pango_cairo_font_map_get_default());
  pango_cairo_context_set_font_options(g_pctx, g_fopt);
  g_clip = g_string_new("");
  g_inited = 1;
  tracef("init dump=%d", g_dump);
  return 1;
}

void lyn_gui_shutdown(void) {
  if (!g_inited) return;
  for (int i = 1; i < g_next; i++) {
    cmds_clear(&g_slots[i]);
    free(g_slots[i].cmds);
    free(g_slots[i].regs);
  }
  g_inited = 0;
}

static const char *K_QUERY[] = {
    "window_open", "canvas", "canvas_size", "snapshot", "get", "next_event", "text_measure",
    "edit_get", "clipboard_get", "alert", "file_open", "file_save", "version", "sim", "ping",
    NULL};

static int is_query(const char *op) {
  for (int i = 0; K_QUERY[i]; i++)
    if (streq(K_QUERY[i], op)) return 1;
  return 0;
}

static char *cell_int(int v) { return g_strdup_printf("%d", v); }

static char *op_get(Slot *s, const char *k) {
  if (!s) return g_strdup("");
  if (streq(k, "mx")) return cell_int(s->mx);
  if (streq(k, "my")) return cell_int(s->my);
  if (streq(k, "down")) return cell_int(s->down);
  if (streq(k, "btn")) return cell_int(s->btn);
  if (streq(k, "mods")) return cell_int(s->mods);
  if (streq(k, "w")) return cell_int(s->cw);
  if (streq(k, "h")) return cell_int(s->ch);
  if (streq(k, "scale")) return cell_int(s->scale);
  if (streq(k, "hover")) return g_strdup(s->hover);
  if (streq(k, "pressed")) return g_strdup(s->pressed);
  if (streq(k, "focus")) return g_strdup(s->focus);
  if (streq(k, "max")) return cell_int(s->maximized);
  if (streq(k, "dropped")) return cell_int(s->dropped);
  if (streq(k, "truncated")) return cell_int(s->truncated);
  if (streq(k, "cmds")) return cell_int(s->ncmds);
  if (streq(k, "regions")) return cell_int(s->nregs);
  if (g_str_has_prefix(k, "reg.")) {
    int ri = reg_idx(k + 4, 0);
    if (ri) reg_eval(&g_reg[ri - 1], g_get_monotonic_time());
    return cell_int((int)lround(reg_val(ri)));
  }
  if (g_str_has_prefix(k, "scroll.")) {
    ScrollSt *st = scr_find(k + 7, 0);
    return cell_int(st ? (int)st->off : 0);
  }
  if (g_str_has_prefix(k, "scrollx.")) {
    ScrollSt *st = scr_find(k + 8, 0);
    return cell_int(st ? (int)st->offx : 0);
  }
  if (g_str_has_prefix(k, "scrollmax.")) {
    ScrollSt *st = scr_find(k + 10, 0);
    return cell_int(st ? (int)scr_max(st) : 0);
  }
  if (g_str_has_prefix(k, "caret.")) {
    Edit *e = edit_find(k + 6, 0);
    return cell_int(e ? e->caret : 0);
  }
  if (g_str_has_prefix(k, "sel.")) {
    Edit *e = edit_find(k + 4, 0);
    int a = 0, b = 0;
    if (e) sel_range(e, &a, &b);
    return cell_int(b - a);
  }
  if (g_str_has_prefix(k, "caretx.")) {
    Edit *e = edit_find(k + 7, 0);
    return cell_int(e ? e->cpx : 0);
  }
  if (g_str_has_prefix(k, "carety.")) {
    Edit *e = edit_find(k + 7, 0);
    return cell_int(e ? e->cpy + e->cph : 0);
  }
  if (g_str_has_prefix(k, "selstart.")) {
    Edit *e = edit_find(k + 9, 0);
    int a = 0, b = 0;
    if (e) sel_range(e, &a, &b);
    return cell_int(a);
  }
  if (g_str_has_prefix(k, "len.")) {
    Edit *e = edit_find(k + 4, 0);
    return cell_int(e ? (int)e->t->len : 0);
  }
  return g_strdup("");
}

static int fail(char **reply, const char *msg) {
  *reply = g_strdup(msg);
  return 0;
}

int lyn_gui_exec(const char *json, const char *raw, size_t rawlen, char **reply, int *query) {
  *reply = NULL;
  if (query) *query = 0;
  lyn_gui_init();
  J j;
  if (!j_parse(&j, json)) {
    j_free(&j);
    if (query) *query = 1;
    return fail(reply, "bad json");
  }
  j.raw = raw;
  j.rawlen = rawlen;
  const char *op = J_str(&j, "op");
  int q = is_query(op);
  if (query) *query = q;
  int ok = 1;
  int id = J_int(&j, "id", 0);
  Slot *cv = canvas_slot(id);

#define NEED_CV()                                                                  \
  if (!cv) { ok = fail(reply, "no canvas"); goto done; }

  if (streq(op, "version")) {
    *reply = g_strdup("gui-5.0.0-own");
  } else if (streq(op, "ping")) {
    *reply = g_strdup("pong");
  } else if (streq(op, "shutdown")) {
    g_shutdown = 1;
  } else if (streq(op, "theme")) {
    if (J_has(&j, "sans")) cpy(g_sans, sizeof g_sans, J_str(&j, "sans"));
    if (J_has(&j, "mono")) cpy(g_mono, sizeof g_mono, J_str(&j, "mono"));
    redraw_all();
  } else if (streq(op, "window_open")) {
    if (g_next >= MAX_SLOTS - 2) { ok = fail(reply, "slots full"); goto done; }
    int w = J_int(&j, "w", 1280), h = J_int(&j, "h", 800);
    int wid = g_next++;
    Slot *s = &g_slots[wid];
    memset(s, 0, sizeof *s);
    s->kind = 1;
    s->decorated = 1;
    s->scale = 1;
    s->cw = w; s->ch = h;
    cpy(s->cursor, sizeof s->cursor, "default");
#ifndef LYN_GUI_NO_GTK
    if (!g_dump) {
      GtkWidget *win = gtk_window_new();
      gtk_window_set_title(GTK_WINDOW(win), J_has(&j, "title") ? J_str(&j, "title") : "Lyn");
      gtk_window_set_default_size(GTK_WINDOW(win), w, h);
      GtkWidget *area = gtk_drawing_area_new();
      gtk_widget_set_hexpand(area, TRUE);
      gtk_widget_set_vexpand(area, TRUE);
      gtk_widget_set_focusable(area, TRUE);
      gtk_window_set_child(GTK_WINDOW(win), area);
      g_signal_connect(win, "destroy", G_CALLBACK(cb_destroy), (gpointer)(intptr_t)wid);
      s->w = win;
      s->area = area;
      gtk_widget_set_visible(win, TRUE);
      for (int i = 0; i < 60; i++) {
        lyn_gui_pump();
        if (gtk_widget_get_width(area) > 1) break;
        g_usleep(2000);
      }
    }
#endif
    *reply = cell_int(wid);
  } else if (streq(op, "window_title")) {
    Slot *w = window_slot(id);
    if (!w) { ok = fail(reply, "no window"); goto done; }
#ifndef LYN_GUI_NO_GTK
    if (!g_dump && w->w) gtk_window_set_title(GTK_WINDOW(w->w), J_str(&j, "title"));
#endif
  } else if (streq(op, "window_decorated")) {
    Slot *w = window_slot(id);
    if (!w) { ok = fail(reply, "no window"); goto done; }
    w->decorated = J_int(&j, "decorated", 1);
    if (w->canvas) { Slot *c = slot(w->canvas); if (c) c->decorated = w->decorated; }
#ifndef LYN_GUI_NO_GTK
    if (!g_dump && w->w) gtk_window_set_decorated(GTK_WINDOW(w->w), w->decorated ? TRUE : FALSE);
#endif
  } else if (streq(op, "window_min_size")) {
    Slot *w = window_slot(id);
    if (!w) { ok = fail(reply, "no window"); goto done; }
    w->min_w = J_int(&j, "w", 0); w->min_h = J_int(&j, "h", 0);
#ifndef LYN_GUI_NO_GTK
    if (!g_dump && w->area) gtk_widget_set_size_request(GTK_WIDGET(w->area), w->min_w, w->min_h);
#endif
  } else if (streq(op, "window_minimize") || streq(op, "window_maximize") ||
             streq(op, "window_fullscreen") || streq(op, "window_close")) {
    Slot *w = window_slot(id);
    if (!w) { ok = fail(reply, "no window"); goto done; }
    Slot *c = w->canvas ? slot(w->canvas) : NULL;
    if (!c) { ok = fail(reply, "no canvas"); goto done; }
    if (streq(op, "window_minimize")) win_action(c, "min");
    else if (streq(op, "window_close")) win_action(c, "close");
    else if (streq(op, "window_maximize")) {
      int want = J_has(&j, "on") ? J_int(&j, "on", 1) : !w->maximized;
      if (want != w->maximized) win_action(c, "max");
    } else {
      int want = J_has(&j, "on") ? J_int(&j, "on", 1) : !w->fullscreen;
      if (want != w->fullscreen) win_action(c, "fs");
    }
  } else if (streq(op, "canvas")) {
    int pw = J_int(&j, "parent", 0);
    Slot *w = pw ? window_slot(pw) : last_window();
    if (!w) { ok = fail(reply, "no window"); goto done; }
    if (w->canvas) { *reply = cell_int(w->canvas); goto done; }
    int cid = g_next++;
    Slot *c = &g_slots[cid];
    memset(c, 0, sizeof *c);
    c->kind = 2;
    c->win = (int)(w - g_slots);
    c->decorated = w->decorated;
    c->scale = 1;
    c->cw = w->cw; c->ch = w->ch;
    cpy(c->cursor, sizeof c->cursor, "default");
    w->canvas = cid;
    c->w = w->w;
    c->area = w->area;
#ifndef LYN_GUI_NO_GTK
    if (!g_dump && c->area) {
      GtkWidget *area = GTK_WIDGET(c->area);
      gpointer key = (gpointer)(intptr_t)cid;
      gtk_drawing_area_set_draw_func(GTK_DRAWING_AREA(area), canvas_draw_cb, key, NULL);
      GtkEventController *mo = gtk_event_controller_motion_new();
      g_signal_connect(mo, "motion", G_CALLBACK(cb_motion), key);
      g_signal_connect(mo, "leave", G_CALLBACK(cb_leave), key);
      gtk_widget_add_controller(area, mo);
      GtkGesture *click = gtk_gesture_click_new();
      gtk_gesture_single_set_button(GTK_GESTURE_SINGLE(click), 0);
      g_signal_connect(click, "pressed", G_CALLBACK(cb_pressed), key);
      g_signal_connect(click, "released", G_CALLBACK(cb_released), key);
      gtk_widget_add_controller(area, GTK_EVENT_CONTROLLER(click));
      GtkEventController *sc = gtk_event_controller_scroll_new(GTK_EVENT_CONTROLLER_SCROLL_BOTH_AXES);
      g_signal_connect(sc, "scroll", G_CALLBACK(cb_scroll), key);
      gtk_widget_add_controller(area, sc);
      GtkIMContext *im = gtk_im_multicontext_new();
      gtk_im_context_set_client_widget(im, area);
      g_signal_connect(im, "commit", G_CALLBACK(cb_im_commit), key);
      g_signal_connect(im, "preedit-changed", G_CALLBACK(cb_im_pre), key);
      c->im = im;
      GtkEventController *kc = gtk_event_controller_key_new();
      gtk_event_controller_key_set_im_context(GTK_EVENT_CONTROLLER_KEY(kc), im);
      g_signal_connect(kc, "key-pressed", G_CALLBACK(cb_key), key);
      gtk_widget_add_controller(area, kc);
      gtk_widget_grab_focus(area);
      for (int i = 0; i < 20; i++) lyn_gui_pump();
      int ww = gtk_widget_get_width(area), hh = gtk_widget_get_height(area);
      if (ww > 1) c->cw = ww;
      if (hh > 1) c->ch = hh;
      c->scale = gtk_widget_get_scale_factor(area);
    }
#endif
    *reply = cell_int(cid);
  } else if (streq(op, "canvas_reset")) {
    NEED_CV();
    cmds_clear(cv);
    cv->nregs = 0;
  } else if (streq(op, "canvas_present")) {
    NEED_CV();
    if (cv->dropped) push_tok("overflow:%d", cv->dropped);
    if (cv->truncated) push_tok("truncated:%d", cv->truncated);
    plat_redraw(cv);
  } else if (streq(op, "canvas_size")) {
    NEED_CV();
    lyn_gui_pump();
    *reply = g_strdup_printf("%d,%d,%d", cv->cw, cv->ch, cv->scale);
  } else if (streq(op, "snapshot")) {
    NEED_CV();
    if (!snapshot_png(cv, J_str(&j, "path"))) { ok = fail(reply, "snapshot failed"); goto done; }
    *reply = g_strdup("ok");
  } else if (streq(op, "get")) {
    int cid = id;
    if (!cid) { Slot *w = last_window(); cid = w ? w->canvas : 0; }
    lyn_gui_pump();
    *reply = op_get(canvas_slot(cid), J_str(&j, "k"));
  } else if (streq(op, "next_event")) {
    lyn_gui_pump();
    if (g_eh == g_et) *reply = g_strdup("none");
    else {
      *reply = g_strdup(g_evq[g_eh]);
      g_eh = (g_eh + 1) % EVQ;
    }
  } else if (streq(op, "text_measure")) {
    int size = J_int(&j, "size", 13);
    PangoLayout *l = mk_layout(NULL, J_text(&j), size, J_int(&j, "mono", 0), J_int(&j, "weight", 400));
    int w, h;
    pango_layout_get_pixel_size(l, &w, &h);
    g_object_unref(l);
    *reply = cell_int(streq(J_str(&j, "k"), "h") ? h : w);
  } else if (streq(op, "region")) {
    NEED_CV();
    Region *r = reg_add(cv);
    if (!r) { ok = fail(reply, "oom"); goto done; }
    cpy(r->name, sizeof r->name, J_str(&j, "name"));
    r->x = J_int(&j, "x", 0); r->y = J_int(&j, "y", 0);
    r->w = J_int(&j, "w", 0); r->h = J_int(&j, "h", 0);
    const char *k = J_str(&j, "kind");
    r->kind = streq(k, "button") ? R_BUTTON : streq(k, "drag") ? R_DRAG : streq(k, "edit") ? R_EDIT
              : streq(k, "none") ? R_NONE : R_AREA;
    r->focusable = J_has(&j, "tab") ? J_int(&j, "tab", 0) : (r->kind == R_BUTTON || r->kind == R_EDIT);
    cpy(r->cursor, sizeof r->cursor, J_str(&j, "cursor"));
    cpy(r->act, sizeof r->act, J_str(&j, "act"));
    cpy(r->in_, sizeof r->in_, J_str(&j, "in"));
    if (r->kind == R_EDIT) edit_find(r->name, 1);
  } else if (streq(op, "scroll_begin")) {
    NEED_CV();
    const char *name = J_str(&j, "name");
    ScrollSt *st = scr_find(name, 1);
    if (!st) { ok = fail(reply, "scroll full"); goto done; }
    st->x = J_int(&j, "x", 0); st->y = J_int(&j, "y", 0);
    st->w = J_int(&j, "w", 0); st->h = J_int(&j, "h", 0);
    st->content = J_int(&j, "content", st->h);
    st->contentw = J_int(&j, "contentw", st->w);
    st->bar = parse_col(J_has(&j, "bar") ? J_str(&j, "bar") : "#ffffff30", (Col){1, 1, 1, 0.19});
    st->barh = parse_col(J_has(&j, "barh") ? J_str(&j, "barh") : "#ffffff66", (Col){1, 1, 1, 0.4});
    scr_clamp(st);
    Region *r = reg_add(cv);
    if (r) {
      cpy(r->name, sizeof r->name, name);
      r->x = st->x; r->y = st->y; r->w = st->w; r->h = st->h;
      r->kind = R_SCROLL;
    }
    Cmd *c = push_cmd(cv);
    if (!c) { ok = fail(reply, "draw cap"); goto done; }
    c->kind = D_SCROLL_BEGIN;
    c->x = st->x; c->y = st->y; c->w = st->w; c->h = st->h;
    cpy(c->name, sizeof c->name, name);
  } else if (streq(op, "scroll_end")) {
    NEED_CV();
    Cmd *c = push_cmd(cv);
    if (!c) { ok = fail(reply, "draw cap"); goto done; }
    c->kind = D_SCROLL_END;
    cpy(c->name, sizeof c->name, J_str(&j, "name"));
  } else if (streq(op, "scroll_set")) {
    ScrollSt *st = scr_find(J_str(&j, "name"), 0);
    if (st) { st->off = J_int(&j, "off", 0); st->offx = J_int(&j, "offx", (int)st->offx); scr_clamp(st); }
    redraw_all();
  } else if (streq(op, "focus")) {
    NEED_CV();
    set_focus(cv, J_str(&j, "name"));
  } else if (streq(op, "edit_cfg")) {
    Edit *e = edit_find(J_str(&j, "name"), 1);
    if (!e) { ok = fail(reply, "edits full"); goto done; }
    e->multiline = J_int(&j, "multiline", e->multiline);
    e->readonly = J_int(&j, "readonly", e->readonly);
    e->grab = J_int(&j, "grab", e->grab);
  } else if (streq(op, "edit_set")) {
    Edit *e = edit_find(J_str(&j, "name"), 1);
    if (!e) { ok = fail(reply, "edits full"); goto done; }
    char *t = g_utf8_make_valid(J_text(&j), -1);
    g_string_assign(e->t, t);
    g_free(t);
    e->caret = (int)e->t->len;
    e->anchor = -1;
    e->last_op = 0;
    e->reveal = 1;
    redraw_all();
  } else if (streq(op, "edit_select")) {
    Edit *e = edit_find(J_str(&j, "name"), 0);
    if (e) {
      int len = (int)e->t->len, a = J_int(&j, "from", 0), b = J_int(&j, "to", 0);
      if (a < 0) a = 0;
      if (b > len) b = len;
      if (a > b) a = b;
      e->anchor = a;
      e->caret = b;
      e->reveal = 1;
      redraw_all();
    }
  } else if (streq(op, "edit_insert")) {
    Edit *e = edit_find(J_str(&j, "name"), 0);
    if (e) edit_insert(e, J_text(&j));
  } else if (streq(op, "reg_set")) {
    reg_set(J_str(&j, "name"), (double)J_int(&j, "to", 0), J_has(&j, "from"), (double)J_int(&j, "from", 0),
            J_int(&j, "ms", 220), J_int(&j, "lin", 0));
    redraw_all();
  } else if (streq(op, "palette")) {
    palette_set(J_text(&j));
    redraw_all();
  } else if (streq(op, "edit_get")) {
    Edit *e = edit_find(J_str(&j, "name"), 0);
    *reply = g_strdup(e ? e->t->str : "");
  } else if (streq(op, "edit_select_all")) {
    Edit *e = edit_find(J_str(&j, "name"), 0);
    if (e) edit_select_all(e);
  } else if (streq(op, "clipboard_get")) {
    *reply = clip_get_text();
  } else if (streq(op, "clipboard_set")) {
    clip_set_text(J_text(&j));
  } else if (streq(op, "alert")) {
    *reply = cell_int(do_alert(J_str(&j, "title"), J_text(&j), J_int(&j, "confirm", 0)));
  } else if (streq(op, "file_open")) {
    *reply = do_file(J_str(&j, "title"), 0);
  } else if (streq(op, "file_save")) {
    *reply = do_file(J_str(&j, "title"), 1);
  } else if (streq(op, "sim")) {
    Slot *s = cv;
    if (!s) { Slot *w = last_window(); s = w ? canvas_slot(w->canvas) : NULL; }
    if (!s) { ok = fail(reply, "no canvas"); goto done; }
    const char *kind = J_str(&j, "kind");
    int x = J_int(&j, "x", s->mx), y = J_int(&j, "y", s->my), mods = J_int(&j, "mods", 0);
    if (streq(kind, "move")) ev_motion(s, x, y, mods);
    else if (streq(kind, "down")) { ev_motion(s, x, y, mods); ev_button(s, x, y, J_int(&j, "btn", 1), mods, 1, J_int(&j, "n", 1)); }
    else if (streq(kind, "up")) ev_button(s, x, y, J_int(&j, "btn", 1), mods, 0, 1);
    else if (streq(kind, "click")) {
      ev_motion(s, x, y, mods);
      ev_button(s, x, y, J_int(&j, "btn", 1), mods, 1, J_int(&j, "n", 1));
      ev_button(s, x, y, J_int(&j, "btn", 1), mods, 0, 1);
    } else if (streq(kind, "sleep")) {
      g_usleep((gulong)J_int(&j, "ms", 0) * 1000); /* timing tests: let animations run between ops */
    } else if (streq(kind, "scroll")) ev_scroll(s, x, y, J_int(&j, "dx", 0), J_int(&j, "dy", 0));
    else if (streq(kind, "key")) ev_key(s, J_str(&j, "key"), mods, J_str(&j, "ch"));
    else if (streq(kind, "text")) ev_text(s, J_text(&j));
    else if (streq(kind, "resize")) { s->cw = J_int(&j, "w", s->cw); s->ch = J_int(&j, "h", s->ch); push_tok("resize"); }
    else { ok = fail(reply, "bad sim kind"); goto done; }
    *reply = g_strdup("ok");
  } else if (g_str_has_prefix(op, "draw_")) {
    NEED_CV();
    Cmd *c = push_cmd(cv);
    if (!c) {
      ok = fail(reply, "draw cap");
      goto done;
    }
    c->x = J_int(&j, "x", 0); c->y = J_int(&j, "y", 0);
    c->w = J_int(&j, "w", 0); c->h = J_int(&j, "h", 0);
    if (J_has(&j, "rx")) c->rx = (short)reg_idx(J_str(&j, "rx"), 1);
    if (J_has(&j, "ry")) c->ry = (short)reg_idx(J_str(&j, "ry"), 1);
    if (J_has(&j, "ra")) c->ra = (short)reg_idx(J_str(&j, "ra"), 1);
    if (streq(op, "draw_fill")) {
      c->kind = D_FILL;
      variants(c, &j, (Col){0.07, 0.07, 0.08, 1});
    } else if (streq(op, "draw_rect")) {
      c->kind = D_RECT;
      c->filled = J_int(&j, "filled", 1);
      c->width = J_int(&j, "width", 1);
      variants(c, &j, DEF_TEXT);
    } else if (streq(op, "draw_round")) {
      c->kind = D_ROUND;
      c->r = J_int(&j, "r", 6);
      c->filled = J_int(&j, "filled", 1);
      c->width = J_int(&j, "width", 1);
      variants(c, &j, DEF_TEXT);
    } else if (streq(op, "draw_circle")) {
      c->kind = D_CIRCLE;
      c->r = J_int(&j, "r", 8);
      c->filled = J_int(&j, "filled", 1);
      c->width = J_int(&j, "width", 1);
      variants(c, &j, DEF_TEXT);
    } else if (streq(op, "draw_line")) {
      c->kind = D_LINE;
      c->x2 = J_int(&j, "x2", 0); c->y2 = J_int(&j, "y2", 0);
      c->width = J_int(&j, "width", 1);
      variants(c, &j, DEF_TEXT);
    } else if (streq(op, "draw_grad")) {
      c->kind = D_GRAD;
      c->vertical = J_int(&j, "vertical", 1);
      c->c[0] = parse_col(J_str(&j, "c0"), (Col){0.1, 0.1, 0.12, 1});
      c->c[1] = parse_col(J_str(&j, "c1"), (Col){0.07, 0.07, 0.08, 1});
    } else if (streq(op, "draw_shadow")) {
      c->kind = D_SHADOW;
      c->r = J_int(&j, "r", 8);
      c->blur = J_int(&j, "blur", 10);
      c->c[0] = parse_col(J_str(&j, "color"), (Col){0, 0, 0, 0.4});
    } else if (streq(op, "draw_text")) {
      c->kind = D_TEXT;
      c->size = J_int(&j, "size", 13);
      c->mono = J_int(&j, "mono", 0);
      c->weight = J_int(&j, "weight", 400);
      c->align = J_int(&j, "align", 0);
      variants(c, &j, DEF_TEXT);
      const char *t = J_text(&j);
      size_t n = strlen(t);
      if (n > MAX_TEXT) {
        n = MAX_TEXT;
        cv->truncated++;
        while (n > 0 && (t[n] & 0xC0) == 0x80) n--;
      }
      char *valid = g_utf8_make_valid(t, (gssize)n);
      c->text = valid;
    } else if (streq(op, "draw_image")) {
      c->kind = D_IMAGE;
      c->text = g_strdup(J_str(&j, "path"));
    } else if (streq(op, "draw_group")) {
      c->kind = D_GROUP_BEGIN;
    } else if (streq(op, "draw_group_end")) {
      c->kind = D_GROUP_END;
    } else if (streq(op, "draw_clip")) {
      c->kind = D_CLIP;
    } else if (streq(op, "draw_unclip")) {
      c->kind = D_UNCLIP;
    } else if (streq(op, "draw_edit")) {
      c->kind = D_EDIT;
      c->size = J_int(&j, "size", 13);
      c->mono = J_int(&j, "mono", 0);
      c->weight = J_int(&j, "weight", 400);
      cpy(c->name, sizeof c->name, J_str(&j, "name"));
      c->c[0] = parse_col(J_str(&j, "color"), DEF_TEXT);
      c->c[1] = parse_col(J_str(&j, "sel"), (Col){0.3, 0.45, 0.8, 0.45});
      c->c[2] = parse_col(J_str(&j, "caret"), DEF_TEXT);
      c->c[3] = parse_col(J_str(&j, "phc"), (Col){0.55, 0.55, 0.6, 1});
      c->lang = J_int(&j, "lang", 0);
      c->gutter = J_int(&j, "gutter", 0);
      c->pw = J_int(&j, "pw", 0);
      c->hl[0] = parse_col(J_str(&j, "ckw"), (Col){0.80, 0.56, 0.42, 1});
      c->hl[1] = parse_col(J_str(&j, "cstr"), (Col){0.42, 0.67, 0.45, 1});
      c->hl[2] = parse_col(J_str(&j, "cnum"), (Col){0.16, 0.67, 0.72, 1});
      c->hl[3] = parse_col(J_str(&j, "ccom"), (Col){0.48, 0.49, 0.52, 1});
      c->hl[4] = parse_col(J_str(&j, "cgut"), (Col){0.5, 0.5, 0.55, 1});
      c->hl[5] = parse_col(J_str(&j, "cline"), (Col){1, 1, 1, 0.04});
      c->text = g_strdup(J_text(&j));
      edit_find(c->name, 1);
    } else {
      cv->ncmds--;
      ok = fail(reply, "unknown draw op");
    }
  } else {
    ok = fail(reply, "unknown op");
  }
done:
  j_free(&j);
  if (!ok && !*reply) *reply = g_strdup("error");
  return ok;
#undef NEED_CV
}

/* -------------------------------------------------------------- script */

int lyn_gui_run_script(const char *buf, size_t len, LynGuiSink sink, void *ud) {
  size_t i = 0;
  int idx = 0;
  g_shutdown = 0;
  while (i < len) {
    while (i < len && (buf[i] == '\n' || buf[i] == '\r' || buf[i] == ' ')) i++;
    if (i >= len) break;
    const char *raw = NULL;
    size_t rawlen = 0;
    if (buf[i] == '@') {
      size_t j = i + 1, n = 0;
      while (j < len && buf[j] >= '0' && buf[j] <= '9') n = n * 10 + (size_t)(buf[j++] - '0');
      while (j < len && buf[j] == ' ') j++;
      size_t e = j;
      while (e < len && buf[e] != '\n') e++;
      char *line = g_strndup(buf + j, e - j);
      size_t rs = e < len ? e + 1 : e;
      if (rs + n > len) n = len - rs;
      char *rawbuf = g_strndup(buf + rs, n);
      char *reply = NULL;
      int q = 0;
      int ok = lyn_gui_exec(line, rawbuf, n, &reply, &q);
      if (sink) sink(ud, idx, q, ok, reply);
      g_free(reply);
      g_free(line);
      g_free(rawbuf);
      i = rs + n;
      idx++;
    } else {
      size_t e = i;
      while (e < len && buf[e] != '\n') e++;
      char *line = g_strndup(buf + i, e - i);
      char *reply = NULL;
      int q = 0;
      int ok = lyn_gui_exec(line, raw, rawlen, &reply, &q);
      if (sink) sink(ud, idx, q, ok, reply);
      g_free(reply);
      g_free(line);
      i = e < len ? e + 1 : e;
      idx++;
    }
    if (g_shutdown) return 0;
  }
  return 1;
}
