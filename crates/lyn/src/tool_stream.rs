//! F-ML-07 — non-blocking streams for tool/agent fan-out (poll, never block).

use std::cell::{Cell, RefCell};
use std::collections::{HashMap, VecDeque};

use crate::ast::Type;
use crate::error::{Error, Result};
use crate::eval::Value;

thread_local! {
    static STREAMS: RefCell<HashMap<u64, VecDeque<Value>>> = RefCell::new(HashMap::new());
    static NEXT: Cell<u64> = const { Cell::new(1) };
}

pub fn reset() {
    STREAMS.with(|s| s.borrow_mut().clear());
    NEXT.with(|n| n.set(1));
}

pub fn is_builtin(name: &str) -> bool {
    matches!(
        name,
        "tool_stream_open"
            | "tool_stream_emit"
            | "tool_stream_poll"
            | "tool_stream_fanout"
            | "tool_stream_len"
    )
}

fn some_val(v: Value) -> Value {
    let mut fields = HashMap::new();
    fields.insert("0".into(), v);
    Value::Record {
        name: "Some".into(),
        fields,
    }
}

fn none() -> Value {
    Value::Record {
        name: "None".into(),
        fields: HashMap::new(),
    }
}

pub fn dispatch(name: &str, values: &[Value]) -> Result<Value> {
    match name {
        "tool_stream_open" => {
            if !values.is_empty() {
                return Err(Error::Runtime {
                    message: "tool_stream_open expects 0 args".into(),
                });
            }
            let id = NEXT.with(|n| {
                let id = n.get();
                n.set(id + 1);
                id
            });
            STREAMS.with(|s| {
                s.borrow_mut().insert(id, VecDeque::new());
            });
            Ok(Value::Int(id as i64))
        }
        "tool_stream_emit" => {
            let (Some(Value::Int(id)), Some(v)) = (values.first(), values.get(1)) else {
                return Err(Error::Runtime {
                    message: "tool_stream_emit expects (Int, T)".into(),
                });
            };
            STREAMS.with(|s| {
                let mut map = s.borrow_mut();
                let q = map.get_mut(&(*id as u64)).ok_or_else(|| Error::Runtime {
                    message: format!("tool_stream_emit: unknown stream {id}"),
                })?;
                q.push_back(v.clone());
                Ok(Value::Unit)
            })
        }
        "tool_stream_poll" => {
            let Some(Value::Int(id)) = values.first() else {
                return Err(Error::Runtime {
                    message: "tool_stream_poll expects Int".into(),
                });
            };
            STREAMS.with(|s| {
                let mut map = s.borrow_mut();
                let q = map.get_mut(&(*id as u64)).ok_or_else(|| Error::Runtime {
                    message: format!("tool_stream_poll: unknown stream {id}"),
                })?;
                Ok(match q.pop_front() {
                    Some(v) => some_val(v),
                    None => none(),
                })
            })
        }
        "tool_stream_fanout" => {
            let (Some(Value::Int(id)), Some(Value::List(xs))) = (values.first(), values.get(1))
            else {
                return Err(Error::Runtime {
                    message: "tool_stream_fanout expects (Int, List)".into(),
                });
            };
            STREAMS.with(|s| {
                let mut map = s.borrow_mut();
                let q = map.get_mut(&(*id as u64)).ok_or_else(|| Error::Runtime {
                    message: format!("tool_stream_fanout: unknown stream {id}"),
                })?;
                for v in xs {
                    q.push_back(v.clone());
                }
                Ok(Value::Unit)
            })
        }
        "tool_stream_len" => {
            let Some(Value::Int(id)) = values.first() else {
                return Err(Error::Runtime {
                    message: "tool_stream_len expects Int".into(),
                });
            };
            Ok(Value::Int(STREAMS.with(|s| {
                s.borrow()
                    .get(&(*id as u64))
                    .map(|q| q.len() as i64)
                    .unwrap_or(0)
            })))
        }
        other => Err(Error::Runtime {
            message: format!("tool_stream: unknown `{other}`"),
        }),
    }
}

pub fn check_ty(name: &str, args: &[Type]) -> Result<Option<Type>> {
    if !is_builtin(name) {
        return Ok(None);
    }
    let opt_int = || Type::Named {
        name: "Option".into(),
        args: vec![Type::Int],
    };
    match name {
        "tool_stream_open" => {
            if !args.is_empty() {
                return Err(Error::Check {
                    message: "`tool_stream_open` expects 0 args".into(),
                });
            }
            Ok(Some(Type::Int))
        }
        "tool_stream_emit" | "tool_stream_fanout" => {
            if args.len() != 2 {
                return Err(Error::Check {
                    message: format!("`{name}` expects 2 args"),
                });
            }
            if !matches!(args[0], Type::Int) {
                return Err(Error::Check {
                    message: format!("`{name}` stream id must be Int"),
                });
            }
            if name == "tool_stream_fanout" && !matches!(args[1], Type::List { .. }) {
                return Err(Error::Check {
                    message: "`tool_stream_fanout` expects List".into(),
                });
            }
            Ok(Some(Type::Unit))
        }
        "tool_stream_poll" => {
            if args.len() != 1 || !matches!(args[0], Type::Int) {
                return Err(Error::Check {
                    message: "`tool_stream_poll` expects Int".into(),
                });
            }
            Ok(Some(opt_int()))
        }
        "tool_stream_len" => {
            if args.len() != 1 || !matches!(args[0], Type::Int) {
                return Err(Error::Check {
                    message: "`tool_stream_len` expects Int".into(),
                });
            }
            Ok(Some(Type::Int))
        }
        _ => Ok(None),
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn fanout_then_nonblocking_poll() {
        reset();
        let src = r#"
m tool_streams
f main()>U/io{
  s:=tool_stream_open()
  tool_stream_fanout(s,[10,20,30])
  assert(tool_stream_len(s)==3)
  a:=tool_stream_poll(s)
  b:=tool_stream_poll(s)
  c:=tool_stream_poll(s)
  d:=tool_stream_poll(s)
  #a{Some(x)>assert(x==10) None>assert(false)}
  #b{Some(x)>assert(x==20) None>assert(false)}
  #c{Some(x)>assert(x==30) None>assert(false)}
  #d{Some(x)>assert(false) None>assert(true)}
  tool_stream_emit(s,99)
  e:=tool_stream_poll(s)
  #e{Some(x)>assert(x==99) None>assert(false)}
  print("ok")
}
"#;
        crate::check_source(src).expect("check");
        let out = crate::run_to_string(src).expect("run").1;
        assert_eq!(out.trim(), "ok");
        reset();
    }
}
