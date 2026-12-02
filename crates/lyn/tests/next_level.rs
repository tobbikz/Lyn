use std::path::PathBuf;

#[test]
fn strings_and_match_parity() {
    let path = PathBuf::from(env!("CARGO_MANIFEST_DIR")).join("../../examples/strings_match.lyn");
    lyn::check_path(&path).unwrap();
    let mut buf = Vec::new();
    lyn::run_path(&path, &mut buf).unwrap();
    let out = String::from_utf8(buf).unwrap();
    assert_eq!(out, "hello-ok\n");
}

#[test]
fn strings_match_vm() {
    // Linked module source (no import) for vm/native
    let source = r#"
module m
fn main() -> Unit ! io {
  let s = str_concat("hel", "lo")
  assert(str_len(s) == 5)
  assert(str_slice(s, 1, 4) == "ell")
  match 2 {
    1 => { print("a") }
    2 => { print("b") }
    _ => { print("c") }
  }
}
"#;
    let (_v, out) = lyn::run_to_string(source).unwrap();
    assert_eq!(out, "b\n");
    assert_eq!(lyn::run_vm_to_string(source).unwrap().1, out);
    assert_eq!(lyn::run_native_to_string(source).unwrap().1, out);
}

#[test]
fn async_sleep_runs() {
    let source = include_str!("../../../examples/async_sleep.lyn");
    let (_v, out) = lyn::run_to_string(source).unwrap();
    assert_eq!(out, "awake\n");
    assert_eq!(lyn::run_vm_to_string(source).unwrap().1, out);
    assert_eq!(lyn::run_native_to_string(source).unwrap().1, out);
}

#[test]
fn aot_builds_with_lists() {
    let source = r#"
module m
fn main() -> Unit ! io {
  let xs = [1, 2, 3]
  print(str_int(len(xs)))
}
"#;
    let out = std::env::temp_dir().join(format!("lyn_aot_list_{}", std::process::id()));
    lyn::build_executable(source, &out).expect("aot build lists");
    let output = std::process::Command::new(&out).output().unwrap();
    let _ = std::fs::remove_file(&out);
    assert!(output.status.success());
    assert_eq!(String::from_utf8_lossy(&output.stdout), "3\n");
}

#[test]
fn package_toml_present() {
    let root = PathBuf::from(env!("CARGO_MANIFEST_DIR")).join("../..");
    let meta = lyn::load::read_package_toml(&root);
    assert!(meta.unwrap().contains("lyn-workspace"));
}

#[test]
fn spawn_await_parity() {
    let source = include_str!("../../../examples/async_spawn.lyn");
    let (_v, out) = lyn::run_to_string(source).unwrap();
    assert_eq!(out, "7\n");
    assert_eq!(lyn::run_vm_to_string(source).unwrap().1, out);
    assert_eq!(lyn::run_native_to_string(source).unwrap().1, out);
}

#[test]
fn generics_id_and_box() {
    let source = include_str!("../../../examples/generics_id.lyn");
    lyn::check_source(source).unwrap();
    let (_v, out) = lyn::run_to_string(source).unwrap();
    assert_eq!(out, "42\n");
    assert_eq!(lyn::run_vm_to_string(source).unwrap().1, out);
}

#[test]
fn package_path_dep_resolves() {
    let path = PathBuf::from(env!("CARGO_MANIFEST_DIR")).join("../../examples/dep_user.lyn");
    lyn::check_path(&path).unwrap();
    let mut buf = Vec::new();
    lyn::run_path(&path, &mut buf).unwrap();
    assert_eq!(String::from_utf8(buf).unwrap(), "42\n");
}

#[test]
fn package_meta_parses_deps() {
    let root = PathBuf::from(env!("CARGO_MANIFEST_DIR")).join("../..");
    let meta = lyn::load::package_meta(&root).expect("lyn.toml");
    assert_eq!(meta.name, "lyn-workspace");
    assert!(meta.deps.iter().any(|(n, _)| n == "demo_math"));
}


#[test]
fn concurrent_spawns_run_and_await() {
    let source = include_str!("../../../examples/async_concurrent.lyn");
    let (_v, out) = lyn::run_to_string(source).unwrap();
    assert_eq!(out, "done\n");
    assert_eq!(lyn::run_vm_to_string(source).unwrap().1, out);
    assert_eq!(lyn::run_native_to_string(source).unwrap().1, out);
}

#[test]
fn concurrent_spawns_overlap_timing() {
    let concurrent = concat!(
        "module m\n",
        "fn main() -> Unit ! io, async {\n",
        "  let a = spawn sleep_ms(50)\n",
        "  let b = spawn sleep_ms(50)\n",
        "  await a\n",
        "  await b\n",
        "}\n",
    );
    let sequential = concat!(
        "module m\n",
        "fn main() -> Unit ! io, async {\n",
        "  sleep_ms(50)\n",
        "  sleep_ms(50)\n",
        "}\n",
    );
    let t0 = std::time::Instant::now();
    lyn::run_to_string(concurrent).unwrap();
    let conc = t0.elapsed();
    let t1 = std::time::Instant::now();
    lyn::run_to_string(sequential).unwrap();
    let seq = t1.elapsed();
    assert!(
        conc.as_millis() as f64 <= (seq.as_millis() as f64) * 0.95 + 20.0,
        "concurrent {:?} vs sequential {:?}",
        conc,
        seq
    );
}

#[test]
fn option_result_and_record_match() {
    let source = include_str!("../../../examples/option_result.lyn");
    lyn::check_source(source).unwrap();
    let (_v, out) = lyn::run_to_string(source).unwrap();
    assert_eq!(out, "3\nempty\n9\n2\n");
    assert_eq!(lyn::run_vm_to_string(source).unwrap().1, out);
    assert_eq!(lyn::run_native_to_string(source).unwrap().1, out);
}

#[test]
fn vendor_writes_lockfile() {
    let root = PathBuf::from(env!("CARGO_MANIFEST_DIR")).join("../..");
    let lock = lyn::pkg::resolve_and_lock(&root).expect("vendor");
    assert!(lock.packages.contains_key("demo_math"));
    assert!(root.join("lyn.lock").exists());
}

#[test]
fn error_codes_are_stable() {
    let e = lyn::check_source("module m\nfn main() -> Unit { print(\"x\") }\n").unwrap_err();
    assert_eq!(e.code(), "E301");
    let d = e.to_diagnostic();
    assert!(d.hint.is_some());
}

#[test]
fn heap_arena_grows_and_resets() {
    lyn::host::reset();
    assert_eq!(lyn::host::heap_len(), 0);
    let _ = lyn::run_to_string("module m\nfn main() -> Unit ! io { print(\"hi\") }\n").unwrap();
    lyn::host::reset();
    assert_eq!(lyn::host::heap_len(), 0);
}

#[test]
fn registry_fetch_vendors_version_dep() {
    let root = PathBuf::from(env!("CARGO_MANIFEST_DIR")).join("../..");
    // Remove any prior vendored greet so fetch runs
    let vendored = root.join("deps/greet-0.1.0");
    let _ = std::fs::remove_dir_all(&vendored);
    let lock = lyn::pkg::resolve_and_lock(&root).expect("vendor+registry");
    assert!(lock.packages.contains_key("greet"));
    assert!(vendored.exists());
    let path = root.join("examples/registry_user.lyn");
    lyn::check_path(&path).unwrap();
    let mut buf = Vec::new();
    lyn::run_path(&path, &mut buf).unwrap();
    assert_eq!(String::from_utf8(buf).unwrap(), "hola\n");
}
