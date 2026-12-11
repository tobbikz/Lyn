# front — language pipeline

**Usable bar:** spaced-dense → AST → check → eval (+ bytecode compile).

| Piece | Where |
|-------|--------|
| Lex / parse / check / eval / VM | `Lyn-vault/bootstrap/lyn.c` (SSOT while rebuilding) |
| Build | `$LYN_VAULT/scripts/build_lyn_fs.sh` → `target/debug/lyn` |
| Compile | `lyn --compile in.lyn -o out.lynb` then `lyn --vm out.lynb` |

Asm kernels/cli/host stay under `../kernel|cli|host`. This FE is the compiler/runtime for `.lyn` until the same logic lives fully in asm.
