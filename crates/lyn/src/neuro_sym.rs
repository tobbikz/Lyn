//! F-ML-09 — neuro-symbolic bridge: continuous tensor + discrete logic constraint.

use crate::ast::Type;
use crate::error::{Error, Result};
use crate::eval::Value;

pub fn is_builtin(name: &str) -> bool {
    matches!(name, "ns_ok" | "ns_and")
}

pub fn dispatch(name: &str, values: &[Value]) -> Result<Value> {
    match name {
        // ns_ok(ten, idx, expected) — continuous read ∧ symbolic equality
        "ns_ok" => {
            let (Some(Value::Tensor { data, .. }), Some(Value::Int(idx)), Some(Value::Int(exp))) =
                (values.first(), values.get(1), values.get(2))
            else {
                return Err(Error::Runtime {
                    message: "ns_ok expects (Ten, Int, Int)".into(),
                });
            };
            if *idx < 0 || *idx as usize >= data.len() {
                return Ok(Value::Bool(false));
            }
            let ok = matches!(&data[*idx as usize], Value::Int(n) if n == exp);
            Ok(Value::Bool(ok))
        }
        // ns_and(cont_bool, logic_bool) — bridge continuous verdict ∧ symbolic
        "ns_and" => {
            let (Some(Value::Bool(a)), Some(Value::Bool(b))) = (values.first(), values.get(1))
            else {
                return Err(Error::Runtime {
                    message: "ns_and expects (Bool, Bool)".into(),
                });
            };
            Ok(Value::Bool(*a && *b))
        }
        other => Err(Error::Runtime {
            message: format!("neuro_sym: unknown `{other}`"),
        }),
    }
}

pub fn check_ty(name: &str, args: &[Type]) -> Result<Option<Type>> {
    if !is_builtin(name) {
        return Ok(None);
    }
    match name {
        "ns_ok" => {
            if args.len() != 3 {
                return Err(Error::Check {
                    message: "`ns_ok` expects (Ten, Int, Int)".into(),
                });
            }
            Ok(Some(Type::Bool))
        }
        "ns_and" => {
            if args.len() != 2 || args[0] != Type::Bool || args[1] != Type::Bool {
                return Err(Error::Check {
                    message: "`ns_and` expects (Bool, Bool)".into(),
                });
            }
            Ok(Some(Type::Bool))
        }
        _ => Ok(None),
    }
}

#[cfg(test)]
mod tests {
    #[test]
    fn continuous_meets_symbolic() {
        let src = r#"
m ns_smoke
f main()>U/io{
  t:=td_arange(4)
  assert(ns_ok(t,2,2))
  assert(ns_ok(t,2,9)==false)
  logic:=true
  assert(ns_and(ns_ok(t,0,0),logic))
  print("ok")
}
"#;
        crate::check_source(src).unwrap();
        assert_eq!(crate::run_to_string(src).unwrap().1.trim(), "ok");
    }
}
