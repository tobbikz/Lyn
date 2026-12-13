# host

Glue between kernels and the hosted CLI / AOT.

| File | Role |
|------|------|
| `x86_64/abi.S` | Host ABI (`print`, …) |
| `x86_64/arith.S` | Int arith wrappers over `kernel/` |
| `x86_64/rt.S` | Thin AOT `main` → `lyn_main` |

Overflow smoke driver lives in `Lyn-vault/pack/host/` (not here).
