# Polyglot surface (F-PL-01 + F-PL-03 + expand)

Lyn is the **native authoring syntax**. Rust HostCall kits invoke real runtimes. Results are **TAINTED** until `verify_gate`.

| Builtin | Runtime | Args | Result |
|---------|---------|------|--------|
| `py_call` | `python3` | `module`, `attr`, `args_json` | JSON |
| `js_eval` | `node` | expression | JSON |
| `deno_eval` | `deno` | expression | JSON |
| `sh_eval` | `bash` | script | JSON string stdout |
| `lua_eval` | `lua` | code | JSON string stdout |
| `perl_eval` | `perl` | code `-e` | JSON string stdout |
| `html_eval` | CPython `html.parser` | `html`, `mode`=`text\|tags\|summary` | JSON |
| `css_eval` | Python parse | `css`, `mode`=`rules\|selectors\|summary` | JSON |
| `browser_eval` | Firefox **or** Chromium | `html`, `js`, `engine`=`firefox\|chromium\|auto` | JSON |
| `c_eval` | `cc` | C source (auto-wraps `main` if missing) | JSON stdout |
| `asm_eval` | `cc`/GAS | asm (body → `lyn_asm_entry` or full `main`) | JSON stdout |
| `html_write` / `css_write` | fs | path + body | TAINTED path |

**C / asm like Python:** `c_eval` / `asm_eval` are the polyglot door — you write C or assembly *as strings from Lyn*, compile with real `cc`, get **TAINTED** results (same customs as `py_call`). That is **not** “Lyn transpiles to C”; for Lyn→machine listing see `--emit-asm` ([LOW_LEVEL.md](LOW_LEVEL.md)).

```bash
lyn polyglot
lyn kits
lyn ml-polyglot
lyn c-asm-polyglot          # F-PL-11 c_eval + asm_eval
lyn --run corpus/polyglot_c_asm.lyn
```

```lyn
c:=c_eval("printf(\"%d\",2+2);")           // → TAINTED "\"4\""
a:=asm_eval("mov $7, %rax")                // x86_64 AT&T → TAINTED "\"7\""
```

**HTML/CSS:** `html_eval` / `css_eval` parsers; **full page JS** → `browser_eval` (Firefox headless, F-PL-05 live).

Deps: `geckodriver`, real Firefox (`/usr/lib/firefox/firefox`), `lyn pkg add pip:selenium`.

Evidence: `crates/lyn/src/polyglot.rs`.
