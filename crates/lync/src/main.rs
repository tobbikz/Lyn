use std::env;
use std::fs;
use std::io::{self, Write};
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

    if args.first().map(String::as_str) == Some("--lsp") {
        return match lyn::lsp::run_stdio() {
            Ok(()) => ExitCode::SUCCESS,
            Err(e) => {
                eprintln!("lsp: {e}");
                ExitCode::FAILURE
            }
        };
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
            Mode::Fmt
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
        Mode::Fmt => match lyn::format_source(&source) {
            Ok(formatted) => {
                print!("{formatted}");
                ExitCode::SUCCESS
            }
            Err(e) => fail(e),
        },
        Mode::EmitObj(out) => match lyn::write_object_file(&source, &out) {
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
    Fmt,
    EmitObj(PathBuf),
    Build(PathBuf),
    Web(PathBuf),
}

fn usage() {
    let bin = env::args()
        .next()
        .and_then(|p| PathBuf::from(p).file_name().map(|s| s.to_string_lossy().into_owned()))
        .unwrap_or_else(|| "lyn".into());
    eprintln!("Lyn compiler CLI — cargo builds the toolchain once; then run .lyn files.");
    eprintln!();
    eprintln!("  {bin} <file.lyn>              # run (default)");
    eprintln!("  {bin} --check <file.lyn>      # typecheck");
    eprintln!("  {bin} --parse <file.lyn>      # parse only");
    eprintln!("  {bin} --run|--vm|--native <file.lyn>");
    eprintln!(
        "  {bin} [--ir|--ir-envelope|--from-ir|--diagnose|--agent|--disasm|--debug|--fmt] <file>"
    );
    eprintln!("  {bin} --emit-obj <out.o> | --build <out> | --web <out.html> <file>");
    eprintln!("  {bin} --vendor [package-root]");
    eprintln!("  {bin} --registry [query] [package-root]");
    eprintln!("  {bin} --rea [artifact-path]");
    eprintln!("  {bin} --lsp");
    eprintln!();
    eprintln!("install: cargo install --path crates/lync --root ~/.local --force");
    eprintln!("then:    lyn apps/zap/main.lyn");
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
