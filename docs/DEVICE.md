# Heterogeneous devices (F-ML-04 + F-ML-23)

One source → device target.

| Fn | Role |
|----|------|
| `device_default()` | `"cpu"` |
| `device_available()` | `["cpu","gpu","tpu","npu"]` |
| `device_select(name)` | switch backend (unknown → **E527**) |

Accelerator kernels + probe: [ACCEL.md](ACCEL.md) (F-ML-23). Vendor HW drivers: **F-ML-24**.
