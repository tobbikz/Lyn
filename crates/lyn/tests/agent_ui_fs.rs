#[test]
fn agent_pipeline_ok() {
    let source = r#"
module m
fn main() -> Unit ! io {
  print("agent")
}
"#;
    let report = lyn::agent_pipeline(source);
    assert!(report.ok);
    assert_eq!(report.stdout.as_deref(), Some("agent\n"));
    let formatted = report.formatted.unwrap();
    assert!(
        formatted.contains("f main") || formatted.contains("f/main"),
        "dense emit expected, got:\n{formatted}"
    );
}

#[test]
fn agent_pipeline_reports_structured_error() {
    let source = r#"
module m
fn main() -> Unit {
  print("nope")
}
"#;
    let report = lyn::agent_pipeline(source);
    assert!(!report.ok);
    assert_eq!(report.diagnostics[0].code, "E301");
}

#[test]
fn from_ir_round_trip() {
    let source = r#"
module hello
fn main() -> Unit ! io {
  print("hi")
}
"#;
    let ir = lyn::to_ir_json(source).unwrap();
    let formatted = lyn::source_from_ir_json(&ir).unwrap();
    lyn::check_source(&formatted).unwrap();
    let (_v, out) = lyn::run_to_string(&formatted).unwrap();
    assert_eq!(out, "hi\n");
}

#[test]
fn ui_click_tree_walk() {
    let source = include_str!("../../../examples/ui_click.lyn");
    let (_v, out) = lyn::run_to_string(source).unwrap();
    assert!(out.contains("button: Go"));
    assert!(out.contains("on_click: handle_go"));
}

#[test]
fn ui_click_web_emits_handlers() {
    let source = include_str!("../../../examples/ui_click.lyn");
    let html = lyn::emit_html(source).unwrap();
    assert!(html.contains("__lyn_button"));
    assert!(html.contains("__lyn_on_click"));
    assert!(html.contains("function handle_go"));
}

#[test]
fn fs_read_write() {
    let path = std::env::temp_dir().join(format!("lyn_fs_test_{}.txt", std::process::id()));
    let path_s = path.to_string_lossy().replace('\\', "\\\\");
    let source = format!(
        r#"
module m
fn main() -> Unit ! io, fs {{
  write_file("{path_s}", "ok")
  let s = read_file("{path_s}")
  assert(s == "ok")
  print(s)
}}
"#
    );
    let (_v, out) = lyn::run_to_string(&source).unwrap();
    assert_eq!(out, "ok\n");
    let _ = std::fs::remove_file(path);
}
