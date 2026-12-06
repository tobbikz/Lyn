//! Zap Studio launcher — ensures Lyn OS kit, then check/run `apps/zap/*.lyn`.
//!
//! Product logic is Lyn under `apps/zap/`. Language-only work uses `lyn` / `lync`.

use std::env;
use std::path::PathBuf;
use std::process::{Command, ExitCode};

fn main() -> ExitCode {
    lyn::process_cli::ensure_os_kit();

    let mut args: Vec<String> = env::args().skip(1).collect();
    if args.is_empty() {
        // Default dogfood entry.
        let root = PathBuf::from(env!("CARGO_MANIFEST_DIR")).join("../../apps/zap/main.lyn");
        args.push(root.to_string_lossy().into_owned());
    }

    // Re-exec through the same process image by calling lyn library CLI path:
    // Prefer installed `lyn` with kit already registered in *this* process — invoke lync main logic.
    // Simplest: set env and run `lyn` binary won't keep our register(). So run via lyn API:
    let code = run_lyn_cli(args);
    ExitCode::from(code)
}

fn run_lyn_cli(args: Vec<String>) -> u8 {
    // Delegate to `lync` by spawning won't work for registration — call check/run directly for --check/--run.
    // For full CLI parity, link lync as lib later. For now: if first arg is a .lyn file or --run/--check, handle.
    let mut a = args;
    let mode_check = a.first().map(|s| s.as_str()) == Some("--check");
    if mode_check {
        a.remove(0);
    }
    let path = a.first().cloned().unwrap_or_else(|| "apps/zap/main.lyn".into());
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
        // Fall back: print hint
        eprintln!("usage: zap [--check] [path.lyn]");
        eprintln!("(OS kit registered — Zap product is apps/zap/*.lyn)");
        let _ = Command::new("true");
        2
    }
}
