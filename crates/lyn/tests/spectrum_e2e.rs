//! WAVE `spectrum-e2e` core ACs — goldens for diagnose / hot-patch / IR / bridge.

use std::path::PathBuf;

fn spectrum_src() -> String {
    std::fs::read_to_string(corpus("spectrum_e2e.lyn")).expect("read spectrum_e2e.lyn")
}

fn corpus(name: &str) -> PathBuf {
    PathBuf::from(env!("CARGO_MANIFEST_DIR"))
        .join("../../corpus")
        .join(name)
}

#[test]
fn ac_parity_spectrum_e2e() {
    let src = spectrum_src();
    lyn::check_source(&src).expect("check");
    let (_, eval) = lyn::run_to_string(&src).expect("eval");
    let (_, vm) = lyn::run_vm_to_string(&src).expect("vm");
    assert_eq!(eval, vm, "eval/vm parity");
    assert_eq!(eval.trim(), "1");
}

#[test]
fn ac5_diagnose_intentional_break_e503() {
    let path = corpus("spectrum_e2e_bad_pre.lyn");
    let src = std::fs::read_to_string(&path).expect("bad_pre");
    lyn::check_source(&src).expect("bad_pre should typecheck");
    let err = lyn::run_to_string(&src).expect_err("must fail @pre");
    let d = err.to_diagnostic();
    assert_eq!(d.code, "E503", "{d:?}");
    assert!(d.hint.is_some() || !d.message.is_empty(), "{d:?}");
    // CLI-shaped JSON surface
    let json = err.to_json();
    assert!(json.contains("E503"), "{json}");
}

#[test]
fn ac9_hot_patch_spectrum_score_output() {
    let base = r#"
m spectrum_hot
f score(xs:Ten[I])>I@pre{tensor_rank(xs)==1}@fuel{32}{^tensor_get(xs,0)}
f main()>U/io{
  print(str_int(score(tensor([1,2,3]))))
}
"#;
    let patch = r#"
m spectrum_hot
f score(xs:Ten[I])>I@pre{tensor_rank(xs)==1}@fuel{32}{^tensor_get(xs,1)}
f main()>U/io{
  print(str_int(score(tensor([1,2,3]))))
}
"#;
    let mut buf = Vec::new();
    let (_a, _b, names) = lyn::run_with_hot_patch(base, patch, &mut buf).expect("hot");
    assert!(names.contains(&"score".to_string()) || names.contains(&"main".to_string()));
    assert_eq!(String::from_utf8(buf).unwrap(), "1\n2\n");
}

#[test]
fn ac10_ir_round_trip_spectrum() {
    let src = spectrum_src();
    let env = lyn::to_ir_envelope_json(&src).expect("to_ir");
    assert!(env.contains("lyn_ir") || env.contains("\"module\""));
    let back = lyn::source_from_ir_json(&env).expect("from_ir");
    lyn::check_source(&back).expect("round-trip checks");
    let (_, a) = lyn::run_to_string(&src).expect("orig");
    let (_, b) = lyn::run_to_string(&back).expect("round");
    assert_eq!(a, b, "IR round-trip must preserve behavior");
}

#[test]
fn ac7_bridge_py_process_frontier() {
    lyn::host_kits::reset_kits();
    lyn::register_py_process_kit().expect("kit");
    let src = r#"
m spectrum_bridge
f add(a:I,b:I)>I@fuel{16}{^(a+b)}
f main()>U/io{
  n:=add(2,3)
  f:=py_process_add(2,3)
  assert(is_foreign(f))
  v:=verify_gate(f)
  assert(epi_unwrap(v)==n)
  print(str_int(n))
}
"#;
    lyn::check_source(src).expect("check");
    let out = lyn::run_to_string(src).expect("run").1;
    assert_eq!(out.trim(), "5");
    lyn::host_kits::reset_kits();
}
