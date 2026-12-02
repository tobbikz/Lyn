#[test]
fn effects_example_runs() {
    let source = r#"
module effects

fn pure_add(a: Int, b: Int) -> Int {
  a + b
}

fn main() -> Unit ! io {
  let n = pure_add(1, 2)
  assert(n == 3)
  print("effects ok")
}
"#;
    lyn::check_source(source).unwrap();
    let (_v, out) = lyn::run_to_string(source).expect("tree-walk");
    assert_eq!(out, "effects ok\n");
    let (_v, vm) = lyn::run_vm_to_string(source).expect("vm");
    assert_eq!(vm, out);
    let (_v, native) = lyn::run_native_to_string(source).expect("native");
    assert_eq!(native, out);
}

#[test]
fn rejects_io_without_effect() {
    let source = r#"
module m
fn main() -> Unit {
  print("nope")
}
"#;
    let err = lyn::check_source(source).unwrap_err();
    assert!(err.to_string().contains("needs effect `io`"));
}

#[test]
fn assert_failure_runtime() {
    let source = r#"
module m
fn main() -> Unit ! io {
  assert(1 == 2)
}
"#;
    assert!(lyn::run_to_string(source).is_err());
    assert!(lyn::run_vm_to_string(source).is_err());
    assert!(lyn::run_native_to_string(source).is_err());
}

#[test]
fn native_reload_swaps_output() {
    let base = r#"
module m
fn main() -> Unit ! io {
  print("v1")
}
"#;
    let next = r#"
module m
fn main() -> Unit ! io {
  print("v2")
}
"#;
    let (a, b) = lyn::run_native_with_reload(base, next).unwrap();
    assert_eq!(a, "v1\n");
    assert_eq!(b, "v2\n");
}
