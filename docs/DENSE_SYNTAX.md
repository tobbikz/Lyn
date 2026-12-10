# Dense surface (AI-author dialect)

Humans prompt; agents author/read/edit Lyn. Optimize for **token cost + parse determinism**, not human aesthetics. Ambiguous-to-humans is fine; **ambiguous-to-the-parser is not**. **Prefer compact** for new modules (see below).

AST + `lyn_ir` remain SSOT. This doc is the surface map. Verbose spellings still **parse** as aliases during cutover; **`--fmt` emits spaced dense** by default; **`--fmt --compact`** is the preferred author emit.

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

**Variant vs record literal (#32):** in `?l==Green{…}:{…}` the `Green` parses as an enum variant — a capitalized `Ident` immediately followed by `{` whose previous token is a comparison/logical operator (`== != < > <= >= &&`) yields the `{` to the enclosing dense-if / ternary / loop. Record literals parse in expression position after `=`, `(`, `,`, `[` or at statement start; the rare `x == Green{a:1}` comparison needs `x == (Green{a:1})`.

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

## Compact surface (preferred authoring)

**Prefer compact for new `.lyn`.** Soft item keywords glue with `/` instead of whitespace. `--fmt --compact` emits **navigable compact**: packed bodies (zero interior spaces; RHS parenthesized when needed so binders never fuse), **one top-level item per line** (`m/…`, each `i/…`, each `.f/…`). That keeps token density while restoring grep/outline granules.

Agent understand (issue #16): prefer `lyn outline <file>` and `lyn locate <fn> <file>` over ripgrep on mega-lines — locate returns a single packed fn, not the whole module.

| Spaced dense | Compact |
|--------------|---------|
| `m hello` | `m/hello` |
| `i app` | `i/app` |
| `f main()` | `f/main()` |
| `.f pane(p:I)` | `.f/pane(p:I)` |
| `r Point{x:I y:I}` | `r/Point{x:Iy:I}` |

```lyn
m/hello
.f/pane(p:I)>S{#p{0>"A"1>"B"_>"C"}}
f/main()>U/io{n:=0@n<3{n=(n+1)}?n==3{print("ok")}:{print("no")}print("a")print("b")}
```

Emit:

| Flag | Output |
|------|--------|
| `lyn --fmt <file>` | spaced dense (tooling default) |
| `lyn --fmt --compact <file>` | navigable compact (packed bodies, one item / line) |
| `lyn outline <file>` | symbol index with compact line numbers |
| `lyn locate <fn> <file>` | one packed fn source |

**Comments and `--fmt` (#451):** the formatter is AST-based and `//` comments are dropped at lex time, so they are **not preserved**. `lyn --fmt` prints `warning: N comments dropped` on stderr (stdout stays pipe-clean). Keep documentation in `lyn doc`-style header blocks or move it out of formatted files; do not expect rustfmt-style comment re-emission.

Do **not** split `mhello` in the lexer — compact always uses `/` (or a space) after soft keywords so binders stay unambiguous.

Corpus: `corpus/compact_pack.lyn`.

## Compat / cutover

- IR schema unchanged (`lyn_ir=1`) while AST shape unchanged.
- Spaced dense remains valid (coexistence); compact is the **preferred** author dialect for agents and new modules.
- Verbose parse aliases: see [DENSE_CUTOVER.md](DENSE_CUTOVER.md) (gate before removal).
