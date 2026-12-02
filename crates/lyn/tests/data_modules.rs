use std::path::PathBuf;

#[test]
fn records_and_lists_run() {
    let source = r#"
module m
record Point { x: Int, y: Int }
fn main() -> Unit ! io {
  let p = Point { x: 1, y: 2 }
  let xs = [10, 20]
  assert(p.x == 1)
  assert(get(xs, 1) == 20)
  let ys = push(xs, 30)
  assert(len(ys) == 3)
  print(str_int(p.y))
}
"#;
    lyn::check_source(source).unwrap();
    let (_v, out) = lyn::run_to_string(source).unwrap();
    assert_eq!(out, "2\n");
    assert_eq!(lyn::run_vm_to_string(source).unwrap().1, out);
    assert_eq!(lyn::run_native_to_string(source).unwrap().1, out);
}

#[test]
fn import_math_example() {
    let path = PathBuf::from(env!("CARGO_MANIFEST_DIR")).join("../../examples/data.lyn");
    lyn::check_path(&path).unwrap();
    let mut buf = Vec::new();
    lyn::run_path(&path, &mut buf).unwrap();
    assert_eq!(String::from_utf8(buf).unwrap(), "10\n");
}

#[test]
fn rejects_fs_without_effect() {
    let source = r#"
module m
fn main() -> Unit {
  read_file("x")
}
"#;
    let err = lyn::check_source(source).unwrap_err();
    assert!(err.to_string().contains("needs effect `fs`"));
    assert_eq!(err.code(), "E301");
}

#[test]
fn fs_parity_run_vm_native() {
    let path = std::env::temp_dir().join(format!("lyn_parity_fs_{}.txt", std::process::id()));
    let path_s = path.to_string_lossy().replace('\\', "\\\\");
    let source = format!(
        r#"
module m
fn main() -> Unit ! io, fs {{
  write_file("{path_s}", "parity")
  let s = read_file("{path_s}")
  assert(s == "parity")
  print(s)
}}
"#
    );
    let (_v, out) = lyn::run_to_string(&source).unwrap();
    assert_eq!(out, "parity\n");
    assert_eq!(lyn::run_vm_to_string(&source).unwrap().1, out);
    assert_eq!(lyn::run_native_to_string(&source).unwrap().1, out);
    let _ = std::fs::remove_file(path);
}

#[test]
fn ui_click_parity() {
    let source = include_str!("../../../examples/ui_click.lyn");
    let (_v, out) = lyn::run_to_string(source).unwrap();
    assert!(out.contains("button: Go"));
    assert_eq!(lyn::run_vm_to_string(source).unwrap().1, out);
    assert_eq!(lyn::run_native_to_string(source).unwrap().1, out);
}
