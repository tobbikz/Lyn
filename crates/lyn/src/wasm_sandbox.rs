//! F-TL-22 — Wasm guest with memory-page + fuel caps (Lyn runtime stays up).

use crate::error::{Error, Result};

/// Caps for a Wasm guest.
#[derive(Debug, Clone, Copy)]
pub struct WasmLimits {
    /// Max linear-memory pages (64 KiB each).
    pub max_pages: u32,
    /// Max opcode steps before E526.
    pub fuel: u64,
}

impl Default for WasmLimits {
    fn default() -> Self {
        Self {
            max_pages: 16, // 1 MiB
            fuel: 10_000,
        }
    }
}

/// Inspect Wasm binary: magic + declared memory initial pages (0 if none).
pub fn wasm_memory_pages(module: &[u8]) -> Result<u32> {
    if module.len() < 8 || &module[0..4] != b"\0asm" {
        return Err(Error::Runtime {
            message: "E525: wasm sandbox — bad magic / not a Wasm module".into(),
        });
    }
    let mut i = 8usize;
    let mut pages = 0u32;
    while i < module.len() {
        let id = module[i];
        i += 1;
        let (size, ni) = read_uleb(module, i)?;
        i = ni;
        let end = i + size as usize;
        if end > module.len() {
            return Err(Error::Runtime {
                message: "E525: wasm sandbox — truncated section".into(),
            });
        }
        if id == 5 {
            // memory section
            let mut j = i;
            let (count, nj) = read_uleb(module, j)?;
            j = nj;
            for _ in 0..count {
                if j >= end {
                    break;
                }
                let flags = module[j];
                j += 1;
                let (min, nj) = read_uleb(module, j)?;
                j = nj;
                pages = pages.max(min as u32);
                if flags & 1 != 0 {
                    let (max, nj) = read_uleb(module, j)?;
                    j = nj;
                    pages = pages.max(max as u32);
                }
            }
        }
        i = end;
    }
    Ok(pages)
}

/// Enforce page cap; then run exported `add(i32,i32)->i32` if present (tiny subset).
pub fn run_wasm_i32_add(module: &[u8], a: i32, b: i32, limits: WasmLimits) -> Result<i32> {
    if limits.max_pages == 0 {
        return Err(Error::Runtime {
            message: "E524: wasm sandbox max_pages must be > 0".into(),
        });
    }
    let pages = wasm_memory_pages(module)?;
    if pages > limits.max_pages {
        return Err(Error::Runtime {
            message: format!(
                "E524: wasm sandbox memory {pages} pages > cap {}",
                limits.max_pages
            ),
        });
    }
    let body = find_add_body(module)?;
    interpret_i32_binop(body, a, b, limits.fuel)
}

fn find_add_body(module: &[u8]) -> Result<&[u8]> {
    // Walk exports for name "add" / func idx; then code section body for that idx.
    if module.len() < 8 || &module[0..4] != b"\0asm" {
        return Err(Error::Runtime {
            message: "E525: wasm sandbox — bad magic".into(),
        });
    }
    let mut i = 8usize;
    let mut add_idx: Option<u32> = None;
    let mut code_bodies: Vec<&[u8]> = Vec::new();
    while i < module.len() {
        let id = module[i];
        i += 1;
        let (size, ni) = read_uleb(module, i)?;
        i = ni;
        let end = i + size as usize;
        if end > module.len() {
            return Err(Error::Runtime {
                message: "E525: wasm sandbox — truncated section".into(),
            });
        }
        match id {
            7 => {
                // exports
                let mut j = i;
                let (count, nj) = read_uleb(module, j)?;
                j = nj;
                for _ in 0..count {
                    let (nlen, nj) = read_uleb(module, j)?;
                    j = nj;
                    let name = &module[j..j + nlen as usize];
                    j += nlen as usize;
                    let kind = module[j];
                    j += 1;
                    let (idx, nj) = read_uleb(module, j)?;
                    j = nj;
                    if kind == 0 && name == b"add" {
                        add_idx = Some(idx as u32);
                    }
                }
            }
            10 => {
                let mut j = i;
                let (count, nj) = read_uleb(module, j)?;
                j = nj;
                for _ in 0..count {
                    let (blen, nj) = read_uleb(module, j)?;
                    j = nj;
                    let body = &module[j..j + blen as usize];
                    code_bodies.push(body);
                    j += blen as usize;
                }
            }
            _ => {}
        }
        i = end;
    }
    let idx = add_idx.ok_or_else(|| Error::Runtime {
        message: "E525: wasm sandbox — export `add` not found".into(),
    })?;
    code_bodies.get(idx as usize).copied().ok_or_else(|| Error::Runtime {
        message: format!("E525: wasm sandbox — missing code for func {idx}"),
    })
}

fn interpret_i32_binop(body: &[u8], a: i32, b: i32, fuel: u64) -> Result<i32> {
    // body: local count (uleb) + locals decls, then ops
    let mut i = 0usize;
    let (local_groups, ni) = read_uleb(body, i)?;
    i = ni;
    for _ in 0..local_groups {
        let (_n, ni) = read_uleb(body, i)?;
        i = ni;
        i += 1; // valtype
        if i > body.len() {
            return Err(Error::Runtime {
                message: "E525: wasm sandbox — bad locals".into(),
            });
        }
    }
    let locals = [a, b];
    let mut stack: Vec<i32> = Vec::new();
    let mut steps = 0u64;
    while i < body.len() {
        steps += 1;
        if steps > fuel {
            return Err(Error::Runtime {
                message: format!("E526: wasm sandbox fuel exhausted after {fuel} steps"),
            });
        }
        let op = body[i];
        i += 1;
        match op {
            0x0b => break, // end
            0x20 => {
                // local.get
                let (idx, ni) = read_uleb(body, i)?;
                i = ni;
                let v = *locals.get(idx as usize).ok_or_else(|| Error::Runtime {
                    message: "E525: wasm sandbox — local.get OOB".into(),
                })?;
                stack.push(v);
            }
            0x41 => {
                // i32.const
                let (v, ni) = read_sleb_i32(body, i)?;
                i = ni;
                stack.push(v);
            }
            0x6a => {
                // i32.add
                let y = stack.pop().ok_or_else(|| Error::Runtime {
                    message: "E525: wasm sandbox — stack underflow".into(),
                })?;
                let x = stack.pop().ok_or_else(|| Error::Runtime {
                    message: "E525: wasm sandbox — stack underflow".into(),
                })?;
                stack.push(x.wrapping_add(y));
            }
            other => {
                return Err(Error::Runtime {
                    message: format!("E525: wasm sandbox — unsupported opcode 0x{other:02x}"),
                });
            }
        }
    }
    stack.pop().ok_or_else(|| Error::Runtime {
        message: "E525: wasm sandbox — empty result stack".into(),
    })
}

fn read_uleb(buf: &[u8], mut i: usize) -> Result<(u64, usize)> {
    let mut result = 0u64;
    let mut shift = 0u32;
    loop {
        if i >= buf.len() {
            return Err(Error::Runtime {
                message: "E525: wasm sandbox — truncated uleb".into(),
            });
        }
        let b = buf[i];
        i += 1;
        result |= u64::from(b & 0x7f) << shift;
        if b & 0x80 == 0 {
            return Ok((result, i));
        }
        shift += 7;
        if shift > 63 {
            return Err(Error::Runtime {
                message: "E525: wasm sandbox — uleb overflow".into(),
            });
        }
    }
}

fn read_sleb_i32(buf: &[u8], mut i: usize) -> Result<(i32, usize)> {
    let mut result = 0i32;
    let mut shift = 0u32;
    loop {
        if i >= buf.len() {
            return Err(Error::Runtime {
                message: "E525: wasm sandbox — truncated sleb".into(),
            });
        }
        let b = buf[i];
        i += 1;
        result |= i32::from(b & 0x7f) << shift;
        shift += 7;
        if b & 0x80 == 0 {
            if shift < 32 && (b & 0x40) != 0 {
                result |= !0 << shift;
            }
            return Ok((result, i));
        }
        if shift >= 32 {
            return Err(Error::Runtime {
                message: "E525: wasm sandbox — sleb overflow".into(),
            });
        }
    }
}

/// JSON smoke for CLI: load path, run add(2,3) under default caps.
pub fn smoke_wasm_add_file(path: &std::path::Path) -> Result<String> {
    let bytes = std::fs::read(path).map_err(|e| Error::Runtime {
        message: format!("E525: wasm read {}: {e}", path.display()),
    })?;
    let pages = wasm_memory_pages(&bytes)?;
    let sum = run_wasm_i32_add(&bytes, 2, 3, WasmLimits::default())?;
    Ok(serde_json::to_string_pretty(&serde_json::json!({
        "path": path.display().to_string(),
        "memory_pages": pages,
        "max_pages_cap": WasmLimits::default().max_pages,
        "add_2_3": sum,
        "ok": sum == 5,
    }))
    .expect("serialize"))
}

#[cfg(test)]
mod tests {
    use super::*;
    use std::path::PathBuf;

    fn fixture() -> PathBuf {
        PathBuf::from(env!("CARGO_MANIFEST_DIR")).join("../../corpus/wasm/add.wasm")
    }

    #[test]
    fn add_wasm_under_page_cap() {
        let bytes = std::fs::read(fixture()).expect("read wasm");
        assert_eq!(wasm_memory_pages(&bytes).unwrap(), 1);
        let v = run_wasm_i32_add(&bytes, 40, 2, WasmLimits::default()).unwrap();
        assert_eq!(v, 42);
    }

    #[test]
    fn rejects_zero_page_cap() {
        let bytes = std::fs::read(fixture()).expect("read wasm");
        let err = run_wasm_i32_add(
            &bytes,
            1,
            1,
            WasmLimits {
                max_pages: 0,
                fuel: 100,
            },
        )
        .unwrap_err();
        assert!(err.to_string().contains("E524"), "{err}");
    }

    #[test]
    fn rejects_when_pages_exceed_cap() {
        let bytes = std::fs::read(fixture()).expect("read wasm");
        let mut big = bytes.clone();
        let pos = big
            .windows(5)
            .position(|w| w == [0x05, 0x03, 0x01, 0x00, 0x01])
            .expect("memory section pattern");
        big[pos + 4] = 100;
        let err = run_wasm_i32_add(
            &big,
            1,
            1,
            WasmLimits {
                max_pages: 16,
                fuel: 100,
            },
        )
        .unwrap_err();
        assert!(err.to_string().contains("E524"), "{err}");
    }
}
