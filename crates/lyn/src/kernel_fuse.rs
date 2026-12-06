//! F-ML-05 — middle-end style kernel fusion: N-tensor add in one loop.

use std::cell::Cell;

use crate::ast::Type;
use crate::error::{Error, Result};
use crate::eval::Value;

thread_local! {
    /// How many element-wise fused kernels ran (test evidence).
    static FUSED_KERNELS: Cell<u64> = const { Cell::new(0) };
}

pub fn reset() {
    FUSED_KERNELS.set(0);
}

pub fn fused_kernel_count() -> u64 {
    FUSED_KERNELS.get()
}

pub fn is_builtin(name: &str) -> bool {
    matches!(name, "tensor_fused_add" | "fuse_kernel_count")
}

pub fn dispatch(name: &str, values: &[Value]) -> Result<Value> {
    match name {
        "fuse_kernel_count" => Ok(Value::Int(fused_kernel_count() as i64)),
        "tensor_fused_add" => {
            let Some(Value::List(xs)) = values.first() else {
                return Err(Error::Runtime {
                    message: "tensor_fused_add expects List[Ten]".into(),
                });
            };
            if xs.is_empty() {
                return Err(Error::Runtime {
                    message: "tensor_fused_add: empty list".into(),
                });
            }
            let mut shape: Option<Vec<i64>> = None;
            let mut acc: Option<Vec<i64>> = None;
            for v in xs {
                let Value::Tensor {
                    shape: s,
                    data: d,
                } = v
                else {
                    return Err(Error::Runtime {
                        message: "tensor_fused_add: expected Tensor elems".into(),
                    });
                };
                match &shape {
                    None => shape = Some(s.clone()),
                    Some(prev) if prev != s => {
                        return Err(Error::Runtime {
                            message: "tensor_fused_add: shape mismatch".into(),
                        });
                    }
                    _ => {}
                }
                let ints: Result<Vec<i64>> = d
                    .iter()
                    .map(|e| match e {
                        Value::Int(n) => Ok(*n),
                        _ => Err(Error::Runtime {
                            message: "tensor_fused_add: Int elems only".into(),
                        }),
                    })
                    .collect();
                let ints = ints?;
                match &mut acc {
                    None => acc = Some(ints),
                    Some(a) => {
                        if a.len() != ints.len() {
                            return Err(Error::Runtime {
                                message: "tensor_fused_add: numel mismatch".into(),
                            });
                        }
                        for (x, y) in a.iter_mut().zip(ints.iter()) {
                            *x = x.wrapping_add(*y);
                        }
                    }
                }
            }
            FUSED_KERNELS.set(FUSED_KERNELS.get() + 1);
            let shape = shape.unwrap();
            let data = acc
                .unwrap()
                .into_iter()
                .map(Value::Int)
                .collect();
            Ok(Value::Tensor { shape, data })
        }
        other => Err(Error::Runtime {
            message: format!("kernel_fuse: unknown `{other}`"),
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
        "fuse_kernel_count" => {
            if !args.is_empty() {
                return Err(Error::Check {
                    message: "`fuse_kernel_count` expects 0 args".into(),
                });
            }
            Ok(Some(Type::Int))
        }
        "tensor_fused_add" => {
            if args.len() != 1 {
                return Err(Error::Check {
                    message: "`tensor_fused_add` expects List".into(),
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
    fn fuses_three_tensors_one_kernel() {
        reset();
        let src = r#"
m fuse_smoke
f main()>U/io{
  a:=td_full(3,1)
  b:=td_full(3,2)
  c:=td_full(3,3)
  r:=tensor_fused_add([a,b,c])
  assert(tensor_get(r,0)==6)
  assert(fuse_kernel_count()==1)
  print("ok")
}
"#;
        crate::check_source(src).unwrap();
        assert_eq!(crate::run_to_string(src).unwrap().1.trim(), "ok");
        reset();
    }
}
