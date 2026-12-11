/* F-ASM-09…20 — C parse: hello / stack / control / for / match subset.
 * + %n~range(lo,hi){} · %x~[a,b]{} · #e{ pat>stmt … _>stmt }
 */
#include <ctype.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

typedef enum {
  T_EOF, T_MODULE, T_FN, T_LET, T_IDENT, T_STR, T_INT,
  T_LPAREN, T_RPAREN, T_LBRACE, T_RBRACE, T_COMMA,
  T_ARROW, T_BANG, T_EQ, T_GT, T_SLASH, T_LT, T_COLON,
  T_AT, T_Q, T_PLUS, T_STAR, T_MINUS, T_EQEQ, T_ASSIGN,
  T_PERCENT, T_TILDE, T_LBRACK, T_RBRACK, T_HASH
} Tok;

typedef struct {
  Tok kind;
  char text[128];
  int64_t ival;
} Token;

typedef struct {
  const char *src;
  size_t len, i;
  Token cur;
} Lexer;

static void die(const char *m) {
  fprintf(stderr, "lyn_parse_hello: %s\n", m);
  exit(2);
}

static void skip_ws_comments(Lexer *L) {
  for (;;) {
    while (L->i < L->len && isspace((unsigned char)L->src[L->i])) L->i++;
    if (L->i + 1 < L->len && L->src[L->i] == '/' && L->src[L->i + 1] == '/') {
      while (L->i < L->len && L->src[L->i] != '\n') L->i++;
      continue;
    }
    break;
  }
}

static int is_ident_start(int c) { return isalpha(c) || c == '_'; }
static int is_ident_cont(int c) { return isalnum(c) || c == '_'; }

static void next(Lexer *L) {
  skip_ws_comments(L);
  if (L->i >= L->len) {
    L->cur.kind = T_EOF;
    L->cur.text[0] = 0;
    L->cur.ival = 0;
    return;
  }
  unsigned char c = (unsigned char)L->src[L->i];
  if (is_ident_start(c)) {
    size_t j = L->i + 1;
    while (j < L->len && is_ident_cont((unsigned char)L->src[j])) j++;
    size_t m = j - L->i;
    if (m >= sizeof(L->cur.text)) m = sizeof(L->cur.text) - 1;
    memcpy(L->cur.text, L->src + L->i, m);
    L->cur.text[m] = 0;
    L->i = j;
    if (strcmp(L->cur.text, "module") == 0 || strcmp(L->cur.text, "m") == 0)
      L->cur.kind = T_MODULE;
    else if (strcmp(L->cur.text, "fn") == 0 || strcmp(L->cur.text, "f") == 0)
      L->cur.kind = T_FN;
    else if (strcmp(L->cur.text, "let") == 0)
      L->cur.kind = T_LET;
    else
      L->cur.kind = T_IDENT;
    return;
  }
  if (isdigit(c) || (c == '-' && L->i + 1 < L->len && isdigit((unsigned char)L->src[L->i + 1])
                     && !(L->i > 0 && is_ident_cont((unsigned char)L->src[L->i - 1])))) {
    /* only treat leading - as int sign at expr start — handled loosely */
  }
  if (isdigit(c)) {
    int64_t v = 0;
    while (L->i < L->len && isdigit((unsigned char)L->src[L->i])) {
      v = v * 10 + (L->src[L->i] - '0');
      L->i++;
    }
    L->cur.kind = T_INT;
    L->cur.ival = v;
    snprintf(L->cur.text, sizeof(L->cur.text), "%lld", (long long)v);
    return;
  }
  if (c == '"') {
    L->i++;
    size_t k = 0;
    while (L->i < L->len && L->src[L->i] != '"') {
      if (L->src[L->i] == '\\' && L->i + 1 < L->len) {
        L->i++;
        if (k + 1 < sizeof(L->cur.text)) L->cur.text[k++] = L->src[L->i];
        L->i++;
        continue;
      }
      if (k + 1 < sizeof(L->cur.text)) L->cur.text[k++] = L->src[L->i];
      L->i++;
    }
    if (L->i >= L->len || L->src[L->i] != '"') die("unterminated string");
    L->i++;
    L->cur.text[k] = 0;
    L->cur.kind = T_STR;
    return;
  }
  if (c == '-' && L->i + 1 < L->len && L->src[L->i + 1] == '>') {
    L->i += 2;
    L->cur.kind = T_ARROW;
    L->cur.text[0] = 0;
    return;
  }
  if (c == ':' && L->i + 1 < L->len && L->src[L->i + 1] == '=') {
    L->i += 2;
    L->cur.kind = T_ASSIGN;
    L->cur.text[0] = 0;
    return;
  }
  if (c == '=' && L->i + 1 < L->len && L->src[L->i + 1] == '=') {
    L->i += 2;
    L->cur.kind = T_EQEQ;
    L->cur.text[0] = 0;
    return;
  }
  L->i++;
  L->cur.text[0] = 0;
  switch (c) {
  case '(': L->cur.kind = T_LPAREN; break;
  case ')': L->cur.kind = T_RPAREN; break;
  case '{': L->cur.kind = T_LBRACE; break;
  case '}': L->cur.kind = T_RBRACE; break;
  case ',': L->cur.kind = T_COMMA; break;
  case '!': L->cur.kind = T_BANG; break;
  case '=': L->cur.kind = T_EQ; break;
  case '>': L->cur.kind = T_GT; break;
  case '<': L->cur.kind = T_LT; break;
  case '/': L->cur.kind = T_SLASH; break;
  case ':': L->cur.kind = T_COLON; break;
  case '@': L->cur.kind = T_AT; break;
  case '?': L->cur.kind = T_Q; break;
  case '+': L->cur.kind = T_PLUS; break;
  case '*': L->cur.kind = T_STAR; break;
  case '-': L->cur.kind = T_MINUS; break;
  case '%': L->cur.kind = T_PERCENT; break;
  case '~': L->cur.kind = T_TILDE; break;
  case '[': L->cur.kind = T_LBRACK; break;
  case ']': L->cur.kind = T_RBRACK; break;
  case '#': L->cur.kind = T_HASH; break;
  default: die("bad char");
  }
}

static void expect(Lexer *L, Tok k, const char *msg) {
  if (L->cur.kind != k) die(msg);
  next(L);
}

static void expect_ident(Lexer *L, char *out, size_t out_n) {
  if (L->cur.kind != T_IDENT) die("expected Ident");
  snprintf(out, out_n, "%s", L->cur.text);
  next(L);
}

static void emit_hello(const char *mod, const char *fn, const char *ret, const char *eff,
                       const char *var, const char *str, const char *callee, const char *arg) {
  printf("module %s\n", mod);
  printf("fn %s\n", fn);
  printf("params 0\n");
  printf("ret %s\n", ret);
  printf("effect %s\n", eff);
  printf("let %s\n", var);
  printf("str %s\n", str);
  printf("call %s\n", callee);
  printf("arg %s\n", arg);
  printf("end\n");
}

static void parse_expr(Lexer *L);
static void parse_stmt(Lexer *L);
static void parse_block(Lexer *L);

static char enum_names[64][64];
static int64_t enum_tags[64];
static int nenum = 0;

static int enum_lookup(const char *name, int64_t *out) {
  for (int i = 0; i < nenum; i++) {
    if (strcmp(enum_names[i], name) == 0) {
      *out = enum_tags[i];
      return 1;
    }
  }
  return 0;
}

static void enum_add(const char *name, int64_t tag) {
  if (nenum >= 64) die("too many variants");
  snprintf(enum_names[nenum], sizeof(enum_names[nenum]), "%s", name);
  enum_tags[nenum] = tag;
  nenum++;
}

static void parse_wrapping_call(Lexer *L, const char *op) {
  expect(L, T_LPAREN, "(");
  parse_expr(L);
  expect(L, T_COMMA, ",");
  parse_expr(L);
  expect(L, T_RPAREN, ")");
  printf("op %s\n", op);
}

static void parse_primary(Lexer *L) {
  if (L->cur.kind == T_LPAREN) {
    next(L);
    parse_expr(L);
    expect(L, T_RPAREN, ")");
    return;
  }
  if (L->cur.kind == T_INT) {
    printf("push %lld\n", (long long)L->cur.ival);
    next(L);
    return;
  }
  if (L->cur.kind == T_IDENT) {
    char name[128];
    snprintf(name, sizeof(name), "%s", L->cur.text);
    next(L);
    if (strcmp(name, "wrapping_mul") == 0 || strcmp(name, "wrapping_add") == 0
        || strcmp(name, "wrapping_sub") == 0) {
      parse_wrapping_call(L, name);
      return;
    }
    if (L->cur.kind == T_LPAREN) die("unknown call");
    int64_t tag;
    if (enum_lookup(name, &tag)) {
      printf("push %lld\n", (long long)tag);
      return;
    }
    printf("load %s\n", name);
    return;
  }
  die("primary");
}

static void parse_expr(Lexer *L) {
  parse_primary(L);
  while (L->cur.kind == T_PLUS || L->cur.kind == T_STAR || L->cur.kind == T_MINUS) {
    Tok op = L->cur.kind;
    next(L);
    parse_primary(L);
    if (op == T_PLUS) printf("op wrapping_add\n");
    else if (op == T_STAR) printf("op wrapping_mul\n");
    else printf("op wrapping_sub\n");
  }
}

static void parse_cond_inner(Lexer *L) {
  parse_expr(L);
  if (L->cur.kind == T_LT) {
    next(L);
    parse_expr(L);
    printf("cmp_lt\n");
  } else if (L->cur.kind == T_EQEQ) {
    next(L);
    parse_expr(L);
    printf("cmp_eq\n");
  } else if (L->cur.kind == T_GT) {
    next(L);
    parse_expr(L);
    printf("cmp_gt\n");
  } else {
    die("cond op");
  }
}

static void parse_cond(Lexer *L) {
  if (L->cur.kind == T_LPAREN) {
    next(L);
    parse_cond_inner(L);
    expect(L, T_RPAREN, ")");
  } else {
    parse_cond_inner(L);
  }
}

static int label_seq = 0;
static int fresh(void) { return ++label_seq; }

static void parse_stmt(Lexer *L) {
  if (L->cur.kind == T_IDENT) {
    char name[128];
    snprintf(name, sizeof(name), "%s", L->cur.text);
    next(L);
    if (L->cur.kind == T_ASSIGN) {
      next(L);
      parse_expr(L);
      printf("store %s\n", name);
      return;
    }
    if (L->cur.kind == T_EQ) {
      /* n=(n+1) dense assign without colon */
      next(L);
      parse_expr(L);
      printf("store %s\n", name);
      return;
    }
    if (strcmp(name, "print") == 0) {
      expect(L, T_LPAREN, "(");
      if (L->cur.kind == T_STR) {
        printf("str %s\n", L->cur.text);
        next(L);
        expect(L, T_RPAREN, ")");
        printf("call print_str\n");
        return;
      }
      char inner[128];
      expect_ident(L, inner, sizeof(inner));
      if (strcmp(inner, "str_int") != 0) die("str_int");
      expect(L, T_LPAREN, "(");
      parse_expr(L);
      expect(L, T_RPAREN, ")");
      expect(L, T_RPAREN, ")");
      printf("call str_int\n");
      printf("call print\n");
      return;
    }
    die("bad stmt ident");
  }
  if (L->cur.kind == T_AT) {
    next(L);
    int L_loop = fresh();
    int L_end = fresh();
    printf("label L%d\n", L_loop);
    /* @(cond) required parens for while */
    expect(L, T_LPAREN, "(");
    parse_cond_inner(L);
    expect(L, T_RPAREN, ")");
    printf("jz L%d\n", L_end);
    expect(L, T_LBRACE, "{");
    while (L->cur.kind != T_RBRACE) parse_stmt(L);
    expect(L, T_RBRACE, "}");
    printf("jmp L%d\n", L_loop);
    printf("label L%d\n", L_end);
    return;
  }
  if (L->cur.kind == T_Q) {
    next(L);
    int L_else = fresh();
    int L_done = fresh();
    /* dense: ?cond{…}:{…} or ?(cond){…}:{…} */
    parse_cond(L);
    printf("jz L%d\n", L_else);
    expect(L, T_LBRACE, "{");
    while (L->cur.kind != T_RBRACE) parse_stmt(L);
    expect(L, T_RBRACE, "}");
    printf("jmp L%d\n", L_done);
    printf("label L%d\n", L_else);
    expect(L, T_COLON, ":");
    expect(L, T_LBRACE, "{");
    while (L->cur.kind != T_RBRACE) parse_stmt(L);
    expect(L, T_RBRACE, "}");
    printf("label L%d\n", L_done);
    return;
  }
  if (L->cur.kind == T_PERCENT) {
    /* %n~range(lo,hi){…} or %x~[a,b,…]{…}  (range end exclusive) */
    next(L);
    char bind[128];
    expect_ident(L, bind, sizeof(bind));
    expect(L, T_TILDE, "~");
    if (L->cur.kind == T_IDENT && strcmp(L->cur.text, "range") == 0) {
      next(L);
      expect(L, T_LPAREN, "(");
      if (L->cur.kind != T_INT) die("range lo");
      int64_t lo = L->cur.ival;
      next(L);
      expect(L, T_COMMA, ",");
      if (L->cur.kind != T_INT) die("range hi");
      int64_t hi = L->cur.ival;
      next(L);
      expect(L, T_RPAREN, ")");
      int L_loop = fresh();
      int L_end = fresh();
      printf("push %lld\n", (long long)lo);
      printf("store %s\n", bind);
      printf("label L%d\n", L_loop);
      printf("load %s\n", bind);
      printf("push %lld\n", (long long)hi);
      printf("cmp_lt\n");
      printf("jz L%d\n", L_end);
      expect(L, T_LBRACE, "{");
      while (L->cur.kind != T_RBRACE) parse_stmt(L);
      expect(L, T_RBRACE, "}");
      printf("load %s\n", bind);
      printf("push 1\n");
      printf("op wrapping_add\n");
      printf("store %s\n", bind);
      printf("jmp L%d\n", L_loop);
      printf("label L%d\n", L_end);
      return;
    }
    if (L->cur.kind == T_LBRACK) {
      next(L);
      int64_t vals[32];
      int nv = 0;
      while (L->cur.kind != T_RBRACK) {
        if (L->cur.kind != T_INT) die("list lit");
        if (nv >= 32) die("list too long");
        vals[nv++] = L->cur.ival;
        next(L);
        if (L->cur.kind == T_COMMA) next(L);
      }
      expect(L, T_RBRACK, "]");
      if (L->cur.kind != T_LBRACE) die("{");
      /* L->i already past '{'; capture body text before further next() */
      size_t body_start = L->i;
      int depth = 1;
      size_t k = body_start;
      while (k < L->len && depth > 0) {
        char ch = L->src[k];
        if (ch == '{') depth++;
        else if (ch == '}') depth--;
        if (depth > 0) k++;
      }
      if (depth != 0) die("for list body");
      size_t body_len = k - body_start;
      char *body = malloc(body_len + 1);
      if (!body) die("oom");
      memcpy(body, L->src + body_start, body_len);
      body[body_len] = 0;
      L->i = k + 1; /* past closing } */
      next(L);
      for (int i = 0; i < nv; i++) {
        Lexer B = {.src = body, .len = body_len, .i = 0};
        next(&B);
        printf("push %lld\n", (long long)vals[i]);
        printf("store %s\n", bind);
        while (B.cur.kind != T_EOF) parse_stmt(&B);
      }
      free(body);
      return;
    }
    die("for iter");
  }
  if (L->cur.kind == T_HASH) {
    /* #e{ 0>stmt 1>stmt _>stmt } */
    next(L);
    char scrut[128];
    expect_ident(L, scrut, sizeof(scrut));
    expect(L, T_LBRACE, "{");
    int L_done = fresh();
    while (L->cur.kind != T_RBRACE) {
      int L_next = fresh();
      if (L->cur.kind == T_INT) {
        int64_t pat = L->cur.ival;
        next(L);
        expect(L, T_GT, ">");
        printf("load %s\n", scrut);
        printf("push %lld\n", (long long)pat);
        printf("cmp_eq\n");
        printf("jz L%d\n", L_next);
        parse_stmt(L);
        printf("jmp L%d\n", L_done);
        printf("label L%d\n", L_next);
      } else if (L->cur.kind == T_IDENT && strcmp(L->cur.text, "_") == 0) {
        next(L);
        expect(L, T_GT, ">");
        parse_stmt(L);
        printf("jmp L%d\n", L_done);
      } else {
        die("match arm");
      }
    }
    expect(L, T_RBRACE, "}");
    printf("label L%d\n", L_done);
    return;
  }
  die("stmt");
}

static void parse_block(Lexer *L) {
  while (L->cur.kind != T_RBRACE && L->cur.kind != T_EOF) parse_stmt(L);
}

int main(int argc, char **argv) {
  const char *path = argc > 1 ? argv[1] : "examples/hello.lyn";
  FILE *f = fopen(path, "rb");
  if (!f) die("open failed");
  fseek(f, 0, SEEK_END);
  long n = ftell(f);
  fseek(f, 0, SEEK_SET);
  if (n < 0) die("ftell");
  char *buf = malloc((size_t)n + 1);
  if (!buf) die("oom");
  if (fread(buf, 1, (size_t)n, f) != (size_t)n) die("read");
  buf[n] = 0;
  fclose(f);

  Lexer L = {.src = buf, .len = (size_t)n, .i = 0};
  next(&L);

  expect(&L, T_MODULE, "module|m");
  char mod[128], fn[128], ret[128], eff[128], var[128], callee[128], arg[128], str[128];
  expect_ident(&L, mod, sizeof(mod));

  /* optional enum decls: e Name { V0 V1 … } */
  while (L.cur.kind == T_IDENT && strcmp(L.cur.text, "e") == 0) {
    next(&L);
    char ename[128];
    expect_ident(&L, ename, sizeof(ename));
    (void)ename;
    expect(&L, T_LBRACE, "{");
    int64_t tag = 0;
    while (L.cur.kind != T_RBRACE) {
      if (L.cur.kind != T_IDENT) die("variant");
      enum_add(L.cur.text, tag++);
      next(&L);
    }
    expect(&L, T_RBRACE, "}");
  }

  expect(&L, T_FN, "fn|f");
  expect_ident(&L, fn, sizeof(fn));
  expect(&L, T_LPAREN, "(");
  expect(&L, T_RPAREN, ")");

  if (L.cur.kind == T_GT) {
    next(&L);
    expect_ident(&L, ret, sizeof(ret));
    if (strcmp(ret, "U") == 0) snprintf(ret, sizeof(ret), "Unit");
    expect(&L, T_SLASH, "/");
    expect_ident(&L, eff, sizeof(eff));
  } else {
    expect(&L, T_ARROW, "->");
    expect_ident(&L, ret, sizeof(ret));
    expect(&L, T_BANG, "!");
    expect_ident(&L, eff, sizeof(eff));
  }
  expect(&L, T_LBRACE, "{");

  if (L.cur.kind == T_LET) {
    next(&L);
    expect_ident(&L, var, sizeof(var));
    expect(&L, T_EQ, "=");
    if (L.cur.kind != T_STR) die("expected Str");
    snprintf(str, sizeof(str), "%s", L.cur.text);
    next(&L);
    expect_ident(&L, callee, sizeof(callee));
    expect(&L, T_LPAREN, "(");
    expect_ident(&L, arg, sizeof(arg));
    expect(&L, T_RPAREN, ")");
    expect(&L, T_RBRACE, "}");
    if (L.cur.kind != T_EOF) die("trailing tokens");
    emit_hello(mod, fn, ret, eff, var, str, callee, arg);
    free(buf);
    return 0;
  }

  /* single print("…") hello shortcut */
  size_t save_i = L.i;
  Token save = L.cur;
  if (L.cur.kind == T_IDENT && strcmp(L.cur.text, "print") == 0) {
    next(&L);
    if (L.cur.kind == T_LPAREN) {
      next(&L);
      if (L.cur.kind == T_STR) {
        snprintf(str, sizeof(str), "%s", L.cur.text);
        next(&L);
        if (L.cur.kind == T_RPAREN) {
          next(&L);
          if (L.cur.kind == T_RBRACE) {
            next(&L);
            if (L.cur.kind == T_EOF) {
              emit_hello(mod, fn, ret, eff, "_lit", str, "print", "_lit");
              free(buf);
              return 0;
            }
          }
        }
      }
    }
  }
  L.i = save_i;
  L.cur = save;

  printf("module %s\n", mod);
  printf("fn %s\n", fn);
  printf("params 0\n");
  printf("ret %s\n", ret);
  printf("effect %s\n", eff);
  printf("kind stack\n");
  parse_block(&L);
  expect(&L, T_RBRACE, "}");
  if (L.cur.kind != T_EOF) die("trailing tokens");
  printf("end\n");
  free(buf);
  return 0;
}
