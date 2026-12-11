/* F-ASM-11…19 — stack VM: hello / wrapping_* / locals / branches via hand-asm kernels. */
#include <inttypes.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#include "lyn_kernels.h"

static void die(const char *m) {
  fprintf(stderr, "lyn_run_hello: %s\n", m);
  exit(2);
}

typedef struct {
  char name[64];
  int64_t val;
} Local;

typedef struct {
  char name[32];
  long pos;
} Lab;

int main(int argc, char **argv) {
  if (argc < 2) {
    fprintf(stderr, "usage: lyn_run_hello <ast.txt>\n");
    return 2;
  }
  FILE *f = fopen(argv[1], "r");
  if (!f) die("open");

  char line[256];
  char kind[64] = {0};
  char ret[128] = {0};
  char effect[128] = {0};
  while (fgets(line, sizeof(line), f)) {
    size_t L = strlen(line);
    while (L && (line[L - 1] == '\n' || line[L - 1] == '\r')) line[--L] = 0;
    if (strncmp(line, "kind ", 5) == 0) snprintf(kind, sizeof(kind), "%s", line + 5);
    else if (strncmp(line, "ret ", 4) == 0) snprintf(ret, sizeof(ret), "%s", line + 4);
    else if (strncmp(line, "effect ", 7) == 0) snprintf(effect, sizeof(effect), "%s", line + 7);
  }
  if (strcmp(ret, "Unit") != 0) die("ret");
  if (strcmp(effect, "io") != 0) die("effect");

  if (strcmp(kind, "stack") != 0) {
    /* hello legacy path */
    rewind(f);
    char str[128] = {0}, let_name[128] = {0}, arg[128] = {0}, call[128] = {0};
    while (fgets(line, sizeof(line), f)) {
      size_t L = strlen(line);
      while (L && (line[L - 1] == '\n' || line[L - 1] == '\r')) line[--L] = 0;
      if (strncmp(line, "str ", 4) == 0) snprintf(str, sizeof(str), "%s", line + 4);
      else if (strncmp(line, "let ", 4) == 0) snprintf(let_name, sizeof(let_name), "%s", line + 4);
      else if (strncmp(line, "arg ", 4) == 0) snprintf(arg, sizeof(arg), "%s", line + 4);
      else if (strncmp(line, "call ", 5) == 0) snprintf(call, sizeof(call), "%s", line + 5);
    }
    fclose(f);
    if (strcmp(call, "print") != 0) die("call");
    if (strcmp(arg, let_name) != 0) die("unbound");
    puts(str);
    return 0;
  }

  /* Collect labels (file positions after line) */
  Lab labs[64];
  int nlab = 0;
  rewind(f);
  while (fgets(line, sizeof(line), f)) {
    size_t L = strlen(line);
    while (L && (line[L - 1] == '\n' || line[L - 1] == '\r')) line[--L] = 0;
    if (strncmp(line, "label ", 6) == 0) {
      if (nlab >= 64) die("too many labels");
      snprintf(labs[nlab].name, sizeof(labs[nlab].name), "%s", line + 6);
      labs[nlab].pos = ftell(f);
      nlab++;
    }
  }

  Local locals[32];
  int nloc = 0;
  int64_t stack[128];
  int sp = 0;
  char pending_str[128] = {0};

  rewind(f);
  for (;;) {
    long before = ftell(f);
    if (!fgets(line, sizeof(line), f)) break;
    size_t L = strlen(line);
    while (L && (line[L - 1] == '\n' || line[L - 1] == '\r')) line[--L] = 0;
    if (line[0] == 0) continue;
    if (strncmp(line, "module ", 7) == 0 || strncmp(line, "fn ", 3) == 0
        || strcmp(line, "params 0") == 0 || strncmp(line, "ret ", 4) == 0
        || strncmp(line, "effect ", 7) == 0 || strncmp(line, "kind ", 5) == 0
        || strcmp(line, "end") == 0 || strncmp(line, "label ", 6) == 0)
      continue;

    if (strncmp(line, "push ", 5) == 0) {
      if (sp >= 128) die("overflow");
      stack[sp++] = (int64_t)strtoll(line + 5, NULL, 10);
    } else if (strncmp(line, "load ", 5) == 0) {
      const char *nm = line + 5;
      int found = 0;
      for (int i = 0; i < nloc; i++) {
        if (strcmp(locals[i].name, nm) == 0) {
          if (sp >= 128) die("overflow");
          stack[sp++] = locals[i].val;
          found = 1;
          break;
        }
      }
      if (!found) die("unbound load");
    } else if (strncmp(line, "store ", 6) == 0) {
      if (sp < 1) die("under");
      int64_t v = stack[--sp];
      const char *nm = line + 6;
      int found = 0;
      for (int i = 0; i < nloc; i++) {
        if (strcmp(locals[i].name, nm) == 0) {
          locals[i].val = v;
          found = 1;
          break;
        }
      }
      if (!found) {
        if (nloc >= 32) die("locals");
        snprintf(locals[nloc].name, sizeof(locals[nloc].name), "%s", nm);
        locals[nloc].val = v;
        nloc++;
      }
    } else if (strncmp(line, "op ", 3) == 0) {
      if (sp < 2) die("under");
      int64_t b = stack[--sp], a = stack[--sp];
      const char *o = line + 3;
      int64_t r;
      if (strcmp(o, "wrapping_mul") == 0) r = lyn_kernel_i64_mul(a, b);
      else if (strcmp(o, "wrapping_add") == 0) r = lyn_kernel_i64_add(a, b);
      else if (strcmp(o, "wrapping_sub") == 0) r = lyn_kernel_i64_sub(a, b);
      else die("op");
      stack[sp++] = r;
    } else if (strcmp(line, "cmp_lt") == 0) {
      if (sp < 2) die("under");
      int64_t b = stack[--sp], a = stack[--sp];
      stack[sp++] = lyn_asm_cmp_lt(a, b);
    } else if (strcmp(line, "cmp_eq") == 0) {
      if (sp < 2) die("under");
      int64_t b = stack[--sp], a = stack[--sp];
      stack[sp++] = lyn_asm_cmp_eq(a, b);
    } else if (strcmp(line, "cmp_gt") == 0) {
      if (sp < 2) die("under");
      int64_t b = stack[--sp], a = stack[--sp];
      stack[sp++] = lyn_asm_cmp_gt(a, b);
    } else if (strncmp(line, "jz ", 3) == 0) {
      if (sp < 1) die("under");
      int64_t c = stack[--sp];
      if (c == 0) {
        const char *lab = line + 3;
        int found = 0;
        for (int i = 0; i < nlab; i++) {
          if (strcmp(labs[i].name, lab) == 0) {
            fseek(f, labs[i].pos, SEEK_SET);
            found = 1;
            break;
          }
        }
        if (!found) die("label");
      }
    } else if (strncmp(line, "jmp ", 4) == 0) {
      const char *lab = line + 4;
      int found = 0;
      for (int i = 0; i < nlab; i++) {
        if (strcmp(labs[i].name, lab) == 0) {
          fseek(f, labs[i].pos, SEEK_SET);
          found = 1;
          break;
        }
      }
      if (!found) die("label");
    } else if (strncmp(line, "str ", 4) == 0) {
      snprintf(pending_str, sizeof(pending_str), "%s", line + 4);
    } else if (strcmp(line, "call print_str") == 0) {
      puts(pending_str);
      pending_str[0] = 0;
    } else if (strcmp(line, "call str_int") == 0) {
      /* nop — print formats i64 */
    } else if (strcmp(line, "call print") == 0) {
      if (sp < 1) die("under");
      printf("%" PRId64 "\n", stack[--sp]);
    } else {
      (void)before;
      die("bad insn");
    }
  }
  fclose(f);
  return 0;
}
