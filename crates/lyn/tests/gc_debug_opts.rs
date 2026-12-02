//! GC freelist, sourcemaps/debugger, VM peephole opts.

#[test]
fn host_gc_mark_sweep_and_freelist_reuse() {
    lyn::host::reset();
    let a = lyn::host::box_value(lyn::Value::Int(1));
    let b = lyn::host::box_value(lyn::Value::Int(2));
    let c = lyn::host::box_value(lyn::Value::Int(3));
    assert_eq!(lyn::host::heap_live(), 3);
    let freed = lyn::host::gc_collect(&[a, c]);
    assert_eq!(freed, 1);
    assert_eq!(lyn::host::heap_live(), 2);
    assert!(lyn::host::heap_free_count() >= 1);
    // Root `a` still valid; freed slot reused.
    assert_eq!(lyn::host::get_value(a).unwrap(), lyn::Value::Int(1));
    let d = lyn::host::box_value(lyn::Value::Int(9));
    assert_eq!(d, b, "freelist should reuse the swept handle");
    assert_eq!(lyn::host::get_value(d).unwrap(), lyn::Value::Int(9));
    assert_eq!(lyn::host::heap_live(), 3);
    let wiped = lyn::host::gc_collect(&[]);
    assert_eq!(wiped, 3);
    assert_eq!(lyn::host::heap_live(), 0);
}

#[test]
fn sourcemap_and_line_table_locate_ops() {
    let source = "module m\nfn main() -> Unit ! io {\n  print(\"hi\")\n}\n";
    let module = lyn::parse(source).unwrap();
    let f = module.items.iter().find_map(|i| match i {
        lyn::ast::Item::Fn(f) if f.name == "main" => Some(f),
        _ => None,
    }).expect("main");
    assert!(!f.body_spans.is_empty());
    let prog = lyn::compile(&module).unwrap();
    let chunk = &prog.chunks[prog.main as usize];
    assert_eq!(chunk.code.len(), chunk.line_table.len());
    let map = lyn::SourceMap::from_source("t.lyn", source);
    let mut saw_print_line = false;
    for ip in 0..chunk.code.len() {
        if let Some(loc) = lyn::locate(&map, chunk, ip) {
            if loc.line == 3 {
                saw_print_line = true;
            }
        }
    }
    assert!(saw_print_line, "expected an op mapped to print line");
    let dis = lyn::disassemble(chunk, Some(&map));
    assert!(dis.contains("main"));
    assert!(dis.contains("; 3:"), "disasm should annotate line 3: {dis}");
}

#[test]
fn debugger_logs_breakpoints() {
    let source = "module m\nfn main() -> Unit ! io {\n  print(\"a\")\n  print(\"b\")\n}\n";
    let prog = lyn::compile_source(source).unwrap();
    let mut dbg = lyn::Debugger::with_breakpoints(vec![3, 4]);
    let mut out = Vec::new();
    lyn::execute_debug(&prog, source, "t.lyn", &mut dbg, &mut out).unwrap();
    assert_eq!(String::from_utf8(out).unwrap(), "a\nb\n");
    assert!(
        dbg.log.iter().any(|l| l.contains(":3:")),
        "expected break on line 3: {:?}",
        dbg.log
    );
    assert!(
        dbg.log.iter().any(|l| l.contains(":4:")),
        "expected break on line 4: {:?}",
        dbg.log
    );
}

#[test]
fn peephole_folds_int_binop_and_drops_dead_pairs() {
    let source = concat!(
        "module m\n",
        "fn main() -> Unit ! io {\n",
        "  let x = 2 + 3\n",
        "  print(str_int(x))\n",
        "}\n",
    );
    let prog = lyn::compile_source(source).unwrap();
    let chunk = &prog.chunks[prog.main as usize];
    // After fold: a single Constant(5) rather than Constant; Constant; Add
    let mut saw_add = false;
    let mut saw_five = false;
    for op in &chunk.code {
        if matches!(op, lyn::vm::Op::Add) {
            saw_add = true;
        }
        if let lyn::vm::Op::Constant(i) = op {
            if matches!(chunk.constants.get(*i as usize), Some(lyn::vm::Constant::Int(5))) {
                saw_five = true;
            }
        }
    }
    assert!(!saw_add, "Add should be folded away: {:?}", chunk.code);
    assert!(saw_five, "expected folded Constant 5: {:?}", chunk.constants);
    assert_eq!(chunk.code.len(), chunk.line_table.len());
    let (_v, out) = lyn::run_vm_to_string(source).unwrap();
    assert_eq!(out, "5\n");
}
