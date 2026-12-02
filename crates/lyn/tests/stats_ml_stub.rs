//! ADR 0006 — stats/ml kit discovery stubs (offline → false).

#[test]
fn stats_ml_stub_eval_vm() {
    let src = include_str!("../../../corpus/stats_ml_stub.lyn");
    lyn::check_source(src).expect("check");
    let (_v, out) = lyn::run_to_string(src).unwrap();
    assert_eq!(out, "stats_ml stub ok\n");
    let (_v, out) = lyn::run_vm_to_string(src).unwrap();
    assert_eq!(out, "stats_ml stub ok\n");
}
