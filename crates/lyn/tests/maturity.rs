//! Product-maturity gaps: rich registry index, aggressive VM opts, JIT auto-GC roots.

use std::path::PathBuf;

#[test]
fn registry_index_search_and_rich_files_manifest() {
    let root = PathBuf::from(env!("CARGO_MANIFEST_DIR")).join("../..");
    let index = lyn::pkg::fetch_registry_index(&root, "registry").expect("index.json");
    assert!(index.packages.contains_key("greet"));
    let greet = &index.packages["greet"];
    assert_eq!(greet.latest.as_deref(), Some("0.1.0"));
    assert!(greet.description.as_ref().unwrap().contains("greeting"));

    let hits = lyn::pkg::search_registry(&root, "greet").unwrap();
    assert!(hits.iter().any(|(n, _)| n == "greet"));

    let ver = lyn::pkg::resolve_registry_version(&root, "registry", "greet", "*").unwrap();
    assert_eq!(ver, "0.1.0");

    let files_raw =
        std::fs::read_to_string(root.join("registry/greet/0.1.0/files.json")).unwrap();
    let parsed: lyn::pkg::PackageFiles = serde_json::from_str(&files_raw).unwrap();
    assert_eq!(parsed.files, vec!["greet.lyn".to_string()]);
    assert_eq!(parsed.entry.as_deref(), Some("greet.lyn"));
}

#[test]
fn peephole_folds_cmp_and_div() {
    let source = concat!(
        "module m\n",
        "fn main() -> Unit ! io {\n",
        "  let a = 8 / 2\n",
        "  let b = 1 < 2\n",
        "  assert(b)\n",
        "  print(str_int(a))\n",
        "}\n",
    );
    let prog = lyn::compile_source(source).unwrap();
    let chunk = &prog.chunks[prog.main as usize];
    assert!(
        !chunk.code.iter().any(|op| matches!(op, lyn::vm::Op::Div | lyn::vm::Op::Lt)),
        "Div/Lt should fold: {:?}",
        chunk.code
    );
    let (_v, out) = lyn::run_vm_to_string(source).unwrap();
    assert_eq!(out, "4\n");
}

#[test]
fn auto_gc_with_root_frames() {
    lyn::host::reset();
    lyn::host::set_gc_threshold(3);
    let ck = lyn::host::root_checkpoint();
    let _a = lyn::host::box_value(lyn::Value::Int(1));
    let _b = lyn::host::box_value(lyn::Value::Int(2));
    let _c = lyn::host::box_value(lyn::Value::Int(3));
    assert!(lyn::host::heap_live() >= 3);
    // Drop frame roots → next alloc can sweep.
    lyn::host::root_restore(ck);
    assert!(lyn::host::roots_snapshot().is_empty());
    let before_runs = lyn::host::gc_auto_runs();
    let kept = lyn::host::box_value(lyn::Value::Int(99));
    assert!(lyn::host::gc_auto_runs() > before_runs);
    assert_eq!(lyn::host::get_value(kept).unwrap(), lyn::Value::Int(99));
    assert_eq!(lyn::host::heap_live(), 1);
    lyn::host::set_gc_threshold(10_000);
}

#[test]
fn native_jit_runs_with_root_frames() {
    lyn::host::reset();
    lyn::host::set_gc_threshold(4);
    let source = concat!(
        "module m\n",
        "fn helper(x: Int) -> Int {\n",
        "  x + 1\n",
        "}\n",
        "fn main() -> Unit ! io {\n",
        "  let a = helper(1)\n",
        "  let b = helper(2)\n",
        "  let c = helper(3)\n",
        "  print(str_int(a + b + c))\n",
        "}\n",
    );
    let (_v, out) = lyn::run_native_to_string(source).unwrap();
    assert_eq!(out, "9\n");
    lyn::host::set_gc_threshold(10_000);
}
