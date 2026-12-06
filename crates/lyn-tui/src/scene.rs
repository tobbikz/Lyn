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
        self.modal = None;
        self.dirty = false;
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
/// `focused != 0` marks this pane as the accent/focus owner.
pub fn pane(title: &str, focused: i64) {
    with_scene(|sc| {
        sc.layout = LayoutKind::Studio;
        let key = title.trim().to_ascii_lowercase();
        let idx = match key.as_str() {
            "explorer" | "0" => 0,
            "structure" | "1" => 1,
            "console" | "2" => 2,
            "results" | "result" | "3" => 3,
            _ if key.contains("explor") => 0,
            _ if key.contains("struct") || key.contains("propert") => 1,
            _ if key.contains("console") || key.contains("sql") => 2,
            _ if key.contains("result") => 3,
            _ => sc.write_pane.clamp(0, 3) as usize,
        };
        sc.pane_titles[idx] = match idx {
            0 => "Explorer".into(),
            1 => {
                if title.to_ascii_lowercase().contains("struct") || key == "1" {
                    // Zap uses dynamic "structure · b · properties"
                    if title.eq_ignore_ascii_case("structure") || key == "1" {
                        "structure · properties".into()
                    } else {
                        title.into()
                    }
                } else {
                    title.into()
                }
            }
            2 => "console".into(),
            _ => "results".into(),
        };
        if idx == 1 && (key == "structure" || key == "1") {
            sc.pane_titles[1] = "structure · properties".into();
        }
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
    let top_h = ((area.height as u32 * 58) / 100).max(6) as u16;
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

    let top = split_h(root[1], &[22, 28, 50]);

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
