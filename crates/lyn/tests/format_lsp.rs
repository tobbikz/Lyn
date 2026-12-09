#[test]
fn format_round_trip_parse() {
    let source = r#"
module hello
fn main() -> Unit ! io {
  print("hi")
}
"#;
    let formatted = lyn::format_source(source).unwrap();
    let again = lyn::format_source(&formatted).unwrap();
    assert_eq!(formatted, again);
    lyn::check_source(&formatted).unwrap();
}

#[test]
fn format_preserves_quantum_effects() {
    let source = include_str!("../../../examples/quantum.lyn");
    let formatted = lyn::format_source(source).unwrap();
    assert!(
        formatted.contains("/io,quantum") || formatted.contains("! io, quantum"),
        "effects must survive format:\n{formatted}"
    );
    assert!(
        formatted.contains("Q") || formatted.contains("Qubit") || formatted.contains("qalloc"),
        "qubit surface must survive format:\n{formatted}"
    );
    lyn::check_source(&formatted).unwrap();
}

#[test]
fn corpus_files_check() {
    lyn::host_kits::reset_kits();
    lyn::register_py_lib_kit().expect("py_lib kit");
    lyn::register_oracle_kit().expect("oracle kit");
    let dir = concat!(env!("CARGO_MANIFEST_DIR"), "/../../corpus");
    let entries = std::fs::read_dir(dir).expect("corpus/");
    let mut n = 0;
    for entry in entries {
        let path = entry.unwrap().path();
        if path.extension().and_then(|e| e.to_str()) != Some("lyn") {
            continue;
        }
        let source = std::fs::read_to_string(&path).unwrap();
        // Negative tests (`// lyn-test: expect-fail Exxx`) may intentionally
        // fail check/eval (e.g. E301 capability holes, E503 contract breaks);
        // `lyn test` validates them via the marker. Formatter still round-trips.
        let negative = source.contains("lyn-test: expect-fail");
        if !negative {
            lyn::check_source(&source).unwrap_or_else(|e| {
                panic!("{}: {e}", path.display());
            });
        }
        let formatted = lyn::format_source(&source).unwrap();
        lyn::parse(&formatted).unwrap();
        n += 1;
    }
    lyn::host_kits::reset_kits();
    assert!(n >= 3, "expected ≥3 corpus .lyn files, got {n}");
}

#[test]
fn error_code_e301_effect() {
    let diags = lyn::diagnose_source("module m\nfn main() -> Unit { print(\"x\") }\n");
    assert_eq!(diags.len(), 1);
    assert_eq!(diags[0].code, "E301");
}
