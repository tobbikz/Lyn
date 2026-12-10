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
fn f_lang_01_aot_native_rec_matches_native() {
    // F-LANG-01 — recursion AOT must run (not SIGSEGV) and match native stdout.
    let source = include_str!("../../../corpus/native_rec.lyn");
    let (_v, native_out) = lyn::run_native_to_string(source).expect("native");
    let out = std::env::temp_dir().join(format!("lyn_native_rec_{}", std::process::id()));
    lyn::build_executable(source, &out).expect("aot build");
    let output = Command::new(&out).output().expect("run aot");
    let _ = std::fs::remove_file(&out);
    assert!(output.status.success(), "aot status {:?}", output.status);
    assert_eq!(String::from_utf8_lossy(&output.stdout), native_out);
}

#[test]
fn f_lang_02_aot_for_is_e400_with_hint() {
    // F-LANG-02 — AOT gaps surface stable E400 + actionable hint (not bare text).
    let source = r#"
m t
f main()>U/io{
  xs:=[1,2]
  for i in xs{print(str_int(i))}
}
"#;
    let err = lyn::emit_object_bytes(source).expect_err("for must fail closed on AOT");
    let d = err.to_diagnostic();
    assert_eq!(d.code, "E400");
    assert!(
        d.message.contains("for/return not in AOT"),
        "message={}",
        d.message
    );
    let hint = d.hint.expect("E400 AOT hint");
    assert!(
        hint.contains("--run") || hint.contains("--native") || hint.contains("CODEGEN"),
        "hint={hint}"
    );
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
