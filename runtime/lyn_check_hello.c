/* F-ASM-10…19 — C check for hello + stack IR (arith/control). */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

typedef struct {
  char module[128], fn[128], ret[128], effect[128], kind[64];
  char let_name[128], str[128], call[128], arg[128];
  int has_module, has_fn, has_ret, has_effect, has_let, has_str, has_call, has_arg;
  int has_kind, stack_push, stack_print, stack_ops;
} Ast;

static void fail(const char *why) {
  printf("check_fail %s\n", why);
  exit(1);
}

static int starts(const char *line, const char *pfx, char *out, size_t n) {
  size_t pl = strlen(pfx);
  if (strncmp(line, pfx, pl) != 0) return 0;
  snprintf(out, n, "%s", line + pl);
  return 1;
}

static int known_stack_line(const char *line) {
  return strncmp(line, "push ", 5) == 0 || strncmp(line, "op ", 3) == 0
      || strncmp(line, "load ", 5) == 0 || strncmp(line, "store ", 6) == 0
      || strncmp(line, "label ", 6) == 0 || strncmp(line, "jz ", 3) == 0
      || strncmp(line, "jmp ", 4) == 0 || strncmp(line, "cmp_", 4) == 0
      || strncmp(line, "str ", 4) == 0 || strncmp(line, "call ", 5) == 0
      || strncmp(line, "lit ", 4) == 0;
}

static void load_ast(FILE *in, Ast *a) {
  memset(a, 0, sizeof(*a));
  char line[256];
  while (fgets(line, sizeof(line), in)) {
    size_t L = strlen(line);
    while (L && (line[L - 1] == '\n' || line[L - 1] == '\r')) line[--L] = 0;
    if (starts(line, "module ", a->module, sizeof(a->module))) a->has_module = 1;
    else if (starts(line, "fn ", a->fn, sizeof(a->fn))) a->has_fn = 1;
    else if (starts(line, "ret ", a->ret, sizeof(a->ret))) a->has_ret = 1;
    else if (starts(line, "effect ", a->effect, sizeof(a->effect))) a->has_effect = 1;
    else if (starts(line, "kind ", a->kind, sizeof(a->kind))) a->has_kind = 1;
    else if (starts(line, "let ", a->let_name, sizeof(a->let_name))) a->has_let = 1;
    else if (starts(line, "str ", a->str, sizeof(a->str))) {
      a->has_str = 1;
    } else if (starts(line, "call ", a->call, sizeof(a->call))) {
      a->has_call = 1;
      if (strcmp(a->call, "print") == 0 || strcmp(a->call, "print_str") == 0) a->stack_print++;
    } else if (starts(line, "arg ", a->arg, sizeof(a->arg))) a->has_arg = 1;
    else if (strncmp(line, "op ", 3) == 0) a->stack_ops++;
    else if (strncmp(line, "push ", 5) == 0) a->stack_push++;
    else if (strcmp(line, "params 0") == 0 || strcmp(line, "end") == 0 || line[0] == 0) {
    } else if (known_stack_line(line)) {
    } else {
      fail("unknown_ast_line");
    }
  }
}

int main(int argc, char **argv) {
  FILE *in = stdin;
  FILE *owned = NULL;
  if (argc > 1) {
    owned = fopen(argv[1], "r");
    if (!owned) fail("open_ast");
    in = owned;
  }
  Ast a;
  load_ast(in, &a);
  if (owned) fclose(owned);

  if (!a.has_module || !a.has_fn || !a.has_ret || !a.has_effect) fail("incomplete_ast");
  if (strcmp(a.ret, "Unit") != 0) fail("ret_not_Unit");
  if (strcmp(a.effect, "io") != 0) fail("effect_not_io");

  if (a.has_kind && strcmp(a.kind, "stack") == 0) {
    if (a.stack_print < 1) fail("stack_incomplete");
    printf("check_ok module=%s fn=%s effect=%s kind=stack\n", a.module, a.fn, a.effect);
    return 0;
  }

  if (!a.has_let || !a.has_str || !a.has_call || !a.has_arg) fail("incomplete_ast");
  if (strcmp(a.call, "print") != 0) fail("call_not_print");
  if (strcmp(a.arg, a.let_name) != 0) fail("print_arg_unbound");
  if (a.str[0] == 0) fail("empty_str");
  printf("check_ok module=%s fn=%s effect=%s\n", a.module, a.fn, a.effect);
  return 0;
}
