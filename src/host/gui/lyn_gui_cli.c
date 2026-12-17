/* JSONL driver for lyn-gui — stdin session or --serve UNIX socket (Studio door). */
#include "lyn_gui.h"

#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <ctype.h>
#include <errno.h>
#include <unistd.h>
#include <sys/socket.h>
#include <sys/un.h>
#include <sys/select.h>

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

static double json_double(const char *blob, const char *key, double def) {
  char needle[128];
  snprintf(needle, sizeof needle, "\"%s\":", key);
  const char *p = strstr(blob, needle);
  if (!p) return def;
  p += strlen(needle);
  while (*p && isspace((unsigned char)*p)) p++;
  return atof(p);
}

static void reply_ok(FILE *out, int id) {
  fprintf(out, "{\"ok\":true,\"id\":%d}\n", id);
  fflush(out);
}

static void reply_ok_s(FILE *out, const char *s) {
  fprintf(out, "{\"ok\":true,\"text\":\"");
  if (s) {
    for (const char *c = s; *c; c++) {
      if (*c == '"' || *c == '\\') fputc('\\', out);
      fputc(*c, out);
    }
  }
  fprintf(out, "\"}\n");
  fflush(out);
}

static void reply_err(FILE *out, const char *e) {
  fprintf(out, "{\"ok\":false,\"error\":\"%s\"}\n", e ? e : "err");
  fflush(out);
}

static void unescape_n(char *css) {
  if (!css) return;
  for (char *p = css; *p; p++) {
    if (*p == '\\' && p[1] == 'n') {
      *p = '\n';
      memmove(p + 1, p + 2, strlen(p + 1));
    }
  }
}

static int handle_line(FILE *out, char *line) {
  char *op = json_str(line, "op");
  if (!op) {
    reply_err(out, "missing op");
    return 1;
  }
  if (strcmp(op, "version") == 0) {
    fprintf(out, "{\"ok\":true,\"version\":\"gui-2.0.0-studio\"}\n");
    fflush(out);
  } else if (strcmp(op, "window_open") == 0) {
    char *title = json_str(line, "title");
    int id = lyn_gui_window_open(title ? title : "Lyn", json_int(line, "w", 1100),
                                 json_int(line, "h", 720));
    free(title);
    reply_ok(out, id);
  } else if (strcmp(op, "window_close") == 0) {
    lyn_gui_window_close(json_int(line, "id", 0));
    reply_ok(out, 0);
  } else if (strcmp(op, "box") == 0) {
    reply_ok(out, lyn_gui_box(json_int(line, "parent", 0), json_int(line, "vertical", 1)));
  } else if (strcmp(op, "label") == 0) {
    char *t = json_str(line, "text");
    reply_ok(out, lyn_gui_label(json_int(line, "parent", 0), t ? t : ""));
    free(t);
  } else if (strcmp(op, "button") == 0) {
    char *t = json_str(line, "text");
    reply_ok(out, lyn_gui_button(json_int(line, "parent", 0), t ? t : "OK"));
    free(t);
  } else if (strcmp(op, "entry") == 0) {
    char *t = json_str(line, "text");
    reply_ok(out, lyn_gui_entry(json_int(line, "parent", 0), t ? t : ""));
    free(t);
  } else if (strcmp(op, "text") == 0) {
    reply_ok(out, lyn_gui_text(json_int(line, "parent", 0)));
  } else if (strcmp(op, "table") == 0) {
    char *c = json_str(line, "columns");
    reply_ok(out, lyn_gui_table(json_int(line, "parent", 0), c ? c : "a,b"));
    free(c);
  } else if (strcmp(op, "menubar") == 0) {
    reply_ok(out, lyn_gui_menubar(json_int(line, "parent", 0)));
  } else if (strcmp(op, "menu") == 0) {
    char *t = json_str(line, "text");
    reply_ok(out, lyn_gui_menu(json_int(line, "parent", 0), t ? t : "Menu"));
    free(t);
  } else if (strcmp(op, "menu_item") == 0) {
    char *t = json_str(line, "text");
    reply_ok(out, lyn_gui_menu_item(json_int(line, "parent", 0), t ? t : "Item"));
    free(t);
  } else if (strcmp(op, "toolbar") == 0) {
    reply_ok(out, lyn_gui_toolbar(json_int(line, "parent", 0)));
  } else if (strcmp(op, "tool_button") == 0) {
    char *t = json_str(line, "text");
    reply_ok(out, lyn_gui_tool_button(json_int(line, "parent", 0), t ? t : "Go"));
    free(t);
  } else if (strcmp(op, "notebook") == 0) {
    reply_ok(out, lyn_gui_notebook(json_int(line, "parent", 0)));
  } else if (strcmp(op, "tab") == 0) {
    char *t = json_str(line, "text");
    reply_ok(out, lyn_gui_tab(json_int(line, "parent", 0), t ? t : "Tab"));
    free(t);
  } else if (strcmp(op, "paned") == 0) {
    reply_ok(out,
             lyn_gui_paned(json_int(line, "parent", 0), json_int(line, "horizontal", 1)));
  } else if (strcmp(op, "paned_box") == 0) {
    reply_ok(out, lyn_gui_paned_box(json_int(line, "parent", 0), json_int(line, "which", 0)));
  } else if (strcmp(op, "tree") == 0) {
    char *c = json_str(line, "columns");
    reply_ok(out, lyn_gui_tree(json_int(line, "parent", 0), c ? c : "name"));
    free(c);
  } else if (strcmp(op, "tree_add") == 0) {
    char *r = json_str(line, "row");
    reply_ok(out, lyn_gui_tree_add(json_int(line, "id", 0), json_int(line, "parent_row", -1),
                                   r ? r : ""));
    free(r);
  } else if (strcmp(op, "check") == 0) {
    char *t = json_str(line, "text");
    reply_ok(out, lyn_gui_check(json_int(line, "parent", 0), t ? t : "",
                                json_int(line, "checked", 0)));
    free(t);
  } else if (strcmp(op, "combo") == 0) {
    char *t = json_str(line, "items");
    reply_ok(out, lyn_gui_combo(json_int(line, "parent", 0), t ? t : "a,b"));
    free(t);
  } else if (strcmp(op, "progress") == 0) {
    reply_ok(out, lyn_gui_progress(json_int(line, "parent", 0)));
  } else if (strcmp(op, "progress_set") == 0) {
    lyn_gui_progress_set(json_int(line, "id", 0), json_double(line, "frac", 0));
    reply_ok(out, 0);
  } else if (strcmp(op, "status") == 0) {
    char *t = json_str(line, "text");
    reply_ok(out, lyn_gui_status(json_int(line, "parent", 0), t ? t : "Ready"));
    free(t);
  } else if (strcmp(op, "alert") == 0) {
    char *ti = json_str(line, "title");
    char *m = json_str(line, "text");
    int ok = lyn_gui_alert(ti ? ti : "", m ? m : "");
    free(ti);
    free(m);
    reply_ok(out, ok);
  } else if (strcmp(op, "file_open") == 0) {
    char *ti = json_str(line, "title");
    char *p = lyn_gui_file_open(ti ? ti : "Open");
    free(ti);
    reply_ok_s(out, p);
    free(p);
  } else if (strcmp(op, "file_save") == 0) {
    char *ti = json_str(line, "title");
    char *p = lyn_gui_file_save(ti ? ti : "Save");
    free(ti);
    reply_ok_s(out, p);
    free(p);
  } else if (strcmp(op, "set_text") == 0) {
    char *t = json_str(line, "text");
    lyn_gui_set_text(json_int(line, "id", 0), t ? t : "");
    free(t);
    reply_ok(out, 0);
  } else if (strcmp(op, "get_text") == 0) {
    char *t = lyn_gui_get_text(json_int(line, "id", 0));
    reply_ok_s(out, t);
    free(t);
  } else if (strcmp(op, "get_active") == 0) {
    reply_ok(out, lyn_gui_get_active(json_int(line, "id", 0)));
  } else if (strcmp(op, "set_active") == 0) {
    lyn_gui_set_active(json_int(line, "id", 0), json_int(line, "active", 0));
    reply_ok(out, 0);
  } else if (strcmp(op, "table_clear") == 0) {
    lyn_gui_table_clear(json_int(line, "id", 0));
    reply_ok(out, 0);
  } else if (strcmp(op, "table_add_row") == 0) {
    char *r = json_str(line, "row");
    lyn_gui_table_add_row(json_int(line, "id", 0), r ? r : "");
    free(r);
    reply_ok(out, 0);
  } else if (strcmp(op, "style") == 0) {
    char *css = json_str(line, "css");
    unescape_n(css);
    lyn_gui_style(css ? css : "");
    free(css);
    reply_ok(out, 0);
  } else if (strcmp(op, "add_class") == 0) {
    char *k = json_str(line, "class");
    lyn_gui_add_class(json_int(line, "id", 0), k ? k : "");
    free(k);
    reply_ok(out, 0);
  } else if (strcmp(op, "remove_class") == 0) {
    char *k = json_str(line, "class");
    lyn_gui_remove_class(json_int(line, "id", 0), k ? k : "");
    free(k);
    reply_ok(out, 0);
  } else if (strcmp(op, "run") == 0) {
    lyn_gui_run();
    reply_ok(out, 0);
  } else if (strcmp(op, "poll") == 0) {
    LynGuiEvent ev[32];
    int n = 0;
    int live = lyn_gui_poll(ev, 32, &n);
    fprintf(out, "{\"ok\":true,\"live\":%d,\"events\":[", live);
    for (int i = 0; i < n; i++) {
      if (i) fputc(',', out);
      fprintf(out, "{\"type\":\"%s\",\"id\":%d,\"detail\":\"", ev[i].type, ev[i].id);
      for (const char *c = ev[i].detail; *c; c++) {
        if (*c == '"' || *c == '\\') fputc('\\', out);
        fputc(*c, out);
      }
      fprintf(out, "\"}");
    }
    fprintf(out, "]}\n");
    fflush(out);
  } else if (strcmp(op, "quit") == 0) {
    free(op);
    return 0;
  } else {
    reply_err(out, "unknown op");
  }
  free(op);
  return 1;
}

static int serve_unix(const char *path) {
  unlink(path);
  int fd = socket(AF_UNIX, SOCK_STREAM, 0);
  if (fd < 0) {
    perror("socket");
    return 1;
  }
  struct sockaddr_un addr;
  memset(&addr, 0, sizeof addr);
  addr.sun_family = AF_UNIX;
  snprintf(addr.sun_path, sizeof addr.sun_path, "%s", path);
  if (bind(fd, (struct sockaddr *)&addr, sizeof addr) < 0) {
    perror("bind");
    close(fd);
    return 1;
  }
  if (listen(fd, 8) < 0) {
    perror("listen");
    close(fd);
    return 1;
  }
  fprintf(stderr, "lyn_gui_cli serving %s\n", path);
  for (;;) {
    fd_set rfds;
    FD_ZERO(&rfds);
    FD_SET(fd, &rfds);
    struct timeval tv = {.tv_sec = 0, .tv_usec = 50000};
    int r = select(fd + 1, &rfds, NULL, NULL, &tv);
    if (r > 0 && FD_ISSET(fd, &rfds)) {
      int cfd = accept(fd, NULL, NULL);
      if (cfd < 0) continue;
      FILE *in = fdopen(cfd, "r+");
      if (!in) {
        close(cfd);
        continue;
      }
      char line[65536];
      while (fgets(line, sizeof line, in)) {
        if (!handle_line(in, line)) break;
      }
      fclose(in);
    }
    LynGuiEvent discard[8];
    int n = 0;
    if (!lyn_gui_poll(discard, 8, &n) && !lyn_gui_is_dump()) break;
  }
  close(fd);
  unlink(path);
  return 0;
}

static int send_unix(const char *path) {
  int fd = socket(AF_UNIX, SOCK_STREAM, 0);
  if (fd < 0) {
    perror("socket");
    return 1;
  }
  struct sockaddr_un addr;
  memset(&addr, 0, sizeof addr);
  addr.sun_family = AF_UNIX;
  snprintf(addr.sun_path, sizeof addr.sun_path, "%s", path);
  if (connect(fd, (struct sockaddr *)&addr, sizeof addr) < 0) {
    perror("connect");
    close(fd);
    return 1;
  }
  FILE *sock = fdopen(fd, "r+");
  if (!sock) {
    close(fd);
    return 1;
  }
  char line[65536];
  while (fgets(line, sizeof line, stdin)) {
    fputs(line, sock);
    fflush(sock);
    char reply[65536];
    if (!fgets(reply, sizeof reply, sock)) break;
    fputs(reply, stdout);
    fflush(stdout);
    if (strstr(line, "\"op\":\"quit\"")) break;
  }
  fclose(sock);
  return 0;
}

int main(int argc, char **argv) {
  if (argc >= 3 && strcmp(argv[1], "--serve") == 0) {
    lyn_gui_init();
    int rc = serve_unix(argv[2]);
    lyn_gui_shutdown();
    return rc;
  }
  if (argc >= 3 && strcmp(argv[1], "--send") == 0) {
    return send_unix(argv[2]);
  }
  lyn_gui_init();
  char line[65536];
  while (fgets(line, sizeof line, stdin)) {
    if (!handle_line(stdout, line)) break;
  }
  lyn_gui_shutdown();
  return 0;
}
