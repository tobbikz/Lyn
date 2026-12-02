//! ADR 0005 — kit register contract + alias gating + HostCall miss.

use std::collections::HashMap;
use std::io::Write;

use lyn::ast::{Effect, Type};
use lyn::eval::Value;
use lyn::host_kits::{register_kit, reset_kits, HostHandler};
use lyn::stdlib::Builtin;

fn ping(_name: &str, _args: &[Value], _out: &mut dyn Write) -> lyn::Result<Value> {
    Ok(Value::Str("pong".into()))
}

#[test]
fn register_requires_handler_per_builtin() {
    reset_kits();
    let builtins = vec![Builtin {
        name: "kit_ping",
        params: &[],
        ret: Type::Str,
        effects: &[Effect::Io],
    }];
    let err = register_kit(builtins, HashMap::new()).unwrap_err();
    assert!(err.to_string().contains("no handler"), "{err}");
}

#[test]
fn registered_kit_check_and_eval_vm_parity() {
    reset_kits();
    let builtins = vec![Builtin {
        name: "kit_ping",
        params: &[],
        ret: Type::Str,
        effects: &[Effect::Io],
    }];
    let mut handlers = HashMap::new();
    let h: HostHandler = ping;
    handlers.insert("kit_ping".into(), h);
    register_kit(builtins, handlers).unwrap();

    let src = r#"
m m
f main()>U/io{print(kit_ping())}
"#;
    lyn::check_source(src).unwrap();
    let a = lyn::run_to_string(src).unwrap().1;
    let b = lyn::run_vm_to_string(src).unwrap().1;
    assert_eq!(a, "pong\n");
    assert_eq!(a, b, "eval≡vm with kit TLS");
    reset_kits();
}

#[test]
fn unregistered_hostcall_runtime_message() {
    reset_kits();
    // Force compile path: register for check, then wipe handlers? Simpler: call require directly.
    let err = lyn::host_kits::require_host_call("sql_run", &[], &mut std::io::sink()).unwrap_err();
    assert!(err.to_string().contains("not registered"), "{err}");
}

#[test]
fn s_alias_only_when_sql_registered() {
    reset_kits();
    assert!(lyn::stdlib::lookup("s_run").is_none());
    let builtins = vec![Builtin {
        name: "sql_run",
        params: &[],
        ret: Type::Int,
        effects: &[Effect::Io],
    }];
    let mut handlers = HashMap::new();
    handlers.insert(
        "sql_run".into(),
        (|_n: &str, _a: &[Value], _o: &mut dyn Write| Ok(Value::Int(0))) as HostHandler,
    );
    register_kit(builtins, handlers).unwrap();
    assert!(lyn::stdlib::lookup("s_run").is_some());
    assert_eq!(lyn::stdlib::canonicalize("s_run"), "sql_run");
    reset_kits();
    assert!(lyn::stdlib::lookup("s_run").is_none());
}

#[test]
fn dense_edges_corpus() {
    let src = include_str!("../../../corpus/dense_edges.lyn");
    lyn::check_source(src).unwrap();
    let a = lyn::run_to_string(src).unwrap().1;
    let b = lyn::run_vm_to_string(src).unwrap().1;
    assert_eq!(a, b);
    assert!(a.contains('4') && a.contains('1'), "{a}");
}

#[test]
fn packs_time_rng_offline() {
    let src = include_str!("../../../corpus/packs_time_rng.lyn");
    lyn::check_source(src).unwrap();
    let a = lyn::run_to_string(src).unwrap().1;
    let b = lyn::run_vm_to_string(src).unwrap().1;
    assert_eq!(a, b, "time/rng eval≡vm");
    assert_eq!(a.lines().count(), 3, "{a}");
}

#[test]
fn import_then_dense_pub_fn_parses() {
    let src = "m m\ni theme\n.f main()>U/io{print(\"ok\")}\n";
    // theme may be missing as file — parse only:
    let module = lyn::parse(src).expect("import + .f must parse");
    assert_eq!(module.items.len(), 2);
}

#[test]
fn dense_cutover_doc_exists() {
    let cut = include_str!(concat!(
        env!("CARGO_MANIFEST_DIR"),
        "/../../docs/DENSE_CUTOVER.md"
    ));
    assert!(cut.contains("drop verbose"));
    let packs = include_str!(concat!(
        env!("CARGO_MANIFEST_DIR"),
        "/../../docs/STDLIB_PACKS.md"
    ));
    assert!(packs.contains("now_ms"));
}
