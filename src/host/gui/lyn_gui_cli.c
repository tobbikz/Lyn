/* lyn_gui_cli — transport for the lyn-gui host.
 *
 *   lyn_gui_cli                 stdin script -> one JSON line per op (dev / smokes)
 *   lyn_gui_cli --file F        same, from a file
 *   lyn_gui_cli --daemon DIR    start a background host (returns when ready)
 *   lyn_gui_cli --serve DIR     same, foreground
 *   lyn_gui_cli --call DIR      send DIR/req to the host; query cells land in DIR/res.N
 *   lyn_gui_cli --stop DIR      shut the host down
 *
 * The file door exists because Lyn's sh_eval rejects quotes/pipes: .lyn writes
 * DIR/req with write_file, runs `--call DIR`, then read_file(DIR/res.N).
 */
#include "lyn_gui.h"

#include <errno.h>
#include <fcntl.h>
#include <glib.h>
#include <poll.h>
#include <signal.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/socket.h>
#include <sys/stat.h>
#include <sys/un.h>
#include <sys/wait.h>
#include <unistd.h>

static char *slurp_fd(int fd, size_t *n) {
  size_t cap = 65536, len = 0;
  char *b = malloc(cap);
  if (!b) return NULL;
  for (;;) {
    if (len + 4096 > cap) {
      cap *= 2;
      char *nb = realloc(b, cap);
      if (!nb) { free(b); return NULL; }
      b = nb;
    }
    ssize_t r = read(fd, b + len, cap - len - 1);
    if (r < 0) {
      if (errno == EINTR) continue;
      break;
    }
    if (r == 0) break;
    len += (size_t)r;
  }
  b[len] = 0;
  *n = len;
  return b;
}

static void json_out(FILE *f, const char *s) {
  fputc('"', f);
  for (const unsigned char *c = (const unsigned char *)(s ? s : ""); *c; c++) {
    if (*c == '"' || *c == '\\') { fputc('\\', f); fputc(*c, f); }
    else if (*c == '\n') fputs("\\n", f);
    else if (*c == '\r') fputs("\\r", f);
    else if (*c == '\t') fputs("\\t", f);
    else if (*c < 0x20) fprintf(f, "\\u%04x", *c);
    else fputc(*c, f);
  }
  fputc('"', f);
}

static void stdout_sink(void *ud, int idx, int is_query, int ok, const char *reply) {
  (void)ud;
  printf("{\"i\":%d,\"ok\":%s", idx, ok ? "true" : "false");
  if (is_query || !ok) {
    printf(",\"v\":");
    json_out(stdout, reply);
  }
  printf("}\n");
}

typedef struct {
  const char *dir;
  int qi;
} CallCtx;

static void cell_sink(void *ud, int idx, int is_query, int ok, const char *reply) {
  CallCtx *c = ud;
  (void)idx;
  if (is_query) {
    char path[1024];
    snprintf(path, sizeof path, "%s/res.%d", c->dir, c->qi++);
    if (ok) {
      g_file_set_contents(path, reply ? reply : "", -1, NULL);
    } else {
      char *m = g_strdup_printf("ERR:%s", reply ? reply : "error");
      g_file_set_contents(path, m, -1, NULL);
      g_free(m);
    }
  }
  if (!ok) {
    char path[1024];
    snprintf(path, sizeof path, "%s/err.log", c->dir);
    FILE *f = fopen(path, "a");
    if (f) { fprintf(f, "op %d: %s\n", idx, reply ? reply : "error"); fclose(f); }
    fprintf(stderr, "lyn_gui: op %d failed: %s\n", idx, reply ? reply : "error");
  }
}

static int sock_addr(struct sockaddr_un *a, const char *dir) {
  memset(a, 0, sizeof *a);
  a->sun_family = AF_UNIX;
  int n = snprintf(a->sun_path, sizeof a->sun_path, "%s/sock", dir);
  return n > 0 && (size_t)n < sizeof a->sun_path ? 0 : -1;
}

static int connect_dir(const char *dir) {
  struct sockaddr_un a;
  if (sock_addr(&a, dir) < 0) return -1;
  int fd = socket(AF_UNIX, SOCK_STREAM, 0);
  if (fd < 0) return -1;
  if (connect(fd, (struct sockaddr *)&a, sizeof a) < 0) {
    close(fd);
    return -1;
  }
  return fd;
}

static int serve_dir(const char *dir, int announce) {
  mkdir(dir, 0700);
  char p[1024];
  struct sockaddr_un a;
  if (sock_addr(&a, dir) < 0) { fprintf(stderr, "dir too long\n"); return 1; }
  snprintf(p, sizeof p, "%s/ready", dir);
  unlink(p);
  unlink(a.sun_path);
  int lfd = socket(AF_UNIX, SOCK_STREAM, 0);
  if (lfd < 0 || bind(lfd, (struct sockaddr *)&a, sizeof a) < 0 || listen(lfd, 8) < 0) {
    perror("bind/listen");
    return 1;
  }
  lyn_gui_init();
  snprintf(p, sizeof p, "%s/pid", dir);
  char pid[32];
  snprintf(pid, sizeof pid, "%d", (int)getpid());
  g_file_set_contents(p, pid, -1, NULL);
  snprintf(p, sizeof p, "%s/ready", dir);
  g_file_set_contents(p, "1", -1, NULL);
  if (announce) fprintf(stderr, "lyn_gui_cli serving %s\n", dir);
  int running = 1;
  while (running) {
    lyn_gui_pump();
    struct pollfd pf = {lfd, POLLIN, 0};
    int r = poll(&pf, 1, 4);
    if (r <= 0) continue;
    int cfd = accept(lfd, NULL, NULL);
    if (cfd < 0) continue;
    struct timeval tv = {5, 0};
    setsockopt(cfd, SOL_SOCKET, SO_RCVTIMEO, &tv, sizeof tv);
    size_t n = 0;
    char *req = slurp_fd(cfd, &n);
    if (req) {
      CallCtx ctx = {dir, 0};
      if (!lyn_gui_run_script(req, n, cell_sink, &ctx)) running = 0;
      free(req);
    }
    if (write(cfd, "ok\n", 3) < 0) { /* client gone */ }
    close(cfd);
  }
  close(lfd);
  unlink(a.sun_path);
  snprintf(p, sizeof p, "%s/ready", dir);
  unlink(p);
  lyn_gui_shutdown();
  return 0;
}

static int daemon_dir(const char *dir) {
  mkdir(dir, 0700);
  int probe = connect_dir(dir);
  if (probe >= 0) {
    close(probe);
    printf("running\n");
    return 0;
  }
  char ready[1024];
  snprintf(ready, sizeof ready, "%s/ready", dir);
  unlink(ready);
  fflush(NULL);
  pid_t pid = fork();
  if (pid < 0) { perror("fork"); return 1; }
  if (pid == 0) {
    setsid();
    int nul = open("/dev/null", O_RDWR);
    char log[1024];
    snprintf(log, sizeof log, "%s/log", dir);
    int lf = open(log, O_WRONLY | O_CREAT | O_TRUNC, 0600);
    if (nul >= 0) dup2(nul, 0);
    if (nul >= 0) dup2(nul, 1);
    dup2(lf >= 0 ? lf : nul, 2);
    _exit(serve_dir(dir, 0));
  }
  for (int i = 0; i < 300; i++) {
    if (access(ready, F_OK) == 0) {
      printf("ok\n");
      return 0;
    }
    int st;
    if (waitpid(pid, &st, WNOHANG) == pid) break;
    usleep(20000);
  }
  fprintf(stderr, "lyn_gui_cli: daemon failed to start (see %s/log)\n", dir);
  return 1;
}

static int call_dir(const char *dir, const char *reqfile) {
  char path[1024];
  if (!reqfile) {
    snprintf(path, sizeof path, "%s/req", dir);
    reqfile = path;
  }
  int rf = open(reqfile, O_RDONLY);
  if (rf < 0) { perror("req"); return 1; }
  size_t n = 0;
  char *req = slurp_fd(rf, &n);
  close(rf);
  if (!req) return 1;
  int fd = connect_dir(dir);
  if (fd < 0) {
    fprintf(stderr, "lyn_gui_cli: no host at %s (run --daemon)\n", dir);
    free(req);
    return 1;
  }
  size_t off = 0;
  while (off < n) {
    ssize_t w = write(fd, req + off, n - off);
    if (w < 0) {
      if (errno == EINTR) continue;
      perror("write");
      free(req);
      close(fd);
      return 1;
    }
    off += (size_t)w;
  }
  free(req);
  shutdown(fd, SHUT_WR);
  char ack[16];
  while (read(fd, ack, sizeof ack) > 0) {
  }
  close(fd);
  return 0;
}

int main(int argc, char **argv) {
  signal(SIGPIPE, SIG_IGN);
  if (argc >= 3 && strcmp(argv[1], "--daemon") == 0) return daemon_dir(argv[2]);
  if (argc >= 3 && strcmp(argv[1], "--serve") == 0) return serve_dir(argv[2], 1);
  if (argc >= 3 && strcmp(argv[1], "--call") == 0) return call_dir(argv[2], argc >= 4 ? argv[3] : NULL);
  if (argc >= 3 && strcmp(argv[1], "--stop") == 0) {
    char req[1024];
    snprintf(req, sizeof req, "%s/stop.req", argv[2]);
    g_file_set_contents(req, "{\"op\":\"shutdown\"}\n", -1, NULL);
    return call_dir(argv[2], req);
  }
  int fd = 0;
  if (argc >= 3 && strcmp(argv[1], "--file") == 0) {
    fd = open(argv[2], O_RDONLY);
    if (fd < 0) { perror("open"); return 1; }
  }
  lyn_gui_init();
  size_t n = 0;
  char *buf = slurp_fd(fd, &n);
  if (!buf) return 1;
  lyn_gui_run_script(buf, n, stdout_sink, NULL);
  free(buf);
  lyn_gui_shutdown();
  return 0;
}
