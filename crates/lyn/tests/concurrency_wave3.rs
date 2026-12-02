//! Language v1 Wave 3: join / timeout / Chan / select.

fn parity(source: &str, expect: &str) {
    lyn::check_source(source).unwrap();
    let (_v, out) = lyn::run_to_string(source).unwrap();
    assert_eq!(out, expect, "run");
    assert_eq!(lyn::run_vm_to_string(source).unwrap().1, expect, "vm");
    assert_eq!(lyn::run_native_to_string(source).unwrap().1, expect, "native");
}

#[test]
fn join_timeout_chan_select_parity() {
    let source = include_str!("../../../examples/concurrency_wave3.lyn");
    parity(
        source,
        "joined\nok\ntimeout\n2\n42\nempty\n7\n[1,9]\n",
    );
}
