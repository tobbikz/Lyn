//! F-ML-04 + F-ML-23 — heterogeneous devices: CPU + GPU/TPU/NPU backends.

use crate::accel::{self, DeviceKind};
use crate::ast::Type;
use crate::error::{Error, Result};
use crate::eval::Value;

pub fn reset() {
    accel::reset();
}

#[cfg(test)]
pub fn reset_for_test() {
    reset();
}

pub fn is_builtin(name: &str) -> bool {
    matches!(
        name,
        "device_default" | "device_available" | "device_select"
    ) || accel::is_builtin(name)
}

pub fn dispatch(name: &str, values: &[Value]) -> Result<Value> {
    if accel::is_builtin(name) {
        return accel::dispatch(name, values);
    }
    match name {
        "device_default" => Ok(Value::Str(DeviceKind::Cpu.as_str().into())),
        "device_available" => Ok(Value::List(
            accel::available_devices()
                .into_iter()
                .map(|s| Value::Str(s.into()))
                .collect(),
        )),
        "device_select" => {
            let Some(Value::Str(d)) = values.first() else {
                return Err(Error::Runtime {
                    message: "device_select expects Str".into(),
                });
            };
            let kind = accel::select_device(d)?;
            Ok(Value::Str(kind.as_str().into()))
        }
        other => Err(Error::Runtime {
            message: format!("device: unknown `{other}`"),
        }),
    }
}

pub fn check_ty(name: &str, args: &[Type]) -> Result<Option<Type>> {
    if let Some(ty) = accel::check_ty(name, args)? {
        return Ok(Some(ty));
    }
    if !matches!(
        name,
        "device_default" | "device_available" | "device_select"
    ) {
        return Ok(None);
    }
    match name {
        "device_default" => {
            if !args.is_empty() {
                return Err(Error::Check {
                    message: "`device_default` expects 0 args".into(),
                });
            }
            Ok(Some(Type::Str))
        }
        "device_available" => {
            if !args.is_empty() {
                return Err(Error::Check {
                    message: "`device_available` expects 0 args".into(),
                });
            }
            Ok(Some(Type::List {
                elem: Box::new(Type::Str),
            }))
        }
        "device_select" => {
            if args.len() != 1 || args[0] != Type::Str {
                return Err(Error::Check {
                    message: "`device_select` expects Str".into(),
                });
            }
            Ok(Some(Type::Str))
        }
        _ => Ok(None),
    }
}

#[cfg(test)]
mod tests {
    #[test]
    fn cpu_and_accel_devices() {
        super::reset();
        let src = r#"
m device_smoke
f main()>U/io{
  assert(device_default()=="cpu")
  assert(device_select("cpu")=="cpu")
  a:=device_available()
  assert(len(a)==4)
  assert(device_select("gpu")=="gpu")
  print("ok")
}
"#;
        crate::check_source(src).unwrap();
        assert_eq!(crate::run_to_string(src).unwrap().1.trim(), "ok");
        let err = crate::run_to_string("m d\nf main()>U/io{print(device_select(\"quark\"))}\n")
            .unwrap_err();
        assert!(err.to_string().contains("E527"), "{err}");
        super::reset();
    }
}
