# Crates removed (F-ASM-100)

No Rust crates remain. Lyn dogfood is **asm-only** sources under `runtime/` + `runtime/asm/`.

```bash
./scripts/build_lyn_c.sh
LYN_ROOT=$PWD ./target/debug/lyn --version
./scripts/asm_migration_inventory.sh   # rs=0 c=0 h=0
```
