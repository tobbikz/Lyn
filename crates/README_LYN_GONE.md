# crates/lyn removed (F-ASM-99)

Language/toolchain Rust under `crates/lyn` is **gone**. Dogfood is **C+asm** only.

```bash
./scripts/build_lyn_c.sh          # → target/debug/lyn
./scripts/install_lyn_c.sh        # → ~/.local/bin/lyn (+ lyn-c)
LYN_ROOT=$PWD lyn --version
./scripts/asm_migration_inventory.sh   # gate: 0 .rs under crates/lyn
```

`crates/lyn-tui` stays (TUI **kit**, not toolchain — out of F-ASM-99).

See [docs/ASM_MIGRATION.md](../docs/ASM_MIGRATION.md).
