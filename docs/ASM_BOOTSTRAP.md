# Asm frontend bootstrap (G6 / F-ASM-04)

Chicken/egg: today `lex`/`parse`/`check` live in Rust (`crates/lyn/src/{lex,parse,check}.rs`).
End state: those modules gone; frontend is asm/C (or Lyn self-host lowered to machine).

## Strategy

1. **Keep the Rust toolchain running** while a parallel C/asm frontend grows under `runtime/`.
2. **Subset first:** `examples/hello.lyn` only (module + fn + let + str + print).
3. **Lex → Parse → Check → lower** as separate WIP slices (no mega-PR).
4. When a slice matches Rust gold for the subset, **delete or `cfg` tombstone** the Rust path for that surface and add a removal ticket for the rest.
5. Widen the subset only after hello is fully off Rust frontend.

## Slice map

| Id | Frontend piece | Status |
|----|----------------|--------|
| **F-ASM-04** | Bootstrap doc + C lexer gold for `hello.lyn` | `live` |
| **F-ASM-09** | C/asm parse → AST (hello subset) | `live` |
| **F-ASM-10** | Check/types hello subset without Rust | `live` |
| **F-ASM-11** | Drive hello print without Rust | `live` |
| **F-ASM-07** | Kits / peel more Rust (next after hello C path) | `planned` ← next |

## Gold commands

```bash
./scripts/asm_lex_hello_smoke.sh
./scripts/asm_parse_hello_smoke.sh
```
