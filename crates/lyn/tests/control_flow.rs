#[test]
fn parses_and_checks_control() {
    let source = include_str!("../../../examples/control.lyn");
    lyn::check_source(source).expect("check");
}

#[test]
fn tree_walk_control() {
    let source = include_str!("../../../examples/control.lyn");
    let (_v, out) = lyn::run_to_string(source).expect("run");
    assert_eq!(out, "tick\ntick\ntick\ndone\n");
}

#[test]
fn vm_matches_tree_walk() {
    let source = include_str!("../../../examples/control.lyn");
    let (_a, walk) = lyn::run_to_string(source).unwrap();
    let (_b, vm) = lyn::run_vm_to_string(source).unwrap();
    assert_eq!(walk, vm);
}

#[test]
fn if_else_branch() {
    let source = r#"
module m
fn main() -> Unit ! io {
  if 1 < 0 {
    print("no")
  } else {
    print("yes")
  }
}
"#;
    let (_v, out) = lyn::run_to_string(source).unwrap();
    assert_eq!(out, "yes\n");
    let (_v, vm) = lyn::run_vm_to_string(source).unwrap();
    assert_eq!(vm, "yes\n");
}

#[test]
fn rejects_non_bool_if() {
    let source = r#"
module m
fn main() -> Unit ! io {
  if 1 {
    print("x")
  }
}
"#;
    assert!(lyn::check_source(source).is_err());
}
