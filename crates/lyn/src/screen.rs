//! Terminal/game framebuffer for TUI + simple games.
//!
//! - **TTY** (`stdout` is a terminal, unless `LYN_TUI=dump`): alternate screen via
//!   crossterm; kit paints Lyn [`crate::tui::Buffer`].
//! - **Dump** (CI / pipes / `LYN_TUI=dump`): text snapshot to the eval writer.

use std::cell::RefCell;
use std::collections::VecDeque;
use std::io::{self, IsTerminal, Write};

use crossterm::cursor::{Hide, Show};
use crossterm::event::{self, Event, KeyCode, KeyEventKind, KeyModifiers};
use crossterm::execute;
use crossterm::style::{Color, Print, ResetColor, SetBackgroundColor, SetForegroundColor};
use crossterm::terminal::{
    disable_raw_mode, enable_raw_mode, Clear, ClearType, EnterAlternateScreen, LeaveAlternateScreen,
};

use crate::error::{Error, Result};
use crate::tui::Buffer;

#[derive(Clone)]
struct Screen {
    cols: usize,
    rows: usize,
    cells: Vec<char>,
    keys: VecDeque<String>,
    /// Live terminal session (alternate screen).
    tty: bool,
}

impl Screen {
    fn new(cols: usize, rows: usize, tty: bool) -> Self {
        let cols = cols.clamp(1, 200);
        let rows = rows.clamp(1, 100);
        Self {
            cols,
            rows,
            cells: vec![' '; cols * rows],
            keys: VecDeque::new(),
            tty,
        }
    }

    fn idx(&self, x: i64, y: i64) -> Option<usize> {
        if x < 0 || y < 0 {
            return None;
        }
        let x = x as usize;
        let y = y as usize;
        if x >= self.cols || y >= self.rows {
            return None;
        }
        Some(y * self.cols + x)
    }

    fn line_at(&self, r: usize) -> String {
        let start = r * self.cols;
        let end = start + self.cols;
        self.cells[start..end].iter().collect::<String>().trim_end().to_string()
    }
}

thread_local! {
    static SCREEN: RefCell<Option<Screen>> = const { RefCell::new(None) };
    static RNG: RefCell<u64> = const { RefCell::new(0xC0FFEE_u64) };
    static ALT_SCREEN: RefCell<bool> = const { RefCell::new(false) };
}

fn want_tty() -> bool {
    match std::env::var("LYN_TUI").ok().as_deref() {
        Some("dump") | Some("0") | Some("off") => false,
        Some("tty") | Some("1") | Some("on") => true,
        _ => io::stdout().is_terminal(),
    }
}

pub fn reset() {
    leave_tty();
    SCREEN.with(|s| *s.borrow_mut() = None);
    RNG.with(|r| *r.borrow_mut() = 0xC0FFEE_u64);
    crate::tui::reset();
}

fn leave_tty() {
    ALT_SCREEN.with(|on| {
        if *on.borrow() {
            let mut out = io::stdout();
            let _ = execute!(out, Show, LeaveAlternateScreen);
            let _ = disable_raw_mode();
            *on.borrow_mut() = false;
        }
    });
}

fn enter_tty(_cols: usize, _rows: usize) -> Result<()> {
    enable_raw_mode().map_err(|e| Error::Runtime {
        message: format!("tui raw mode: {e}"),
    })?;
    let mut stdout = io::stdout();
    execute!(stdout, EnterAlternateScreen, Hide).map_err(|e| Error::Runtime {
        message: format!("tui alt screen: {e}"),
    })?;
    ALT_SCREEN.with(|on| *on.borrow_mut() = true);
    Ok(())
}

fn with_open<T>(f: impl FnOnce(&mut Screen) -> Result<T>) -> Result<T> {
    SCREEN.with(|slot| {
        let mut g = slot.borrow_mut();
        let Some(sc) = g.as_mut() else {
            return Err(Error::Runtime {
                message: "tui not open (call tui_open first)".into(),
            });
        };
        f(sc)
    })
}

pub fn open(cols: i64, rows: i64) -> Result<()> {
    reset();
    let tty = want_tty();
    let mut cols = cols.clamp(1, 200) as usize;
    let mut rows = rows.clamp(1, 100) as usize;
    if tty {
        if let Ok((w, h)) = crossterm::terminal::size() {
            cols = (w as usize).clamp(1, 200);
            rows = (h as usize).clamp(1, 100);
        }
        enter_tty(cols, rows)?;
    }
    SCREEN.with(|s| {
        *s.borrow_mut() = Some(Screen::new(cols, rows, tty));
    });
    Ok(())
}

pub fn close() {
    reset();
}

pub fn clear() -> Result<()> {
    crate::tui::clear();
    with_open(|sc| {
        sc.cells.fill(' ');
        Ok(())
    })
}

pub fn put(x: i64, y: i64, s: &str) -> Result<()> {
    with_open(|sc| {
        let mut cx = x;
        let mut cy = y;
        for ch in s.chars() {
            if ch == '\n' {
                cx = x;
                cy += 1;
                continue;
            }
            if let Some(i) = sc.idx(cx, cy) {
                sc.cells[i] = ch;
            }
            cx += 1;
        }
        Ok(())
    })
}

pub fn cols() -> Result<i64> {
    with_open(|sc| Ok(sc.cols as i64))
}

pub fn rows() -> Result<i64> {
    with_open(|sc| Ok(sc.rows as i64))
}

/// 1 when alternate-screen / live TTY host is active.
pub fn is_live() -> bool {
    with_open(|sc| Ok(sc.tty)).unwrap_or(false)
}

/// Snapshot for tests / pipes.
pub fn present_text() -> Result<String> {
    with_open(|sc| {
        let mut lines: Vec<String> = Vec::with_capacity(sc.rows);
        for r in 0..sc.rows {
            lines.push(sc.line_at(r));
        }
        while lines.last().is_some_and(|l| l.is_empty()) {
            lines.pop();
        }
        let mut out = lines.join("\n");
        out.push('\n');
        Ok(out)
    })
}

fn present_tty() -> Result<()> {
    let kit = crate::tui::is_dirty();
    let (cols, rows, lines) = with_open(|sc| {
        let mut v = Vec::with_capacity(sc.rows);
        for r in 0..sc.rows {
            v.push(sc.line_at(r));
        }
        Ok((sc.cols, sc.rows, v))
    })?;

    if kit {
        let mut buf = Buffer::new(cols as u16, rows as u16);
        crate::tui::paint_to_buffer(&mut buf);
        buf.flush_tty().map_err(|e| Error::Runtime {
            message: format!("tui draw: {e}"),
        })?;
        return Ok(());
    }

    // Game / cell escape hatch — plain cells via crossterm.
    let mut out = io::stdout();
    execute!(out, Clear(ClearType::All)).map_err(|e| Error::Runtime {
        message: format!("tui clear: {e}"),
    })?;
    for (i, raw) in lines.iter().enumerate() {
        let fg = if i == 0 {
            Color::Rgb {
                r: 0x4f,
                g: 0xb3,
                b: 0xa9,
            }
        } else {
            Color::Rgb {
                r: 0xe6,
                g: 0xe6,
                b: 0xe6,
            }
        };
        execute!(
            out,
            crossterm::cursor::MoveTo(0, i as u16),
            SetForegroundColor(fg),
            SetBackgroundColor(Color::Black),
            Print(raw.chars().take(cols).collect::<String>()),
            ResetColor,
        )
        .map_err(|e| Error::Runtime {
            message: format!("tui draw: {e}"),
        })?;
    }
    out.flush().map_err(|e| Error::Runtime {
        message: format!("tui flush: {e}"),
    })?;
    Ok(())
}

/// Present framebuffer: TTY → alternate-screen redraw; else write dump to `out`.
pub fn present(out: &mut dyn Write) -> Result<()> {
    let tty = with_open(|sc| Ok(sc.tty))?;
    let cols = with_open(|sc| Ok(sc.cols))?;
    if tty {
        present_tty()?;
        let _ = out;
        Ok(())
    } else if crate::tui::present_dump(out, cols).map_err(|e| Error::Runtime { message: e })? {
        Ok(())
    } else {
        let frame = present_text()?;
        write!(out, "{frame}").map_err(|e| Error::Runtime {
            message: format!("io error: {e}"),
        })?;
        Ok(())
    }
}

pub fn push_key(s: String) -> Result<()> {
    with_open(|sc| {
        sc.keys.push_back(s);
        Ok(())
    })
}

fn map_key(code: KeyCode, mods: KeyModifiers) -> Option<String> {
    if mods.contains(KeyModifiers::CONTROL) {
        return match code {
            KeyCode::Char('c') | KeyCode::Char('C') => Some("Ctrl-C".into()),
            KeyCode::Char('a') | KeyCode::Char('A') => Some("Ctrl-A".into()),
            KeyCode::Char('b') | KeyCode::Char('B') => Some("Ctrl-B".into()),
            KeyCode::Char('e') | KeyCode::Char('E') => Some("Ctrl-E".into()),
            KeyCode::Char('f') | KeyCode::Char('F') => Some("Ctrl-F".into()),
            KeyCode::Char('h') | KeyCode::Char('H') => Some("Ctrl-H".into()),
            KeyCode::Char('l') | KeyCode::Char('L') => Some("Ctrl-L".into()),
            KeyCode::Char('r') | KeyCode::Char('R') => Some("Ctrl-R".into()),
            KeyCode::Char('s') | KeyCode::Char('S') => Some("Ctrl-S".into()),
            KeyCode::Char('t') | KeyCode::Char('T') => Some("Ctrl-T".into()),
            KeyCode::Char('y') | KeyCode::Char('Y') => Some("Ctrl-Y".into()),
            KeyCode::Char('z') | KeyCode::Char('Z') => Some("Ctrl-Z".into()),
            KeyCode::Char('p') | KeyCode::Char('P') => Some("P".into()), // palette chord
            KeyCode::Enter => Some("Ctrl-Enter".into()),
            // Many TTYs send Ctrl-Enter as Ctrl-J / LF when kitty keyboard is off.
            KeyCode::Char('j') | KeyCode::Char('J') | KeyCode::Char('\n') => {
                Some("Ctrl-Enter".into())
            }
            KeyCode::Left => Some("Ctrl-Left".into()),
            KeyCode::Right => Some("Ctrl-Right".into()),
            KeyCode::Up => Some("Ctrl-Up".into()),
            KeyCode::Down => Some("Ctrl-Down".into()),
            _ => None,
        };
    }
    if mods.contains(KeyModifiers::ALT) {
        return match code {
            KeyCode::Char('l') | KeyCode::Char('L') => Some("Alt-L".into()),
            _ => None,
        };
    }
    if mods.contains(KeyModifiers::SHIFT) {
        return match code {
            KeyCode::Left => Some("Shift-Left".into()),
            KeyCode::Right => Some("Shift-Right".into()),
            KeyCode::Up => Some("Shift-Up".into()),
            KeyCode::Down => Some("Shift-Down".into()),
            KeyCode::Home => Some("Shift-Home".into()),
            KeyCode::End => Some("Shift-End".into()),
            KeyCode::Char(c) => Some(c.to_string()),
            _ => None,
        };
    }
    match code {
        KeyCode::Char(c) => Some(c.to_string()),
        KeyCode::Enter => Some("Enter".into()),
        KeyCode::Esc => Some("Esc".into()),
        KeyCode::Tab => Some("Tab".into()),
        KeyCode::Backspace => Some("Backspace".into()),
        KeyCode::Delete => Some("Delete".into()),
        KeyCode::Home => Some("Home".into()),
        KeyCode::End => Some("End".into()),
        KeyCode::Up => Some("Up".into()),
        KeyCode::Down => Some("Down".into()),
        KeyCode::Left => Some("Left".into()),
        KeyCode::Right => Some("Right".into()),
        KeyCode::F(5) => Some("F5".into()),
        _ => None,
    }
}

pub fn poll_key() -> Result<Option<String>> {
    // Scripted queue first (CI / demos).
    let queued = with_open(|sc| Ok(sc.keys.pop_front()))?;
    if queued.is_some() {
        return Ok(queued);
    }
    let tty = with_open(|sc| Ok(sc.tty))?;
    if !tty {
        return Ok(None);
    }
    // Interactive: one wait slice, then return.
    // - Some(key): mapped key press
    // - None: idle timeout (caller must NOT treat as quit when live) or unmapped/noise
    // Never busy-spin: sleep via poll; never paint from inside this function.
    // OpenCode scan → ~50ms; otherwise 250ms to stay calm on idle.
    let wait_ms = if crate::tui::wants_animate() { 50 } else { 250 };
    let ready = event::poll(std::time::Duration::from_millis(wait_ms)).map_err(|e| Error::Runtime {
        message: format!("tui poll: {e}"),
    })?;
    if !ready {
        return Ok(None);
    }
    match event::read().map_err(|e| Error::Runtime {
        message: format!("tui read: {e}"),
    })? {
        Event::Key(key) if key.kind == KeyEventKind::Press => {
            if let Some(s) = map_key(key.code, key.modifiers) {
                if s == "Ctrl-C" {
                    return Ok(Some("q".into()));
                }
                return Ok(Some(s));
            }
            Ok(None)
        }
        _ => Ok(None),
    }
}

pub fn random_seed(seed: i64) -> Result<()> {
    let mut s = seed as u64;
    if s == 0 {
        s = 0x9E3779B97F4A7C15;
    }
    RNG.with(|r| *r.borrow_mut() = s);
    Ok(())
}

pub fn random_int(lo: i64, hi: i64) -> Result<i64> {
    if lo > hi {
        return Err(Error::Runtime {
            message: "random_int: lo > hi".into(),
        });
    }
    RNG.with(|r| {
        let mut x = *r.borrow();
        x ^= x >> 12;
        x ^= x << 25;
        x ^= x >> 27;
        *r.borrow_mut() = x;
        let span = (hi - lo).saturating_add(1) as u64;
        let n = if span == 0 {
            lo
        } else {
            lo + (x % span) as i64
        };
        Ok(n)
    })
}

pub fn now_ms() -> i64 {
    use std::time::{SystemTime, UNIX_EPOCH};
    SystemTime::now()
        .duration_since(UNIX_EPOCH)
        .map(|d| d.as_millis() as i64)
        .unwrap_or(0)
}
