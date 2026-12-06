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
| `html_write` / `css_write` | fs | path + body | TAINTED path |

```bash
lyn polyglot
lyn kits
lyn ml-polyglot
```

**HTML/CSS:** `html_eval` / `css_eval` parsers; **full page JS** → `browser_eval` (Firefox headless, F-PL-05 live).

Deps: `geckodriver`, real Firefox (`/usr/lib/firefox/firefox`), `lyn pkg add pip:selenium`.

Evidence: `crates/lyn/src/polyglot.rs`.
