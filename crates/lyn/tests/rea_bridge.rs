//! REA host bridge (stubbed).

#[test]
fn stub_builtin_parity() {
    lyn::rea::force_stub(true);
    let source = include_str!("../../../examples/rea_probe.lyn");
    lyn::check_source(source).unwrap();
    let out = lyn::run_to_string(source).unwrap().1;
    assert_eq!(out, "rea:yes\n");
    assert_eq!(lyn::run_vm_to_string(source).unwrap().1, out);
    assert_eq!(lyn::run_native_to_string(source).unwrap().1, out);
    lyn::rea::force_stub(false);
}

#[test]
fn requires_rea_effect() {
    let src = r#"
module m
fn main() -> Unit ! io {
  let _ = rea_available()
}
"#;
    let err = lyn::check_source(src).unwrap_err().to_string();
    assert!(err.contains("rea") || err.contains("effect"), "{err}");
}

#[test]
fn bridge_report_probe() {
    lyn::rea::force_stub(true);
    let j = lyn::rea::bridge_report(None);
    assert!(j.contains("lyn_rea_bridge"));
    assert!(j.contains("\"available\": true") || j.contains("\"available\":true"));
    lyn::rea::force_stub(false);
}
