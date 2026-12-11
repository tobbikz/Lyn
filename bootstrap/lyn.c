/* Lyn complete spaced-dense frontend + bytecode VM
 * lex → AST → check → eval | --compile/--vm
 */
#define _GNU_SOURCE
#include <ctype.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <stdint.h>
#include <stdbool.h>
#include <stdarg.h>

static char *arena; static size_t arena_n, arena_cap;
static void *aalloc(size_t n) {
  n = (n + 7) & ~(size_t)7;
  if (arena_n + n > arena_cap) {
    arena_cap = arena_cap ? arena_cap * 2 : 1<<20;
    while (arena_n + n > arena_cap) arena_cap *= 2;
    arena = realloc(arena, arena_cap); if (!arena) abort();
  }
  void *p = arena + arena_n; arena_n += n; return p;
}
static char *astr(const char *s) { size_t n=strlen(s)+1; char *p=aalloc(n); memcpy(p,s,n); return p; }
static char *astr_n(const char *s, size_t n) { char *p=aalloc(n+1); memcpy(p,s,n); p[n]=0; return p; }
static char *acat(const char *a, const char *b) {
  char *p=aalloc(strlen(a)+strlen(b)+1); strcpy(p,a); strcat(p,b); return p;
}
static void die(const char *fmt, ...) {
  va_list ap; va_start(ap,fmt); fputs("lyn: ",stderr); vfprintf(stderr,fmt,ap); fputc('\n',stderr); va_end(ap); exit(1);
}

/* ---- lex ---- */
typedef enum {
  T_EOF, T_IDENT, T_INT, T_STR,
  T_LPAREN,T_RPAREN,T_LBRACE,T_RBRACE,T_LBRACK,T_RBRACK,
  T_COMMA,T_COLON,T_SEMI,T_DOT,T_AT,T_HASH,T_QMARK,T_CARET,T_PERCENT,T_TILDE,
  T_GT,T_LT,T_EQ,T_EQEQ,T_NE,T_LE,T_GE,T_ASSIGN,T_COLONEQ,T_ARROW,
  T_PLUS,T_MINUS,T_STAR,T_SLASH,T_BANG,T_AMPAMP,T_PIPEPIPE
} TokKind;
typedef struct { TokKind k; char *s; int64_t i; int line; } Tok;

static char *src; static size_t src_n, src_i; static int line_no=1;
static Tok *toks; static int tok_n, tok_cap;
static void tok_push(Tok t){ if(tok_n>=tok_cap){tok_cap=tok_cap?tok_cap*2:256; toks=realloc(toks,tok_cap*sizeof(Tok));} toks[tok_n++]=t; }
static int peekc(void){ return src_i<src_n?(unsigned char)src[src_i]:-1; }
static int getc_(void){ if(src_i>=src_n)return -1; int c=(unsigned char)src[src_i++]; if(c=='\n')line_no++; return c; }

static void lex_all(void){
  line_no=1; tok_n=0;
  for(;;){
    int c; while((c=peekc())!=-1 && (c==' '||c=='\t'||c=='\r'||c=='\n')) getc_();
    c=peekc(); if(c<0){ tok_push((Tok){T_EOF,0,0,line_no}); break; }
    int ln=line_no;
    if(c=='/' && src_i+1<src_n && src[src_i+1]=='/'){ while(peekc()!=-1 && peekc()!='\n') getc_(); continue; }
    getc_();
    if(isalpha(c)||c=='_'){
      size_t st=src_i-1; while(isalnum(peekc())||peekc()=='_') getc_();
      tok_push((Tok){T_IDENT, astr_n(src+st, src_i-st), 0, ln}); continue;
    }
    if(isdigit(c)){
      int64_t v=c-'0'; while(isdigit(peekc())) v=v*10+(getc_()-'0');
      tok_push((Tok){T_INT,0,v,ln}); continue;
    }
    if(c=='"'){
      size_t st=src_i; while(peekc()!=-1 && peekc()!='"'){ if(peekc()=='\\'){getc_();getc_();} else getc_(); }
      if(peekc()!='"') die("line %d: unterminated string", ln);
      char *raw=astr_n(src+st, src_i-st); getc_();
      char *out=aalloc(strlen(raw)+1); size_t j=0;
      for(size_t i=0; raw[i]; i++){
        if(raw[i]=='\\' && raw[i+1]){ i++; out[j++]= raw[i]=='n'?'\n':raw[i]=='t'?'\t':raw[i]; }
        else out[j++]=raw[i];
      }
      out[j]=0; tok_push((Tok){T_STR,out,0,ln}); continue;
    }
    if(c==':'&&peekc()=='='){ getc_(); tok_push((Tok){T_COLONEQ,0,0,ln}); continue; }
    if(c=='='&&peekc()=='='){ getc_(); tok_push((Tok){T_EQEQ,0,0,ln}); continue; }
    if(c=='!'&&peekc()=='='){ getc_(); tok_push((Tok){T_NE,0,0,ln}); continue; }
    if(c=='<'&&peekc()=='='){ getc_(); tok_push((Tok){T_LE,0,0,ln}); continue; }
    if(c=='>'&&peekc()=='='){ getc_(); tok_push((Tok){T_GE,0,0,ln}); continue; }
    if(c=='-'&&peekc()=='>'){ getc_(); tok_push((Tok){T_ARROW,0,0,ln}); continue; }
    if(c=='&'&&peekc()=='&'){ getc_(); tok_push((Tok){T_AMPAMP,0,0,ln}); continue; }
    if(c=='|'&&peekc()=='|'){ getc_(); tok_push((Tok){T_PIPEPIPE,0,0,ln}); continue; }
    TokKind k=T_EOF;
    switch(c){
      case '(':k=T_LPAREN;break; case ')':k=T_RPAREN;break;
      case '{':k=T_LBRACE;break; case '}':k=T_RBRACE;break;
      case '[':k=T_LBRACK;break; case ']':k=T_RBRACK;break;
      case ',':k=T_COMMA;break; case ':':k=T_COLON;break;
      case ';':k=T_SEMI;break; case '.':k=T_DOT;break;
      case '@':k=T_AT;break; case '#':k=T_HASH;break;
      case '?':k=T_QMARK;break; case '^':k=T_CARET;break;
      case '%':k=T_PERCENT;break; case '~':k=T_TILDE;break;
      case '>':k=T_GT;break; case '<':k=T_LT;break; case '=':k=T_ASSIGN;break;
      case '+':k=T_PLUS;break; case '-':k=T_MINUS;break;
      case '*':k=T_STAR;break; case '/':k=T_SLASH;break; case '!':k=T_BANG;break;
      default: die("line %d: bad char '%c'", ln, c);
    }
    tok_push((Tok){k,0,0,ln});
  }
}

static bool is_id(const char *w){ return toks[0].k; /* placeholder */ }
static int tp;
static Tok *T(void){ return &toks[tp]; }
static bool check(TokKind k){ return T()->k==k; }
static bool check_id(const char *w){ return T()->k==T_IDENT && T()->s && !strcmp(T()->s,w); }
static bool match(TokKind k){ if(check(k)){tp++; return true;} return false; }
static bool match_id(const char *w){ if(check_id(w)){tp++; return true;} return false; }
static Tok *eat(TokKind k){ if(!check(k)) die("line %d: expected %d got %d", T()->line, k, T()->k); return &toks[tp++]; }
static char *eat_ident(void){
  if(T()->k!=T_IDENT) die("line %d: ident", T()->line);
  char *s=T()->s; tp++; return s;
}

/* ---- AST ---- */
typedef enum { TY_U,TY_I,TY_S,TY_B,TY_F,TY_L,TY_UNK } Ty;
typedef enum {
  EX_INT,EX_STR,EX_VAR,EX_CALL,EX_BIN,EX_CMP,EX_UNIT,EX_LIST,EX_BOOL
} ExKind;
typedef struct Expr Expr;
struct Expr {
  ExKind k; Ty ty; int64_t i; char *s; char *callee;
  Expr **args; int nargs; Expr *l,*r; char op; /* bin or cmp as string code */
  Expr **elems; int nelems;
};
typedef enum { ST_EXPR,ST_BIND,ST_ASSIGN,ST_RETURN,ST_IF,ST_WHILE,ST_MATCH,ST_FOR } StKind;
typedef struct Stmt Stmt;
struct Stmt {
  StKind k; char *name; Expr *e; Expr *cond;
  Stmt *then_b; int nthen; Stmt *else_b; int nelse;
  Stmt *body; int nbody;
  /* match */
  Expr **arms_pat; /* int as EX_INT or EX_VAR _ */
  Stmt **arms_body; int *arms_n; int narms;
  char *for_var; Expr *for_xs;
};
typedef struct { char *name; Ty ty; } Param;
typedef struct {
  char *mod; char *name; bool pub;
  Param *params; int nparams; Ty ret; bool eff_io, eff_fs, eff_net;
  Expr *pre, *post; int64_t fuel; bool has_fuel;
  Stmt *body; int nbody;
} Fn;

typedef struct { char *name; char **fields; Ty *ftys; int nfields; } RecDef;
typedef struct { char *name; char **variants; int nvars; } EnumDef;
static RecDef *recs; static int nrecs;
static EnumDef *enums; static int nenums;
static Fn *fns; static int nfns, fn_cap;
static char *cur_mod = "_";
static char **loaded; static int nloaded;
/* handshake offers: kind -> conf,fuel */
typedef struct { char *kind; char *conf; char *fuel; } Offer;
static Offer *offers; static int noffers;


static void add_fn(Fn f){
  if(nfns>=fn_cap){ fn_cap=fn_cap?fn_cap*2:32; fns=realloc(fns,fn_cap*sizeof(Fn)); }
  fns[nfns++]=f;
}
static Fn *find_fn(const char *qname){
  for(int i=0;i<nfns;i++){
    char buf[256];
    snprintf(buf,sizeof buf, "%s.%s", fns[i].mod, fns[i].name);
    if(!strcmp(buf,qname) || !strcmp(fns[i].name,qname)) return &fns[i];
  }
  return NULL;
}
static Fn *find_fn_mod(const char *mod, const char *name){
  for(int i=0;i<nfns;i++)
    if(!strcmp(fns[i].mod,mod) && !strcmp(fns[i].name,name)) return &fns[i];
  return NULL;
}

static Ty parse_ty(void){
  char *id=eat_ident();
  if(!strcmp(id,"U")||!strcmp(id,"Unit")) return TY_U;
  if(!strcmp(id,"I")||!strcmp(id,"Int")) return TY_I;
  if(!strcmp(id,"S")||!strcmp(id,"Str")) return TY_S;
  if(!strcmp(id,"B")||!strcmp(id,"Bool")) return TY_B;
  if(!strcmp(id,"F")||!strcmp(id,"Float")) return TY_F;
  if(!strcmp(id,"L")||!strcmp(id,"List")){
    if(match(T_LBRACK)){ parse_ty(); eat(T_RBRACK); }
    return TY_L;
  }
  return TY_UNK;
}

static Expr *parse_expr(void);
static Stmt *parse_stmts(int *n_out);

static Expr *mk(ExKind k){ Expr *e=aalloc(sizeof(Expr)); memset(e,0,sizeof(*e)); e->k=k; return e; }

static Expr *parse_primary(void){
  if(match(T_INT)){ Expr *e=mk(EX_INT); e->ty=TY_I; e->i=toks[tp-1].i; return e; }
  if(match(T_STR)){ Expr *e=mk(EX_STR); e->ty=TY_S; e->s=toks[tp-1].s; return e; }
  if(match_id("true")){ Expr *e=mk(EX_BOOL); e->ty=TY_B; e->i=1; return e; }
  if(match_id("false")){ Expr *e=mk(EX_BOOL); e->ty=TY_B; e->i=0; return e; }
  if(match(T_LBRACK)){
    Expr *e=mk(EX_LIST); e->ty=TY_L;
    Expr **el=NULL; int n=0,cap=0;
    if(!check(T_RBRACK)){
      for(;;){
        if(n>=cap){cap=cap?cap*2:4; el=realloc(el,cap*sizeof(Expr*));}
        el[n++]=parse_expr();
        if(!match(T_COMMA)) break;
      }
    }
    eat(T_RBRACK);
    e->elems=aalloc(sizeof(Expr*)*(size_t)n); memcpy(e->elems,el,sizeof(Expr*)*(size_t)n); e->nelems=n; free(el);
    return e;
  }
  if(check(T_IDENT)){
    char *name=eat_ident();
    /* dotted: speak.k_ping */
    while(match(T_DOT)){
      char *m=eat_ident();
      name=acat(acat(name,"."), m);
    }
    if(match(T_LPAREN)){
      Expr *e=mk(EX_CALL); e->callee=name;
      Expr **args=NULL; int n=0,cap=0;
      if(!check(T_RPAREN)){
        for(;;){
          if(n>=cap){cap=cap?cap*2:4; args=realloc(args,cap*sizeof(Expr*));}
          args[n++]=parse_expr();
          if(!match(T_COMMA)) break;
        }
      }
      eat(T_RPAREN);
      e->args=aalloc(sizeof(Expr*)*(size_t)n); memcpy(e->args,args,sizeof(Expr*)*(size_t)n); e->nargs=n; free(args);
      return e;
    }
    Expr *e=mk(EX_VAR); e->s=name; return e;
  }
  if(match(T_LPAREN)){ Expr *e=parse_expr(); eat(T_RPAREN); return e; }
  die("line %d: expr", T()->line); return NULL;
}
static Expr *parse_mul(void){
  Expr *l=parse_primary();
  while(check(T_STAR)||check(T_SLASH)){
    char op=T()->k==T_STAR?'*':'/'; tp++;
    Expr *e=mk(EX_BIN); e->op=op; e->l=l; e->r=parse_primary(); e->ty=TY_I; l=e;
  }
  return l;
}
static Expr *parse_add(void){
  Expr *l=parse_mul();
  while(check(T_PLUS)||check(T_MINUS)){
    char op=T()->k==T_PLUS?'+':'-'; tp++;
    Expr *e=mk(EX_BIN); e->op=op; e->l=l; e->r=parse_mul(); e->ty=TY_I; l=e;
  }
  return l;
}
static Expr *parse_cmp(void){
  Expr *l=parse_add();
  if(check(T_EQEQ)||check(T_NE)||check(T_LT)||check(T_GT)||check(T_LE)||check(T_GE)){
    char op='=';
    if(check(T_EQEQ)){op='=';}
    else if(check(T_NE)){op='!';}
    else if(check(T_LT)){op='<';}
    else if(check(T_GT)){op='>';}
    else if(check(T_LE)){op='L';}
    else {op='G';}
    tp++;
    Expr *e=mk(EX_CMP); e->op=op; e->l=l; e->r=parse_add(); e->ty=TY_B; return e;
  }
  return l;
}
static Expr *parse_and(void){
  Expr *l=parse_cmp();
  while(match(T_AMPAMP)){
    Expr *e=mk(EX_CMP); e->op='&'; e->l=l; e->r=parse_cmp(); e->ty=TY_B; l=e;
  }
  return l;
}
static Expr *parse_or(void){
  Expr *l=parse_and();
  while(match(T_PIPEPIPE)){
    Expr *e=mk(EX_CMP); e->op='|'; e->l=l; e->r=parse_and(); e->ty=TY_B; l=e;
  }
  return l;
}
static Expr *parse_expr(void){ return parse_or(); }

static void parse_block_into(Stmt **out, int *n_out);

static Stmt parse_one_stmt(void){
  Stmt st; memset(&st,0,sizeof(st));
  /* verbose return / dense ^ */
  if(match_id("return") || match(T_CARET)){
    st.k=ST_RETURN; st.e=parse_expr(); return st;
  }
  /* while dense @cond{body} or verbose while */
  if(match(T_AT) || match_id("while")){
    st.k=ST_WHILE;
    if(toks[tp-1].k==T_IDENT){ /* while */ eat(T_LPAREN); st.cond=parse_expr(); eat(T_RPAREN); }
    else st.cond=parse_expr();
    parse_block_into(&st.body, &st.nbody);
    return st;
  }
  /* if dense ?cond{t}:{f} or verbose if */
  if(match(T_QMARK) || match_id("if")){
    st.k=ST_IF;
    if(toks[tp-1].k==T_IDENT){ eat(T_LPAREN); st.cond=parse_expr(); eat(T_RPAREN); }
    else st.cond=parse_expr();
    parse_block_into(&st.then_b, &st.nthen);
    if(match(T_COLON) || match_id("else")){
      parse_block_into(&st.else_b, &st.nelse);
    }
    return st;
  }
  /* match #e{ pat>body ... } */
  if(match(T_HASH) || match_id("match")){
    st.k=ST_MATCH;
    st.cond=parse_expr();
    eat(T_LBRACE);
    Expr **pats=NULL; Stmt **bodies=NULL; int *ns=NULL; int n=0,cap=0;
    while(!check(T_RBRACE)&&!check(T_EOF)){
      Expr *pat=NULL;
      if(match(T_INT)){ pat=mk(EX_INT); pat->i=toks[tp-1].i; }
      else if(check(T_IDENT)){ pat=mk(EX_VAR); pat->s=eat_ident(); }
      else die("line %d: match pat", T()->line);
      if(!match(T_GT) && !match(T_ARROW) && !match_id("=>")){
        /* dense pat> */
        if(!match(T_GT)) die("line %d: match arm >", T()->line);
      }
      Stmt *b=NULL; int bn=0;
      if(check(T_LBRACE)) parse_block_into(&b,&bn);
      else {
        Stmt one=parse_one_stmt();
        b=aalloc(sizeof(Stmt)); b[0]=one; bn=1;
      }
      if(n>=cap){cap=cap?cap*2:4; pats=realloc(pats,cap*sizeof(Expr*)); bodies=realloc(bodies,cap*sizeof(Stmt*)); ns=realloc(ns,cap*sizeof(int));}
      pats[n]=pat; bodies[n]=b; ns[n]=bn; n++;
    }
    eat(T_RBRACE);
    st.arms_pat=aalloc(sizeof(Expr*)*(size_t)n); memcpy(st.arms_pat,pats,sizeof(Expr*)*(size_t)n);
    st.arms_body=aalloc(sizeof(Stmt*)*(size_t)n); memcpy(st.arms_body,bodies,sizeof(Stmt*)*(size_t)n);
    st.arms_n=aalloc(sizeof(int)*(size_t)n); memcpy(st.arms_n,ns,sizeof(int)*(size_t)n);
    st.narms=n; free(pats); free(bodies); free(ns);
    return st;
  }
  /* for %n~xs{body} or for (n in xs) */
  if(match(T_PERCENT) || match_id("for")){
    st.k=ST_FOR;
    if(toks[tp-1].k==T_IDENT){
      eat(T_LPAREN); st.for_var=eat_ident(); match_id("in"); st.for_xs=parse_expr(); eat(T_RPAREN);
    } else {
      st.for_var=eat_ident(); eat(T_TILDE); st.for_xs=parse_expr();
    }
    parse_block_into(&st.body,&st.nbody);
    return st;
  }
  /* let n = / n := / n = */
  if(match_id("let")){
    st.name=eat_ident(); eat(T_ASSIGN); st.k=ST_BIND; st.e=parse_expr(); return st;
  }
  if(check(T_IDENT) && (toks[tp+1].k==T_COLONEQ || toks[tp+1].k==T_ASSIGN)){
    st.name=eat_ident();
    if(match(T_COLONEQ)) st.k=ST_BIND; else { eat(T_ASSIGN); st.k=ST_ASSIGN; }
    st.e=parse_expr(); return st;
  }
  st.k=ST_EXPR; st.e=parse_expr(); return st;
}

static void parse_block_into(Stmt **out, int *n_out){
  eat(T_LBRACE);
  Stmt *body=NULL; int n=0,cap=0;
  while(!check(T_RBRACE)&&!check(T_EOF)){
    if(n>=cap){cap=cap?cap*2:8; body=realloc(body,cap*sizeof(Stmt));}
    body[n++]=parse_one_stmt();
    match(T_SEMI);
  }
  eat(T_RBRACE);
  *out=aalloc(sizeof(Stmt)*(size_t)n); memcpy(*out,body,sizeof(Stmt)*(size_t)n); *n_out=n; free(body);
}

static void parse_fn(bool pub){
  Fn fn; memset(&fn,0,sizeof(fn));
  fn.pub=pub; fn.mod=cur_mod; fn.name=eat_ident();
  eat(T_LPAREN);
  Param *ps=NULL; int np=0,cap=0;
  if(!check(T_RPAREN)){
    for(;;){
      char *pn=eat_ident(); eat(T_COLON); Ty ty=parse_ty();
      if(np>=cap){cap=cap?cap*2:4; ps=realloc(ps,cap*sizeof(Param));}
      ps[np++]=(Param){pn,ty};
      if(!match(T_COMMA)) break;
    }
  }
  eat(T_RPAREN);
  if(match(T_GT)||match(T_ARROW)) fn.ret=parse_ty(); else fn.ret=TY_U;
  fn.eff_io=fn.eff_fs=fn.eff_net=false;
  if(match(T_SLASH)||match(T_BANG)){
    while(check(T_IDENT)){
      if(!strcmp(T()->s,"io")) fn.eff_io=true;
      else if(!strcmp(T()->s,"fs")) fn.eff_fs=true;
      else if(!strcmp(T()->s,"net")) fn.eff_net=true;
      tp++; if(!match(T_COMMA)) break;
    }
  }
  fn.params=aalloc(sizeof(Param)*(size_t)np); memcpy(fn.params,ps,sizeof(Param)*(size_t)np); fn.nparams=np; free(ps);
  fn.fuel=1000000; fn.has_fuel=false; fn.pre=fn.post=NULL;
  while(match(T_AT)){
    if(match_id("pre")){ eat(T_LBRACE); fn.pre=parse_expr(); eat(T_RBRACE); }
    else if(match_id("post")){ eat(T_LBRACE); fn.post=parse_expr(); eat(T_RBRACE); }
    else if(match_id("fuel")){ eat(T_LBRACE); if(!check(T_INT)) die("fuel int"); fn.fuel=T()->i; fn.has_fuel=true; tp++; eat(T_RBRACE); }
    else die("line %d: bad contract", T()->line);
  }
  parse_block_into(&fn.body,&fn.nbody);
  add_fn(fn);
}

static char *lyn_root(void){
  char *r=getenv("LYN_ROOT");
  return r&&r[0]?r: astr(acat(getenv("HOME")?getenv("HOME"):".", "/Projects/lyn"));
}

static void parse_file_buf(char *buf, const char *path_hint);
static bool already_loaded(const char *path){
  for(int i=0;i<nloaded;i++) if(!strcmp(loaded[i],path)) return true;
  return false;
}
static void mark_loaded(const char *path){
  loaded=realloc(loaded,sizeof(char*)*(size_t)(nloaded+1));
  loaded[nloaded++]=astr(path);
}

static void import_module(const char *name){
  /* resolve src/lang/<name>.lyn or <name>.lyn */
  char path[1024];
  snprintf(path,sizeof path, "%s/src/lang/%s.lyn", lyn_root(), name);
  FILE *f=fopen(path,"rb");
  if(!f){
    snprintf(path,sizeof path, "%s/%s.lyn", lyn_root(), name);
    f=fopen(path,"rb");
  }
  if(!f) die("import: cannot open %s", name);
  if(already_loaded(path)){ fclose(f); return; }
  fseek(f,0,SEEK_END); long n=ftell(f); fseek(f,0,SEEK_SET);
  char *buf=malloc((size_t)n+1); fread(buf,1,(size_t)n,f); buf[n]=0; fclose(f);
  mark_loaded(path);
  char *save_mod=cur_mod;
  /* parse nested — save lexer state */
  Tok *ot=toks; int otn=tok_n, otc=tok_cap, otp=tp, oln=line_no;
  char *os=src; size_t osn=src_n, osi=src_i;
  parse_file_buf(buf, path);
  free(buf);
  toks=ot; tok_n=otn; tok_cap=otc; tp=otp; line_no=oln; src=os; src_n=osn; src_i=osi;
  cur_mod=save_mod;
}

static void parse_file_buf(char *buf, const char *path_hint){
  (void)path_hint;
  src=buf; src_n=strlen(buf); src_i=0;
  toks=NULL; tok_n=tok_cap=0; tp=0;
  lex_all();
  cur_mod="_";
  if(match_id("m") || match_id("module")){
    match(T_SLASH); /* compact m/name */
    cur_mod=eat_ident();
  }
  while(!check(T_EOF)){
    if(match_id("i") || match_id("import")){
      match(T_SLASH);
      char *name=eat_ident();
      while(match(T_DOT)){
        name=eat_ident();
      }
      import_module(name);
      continue;
    }
    /* pub fn / .f / f / fn */
    bool pub=false;
    /* record r Name { f:T ... } / enum e Name { Vars } */
    if(match_id("r") || match_id("record")){
      match(T_SLASH);
      char *rn = eat_ident();
      eat(T_LBRACE);
      char **fs=NULL; Ty *tys=NULL; int n=0,cap=0;
      while(!check(T_RBRACE)&&!check(T_EOF)){
        char *fn=eat_ident(); eat(T_COLON); Ty ty=parse_ty();
        if(n>=cap){cap=cap?cap*2:4; fs=realloc(fs,cap*sizeof(char*)); tys=realloc(tys,cap*sizeof(Ty));}
        fs[n]=fn; tys[n]=ty; n++;
      }
      eat(T_RBRACE);
      RecDef rd={rn, aalloc(sizeof(char*)*(size_t)n), aalloc(sizeof(Ty)*(size_t)n), n};
      memcpy(rd.fields,fs,sizeof(char*)*(size_t)n); memcpy(rd.ftys,tys,sizeof(Ty)*(size_t)n);
      free(fs); free(tys);
      recs=realloc(recs,sizeof(RecDef)*(size_t)(nrecs+1)); recs[nrecs++]=rd;
      continue;
    }
    if(match_id("e") || match_id("enum")){
      match(T_SLASH);
      char *en=eat_ident();
      eat(T_LBRACE);
      char **vs=NULL; int n=0,cap=0;
      while(!check(T_RBRACE)&&!check(T_EOF)){
        char *v=eat_ident();
        if(n>=cap){cap=cap?cap*2:4; vs=realloc(vs,cap*sizeof(char*));}
        vs[n++]=v;
      }
      eat(T_RBRACE);
      EnumDef ed={en, aalloc(sizeof(char*)*(size_t)n), n};
      memcpy(ed.variants,vs,sizeof(char*)*(size_t)n); free(vs);
      enums=realloc(enums,sizeof(EnumDef)*(size_t)(nenums+1)); enums[nenums++]=ed;
      continue;
    }
    if(match(T_DOT)){
      if(!match_id("f")) die("line %d: expected .f", T()->line);
      match(T_SLASH);
      parse_fn(true); continue;
    }
    if(match_id("pub")){ match_id("fn"); match(T_SLASH); parse_fn(true); continue; }
    if(match_id("f") || match_id("fn")){ match(T_SLASH); parse_fn(false); continue; }
    /* skip empty */
    die("line %d: unexpected top-level '%s' tok=%d", T()->line, T()->s?T()->s:"", T()->k);
  }
}

/* ---- check ---- */
static Ty check_expr(Expr *e, Fn *ctx);
static void check_stmts(Stmt *st, int n, Fn *ctx);

static Ty check_expr(Expr *e, Fn *ctx){
  switch(e->k){
    case EX_INT: return e->ty=TY_I;
    case EX_STR: return e->ty=TY_S;
    case EX_BOOL: return e->ty=TY_B;
    case EX_UNIT: return e->ty=TY_U;
    case EX_VAR: return e->ty=TY_UNK;
    case EX_LIST:
      for(int i=0;i<e->nelems;i++) check_expr(e->elems[i],ctx);
      return e->ty=TY_L;
    case EX_BIN: {
      Ty a=check_expr(e->l,ctx), b=check_expr(e->r,ctx);
      if((a!=TY_I&&a!=TY_UNK)||(b!=TY_I&&b!=TY_UNK)) die("check: bin Int");
      return e->ty=TY_I;
    }
    case EX_CMP:
      check_expr(e->l,ctx); check_expr(e->r,ctx);
      return e->ty=TY_B;
    case EX_CALL:{
      for(int i=0;i<e->nargs;i++) check_expr(e->args[i],ctx);
      if(!strcmp(e->callee,"print") || !strcmp(e->callee,"wire_out")){
        if(ctx && !ctx->eff_io) die("E311: print/wire_out needs / io");
        return e->ty= !strcmp(e->callee,"wire_out") ? TY_S : TY_U;
      }
      if(!strcmp(e->callee,"read_file") || !strcmp(e->callee,"write_file")){
        if(ctx && !ctx->eff_fs) die("E311: fs op needs / fs");
        return e->ty=TY_S;
      }
      if(!strcmp(e->callee,"http_get")){
        if(ctx && !ctx->eff_net) die("E311: http_get needs / net");
        return e->ty=TY_S;
      }
      if(!strcmp(e->callee,"str_concat")) return e->ty=TY_S;
      if(!strcmp(e->callee,"str_len")||!strcmp(e->callee,"abs")||!strcmp(e->callee,"list_sum")) return e->ty=TY_I;
      if(!strcmp(e->callee,"wire_out")||!strcmp(e->callee,"h_offer")||!strcmp(e->callee,"h_claim")||!strcmp(e->callee,"handshake_offer")||!strcmp(e->callee,"handshake_claim")) return e->ty=TY_S;
      if(!strcmp(e->callee,"h_clear")||!strcmp(e->callee,"handshake_clear")) return e->ty=TY_U;
      if(!strcmp(e->callee,"list_rev")) return e->ty=TY_L;
      if(find_fn(e->callee)) { Fn *f=find_fn(e->callee); return e->ty=f->ret; }
      /* allow unknown for progressive */
      return e->ty=TY_UNK;
    }
  }
  return TY_UNK;
}
static void check_stmts(Stmt *st, int n, Fn *ctx){
  for(int i=0;i<n;i++){
    Stmt *s=&st[i];
    if(s->e) check_expr(s->e,ctx);
    if(s->cond) check_expr(s->cond,ctx);
    if(s->for_xs) check_expr(s->for_xs,ctx);
    if(s->then_b) check_stmts(s->then_b,s->nthen,ctx);
    if(s->else_b) check_stmts(s->else_b,s->nelse,ctx);
    if(s->body) check_stmts(s->body,s->nbody,ctx);
    for(int a=0;a<s->narms;a++) check_stmts(s->arms_body[a], s->arms_n[a], ctx);
  }
}
static void check_all(void){
  bool main=false;
  for(int i=0;i<nfns;i++){
    check_stmts(fns[i].body, fns[i].nbody, &fns[i]);
    if(!strcmp(fns[i].name,"main") && (!strcmp(fns[i].mod,"_")||1)) main=true;
  }
  if(!main) die("check: missing main");
}

/* ---- eval ---- */
typedef enum { V_U,V_I,V_S,V_B,V_L } Vk;
typedef struct Val Val;
struct Val { Vk k; int64_t i; char *s; Val *elems; int nelems; };
static Val Vunit(void){return (Val){V_U,0,0,0,0};}
static Val Vint(int64_t i){return (Val){V_I,i,0,0,0};}
static Val Vstr(char *s){return (Val){V_S,0,s,0,0};}
static Val Vbool(int b){return (Val){V_B,b,0,0,0};}

typedef struct { char *name; Val v; } Bind;
static Bind *env; static int env_n, env_cap;
static void env_push(char *n, Val v){ if(env_n>=env_cap){env_cap=env_cap?env_cap*2:64; env=realloc(env,env_cap*sizeof(Bind));} env[env_n++]=(Bind){n,v}; }
static Val *env_find(const char *n){ for(int i=env_n-1;i>=0;i--) if(!strcmp(env[i].name,n)) return &env[i].v; return NULL; }

static Val eval_expr(Expr *e);
static Val eval_stmts(Stmt *st, int n, bool *did_ret);
static Val eval_fn(Fn *fn, Val *args);

static int truthy(Val v){
  if(v.k==V_B||v.k==V_I) return v.i!=0;
  if(v.k==V_S) return v.s && v.s[0];
  return 0;
}


static char *mk_wire(const char *k, const char *c, const char *r, const char *b, const char *f){
  size_t need=64+strlen(k)+strlen(c)+strlen(r)+strlen(b)+strlen(f);
  char *p=aalloc(need);
  snprintf(p,need,"{\"li\":1,\"k\":\"%s\",\"c\":%s,\"r\":\"%s\",\"b\":\"%s\",\"f\":%s}",k,c,r,b,f);
  return p;
}

static Val eval_call(const char *callee, Expr **args, int nargs){
  if(!strcmp(callee,"print")){
    Val v=eval_expr(args[0]);
    if(v.k==V_S) puts(v.s);
    else if(v.k==V_I) printf("%lld\n",(long long)v.i);
    else if(v.k==V_B) puts(v.i?"true":"false");
    else if(v.k==V_L){ printf("["); for(int i=0;i<v.nelems;i++){ if(i)printf(", "); if(v.elems[i].k==V_I) printf("%lld",(long long)v.elems[i].i); else if(v.elems[i].k==V_S) printf("%s",v.elems[i].s); } printf("]\n"); }
    else puts("");
    return Vunit();
  }
  if(!strcmp(callee,"str_concat")){
    Val a=eval_expr(args[0]), b=eval_expr(args[1]);
    return Vstr(acat(a.s,b.s));
  }
  if(!strcmp(callee,"str_len")){ Val a=eval_expr(args[0]); return Vint((int64_t)strlen(a.s)); }
  if(!strcmp(callee,"abs")){ Val a=eval_expr(args[0]); return Vint(a.i<0?-a.i:a.i); }
  if(!strcmp(callee,"clamp")){
    Val x=eval_expr(args[0]), lo=eval_expr(args[1]), hi=eval_expr(args[2]);
    int64_t v=x.i; if(v<lo.i)v=lo.i; if(v>hi.i)v=hi.i; return Vint(v);
  }
  if(!strcmp(callee,"list_sum")){
    Val a=eval_expr(args[0]); int64_t s=0; for(int i=0;i<a.nelems;i++) s+=a.elems[i].i; return Vint(s);
  }
  if(!strcmp(callee,"list_rev")){
    Val a=eval_expr(args[0]); Val *el=aalloc(sizeof(Val)*(size_t)a.nelems);
    for(int i=0;i<a.nelems;i++) el[i]=a.elems[a.nelems-1-i];
    Val o={V_L,0,0,el,a.nelems}; return o;
  }
  /* Speak kind literals (prelude sugar until lang/*.lyn always imported) */
  #define SK(n,lit) if(!strcmp(callee,n)) return Vstr(astr(lit));
  SK("speak_k_sum","t.sum") SK("speak_k_r_sum","r.sum") SK("speak_k_ok","a.ok")
  SK("speak_k_ping","w.ping") SK("speak_k_pong","w.pong")
  SK("speak_k_goal","p.goal") SK("speak_k_step","p.step")
  SK("speak_r_I","I") SK("speak_r_S","S") SK("speak_r_U","U") SK("speak_b_none","-")
  #undef SK
  if(!strcmp(callee,"join3")){
    Val a=eval_expr(args[0]),b=eval_expr(args[1]),c=eval_expr(args[2]);
    return Vstr(acat(acat(a.s,b.s),c.s));
  }
    if(!strcmp(callee,"read_file")){
    Val path=eval_expr(args[0]);
    if(path.k!=V_S) die("read_file path");
    FILE *f=fopen(path.s,"rb"); if(!f) die("E_FS: open %s", path.s);
    fseek(f,0,SEEK_END); long n=ftell(f); fseek(f,0,SEEK_SET);
    char *b=aalloc((size_t)n+1); fread(b,1,(size_t)n,f); b[n]=0; fclose(f);
    return Vstr(b);
  }
  if(!strcmp(callee,"write_file")){
    Val path=eval_expr(args[0]), body=eval_expr(args[1]);
    FILE *f=fopen(path.s,"wb"); if(!f) die("E_FS: write %s", path.s);
    fputs(body.s,f); fclose(f); return Vunit();
  }
  if(!strcmp(callee,"http_get")){
    die("E_NET: http_get not linked in this build");
  }
  if(!strcmp(callee,"h_offer") || !strcmp(callee,"handshake_offer")){
    /* h_offer(kind, conf, fuel) */
    Val k=eval_expr(args[0]), cf=eval_expr(args[1]), fu=eval_expr(args[2]);
    char *ks=k.k==V_S?k.s:astr("?");
    char cs[32], fs[32];
    char *ccs=cf.k==V_S?cf.s:(snprintf(cs,sizeof cs,"%lld",(long long)cf.i),cs);
    char *ffs=fu.k==V_S?fu.s:(snprintf(fs,sizeof fs,"%lld",(long long)fu.i),fs);
    offers=realloc(offers,sizeof(Offer)*(size_t)(noffers+1));
    offers[noffers++]=(Offer){astr(ks),astr(ccs),astr(ffs)};
    return Vstr(mk_wire("h.offer", ccs, "S", ks, ffs));
  }
  if(!strcmp(callee,"h_claim") || !strcmp(callee,"handshake_claim")){
    Val k=eval_expr(args[0]);
    char *ks=k.k==V_S?k.s:astr("?");
    int best=-1; double bestc=-1;
    for(int i=0;i<noffers;i++){
      if(strcmp(offers[i].kind,ks)) continue;
      double c=atof(offers[i].conf);
      if(c>bestc){ bestc=c; best=i; }
    }
    if(best<0) return Vstr(astr("-"));
    Offer o=offers[best];
    return Vstr(mk_wire("h.claim", o.conf, "S", o.kind, o.fuel));
  }
  if(!strcmp(callee,"h_clear") || !strcmp(callee,"handshake_clear")){
    noffers=0; return Vunit();
  }
  if(!strcmp(callee,"wire_out")){
    Val k=eval_expr(args[0]),c=eval_expr(args[1]),r=eval_expr(args[2]),b=eval_expr(args[3]),f=eval_expr(args[4]);
    char cs[32],fs[32];
    char *cc=c.k==V_S?c.s:(snprintf(cs,sizeof cs,"%lld",(long long)c.i),cs);
    char *ff=f.k==V_S?f.s:(snprintf(fs,sizeof fs,"%lld",(long long)f.i),fs);
    size_t need=64+strlen(k.s)+strlen(cc)+strlen(r.s)+strlen(b.s)+strlen(ff);
    char *p=aalloc(need);
    snprintf(p,need,"{\"li\":1,\"k\":\"%s\",\"c\":%s,\"r\":\"%s\",\"b\":\"%s\",\"f\":%s}",k.s,cc,r.s,b.s,ff);
    return Vstr(p);
  }
  Fn *fn=find_fn(callee);
  if(!fn){
    /* try last component after dot */
    const char *dot=strrchr(callee,'.');
    if(dot){
      char mod[128], name[128];
      size_t ml=(size_t)(dot-callee); if(ml>=sizeof mod) ml=sizeof mod-1;
      memcpy(mod,callee,ml); mod[ml]=0; snprintf(name,sizeof name,"%s",dot+1);
      fn=find_fn_mod(mod,name);
    }
  }
  if(!fn) die("eval: unknown %s", callee);
  Val *vs=aalloc(sizeof(Val)*(size_t)nargs);
  for(int i=0;i<nargs;i++) vs[i]=eval_expr(args[i]);
  return eval_fn(fn, vs);
}

static Val eval_expr(Expr *e){
  switch(e->k){
    case EX_INT: return Vint(e->i);
    case EX_STR: return Vstr(e->s);
    case EX_BOOL: return Vbool((int)e->i);
    case EX_UNIT: return Vunit();
    case EX_VAR:{ Val *v=env_find(e->s); if(!v) die("unbound %s", e->s); return *v; }
    case EX_LIST:{
      Val *el=aalloc(sizeof(Val)*(size_t)e->nelems);
      for(int i=0;i<e->nelems;i++) el[i]=eval_expr(e->elems[i]);
      return (Val){V_L,0,0,el,e->nelems};
    }
    case EX_BIN:{
      Val a=eval_expr(e->l), b=eval_expr(e->r);
      if(e->op=='+') return Vint(a.i+b.i);
      if(e->op=='-') return Vint(a.i-b.i);
      if(e->op=='*') return Vint(a.i*b.i);
      return Vint(b.i?a.i/b.i:0);
    }
    case EX_CMP:{
      if(e->op=='&'){ Val a=eval_expr(e->l); if(!truthy(a)) return Vbool(0); return Vbool(truthy(eval_expr(e->r))); }
      if(e->op=='|'){ Val a=eval_expr(e->l); if(truthy(a)) return Vbool(1); return Vbool(truthy(eval_expr(e->r))); }
      Val a=eval_expr(e->l), b=eval_expr(e->r);
      int64_t av=a.k==V_S?0:a.i, bv=b.k==V_S?0:b.i;
      if(a.k==V_S && b.k==V_S){
        int c=strcmp(a.s,b.s);
        if(e->op=='=') return Vbool(c==0);
        if(e->op=='!') return Vbool(c!=0);
      }
      if(e->op=='=') return Vbool(av==bv);
      if(e->op=='!') return Vbool(av!=bv);
      if(e->op=='<') return Vbool(av<bv);
      if(e->op=='>') return Vbool(av>bv);
      if(e->op=='L') return Vbool(av<=bv);
      if(e->op=='G') return Vbool(av>=bv);
      return Vbool(0);
    }
    case EX_CALL: return eval_call(e->callee,e->args,e->nargs);
  }
  return Vunit();
}

static Val eval_stmts(Stmt *st, int n, bool *did_ret){
  Val last=Vunit();
  for(int i=0;i<n;i++){
    Stmt *s=&st[i];
    if(s->k==ST_BIND){ env_push(s->name, eval_expr(s->e)); }
    else if(s->k==ST_ASSIGN){ Val *p=env_find(s->name); if(!p) die("assign %s",s->name); *p=eval_expr(s->e); }
    else if(s->k==ST_RETURN){ *did_ret=true; return eval_expr(s->e); }
    else if(s->k==ST_IF){
      if(truthy(eval_expr(s->cond))) last=eval_stmts(s->then_b,s->nthen,did_ret);
      else if(s->else_b) last=eval_stmts(s->else_b,s->nelse,did_ret);
      if(*did_ret) return last;
    }
    else if(s->k==ST_WHILE){
      while(truthy(eval_expr(s->cond))){
        last=eval_stmts(s->body,s->nbody,did_ret);
        if(*did_ret) return last;
      }
    }
    else if(s->k==ST_FOR){
      Val xs=eval_expr(s->for_xs);
      if(xs.k!=V_L) die("for needs list");
      for(int j=0;j<xs.nelems;j++){
        env_push(s->for_var, xs.elems[j]);
        last=eval_stmts(s->body,s->nbody,did_ret);
        env_n--; /* pop */
        if(*did_ret) return last;
      }
    }
    else if(s->k==ST_MATCH){
      Val v=eval_expr(s->cond);
      int hit=-1;
      for(int a=0;a<s->narms;a++){
        Expr *p=s->arms_pat[a];
        if(p->k==EX_VAR && (!strcmp(p->s,"_")||!strcmp(p->s,"else"))) { hit=a; break; }
        if(p->k==EX_INT && v.k==V_I && p->i==v.i){ hit=a; break; }
        if(p->k==EX_VAR && v.k==V_S && !strcmp(p->s,v.s)){ hit=a; break; }
      }
      if(hit>=0){ last=eval_stmts(s->arms_body[hit], s->arms_n[hit], did_ret); if(*did_ret) return last; }
    }
    else last=eval_expr(s->e);
  }
  return last;
}

static Val eval_fn(Fn *fn, Val *args){
  int mark=env_n;
  for(int i=0;i<fn->nparams;i++) env_push(fn->params[i].name, args?args[i]:Vunit());
  if(fn->pre){ Val p=eval_expr(fn->pre); if(!truthy(p)) die("E_PRE: precondition failed in %s", fn->name); }
  if(fn->has_fuel && fn->fuel<=0) die("E_FUEL: %s", fn->name);
  bool did=false;
  Val ret=eval_stmts(fn->body, fn->nbody, &did);
  if(fn->post){ env_push(astr("_"), ret); Val p=eval_expr(fn->post); env_n--; if(!truthy(p)) die("E_POST: %s", fn->name); }
  env_n=mark;
  return ret;
}

/* ---- bytecode (subset + jumps) ---- */
enum { OP_HALT,OP_PUSH_I,OP_PUSH_S,OP_ADD,OP_SUB,OP_MUL,OP_DIV,OP_PRINT,OP_CONCAT,OP_JMP,OP_JMPZ,OP_CMP_EQ,OP_CMP_LT };
typedef struct { uint8_t *code; int n,cap; char **strs; int nstrs,capstrs; } BC;
static void em(BC *b,uint8_t op){ if(b->n>=b->cap){b->cap=b->cap?b->cap*2:256; b->code=realloc(b->code,b->cap);} b->code[b->n++]=op; }
static void em_i64(BC *b,int64_t v){ for(int i=0;i<8;i++) em(b,(uint8_t)((v>>(8*i))&0xff)); }
static int bc_str(BC *b,char *s){ for(int i=0;i<b->nstrs;i++) if(!strcmp(b->strs[i],s)) return i; if(b->nstrs>=b->capstrs){b->capstrs=b->capstrs?b->capstrs*2:32; b->strs=realloc(b->strs,b->capstrs*sizeof(char*));} b->strs[b->nstrs]=s; return b->nstrs++; }
static void compile_expr(BC *b, Expr *e);
static void compile_expr(BC *b, Expr *e){
  if(e->k==EX_INT){ em(b,OP_PUSH_I); em_i64(b,e->i); }
  else if(e->k==EX_STR){ em(b,OP_PUSH_S); em_i64(b,bc_str(b,e->s)); }
  else if(e->k==EX_BIN){ compile_expr(b,e->l); compile_expr(b,e->r); em(b, e->op=='+'?OP_ADD:e->op=='-'?OP_SUB:e->op=='*'?OP_MUL:OP_DIV); }
  else if(e->k==EX_CALL && !strcmp(e->callee,"print")&&e->nargs==1){ compile_expr(b,e->args[0]); em(b,OP_PRINT); }
  else if(e->k==EX_CALL && !strcmp(e->callee,"str_concat")&&e->nargs==2){ compile_expr(b,e->args[0]); compile_expr(b,e->args[1]); em(b,OP_CONCAT); }
  else die("compile: unsupported (use eval) %d %s", e->k, e->callee?e->callee:"");
}
static void compile_main(BC *b){
  Fn *m=NULL;
  for(int i=0;i<nfns;i++) if(!strcmp(fns[i].name,"main")) m=&fns[i];
  if(!m) die("compile: no main");
  for(int i=0;i<m->nbody;i++){
    Stmt *s=&m->body[i];
    if(s->k==ST_EXPR||s->k==ST_RETURN) compile_expr(b,s->e);
    else die("compile: control-flow use eval for now");
  }
  em(b,OP_HALT);
}
static void bc_write(BC *b,const char *path){
  FILE *f=fopen(path,"wb"); if(!f) die("write");
  fwrite("LYNBC001",1,8,f);
  uint32_t ns=b->nstrs,nc=b->n; fwrite(&ns,4,1,f);
  for(int i=0;i<b->nstrs;i++){ uint32_t L=(uint32_t)strlen(b->strs[i]); fwrite(&L,4,1,f); fwrite(b->strs[i],1,L,f); }
  fwrite(&nc,4,1,f); fwrite(b->code,1,b->n,f); fclose(f);
}
static int64_t rd_i64(uint8_t **p){ int64_t v=0; for(int i=0;i<8;i++) v|=((int64_t)(*(*p)++))<<(8*i); return v; }
static void bc_run(const char *path){
  FILE *f=fopen(path,"rb"); if(!f) die("open");
  char mag[8]; fread(mag,1,8,f); if(memcmp(mag,"LYNBC001",8)) die("bad bc");
  uint32_t ns,nc; fread(&ns,4,1,f);
  char **strs=calloc(ns,sizeof(char*));
  for(uint32_t i=0;i<ns;i++){ uint32_t L; fread(&L,4,1,f); strs[i]=calloc(1,L+1); fread(strs[i],1,L,f); }
  fread(&nc,4,1,f); uint8_t *code=malloc(nc); fread(code,1,nc,f); fclose(f);
  Val stack[256]; int sp=0; uint8_t *ip=code,*end=code+nc;
  while(ip<end){
    uint8_t op=*ip++;
    if(op==OP_HALT) break;
    if(op==OP_PUSH_I){ stack[sp++]=Vint(rd_i64(&ip)); continue; }
    if(op==OP_PUSH_S){ stack[sp++]=Vstr(strs[rd_i64(&ip)]); continue; }
    if(op==OP_ADD||op==OP_SUB||op==OP_MUL||op==OP_DIV){
      Val b=stack[--sp],a=stack[--sp]; int64_t r=0;
      if(op==OP_ADD)r=a.i+b.i; if(op==OP_SUB)r=a.i-b.i; if(op==OP_MUL)r=a.i*b.i; if(op==OP_DIV)r=b.i?a.i/b.i:0;
      stack[sp++]=Vint(r); continue;
    }
    if(op==OP_PRINT){ Val v=stack[--sp]; if(v.k==V_S)puts(v.s); else printf("%lld\n",(long long)v.i); continue; }
    if(op==OP_CONCAT){ Val b=stack[--sp],a=stack[--sp]; stack[sp++]=Vstr(acat(a.s,b.s)); continue; }
    die("vm op %u", op);
  }
}

static char *read_file(const char *path){
  FILE *f=fopen(path,"rb"); if(!f) die("open %s", path);
  fseek(f,0,SEEK_END); long n=ftell(f); fseek(f,0,SEEK_SET);
  char *b=malloc((size_t)n+1); fread(b,1,(size_t)n,f); b[n]=0; fclose(f); return b;
}
static void reset_world(void){
  arena=NULL; arena_n=arena_cap=0; free(toks); toks=NULL; tok_n=tok_cap=0;
  fns=NULL; nfns=fn_cap=0; env_n=0; loaded=NULL; nloaded=0; cur_mod="_";
  recs=NULL; nrecs=0; enums=NULL; nenums=0; offers=NULL; noffers=0;
}
static void load_pipeline(const char *path){
  reset_world();
  char *buf=read_file(path);
  mark_loaded(path);
  parse_file_buf(buf, path);
  /* keep buf in arena via astr copy of content already parsed — buf still needed? tokens point into? 
     lex copied strings via astr_n from src — src is buf. Keep buf. */
  check_all();
}


static void fmt_file(const char *path){
  load_pipeline(path);
  /* emit spaced-dense skeleton from AST */
  printf("m %s\n\n", cur_mod);
  for(int i=0;i<nrecs;i++){
    printf("r %s {\n", recs[i].name);
    for(int j=0;j<recs[i].nfields;j++) printf("  %s: I\n", recs[i].fields[j]);
    printf("}\n\n");
  }
  for(int i=0;i<nenums;i++){
    printf("e %s {\n", enums[i].name);
    for(int j=0;j<enums[i].nvars;j++) printf("  %s\n", enums[i].variants[j]);
    printf("}\n\n");
  }
  for(int i=0;i<nfns;i++){
    Fn *f=&fns[i];
    if(f->pub) printf(".f "); else printf("f ");
    printf("%s(", f->name);
    for(int j=0;j<f->nparams;j++){ if(j)printf(", "); printf("%s: I", f->params[j].name); }
    printf(") > U / io {\n  /* body */\n}\n\n");
  }
}


static int is_prose_line(const char *s){
  while(*s==' '||*s=='\t') s++;
  if(!*s) return 0;
  if(s[0]=='{') return 0; /* json */
  if(!strncmp(s,"li ",3)||!strncmp(s,"k ",2)) return 0; /* speak pad */
  /* markdown / english smell */
  if(s[0]=='#' || !strncmp(s,"```",3) || !strncmp(s,"Sure",4) || !strncmp(s,"Here",4)
     || !strncmp(s,"I ",2) || !strncmp(s,"The ",4) || !strncmp(s,"Please",6))
    return 1;
  for(const char *p=s; *p; p++){
    if(*p=='*' && p[1]=='*') return 1;
  }
  return 0;
}

static void harness_file(const char *path){
  char *buf=read_file(path);
  /* trim */
  char *s=buf; while(*s==' '||*s=='\t'||*s=='\n'||*s=='\r') s++;
  if(is_prose_line(s) || (s[0] && s[0]!='{' && strncmp(s,"li ",3) && strstr(s,"\n#"))){
    /* also reject if any line looks like markdown heading without json */
    for(char *line=buf; line && *line; ){
      char *nl=strchr(line,'\n'); if(nl) *nl=0;
      if(is_prose_line(line)){ fprintf(stderr,"E540: prose/markdown is not wire\n"); exit(1); }
      if(!nl) break; line=nl+1;
    }
  }
  /* accept JSON lyn_intent compact */
  if(s[0]=='{'){
    if(!strstr(s,"\"li\"") && !strstr(s,"lyn_intent")){
      fprintf(stderr,"E540: not a lyn_intent envelope\n"); exit(1);
    }
    /* validate required keys roughly */
    if(!strstr(s,"\"k\"")||!strstr(s,"\"c\"")||!strstr(s,"\"r\"")||!strstr(s,"\"b\"")||!strstr(s,"\"f\"")){
      fprintf(stderr,"E542:need-kind-or-fields\n"); exit(1);
    }
    fputs(s, stdout); if(s[strlen(s)-1]!='\n') fputc('\n', stdout);
    return;
  }
  /* Speak pad → JSON via naive parse */
  char *k=NULL,*c=NULL,*r=NULL,*b=NULL,*f=NULL;
  for(char *line=buf; line && *line; ){
    char *nl=strchr(line,'\n'); if(nl) *nl=0;
    if(!strncmp(line,"k ",2)) k=astr(line+2);
    else if(!strncmp(line,"c ",2)) c=astr(line+2);
    else if(!strncmp(line,"r ",2)) r=astr(line+2);
    else if(!strncmp(line,"b ",2)) b=astr(line+2);
    else if(!strncmp(line,"f ",2)) f=astr(line+2);
    else if(line[0] && line[0]!='l') { /* ignore li */ 
      if(is_prose_line(line)){ fprintf(stderr,"E540: prose/markdown is not wire\n"); exit(1); }
    }
    if(!nl) break; *nl='\n'; line=nl+1;
  }
  if(!k||!c||!r||!b||!f){ fprintf(stderr,"E542:need-kind\n"); exit(1); }
  printf("{\"li\":1,\"k\":\"%s\",\"c\":%s,\"r\":\"%s\",\"b\":\"%s\",\"f\":%s}\n", k,c,r,b,f);
}

static void usage(void){
  fprintf(stderr,"lyn 1.5.1-wave2\n  lyn <file> | --check | --fmt | harness <in> | --compile | --vm | --version\n");
  exit(2);
}

int main(int argc, char **argv){
  if(argc<2) usage();
  if(!strcmp(argv[1],"--version")){ puts("lyn 1.5.1-wave2"); return 0; }
  if(!strcmp(argv[1],"--fmt")){ if(argc<3) usage(); fmt_file(argv[2]); return 0; }
  if(!strcmp(argv[1],"harness")){ if(argc<3) usage(); harness_file(argv[2]); return 0; }
  if(!strcmp(argv[1],"--vm")){ if(argc<3)usage(); bc_run(argv[2]); return 0; }
  if(!strcmp(argv[1],"--compile")){
    if(argc<5||strcmp(argv[3],"-o")) usage();
    load_pipeline(argv[2]); BC b={0}; compile_main(&b); bc_write(&b,argv[4]);
    fprintf(stderr,"compiled %s → %s\n", argv[2], argv[4]); return 0;
  }
  bool check_only=false;
  const char *path=argv[1];
  if(!strcmp(argv[1],"--check")||!strcmp(argv[1],"--safe-check")){ check_only=true; if(argc<3)usage(); path=argv[2]; }
  else if(path[0]=='-') usage();
  load_pipeline(path);
  if(check_only){ puts("check ok"); return 0; }
  Fn *m=NULL; for(int i=0;i<nfns;i++) if(!strcmp(fns[i].name,"main")) m=&fns[i];
  if(!m) die("no main");
  eval_fn(m,NULL);
  return 0;
}
