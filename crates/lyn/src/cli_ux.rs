//! Shared Lyn CLI chrome — chain mark, OpenCode blocks scanner, ok/err badges.

use std::io::{IsTerminal, Write};
use std::sync::atomic::{AtomicBool, Ordering};
use std::sync::Arc;
use std::time::Duration;

/// Lyn brand chrome colors by default. Opt out with `LYN_NO_COLOR=1` or the
/// industry-standard `NO_COLOR` (any non-empty value); force with
/// `LYN_FORCE_COLOR=1` / `CLICOLOR_FORCE=1`.
///
/// TTY gate (#463): chrome is written to both stdout and stderr, so color only
/// when BOTH are terminals — piping either stream must stay ANSI-free (the
/// repo's own pkg_npm_smoke and CI capture output; TERM alone must not enable
/// color when piped).
fn color_ok() -> bool {
    if std::env::var_os("LYN_NO_COLOR").is_some() {
        return false;
    }
    if std::env::var_os("NO_COLOR").map(|v| !v.is_empty()).unwrap_or(false) {
        return false;
    }
    if std::env::var_os("LYN_FORCE_COLOR").is_some() || std::env::var_os("CLICOLOR_FORCE").is_some()
    {
        return true;
    }
    std::io::stderr().is_terminal() && std::io::stdout().is_terminal()
}

fn fg(r: u8, g: u8, b: u8, ch: &str) -> String {
    format!("\x1b[38;2;{r};{g};{b}m{ch}\x1b[0m")
}

/// Small filled square + label (same glyph family as the loading scanner).
fn chip(r: u8, g: u8, b: u8, label: &str) -> String {
    format!(
        "{} {}",
        fg(r, g, b, "■"),
        fg(r, g, b, label)
    )
}

/// Brand glyph only: the wire-chain. `LYN_NO_LOGO=1` suppresses.
pub fn logo() {
    static SHOWN: AtomicBool = AtomicBool::new(false);
    if std::env::var_os("LYN_NO_LOGO").is_some() {
        return;
    }
    if SHOWN.swap(true, Ordering::Relaxed) {
        return;
    }
    if color_ok() {
        // Quiet white chain — brand mark, not the loading amber.
        let a = fg(230, 230, 230, "╔╗╔╗");
        let b = fg(180, 180, 180, "╚╝╚╝");
        eprintln!("  {a}");
        eprintln!("  {b}");
    } else {
        eprintln!("  ╔╗╔╗");
        eprintln!("  ╚╝╚╝");
    }
}

/// OpenCode footer scanner (`style: "blocks"`) — ■ trail over ⬝ track.
fn blocks_frames() -> Vec<String> {
    const WIDTH: usize = 5;
    const TRAIL: usize = 4;
    const HOLD_END: usize = 4;
    const HOLD_START: usize = 6;
    let total = WIDTH + HOLD_END + (WIDTH - 1) + HOLD_START;
    let colored = color_ok();
    // Loading amber head → trail fade.
    let head = (232u8, 176u8, 72u8);
    let dim = (90u8, 78u8, 52u8);
    (0..total)
        .map(|frame| {
            let (active, forward, holding, hold_prog) =
                scanner_state(frame, WIDTH, HOLD_START, HOLD_END);
            (0..WIDTH)
                .map(|i| {
                    let dist = if forward {
                        active as isize - i as isize
                    } else {
                        i as isize - active as isize
                    };
                    let idx = if holding {
                        dist + hold_prog as isize
                    } else if dist == 0 {
                        0
                    } else if dist > 0 && (dist as usize) < TRAIL {
                        dist
                    } else {
                        -1
                    };
                    if idx >= 0 && (idx as usize) < TRAIL {
                        if colored {
                            let t = (idx as f32) / (TRAIL as f32);
                            let a = (1.0 - t * 0.65).clamp(0.35, 1.0);
                            let (r, g, b) = (
                                (head.0 as f32 * a) as u8,
                                (head.1 as f32 * a) as u8,
                                (head.2 as f32 * a) as u8,
                            );
                            fg(r, g, b, "■")
                        } else {
                            "■".into()
                        }
                    } else if colored {
                        fg(dim.0, dim.1, dim.2, "⬝")
                    } else {
                        "⬝".into()
                    }
                })
                .collect()
        })
        .collect()
}

fn scanner_state(
    frame: usize,
    width: usize,
    _hold_start: usize,
    hold_end: usize,
) -> (usize, bool, bool, usize) {
    let forward_frames = width;
    if frame < forward_frames {
        (frame, true, false, 0)
    } else if frame < forward_frames + hold_end {
        (width - 1, true, true, frame - forward_frames)
    } else if frame < forward_frames + hold_end + (width - 1) {
        let bi = frame - forward_frames - hold_end;
        (width - 2 - bi, false, false, 0)
    } else {
        (
            0,
            false,
            true,
            frame - forward_frames - hold_end - (width - 1),
        )
    }
}

/// Live OpenCode-style blocks scanner on stderr while `f` runs.
pub fn with_spinner<T>(label: &str, f: impl FnOnce() -> T) -> T {
    let stop = Arc::new(AtomicBool::new(false));
    let stop_t = Arc::clone(&stop);
    let label = label.to_string();
    let frames = blocks_frames();
    let colored = color_ok();
    let handle = std::thread::spawn(move || {
        let mut i = 0usize;
        while !stop_t.load(Ordering::Relaxed) {
            let bar = &frames[i % frames.len()];
            if colored {
                eprint!("\r  {bar} \x1b[38;2;160;140;100m{label}\x1b[0m   ");
            } else {
                eprint!("\r  {bar} {label}   ");
            }
            let _ = std::io::stderr().flush();
            i = i.wrapping_add(1);
            std::thread::sleep(Duration::from_millis(55));
        }
        eprint!("\r\x1b[2K");
        let _ = std::io::stderr().flush();
    });
    let out = f();
    stop.store(true, Ordering::Relaxed);
    let _ = handle.join();
    out
}

pub fn banner(cmd: &str, detail: &str) {
    logo();
    if color_ok() {
        eprintln!(
            "  {} {}  {}",
            fg(235, 235, 235, "lyn"),
            fg(140, 140, 140, cmd),
            detail
        );
    } else {
        eprintln!("lyn {cmd}  {detail}");
    }
}

pub fn ok(detail: &str) {
    if color_ok() {
        // Soft green square — same ■ as the loader, not a solid fill pill.
        eprintln!("  {}  {detail}", chip(80, 200, 120, "ok"));
    } else {
        eprintln!("  ■ ok  {detail}");
    }
}

pub fn err(detail: &str) {
    if color_ok() {
        eprintln!("  {}  {detail}", chip(220, 80, 80, "err"));
    } else {
        eprintln!("  ■ err  {detail}");
    }
}
