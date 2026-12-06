//! Lyn-native TUI kit — original scene + themed widgets (our library).
//!
//! Layout modes: **home** (tabs + body) and **studio** (Explorer | Console / Results).
//! Product chrome paints into [`buffer::Buffer`]. crossterm flushes live TTY.

use std::cell::RefCell;
use std::io::Write;

use crate::Result;
use crate::buffer::{inset, split_h, split_v, Rect, Style};
use crate::theme::Roles;
use crate::widgets::{ModalState, Node};
use crate::buffer::Buffer;
use crate::theme::Palette;

#[derive(Debug, Clone, Copy, PartialEq, Eq, Default)]
enum LayoutKind {
    #[default]
    Home,
    Studio,
}

#[derive(Debug, Default)]
struct Scene {
    palette: Palette,
    layout: LayoutKind,
    masthead: String,
    status: String,
    tabs: Vec<String>,
    tab_active: i64,
    /// Home body nodes (also used when layout=Home).
    body: Vec<Node>,
    aside: Vec<String>,
    /// Studio pane content: Explorer | Structure | Console | Results.
    panes: [Vec<Node>; 4],
    pane_titles: [String; 4],
    focus_pane: i64,
    write_pane: i64,
    /// Right-side masthead chip (e.g. active connection).
    header_right: String,
    footer_brand: String,
    footer: String,
    modal: Option<ModalState>,
    dirty: bool,
    /// Keep the host poll ~50ms while OpenCode scan (or other motion) is on screen.
    animate: bool,
    /// Studio top row: Explorer | Structure | Console (percentages, sum ≈ 100).
    /// Prefer Explorer+Structure so names fit; Console absorbs shrink.
    studio_split: [u16; 3],
    /// Height % of the top band (Explorer/Structure/Console) vs Results below.
    studio_top_pct: u16,
}

impl Scene {
    fn clear_draw(&mut self) {
        self.layout = LayoutKind::Home;
        self.masthead.clear();
        self.status.clear();
        self.tabs.clear();
        self.tab_active = 0;
        self.body.clear();
        self.aside.clear();
        self.panes = [Vec::new(), Vec::new(), Vec::new(), Vec::new()];
        self.pane_titles = [
            "Explorer".into(),
            "structure · properties".into(),
            "console".into(),
            "results".into(),
        ];
        self.focus_pane = 0;
        self.write_pane = 0;
        self.header_right.clear();
        self.footer_brand.clear();
        self.footer.clear();
        // Keep modal across clear — Zap pickers/help repaint content without flicker-close.
        self.dirty = false;
        self.animate = false;
        // Keep studio_split / studio_top_pct across clear — resized by host.
    }

    fn push_node(&mut self, n: Node) {
        match self.layout {
            LayoutKind::Home => self.body.push(n),
            LayoutKind::Studio => {
                let i = self.write_pane.clamp(0, 3) as usize;
                self.panes[i].push(n);
            }
        }
    }
}

thread_local! {
    static SCENE: RefCell<Scene> = const { RefCell::new(Scene {
        palette: Palette::Dark,
        layout: LayoutKind::Home,
        masthead: String::new(),
        status: String::new(),
        tabs: Vec::new(),
        tab_active: 0,
        body: Vec::new(),
        aside: Vec::new(),
        panes: [Vec::new(), Vec::new(), Vec::new(), Vec::new()],
        pane_titles: [
            String::new(),
            String::new(),
            String::new(),
            String::new(),
        ],
        focus_pane: 0,
        write_pane: 0,
        header_right: String::new(),
        footer_brand: String::new(),
        footer: String::new(),
        modal: None,
        dirty: false,
        animate: false,
        studio_split: [36, 34, 30],
        studio_top_pct: 58,
    }) };
}

pub fn reset() {
    SCENE.with(|s| s.borrow_mut().clear_draw());
}

pub fn clear() {
    SCENE.with(|s| s.borrow_mut().clear_draw());
}

pub fn is_dirty() -> bool {
    SCENE.with(|s| s.borrow().dirty)
}

/// True when the last composed frame requested motion (e.g. OpenCode blocks scan).
pub fn wants_animate() -> bool {
    SCENE.with(|s| s.borrow().animate)
}

fn with_scene<T>(f: impl FnOnce(&mut Scene) -> T) -> T {
    SCENE.with(|s| f(&mut s.borrow_mut()))
}

pub fn theme(name: &str) {
    with_scene(|sc| {
        sc.palette = Palette::parse(name);
        sc.dirty = true;
    });
}

pub fn layout(name: &str) {
    with_scene(|sc| {
        sc.layout = match name.trim().to_ascii_lowercase().as_str() {
            "studio" | "db_studio" => LayoutKind::Studio,
            _ => LayoutKind::Home,
        };
        sc.dirty = true;
    });
}

pub fn masthead(title: &str) {
    with_scene(|sc| {
        sc.masthead = title.to_string();
        sc.dirty = true;
    });
}

pub fn status(text: &str) {
    with_scene(|sc| {
        sc.status = text.to_string();
        sc.dirty = true;
    });
}

/// Back-compat alias used by older kit callers.
pub fn title(text: &str) {
    status(text);
}

pub fn tabs(labels: &str, active: i64) {
    with_scene(|sc| {
        sc.tabs = labels
            .split(',')
            .map(|s| s.trim().to_string())
            .filter(|s| !s.is_empty())
            .collect();
        sc.tab_active = active;
        sc.dirty = true;
    });
}

/// Begin writing into a studio pane.
/// Titles: Explorer / Structure / console / results (or `0`..`3`).
/// Zap Structure mastheads are dynamic (`activity · cols`, `⏳ loading…`) — those
/// must still route to pane 1 (do not fall through to the previous write_pane).
/// `focused != 0` marks this pane as the accent/focus owner.
pub fn pane(title: &str, focused: i64) {
    with_scene(|sc| {
        sc.layout = LayoutKind::Studio;
        let raw = title.trim();
        let key = raw.to_ascii_lowercase();
        let idx = match key.as_str() {
            "explorer" | "0" => 0,
            "structure" | "1" => 1,
            "console" | "2" => 2,
            "results" | "result" | "3" => 3,
            _ if key.contains("explor") => 0,
            _ if key.contains("struct") || key.contains("propert") => 1,
            _ if key.contains("console") || key.contains("sql") => 2,
            _ if key.contains("result") => 3,
            // Dynamic Structure titles from Zap (no literal "structure" in masthead).
            _ if key.contains('·')
                || key.contains("loading")
                || key.ends_with(" cols")
                || key.ends_with(" props")
                || key.starts_with("admin") =>
            {
                1
            }
            _ => sc.write_pane.clamp(0, 3) as usize,
        };
        sc.pane_titles[idx] = match idx {
            0 => "Explorer".into(),
            1 => {
                if key == "structure" || key == "1" {
                    "structure · properties".into()
                } else {
                    raw.into()
                }
            }
            2 => "console".into(),
            _ => "results".into(),
        };
        sc.write_pane = idx as i64;
        if focused != 0 {
            sc.focus_pane = idx as i64;
        }
        sc.dirty = true;
    });
}

pub fn focus(pane: i64) {
    with_scene(|sc| {
        sc.focus_pane = pane.clamp(0, 3);
        sc.dirty = true;
    });
}

/// Right-side header chip (Zap shows active connection name).
pub fn header_right(text: &str) {
    with_scene(|sc| {
        sc.header_right = text.to_string();
        sc.dirty = true;
    });
}

/// Braille spinner frame for busy chrome (Zap-style motion).
pub fn spinner() -> String {
    const FRAMES: [&str; 10] = ["⠋", "⠙", "⠹", "⠸", "⠼", "⠴", "⠦", "⠧", "⠇", "⠏"];
    let t = crate::now_ms().unsigned_abs();
    FRAMES[((t / 80) as usize) % FRAMES.len()].to_string()
}

/// OpenCode footer scanner cell trail: `(glyph, trail_idx)` where
/// `trail_idx == 0` is the bright head, higher = dimmer; `None` = track.
pub fn scan_cells() -> Vec<(char, Option<u8>)> {
    const WIDTH: usize = 5;
    const TRAIL: usize = 4;
    const HOLD_END: usize = 4;
    const HOLD_START: usize = 6;
    let total = WIDTH + HOLD_END + (WIDTH - 1) + HOLD_START;
    // ~20fps — matches animate poll slice in the Lyn TTY host.
    let frame = ((crate::now_ms().unsigned_abs() / 50) as usize) % total.max(1);
    let forward_frames = WIDTH;
    let (active, forward, holding, hold_prog) = if frame < forward_frames {
        (frame, true, false, 0usize)
    } else if frame < forward_frames + HOLD_END {
        (WIDTH - 1, true, true, frame - forward_frames)
    } else if frame < forward_frames + HOLD_END + (WIDTH - 1) {
        let bi = frame - forward_frames - HOLD_END;
        (WIDTH - 2 - bi, false, false, 0)
    } else {
        (
            0,
            false,
            true,
            frame - forward_frames - HOLD_END - (WIDTH - 1),
        )
    };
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
                ('■', Some(idx as u8))
            } else {
                ('⬝', None)
            }
        })
        .collect()
}

/// Lyn CLI / OpenCode-style blocks scanner (`■` trail over `⬝` track).
pub fn scan() -> String {
    scan_cells().into_iter().map(|(ch, _)| ch).collect()
}

/// Push a live theme-colored scanner row into the active pane.
pub fn scan_line(label: &str) {
    scan_line_indent(0, label);
}

/// Scanner row with tree-depth indent (Explorer loading under a folder).
pub fn scan_line_indent(indent: i64, label: &str) {
    with_scene(|sc| {
        sc.push_node(Node::Scan {
            indent: indent.clamp(0, 24) as u16,
            label: label.to_string(),
        });
        sc.animate = true;
        sc.dirty = true;
    });
}

/// Mark the scene as needing high-Hz idle refresh (Zap busy chrome, etc.).
pub fn request_animate() {
    with_scene(|sc| {
        sc.animate = true;
        sc.dirty = true;
    });
}

/// Set Studio column percentages (Explorer, Structure, Console). Console absorbs
/// shrink so Explorer/Structure stay readable by default.
pub fn studio_split(explorer: i64, structure: i64, console: i64) {
    with_scene(|sc| {
        sc.studio_split = normalize_studio_split(explorer, structure, console);
        sc.dirty = true;
    });
}

/// Set top-band height percent (Explorer/Structure/Console vs Results).
/// Wide range so Results can go near-fullscreen (~8% top chrome).
pub fn studio_top_pct(pct: i64) {
    with_scene(|sc| {
        sc.studio_top_pct = pct.clamp(8, 92) as u16;
        sc.dirty = true;
    });
}

fn normalize_studio_split(explorer: i64, structure: i64, console: i64) -> [u16; 3] {
    let mut e = explorer.clamp(24, 55) as u16;
    let mut s = structure.clamp(22, 50) as u16;
    let mut c = console.clamp(18, 55) as u16;
    let sum = (e as u32) + (s as u32) + (c as u32);
    if sum == 100 {
        return [e, s, c];
    }
    // Prefer keeping Explorer+Structure; console fills remainder.
    let left = (e as i32) + (s as i32);
    c = (100i32 - left).clamp(18, 55) as u16;
    let rem = 100u16.saturating_sub(c);
    if e + s != rem {
        let denom = (e as u32 + s as u32).max(1);
        e = (((e as u32) * (rem as u32)) / denom) as u16;
        e = e.clamp(24, 55);
        s = rem.saturating_sub(e).max(22);
        c = 100u16.saturating_sub(e.saturating_add(s)).max(18);
        if e + s + c != 100 {
            return [36, 34, 30];
        }
    }
    [e, s, c]
}

pub fn section(text: &str) {
    with_scene(|sc| {
        sc.push_node(Node::Section(text.to_string()));
        sc.dirty = true;
    });
}

pub fn list_row(selected: i64, text: &str) {
    with_scene(|sc| {
        sc.push_node(Node::ListRow {
            selected: selected != 0,
            text: text.to_string(),
        });
        sc.dirty = true;
    });
}

pub fn line(text: &str) {
    with_scene(|sc| {
        sc.push_node(Node::Line(text.to_string()));
        sc.dirty = true;
    });
}

/// SQL console line with syntax colors. `selected != 0` → Ctrl-A wash; `cursor != 0` → ▌ at end.
pub fn sql_line(text: &str, selected: i64, cursor: i64) {
    with_scene(|sc| {
        sc.push_node(Node::SqlLine {
            text: text.to_string(),
            selected: selected != 0,
            cursor: cursor != 0,
            caret_col: -1,
            sel_lo: -1,
            sel_hi: -1,
        });
        sc.dirty = true;
    });
}

/// Editor line: caret column + optional [sel_lo, sel_hi) within the line (char offsets).
pub fn sql_edit_line(text: &str, caret_col: i64, sel_lo: i64, sel_hi: i64) {
    with_scene(|sc| {
        sc.push_node(Node::SqlLine {
            text: text.to_string(),
            selected: false,
            cursor: false,
            caret_col,
            sel_lo,
            sel_hi,
        });
        sc.dirty = true;
    });
}

pub fn aside(text: &str) {
    with_scene(|sc| {
        sc.aside.push(text.to_string());
        sc.dirty = true;
    });
}

pub fn footer_brand(name: &str) {
    with_scene(|sc| {
        sc.footer_brand = name.to_string();
        sc.dirty = true;
    });
}

pub fn footer(keys: &str) {
    with_scene(|sc| {
        sc.footer = keys.to_string();
        sc.dirty = true;
    });
}

pub fn modal(title: &str, body: &str) {
    with_scene(|sc| {
        sc.modal = Some(ModalState::Text {
            title: title.to_string(),
            body: body.to_string(),
        });
        sc.dirty = true;
    });
}

pub fn modal_clear() {
    with_scene(|sc| {
        sc.modal = None;
        sc.dirty = true;
    });
}

pub fn modal_open() -> bool {
    with_scene(|sc| sc.modal.is_some())
}

/// Optional SQL results provider installed by external kits (Zap host).
/// Returns `(meta, headers, rows, lines, cursor_row, cursor_col)`.
pub type ResultsProvider =
    fn() -> (String, Vec<String>, Vec<Vec<String>>, Vec<String>, i64, i64);

thread_local! {
    static RESULTS_PROVIDER: std::cell::Cell<Option<ResultsProvider>> =
        const { std::cell::Cell::new(None) };
}

pub fn set_results_provider(p: Option<ResultsProvider>) {
    RESULTS_PROVIDER.with(|c| c.set(p));
}

/// Push structured results from an external kit (no-op if none registered).
fn empty_results() -> (String, Vec<String>, Vec<Vec<String>>, Vec<String>, i64, i64) {
    ("F5 run".into(), Vec::new(), Vec::new(), Vec::new(), 0, 0)
}

pub fn results_grid() {
    let (meta, headers, rows, lines, crow, ccol) = RESULTS_PROVIDER
        .with(|c| c.get())
        .map(|p| p())
        .unwrap_or_else(empty_results);
    if headers.is_empty() {
        with_scene(|sc| {
            sc.push_node(Node::Line(meta));
            for line in lines {
                sc.push_node(Node::Line(line));
            }
            sc.dirty = true;
        });
        return;
    }
    with_scene(|sc| {
        sc.push_node(Node::Table {
            meta,
            headers,
            rows,
            cursor_row: crow,
            cursor_col: ccol,
        });
        sc.dirty = true;
    });
}

/// Modal with SQL results from external kit.
pub fn modal_results(title: &str) {
    let (meta, headers, rows, lines, _crow, _ccol) = RESULTS_PROVIDER
        .with(|c| c.get())
        .map(|p| p())
        .unwrap_or_else(empty_results);
    if headers.is_empty() {
        let mut b = meta;
        b.push('\n');
        for line in lines {
            b.push_str(&line);
            b.push('\n');
        }
        modal(title, &b);
        return;
    }
    with_scene(|sc| {
        sc.modal = Some(ModalState::Grid {
            title: title.trim().to_string(),
            meta,
            headers,
            rows,
        });
        sc.dirty = true;
    });
}

fn mast_label(sc: &Scene) -> String {
    if sc.masthead.is_empty() {
        format!("Lyn · theme {}", sc.palette.name())
    } else {
        sc.masthead.clone()
    }
}

/// Dump text for CI when kit scene is active.
pub fn present_text(cols: usize) -> String {
    with_scene(|sc| {
        let mast = mast_label(sc);
        let foot = if sc.footer.is_empty() {
            "q quit"
        } else {
            sc.footer.as_str()
        };
        let modal = sc.modal.as_ref();

        match sc.layout {
            LayoutKind::Home => {
                let mut body = crate::widgets::nodes_to_dump(&sc.body);
                for a in &sc.aside {
                    body.push(format!("  {a}"));
                }
                let tabs = if sc.tabs.is_empty() {
                    None
                } else {
                    Some((sc.tabs.as_slice(), sc.tab_active))
                };
                crate::widgets::dump_home(
                    &mast,
                    &sc.status,
                    tabs,
                    &body,
                    &sc.footer_brand,
                    foot,
                    modal,
                    cols,
                )
            }
            LayoutKind::Studio => {
                let titles = [
                    if sc.pane_titles[0].is_empty() {
                        "Explorer".into()
                    } else {
                        sc.pane_titles[0].clone()
                    },
                    if sc.pane_titles[1].is_empty() {
                        "structure · properties".into()
                    } else {
                        sc.pane_titles[1].clone()
                    },
                    if sc.pane_titles[2].is_empty() {
                        "console".into()
                    } else {
                        sc.pane_titles[2].clone()
                    },
                    if sc.pane_titles[3].is_empty() {
                        "results".into()
                    } else {
                        sc.pane_titles[3].clone()
                    },
                ];
                let panes = [
                    crate::widgets::nodes_to_dump(&sc.panes[0]),
                    crate::widgets::nodes_to_dump(&sc.panes[1]),
                    crate::widgets::nodes_to_dump(&sc.panes[2]),
                    crate::widgets::nodes_to_dump(&sc.panes[3]),
                ];
                let mast2 = if sc.header_right.is_empty() {
                    mast
                } else {
                    format!("{} · {}", mast, sc.header_right)
                };
                crate::widgets::dump_studio(
                    &mast2,
                    &sc.status,
                    &titles,
                    sc.focus_pane,
                    &panes,
                    foot,
                    modal,
                    cols,
                )
            }
        }
    })
}

fn paint_home(buf: &mut Buffer, area: Rect, sc: &Scene, roles: Roles) {
    let area = inset(area, 2, 1);
    let has_tabs = !sc.tabs.is_empty();
    let has_status = !sc.status.is_empty();
    let mut lens = vec![1u16]; // masthead
    if has_status {
        lens.push(1);
    }
    lens.push(1); // gap
    if has_tabs {
        lens.push(1);
        lens.push(1); // gap
    }
    lens.push(0); // body flex
    lens.push(1); // gap
    lens.push(1); // footer
    let stack = split_v(area, &lens);

    let mut i = 0;
    crate::widgets::paint_masthead(buf, stack[i], roles, &mast_label(sc), &sc.header_right);
    i += 1;
    if has_status {
        crate::widgets::paint_status(buf, stack[i], roles, &sc.status);
        i += 1;
    }
    i += 1; // gap
    if has_tabs {
        crate::widgets::paint_tabs(buf, stack[i], roles, &sc.tabs, sc.tab_active);
        i += 1;
        i += 1; // gap
    }
    let body_area = stack[i];
    i += 1;
    let mut lines = crate::widgets::nodes_to_lines(roles, &sc.body);
    for a in &sc.aside {
        lines.push(crate::widgets::muted_line(roles, a));
    }
    crate::widgets::paint_body_lines(buf, body_area, roles, &lines);
    i += 1; // gap
    let foot = if sc.footer.is_empty() {
        "q quit"
    } else {
        sc.footer.as_str()
    };
    crate::widgets::paint_footer(buf, stack[i], roles, &sc.footer_brand, foot);
}

fn paint_studio(buf: &mut Buffer, area: Rect, sc: &Scene, roles: Roles) {
    let top_pct = sc.studio_top_pct.clamp(8, 92) as u32;
    let top_h = ((area.height as u32 * top_pct) / 100).max(3) as u16;
    let foot_h = 1u16;
    let mast_h = 1u16;
    let results_h = area
        .height
        .saturating_sub(mast_h)
        .saturating_sub(top_h)
        .saturating_sub(foot_h)
        .max(6);
    let root = split_v(area, &[mast_h, top_h, results_h, foot_h]);

    crate::widgets::paint_masthead(buf, root[0], roles, &mast_label(sc), &sc.header_right);

    let split = if sc.studio_split.iter().copied().sum::<u16>() < 50 {
        [36u16, 34, 30]
    } else {
        sc.studio_split
    };
    let top = split_h(root[1], &split);

    let t0 = if sc.pane_titles[0].is_empty() {
        "Explorer".to_string()
    } else {
        sc.pane_titles[0].clone()
    };
    let t1 = if sc.pane_titles[1].is_empty() {
        "structure · properties".to_string()
    } else {
        sc.pane_titles[1].clone()
    };
    let t2 = if sc.pane_titles[2].is_empty() {
        "console".to_string()
    } else {
        sc.pane_titles[2].clone()
    };
    let t3 = if sc.pane_titles[3].is_empty() {
        "results".to_string()
    } else {
        sc.pane_titles[3].clone()
    };

    crate::widgets::paint_pane_nodes(buf, top[0], roles, &t0, sc.focus_pane == 0, &sc.panes[0]);
    crate::widgets::paint_pane_nodes(buf, top[1], roles, &t1, sc.focus_pane == 1, &sc.panes[1]);
    crate::widgets::paint_pane_nodes(buf, top[2], roles, &t2, sc.focus_pane == 2, &sc.panes[2]);
    crate::widgets::paint_pane_nodes(buf, root[2], roles, &t3, sc.focus_pane == 3, &sc.panes[3]);

    let foot = if sc.footer.is_empty() {
        "Enter open · / filter · Tab focus · q quit"
    } else {
        sc.footer.as_str()
    };
    let mut foot_line = foot.to_string();
    if !sc.status.is_empty() {
        foot_line = format!("{} · {}", sc.status, foot);
    }
    crate::widgets::paint_footer(buf, root[3], roles, &sc.footer_brand, &foot_line);
}

/// Paint kit scene into a Lyn buffer (live TTY or tests).
pub fn paint_to_buffer(buf: &mut Buffer) {
    let snapshot = with_scene(|sc| {
        (
            sc.palette,
            sc.layout,
            sc.masthead.clone(),
            sc.status.clone(),
            sc.tabs.clone(),
            sc.tab_active,
            sc.body.clone(),
            sc.aside.clone(),
            sc.panes.clone(),
            sc.pane_titles.clone(),
            sc.focus_pane,
            sc.header_right.clone(),
            sc.footer_brand.clone(),
            sc.footer.clone(),
            sc.modal.clone(),
            sc.studio_split,
            sc.studio_top_pct,
        )
    });
    let (
        palette,
        layout_kind,
        masthead,
        status,
        tabs,
        tab_active,
        body,
        aside,
        panes,
        pane_titles,
        focus_pane,
        header_right,
        footer_brand,
        footer,
        modal,
        studio_split,
        studio_top_pct,
    ) = snapshot;
    let roles = Roles::for_palette(palette);
    let area = buf.area();
    buf.fill(area, ' ', Style::default().bg(roles.bg).fg(roles.text));

    let sc = Scene {
        palette,
        layout: layout_kind,
        masthead,
        status,
        tabs,
        tab_active,
        body,
        aside,
        panes,
        pane_titles,
        focus_pane,
        write_pane: 0,
        header_right,
        footer_brand,
        footer,
        modal: modal.clone(),
        dirty: true,
        animate: false,
        studio_split,
        studio_top_pct,
    };

    match layout_kind {
        LayoutKind::Home => paint_home(buf, area, &sc, roles),
        LayoutKind::Studio => paint_studio(buf, area, &sc, roles),
    }

    if let Some(m) = modal.as_ref() {
        crate::widgets::paint_modal_state(buf, area, roles, m);
    }
}

/// Present kit to a writer (dump). Returns true if kit handled the frame.
pub fn present_dump(out: &mut dyn Write, cols: usize) -> Result<bool> {
    if !is_dirty() {
        return Ok(false);
    }
    let text = present_text(cols);
    write!(out, "{text}").map_err(|e| format!("io error: {e}"))?;
    Ok(true)
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn dynamic_structure_title_routes_to_pane_1() {
        clear();
        layout("studio");
        pane("Explorer", 1);
        line("ex-row");
        pane("activity · cols", 0);
        line("TABLE");
        line("COLUMNS");
        let dump = present_text(100);
        assert!(
            dump.contains("COLUMNS"),
            "structure body missing from dump:\n{dump}"
        );
        assert!(
            dump.contains("activity") || dump.contains("cols") || dump.contains("structure"),
            "structure title missing:\n{dump}"
        );
        // Explorer must not be the only place lines landed — structure pane title default
        // should be replaced by dynamic masthead.
        assert!(
            !dump.contains("structure · properties") || dump.contains("activity"),
            "expected dynamic structure title, got default only:\n{dump}"
        );
    }

    #[test]
    fn studio_split_defaults_favor_explorer() {
        clear();
        layout("studio");
        studio_split(36, 34, 30);
        pane("Explorer", 1);
        list_row(1, "calendar_events_long");
        pane("structure · audit_log · cols", 0);
        line("created_at timestamp with time zone");
        pane("console", 0);
        line("SELECT 1");
        pane("results", 0);
        line("ok");
        let dump = present_text(120);
        assert!(
            dump.contains("calendar_events_long") || dump.contains("calendar_events"),
            "explorer name truncated in dump:\n{dump}"
        );
        assert!(
            dump.contains("timestamp") || dump.contains("created_at"),
            "structure line missing:\n{dump}"
        );
    }
}
