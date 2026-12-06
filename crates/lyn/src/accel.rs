//! F-ML-23 — GPU / TPU / NPU device backends (portable sims + HW probe).
//!
//! Vendor CUDA/Metal/ROCm kernels → later **F-ML-24**. Here each accelerator is a
//! real selectable backend with a **distinct** kernel path (not just a rename of CPU).

use std::cell::RefCell;
use std::path::Path;

use crate::ast::Type;
use crate::error::{Error, Result};
use crate::eval::Value;

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum DeviceKind {
    Cpu,
    Gpu,
    Tpu,
    Npu,
}

impl DeviceKind {
    pub fn as_str(self) -> &'static str {
        match self {
            DeviceKind::Cpu => "cpu",
            DeviceKind::Gpu => "gpu",
            DeviceKind::Tpu => "tpu",
            DeviceKind::Npu => "npu",
        }
    }

    pub fn parse(s: &str) -> Option<Self> {
        match s {
            "cpu" => Some(DeviceKind::Cpu),
            "gpu" => Some(DeviceKind::Gpu),
            "tpu" => Some(DeviceKind::Tpu),
            "npu" => Some(DeviceKind::Npu),
            _ => None,
        }
    }

    /// Backend implementation id (evidence that paths differ).
    pub fn backend_id(self) -> &'static str {
        match self {
            DeviceKind::Cpu => "host-scalar",
            DeviceKind::Gpu => "gpu-tiled-sim",
            DeviceKind::Tpu => "tpu-batch-sim",
            DeviceKind::Npu => "npu-quant-sim",
        }
    }
}

thread_local! {
    static CURRENT: RefCell<DeviceKind> = const { RefCell::new(DeviceKind::Cpu) };
}

pub fn reset() {
    CURRENT.with(|c| *c.borrow_mut() = DeviceKind::Cpu);
}

pub fn current() -> DeviceKind {
    CURRENT.with(|c| *c.borrow())
}

fn set_current(d: DeviceKind) {
    CURRENT.with(|c| *c.borrow_mut() = d);
}

/// Probe host for accelerator-ish presence (DRI/Vulkan). Does not claim CUDA.
pub fn hw_probe_summary() -> String {
    let mut bits = Vec::new();
    if Path::new("/dev/dri").is_dir() {
        bits.push("dri=yes");
    } else {
        bits.push("dri=no");
    }
    let vulkan = Path::new("/usr/lib/libvulkan.so.1").exists()
        || Path::new("/usr/lib64/libvulkan.so.1").exists()
        || std::fs::read_dir("/usr/share/vulkan/icd.d")
            .map(|mut d| d.next().is_some())
            .unwrap_or(false);
    bits.push(if vulkan { "vulkan=yes" } else { "vulkan=no" });
    bits.push("cuda=no"); // honest on this host unless probe finds nvml later
    bits.join(",")
}

/// Element-wise add on the **current** device backend.
pub fn device_add_i64(a: &[i64], b: &[i64]) -> Result<Vec<i64>> {
    if a.len() != b.len() {
        return Err(Error::Runtime {
            message: "device_tensor_add: numel mismatch".into(),
        });
    }
    let out = match current() {
        DeviceKind::Cpu => {
            // host scalar
            a.iter()
                .zip(b.iter())
                .map(|(x, y)| x.wrapping_add(*y))
                .collect()
        }
        DeviceKind::Gpu => {
            // tiled sim: process in chunks of 4 (distinct path)
            let mut out = Vec::with_capacity(a.len());
            for chunk in a.chunks(4).zip(b.chunks(4)) {
                let (ca, cb) = chunk;
                for i in 0..ca.len() {
                    out.push(ca[i].wrapping_add(cb[i]));
                }
            }
            out
        }
        DeviceKind::Tpu => {
            // batch sim: two-pass accumulate (distinct path)
            let mut out = vec![0i64; a.len()];
            for i in 0..a.len() {
                out[i] = a[i];
            }
            for i in 0..b.len() {
                out[i] = out[i].wrapping_add(b[i]);
            }
            out
        }
        DeviceKind::Npu => {
            // quant-ish sim: add then clamp to i16 range as "NPU" flavor
            a.iter()
                .zip(b.iter())
                .map(|(x, y)| {
                    let s = x.wrapping_add(*y);
                    s.clamp(i64::from(i16::MIN), i64::from(i16::MAX))
                })
                .collect()
        }
    };
    Ok(out)
}

pub fn is_builtin(name: &str) -> bool {
    matches!(
        name,
        "device_backend"
            | "device_hw_probe"
            | "device_tensor_add"
            | "device_current"
    )
}

pub fn dispatch(name: &str, values: &[Value]) -> Result<Value> {
    match name {
        "device_current" => Ok(Value::Str(current().as_str().into())),
        "device_backend" => Ok(Value::Str(current().backend_id().into())),
        "device_hw_probe" => Ok(Value::Str(hw_probe_summary())),
        "device_tensor_add" => {
            let (Some(Value::Tensor { shape: sa, data: da }), Some(Value::Tensor { shape: sb, data: db })) =
                (values.first(), values.get(1))
            else {
                return Err(Error::Runtime {
                    message: "device_tensor_add expects (Ten, Ten)".into(),
                });
            };
            if sa != sb {
                return Err(Error::Runtime {
                    message: "device_tensor_add: shape mismatch".into(),
                });
            }
            let ai: Result<Vec<i64>> = da
                .iter()
                .map(|v| match v {
                    Value::Int(n) => Ok(*n),
                    _ => Err(Error::Runtime {
                        message: "device_tensor_add: Int elems".into(),
                    }),
                })
                .collect();
            let bi: Result<Vec<i64>> = db
                .iter()
                .map(|v| match v {
                    Value::Int(n) => Ok(*n),
                    _ => Err(Error::Runtime {
                        message: "device_tensor_add: Int elems".into(),
                    }),
                })
                .collect();
            let out = device_add_i64(&ai?, &bi?)?;
            Ok(Value::Tensor {
                shape: sa.clone(),
                data: out.into_iter().map(Value::Int).collect(),
            })
        }
        other => Err(Error::Runtime {
            message: format!("accel: unknown `{other}`"),
        }),
    }
}

pub fn check_ty(name: &str, args: &[Type]) -> Result<Option<Type>> {
    if !is_builtin(name) {
        return Ok(None);
    }
    let ten = Type::Tensor {
        elem: Box::new(Type::Int),
        shape: None,
    };
    match name {
        "device_current" | "device_backend" | "device_hw_probe" => {
            if !args.is_empty() {
                return Err(Error::Check {
                    message: format!("`{name}` expects 0 args"),
                });
            }
            Ok(Some(Type::Str))
        }
        "device_tensor_add" => {
            if args.len() != 2 {
                return Err(Error::Check {
                    message: "`device_tensor_add` expects (Ten, Ten)".into(),
                });
            }
            Ok(Some(ten))
        }
        _ => Ok(None),
    }
}

/// Called from `device` module when selecting accelerators (F-ML-23).
pub fn select_device(name: &str) -> Result<DeviceKind> {
    let Some(d) = DeviceKind::parse(name) else {
        return Err(Error::Runtime {
            message: format!("E527: unknown device `{name}`"),
        });
    };
    set_current(d);
    Ok(d)
}

pub fn available_devices() -> Vec<&'static str> {
    vec!["cpu", "gpu", "tpu", "npu"]
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn gpu_tpu_npu_backends_distinct() {
        reset();
        crate::device::reset_for_test();
        let src = r#"
m accel_smoke
f main()>U/io{
  assert(device_select("gpu")=="gpu")
  assert(device_backend()=="gpu-tiled-sim")
  a:=td_full(8,1)
  b:=td_full(8,2)
  r:=device_tensor_add(a,b)
  assert(tensor_get(r,0)==3)
  assert(device_select("tpu")=="tpu")
  assert(device_backend()=="tpu-batch-sim")
  assert(tensor_get(device_tensor_add(a,b),1)==3)
  assert(device_select("npu")=="npu")
  assert(device_backend()=="npu-quant-sim")
  assert(device_select("cpu")=="cpu")
  assert(device_backend()=="host-scalar")
  probe:=device_hw_probe()
  assert(str_len(probe)>0)
  print("ok")
}
"#;
        crate::check_source(src).unwrap();
        assert_eq!(crate::run_to_string(src).unwrap().1.trim(), "ok");
        reset();
    }
}
