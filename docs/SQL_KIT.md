# SQL kit (F-PL-15 / F-PL-18) — not Zap-owned

| Builtin | Runtime | Notes |
|---------|---------|-------|
| `sql_eval(sql)` | `sqlite3 :memory:` | F-PL-15 |
| `pg_eval(sql)` | `psql` (`LYN_PG_DB`, default `postgres`) | F-PL-18 |

Both return **TAINTED** JSON (customs like `py_call`).

```bash
lyn sql-kit
lyn pg-kit
export LYN_PG_DB=postgres   # if needed
```

```lyn
r:=sql_eval("select 1+2 as n;")
p:=pg_eval("select 1+2 as n")
```

Zap Studio may still use its own `sql_*` host for the TUI; **this kit is the language-level data plane**.

Evidence: `crates/lyn/src/polyglot.rs` · `corpus/sql_kit.lyn` · `corpus/pg_kit.lyn`.
