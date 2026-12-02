#[test]
fn quantum_example_runs() {
    let source = include_str!("../../../examples/quantum.lyn");
    lyn::check_source(source).unwrap();
    let (_v, out) = lyn::run_to_string(source).expect("tree-walk");
    assert_eq!(out, "quantum ok\n");
    let (_v, vm) = lyn::run_vm_to_string(source).expect("vm");
    assert_eq!(vm, out);
    let (_v, native) = lyn::run_native_to_string(source).expect("native");
    assert_eq!(native, out);
}

#[test]
fn x_flips_zero_to_one() {
    let source = r#"
module m
fn main() -> Unit ! io, quantum {
  let q = qalloc()
  x(q)
  let bit = measure(q)
  assert(bit == 1)
  print("ok")
}
"#;
    let (_v, out) = lyn::run_to_string(source).unwrap();
    assert_eq!(out, "ok\n");
    assert_eq!(lyn::run_vm_to_string(source).unwrap().1, out);
    assert_eq!(lyn::run_native_to_string(source).unwrap().1, out);
}

#[test]
fn h_then_measure_is_deterministic_zero() {
    // H|0⟩ → p1=0.5; sim policy: outcome 0 when p1 <= 0.5
    let source = r#"
module m
fn main() -> Unit ! io, quantum {
  let q = qalloc()
  h(q)
  let bit = measure(q)
  assert(bit == 0)
  print("h0")
}
"#;
    let (_v, out) = lyn::run_to_string(source).unwrap();
    assert_eq!(out, "h0\n");
    assert_eq!(lyn::run_vm_to_string(source).unwrap().1, out);
    assert_eq!(lyn::run_native_to_string(source).unwrap().1, out);
}

#[test]
fn rejects_quantum_without_effect() {
    let source = r#"
module m
fn main() -> Unit {
  let q = qalloc()
}
"#;
    let err = lyn::check_source(source).unwrap_err();
    assert!(err.to_string().contains("needs effect `quantum`"));
}
