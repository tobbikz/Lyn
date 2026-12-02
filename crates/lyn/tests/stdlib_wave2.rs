//! Language v1 Wave 2: Map, math, list helpers, JSON.

fn parity(source: &str, expect: &str) {
    lyn::check_source(source).unwrap();
    let (_v, out) = lyn::run_to_string(source).unwrap();
    assert_eq!(out, expect, "run");
    assert_eq!(lyn::run_vm_to_string(source).unwrap().1, expect, "vm");
    assert_eq!(lyn::run_native_to_string(source).unwrap().1, expect, "native");
}

#[test]
fn map_math_list_json_parity() {
    let source = include_str!("../../../examples/stdlib_wave2.lyn");
    parity(source, "1\n2\n7\n6\n20\n2\n{\"n\":9}\n");
}
