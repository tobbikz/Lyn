#[test]
fn hello_typechecks() {
    let source = include_str!("../../../examples/hello.lyn");
    lyn::check_source(source).expect("hello should typecheck");
}

#[test]
fn rejects_undefined_name() {
    let source = r#"
module m
fn main() -> Unit ! io {
  print(missing)
}
"#;
    let err = lyn::check_source(source).unwrap_err();
    assert!(err.to_string().contains("undefined name"));
}

#[test]
fn rejects_wrong_print_type() {
    let source = r#"
module m
fn main() -> Unit ! io {
  print(1)
}
"#;
    let err = lyn::check_source(source).unwrap_err();
    assert!(err.to_string().contains("type error"));
}

#[test]
fn rejects_arity_mismatch() {
    let source = r#"
module m
fn main() -> Unit ! io {
  print("a", "b")
}
"#;
    let err = lyn::check_source(source).unwrap_err();
    assert!(err.to_string().contains("expects 1"));
}

#[test]
fn user_fn_call_ok() {
    let source = r#"
module m
fn greet(name: Str) -> Str {
  name
}
fn main() -> Unit ! io {
  let x = greet("lyn")
  print(x)
}
"#;
    lyn::check_source(source).expect("should typecheck");
}
