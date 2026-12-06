# Tensors (F-ML-01 / F-ML-02) — CPU first

First-class **`Ten[T]` / `Tensor[T]`** in the type system. Element type is static. Shape is **runtime** by default (`Ten[T]`); **F-ML-02** adds optional **static shape** `Ten[T;d0,d1,…]` and precision aliases. Storage remains IEEE-754 `f64` / `i64` in the CPU sim (precisions are type-level today).

## Type

| Dense | Verbose |
|-------|---------|
| `Ten[I]` | `Tensor[Int]` |
| `Ten[F]` / `Ten[F64]` | `Tensor[Float]` |
| `Ten[F32]` / `Ten[Fp32]` | FP32 |
| `Ten[F16]` / `Ten[Fp16]` | FP16 |
| `Ten[BF16]` / `Ten[Bf16]` | BF16 |
| `Ten[I8]` / `Ten[Int8]` | INT8 |
| `Ten[I4]` / `Ten[Int4]` | INT4 |
| `Ten[I;2,3]` | `Tensor[Int]` with static shape `[2,3]` |

Static vs dynamic: `Ten[T]` and `Ten[T;…]` with the same elem are assignable either way; two static shapes must agree (check uses `shapes_compatible`).

## Builtins (eval ≡ vm)

| Builtin | Type sketch |
|---------|-------------|
| `tensor(xs)` | `List[T] → Tensor[T]` (rank-1, dynamic shape) |
| `tensor_shape(t)` | `→ List[Int]` |
| `tensor_rank(t)` | `→ Int` |
| `tensor_numel(t)` | `→ Int` (flat length) |
| `tensor_get(t,i)` | flat index `→ T` |
| `tensor_reshape(t, shape)` | same numel → dynamic `Ten[T]` |
| `tensor_add(a,b)` | compatible shapes; numeric elems (I/F/F32/F16/BF16/I8/I4) |
| `len(t)` | also accepts Tensor (= numel) |

Corpus: `corpus/tensors.lyn`. Short prototype DSL: [TENSOR_DSL.md](TENSOR_DSL.md) (`td_*`, F-ML-10).
