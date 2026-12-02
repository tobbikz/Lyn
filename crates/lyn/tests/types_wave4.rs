//! Language v1 Wave 4: enum, methods/Self, pub (via load elsewhere).

fn parity(source: &str, expect: &str) {
    lyn::check_source(source).unwrap();
    let (_v, out) = lyn::run_to_string(source).unwrap();
    assert_eq!(out, expect, "run");
    assert_eq!(lyn::run_vm_to_string(source).unwrap().1, expect, "vm");
    assert_eq!(lyn::run_native_to_string(source).unwrap().1, expect, "native");
}

#[test]
fn enum_methods_self_parity() {
    let source = include_str!("../../../examples/types_wave4.lyn");
    parity(source, "1\n2\n3\n10\n");
}

#[test]
fn pub_import_math_still_works() {
    use std::path::PathBuf;
    let dir = PathBuf::from(env!("CARGO_MANIFEST_DIR")).join("../../examples");
    lyn::check_path(&dir.join("data.lyn")).unwrap();
    lyn::check_path(&dir.join("pub_vis.lyn")).unwrap();
}
