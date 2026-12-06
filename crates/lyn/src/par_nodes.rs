//! F-ML-06 — pipeline / data parallelism across local worker "nodes" (spawn).

use crate::ast::Type;
use crate::error::{Error, Result};
use crate::eval::Value;
use crate::task;

pub fn is_builtin(name: &str) -> bool {
    matches!(name, "par_sum" | "node_workers")
}

pub fn dispatch(name: &str, values: &[Value]) -> Result<Value> {
    match name {
        "node_workers" => Ok(Value::Int(2)), // logical local nodes
        "par_sum" => {
            let Some(Value::List(xs)) = values.first() else {
                return Err(Error::Runtime {
                    message: "par_sum expects List[Int]".into(),
                });
            };
            let mut ints = Vec::with_capacity(xs.len());
            for v in xs {
                let Value::Int(n) = v else {
                    return Err(Error::Runtime {
                        message: "par_sum: Int elems only".into(),
                    });
                };
                ints.push(*n);
            }
            if ints.is_empty() {
                return Ok(Value::Int(0));
            }
            let mid = ints.len() / 2;
            let left = ints[..mid].to_vec();
            let right = ints[mid..].to_vec();
            let id_l = task::spawn_work(move || {
                Ok((Value::Int(left.into_iter().sum()), Vec::new()))
            });
            let id_r = task::spawn_work(move || {
                Ok((Value::Int(right.into_iter().sum()), Vec::new()))
            });
            let (vals, _) = task::join_all(&[id_l, id_r])?;
            let mut total = 0i64;
            for v in vals {
                let Value::Int(n) = v else {
                    return Err(Error::Runtime {
                        message: "par_sum: worker non-Int".into(),
                    });
                };
                total = total.wrapping_add(n);
            }
            Ok(Value::Int(total))
        }
        other => Err(Error::Runtime {
            message: format!("par_nodes: unknown `{other}`"),
        }),
    }
}

pub fn check_ty(name: &str, args: &[Type]) -> Result<Option<Type>> {
    if !is_builtin(name) {
        return Ok(None);
    }
    match name {
        "node_workers" => {
            if !args.is_empty() {
                return Err(Error::Check {
                    message: "`node_workers` expects 0 args".into(),
                });
            }
            Ok(Some(Type::Int))
        }
        "par_sum" => {
            if args.len() != 1 {
                return Err(Error::Check {
                    message: "`par_sum` expects List[Int]".into(),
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
    fn parallel_sum_two_nodes() {
        let src = r#"
m par_smoke
f main()>U/io,async{
  assert(node_workers()==2)
  assert(par_sum([1,2,3,4])==10)
  print("ok")
}
"#;
        crate::check_source(src).unwrap();
        assert_eq!(crate::run_to_string(src).unwrap().1.trim(), "ok");
    }
}
