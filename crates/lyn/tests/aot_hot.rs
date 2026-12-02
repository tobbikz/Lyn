use std::process::Command;

#[test]
fn emit_object_nonempty() {
    let source = include_str!("../../../examples/hello.lyn");
    let bytes = lyn::emit_object_bytes(source).expect("emit");
    assert!(bytes.len() > 64, "object too small: {}", bytes.len());
}

#[test]
fn build_and_run_control() {
    let source = include_str!("../../../examples/control.lyn");
    let out = std::env::temp_dir().join(format!("lyn_control_{}", std::process::id()));
    lyn::build_executable(source, &out).expect("build");
    let output = Command::new(&out).output().expect("run bin");
    let _ = std::fs::remove_file(&out);
    assert!(output.status.success(), "status {:?}", output.status);
    let stdout = String::from_utf8_lossy(&output.stdout);
    assert_eq!(stdout, "tick\ntick\ntick\ndone\n");
}

#[test]
fn hot_patch_changes_output() {
    let base = r#"
module m
fn main() -> Unit ! io {
  print("before")
}
"#;
    let patch = r#"
module m
fn main() -> Unit ! io {
  print("after")
}
"#;
    let mut buf = Vec::new();
    let (_v1, _v2, names) = lyn::run_with_hot_patch(base, patch, &mut buf).expect("hot");
    assert_eq!(names, vec!["main".to_string()]);
    assert_eq!(String::from_utf8(buf).unwrap(), "before\nafter\n");
}

#[test]
fn hot_patch_can_add_new_function() {
    let base = r#"
module m
fn main() -> Unit ! io {
  print("base")
}
"#;
    let patch = r#"
module m
fn extra() -> Unit ! io {
  print("extra")
}
fn main() -> Unit ! io {
  extra()
}
"#;
    let mut buf = Vec::new();
    let (_v1, _v2, names) = lyn::run_with_hot_patch(base, patch, &mut buf).expect("hot add");
    assert!(names.contains(&"extra".to_string()));
    assert!(names.contains(&"main".to_string()));
    assert_eq!(String::from_utf8(buf).unwrap(), "base\nextra\n");
}
