# Polyglot / reach (F-PL-01+)

Lyn is the **native authoring syntax**. HostCall kits invoke real runtimes. Results are **TAINTED** until `verify_gate`. This is **reach**, not mythic “transpile Lyn → every language.”

Three doors ([LOW_LEVEL.md](LOW_LEVEL.md) · [CODEGEN.md](CODEGEN.md)):

| Door | Meaning |
|------|---------|
| **Call** | Kits run foreign children (`py_call`, `c_eval`, …) |
| **Ingest** | `lyn port` on `.py` / `.rs` / `.cpp` → `lyn_ir` + proposed effects |
| **Lower** | Lyn itself → Cranelift JIT/AOT / web — not Lyn→C source |

```bash
lyn polyglot
lyn kits
lyn ml-polyglot
lyn c-asm-polyglot
lyn frameworks
```

## Call kits (HostCall)

| Builtin | Runtime | Notes |
|---------|---------|--------|
| `py_call` | `python3` | `module`, `attr`, `args_json` → JSON |
| `js_eval` | `node` | expression → JSON |
| `deno_eval` | `deno` | expression → JSON |
| `sh_eval` | `bash` | script → stdout JSON string |
| `lua_eval` | `lua` | code → stdout |
| `perl_eval` | `perl` | `-e` → stdout |
| `html_eval` | CPython `html.parser` | parse modes — not a browser |
| `css_eval` | Python parse | rules/selectors — not layout |
| `html_write` / `css_write` | fs | path + body → TAINTED path |
| `browser_eval` | Firefox (headless) | full page JS — [adr/0008](adr/0008-browser-eval.md) |
| `c_eval` | `cc` | C source string → TAINTED stdout |
| `asm_eval` | `cc`/GAS | asm body → TAINTED |
| `sql_eval` | `sqlite3` | SQL kit (not Zap) — F-PL-15 |
| `pg_eval` | `psql` | Postgres kit — F-PL-18 |

**C/asm like Python:** you supply source *strings from Lyn*; real `cc` runs; customs match `py_call`. That is **not** “Lyn transpiles to C.”

```lyn
c:=c_eval("printf(\"%d\",2+2);")    // TAINTED
a:=asm_eval("mov $7, %rax")         // TAINTED
j:=py_call("json","loads","[\"7\"]")
assert(is_foreign(j))
assert(epi_unwrap(verify_gate(j))=="7")
```

## Frameworks & ML

| Surface | Role |
|---------|------|
| `af_dag_write` / React / Django helpers | Emit foreign project scraps — [POLYGLOT_GAPS.md](POLYGLOT_GAPS.md) |
| `lyn ml-polyglot` | Real ML libs via polyglot — not “sim tensors = PyTorch” ([adr/0006](adr/0006-stats-ml-kits.md)) |
| `lyn pkg add pip:…` / `npm:…` | Capped package installs for kits |

## Ingest

`lyn port <file.py|.rs|.cpp>` → `lyn_ir` envelope + effect / privacy / `@fuel` proposals — [PORT_WRAP.md](PORT_WRAP.md) · [PORT_CPP.md](PORT_CPP.md).

## Customs

Foreign values enter as **TAINTED**. Admit with `verify_gate` / `boundary_admit` ([EPISTEMIC.md](EPISTEMIC.md) · [BOUNDARY.md](BOUNDARY.md)). Caps: time/mem/`run_capped` / Wasm limits where applicable.

Evidence: `crates/lyn/src/polyglot.rs` · `corpus/polyglot*.lyn` · `lyn kits`.
