# Autodiff (F-ML-03) — scalar first

Forward-mode **dual numbers** for scalar `Float` (and Int promoted) arithmetic. Surface APIs:

| Builtin | Meaning |
|---------|---------|
| `jvp(f, x, v)` | Forward JVP → `L[F]` = `[y, dy]` where `y = f(x)`, `dy = ⟨∇f(x), v⟩` |
| `grad(f, x)` | Scalar gradient `∂f/∂x` (JVP with seed `1.0`) |

`f` is a unary `Fn[F,F]` (named fn or closure). Supported through **tree-walk**: `+ - * /`, lets, `if`/`while`/`for` (control uses primal), returns.

## Honesty / gaps

- Storage: dual is a runtime `Value`, not a surface type.
- `grad` is the reverse-mode *API*; for scalar unary it equals forward JVP (true multi-arg VJP / tape later).
- Tensor AD, kernel fusion, and GPU: still planned (F-ML-01…05).

Corpus: `corpus/autodiff.lyn`.
