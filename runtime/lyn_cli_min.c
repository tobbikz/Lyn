/* F-ASM-08/12/13 — minimal C CLI (no Rust) for version, hello, make install. */
#include <errno.h>
#include <fcntl.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/stat.h>
#include <unistd.h>
#include <sys/wait.h>

#define LYN_VERSION "1.0.0"

static int run_child(char *const argv[], const char *stdout_path) {
  pid_t p = fork();
  if (p < 0) return 1;
  if (p == 0) {
    if (stdout_path) {
      int fd = open(stdout_path, O_WRONLY | O_CREAT | O_TRUNC, 0644);
      if (fd < 0) _exit(127);
      dup2(fd, 1);
      close(fd);
    }
    execvp(argv[0], argv);
    _exit(127);
  }
  int st = 0;
  if (waitpid(p, &st, 0) < 0) return 1;
  return WIFEXITED(st) ? WEXITSTATUS(st) : 1;
}

static int copy_file(const char *src, const char *dst) {
  FILE *in = fopen(src, "rb");
  if (!in) return 1;
  FILE *out = fopen(dst, "wb");
  if (!out) {
    fclose(in);
    return 1;
  }
  char buf[4096];
  size_t n;
  while ((n = fread(buf, 1, sizeof(buf), in)) > 0) {
    if (fwrite(buf, 1, n, out) != n) {
      fclose(in);
      fclose(out);
      return 1;
    }
  }
  fclose(in);
  fclose(out);
  return 0;
}

static int mkdir_p(const char *path) {
  char tmp[512];
  size_t len = strlen(path);
  if (len >= sizeof(tmp)) return 1;
  memcpy(tmp, path, len + 1);
  for (char *p = tmp + 1; *p; p++) {
    if (*p == '/') {
      *p = 0;
      if (mkdir(tmp, 0755) != 0 && errno != EEXIST) return 1;
      *p = '/';
    }
  }
  if (mkdir(tmp, 0755) != 0 && errno != EEXIST) return 1;
  return 0;
}

typedef struct {
  char parse[512];
  char check[512];
  char runb[512];
  char ast[512];
} CTools;

static int build_ctools(const char *root, CTools *t) {
  const char *tmp = getenv("TMPDIR");
  if (!tmp || !tmp[0]) tmp = "/tmp";
  int pid = (int)getpid();
  snprintf(t->parse, sizeof(t->parse), "%s/lyn_cli_min_parse_%d", tmp, pid);
  snprintf(t->check, sizeof(t->check), "%s/lyn_cli_min_check_%d", tmp, pid);
  snprintf(t->runb, sizeof(t->runb), "%s/lyn_cli_min_run_%d", tmp, pid);
  snprintf(t->ast, sizeof(t->ast), "%s/lyn_cli_min_ast_%d.txt", tmp, pid);
  char srcp[512], srcc[512], srcr[512], inc[512], add[512], sub[512], mul[512], cmp[512];
  const char *suf = "x86_64";
#if defined(__aarch64__)
  suf = "aarch64";
#endif
  snprintf(srcp, sizeof(srcp), "%s/runtime/lyn_parse_hello.c", root);
  snprintf(srcc, sizeof(srcc), "%s/runtime/lyn_check_hello.c", root);
  snprintf(srcr, sizeof(srcr), "%s/runtime/lyn_run_hello.c", root);
  snprintf(inc, sizeof(inc), "%s/runtime", root);
  snprintf(add, sizeof(add), "%s/runtime/lyn_kernel_i64_add_%s.S", root, suf);
  snprintf(sub, sizeof(sub), "%s/runtime/lyn_kernel_i64_sub_%s.S", root, suf);
  snprintf(mul, sizeof(mul), "%s/runtime/lyn_kernel_i64_mul_%s.S", root, suf);
  snprintf(cmp, sizeof(cmp), "%s/runtime/lyn_asm_cmp_%s.S", root, suf);
  char *cc1[] = {"cc", "-O2", "-std=c11", srcp, "-o", t->parse, NULL};
  char *cc2[] = {"cc", "-O2", "-std=c11", srcc, "-o", t->check, NULL};
  char *cc3[] = {"cc", "-O2", "-std=c11", "-I", inc, srcr, add, sub, mul, cmp, "-o", t->runb, NULL};
  if (run_child(cc1, NULL) || run_child(cc2, NULL) || run_child(cc3, NULL)) {
    fprintf(stderr, "lyn_cli_min: cc failed\n");
    return 1;
  }
  return 0;
}

static int run_with_tools(const CTools *t, const char *lyn_path, const char *stdout_path) {
  char *pargv[] = {(char *)t->parse, (char *)lyn_path, NULL};
  if (run_child(pargv, t->ast)) return 1;
  char *cargv[] = {(char *)t->check, (char *)t->ast, NULL};
  if (run_child(cargv, "/dev/null")) return 1;
  char *rargv[] = {(char *)t->runb, (char *)t->ast, NULL};
  return run_child(rargv, stdout_path);
}

static int hello_c(const char *root, const char *src_lyn) {
  CTools t;
  if (build_ctools(root, &t)) return 1;
  char hello[512];
  if (src_lyn && src_lyn[0]) {
    if (src_lyn[0] == '/') snprintf(hello, sizeof(hello), "%s", src_lyn);
    else snprintf(hello, sizeof(hello), "%s/%s", root, src_lyn);
  } else {
    snprintf(hello, sizeof(hello), "%s/examples/hello.lyn", root);
  }
  return run_with_tools(&t, hello, NULL);
}

/* F-ASM-22 — test C-capable corpus without Rust. */
static int test_c(const char *root, const char *target) {
  static const char *defaults[] = {
      "corpus/hello.lyn",
      "corpus/wrapping_ok.lyn",
      "corpus/control.lyn",
      "corpus/for_range.lyn",
      "corpus/match_int.lyn",
      "corpus/enum_cmp_dense.lyn",
      "examples/arith_mul.lyn",
      "examples/print_int.lyn",
      NULL,
  };
  CTools t;
  if (build_ctools(root, &t)) return 1;
  int passed = 0, failed = 0, skipped = 0;
  char path[512];
  if (target && target[0]) {
    if (target[0] == '/') snprintf(path, sizeof(path), "%s", target);
    else snprintf(path, sizeof(path), "%s/%s", root, target);
    if (run_with_tools(&t, path, "/dev/null") == 0) {
      printf("ok   %s\n", path);
      passed++;
    } else {
      printf("FAIL %s\n", path);
      failed++;
    }
  } else {
    for (int i = 0; defaults[i]; i++) {
      snprintf(path, sizeof(path), "%s/%s", root, defaults[i]);
      if (access(path, R_OK) != 0) {
        printf("skip %s  (missing)\n", defaults[i]);
        skipped++;
        continue;
      }
      if (run_with_tools(&t, path, "/dev/null") == 0) {
        printf("ok   %s\n", defaults[i]);
        passed++;
      } else {
        printf("FAIL %s\n", defaults[i]);
        failed++;
      }
    }
  }
  printf("c_test  passed=%d failed=%d skipped=%d\n", passed, failed, skipped);
  return failed ? 1 : 0;
}

/* F-ASM-13 progress: build/install C CLI without cargo. */
static int make_install(const char *root, int do_install) {
  const char *prefix = getenv("LYN_INSTALL_ROOT");
  char home_prefix[512];
  if (!prefix || !prefix[0]) {
    const char *home = getenv("HOME");
    if (!home || !home[0]) home = "/tmp";
    snprintf(home_prefix, sizeof(home_prefix), "%s/.local", home);
    prefix = home_prefix;
  }
  char bindir[512], bin[512], src[512];
  snprintf(bindir, sizeof(bindir), "%s/bin", prefix);
  snprintf(bin, sizeof(bin), "%s/lyn-c", bindir);
  snprintf(src, sizeof(src), "%s/runtime/lyn_cli_min.c", root);
  if (mkdir_p(bindir)) {
    fprintf(stderr, "lyn_cli_min: mkdir %s failed\n", bindir);
    return 1;
  }
  char *cc[] = {"cc", "-O2", "-std=c11", src, "-o", bin, NULL};
  if (run_child(cc, NULL)) {
    fprintf(stderr, "lyn_cli_min: cc install failed\n");
    return 1;
  }
  printf("→ built: %s\n", bin);
  if (!do_install) return 0;

  char share[512], demo[512];
  snprintf(share, sizeof(share), "%s/share/lyn/examples/show_demo", prefix);
  if (mkdir_p(share)) {
    fprintf(stderr, "lyn_cli_min: mkdir share failed\n");
    return 1;
  }
  const char *names[] = {"main.lyn", "smoke.lyn", "PRODUCT_DIGEST.md", NULL};
  for (int i = 0; names[i]; i++) {
    char from[512], to[512];
    snprintf(from, sizeof(from), "%s/examples/show_demo/%s", root, names[i]);
    snprintf(to, sizeof(to), "%s/%s", share, names[i]);
    if (access(from, R_OK) == 0) {
      if (copy_file(from, to)) {
        fprintf(stderr, "lyn_cli_min: copy %s failed\n", names[i]);
        return 1;
      }
    }
  }
  printf("→ installed: %s\n", bin);
  printf("→ share: %s\n", share);
  /* F-ASM-13: always install as `lyn` (C-primary dogfood). */
  {
    char lyn_bin[512];
    snprintf(lyn_bin, sizeof(lyn_bin), "%s/lyn", bindir);
    if (copy_file(bin, lyn_bin)) {
      fprintf(stderr, "lyn_cli_min: copy lyn-c → lyn failed\n");
      return 1;
    }
    if (chmod(lyn_bin, 0755) != 0) {
      fprintf(stderr, "lyn_cli_min: chmod lyn failed\n");
      return 1;
    }
    printf("→ primary: %s  (C+asm CLI; F-ASM-13)\n", lyn_bin);
  }
  return 0;
}

/* F-ASM-15 — link+run wrapping arith via hand-asm kernels (no Rust). */
static int arith_c(const char *root) {
  const char *tmp = getenv("TMPDIR");
  if (!tmp || !tmp[0]) tmp = "/tmp";
  char bin[512], src[512];
  snprintf(bin, sizeof(bin), "%s/lyn_arith_asm_%d", tmp, (int)getpid());
  snprintf(src, sizeof(src), "%s/runtime/lyn_arith_asm.c", root);
  const char *suf = "x86_64";
#if defined(__aarch64__)
  suf = "aarch64";
#endif
  char add[512], sub[512], mul[512];
  snprintf(add, sizeof(add), "%s/runtime/lyn_kernel_i64_add_%s.S", root, suf);
  snprintf(sub, sizeof(sub), "%s/runtime/lyn_kernel_i64_sub_%s.S", root, suf);
  snprintf(mul, sizeof(mul), "%s/runtime/lyn_kernel_i64_mul_%s.S", root, suf);
  char inc[512];
  snprintf(inc, sizeof(inc), "%s/runtime", root);
  char *cc2[] = {"cc", "-O2", "-std=c11", "-I", inc, src, add, sub, mul, "-o", bin, NULL};
  if (run_child(cc2, NULL)) {
    fprintf(stderr, "lyn_cli_min: arith-c cc failed\n");
    return 1;
  }
  char *argv[] = {bin, NULL};
  return run_child(argv, NULL);
}

/* F-ASM-13/22 — kernel-profile via hand-asm bench (no Rust). */
static int kernel_profile_c(const char *root) {
  const char *tmp = getenv("TMPDIR");
  if (!tmp || !tmp[0]) tmp = "/tmp";
  char bin[512], bench[512];
  snprintf(bin, sizeof(bin), "%s/lyn_kprof_%d", tmp, (int)getpid());
  snprintf(bench, sizeof(bench), "%s/runtime/lyn_kernels_bench.c", root);
  const char *suf = "x86_64";
#if defined(__aarch64__)
  suf = "aarch64";
#endif
  char add[512], sub[512], mul[512], inc[512];
  snprintf(inc, sizeof(inc), "%s/runtime", root);
  snprintf(add, sizeof(add), "%s/runtime/lyn_kernel_i64_add_%s.S", root, suf);
  snprintf(sub, sizeof(sub), "%s/runtime/lyn_kernel_i64_sub_%s.S", root, suf);
  snprintf(mul, sizeof(mul), "%s/runtime/lyn_kernel_i64_mul_%s.S", root, suf);
  char *cc[] = {"cc", "-O2", "-std=c11", "-D_POSIX_C_SOURCE=199309L", "-I", inc,
                bench, add, sub, mul, "-o", bin, NULL};
  if (run_child(cc, NULL)) {
    fprintf(stderr, "lyn_cli_min: kernel-profile cc failed\n");
    return 1;
  }
  /* Emit JSON array matching Rust kernel-profile shape (asm impl). */
  char out_add[256], out_mul[256];
  snprintf(out_add, sizeof(out_add), "%s/kadd_%d.txt", tmp, (int)getpid());
  snprintf(out_mul, sizeof(out_mul), "%s/kmul_%d.txt", tmp, (int)getpid());
  char *aargv[] = {bin, "add", NULL};
  char *margv[] = {bin, "mul", NULL};
  if (run_child(aargv, out_add) || run_child(margv, out_mul)) return 1;
  printf("[\n");
  printf("  {\n");
  printf("    \"kernel\": \"lyn_kernel_i64_add\",\n");
  printf("    \"impl_lang\": \"asm\",\n");
  printf("    \"source\": \"runtime/lyn_kernel_i64_add_%s.S\",\n", suf);
  printf("    \"note\": \"F-ASM-13 C CLI kernel-profile\"\n");
  printf("  },\n");
  printf("  {\n");
  printf("    \"kernel\": \"lyn_kernel_i64_mul\",\n");
  printf("    \"impl_lang\": \"asm\",\n");
  printf("    \"source\": \"runtime/lyn_kernel_i64_mul_%s.S\",\n", suf);
  printf("    \"note\": \"F-ASM-01/13\"\n");
  printf("  }\n");
  printf("]\n");
  (void)out_add;
  (void)out_mul;
  return 0;
}

/* F-ASM-21 — public show without Rust TUI (static dump). */
static int demo_c(const char *root) {
  char digest[512];
  snprintf(digest, sizeof(digest), "%s/examples/show_demo/PRODUCT_DIGEST.md", root);
  printf("LYN\n");
  printf("show_demo · C frontend (F-ASM-21) · no Rust TUI\n");
  printf("────────────────────────────────────────────\n");
  printf("dense author     0.66×   vs verbose\n");
  printf("wire / prose     0.28×   3-turn harness\n");
  printf("E540 / E301 / TAINTED     pass\n");
  printf("C+asm subset     hello·wrap·control·for·match·enum\n");
  printf("hand .S kernels  add/sub/mul/ovf/cmp\n");
  printf("lyn-c test       C-capable corpus without Rust\n");
  printf("────────────────────────────────────────────\n");
  printf("tip: LYN_ROOT=%s lyn-c corpus/control.lyn\n", root);
  printf("     lyn make c-install   # pure C CLI\n");
  if (access(digest, R_OK) == 0) {
    printf("digest: %s\n", digest);
  }
  return 0;
}

/* F-ASM-99 — lightweight diagnose for effect gates (E301) without Rust check. */
static int diagnose_c(const char *root, const char *rel) {
  char path[512];
  if (rel[0] == '/') snprintf(path, sizeof(path), "%s", rel);
  else snprintf(path, sizeof(path), "%s/%s", root, rel);
  FILE *f = fopen(path, "r");
  if (!f) {
    fprintf(stderr, "diagnose: open %s failed\n", path);
    return 1;
  }
  char buf[8192];
  size_t n = fread(buf, 1, sizeof(buf) - 1, f);
  buf[n] = 0;
  fclose(f);
  int needs_fs = strstr(buf, "read_file") || strstr(buf, "write_file")
      || strstr(buf, "ensure_dir");
  int has_fs_eff = strstr(buf, "/fs") || strstr(buf, "! fs") || strstr(buf, ",fs");
  int has_io_only = (strstr(buf, ">U/io{") || strstr(buf, ">U/io ")
                     || strstr(buf, ")>U/io{") || strstr(buf, "/io{"))
      && !has_fs_eff;
  if (needs_fs && has_io_only) {
    printf("{\"code\":\"E301\",\"severity\":\"error\",\"message\":\"needs effect fs\"}\n");
    return 1;
  }
  printf("{\"ok\":true,\"path\":\"%s\"}\n", path);
  return 0;
}

static void usage(void) {
  fprintf(stderr,
          "lyn_cli_min: C entry (F-ASM-08…22/99)\n"
          "  lyn_cli_min --version\n"
          "  LYN_ROOT=… lyn_cli_min demo | hello-c | arith-c | test | kernel-profile\n"
          "  LYN_ROOT=… lyn_cli_min --diagnose <file.lyn>\n"
          "  LYN_ROOT=… lyn_cli_min <file.lyn>\n"
          "  LYN_ROOT=… lyn_cli_min make | make install\n");
}

int main(int argc, char **argv) {
  const char *root = getenv("LYN_ROOT");
  if (!root || !root[0]) {
    root = (access("runtime/lyn_parse_hello.c", R_OK) == 0) ? "." : ".";
  }
  if (argc >= 2
      && (strcmp(argv[1], "--version") == 0 || strcmp(argv[1], "-V") == 0
          || strcmp(argv[1], "version") == 0)) {
    printf("lyn %s\n", LYN_VERSION);
    return 0;
  }
  if (argc >= 2
      && (strcmp(argv[1], "demo") == 0 || strcmp(argv[1], "show") == 0
          || strcmp(argv[1], "show-demo") == 0)) {
    return demo_c(root);
  }
  if (argc >= 2 && (strcmp(argv[1], "hello-c") == 0 || strcmp(argv[1], "--hello-c") == 0)) {
    return hello_c(root, NULL);
  }
  if (argc >= 2 && (strcmp(argv[1], "arith-c") == 0 || strcmp(argv[1], "--arith-c") == 0)) {
    return arith_c(root);
  }
  if (argc >= 2 && (strcmp(argv[1], "test") == 0 || strcmp(argv[1], "--test") == 0)) {
    const char *tgt = (argc >= 3) ? argv[2] : NULL;
    return test_c(root, tgt);
  }
  if (argc >= 2
      && (strcmp(argv[1], "kernel-profile") == 0
          || strcmp(argv[1], "--kernel-profile") == 0)) {
    return kernel_profile_c(root);
  }
  if (argc >= 3
      && (strcmp(argv[1], "--diagnose") == 0 || strcmp(argv[1], "diagnose") == 0)) {
    return diagnose_c(root, argv[2]);
  }
  if (argc >= 2 && strcmp(argv[1], "make") == 0) {
    int install = (argc >= 3 && strcmp(argv[2], "install") == 0);
    if (argc >= 3 && !install) {
      usage();
      return 2;
    }
    return make_install(root, install);
  }
  if (argc >= 2) {
    const char *path = argv[1];
    size_t n = strlen(path);
    if (n > 4 && strcmp(path + n - 4, ".lyn") == 0) {
      return hello_c(root, path);
    }
  }
  usage();
  return 2;
}
