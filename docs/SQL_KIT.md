# SQL kit (F-PL-15) — not Zap-owned

Lyn HostCall `sql_eval(sql)` → real `sqlite3 :memory:` → **TAINTED** JSON rows (same customs door as `py_call` / `c_eval`).

```bash
lyn sql-kit
lyn --run corpus/sql_kit.lyn
```

```lyn
r:=sql_eval("select 1+2 as n;")
assert(is_foreign(r))
assert(epi_unwrap(verify_gate(r))=="[{\"n\":3}]")
```

Zap Studio may still use its own `sql_*` host for the TUI; **this kit is the language-level data plane** so SQL is not “only exists inside Zap.”

Evidence: `crates/lyn/src/polyglot.rs` · `corpus/sql_kit.lyn`.
