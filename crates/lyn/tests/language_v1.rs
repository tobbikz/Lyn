//! Language v1 Wave 1: for/range, closures, Result `?`.

fn parity(source: &str, expect: &str) {
    lyn::check_source(source).unwrap();
    let (_v, out) = lyn::run_to_string(source).unwrap();
    assert_eq!(out, expect, "run");
    assert_eq!(lyn::run_vm_to_string(source).unwrap().1, expect, "vm");
    assert_eq!(lyn::run_native_to_string(source).unwrap().1, expect, "native");
}

#[test]
fn for_range_and_list() {
    let source = include_str!("../../../examples/for_range.lyn");
    parity(source, "6\n10\n20\n");
}

#[test]
fn closures_call_and_capture() {
    let source = include_str!("../../../examples/closures.lyn");
    parity(source, "42\n15\n12\n");
}

#[test]
fn try_operator_early_return() {
    let source = include_str!("../../../examples/try_result.lyn");
    parity(source, "6\nneg\n");
}
