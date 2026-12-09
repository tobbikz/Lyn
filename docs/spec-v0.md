# Spec v0 (MVP)

Surface canónica para agentes: **dense** — ver [DENSE_SYNTAX.md](DENSE_SYNTAX.md). Verbose (`module`/`fn`/`let`/…) sigue parseando como alias.

## Programa (dense)

```
m <name>
f <name>(<args>)><type>/<effects>{<stmts>}
```

Efectos: `io`, `quantum`, `fs`, `net`, `async`, `tui`, `rea` (lista dense: `/io,async`; alias: `! io, async`). Sin `/…` = pura.

Async: `spawn f(args)` → `Task[T]`; `await expr` unwrappea (requiere `! async`).
Generics: `fn id[T](x: T) -> T`, `record Box[T] { value: T }`, args `id[Int](1)` o inferencia.
Paquetes: `lyn.toml` `[deps]` + `[registry] url = …` (o `LYN_REGISTRY`) + `lync --vendor` → `lyn.lock`.
Layout registry: `{url}/{name}/{version}/` (file/path) o HTTPS con `files.json` / `{name}.lyn`.

Option/Result: `Some(x)`, `None[T]()`, `Ok(x)`, `Err(e)`; match `Some(n)` / `Point { x: 1, y: yy }`.
Errores estables: `E100` lex … `E301` effect, `E302` undef fn, `E304` task/await, `E501` task runtime.

## Tipos v0

`Unit` | `Str` | `Int` | `Float` / `F32`/`F16`/`BF16`/`I8`/`I4` (F-ML-02) | `Bool` | `Qubit` | `List[T]` | `Tensor[T]` / `Ten[T]` / `Ten[T;d…]` (F-ML-01/02) | `Map[K,V]` (keys `Str` en runtime) | `Json` | records (`record Point { … }` → tipo `Point`)  
Vacío: `([]: List[Int])`. `spawn foo()` es soft-keyword (permite `fn spawn_pane`).

## Items v0

- `import math` — carga `math.lyn` (califica `math.fn` / `math.Record`)
- `record Name { field: Type, … }`
- `fn …`

## Statements v0 / v1

- `let <name> = <expr>`
- `<name> = <expr>` (assign a local existente)
- `if <expr> { ... } else { ... }` (`else` opcional)
- `while <expr> { ... }`
- `for <name> in <list> { ... }` (v1; `range(a,b)` → `List[Int]` half-open)
- `return <expr>` (v1; early return)
- `match <expr> { <pat> => { ... } … }` (pats: int/bool/str/`_`; record lits usan NombreCapitalizado)
- `expr` (expresión suelta; p.ej. llamada)

## Expressions v0 / v1

- literales: `"..."`, enteros, `true`/`false`
- `name` (local, o fn como valor `Fn[…]`)
- `name(args...)` / valor-callable `(expr)(args)` (v1)
- `|params| expr` closures (v1; capturan env)
- `expr?` unwrap `Result` o early-return `Err` (v1; fn ret `Result`)
- aritmética: `+ - * /` (Int)
- **Semántica de `Int` (#31)**: entero con signo de 64 bits (`i64`) y **checked** — `+ - * /` y `%` que excedan el rango lanzan el error runtime limpio `E513: integer overflow` (sin wrap silencioso); paridad en `--run`, `--vm` y `--native`. Wrap explícito opt-in: `wrapping_add` / `wrapping_sub` / `wrapping_mul` (`(Int, Int) -> Int`, puros). `Float` = `f64` (IEEE-754, sin error de overflow).
- **Recursión (#30)**: el intérprete tree-walk guarda la profundidad con un tope por defecto de **1024** frames de usuario → `E506: recursion limit … exceeded` limpio (nunca un `stack overflow` nativo). Subí el tope por programa con `recursion_limit(n)`; la ejecución corre en un hilo con stack de 1 GiB (headroom práctico ~10k frames). `recursion_limit_get()` devuelve el límite efectivo; `recursion_limit_clear()` restaura el default.
- comparación: `== != < <= > >=`

## Stdlib (builtins)

| Nombre | Tipo | Efecto | Nota |
|--------|------|--------|------|
| `print` | `Str -> Unit` | `io` | log / línea |
| `assert` | `Bool -> Unit` | `io` | |
| `page_title` | `Str -> Unit` | `io` | UI Lyn (web: `document.title`) |
| `heading` | `Str -> Unit` | `io` | UI Lyn (web: `<h1>`) |
| `text` | `Str -> Unit` | `io` | UI Lyn (web: `<p>`) |
| `set_bg` / `set_fg` / `set_accent` | `Str -> Unit` | `io` | estilo Lyn (web: CSS variables) |
| `qalloc` | `() -> Qubit` | `quantum` | sim CPU (`--run` only) |
| `h` / `x` | `Qubit -> Unit` | `quantum` | gates 1-qubit |
| `measure` | `Qubit -> Int` | `quantum` | colapso determinista en sim |
| `button` / `on_click` | `Str -> Unit` | `io` | UI click (web: DOM; run: log) |
| `read_file` / `write_file` | paths `Str` | `fs` | filesystem (`--run`) |
| `http_get` | `Str -> Str` | `net` | `http://` o `https://` (ureq/TLS) |
| `sleep_ms` | `Int -> Unit` | `async` | sleep host (clamp 60s) |
| `range` | `Int, Int -> List[Int]` | — | half-open `[start, end)` (v1) |
| `map_new` / `map_set` / `map_get` / `map_has` / `map_keys` | Map[Str,V] (see note) | — | Wave 2 — persistent maps; `map_get`→Option[V] |
| `abs` / `min` / `max` / `clamp` | Int | — | Wave 2 |
| `list_sum` / `list_rev` / `list_map` / `list_filter` | List + Fn | — | Wave 2 |
| `json_parse` / `json_stringify` | Str ↔ Json | — | Wave 2 |
| `join` / `join_all` | Task / List[Task] | `async` | Wave 3 |
| `timeout_ms` | Task, Int → Result | `async` | Wave 3 |
| `chan_new` / `chan_send` / `chan_recv` / `chan_try_recv` | Chan[T] | `async` | Wave 3 |
| `select_ms` / `select2_ms` | timed / 2-chan poll | `async` | Wave 3 |
| `enum` / variants | ADT + match | — | Wave 4 |
| `Type.method` / `obj.m()` | métodos + `Self` | — | Wave 4 |
| `pub` | visibilidad en import | — | Wave 4 |
| `tui_open` / `tui_clear` / `tui_put` / `tui_present` / … | framebuffer | `tui` | TUI MVP + games escape hatch |
| `tui_theme` / `tui_masthead` / `tui_tabs` / `tui_list_row` / `tui_footer` / `tui_modal` / … | Lyn TUI kit | `tui` | themed chrome (see `docs/TUI.md`) |
| `tui_poll_key` / `tui_push_key` | Option[Str] | `tui` | input + test inject |
| `now_ms` / `random_seed` / `random_int` | tiempo / RNG | `async` / `io` | games MVP |
| `rea_available` / `rea_analyze` | REA Evidence JSON | `rea` | host bridge |
| `str_format` | `Str, Str -> Str` | — | reemplaza `{0}` |
| `len` / `get` / `push` / `str_int` | listas / Int | — | poly |
| `str_len` / `str_concat` / `str_slice` | Str | — | unicode-aware len/slice |

### Map builtins — semantic real (#33)

- `map_new[V]()` — el type argument es el tipo de **valor**; las keys son fijas `Str` (`map_new[Int]()` → `Map[Str,Int]`).
- `map_get(m,k)` devuelve **`Option[V]`**, no `V` — desempaquetar con `match` (`Some(v)`/`None`).
- `map_has(m,k)` devuelve **`Bool`** — usar directo en `?map_has(m,k){…}:{…}`, sin comparar `==1`.
- `map_set(m,k,v)` / `map_remove` son **persistentes**: devuelven un map NUEVO y no tocan `m` — hay que reasignar: `m=map_set(m,k,v)`. Descartar el resultado es un footgun silencioso (misma regla que `push` en listas).

## Ejecución

- Tree-walk / VM / native JIT: **misma superficie** (datos, quantum, fs, net, UI)
- AOT (`--emit-obj`/`--build`): subset C runtime (sin heap lists/records/fs aún)
- Web: `lync --web` (UI + listas/records; sin fs/net/quantum)
- Format: `lync --fmt` · IR→fuente: `lync --from-ir`
- Agente: `lync --diagnose` / `lync --agent` (JSON + códigos E###)
- LSP: `lync --lsp`

## Ejemplo

Ver `examples/data.lyn`, `examples/ui_click.lyn`, `examples/fs_demo.lyn`. Corpus: `corpus/*.lyn`.

## IR

El AST se serializa a JSON (`Module`). Campos estables; no reordenar keys en dumps canónicos futuros.

**IR schema version (agente):** `lync --ir` emite el shape actual de `Module`/`Item`/`Expr` (serde `kind` tags). Cambios breaking → bump documentado aquí. Hot-patch puede **reemplazar o añadir** `fn` en un `Program` VM en vivo.
