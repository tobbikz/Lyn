#[test]
fn runs_hello() {
    let source = include_str!("../../../examples/hello.lyn");
    let (_v, out) = lyn::run_to_string(source).expect("run");
    assert_eq!(out, "hello from lyn\n");
}

#[test]
fn runs_user_function() {
    let source = r#"
module m
fn greet(name: Str) -> Str {
  name
}
fn main() -> Unit ! io {
  print(greet("hi"))
}
"#;
    let (_v, out) = lyn::run_to_string(source).expect("run");
    assert_eq!(out, "hi\n");
}

#[test]
fn check_blocks_bad_program_before_run() {
    let source = r#"
module m
fn main() -> Unit ! io {
  print(1)
}
"#;
    assert!(lyn::run_to_string(source).is_err());
}
