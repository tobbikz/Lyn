# kernel

Hand-written Int64 primitives (the numeric core).

```text
kernel/
  x86_64/   i64_add.S  i64_sub.S  i64_mul.S  cmp.S  ovf.S
  aarch64/  (same names)
```

Build/smoke pick arch via `Lyn-vault/scripts/lyn_arch.sh` → `src/kernel/$arch/…`.
