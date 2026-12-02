//! AI-first language contract (Stroustrup discipline × machine authors).
//! Scoreboard for [docs/AI_FIRST_100.md] — independent of Zap.

fn parity_io(source: &str, expect: &str) {
    lyn::check_source(source).expect("check");
    let (_v, out) = lyn::run_to_string(source).unwrap();
    assert_eq!(out, expect, "tree-walk");
    let (_v, out) = lyn::run_vm_to_string(source).unwrap();
    assert_eq!(out, expect, "vm");
}

fn parity_native(source: &str, expect: &str) {
    parity_io(source, expect);
    assert_eq!(
        lyn::run_native_to_string(source).unwrap().1,
        expect,
        "native"
    );
}

const CORPUS: &[(&str, &str)] = &[
    ("hello", include_str!("../../../corpus/hello.lyn")),
    ("control", include_str!("../../../corpus/control.lyn")),
    ("data", include_str!("../../../corpus/data.lyn")),
    ("effects", include_str!("../../../corpus/effects.lyn")),
    ("for_range", include_str!("../../../corpus/for_range.lyn")),
    ("closures", include_str!("../../../corpus/closures.lyn")),
    ("try_result", include_str!("../../../corpus/try_result.lyn")),
    ("enum_methods", include_str!("../../../corpus/enum_methods.lyn")),
    ("option_result", include_str!("../../../corpus/option_result.lyn")),
    ("generics_id", include_str!("../../../corpus/generics_id.lyn")),
    ("stdlib_wave2", include_str!("../../../corpus/stdlib_wave2.lyn")),
    ("match_int", include_str!("../../../corpus/match_int.lyn")),
];

const CORPUS_OUT: &[(&str, &str)] = &[
    ("hello", "hello from lyn\n"),
    ("control", "looped\n"),
    ("data", "2\n"),
    ("effects", "effects ok\n"),
    ("for_range", "6\n10\n20\n"),
    ("closures", "42\n15\n12\n"),
    ("try_result", "6\nneg\n"),
    ("enum_methods", "1\n2\n3\n10\n"),
    ("option_result", "3\nempty\n9\n2\n"),
    ("generics_id", "42\n"),
    ("stdlib_wave2", "1\n2\n7\n6\n20\n2\n{\"n\":9}\n"),
    ("match_int", "one\n"),
];

/// Language clusters where native must match (zero-overhead bar for AI-first core).
const NATIVE_CORPUS: &[&str] = &[
    "hello",
    "control",
    "data",
    "effects",
    "for_range",
    "closures",
    "try_result",
    "enum_methods",
    "option_result",
    "generics_id",
    "stdlib_wave2",
    "match_int",
];

fn corpus(name: &str) -> &'static str {
    CORPUS
        .iter()
        .find(|(n, _)| *n == name)
        .map(|(_, s)| *s)
        .unwrap_or_else(|| panic!("missing corpus {name}"))
}

#[test]
fn ir_schema_version_is_stable() {
    assert_eq!(lyn::IR_SCHEMA_VERSION, 1);
}

#[test]
fn ir_envelope_round_trip_runs() {
    let source = r#"
module hello
fn main() -> Unit ! io {
  print("hi")
}
"#;
    let env = lyn::to_ir_envelope_json(source).unwrap();
    assert!(env.contains("\"lyn_ir\": 1"));
    assert!(env.contains("\"module\""));
    let formatted = lyn::source_from_ir_json(&env).unwrap();
    lyn::check_source(&formatted).unwrap();
    let (_v, out) = lyn::run_to_string(&formatted).unwrap();
    assert_eq!(out, "hi\n");
}

#[test]
fn bare_module_ir_still_accepted() {
    let source = include_str!("../../../corpus/hello.lyn");
    let bare = lyn::to_ir_json(source).unwrap();
    let formatted = lyn::source_from_ir_json(&bare).unwrap();
    lyn::check_source(&formatted).unwrap();
}

#[test]
fn corpus_ir_envelope_round_trip() {
    for (name, src) in CORPUS {
        let env = lyn::to_ir_envelope_json(src).unwrap_or_else(|e| panic!("{name}: ir {e}"));
        let back = lyn::source_from_ir_json(&env).unwrap_or_else(|e| panic!("{name}: from-ir {e}"));
        lyn::check_source(&back).unwrap_or_else(|e| panic!("{name}: check {e}"));
    }
}

#[test]
fn corpus_eval_vm_parity() {
    for (name, expect) in CORPUS_OUT {
        parity_io(corpus(name), expect);
    }
}

#[test]
fn corpus_native_parity_core() {
    for name in NATIVE_CORPUS {
        let expect = CORPUS_OUT
            .iter()
            .find(|(n, _)| n == name)
            .map(|(_, e)| *e)
            .expect(name);
        parity_native(corpus(name), expect);
    }
}

#[test]
fn diagnose_missing_effect_is_e301_with_hint() {
    let source = r#"
module m
fn main() -> Unit {
  print("nope")
}
"#;
    let diags = lyn::diagnose_source(source);
    assert_eq!(diags.len(), 1);
    assert_eq!(diags[0].code, "E301");
    assert!(diags[0].hint.as_ref().unwrap().contains("effect"));
    assert!(lyn::diagnose_actionable(source));
}

#[test]
fn diagnose_undefined_fn_is_e302() {
    let source = r#"
module m
fn main() -> Unit ! io {
  no_such_fn()
}
"#;
    let diags = lyn::diagnose_source(source);
    assert!(!diags.is_empty());
    assert_eq!(diags[0].code, "E302");
    assert!(diags[0].hint.is_some());
    assert!(lyn::diagnose_actionable(source));
}

#[test]
fn diagnose_undefined_name_is_e303() {
    let source = r#"
module m
fn main() -> Unit ! io {
  print(str_int(no_such_binding))
}
"#;
    let diags = lyn::diagnose_source(source);
    assert!(!diags.is_empty(), "{diags:?}");
    assert_eq!(diags[0].code, "E303");
    assert!(diags[0].hint.is_some());
    assert!(lyn::diagnose_actionable(source));
}

#[test]
fn diagnose_parse_is_e200() {
    let source = "module m\nfn main( {\n";
    let diags = lyn::diagnose_source(source);
    assert!(!diags.is_empty(), "{diags:?}");
    assert_eq!(diags[0].code, "E200");
}

#[test]
fn diagnose_await_without_task_is_e304() {
    let source = r#"
module m
fn main() -> Unit ! io, async {
  let x = await 1
  print(str_int(x))
}
"#;
    let diags = lyn::diagnose_source(source);
    assert!(!diags.is_empty(), "{diags:?}");
    assert_eq!(diags[0].code, "E304");
}

#[test]
fn pure_code_pays_nothing_for_unused_kits() {
    let source = r#"
module m
fn add(a: Int, b: Int) -> Int {
  a + b
}
fn main() -> Unit ! io {
  print(str_int(add(2, 2)))
}
"#;
    parity_native(source, "4\n");
}

#[test]
fn language_examples_eval_vm_parity() {
    parity_io(
        include_str!("../../../examples/hello.lyn"),
        "hello from lyn\n",
    );
}

#[test]
fn agent_pipeline_json_has_codes() {
    let report = lyn::agent_pipeline(
        r#"
module m
fn main() -> Unit {
  print("x")
}
"#,
    );
    assert!(!report.ok);
    let js = lyn::report_json(&report);
    assert!(js.contains("E301"));
}

#[test]
fn agent_full_loop_ok_program() {
    // Machine author loop: diagnose → IR → from-ir → run≡vm → agent report.
    let source = include_str!("../../../corpus/match_int.lyn");
    assert!(lyn::diagnose_source(source).is_empty());
    assert!(lyn::diagnose_actionable(source));
    let env = lyn::to_ir_envelope_json(source).unwrap();
    assert!(env.contains("\"lyn_ir\": 1") && env.contains("\"module\""));
    let back = lyn::source_from_ir_json(&env).unwrap();
    parity_io(&back, "one\n");
    let report = lyn::agent_pipeline(source);
    assert!(report.ok, "{report:?}");
    assert_eq!(report.stdout.as_deref(), Some("one\n"));
}

#[test]
fn ir_round_trip_preserves_generic_record() {
    let source = include_str!("../../../corpus/generics_id.lyn");
    let env = lyn::to_ir_envelope_json(source).unwrap();
    let back = lyn::source_from_ir_json(&env).unwrap();
    assert!(
        back.contains("r Box[T]") || back.contains("record Box[T]"),
        "generic record params must survive IR:\n{back}"
    );
    parity_native(&back, "42\n");
}

#[test]
fn ir_round_trip_preserves_fn_type() {
    // Higher-order param must survive format → parse (Fn[…] → Type::Fn, not Named).
    let source = r#"
m hof
f apply(g:Fn[I,I], x:I)>I{g(x)}
f main()>U/io{
  print(str_int(apply(|n|(n+1), 3)))
}
"#;
    lyn::check_source(source).expect("hof checks");
    let env = lyn::to_ir_envelope_json(source).unwrap();
    let back = lyn::source_from_ir_json(&env).unwrap();
    assert!(
        back.contains("Fn[I,I]") || back.contains("Fn[Int, Int]"),
        "Fn type must survive IR/format:\n{back}"
    );
    lyn::check_source(&back).unwrap_or_else(|e| panic!("from-ir must check:\n{back}\n{e}"));
    parity_io(&back, "4\n");
}

#[test]
fn assign_undefined_is_e303_with_hint() {
    let source = r#"
m m
f main()>U/io{
  no_such = 1
}
"#;
    let diags = lyn::diagnose_source(source);
    assert_eq!(diags.len(), 1);
    assert_eq!(diags[0].code, "E303");
    assert!(diags[0].hint.is_some(), "{:?}", diags[0]);
    assert!(lyn::diagnose_actionable(source));
}

#[test]
fn ir_round_trip_preserves_called_closure() {
    let source = include_str!("../../../corpus/closures.lyn");
    let env = lyn::to_ir_envelope_json(source).unwrap();
    let back = lyn::source_from_ir_json(&env).unwrap();
    assert!(
        back.contains("(|a,b|") || back.contains("(|a, b|") || back.contains("(|a, b |"),
        "called closure must be parenthesized:\n{back}"
    );
    parity_io(&back, "42\n15\n12\n");
}

#[test]
fn core_builtins_exclude_studio_bridge() {
    let core = lyn::stdlib::core_builtins();
    assert!(
        core.iter().any(|b| b.name == "tui_line"),
        "TUI stays in Lyn core kits"
    );
    assert!(
        core.iter().all(|b| {
            !b.name.starts_with("sql_")
                && !b.name.starts_with("db_tree_")
                && b.name != "db_ping"
        }),
        "Studio DB bridge must not sit in core_builtins"
    );
    // Studio bridge lives in Zap host kit only — never in Lyn builtins.
    assert!(lyn::stdlib::lookup("sql_run").is_none());
    assert!(lyn::stdlib::lookup("s_run").is_none());
}

#[test]
fn apply_fn_ir_replaces_one_fn() {
    let base = r#"
m m
f main()>U/io{print("a")}
"#;
    let env = lyn::to_ir_envelope_json(base).unwrap();
    let patched_fn = r#"{"name":"main","type_params":[],"params":[],"ret":{"kind":"unit"},"effects":["io"],"body":[{"kind":"expr","expr":{"kind":"call","callee":"print","type_args":[],"args":[{"kind":"str","value":"b"}]}}],"body_spans":[0],"is_pub":false}"#;
    let next = lyn::apply_fn_ir(&env, patched_fn).expect("apply_fn_ir");
    assert!(next.contains("\"lyn_ir\": 1"));
    let src = lyn::source_from_ir_json(&next).unwrap();
    parity_io(&src, "b\n");
}

#[test]
fn kit_short_aliases_tui() {
    let source = r#"
m m
f main()>U/io,tui{
  t_open(40,10)
  t_clear()
  t_layout("home")
  t_masthead("lyn")
  t_line("kit")
  t_present()
  t_close()
}
"#;
    lyn::check_source(source).expect("t_ aliases check");
    let (_v, out) = lyn::run_to_string(source).expect("t_ aliases run");
    let (_v, out_vm) = lyn::run_vm_to_string(source).expect("t_ aliases vm");
    assert_eq!(out, out_vm);
}

#[test]
fn tui_kit_surface_smoke_not_zap() {
    let source = r#"
module m
fn main() -> Unit ! io, tui {
  tui_open(40, 10)
  tui_clear()
  tui_layout("home")
  tui_masthead("lyn")
  tui_line("kit")
  tui_present()
  tui_close()
}
"#;
    lyn::check_source(source).unwrap();
    let a = lyn::run_to_string(source).unwrap().1;
    let b = lyn::run_vm_to_string(source).unwrap().1;
    assert_eq!(a, b, "tui kit run≡vm");
    assert!(a.contains("lyn") || a.contains("kit"), "{a}");
}

#[test]
fn fs_async_corpus_smoke() {
    let fs = include_str!("../../../corpus/fs_smoke.lyn");
    let asy = include_str!("../../../corpus/async_smoke.lyn");
    lyn::check_source(fs).unwrap();
    lyn::check_source(asy).unwrap();
    let (_v, out) = lyn::run_to_string(fs).unwrap();
    assert!(out.contains("lyn-fs-ok"), "{out}");
    let (_v, out2) = lyn::run_to_string(asy).unwrap();
    assert_eq!(out2, "awake\n");
    assert_eq!(lyn::run_vm_to_string(asy).unwrap().1, "awake\n");
}
