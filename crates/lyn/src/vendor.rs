//! F-ML-24 — vendor GPU drivers: Vulkan compute (real ICD) + CUDA/Metal/ROCm probes.

use std::path::Path;
use std::process::Command;

use crate::ast::Type;
use crate::error::{Error, Result};
use crate::eval::Value;

/// Probe summary for each vendor stack.
#[derive(Debug, Clone, serde::Serialize)]
pub struct VendorProbe {
    pub cuda: bool,
    pub metal: bool,
    pub rocm: bool,
    pub vulkan: bool,
    pub vulkan_detail: String,
    pub note: String,
}

pub fn probe() -> VendorProbe {
    let cuda = Path::new("/usr/lib/libcuda.so.1").exists()
        || Path::new("/usr/lib64/libcuda.so.1").exists()
        || Command::new("nvidia-smi")
            .arg("-L")
            .output()
            .map(|o| o.status.success())
            .unwrap_or(false);
    let metal = cfg!(target_os = "macos");
    let rocm = Path::new("/opt/rocm").exists()
        || Command::new("rocminfo")
            .output()
            .map(|o| o.status.success())
            .unwrap_or(false);
    let (vulkan, vulkan_detail) = probe_vulkan();
    VendorProbe {
        cuda,
        metal,
        rocm,
        vulkan,
        vulkan_detail,
        note: "F-ML-24: compute path uses Vulkan when ICD present; CUDA/Metal/ROCm probed"
            .into(),
    }
}

fn probe_vulkan() -> (bool, String) {
    let has_lib = Path::new("/usr/lib/libvulkan.so.1").exists()
        || Path::new("/usr/lib64/libvulkan.so.1").exists();
    let icd = std::fs::read_dir("/usr/share/vulkan/icd.d")
        .ok()
        .map(|d| {
            d.filter_map(|e| e.ok())
                .map(|e| e.file_name().to_string_lossy().into_owned())
                .collect::<Vec<_>>()
        })
        .unwrap_or_default();
    let ok = has_lib && !icd.is_empty();
    let detail = if icd.is_empty() {
        "no ICD".into()
    } else {
        format!("icd={}", icd.join("+"))
    };
    (ok, detail)
}

/// Real Vulkan compute via wgpu (RADV/ANV/etc. ICD). Adds two i32 buffers.
pub fn vulkan_compute_add(a: &[i32], b: &[i32]) -> Result<Vec<i32>> {
    if a.len() != b.len() {
        return Err(Error::Runtime {
            message: "E529: vendor compute length mismatch".into(),
        });
    }
    if a.is_empty() {
        return Ok(Vec::new());
    }
    pollster::block_on(vulkan_compute_add_async(a, b))
}

async fn vulkan_compute_add_async(a: &[i32], b: &[i32]) -> Result<Vec<i32>> {
    let instance = wgpu::Instance::default();
    let adapter = instance
        .request_adapter(&wgpu::RequestAdapterOptions {
            power_preference: wgpu::PowerPreference::HighPerformance,
            compatible_surface: None,
            force_fallback_adapter: false,
        })
        .await
        .ok_or_else(|| Error::Runtime {
            message: "E529: Vulkan adapter not available".into(),
        })?;
    let info = adapter.get_info();
    let (device, queue) = adapter
        .request_device(
            &wgpu::DeviceDescriptor {
                label: Some("lyn-vendor"),
                required_features: wgpu::Features::empty(),
                required_limits: wgpu::Limits::default(),
                memory_hints: Default::default(),
            },
            None,
        )
        .await
        .map_err(|e| Error::Runtime {
            message: format!("E529: Vulkan device: {e}"),
        })?;

    use wgpu::util::DeviceExt;

    let shader = device.create_shader_module(wgpu::ShaderModuleDescriptor {
        label: Some("add_i32"),
        source: wgpu::ShaderSource::Wgsl(std::borrow::Cow::Borrowed(
            r#"
struct Buf { data: array<i32> }
@group(0) @binding(0) var<storage, read> a: Buf;
@group(0) @binding(1) var<storage, read> b: Buf;
@group(0) @binding(2) var<storage, read_write> out: Buf;
@compute @workgroup_size(64)
fn main(@builtin(global_invocation_id) gid: vec3<u32>) {
  let i = gid.x;
  if (i >= arrayLength(&a.data)) { return; }
  out.data[i] = a.data[i] + b.data[i];
}
"#,
        )),
    });

    let n = a.len() as u64;
    let byte_len = (a.len() * std::mem::size_of::<i32>()) as u64;
    let usage = wgpu::BufferUsages::STORAGE | wgpu::BufferUsages::COPY_SRC;

    let buf_a = device.create_buffer_init(&wgpu::util::BufferInitDescriptor {
        label: Some("a"),
        contents: bytemuck::cast_slice(a),
        usage: usage | wgpu::BufferUsages::COPY_DST,
    });
    let buf_b = device.create_buffer_init(&wgpu::util::BufferInitDescriptor {
        label: Some("b"),
        contents: bytemuck::cast_slice(b),
        usage: usage | wgpu::BufferUsages::COPY_DST,
    });
    let buf_out = device.create_buffer(&wgpu::BufferDescriptor {
        label: Some("out"),
        size: byte_len,
        usage,
        mapped_at_creation: false,
    });
    let staging = device.create_buffer(&wgpu::BufferDescriptor {
        label: Some("staging"),
        size: byte_len,
        usage: wgpu::BufferUsages::MAP_READ | wgpu::BufferUsages::COPY_DST,
        mapped_at_creation: false,
    });

    let bgl = device.create_bind_group_layout(&wgpu::BindGroupLayoutDescriptor {
        label: None,
        entries: &[
            wgpu::BindGroupLayoutEntry {
                binding: 0,
                visibility: wgpu::ShaderStages::COMPUTE,
                ty: wgpu::BindingType::Buffer {
                    ty: wgpu::BufferBindingType::Storage { read_only: true },
                    has_dynamic_offset: false,
                    min_binding_size: None,
                },
                count: None,
            },
            wgpu::BindGroupLayoutEntry {
                binding: 1,
                visibility: wgpu::ShaderStages::COMPUTE,
                ty: wgpu::BindingType::Buffer {
                    ty: wgpu::BufferBindingType::Storage { read_only: true },
                    has_dynamic_offset: false,
                    min_binding_size: None,
                },
                count: None,
            },
            wgpu::BindGroupLayoutEntry {
                binding: 2,
                visibility: wgpu::ShaderStages::COMPUTE,
                ty: wgpu::BindingType::Buffer {
                    ty: wgpu::BufferBindingType::Storage { read_only: false },
                    has_dynamic_offset: false,
                    min_binding_size: None,
                },
                count: None,
            },
        ],
    });
    let bg = device.create_bind_group(&wgpu::BindGroupDescriptor {
        label: None,
        layout: &bgl,
        entries: &[
            wgpu::BindGroupEntry {
                binding: 0,
                resource: buf_a.as_entire_binding(),
            },
            wgpu::BindGroupEntry {
                binding: 1,
                resource: buf_b.as_entire_binding(),
            },
            wgpu::BindGroupEntry {
                binding: 2,
                resource: buf_out.as_entire_binding(),
            },
        ],
    });
    let pipeline_layout = device.create_pipeline_layout(&wgpu::PipelineLayoutDescriptor {
        label: None,
        bind_group_layouts: &[&bgl],
        push_constant_ranges: &[],
    });
    let pipeline = device.create_compute_pipeline(&wgpu::ComputePipelineDescriptor {
        label: Some("add"),
        layout: Some(&pipeline_layout),
        module: &shader,
        entry_point: Some("main"),
        compilation_options: Default::default(),
        cache: None,
    });

    let mut encoder = device.create_command_encoder(&wgpu::CommandEncoderDescriptor { label: None });
    {
        let mut pass = encoder.begin_compute_pass(&wgpu::ComputePassDescriptor {
            label: None,
            timestamp_writes: None,
        });
        pass.set_pipeline(&pipeline);
        pass.set_bind_group(0, &bg, &[]);
        let groups = n.div_ceil(64);
        pass.dispatch_workgroups(groups as u32, 1, 1);
    }
    encoder.copy_buffer_to_buffer(&buf_out, 0, &staging, 0, byte_len);
    queue.submit(Some(encoder.finish()));

    let slice = staging.slice(..);
    let (tx, rx) = std::sync::mpsc::channel();
    slice.map_async(wgpu::MapMode::Read, move |r| {
        let _ = tx.send(r);
    });
    device.poll(wgpu::Maintain::Wait);
    rx.recv()
        .map_err(|_| Error::Runtime {
            message: "E529: Vulkan map channel".into(),
        })?
        .map_err(|e| Error::Runtime {
            message: format!("E529: Vulkan map: {e}"),
        })?;
    let data = slice.get_mapped_range();
    let out: Vec<i32> = bytemuck::cast_slice(&data).to_vec();
    drop(data);
    staging.unmap();

    let _ = (info.name, info.backend); // keep adapter used
    Ok(out)
}

pub fn is_builtin(name: &str) -> bool {
    matches!(
        name,
        "vendor_probe" | "vendor_vulkan_ok" | "vendor_compute_add"
    )
}

pub fn dispatch(name: &str, values: &[Value]) -> Result<Value> {
    match name {
        "vendor_probe" => {
            let p = probe();
            Ok(Value::Str(
                serde_json::to_string(&p).unwrap_or_else(|_| "{}".into()),
            ))
        }
        "vendor_vulkan_ok" => Ok(Value::Bool(probe().vulkan)),
        "vendor_compute_add" => {
            let (Some(Value::Tensor { shape: sa, data: da }), Some(Value::Tensor { shape: sb, data: db })) =
                (values.first(), values.get(1))
            else {
                return Err(Error::Runtime {
                    message: "vendor_compute_add expects (Ten, Ten)".into(),
                });
            };
            if sa != sb {
                return Err(Error::Runtime {
                    message: "vendor_compute_add: shape mismatch".into(),
                });
            }
            if !probe().vulkan {
                return Err(Error::Runtime {
                    message: "E529: no Vulkan ICD for vendor compute".into(),
                });
            }
            let ai: Result<Vec<i32>> = da
                .iter()
                .map(|v| match v {
                    Value::Int(n) => Ok(*n as i32),
                    _ => Err(Error::Runtime {
                        message: "vendor_compute_add: Int elems".into(),
                    }),
                })
                .collect();
            let bi: Result<Vec<i32>> = db
                .iter()
                .map(|v| match v {
                    Value::Int(n) => Ok(*n as i32),
                    _ => Err(Error::Runtime {
                        message: "vendor_compute_add: Int elems".into(),
                    }),
                })
                .collect();
            let out = vulkan_compute_add(&ai?, &bi?)?;
            Ok(Value::Tensor {
                shape: sa.clone(),
                data: out.into_iter().map(|n| Value::Int(i64::from(n))).collect(),
            })
        }
        other => Err(Error::Runtime {
            message: format!("vendor: unknown `{other}`"),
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
        "vendor_probe" => {
            if !args.is_empty() {
                return Err(Error::Check {
                    message: "`vendor_probe` expects 0 args".into(),
                });
            }
            Ok(Some(Type::Str))
        }
        "vendor_vulkan_ok" => {
            if !args.is_empty() {
                return Err(Error::Check {
                    message: "`vendor_vulkan_ok` expects 0 args".into(),
                });
            }
            Ok(Some(Type::Bool))
        }
        "vendor_compute_add" => {
            if args.len() != 2 {
                return Err(Error::Check {
                    message: "`vendor_compute_add` expects (Ten, Ten)".into(),
                });
            }
            Ok(Some(ten))
        }
        _ => Ok(None),
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn probe_reports_vulkan_on_this_host() {
        let p = probe();
        // This workstation has radeon ICD — expect vulkan true.
        assert!(p.vulkan, "{p:?}");
        assert!(p.vulkan_detail.contains("radeon") || p.vulkan_detail.contains("icd="));
    }

    #[test]
    fn vulkan_compute_adds() {
        if !probe().vulkan {
            return;
        }
        let out = vulkan_compute_add(&[1, 2, 3, 4], &[10, 20, 30, 40]).expect("vk add");
        assert_eq!(out, vec![11, 22, 33, 44]);
    }

    #[test]
    fn lyn_vendor_compute_builtin() {
        if !probe().vulkan {
            return;
        }
        let src = r#"
m vendor_smoke
f main()>U/io{
  assert(vendor_vulkan_ok())
  a:=td_full(4,1)
  b:=td_full(4,2)
  r:=vendor_compute_add(a,b)
  assert(tensor_get(r,0)==3)
  print("ok")
}
"#;
        crate::check_source(src).unwrap();
        assert_eq!(crate::run_to_string(src).unwrap().1.trim(), "ok");
    }
}
