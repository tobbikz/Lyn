# Multilevel IR (F-HF-20)

MLIR-shaped **layers** over `lyn_ir` (not full dialects yet):

1. **agent** — INTENT / module IR  
2. **tensor** — detected tensor/td/fuse ops + logic bridge flag  
3. **cpu** — eval/vm/native backends  

```bash
lyn layered-ir corpus/hello.lyn
cargo test -p lyn --lib layered_ir::
```

Evidence: `crates/lyn/src/layered_ir.rs`.
