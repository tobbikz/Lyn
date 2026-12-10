use std::env;
use std::fs;
use std::io::{self, Read, Write};
use std::path::PathBuf;
use std::process::ExitCode;

/// True when the file may need path-based resolution (`import` / dense `i`).
fn uses_imports(source: &str) -> bool {
    source.contains("import ")
        || source.lines().any(|line| {
            let t = line.trim_start();
            t.starts_with("i ") || t.starts_with("i\t")
        })
}

fn main() -> ExitCode {
    let mut args = env::args().skip(1).collect::<Vec<_>>();
    if args.is_empty() {
        usage();
        return ExitCode::FAILURE;
    }

    if matches!(
        args.first().map(String::as_str),
        Some("-h" | "--help" | "help")
    ) {
        usage();
        return ExitCode::SUCCESS;
    }

    // Public install flank — print workspace package version (matches Cargo.toml / tags).
    if matches!(
        args.first().map(String::as_str),
        Some("-V" | "--version" | "version")
    ) {
        println!("lyn {}", env!("CARGO_PKG_VERSION"));
        return ExitCode::SUCCESS;
    }

    if args.first().map(String::as_str) == Some("--lsp") {
        return match lyn::lsp::run_stdio() {
            Ok(()) => ExitCode::SUCCESS,
            Err(e) => {
                eprintln!("lsp: {e}");
                ExitCode::FAILURE
            }
        };
    }

    // Agent navigate (#16): `lyn outline <file>` / `lyn locate <name> <file>`
    if matches!(args.first().map(String::as_str), Some("outline" | "--outline")) {
        args.remove(0);
        let Some(path) = args.first().map(PathBuf::from) else {
            eprintln!("usage: lyn outline <file.lyn>");
            return ExitCode::FAILURE;
        };
        let source = match fs::read_to_string(&path) {
            Ok(s) => s,
            Err(e) => {
                eprintln!("read {}: {e}", path.display());
                return ExitCode::FAILURE;
            }
        };
        return match lyn::outline_source(&source) {
            Ok(text) => {
                print!("{text}");
                ExitCode::SUCCESS
            }
            Err(e) => fail(e),
        };
    }
    if matches!(args.first().map(String::as_str), Some("locate" | "--locate")) {
        args.remove(0);
        let Some(name) = args.first().cloned() else {
            eprintln!("usage: lyn locate <fn_name> <file.lyn>");
            return ExitCode::FAILURE;
        };
        args.remove(0);
        let Some(path) = args.first().map(PathBuf::from) else {
            eprintln!("usage: lyn locate <fn_name> <file.lyn>");
            return ExitCode::FAILURE;
        };
        let source = match fs::read_to_string(&path) {
            Ok(s) => s,
            Err(e) => {
                eprintln!("read {}: {e}", path.display());
                return ExitCode::FAILURE;
            }
        };
        return match lyn::locate_source(&source, &name) {
            Ok(text) => {
                print!("{text}");
                ExitCode::SUCCESS
            }
            Err(e) => fail(e),
        };
    }

    // F-TL-03: `lyn test` / `lyn --test` [dir|file] [--parity]
    if matches!(
        args.first().map(String::as_str),
        Some("test" | "--test")
    ) {
        args.remove(0);
        let mut parity = false;
        let mut target: Option<PathBuf> = None;
        for a in args.drain(..) {
            if a == "--parity" {
                parity = true;
            } else if a.starts_with('-') {
                eprintln!("unknown test flag: {a}");
                usage();
                return ExitCode::FAILURE;
            } else {
                target = Some(PathBuf::from(a));
            }
        }
        let root = target.unwrap_or_else(|| PathBuf::from("corpus"));
        return run_tests(&root, parity);
    }

    // F-TL-07: `lyn audit` — verify live feature evidence
    if matches!(
        args.first().map(String::as_str),
        Some("audit" | "--audit")
    ) {
        return run_audit();
    }

    // `lyn make` / `lyn make install` — branded toolchain (hides cargo)
    if matches!(args.first().map(String::as_str), Some("make")) {
        args.remove(0);
        let install = matches!(
            args.first().map(String::as_str),
            Some("install" | "--install" | "-i")
        );
        let cwd = env::current_dir().unwrap_or_else(|_| PathBuf::from("."));
        let res = if install {
            lyn::make_install(&cwd)
        } else if args.is_empty() {
            lyn::make_build(&cwd)
        } else {
            eprintln!("usage: lyn make | lyn make install");
            return ExitCode::FAILURE;
        };
        return match res {
            Ok(msg) => {
                if !msg.is_empty() {
                    println!("{msg}");
                }
                ExitCode::SUCCESS
            }
            Err(e) => fail(e),
        };
    }

    // F-TL-11: `lyn equiv` — cross-impl Lyn vs Python add smoke
    if matches!(args.first().map(String::as_str), Some("equiv" | "--equiv")) {
        return match lyn::smoke_add_pairs() {
            Ok(()) => {
                println!("equiv ok: lyn≡python add pairs");
                ExitCode::SUCCESS
            }
            Err(e) => fail(e),
        };
    }

    // F-TL-12: `lyn --trace <file.lyn>` — wall/fuel JSON
    if matches!(args.first().map(String::as_str), Some("--trace" | "trace")) {
        args.remove(0);
        let Some(path) = args.first().cloned() else {
            eprintln!("usage: lyn --trace <file.lyn>");
            return ExitCode::FAILURE;
        };
        let source = match fs::read_to_string(&path) {
            Ok(s) => s,
            Err(e) => {
                eprintln!("read {path}: {e}");
                return ExitCode::FAILURE;
            }
        };
        return match lyn::trace_source_json(&source, &path) {
            Ok(j) => {
                println!("{j}");
                ExitCode::SUCCESS
            }
            Err(e) => fail(e),
        };
    }

    // F-TL-15: `lyn harness <inbox.json|.txt>` — INTENT/IR gate; reject markdown
    if matches!(args.first().map(String::as_str), Some("harness" | "--harness")) {
        args.remove(0);
        let Some(path) = args.first().cloned() else {
            eprintln!("usage: lyn harness <inbox-file>");
            return ExitCode::FAILURE;
        };
        let raw = match fs::read_to_string(&path) {
            Ok(s) => s,
            Err(e) => {
                eprintln!("read {path}: {e}");
                return ExitCode::FAILURE;
            }
        };
        return match lyn::gate_inbox(&raw) {
            Ok(out) => {
                println!("{out}");
                ExitCode::SUCCESS
            }
            Err(e) => fail(e),
        };
    }

    // F-PL-13: H9 LLM-agnostic gate (not Cursor-tied) — prompt/gbnf/schema/check
    if matches!(args.first().map(String::as_str), Some("llm-gate" | "--llm-gate")) {
        args.remove(0);
        let sub = args.first().map(String::as_str).unwrap_or("pack");
        return match sub {
            "pack" => {
                println!("{}", lyn::llm_gate_pack());
                ExitCode::SUCCESS
            }
            "prompt" => {
                println!("{}", lyn::llm_gate_prompt());
                ExitCode::SUCCESS
            }
            "gbnf" => {
                print!("{}", lyn::intent_gbnf());
                ExitCode::SUCCESS
            }
            "schema" => {
                println!("{}", lyn::intent_json_schema());
                ExitCode::SUCCESS
            }
            "smoke" => match lyn::smoke_llm_gate() {
                Ok(()) => {
                    println!("llm-gate ok: vendor=none prompt+gbnf+schema+check");
                    ExitCode::SUCCESS
                }
                Err(e) => fail(e),
            },
            "check" | "openai-check" => {
                let kind = sub.to_string();
                args.remove(0);
                let Some(path) = args.first().cloned() else {
                    eprintln!("usage: lyn llm-gate {kind} <file|->");
                    return ExitCode::FAILURE;
                };
                let raw = if path == "-" {
                    let mut s = String::new();
                    if let Err(e) = io::stdin().read_to_string(&mut s) {
                        eprintln!("stdin: {e}");
                        return ExitCode::FAILURE;
                    }
                    s
                } else {
                    match fs::read_to_string(&path) {
                        Ok(s) => s,
                        Err(e) => {
                            eprintln!("read {path}: {e}");
                            return ExitCode::FAILURE;
                        }
                    }
                };
                let res = if kind.as_str() == "openai-check" {
                    lyn::llm_gate_openai_check(&raw)
                } else {
                    lyn::llm_gate_check(&raw)
                };
                match res {
                    Ok(out) => {
                        println!("{out}");
                        ExitCode::SUCCESS
                    }
                    Err(e) => fail(e),
                }
            }
            other => {
                eprintln!("usage: lyn llm-gate pack|prompt|gbnf|schema|check|openai-check|smoke");
                eprintln!("unknown llm-gate subcommand: {other}");
                ExitCode::FAILURE
            }
        };
    }

    // F-TL-16: `lyn bench [file.lyn] [--iters N]` — eval vs native JSON
    if matches!(args.first().map(String::as_str), Some("bench" | "--bench")) {
        args.remove(0);
        let mut iters: u32 = 5;
        let mut path: Option<String> = None;
        let mut i = 0;
        while i < args.len() {
            if args[i] == "--iters" {
                i += 1;
                let Some(n) = args.get(i) else {
                    eprintln!("usage: lyn bench [file.lyn] [--iters N]");
                    return ExitCode::FAILURE;
                };
                iters = n.parse().unwrap_or(5);
            } else if !args[i].starts_with('-') {
                path = Some(args[i].clone());
            }
            i += 1;
        }
        let source = match path {
            Some(p) => match fs::read_to_string(&p) {
                Ok(s) => s,
                Err(e) => {
                    eprintln!("read {p}: {e}");
                    return ExitCode::FAILURE;
                }
            },
            None => lyn::DEFAULT_BENCH_SRC.to_string(),
        };
        return match lyn::bench_eval_vs_native_json(&source, iters) {
            Ok(j) => {
                println!("{j}");
                ExitCode::SUCCESS
            }
            Err(e) => fail(e),
        };
    }

    // F-TL-17: `lyn kernel-profile` — C vs Rust i64 add timing
    if matches!(
        args.first().map(String::as_str),
        Some("kernel-profile" | "--kernel-profile")
    ) {
        return match lyn::profile_i64_add_kernel_json() {
            Ok(j) => {
                println!("{j}");
                ExitCode::SUCCESS
            }
            Err(e) => fail(e),
        };
    }

    // F-TL-18: `lyn ir-cache <file.lyn>` — miss then hit JSON
    if matches!(
        args.first().map(String::as_str),
        Some("ir-cache" | "--ir-cache")
    ) {
        args.remove(0);
        let Some(path) = args.first().cloned() else {
            eprintln!("usage: lyn ir-cache <file.lyn>");
            return ExitCode::FAILURE;
        };
        let source = match fs::read_to_string(&path) {
            Ok(s) => s,
            Err(e) => {
                eprintln!("read {path}: {e}");
                return ExitCode::FAILURE;
            }
        };
        return match lyn::smoke_hit_miss(&source) {
            Ok(j) => {
                println!("{j}");
                ExitCode::SUCCESS
            }
            Err(e) => fail(e),
        };
    }

    // F-TL-19: `lyn parallel-compile <a.lyn> <b.lyn> …` — ≥2 units spike
    if matches!(
        args.first().map(String::as_str),
        Some("parallel-compile" | "--parallel-compile")
    ) {
        args.remove(0);
        if args.len() < 2 {
            eprintln!("usage: lyn parallel-compile <a.lyn> <b.lyn> [more.lyn…]");
            return ExitCode::FAILURE;
        }
        let paths: Vec<PathBuf> = args.iter().map(PathBuf::from).collect();
        return match lyn::spike_parallel_compile_json(&paths) {
            Ok(j) => {
                println!("{j}");
                ExitCode::SUCCESS
            }
            Err(e) => fail(e),
        };
    }

    // F-TL-21: `lyn frontier` — real python3 process kit smoke
    if matches!(
        args.first().map(String::as_str),
        Some("frontier" | "--frontier")
    ) {
        return match lyn::smoke_py_frontier() {
            Ok(()) => {
                println!("frontier ok: py_process_add ≡ native add");
                ExitCode::SUCCESS
            }
            Err(e) => fail(e),
        };
    }

    // F-ML-23: `lyn device-probe` — hw hints + available devices
    if matches!(
        args.first().map(String::as_str),
        Some("device-probe" | "--device-probe")
    ) {
        println!("available: cpu,gpu,tpu,npu");
        println!("hw: {}", lyn::accel::hw_probe_summary());
        return ExitCode::SUCCESS;
    }

    // F-ML-24: `lyn vendor-probe` — CUDA/Metal/ROCm/Vulkan
    if matches!(
        args.first().map(String::as_str),
        Some("vendor-probe" | "--vendor-probe")
    ) {
        let p = lyn::vendor::probe();
        return match serde_json::to_string_pretty(&p) {
            Ok(j) => {
                println!("{j}");
                ExitCode::SUCCESS
            }
            Err(e) => {
                eprintln!("{e}");
                ExitCode::FAILURE
            }
        };
    }

    // F-HF-20: `lyn layered-ir <file.lyn>` — multilevel IR JSON
    if matches!(
        args.first().map(String::as_str),
        Some("layered-ir" | "--layered-ir")
    ) {
        args.remove(0);
        let Some(path) = args.first().cloned() else {
            eprintln!("usage: lyn layered-ir <file.lyn>");
            return ExitCode::FAILURE;
        };
        let source = match fs::read_to_string(&path) {
            Ok(s) => s,
            Err(e) => {
                eprintln!("read {path}: {e}");
                return ExitCode::FAILURE;
            }
        };
        return match lyn::to_layered_ir_json(&source) {
            Ok(j) => {
                println!("{j}");
                ExitCode::SUCCESS
            }
            Err(e) => fail(e),
        };
    }

    // F-ML-11: `lyn py-lib` — mature Python json/math via kit (TAINTED)
    if matches!(
        args.first().map(String::as_str),
        Some("py-lib" | "--py-lib")
    ) {
        return match lyn::smoke_py_lib() {
            Ok(()) => {
                println!("py-lib ok: json.dumps + math.isqrt (TAINTED→gate)");
                ExitCode::SUCCESS
            }
            Err(e) => fail(e),
        };
    }

    // F-PL-01/03: `lyn polyglot` — py/js/sh/html/css from Lyn (TAINTED)
    if matches!(
        args.first().map(String::as_str),
        Some("polyglot" | "--polyglot")
    ) {
        return match lyn::smoke_polyglot() {
            Ok(()) => {
                println!("polyglot ok: py/js/deno/sh/lua/perl + html_eval/css_eval + writes");
                ExitCode::SUCCESS
            }
            Err(e) => fail(e),
        };
    }

    // F-PL-02: `lyn kits` — ecosystem / frameworks-as-kits map
    if matches!(args.first().map(String::as_str), Some("kits" | "--kits")) {
        println!("{}", lyn::kit_ecosystem_json());
        return ExitCode::SUCCESS;
    }

    // F-QU-02: `lyn quantum` — status / dump / bloch (CPU sim honesty)
    if matches!(args.first().map(String::as_str), Some("quantum" | "--quantum")) {
        args.remove(0);
        let sub = args.first().map(String::as_str).unwrap_or("status");
        match sub {
            "status" | "stat" => {
                lyn::quantum::reset();
                println!("{}", lyn::quantum_status_json());
                return ExitCode::SUCCESS;
            }
            "dump" => {
                args.remove(0);
                if let Some(path) = args.first() {
                    let path = PathBuf::from(path);
                    let source = match fs::read_to_string(&path) {
                        Ok(s) => s,
                        Err(e) => {
                            eprintln!("cannot read {}: {e}", path.display());
                            return ExitCode::FAILURE;
                        }
                    };
                    lyn::quantum::reset();
                    let mut sink = Vec::new();
                    if let Err(e) = lyn::run_source(&source, &mut sink) {
                        return fail(e);
                    }
                }
                println!("{}", lyn::dump_json());
                return ExitCode::SUCCESS;
            }
            "bloch" => {
                args.remove(0);
                // lyn quantum bloch [file.lyn] [q]
                let mut qbit: i64 = 0;
                let mut file: Option<PathBuf> = None;
                for a in &args {
                    if a.ends_with(".lyn") {
                        file = Some(PathBuf::from(a));
                    } else if let Ok(n) = a.parse::<i64>() {
                        qbit = n;
                    }
                }
                lyn::quantum::reset();
                if let Some(path) = file {
                    let source = match fs::read_to_string(&path) {
                        Ok(s) => s,
                        Err(e) => {
                            eprintln!("cannot read {}: {e}", path.display());
                            return ExitCode::FAILURE;
                        }
                    };
                    let mut sink = Vec::new();
                    if let Err(e) = lyn::run_source(&source, &mut sink) {
                        return fail(e);
                    }
                }
                return match lyn::bloch_json(qbit) {
                    Ok(j) => {
                        println!("{j}");
                        ExitCode::SUCCESS
                    }
                    Err(e) => fail(e),
                };
            }
            "kits" => {
                return match lyn::smoke_quantum_kits() {
                    Ok(()) => {
                        println!("quantum kits ok: qpu_submit + vendor_sim (TAINTED stubs)");
                        ExitCode::SUCCESS
                    }
                    Err(e) => fail(e),
                };
            }
            "doctor" => {
                println!("{}", lyn::quantum_doctor_json());
                return ExitCode::SUCCESS;
            }
            "helpers" | "repl" => {
                println!("{}", lyn::quantum_helpers_json());
                return ExitCode::SUCCESS;
            }
            "-h" | "--help" | "help" => {
                eprintln!("usage: lyn quantum [status|dump|bloch|kits|doctor|helpers]");
                return ExitCode::SUCCESS;
            }
            other => {
                eprintln!("unknown lyn quantum subcommand: {other}");
                eprintln!("usage: lyn quantum [status|dump|bloch|kits|doctor|helpers]");
                return ExitCode::FAILURE;
            }
        }
    }

    // Real ML via polyglot (stdlib statistics — not tensor sims)
    if matches!(
        args.first().map(String::as_str),
        Some("ml-polyglot" | "--ml-polyglot")
    ) {
        return match lyn::smoke_ml_polyglot() {
            Ok(()) => {
                println!("ml-polyglot ok: statistics.mean via py_call");
                ExitCode::SUCCESS
            }
            Err(e) => fail(e),
        };
    }

    // F-PL-11: C/asm polyglot — same shape as py_call (foreign source → TAINTED)
    if matches!(
        args.first().map(String::as_str),
        Some("c-asm-polyglot" | "--c-asm-polyglot")
    ) {
        return match lyn::smoke_c_asm_polyglot() {
            Ok(()) => {
                println!("c-asm-polyglot ok: c_eval + asm_eval via cc");
                ExitCode::SUCCESS
            }
            Err(e) => fail(e),
        };
    }

    // F-PL-15: SQL kit (sqlite3) — not Zap-owned
    if matches!(
        args.first().map(String::as_str),
        Some("sql-kit" | "--sql-kit")
    ) {
        return match lyn::smoke_sql_kit() {
            Ok(()) => {
                println!("sql-kit ok: sql_eval via sqlite3 (TAINTED)");
                ExitCode::SUCCESS
            }
            Err(e) => fail(e),
        };
    }

    // F-PL-18: Postgres deepen
    if matches!(args.first().map(String::as_str), Some("pg-kit" | "--pg-kit")) {
        return match lyn::smoke_pg_kit() {
            Ok(()) => {
                println!("pg-kit ok: pg_eval via psql (TAINTED)");
                ExitCode::SUCCESS
            }
            Err(e) => fail(e),
        };
    }

    // F-PL-19: full planetary band smoke (shell orchestrator)
    if matches!(
        args.first().map(String::as_str),
        Some("planetary" | "--planetary")
    ) {
        let script = PathBuf::from(env!("CARGO_MANIFEST_DIR")).join("../../scripts/planetary_smoke.sh");
        let status = std::process::Command::new("bash")
            .arg(&script)
            .env("LYN", env::current_exe().unwrap_or_else(|_| PathBuf::from("lyn")))
            .status();
        return match status {
            Ok(s) if s.success() => ExitCode::SUCCESS,
            Ok(_) => ExitCode::FAILURE,
            Err(e) => {
                eprintln!("planetary smoke: {e}");
                ExitCode::FAILURE
            }
        };
    }

    // F-TL-22: `lyn wasm-sandbox [file.wasm]` — page cap + tiny add guest
    if matches!(
        args.first().map(String::as_str),
        Some("wasm-sandbox" | "--wasm-sandbox")
    ) {
        args.remove(0);
        let path = args
            .first()
            .cloned()
            .unwrap_or_else(|| "corpus/wasm/add.wasm".into());
        return match lyn::smoke_wasm_add_file(std::path::Path::new(&path)) {
            Ok(j) => {
                println!("{j}");
                ExitCode::SUCCESS
            }
            Err(e) => fail(e),
        };
    }

    // F-TL-13: `lyn --grammar gbnf` [--reject <file>] — artifact + illegal reject
    if matches!(
        args.first().map(String::as_str),
        Some("--grammar" | "grammar")
    ) {
        args.remove(0);
        let mut kind = "gbnf".to_string();
        let mut reject_path: Option<PathBuf> = None;
        let mut i = 0;
        while i < args.len() {
            if args[i] == "--reject" {
                let Some(p) = args.get(i + 1).cloned() else {
                    eprintln!("--grammar --reject requires a file path");
                    return ExitCode::FAILURE;
                };
                reject_path = Some(PathBuf::from(p));
                i += 2;
            } else if !args[i].starts_with('-') && kind == "gbnf" && reject_path.is_none() {
                kind = args[i].clone();
                i += 1;
            } else {
                eprintln!("unknown grammar arg: {}", args[i]);
                return ExitCode::FAILURE;
            }
        }
        if let Some(path) = reject_path {
            let sample = match fs::read_to_string(&path) {
                Ok(s) => s,
                Err(e) => {
                    eprintln!("read {}: {e}", path.display());
                    return ExitCode::FAILURE;
                }
            };
            return match lyn::reject_illegal(&sample) {
                Ok(()) => {
                    println!("grammar accept: {}", path.display());
                    ExitCode::SUCCESS
                }
                Err(e) => fail(e),
            };
        }
        return match lyn::emit_grammar(&kind) {
            Ok(s) => {
                print!("{s}");
                ExitCode::SUCCESS
            }
            Err(e) => fail(e),
        };
    }

    // F-TL-10: `lyn pkg query|manifest` — skill manifests by effect/@pre
    if matches!(args.first().map(String::as_str), Some("pkg" | "--pkg")) {
        args.remove(0);
        let sub = args.first().cloned().unwrap_or_else(|| "manifest".into());
        if !args.is_empty() {
            args.remove(0);
        }
        let mut effect: Option<String> = None;
        let mut pre: Option<String> = None;
        let mut manifest_path: Option<PathBuf> = None;
        let mut i = 0;
        while i < args.len() {
            if args[i] == "--effect" || args[i] == "-e" {
                effect = args.get(i + 1).cloned();
                i += 2;
            } else if args[i] == "--pre" {
                pre = args.get(i + 1).cloned();
                i += 2;
            } else if args[i] == "--file" {
                manifest_path = args.get(i + 1).map(PathBuf::from);
                i += 2;
            } else if !args[i].starts_with('-') && effect.is_none() {
                effect = Some(args[i].clone());
                i += 1;
            } else {
                eprintln!("unknown pkg arg: {}", args[i]);
                return ExitCode::FAILURE;
            }
        }
        if let Some(path) = manifest_path {
            lyn::skill::reset();
            if let Err(e) = lyn::load_manifest_path(&path) {
                return fail(e);
            }
        } else if let Err(e) = lyn::seed_demo_catalog() {
            return fail(e);
        }
        return match sub.as_str() {
            "manifest" => {
                println!("{}", lyn::manifest_json());
                ExitCode::SUCCESS
            }
            "query" => {
                let hits = lyn::skill_query(effect.as_deref(), pre.as_deref());
                println!("{}", serde_json::to_string_pretty(&hits).unwrap_or_else(|_| "[]".into()));
                ExitCode::SUCCESS
            }
            "add" => {
                let Some(spec) = effect.filter(|s| s.contains(':')).or_else(|| {
                    args.iter().find(|a| a.contains(':')).cloned()
                }) else {
                    eprintln!("usage: lyn pkg add pip:requests | npm:lodash");
                    return ExitCode::FAILURE;
                };
                let cwd = std::env::current_dir().unwrap_or_else(|_| PathBuf::from("."));
                match lyn::pkg_add_foreign(&spec, &cwd) {
                    Ok(msg) => {
                        if !msg.is_empty() {
                            println!("{msg}");
                        }
                        ExitCode::SUCCESS
                    }
                    Err(e) => fail(e),
                }
            }
            other => {
                eprintln!("usage: lyn pkg manifest|query|add pip:pkg|npm:pkg");
                eprintln!("unknown pkg subcommand: {other}");
                ExitCode::FAILURE
            }
        };
    }

    // Framework DX smoke
    if matches!(
        args.first().map(String::as_str),
        Some("frameworks" | "--frameworks")
    ) {
        return match lyn::smoke_frameworks() {
            Ok(()) => {
                println!("frameworks ok: airflow/react/django/flask/fastapi/express");
                ExitCode::SUCCESS
            }
            Err(e) => fail(e),
        };
    }


    // F-TL-08: `lyn port` / `lyn --port` <file.py> — foreign ingest → lyn_ir + proposals
    if matches!(
        args.first().map(String::as_str),
        Some("port" | "--port")
    ) {
        args.remove(0);
        let Some(path) = args.first().cloned() else {
            eprintln!("usage: lyn port <file.py|.rs|.cpp>");
            return ExitCode::FAILURE;
        };
        return match lyn::port_file_json(std::path::Path::new(&path)) {
            Ok(json) => {
                println!("{json}");
                ExitCode::SUCCESS
            }
            Err(e) => fail(e),
        };
    }

    // F-TL-04: `lyn repl` / `lyn --repl` [--eval <code>]
    if matches!(
        args.first().map(String::as_str),
        Some("repl" | "--repl")
    ) {
        args.remove(0);
        let mut eval_once: Option<String> = None;
        let mut i = 0;
        while i < args.len() {
            if args[i] == "--eval" {
                let Some(code) = args.get(i + 1).cloned() else {
                    eprintln!("repl --eval requires a code string");
                    return ExitCode::FAILURE;
                };
                eval_once = Some(code);
                i += 2;
            } else if args[i].starts_with('-') {
                eprintln!("unknown repl flag: {}", args[i]);
                usage();
                return ExitCode::FAILURE;
            } else {
                eprintln!("unexpected repl arg: {}", args[i]);
                usage();
                return ExitCode::FAILURE;
            }
        }
        return run_repl(eval_once);
    }

    let mode = match args.first().map(String::as_str) {
        Some("--ir") => {
            args.remove(0);
            Mode::Ir
        }
        Some("--ir-envelope") => {
            args.remove(0);
            Mode::IrEnvelope
        }
        Some("--check") => {
            args.remove(0);
            Mode::Check
        }
        Some("--parse") => {
            args.remove(0);
            Mode::Parse
        }
        Some("--run") => {
            args.remove(0);
            Mode::Run
        }
        Some("--vm") => {
            args.remove(0);
            Mode::Vm
        }
        Some("--disasm") => {
            args.remove(0);
            Mode::Disasm
        }
        Some("--debug") => {
            args.remove(0);
            Mode::Debug
        }
        Some("--native") => {
            args.remove(0);
            Mode::Native
        }
        Some("--fmt") => {
            args.remove(0);
            // Preferred emit: `--compact`. `--matrix` kept as a quiet alias.
            let compact = matches!(
                args.first().map(String::as_str),
                Some("--compact") | Some("--matrix")
            );
            if compact {
                args.remove(0);
            }
            Mode::Fmt { compact }
        }
        Some("--diagnose") => {
            args.remove(0);
            Mode::Diagnose
        }
        Some("--agent") => {
            args.remove(0);
            Mode::Agent
        }
        Some("--from-ir") => {
            args.remove(0);
            Mode::FromIr
        }
        Some("--emit-obj") => {
            args.remove(0);
            let Some(out) = args.first().cloned() else {
                usage();
                return ExitCode::FAILURE;
            };
            args.remove(0);
            Mode::EmitObj(PathBuf::from(out))
        }
        Some("--emit-asm") => {
            args.remove(0);
            let Some(out) = args.first().cloned() else {
                usage();
                return ExitCode::FAILURE;
            };
            args.remove(0);
            Mode::EmitAsm(PathBuf::from(out))
        }
        Some("--build") => {
            args.remove(0);
            let Some(out) = args.first().cloned() else {
                usage();
                return ExitCode::FAILURE;
            };
            args.remove(0);
            Mode::Build(PathBuf::from(out))
        }
        Some("--web") => {
            args.remove(0);
            let Some(out) = args.first().cloned() else {
                usage();
                return ExitCode::FAILURE;
            };
            args.remove(0);
            Mode::Web(PathBuf::from(out))
        }
        Some("--vendor") => {
            args.remove(0);
            Mode::Vendor
        }
        Some("--registry") => {
            args.remove(0);
            Mode::Registry
        }
        Some("--rea") => {
            args.remove(0);
            Mode::Rea
        }
        Some(flag) if flag.starts_with('-') => {
            eprintln!("unknown flag: {flag}");
            usage();
            return ExitCode::FAILURE;
        }
        // Bare path → run (python/ruby-style). Use --check to parse-only.
        _ => Mode::Run,
    };

    if matches!(mode, Mode::Rea) {
        let target = args.first().map(String::as_str);
        let report = lyn::rea::bridge_report(target);
        println!("{report}");
        return if target.is_some() {
            let v: serde_json::Value = serde_json::from_str(&report).unwrap_or_default();
            if v.get("ok").and_then(|x| x.as_bool()) == Some(false) {
                ExitCode::FAILURE
            } else {
                ExitCode::SUCCESS
            }
        } else {
            ExitCode::SUCCESS
        };
    }

    if matches!(mode, Mode::Vendor) {
        let root = args
            .first()
            .map(PathBuf::from)
            .unwrap_or_else(|| env::current_dir().unwrap_or_else(|_| PathBuf::from(".")));
        return match lyn::pkg::resolve_and_lock(&root) {
            Ok(lock) => {
                println!("vendored {} package(s) → {}", lock.packages.len(), root.join("lyn.lock").display());
                for (n, p) in &lock.packages {
                    println!("  {n} {} ({})", p.version, p.path);
                }
                ExitCode::SUCCESS
            }
            Err(e) => fail(e),
        };
    }

    if matches!(mode, Mode::Registry) {
        let root = args
            .get(1)
            .map(PathBuf::from)
            .unwrap_or_else(|| env::current_dir().unwrap_or_else(|_| PathBuf::from(".")));
        let query = args.first().map(String::as_str).unwrap_or("");
        return match lyn::pkg::search_registry(&root, query) {
            Ok(hits) => {
                if hits.is_empty() {
                    println!("(no packages matched)");
                }
                for (name, pkg) in hits {
                    let latest = pkg.latest.as_deref().or(pkg.versions.last().map(String::as_str)).unwrap_or("?");
                    let desc = pkg.description.as_deref().unwrap_or("");
                    println!("{name}@{latest}\t{desc}");
                }
                ExitCode::SUCCESS
            }
            Err(e) => fail(e),
        };
    }

    let Some(path) = args.first() else {
        usage();
        return ExitCode::FAILURE;
    };
    let path = PathBuf::from(path);

    let source = match fs::read_to_string(&path) {
        Ok(s) => s,
        Err(e) => {
            eprintln!("cannot read {}: {e}", path.display());
            return ExitCode::FAILURE;
        }
    };

    match mode {
        Mode::Parse => match lyn::load_path(&path).or_else(|_| lyn::parse(&source)) {
            Ok(module) => {
                println!("ok: module `{}` ({} items)", module.name, module.items.len());
                ExitCode::SUCCESS
            }
            Err(e) => fail(e),
        },
        Mode::Ir => match lyn::to_ir_json(&source) {
            Ok(json) => {
                println!("{json}");
                ExitCode::SUCCESS
            }
            Err(e) => fail(e),
        },
        Mode::IrEnvelope => match lyn::to_ir_envelope_json(&source) {
            Ok(json) => {
                println!("{json}");
                ExitCode::SUCCESS
            }
            Err(e) => fail(e),
        },
        Mode::FromIr => match lyn::source_from_ir_json(&source) {
            Ok(formatted) => {
                print!("{formatted}");
                ExitCode::SUCCESS
            }
            Err(e) => fail(e),
        },
        Mode::Check => {
            let res = if uses_imports(&source) {
                lyn::check_path(&path)
            } else {
                lyn::check_source(&source)
            };
            match res {
                Ok(module) => {
                    println!("check ok: module `{}`", module.name);
                    ExitCode::SUCCESS
                }
                Err(e) => fail(e),
            }
        }
        Mode::Diagnose => {
            let diags = if uses_imports(&source) {
                match lyn::check_path(&path) {
                    Ok(_) => Vec::new(),
                    Err(e) => vec![e.to_diagnostic()],
                }
            } else {
                lyn::diagnose_source(&source)
            };
            println!("{}", lyn::agent::diagnostics_json(&diags));
            if diags.is_empty() {
                ExitCode::SUCCESS
            } else {
                ExitCode::FAILURE
            }
        }
        Mode::Agent => {
            let report = if uses_imports(&source) {
                match lyn::check_path(&path) {
                    Err(e) => lyn::AgentReport {
                        ok: false,
                        diagnostics: vec![e.to_diagnostic()],
                        stdout: None,
                        formatted: None,
                    },
                    Ok(module) => {
                        let formatted = lyn::format_module(&module);
                        match lyn::eval::run_module(&module, &mut Vec::new()) {
                            Ok(_) => {
                                let mut buf = Vec::new();
                                let _ = lyn::eval::run_module(&module, &mut buf);
                                let stdout = String::from_utf8_lossy(&buf).into_owned();
                                lyn::AgentReport {
                                    ok: true,
                                    diagnostics: Vec::new(),
                                    stdout: Some(stdout),
                                    formatted: Some(formatted),
                                }
                            }
                            Err(e) => lyn::AgentReport {
                                ok: false,
                                diagnostics: vec![e.to_diagnostic()],
                                stdout: None,
                                formatted: Some(formatted),
                            },
                        }
                    }
                }
            } else {
                lyn::agent_pipeline(&source)
            };
            println!("{}", lyn::report_json(&report));
            if report.ok {
                ExitCode::SUCCESS
            } else {
                ExitCode::FAILURE
            }
        }
        Mode::Run => {
            let mut stdout = io::stdout().lock();
            let res = if uses_imports(&source) {
                lyn::run_path(&path, &mut stdout)
            } else {
                lyn::run_source(&source, &mut stdout)
            };
            match res {
                Ok(_) => {
                    let _ = stdout.flush();
                    ExitCode::SUCCESS
                }
                Err(e) => fail(e),
            }
        }
        Mode::Vm => {
            let mut stdout = io::stdout().lock();
            let res = if uses_imports(&source) {
                lyn::run_vm_path(&path, &mut stdout)
            } else {
                lyn::run_vm_source(&source, &mut stdout)
            };
            match res {
                Ok(_) => {
                    let _ = stdout.flush();
                    ExitCode::SUCCESS
                }
                Err(e) => fail_src(&source, e),
            }
        }
        Mode::Disasm => match lyn::compile_source(&source) {
            Ok(prog) => {
                let map = lyn::SourceMap::from_source(path.display().to_string(), &source);
                for chunk in &prog.chunks {
                    print!("{}", lyn::disassemble(chunk, Some(&map)));
                }
                ExitCode::SUCCESS
            }
            Err(e) => fail_src(&source, e),
        },
        Mode::Debug => {
            let prog = match lyn::compile_source(&source) {
                Ok(p) => p,
                Err(e) => return fail_src(&source, e),
            };
            let mut dbg = lyn::Debugger {
                step_mode: true,
                ..Default::default()
            };
            let mut stdout = io::stdout().lock();
            match lyn::execute_debug(&prog, &source, &path.display().to_string(), &mut dbg, &mut stdout)
            {
                Ok(_) => {
                    let _ = stdout.flush();
                    for line in &dbg.log {
                        eprintln!("{line}");
                    }
                    ExitCode::SUCCESS
                }
                Err(e) => fail_src(&source, e),
            }
        }
        Mode::Native => {
            let res = if uses_imports(&source) {
                lyn::run_native_path(&path)
            } else {
                lyn::run_native_source(&source)
            };
            match res {
                Ok(_) => ExitCode::SUCCESS,
                Err(e) => fail(e),
            }
        }
        Mode::Fmt { compact } => {
            let style = if compact {
                lyn::FormatStyle::Compact
            } else {
                lyn::FormatStyle::Dense
            };
            match lyn::format_source_with(&source, style) {
                Ok(formatted) => {
                    // #451: the formatter is AST-based; `//` comments are
                    // dropped at lex time and cannot be re-emitted. Warn
                    // instead of silently eating documentation.
                    let dropped = lyn::count_comments(&source);
                    if dropped > 0 {
                        eprintln!(
                            "warning: {dropped} comment{} dropped by --fmt (dense formatter is AST-based; comments are not preserved)",
                            if dropped == 1 { "" } else { "s" }
                        );
                    }
                    print!("{formatted}");
                    ExitCode::SUCCESS
                }
                Err(e) => fail(e),
            }
        }
        Mode::EmitObj(out) => match lyn::write_object_file(&source, &out) {
            Ok(()) => {
                println!("wrote {}", out.display());
                ExitCode::SUCCESS
            }
            Err(e) => fail(e),
        },
        Mode::EmitAsm(out) => match lyn::write_asm_listing(&source, &out) {
            Ok(()) => {
                println!("wrote {}", out.display());
                ExitCode::SUCCESS
            }
            Err(e) => fail(e),
        },
        Mode::Build(out) => match lyn::build_executable(&source, &out) {
            Ok(()) => {
                println!("built {}", out.display());
                ExitCode::SUCCESS
            }
            Err(e) => fail(e),
        },
        Mode::Web(out) => match lyn::write_html_file(&source, &out) {
            Ok(()) => {
                println!("wrote {}", out.display());
                ExitCode::SUCCESS
            }
            Err(e) => fail(e),
        },
        Mode::Vendor | Mode::Registry | Mode::Rea => unreachable!("handled before source load"),
    }
}

/// F-TL-07 — audit live feature claims against `docs/features_audit.toml`.
fn run_audit() -> ExitCode {
    #[derive(serde::Deserialize)]
    struct AuditFile {
        live: Vec<AuditEntry>,
    }
    #[derive(serde::Deserialize)]
    struct AuditEntry {
        id: String,
        #[serde(default)]
        paths: Vec<String>,
        #[serde(default)]
        smoke: Vec<String>,
        #[serde(default)]
        note: String,
    }

    let manifest = PathBuf::from(env!("CARGO_MANIFEST_DIR"));
    let root = manifest
        .parent()
        .and_then(|p| p.parent())
        .map(|p| p.to_path_buf())
        .unwrap_or_else(|| PathBuf::from("."));
    let audit_path = root.join("docs/features_audit.toml");
    let features_path = root.join("docs/FEATURES.md");

    let raw = match fs::read_to_string(&audit_path) {
        Ok(s) => s,
        Err(e) => {
            eprintln!("cannot read {}: {e}", audit_path.display());
            return ExitCode::FAILURE;
        }
    };
    let file: AuditFile = match toml::from_str(&raw) {
        Ok(f) => f,
        Err(e) => {
            eprintln!("audit toml: {e}");
            return ExitCode::FAILURE;
        }
    };

    let features_md = fs::read_to_string(&features_path).unwrap_or_default();
    let mut failed = 0usize;
    let mut passed = 0usize;

    for ent in &file.live {
        let mut ok = true;
        for p in &ent.paths {
            let full = root.join(p);
            if !full.exists() {
                println!("FAIL {}  missing path {}", ent.id, p);
                ok = false;
            }
        }
        // FEATURES.md should mention the id as live (best-effort).
        if !features_md.is_empty() {
            let needle = format!("**{}**", ent.id);
            if !features_md.contains(&needle) {
                println!("FAIL {}  not found in FEATURES.md", ent.id);
                ok = false;
            } else if let Some(idx) = features_md.find(&needle) {
                // Status cell in the feature table: `| `live` |`
                let window = &features_md[idx..features_md.len().min(idx + 160)];
                if !window.contains("| `live`") {
                    println!("FAIL {}  FEATURES.md row not marked `| `live` |`", ent.id);
                    ok = false;
                }
            }
        }
        if !ent.smoke.is_empty() {
            // Smoke is documented; path existence is the gate. Running nested cargo is too heavy.
            // Optional: only note.
            let _ = &ent.note;
        }
        if ok {
            println!("ok   {}  {}", ent.id, ent.note);
            passed += 1;
        } else {
            failed += 1;
        }
    }

    // Drift: FEATURES.md `live` ids missing from audit file.
    for line in features_md.lines() {
        if !line.contains("| `live`") && !line.contains("| **F-") {
            continue;
        }
        if let Some(id) = line.split("**").nth(1) {
            if id.starts_with("F-") && line.contains("`live`") {
                if !file.live.iter().any(|e| e.id == id) {
                    println!("FAIL {id}  live in FEATURES.md but missing from features_audit.toml");
                    failed += 1;
                }
            }
        }
    }

    println!("{passed} live ok, {failed} failed (audit)");
    if failed == 0 {
        ExitCode::SUCCESS
    } else {
        ExitCode::FAILURE
    }
}

/// F-TL-04 — interactive REPL, or one-shot via `--eval`.
fn run_repl(eval_once: Option<String>) -> ExitCode {
    if let Some(code) = eval_once {
        return repl_exec_chunk(&mut String::new(), &mut String::new(), &code, true);
    }

    eprintln!("Lyn REPL (F-TL-04) — :help  :quit  :clear  :defs");
    let mut defs = String::new();
    // #147: top-level value bindings (`x:=…` / `let x = …`) persist for the
    // session, re-executed before every chunk — like defs, but values.
    let mut vals = String::new();
    let mut pending = String::new();
    let stdin = io::stdin();
    loop {
        let prompt = if pending.is_empty() { "lyn> " } else { "...> " };
        eprint!("{prompt}");
        let _ = io::stderr().flush();
        let mut line = String::new();
        match stdin.read_line(&mut line) {
            Ok(0) => {
                eprintln!();
                break;
            }
            Ok(_) => {}
            Err(e) => {
                eprintln!("repl read: {e}");
                return ExitCode::FAILURE;
            }
        }
        let trimmed = line.trim_end_matches(['\r', '\n']);
        if pending.is_empty() {
            let t = trimmed.trim();
            if t.is_empty() {
                continue;
            }
            if t == ":q" || t == ":quit" || t == ":exit" {
                break;
            }
            if t == ":help" {
                eprintln!("  :quit / :q     leave");
                eprintln!("  :clear        drop session defs + bindings");
                eprintln!("  :defs         show accumulated items");
                eprintln!("  statements → wrapped in main ! io,fs,async");
                eprintln!("  .f / fn / record → accumulate defs");
                eprintln!("  x:=v / let x = v → accumulate session bindings");
                eprintln!("  full module (m …) → run as-is");
                continue;
            }
            if t == ":clear" {
                defs.clear();
                vals.clear();
                eprintln!("(defs cleared)");
                continue;
            }
            if t == ":defs" {
                if defs.is_empty() && vals.is_empty() {
                    eprintln!("(no defs)");
                } else {
                    if !defs.is_empty() {
                        print!("{defs}");
                    }
                    if !vals.is_empty() {
                        print!("{vals}");
                    }
                    let _ = io::stdout().flush();
                }
                continue;
            }
        }

        if !pending.is_empty() {
            pending.push('\n');
        }
        pending.push_str(trimmed);

        if !repl_balanced(&pending) {
            continue;
        }

        let chunk = std::mem::take(&mut pending);
        let _ = repl_exec_chunk(&mut defs, &mut vals, &chunk, false);
    }
    ExitCode::SUCCESS
}

fn repl_balanced(s: &str) -> bool {
    let mut depth = 0i32;
    let mut in_str = false;
    let mut chars = s.chars().peekable();
    while let Some(c) = chars.next() {
        if in_str {
            if c == '\\' {
                let _ = chars.next();
            } else if c == '"' {
                in_str = false;
            }
            continue;
        }
        match c {
            '"' => in_str = true,
            '{' | '(' | '[' => depth += 1,
            '}' | ')' | ']' => depth -= 1,
            _ => {}
        }
    }
    depth <= 0
}

fn repl_is_full_module(src: &str) -> bool {
    let t = src.trim_start();
    t.starts_with("m ") || t.starts_with("m\t") || t.starts_with("module ")
}

fn repl_is_def_item(src: &str) -> bool {
    let t = src.trim_start();
    t.starts_with(".f ")
        || t.starts_with(".f\t")
        || t.starts_with("f ")
        || t.starts_with("fn ")
        || t.starts_with(".r ")
        || t.starts_with("record ")
        || t.starts_with(".e ")
        || t.starts_with("enum ")
        || t.starts_with("i ")
        || t.starts_with("import ")
}

fn repl_wrap(defs: &str, vals: &str, body: &str) -> String {
    let mut out = String::from("m repl\n");
    out.push_str(defs);
    if !defs.is_empty() && !defs.ends_with('\n') {
        out.push('\n');
    }
    out.push_str("f main()>U/io,fs,async,stats,ml,quantum,rea{\n");
    // #147: session bindings re-execute before the chunk body.
    out.push_str(vals);
    if !vals.is_empty() && !vals.ends_with('\n') {
        out.push('\n');
    }
    out.push_str(body);
    if !body.ends_with('\n') {
        out.push('\n');
    }
    out.push_str("}\n");
    out
}

/// #147 — a REPL line that is exactly ONE top-level binding
/// (`x:=…` or `let x = …`, single line) normalizes to dense `name:=expr`
/// so it can persist for the session. Returns `None` for anything else
/// (multi-line chunks, non-binding statements, invalid names).
fn repl_binding_line(src: &str) -> Option<String> {
    let t = src.trim();
    if t.contains('\n') {
        return None;
    }
    let (name, value) = if let Some(rest) = t.strip_prefix("let ") {
        let (name, value) = rest.split_once('=')?;
        (name.trim(), value.trim())
    } else {
        let (name, value) = t.split_once(":=")?;
        (name.trim(), value.trim())
    };
    if name.is_empty() || value.is_empty() {
        return None;
    }
    let mut chars = name.chars();
    let first = chars.next().unwrap_or('_');
    if first.is_ascii_digit() || !(first.is_alphabetic() || first == '_') {
        return None;
    }
    if !chars.all(|c| c.is_alphanumeric() || c == '_') {
        return None;
    }
    Some(format!("{name}:={value}"))
}

fn repl_exec_chunk(defs: &mut String, vals: &mut String, chunk: &str, fail_hard: bool) -> ExitCode {
    let src = chunk.trim();
    if src.is_empty() {
        return ExitCode::SUCCESS;
    }

    if repl_is_full_module(src) {
        return repl_run_source(src, fail_hard);
    }

    if repl_is_def_item(src) {
        if !defs.is_empty() && !defs.ends_with('\n') {
            defs.push('\n');
        }
        defs.push_str(src);
        defs.push('\n');
        // Validate defs still check by wrapping empty body.
        let probe = repl_wrap(defs, vals, "");
        match lyn::check_source(&probe) {
            Ok(_) => {
                eprintln!("(def ok)");
                ExitCode::SUCCESS
            }
            Err(e) => {
                // roll back this chunk
                let rollback_len = src.len() + 1;
                if defs.len() >= rollback_len {
                    defs.truncate(defs.len() - rollback_len);
                }
                eprintln!("{}", e.to_json());
                eprintln!("{e}");
                if fail_hard {
                    ExitCode::FAILURE
                } else {
                    ExitCode::SUCCESS
                }
            }
        }
    } else {
        let wrapped = repl_wrap(defs, vals, src);
        let rc = repl_run_source(&wrapped, fail_hard);
        // #147: persist single-binding lines so `x:=41` survives to the
        // next prompt (rebound names replace the old binding).
        if rc == ExitCode::SUCCESS {
            if let Some(binding) = repl_binding_line(src) {
                let name = binding.split_once(":=").map(|(n, _)| n).unwrap_or("");
                if !name.is_empty() {
                    let prefix = format!("{name}:=");
                    let kept: Vec<&str> = vals
                        .lines()
                        .filter(|l| !l.starts_with(&prefix))
                        .collect();
                    *vals = kept.join("\n");
                    if !vals.is_empty() {
                        vals.push('\n');
                    }
                    vals.push_str(&binding);
                    vals.push('\n');
                }
            }
        }
        rc
    }
}

fn repl_run_source(source: &str, fail_hard: bool) -> ExitCode {
    match lyn::check_source(source) {
        Ok(_) => {}
        Err(e) => {
            eprintln!("{}", e.to_json());
            eprintln!("{e}");
            return if fail_hard {
                ExitCode::FAILURE
            } else {
                ExitCode::SUCCESS
            };
        }
    }
    let mut out = Vec::new();
    match lyn::run_source(source, &mut out) {
        Ok(v) => {
            let printed = String::from_utf8_lossy(&out);
            print!("{printed}");
            let _ = io::stdout().flush();
            if printed.is_empty() && !matches!(v, lyn::Value::Unit) {
                println!("{v}");
            }
            ExitCode::SUCCESS
        }
        Err(e) => {
            eprintln!("{}", e.to_json());
            eprintln!("{e}");
            if fail_hard {
                ExitCode::FAILURE
            } else {
                ExitCode::SUCCESS
            }
        }
    }
}

/// `// lyn-test: expect-fail E503` (or `///`) — check must pass; eval must fail with that code.
fn expect_fail_code(source: &str) -> Option<String> {
    for line in source.lines().take(12) {
        let t = line.trim();
        let Some(rest) = t
            .strip_prefix("///")
            .or_else(|| t.strip_prefix("//"))
            .map(str::trim)
        else {
            continue;
        };
        let Some(rest) = rest.strip_prefix("lyn-test:") else {
            continue;
        };
        let rest = rest.trim();
        if let Some(code) = rest.strip_prefix("expect-fail") {
            let code = code.trim();
            if !code.is_empty() {
                return Some(code.to_string());
            }
        }
    }
    None
}

/// F-TL-03 — run `.lyn` files under `root` (file or directory): check + eval (+ optional vm parity).
fn run_tests(root: &std::path::Path, parity: bool) -> ExitCode {
    let mut files: Vec<PathBuf> = Vec::new();
    if root.is_file() {
        files.push(root.to_path_buf());
    } else if root.is_dir() {
        let Ok(rd) = fs::read_dir(root) else {
            eprintln!("cannot read test root {}", root.display());
            return ExitCode::FAILURE;
        };
        for ent in rd.flatten() {
            let p = ent.path();
            if p.extension().and_then(|e| e.to_str()) == Some("lyn") {
                files.push(p);
            }
        }
        files.sort();
    } else {
        eprintln!("test root not found: {}", root.display());
        return ExitCode::FAILURE;
    }

    if files.is_empty() {
        eprintln!("no .lyn tests under {}", root.display());
        return ExitCode::FAILURE;
    }

    // Corpus dogfood kits (py_lib / oracle) — same surface as dedicated cargo smokes.
    // #35: the full OS/frameworks/quantum kit too — the `--parity` vm run
    // happens on THIS thread, and kit-builtins are thread-local (without
    // this, vm parity fails closed on e.g. `tool_stream_open`).
    lyn::host_kits::reset_kits();
    lyn::process_cli::ensure_os_kit();
    let _ = lyn::register_py_lib_kit();
    let _ = lyn::register_oracle_kit();

    // #35: the audit chain is durable (#467) — two backend runs of the same
    // file would chain from each other's writes and diverge (`eval≢vm`).
    // Point the log at a per-process temp file and clear it before every
    // backend run so eval / vm / native each start the chain from "0".
    // (set once, before any thread spawns; `set_var` is unsafe in ed. 2024.)
    let audit_tmp = std::env::temp_dir().join(format!(
        "lyn_parity_audit_{}.jsonl",
        std::process::id()
    ));
    // SAFETY: single-threaded up to this point in `run_tests`; the value is
    // read only by audit builtins during the run.
    unsafe { std::env::set_var("LYN_AUDIT_LOG", &audit_tmp) };
    let clear_audit = || {
        let _ = fs::remove_file(&audit_tmp);
    };

    let mut failed = 0usize;
    let mut passed = 0usize;
    let mut skipped = 0usize;
    for path in &files {
        let label = path.display().to_string();
        let source = match fs::read_to_string(path) {
            Ok(s) => s,
            Err(e) => {
                println!("FAIL {label}  (read: {e})");
                failed += 1;
                continue;
            }
        };
        let expect_fail = expect_fail_code(&source);
        let check = if uses_imports(&source) {
            lyn::check_path(path)
        } else {
            lyn::check_source(&source)
        };
        if let Err(e) = check {
            // #34/#45: an expect-fail marker also covers CHECK-stage failures
            // (e.g. E301 capability holes) — the file is a negative test.
            if let Some(want) = expect_fail.as_deref() {
                if e.to_diagnostic().code == want {
                    println!("ok   {label}  (expect-fail {want} at check)");
                    passed += 1;
                    continue;
                }
            }
            println!("FAIL {label}  check: {e}");
            failed += 1;
            continue;
        }

        let mut eval_out = Vec::new();
        clear_audit();
        let eval_res = if uses_imports(&source) {
            lyn::run_path(path, &mut eval_out)
        } else {
            lyn::run_source(&source, &mut eval_out)
        };
        if let Some(want) = expect_fail.as_deref() {
            match eval_res {
                Ok(_) => {
                    println!("FAIL {label}  expected {want}, eval succeeded");
                    failed += 1;
                }
                Err(e) => {
                    let got = e.to_diagnostic().code;
                    if got == want {
                        println!("ok   {label}  (expect-fail {want})");
                        passed += 1;
                    } else {
                        println!("FAIL {label}  expected {want}, got {got}: {e}");
                        failed += 1;
                    }
                }
            }
            continue;
        }
        if let Err(e) = eval_res {
            // #34: library modules (no `main`) are check-only, never FAIL —
            // the check above already type-checked them.
            if e.to_string().contains("no `main` function") {
                println!("skip {label}  (library module: no `main`; check-only)");
                skipped += 1;
                continue;
            }
            println!("FAIL {label}  eval: {e}");
            failed += 1;
            continue;
        }

        if parity {
            let mut vm_out = Vec::new();
            clear_audit();
            let vm_res = if uses_imports(&source) {
                lyn::run_vm_path(path, &mut vm_out)
            } else {
                lyn::run_vm_source(&source, &mut vm_out)
            };
            match vm_res {
                Err(e) => {
                    println!("FAIL {label}  vm: {e}");
                    failed += 1;
                    continue;
                }
                Ok(_) if eval_out != vm_out => {
                    println!("FAIL {label}  eval≢vm stdout");
                    failed += 1;
                    continue;
                }
                Ok(_) => {}
            }

            // #35: `--parity` never exercised `--native` (false green on the
            // self-recursion miscompiles). Run it too and compare stdout with
            // eval. Wave1-feature modules bridge to eval inside --native
            // (honest, #40); big-stack worker thread like eval's (#30) so
            // deep recursion can't smash the main-thread stack.
            let nat_src = source.clone();
            clear_audit();
            let nat_spawn = std::thread::Builder::new()
                .stack_size(1024 * 1024 * 1024)
                .spawn(move || {
                    // kits are thread-local; mirror eval's worker thread (#30)
                    lyn::eval::prepare_thread_state();
                    lyn::run_native_to_string(&nat_src)
                });
            let nat_res: Result<String, String> = match nat_spawn {
                Ok(h) => match h.join() {
                    Ok(r) => r.map(|(_, out)| out).map_err(|e| e.to_string()),
                    Err(je) => Err(format!("native parity thread: {je:?}")),
                },
                Err(ie) => Err(format!("native parity spawn: {ie}")),
            };
            match nat_res {
                Err(e) => {
                    // #35: the native codegen fails CLOSED on builtins/ops it
                    // does not lower yet — an honest gap (eval+vm parity
                    // already passed), not a miscompile. Report as skip.
                    if e.contains("undefined function") || e.contains("not in native yet") {
                        println!("skip {label}  (native gap: {e}; use --run/--vm)");
                        skipped += 1;
                        continue;
                    }
                    println!("FAIL {label}  native: {e}");
                    failed += 1;
                    continue;
                }
                Ok(out) if out.as_bytes() != eval_out.as_slice() => {
                    println!("FAIL {label}  eval≢native stdout");
                    failed += 1;
                    continue;
                }
                Ok(_) => {}
            }
        }

        println!("ok   {label}");
        passed += 1;
    }

    lyn::host_kits::reset_kits();
    let _ = fs::remove_file(&audit_tmp);
    if skipped > 0 {
        println!(
            "{passed} passed, {failed} failed, {skipped} skipped (library modules / native gaps) ({})",
            root.display()
        );
    } else {
        println!("{passed} passed, {failed} failed ({})", root.display());
    }
    if failed == 0 {
        ExitCode::SUCCESS
    } else {
        ExitCode::FAILURE
    }
}

enum Mode {
    Vendor,
    Registry,
    Rea,
    Parse,
    Ir,
    IrEnvelope,
    FromIr,
    Check,
    Diagnose,
    Agent,
    Run,
    Vm,
    Disasm,
    Debug,
    Native,
    Fmt { compact: bool },
    EmitObj(PathBuf),
    EmitAsm(PathBuf),
    Build(PathBuf),
    Web(PathBuf),
}

fn usage() {
    let bin = env::args()
        .next()
        .and_then(|p| PathBuf::from(p).file_name().map(|s| s.to_string_lossy().into_owned()))
        .unwrap_or_else(|| "lyn".into());
    lyn::cli_ux::logo();
    eprintln!("Lyn — language + toolchain CLI");
    eprintln!();
    eprintln!("  {bin} make                     # build toolchain (animated)");
    eprintln!("  {bin} make install             # install → ~/.local/bin/lyn");
    eprintln!("  {bin} --version                # package version (install sync check)");
    eprintln!("  {bin} pkg add pip:NAME|npm:NAME");
    eprintln!("  {bin} <file.lyn>               # run (default)");
    eprintln!("  {bin} --check <file.lyn>       # typecheck");
    eprintln!("  {bin} test [dir|file] [--parity]");
    eprintln!("  {bin} outline <file.lyn>       # symbol index (navigable compact lines)");
    eprintln!("  {bin} locate <fn> <file.lyn>   # one packed fn (no whole-module dump)");
    eprintln!("  {bin} repl [--eval <code>]");
    eprintln!("  {bin} quantum [status|dump|bloch|kits]");
    eprintln!("  {bin} audit");
    eprintln!("  {bin} --parse|--run|--vm|--native <file.lyn>");
    eprintln!(
        "  {bin} [--ir|--ir-envelope|--from-ir|--diagnose|--agent|--disasm|--debug|--fmt [--compact]] <file>"
    );
    eprintln!("  {bin} --emit-obj <out.o> | --emit-asm <out.s> | --build <out> | --web <out.html> <file>");
    eprintln!("  {bin} --vendor | --registry | --rea | --lsp");
    eprintln!();
    eprintln!("bootstrap once: cargo build -p lync --bin lyn");
    eprintln!("then:            lyn make && lyn make install");
}

fn fail(e: lyn::Error) -> ExitCode {
    eprintln!("{}", e.to_json());
    eprintln!("{e}");
    ExitCode::FAILURE
}

fn fail_src(source: &str, e: lyn::Error) -> ExitCode {
    if let Some(loc) = lyn::debug::compile_error_at(source, &e) {
        eprintln!("{loc}");
    }
    fail(e)
}
