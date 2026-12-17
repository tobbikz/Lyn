/* JSONL driver for lyn-gui — used by std/gui.lyn via gui_eval until HostCalls land.
 * One JSON object per line → one JSON reply. Commands mirror lyn_gui.h.
 */
#include "lyn_gui.h"

#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <ctype.h>

static char *json_str(const char *blob, const char *key) {
  char needle[128];
  snprintf(needle, sizeof needle, "\"%s\":\"", key);
  const char *p = strstr(blob, needle);
  if (!p) return NULL;
  p += strlen(needle);
  const char *e = p;
  while (*e && *e != '"') {
    if (*e == '\\' && e[1]) e += 2;
    else e++;
  }
  size_t n = (size_t)(e - p);
  char *out = malloc(n + 1);
  if (!out) return NULL;
  memcpy(out, p, n);
  out[n] = 0;
  return out;
}

static int json_int(const char *blob, const char *key, int def) {
  char needle[128];
  snprintf(needle, sizeof needle, "\"%s\":", key);
  const char *p = strstr(blob, needle);
  if (!p) return def;
  p += strlen(needle);
  while (*p && isspace((unsigned char)*p)) p++;
  return atoi(p);
}

static void reply_ok(int id) {
  printf("{\"ok\":true,\"id\":%d}\n", id);
  fflush(stdout);
}

static void reply_ok_s(const char *s) {
  printf("{\"ok\":true,\"text\":\"");
  if (s) {
    for (const char *c = s; *c; c++) {
      if (*c == '"' || *c == '\\') putchar('\\');
      putchar(*c);
    }
  }
  printf("\"}\n");
  fflush(stdout);
}

static void reply_err(const char *e) {
  printf("{\"ok\":false,\"error\":\"%s\"}\n", e ? e : "err");
  fflush(stdout);
}

int main(void) {
  char line[65536];
  lyn_gui_init();
  while (fgets(line, sizeof line, stdin)) {
    char *op = json_str(line, "op");
    if (!op) {
      reply_err("missing op");
      continue;
    }
    if (strcmp(op, "version") == 0) {
      printf("{\"ok\":true,\"version\":\"gui-1.0.0\"}\n");
      fflush(stdout);
    } else if (strcmp(op, "window_open") == 0) {
      char *title = json_str(line, "title");
      int id = lyn_gui_window_open(title ? title : "Lyn", json_int(line, "w", 960),
                                   json_int(line, "h", 640));
      free(title);
      reply_ok(id);
    } else if (strcmp(op, "window_close") == 0) {
      lyn_gui_window_close(json_int(line, "id", 0));
      reply_ok(0);
    } else if (strcmp(op, "box") == 0) {
      reply_ok(lyn_gui_box(json_int(line, "parent", 0), json_int(line, "vertical", 1)));
    } else if (strcmp(op, "label") == 0) {
      char *t = json_str(line, "text");
      reply_ok(lyn_gui_label(json_int(line, "parent", 0), t ? t : ""));
      free(t);
    } else if (strcmp(op, "button") == 0) {
      char *t = json_str(line, "text");
      reply_ok(lyn_gui_button(json_int(line, "parent", 0), t ? t : "OK"));
      free(t);
    } else if (strcmp(op, "entry") == 0) {
      char *t = json_str(line, "text");
      reply_ok(lyn_gui_entry(json_int(line, "parent", 0), t ? t : ""));
      free(t);
    } else if (strcmp(op, "text") == 0) {
      reply_ok(lyn_gui_text(json_int(line, "parent", 0)));
    } else if (strcmp(op, "table") == 0) {
      char *c = json_str(line, "columns");
      reply_ok(lyn_gui_table(json_int(line, "parent", 0), c ? c : "a,b"));
      free(c);
    } else if (strcmp(op, "set_text") == 0) {
      char *t = json_str(line, "text");
      lyn_gui_set_text(json_int(line, "id", 0), t ? t : "");
      free(t);
      reply_ok(0);
    } else if (strcmp(op, "get_text") == 0) {
      char *t = lyn_gui_get_text(json_int(line, "id", 0));
      reply_ok_s(t);
      free(t);
    } else if (strcmp(op, "table_clear") == 0) {
      lyn_gui_table_clear(json_int(line, "id", 0));
      reply_ok(0);
    } else if (strcmp(op, "table_add_row") == 0) {
      char *r = json_str(line, "row");
      lyn_gui_table_add_row(json_int(line, "id", 0), r ? r : "");
      free(r);
      reply_ok(0);
    } else if (strcmp(op, "style") == 0) {
      char *css = json_str(line, "css");
      /* unescape minimal \n */
      if (css) {
        for (char *p = css; *p; p++) {
          if (*p == '\\' && p[1] == 'n') {
            *p = '\n';
            memmove(p + 1, p + 2, strlen(p + 1));
          }
        }
      }
      lyn_gui_style(css ? css : "");
      free(css);
      reply_ok(0);
    } else if (strcmp(op, "add_class") == 0) {
      char *k = json_str(line, "class");
      lyn_gui_add_class(json_int(line, "id", 0), k ? k : "");
      free(k);
      reply_ok(0);
    } else if (strcmp(op, "remove_class") == 0) {
      char *k = json_str(line, "class");
      lyn_gui_remove_class(json_int(line, "id", 0), k ? k : "");
      free(k);
      reply_ok(0);
    } else if (strcmp(op, "run") == 0) {
      lyn_gui_run();
      reply_ok(0);
    } else if (strcmp(op, "poll") == 0) {
      int live = lyn_gui_poll();
      printf("{\"ok\":true,\"live\":%d}\n", live);
      fflush(stdout);
    } else {
      reply_err("unknown op");
    }
    free(op);
  }
  lyn_gui_shutdown();
  return 0;
}
