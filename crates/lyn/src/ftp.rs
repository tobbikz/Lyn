//! F-HF-24 — Foreign Tool Protocol: typed binary frames (no JSON tax).

use crate::ast::Type;
use crate::error::{Error, Result};
use crate::eval::Value;

const MAGIC: &[u8; 4] = b"LYNT";
const VER: u16 = 1;

pub fn is_builtin(name: &str) -> bool {
    matches!(name, "ftp_pack" | "ftp_unpack" | "ftp_magic")
}

fn pack(name: &str, body: &str) -> Vec<u8> {
    let nb = name.as_bytes();
    let bb = body.as_bytes();
    let mut out = Vec::with_capacity(4 + 2 + 2 + nb.len() + 4 + bb.len());
    out.extend_from_slice(MAGIC);
    out.extend_from_slice(&VER.to_le_bytes());
    out.extend_from_slice(&(nb.len() as u16).to_le_bytes());
    out.extend_from_slice(nb);
    out.extend_from_slice(&(bb.len() as u32).to_le_bytes());
    out.extend_from_slice(bb);
    out
}

fn unpack(bytes: &[u8]) -> Result<(String, String)> {
    if bytes.len() < 12 || &bytes[0..4] != MAGIC {
        return Err(Error::Runtime {
            message: "E528: ftp bad magic".into(),
        });
    }
    let ver = u16::from_le_bytes([bytes[4], bytes[5]]);
    if ver != VER {
        return Err(Error::Runtime {
            message: format!("E528: ftp unsupported version {ver}"),
        });
    }
    let nlen = u16::from_le_bytes([bytes[6], bytes[7]]) as usize;
    let mut i = 8;
    if i + nlen + 4 > bytes.len() {
        return Err(Error::Runtime {
            message: "E528: ftp truncated name".into(),
        });
    }
    let name = String::from_utf8_lossy(&bytes[i..i + nlen]).into_owned();
    i += nlen;
    let blen = u32::from_le_bytes([bytes[i], bytes[i + 1], bytes[i + 2], bytes[i + 3]]) as usize;
    i += 4;
    if i + blen > bytes.len() {
        return Err(Error::Runtime {
            message: "E528: ftp truncated body".into(),
        });
    }
    let body = String::from_utf8_lossy(&bytes[i..i + blen]).into_owned();
    Ok((name, body))
}

fn list_u8(bytes: Vec<u8>) -> Value {
    Value::List(bytes.into_iter().map(|b| Value::Int(i64::from(b))).collect())
}

fn from_list_u8(v: &Value) -> Result<Vec<u8>> {
    let Value::List(xs) = v else {
        return Err(Error::Runtime {
            message: "ftp expects List[Int] bytes".into(),
        });
    };
    let mut out = Vec::with_capacity(xs.len());
    for e in xs {
        let Value::Int(n) = e else {
            return Err(Error::Runtime {
                message: "ftp byte must be Int".into(),
            });
        };
        if !(0..=255).contains(n) {
            return Err(Error::Runtime {
                message: "ftp byte out of range".into(),
            });
        }
        out.push(*n as u8);
    }
    Ok(out)
}

pub fn dispatch(name: &str, values: &[Value]) -> Result<Value> {
    match name {
        "ftp_magic" => Ok(Value::Str("LYNT".into())),
        "ftp_pack" => {
            let (Some(Value::Str(n)), Some(Value::Str(b))) = (values.first(), values.get(1)) else {
                return Err(Error::Runtime {
                    message: "ftp_pack expects (Str, Str)".into(),
                });
            };
            Ok(list_u8(pack(n, b)))
        }
        "ftp_unpack" => {
            let Some(raw) = values.first() else {
                return Err(Error::Runtime {
                    message: "ftp_unpack expects List[Int]".into(),
                });
            };
            let bytes = from_list_u8(raw)?;
            let (n, b) = unpack(&bytes)?;
            Ok(Value::List(vec![Value::Str(n), Value::Str(b)]))
        }
        other => Err(Error::Runtime {
            message: format!("ftp: unknown `{other}`"),
        }),
    }
}

pub fn check_ty(name: &str, args: &[Type]) -> Result<Option<Type>> {
    if !is_builtin(name) {
        return Ok(None);
    }
    let list_i = Type::List {
        elem: Box::new(Type::Int),
    };
    match name {
        "ftp_magic" => {
            if !args.is_empty() {
                return Err(Error::Check {
                    message: "`ftp_magic` expects 0 args".into(),
                });
            }
            Ok(Some(Type::Str))
        }
        "ftp_pack" => {
            if args.len() != 2 || args[0] != Type::Str || args[1] != Type::Str {
                return Err(Error::Check {
                    message: "`ftp_pack` expects (Str, Str)".into(),
                });
            }
            Ok(Some(list_i))
        }
        "ftp_unpack" => {
            if args.len() != 1 {
                return Err(Error::Check {
                    message: "`ftp_unpack` expects List[Int]".into(),
                });
            }
            Ok(Some(Type::List {
                elem: Box::new(Type::Str),
            }))
        }
        _ => Ok(None),
    }
}

#[cfg(test)]
mod tests {
    #[test]
    fn round_trip_no_json() {
        let src = r#"
m ftp_smoke
f main()>U/io{
  assert(ftp_magic()=="LYNT")
  p:=ftp_pack("tool.add","2,3")
  u:=ftp_unpack(p)
  assert(u[0]=="tool.add")
  assert(u[1]=="2,3")
  print("ok")
}
"#;
        crate::check_source(src).unwrap();
        assert_eq!(crate::run_to_string(src).unwrap().1.trim(), "ok");
    }
}
