#[test]
fn native_hello() {
    let source = include_str!("../../../examples/hello.lyn");
    let (_v, out) = lyn::run_native_to_string(source).expect("native hello");
    assert_eq!(out, "hello from lyn\n");
}

#[test]
fn native_matches_vm_control() {
    let source = include_str!("../../../examples/control.lyn");
    let (_a, walk) = lyn::run_to_string(source).unwrap();
    let (_b, vm) = lyn::run_vm_to_string(source).unwrap();
    let (_c, native) = lyn::run_native_to_string(source).unwrap();
    assert_eq!(walk, vm);
    assert_eq!(vm, native);
}
