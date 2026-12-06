# Dense surface (AI-author dialect)

Humans prompt; agents author/read/edit Lyn. Optimize for **token cost + parse determinism**, not human aesthetics. Ambiguous-to-humans is fine; **ambiguous-to-the-parser is not**.

AST + `lyn_ir` remain SSOT. This doc is the surface map. Verbose spellings still **parse** as aliases during cutover; **`--fmt` / `--from-ir` emit dense**.

## Keyword map

| Role | Dense | Verbose alias |
|------|-------|---------------|
| module | `m` (soft) | `module` |
| fn / pub fn | `f` / `.f` (soft) | `fn` / `pub fn` |
| return type | `>` or `->` | `->` |
| effects | `/io,fs` | `! io, fs` |
| contracts | `@pre{e}@post{e}@fuel{N}` | same (F-AG-04) |
| bind | `n:=0` | `let n = 0` |
| assign | `n=1` | same |
| while | `@cond{…}` | `while` |
| if / else | `?cond{t}:{f}` | `if` / `else` |
| match / arm | `#e{ pat>{…} }` or `pat>expr` | `match` / `=>` |
| for / in | `%n~xs{…}` | `for` / `in` |
| return | `^expr` | `return` |
| record / enum | `r` / `e` (soft) | `record` / `enum` |
| import | `i` (soft) | `import` |

Soft letters stay idents in the lexer so binders like `%i~xs` work; they are item keywords only in item position.
| await | `~expr` | `await` |
| types | `U I S F B Q` (+ `F32 F16 BF16 I8 I4`) | `Unit Int Str Float Bool Qubit` (+ precisions) |
| List / Map / Tensor | `L[T]` / `M[K,V]` / `Ten[T]` / `Ten[T;2,3]` | `List` / `Map` / `Tensor` |
| Epistemic | `V[T]` / `Inf[T]` / `Tn[T]` | `Verified` / `Inferred`/`Assumed` / `Tainted` |
| Mem ref | `Mem[T]` / `@mem:hash` | content-addressed shareable memory |
| Fn type | `Fn[P…,Ret]` | same (`Fn[I,I]` = `(Int)->Int`) |

Else uses `:` **after** the then-block (not `|` — closures own `|`). Bind uses `:=` so `:` is free for types / else / ascribe by position.

Reserved single-letter types (`U I S F B Q L M`) are **not** type variables; use `T`, `A`, `X`, …

## Examples

```lyn
m hello
f main()>U/io{print("hello from lyn")}
```

```lyn
m control
f main()>U/io{
  n:=0
  @n<3{n=n+1}
  ?n==3{print("looped")}:{print("fail")}
}
```

```lyn
.f pane_label(p:I)>S{#p{0>"Explorer" 1>"Structure" _>"Pane"}}
```

## Token budget

Target: **~60–80%** fewer chars vs pre-dense corpus on the same AST. Measure with:

```bash
# after cutover, compare git history or scripts/dense_token_budget.sh
wc -c corpus/*.lyn
```

## Kit aliases (stdlib, not grammar)

| Long | Short | Layer |
|------|-------|-------|
| `tui_*` | `t_*` | **Lyn TUI kit** (always in core) |
| `db_tree_*` | `dt_*` | **Only if host registered** those names (Zap) |
| `sql_*` | `s_*` | **Only if host registered** those names (Zap) |

Rewrite happens only when the long name is in `builtins()` (`t_line` → `tui_line`). Thin Lyn without Zap → `s_run` / `dt_*` do **not** expand. See [HOST_KITS.md](HOST_KITS.md) + ADR 0004 / 0005.

## Ambiguity locks (parser)

| Pattern | Meaning |
|---------|---------|
| `?cond{then}:{else}` | dense **if** (statement) |
| `expr?` | postfix **Try** — only when `?` is **not** starting `?cond{` |
| `i foo` then `.f bar` | import path must **not** swallow `.f` / `.r` / `.e` |
| `n:=1` then `?(…)` | bind ends before dense if (Try must not eat the `?`) |

Corpus: `corpus/dense_edges.lyn`, `corpus/try_result.lyn`, `corpus/control.lyn`.

## Agent IR patch

`apply_fn_ir(envelope_json, fn_item_json)` replaces/appends one function in the module IR (see `agent.rs`) — no full-module rewrite.

## Matrix pack (zero-space surface)

Soft item keywords may glue with `/` instead of whitespace. Bodies may juxtapose statements with **no** spaces. Spaced dense (Zap today) still parses.

| Spaced dense | Matrix pack |
|--------------|-------------|
| `m hello` | `m/hello` |
| `i app` | `i/app` |
| `f main()` | `f/main()` |
| `.f pane(p:I)` | `.f/pane(p:I)` |
| `r Point{x:I y:I}` | `r/Point{x:I y:I}` or `r/Point{x:Iy:I}` |

```lyn
m/hello
.f/pane(p:I)>S{#p{0>"A"1>"B"_>"C"}}
f/main()>U/io{n:=0@n<3{n=(n+1)}?n==3{print("ok")}:{print("no")}print("a")print("b")}
```

Emit:

| Flag | Output |
|------|--------|
| `lyn --fmt <file>` | spaced dense (default) |
| `lyn --fmt --matrix <file>` | Matrix pack (`m/name`, packed bodies) |

Do **not** split `mhello` in the lexer — Matrix always uses `/` (or a space) after soft keywords so binders stay unambiguous.

Corpus: `corpus/matrix_pack.lyn`.

## Compat / cutover

- IR schema unchanged (`lyn_ir=1`) while AST shape unchanged.
- Zap apps may keep long kit names **and spaced dense**; Matrix is additive parse only.
- Verbose parse aliases: see [DENSE_CUTOVER.md](DENSE_CUTOVER.md) (gate before removal).
