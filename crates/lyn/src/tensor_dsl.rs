//! F-ML-10 — short tensor DSL for fast arch prototypes (`td_*` over Ten).

use crate::ast::Type;
use crate::error::{Error, Result};
use crate::eval::Value;

pub fn is_builtin(name: &str) -> bool {
    matches!(
        name,
        "td_zeros" | "td_ones" | "td_arange" | "td_full" | "td_len"
    )
}

fn ten_i(shape: Vec<i64>, data: Vec<Value>) -> Value {
    Value::Tensor { shape, data }
}

pub fn dispatch(name: &str, values: &[Value]) -> Result<Value> {
    match name {
        "td_zeros" => {
            let Some(Value::Int(n)) = values.first() else {
                return Err(Error::Runtime {
                    message: "td_zeros expects Int length".into(),
                });
            };
            if *n < 0 {
                return Err(Error::Runtime {
                    message: "td_zeros: n < 0".into(),
                });
            }
            let data = vec![Value::Int(0); *n as usize];
            Ok(ten_i(vec![*n], data))
        }
        "td_ones" => {
            let Some(Value::Int(n)) = values.first() else {
                return Err(Error::Runtime {
                    message: "td_ones expects Int length".into(),
                });
            };
            if *n < 0 {
                return Err(Error::Runtime {
                    message: "td_ones: n < 0".into(),
                });
            }
            let data = vec![Value::Int(1); *n as usize];
            Ok(ten_i(vec![*n], data))
        }
        "td_arange" => {
            let Some(Value::Int(n)) = values.first() else {
                return Err(Error::Runtime {
                    message: "td_arange expects Int length".into(),
                });
            };
            if *n < 0 {
                return Err(Error::Runtime {
                    message: "td_arange: n < 0".into(),
                });
            }
            let data: Vec<Value> = (0..*n).map(Value::Int).collect();
            Ok(ten_i(vec![*n], data))
        }
        "td_full" => {
            let (Some(Value::Int(n)), Some(Value::Int(v))) = (values.first(), values.get(1)) else {
                return Err(Error::Runtime {
                    message: "td_full expects (Int, Int)".into(),
                });
            };
            if *n < 0 {
                return Err(Error::Runtime {
                    message: "td_full: n < 0".into(),
                });
            }
            let data = vec![Value::Int(*v); *n as usize];
            Ok(ten_i(vec![*n], data))
        }
        "td_len" => {
            let Some(Value::Tensor { data, .. }) = values.first() else {
                return Err(Error::Runtime {
                    message: "td_len expects Ten".into(),
                });
            };
            Ok(Value::Int(data.len() as i64))
        }
        other => Err(Error::Runtime {
            message: format!("tensor_dsl: unknown `{other}`"),
        }),
    }
}

pub fn check_ty(name: &str, args: &[Type]) -> Result<Option<Type>> {
    if !is_builtin(name) {
        return Ok(None);
    }
    let ten_i = Type::Tensor {
        elem: Box::new(Type::Int),
        shape: None,
    };
    match name {
        "td_zeros" | "td_ones" | "td_arange" => {
            if args.len() != 1 || args[0] != Type::Int {
                return Err(Error::Check {
                    message: format!("`{name}` expects Int"),
                });
            }
            Ok(Some(ten_i))
        }
        "td_full" => {
            if args.len() != 2 || args[0] != Type::Int || args[1] != Type::Int {
                return Err(Error::Check {
                    message: "`td_full` expects (Int, Int)".into(),
                });
            }
            Ok(Some(ten_i))
        }
        "td_len" => {
            if args.len() != 1 {
                return Err(Error::Check {
                    message: "`td_len` expects 1 arg".into(),
                });
            }
            Ok(Some(Type::Int))
        }
        _ => Ok(None),
    }
}

#[cfg(test)]
mod tests {
    #[test]
    fn td_surface_prototypes_fast() {
        let src = r#"
m td_smoke
f main()>U/io{
  z:=td_zeros(3)
  assert(td_len(z)==3)
  assert(tensor_get(z,0)==0)
  o:=td_ones(2)
  assert(tensor_get(o,1)==1)
  a:=td_arange(4)
  assert(tensor_get(a,3)==3)
  f:=td_full(2,9)
  assert(tensor_get(f,0)==9)
  s:=tensor_add(td_ones(3),td_arange(3))
  assert(tensor_get(s,2)==3)
  print("ok")
}
"#;
        crate::check_source(src).expect("check");
        let out = crate::run_to_string(src).expect("run").1;
        assert_eq!(out.trim(), "ok");
    }
}
