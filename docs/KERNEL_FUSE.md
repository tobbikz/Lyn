# Kernel fusion (F-ML-05)

`tensor_fused_add([t0,t1,…])` — one element-wise loop over N same-shape tensors (vs N−1 pairwise `tensor_add`).

```bash
cargo test -p lyn --lib kernel_fuse::
```

Evidence: `fuse_kernel_count()` increments once per fused call · `crates/lyn/src/kernel_fuse.rs`.
