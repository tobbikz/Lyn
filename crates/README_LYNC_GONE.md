# crates/lync removed (F-ASM-13)

Dogfood CLI is **C+asm**: `runtime/lyn_cli_min.c`.

```bash
./scripts/build_lyn_c.sh          # → target/debug/lyn
./scripts/install_lyn_c.sh        # → ~/.local/bin/lyn (+ lyn-c)
LYN_ROOT=$PWD lyn --version
```

Language/runtime Rust under `crates/lyn` remains until **F-ASM-99** (0 `.rs`).
