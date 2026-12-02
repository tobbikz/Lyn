//! Living standard locks — MEMORY_MODEL / ABI / UB.

#[test]
fn div_by_zero_defined_on_eval_vm_and_native() {
    let src = r#"
module m
fn main() -> Unit ! io {
  print(str_int(1 / 0))
}
"#;
    let e = lyn::run_to_string(src).unwrap_err().to_string();
    assert!(e.contains("division by zero"), "{e}");
    let e2 = lyn::run_vm_to_string(src).unwrap_err().to_string();
    assert!(e2.contains("division by zero"), "{e2}");
    let e3 = lyn::run_native_to_string(src).unwrap_err().to_string();
    assert!(e3.contains("division by zero"), "{e3}");
}

#[test]
fn list_oob_defined_on_eval_vm_and_native() {
    let src = r#"
module m
fn main() -> Unit ! io {
  let xs = [1, 2]
  print(str_int(xs[9]))
}
"#;
    let e = lyn::run_to_string(src).unwrap_err().to_string();
    assert!(e.contains("out of bounds"), "{e}");
    let e2 = lyn::run_vm_to_string(src).unwrap_err().to_string();
    assert!(e2.contains("out of bounds"), "{e2}");
    let e3 = lyn::run_native_to_string(src).unwrap_err().to_string();
    assert!(e3.contains("out of bounds"), "{e3}");
}

#[test]
fn null_cstr_is_empty_str() {
    let v = lyn::host::value_from_cstr(std::ptr::null());
    match v {
        lyn::Value::Str(s) => assert!(s.is_empty(), "{s}"),
        other => panic!("expected Str, got {other:?}"),
    }
}

#[test]
fn foreign_cstr_refused_not_dereferenced() {
    lyn::host::reset();
    // Non-null but not from intern_cstring — must not CStr::from_ptr.
    let bogus = 0x1 as *const u8;
    let v = lyn::host::value_from_cstr(bogus);
    match v {
        lyn::Value::Str(s) => assert!(s.is_empty(), "{s}"),
        other => panic!("expected Str, got {other:?}"),
    }
    let err = lyn::host::take_err().unwrap_or_default();
    assert!(err.contains("not interned"), "{err}");
    // Interned path still works.
    let p = lyn::host::intern_cstring("ok");
    match lyn::host::value_from_cstr(p) {
        lyn::Value::Str(s) => assert_eq!(s, "ok"),
        other => panic!("expected Str, got {other:?}"),
    }
}

#[test]
fn heap_is_thread_local_not_shared() {
    let _ = lyn::host::box_value(lyn::Value::Int(42));
    let main_len = lyn::host::heap_len();
    assert!(main_len >= 1, "main heap empty");
    let other = std::thread::spawn(|| lyn::host::heap_len())
        .join()
        .expect("join");
    assert_eq!(other, 0, "other OS thread must see empty TLS heap (no shared races)");
}

#[test]
fn e502_refuses_handle_owned_by_other_os_thread() {
    lyn::host::reset();
    let h = lyn::host::box_value(lyn::Value::Int(7));
    let err = std::thread::spawn(move || lyn::host::get_value(h).unwrap_err())
        .join()
        .expect("join");
    assert_eq!(err.code(), "E502", "{err}");
    assert!(err.to_string().contains("another OS thread"), "{err}");
    // Local owner still fine.
    assert_eq!(lyn::host::get_value(h).unwrap(), lyn::Value::Int(7));
    let errors = include_str!(concat!(env!("CARGO_MANIFEST_DIR"), "/../../docs/ERRORS.md"));
    assert!(errors.contains("E502"));
}

#[test]
fn bad_heap_handle_is_defined_error() {
    let err = lyn::host::get_value(0).unwrap_err().to_string();
    assert!(err.contains("bad heap handle"), "{err}");
    let err2 = lyn::host::get_value(9_999_999).unwrap_err().to_string();
    assert!(err2.contains("dangling heap handle") || err2.contains("bad heap"), "{err2}");
}

#[test]
fn native_string_literal_is_interned_for_host() {
    let src = r#"
module m
fn main() -> Unit ! io {
  print("hello")
}
"#;
    let (_v, out) = lyn::run_native_to_string(src).expect("native print");
    assert!(out.contains("hello"), "{out}");
    let (_v, ev) = lyn::run_to_string(src).expect("eval print");
    assert_eq!(out, ev);
}

#[test]
fn native_fail_stop_no_side_effects_after_soft_err() {
    let src = r#"
module m
fn main() -> Unit ! io {
  print(str_int(1 / 0))
  print("should_not_run")
}
"#;
    let e = lyn::run_to_string(src).unwrap_err().to_string();
    assert!(e.contains("division by zero"), "{e}");
    let e2 = lyn::run_vm_to_string(src).unwrap_err().to_string();
    assert!(e2.contains("division by zero"), "{e2}");
    let err = lyn::run_native_to_string(src).unwrap_err().to_string();
    assert!(err.contains("division by zero"), "{err}");
    // Capture path: begin_capture is used inside run_* — ensure trailing print did not land.
    // Re-run with explicit capture around native only.
    lyn::host::reset();
    lyn::host::begin_capture();
    let _ = lyn::run_native_to_string(src);
    let out = lyn::host::take_capture().unwrap_or_default();
    assert!(
        !out.contains("should_not_run"),
        "native must fail-stop; got capture {out:?}"
    );
}

#[test]
fn int_min_div_neg_one_defined_soft_fail() {
    let src = r#"
module m
fn main() -> Unit ! io {
  print(str_int((0 - 9223372036854775807 - 1) / (0 - 1)))
}
"#;
    for run in [
        lyn::run_to_string(src),
        lyn::run_vm_to_string(src),
        lyn::run_native_to_string(src),
    ] {
        let e = run.unwrap_err().to_string();
        assert!(e.contains("integer overflow in division"), "{e}");
    }
}

#[test]
fn nested_spawn_eval_vm_native_parity() {
    let src = r#"
m m
f inner()>I{7}
f outer()>I/async{~spawn inner()}
f main()>U/io,async{
  print(str_int(~spawn outer()))
}
"#;
    let (_v, out) = lyn::run_to_string(src).expect("eval nested spawn");
    assert_eq!(out, "7\n");
    let (_v, out_vm) = lyn::run_vm_to_string(src).expect("vm nested spawn");
    assert_eq!(out_vm, "7\n");
    let (_v, out_n) = lyn::run_native_to_string(src).expect("native nested spawn");
    assert_eq!(out_n, "7\n");
}

#[test]
fn standards_docs_exist() {
    let root = concat!(env!("CARGO_MANIFEST_DIR"), "/../../docs/");
    for name in [
        "MEMORY_MODEL.md",
        "ABI.md",
        "UB.md",
        "AGENT_STANDARDS_LOOP.md",
        "adr/0003-memory-abi-ub.md",
        "adr/0004-kit-layering.md",
        "HOST_KITS.md",
    ] {
        let p = format!("{root}{name}");
        assert!(
            std::path::Path::new(&p).is_file(),
            "missing living standard {p}"
        );
    }
}
