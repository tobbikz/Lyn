# Lyn REPL (F-TL-04)

Interactive surface for quick probes. Agent contract remains IR/diagnose; REPL is for humans and fast dogfood.

```bash
lyn repl
lyn repl --eval 'print(str_int(42))'
```

## Meta commands

| Cmd | Action |
|-----|--------|
| `:help` | short help |
| `:quit` / `:q` | exit |
| `:clear` | drop accumulated defs |
| `:defs` | print session items |

## Input shapes

1. **Full module** — starts with `m ` / `module ` → check+run as-is  
2. **Defs** — `.f` / `fn` / `record` / `enum` / `i` → accumulate; validated via empty `main` wrap  
3. **Statements** — wrapped as:

```
m repl
<defs>
f main()>U/io,fs,async,stats,ml,quantum,rea{
  <body>
}
```

Multi-line: continue while `{}()[]` unbalanced (`...>` prompt).

## Evidence

```bash
cargo run -p lync --bin lyn -- repl --eval 'print(str_int(42))'
# → 42
```
