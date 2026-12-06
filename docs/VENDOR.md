# Vendor GPU drivers (F-ML-24)

Real ICD-backed compute when present. On this stack: **Vulkan** via `wgpu` (RADV/ANV/…).

| Probe | Meaning |
|-------|---------|
| `vendor_probe()` | JSON: cuda / metal / rocm / vulkan + ICD detail |
| `vendor_vulkan_ok()` | Bool |
| `vendor_compute_add(a,b)` | WGSL compute shader on Vulkan adapter |

```bash
lyn vendor-probe
cargo test -p lyn --lib vendor::
```

**E529** if no usable vendor compute path. CUDA/Metal/ROCm are probed; compute kernel ships on Vulkan first (portable across AMD/Intel/NVIDIA ICDs).

Evidence: `crates/lyn/src/vendor.rs` · wgpu.
