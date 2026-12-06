# Accelerator backends (F-ML-23)

Selectable devices beyond CPU. Each backend has a **distinct kernel path** (not a rename).

| Device | Backend id | Kernel flavor |
|--------|------------|---------------|
| `cpu` | `host-scalar` | element scalar add |
| `gpu` | `gpu-tiled-sim` | tiled chunks of 4 |
| `tpu` | `tpu-batch-sim` | two-pass batch add |
| `npu` | `npu-quant-sim` | add + i16 clamp |

```bash
cargo test -p lyn --lib accel::
lyn device-probe
```

| Fn | Role |
|----|------|
| `device_select("gpu"\|…)` | switch current device |
| `device_backend()` | implementation id |
| `device_tensor_add(a,b)` | add on **current** device |
| `device_hw_probe()` | host hints (`dri`/`vulkan`/`cuda`) |

Portable sims. Vendor ICD compute: [VENDOR.md](VENDOR.md) (**F-ML-24**).
