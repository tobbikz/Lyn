//! Zap Studio launcher — ensures Lyn OS kit, then check/run product `.lyn`.
//!
//! Product SSOT: Zap repo (`ZAP_ROOT` or sibling `../zap/app`). Language work uses `lyn` / `lync`.

use std::env;
use std::path::PathBuf;
use std::process::{Command, ExitCode};

fn zap_default_main() -> PathBuf {
    if let Ok(root) = env::var("ZAP_ROOT") {
        let p = PathBuf::from(&root);
        if p.is_dir() {
            return p.join("main.lyn");
        }
    }
    PathBuf::from(env!("CARGO_MANIFEST_DIR")).join("../../../zap/app/main.lyn")
}

fn main() -> ExitCode {
    lyn::process_cli::ensure_os_kit();

    let mut args: Vec<String> = env::args().skip(1).collect();
    if args.is_empty() {
        args.push(zap_default_main().to_string_lossy().into_owned());
    }

    let code = run_lyn_cli(args);
    ExitCode::from(code)
}

fn run_lyn_cli(args: Vec<String>) -> u8 {
    let mut a = args;
    let mode_check = a.first().map(|s| s.as_str()) == Some("--check");
    if mode_check {
        a.remove(0);
    }
    let path = a
        .first()
        .cloned()
        .unwrap_or_else(|| zap_default_main().to_string_lossy().into_owned());
    if mode_check || path.ends_with(".lyn") {
        match lyn::check_path(std::path::Path::new(&path)) {
            Ok(_) => {
                if mode_check {
                    println!("check ok: {}", path);
                    return 0;
                }
                let mut out = std::io::stdout();
                match lyn::run_path(std::path::Path::new(&path), &mut out) {
                    Ok(_) => 0,
                    Err(e) => {
                        eprintln!("{e}");
                        1
                    }
                }
            }
            Err(e) => {
                eprintln!("{e}");
                1
            }
        }
    } else {
        eprintln!("usage: zap [--check] [path.lyn]");
        eprintln!("(OS kit registered — Zap product SSOT: $ZAP_ROOT or ../zap/app)");
        let _ = Command::new("true");
        2
    }
}
