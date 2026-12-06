//! Lyn-owned widget primitives (scene commands + painters).
//!
//! Product widgets paint into [`Buffer`] — never ratatui widgets.

use crate::buffer::{Buffer, Rect, Rgb, Style};
use crate::theme::Roles;

#[derive(Debug, Clone)]
pub enum ModalState {
    Text { title: String, body: String },
    Grid {
        title: String,
        meta: String,
        headers: Vec<String>,
        rows: Vec<Vec<String>>,
    },
}

#[derive(Debug, Clone)]
pub enum Node {
    Section(String),
    ListRow { selected: bool, text: String },
    Line(String),
    /// OpenCode-style blocks scanner (`esc interrupt` family) + optional label.
    Scan { indent: u16, label: String },
    /// SQL console line. `caret_col` < 0 → no caret; `sel_lo` < 0 → no range sel.
    /// Legacy: selected=true ⇒ full-line wash; cursor=true ⇒ caret at end (caret_col ignored if <0).
    SqlLine {
        text: String,
        selected: bool,
        cursor: bool,
        caret_col: i64,
        sel_lo: i64,
        sel_hi: i64,
    },
    #[allow(dead_code)]
    Aside(String),
    Table {
        meta: String,
        headers: Vec<String>,
        rows: Vec<Vec<String>>,
        /// Cell cursor in results (`-1` = none).
        cursor_row: i64,
        cursor_col: i64,
    },
}

pub fn paint_masthead(buf: &mut Buffer, area: Rect, roles: Roles, title: &str, right: &str) {
    buf.fill(area, ' ', roles.style_text());
    let mut spans = vec![(title.to_string(), roles.style_masthead())];
    if !right.is_empty() {
        let pad = area
            .width
            .saturating_sub((title.chars().count() + right.chars().count() + 1) as u16)
            .max(1);
        spans.push((" ".repeat(pad as usize), roles.style_text()));
        spans.push((right.to_string(), roles.style_muted()));
    }
    buf.put_spans(area.x, area.y, &spans, area.width);
}

pub fn paint_tabs(buf: &mut Buffer, area: Rect, roles: Roles, labels: &[String], active: i64) {
    buf.fill(area, ' ', roles.style_text());
    let mut spans: Vec<(String, Style)> = Vec::new();
    for (i, lab) in labels.iter().enumerate() {
        if i > 0 {
            spans.push((" · ".into(), roles.style_muted()));
        }
        let on = i as i64 == active;
        let style = if on {
            roles.style_tab_on()
        } else {
            roles.style_tab_off()
        };
        spans.push((format!(" {lab} "), style));
    }
    spans.push(("  (Tab)".into(), roles.style_muted()));
    buf.put_spans(area.x, area.y, &spans, area.width);
}

pub fn paint_status(buf: &mut Buffer, area: Rect, roles: Roles, text: &str) {
    buf.fill(area, ' ', roles.style_text());
    buf.put_str(area.x, area.y, &format!(" {text}"), roles.style_muted(), area.width);
}

pub fn paint_footer(buf: &mut Buffer, area: Rect, roles: Roles, brand: &str, keys: &str) {
    buf.fill(area, ' ', roles.style_text());
    let mut spans: Vec<(String, Style)> = Vec::new();
    if !brand.is_empty() {
        spans.push((
            format!(" {brand} "),
            roles.style_selection(),
        ));
        spans.push(("  ".into(), roles.style_text()));
    }
    for (i, part) in keys.split(" · ").enumerate() {
        if i > 0 {
            spans.push((" · ".into(), roles.style_muted()));
        }
        let part = part.trim();
        if let Some((k, rest)) = part.split_once(' ') {
            spans.push((k.to_string(), roles.style_footer()));
            spans.push((format!(" {rest}"), roles.style_muted()));
        } else {
            spans.push((part.to_string(), roles.style_footer()));
        }
    }
    buf.put_spans(area.x, area.y, &spans, area.width);
}

pub fn paint_body_lines(buf: &mut Buffer, area: Rect, roles: Roles, lines: &[StyledLine]) {
    buf.fill(area, ' ', roles.style_text());
    for (i, line) in lines.iter().enumerate() {
        if i as u16 >= area.height {
            break;
        }
        buf.put_spans(area.x, area.y.saturating_add(i as u16), &line.spans, area.width);
    }
}

/// Keep selected list row in view when the pane is shorter than the list.
fn scroll_window<'a>(lines: &'a [StyledLine], selected_idx: Option<usize>, height: usize) -> &'a [StyledLine] {
    if height == 0 || lines.is_empty() {
        return lines;
    }
    if lines.len() <= height {
        return lines;
    }
    let Some(sel) = selected_idx else {
        return &lines[..height];
    };
    let mut start = sel.saturating_sub(height.saturating_sub(1) / 2);
    if start + height > lines.len() {
        start = lines.len().saturating_sub(height);
    }
    &lines[start..start + height]
}

#[derive(Debug, Clone)]
pub struct StyledLine {
    pub spans: Vec<(String, Style)>,
}

impl StyledLine {
    pub fn plain(s: impl Into<String>, style: Style) -> Self {
        Self {
            spans: vec![(s.into(), style)],
        }
    }
}

pub fn list_row_line(roles: Roles, selected: bool, text: &str) -> StyledLine {
    // Soft wash (hover_bg) — avoid heavy selection bar in Explorer / lists.
    let style = if selected {
        roles.style_row_hover()
    } else {
        roles.style_text()
    };
    StyledLine::plain(format!("    {text}"), style)
}

pub fn section_line(roles: Roles, title: &str) -> StyledLine {
    // Hairline divider + label — clearer Structure / property grouping.
    let label = title.trim();
    let line = if label.is_empty() {
        " ──".to_string()
    } else {
        format!(" ── {label} ")
    };
    StyledLine::plain(line, roles.style_accent().bold())
}

pub fn muted_line(roles: Roles, text: &str) -> StyledLine {
    StyledLine::plain(format!(" {text}"), roles.style_muted())
}

pub fn text_line(roles: Roles, text: &str) -> StyledLine {
    StyledLine::plain(format!(" {text}"), roles.style_text())
}

fn sql_is_keyword(w: &str) -> bool {
    matches!(
        w.to_ascii_lowercase().as_str(),
        "select"
            | "from"
            | "where"
            | "insert"
            | "update"
            | "delete"
            | "create"
            | "drop"
            | "alter"
            | "table"
            | "join"
            | "left"
            | "right"
            | "inner"
            | "outer"
            | "on"
            | "into"
            | "values"
            | "and"
            | "or"
            | "not"
            | "as"
            | "limit"
            | "offset"
            | "order"
            | "group"
            | "by"
            | "having"
            | "with"
            | "union"
            | "all"
            | "distinct"
            | "set"
            | "begin"
            | "commit"
            | "rollback"
            | "explain"
            | "analyze"
            | "primary"
            | "key"
            | "foreign"
            | "references"
            | "null"
            | "true"
            | "false"
            | "case"
            | "when"
            | "then"
            | "else"
            | "end"
            | "in"
            | "is"
            | "like"
            | "between"
            | "exists"
            | "returning"
            | "default"
            | "index"
            | "view"
            | "schema"
            | "database"
    )
}

fn sql_token_style(roles: Roles, kind: &str) -> Style {
    // Follow active palette — no fixed neon blues that fight mono themes.
    match kind {
        "keyword" => Style::default().fg(roles.accent).bg(roles.bg).bold(),
        "string" => Style::default().fg(roles.masthead).bg(roles.bg),
        "comment" => roles.style_muted(),
        "number" => Style::default().fg(roles.footer_key).bg(roles.bg),
        _ => roles.style_text(),
    }
}

/// Lightweight SQL highlighter → spans (keywords / strings / comments / numbers).
pub fn sql_styled_line(roles: Roles, text: &str, selected: bool, cursor: bool) -> StyledLine {
    let caret = if cursor {
        text.chars().count() as i64
    } else {
        -1
    };
    let (lo, hi) = if selected {
        (0, text.chars().count() as i64)
    } else {
        (-1, -1)
    };
    sql_styled_line_ex(roles, text, caret, lo, hi)
}

/// Editor-aware SQL line: caret column + optional [sel_lo, sel_hi) wash (char offsets).
pub fn sql_styled_line_ex(
    roles: Roles,
    text: &str,
    caret_col: i64,
    sel_lo: i64,
    sel_hi: i64,
) -> StyledLine {
    let mut spans: Vec<(String, Style)> = vec![(" ".into(), roles.style_text())];
    let sel_style = Style::default()
        .fg(roles.selection_fg)
        .bg(roles.selection_bg)
        .bold();
    let has_sel = sel_lo >= 0 && sel_hi > sel_lo;
    let paint = |kind: &str, chunk: &str, in_sel: bool| -> (String, Style) {
        if in_sel {
            (chunk.to_string(), sel_style)
        } else {
            (chunk.to_string(), sql_token_style(roles, kind))
        }
    };

    let chars: Vec<char> = text.chars().collect();
    let n = chars.len();
    let push_caret = |spans: &mut Vec<(String, Style)>, at: usize| {
        if caret_col >= 0 && at == caret_col as usize {
            spans.push(("▌".into(), roles.style_accent().bold()));
        }
    };
    push_caret(&mut spans, 0);

    let mut i = 0usize;
    while i < n {
        let start = i;
        // line comment
        if chars[i] == '-' && i + 1 < n && chars[i + 1] == '-' {
            let rest: String = chars[i..].iter().collect();
            let in_sel = has_sel && (start as i64) < sel_hi && (n as i64) > sel_lo;
            spans.push(paint("comment", &rest, in_sel));
            push_caret(&mut spans, n);
            break;
        }
        // string
        if chars[i] == '\'' || chars[i] == '"' {
            let q = chars[i];
            i += 1;
            while i < n {
                if chars[i] == q {
                    i += 1;
                    break;
                }
                if chars[i] == '\\' && i + 1 < n {
                    i += 2;
                    continue;
                }
                i += 1;
            }
        } else if chars[i].is_ascii_digit() {
            i += 1;
            while i < n && (chars[i].is_ascii_digit() || chars[i] == '.') {
                i += 1;
            }
        } else if chars[i].is_ascii_alphabetic() || chars[i] == '_' {
            i += 1;
            while i < n && (chars[i].is_ascii_alphanumeric() || chars[i] == '_') {
                i += 1;
            }
        } else {
            i += 1;
        }
        // Emit token char-by-char so caret/sel boundaries stay exact.
        let kind = {
            let s: String = chars[start..i].iter().collect();
            if s.starts_with("--") {
                "comment"
            } else if s.starts_with('\'') || s.starts_with('"') {
                "string"
            } else if s.chars().next().is_some_and(|c| c.is_ascii_digit()) {
                "number"
            } else if sql_is_keyword(&s) {
                "keyword"
            } else if s.chars().next().is_some_and(|c| c.is_ascii_alphabetic() || c == '_') {
                "plain"
            } else {
                "punct"
            }
        };
        for (off, ch) in chars[start..i].iter().enumerate() {
            let idx = start + off;
            let in_sel = has_sel && (idx as i64) >= sel_lo && (idx as i64) < sel_hi;
            let style = if in_sel {
                sel_style
            } else if kind == "punct" {
                roles.style_muted()
            } else {
                sql_token_style(roles, kind)
            };
            spans.push((ch.to_string(), style));
            push_caret(&mut spans, idx + 1);
        }
    }
    if n == 0 {
        push_caret(&mut spans, 0);
    }
    StyledLine { spans }
}

/// OpenCode `esc interrupt` blocks bar — ice-blue shimmer (original look).
pub fn scan_styled_line(roles: Roles, indent: u16, label: &str) -> StyledLine {
    const HEAD: Rgb = Rgb(0x9e, 0xd7, 0xec);
    const DIM: Rgb = Rgb(0x3a, 0x4f, 0x5c);
    const TRACK: Rgb = Rgb(0x2a, 0x2a, 0x2a);
    let mut spans: Vec<(String, Style)> = Vec::new();
    let pad = indent.saturating_add(1) as usize;
    if pad > 0 {
        spans.push((" ".repeat(pad), roles.style_text()));
    }
    for (ch, trail) in crate::scan_cells() {
        let fg = match trail {
            Some(0) => HEAD,
            Some(i) => {
                let t = (i as f32) / 4.0;
                let a = (1.0 - t * 0.65).clamp(0.35, 1.0);
                Rgb(
                    (HEAD.0 as f32 * a + DIM.0 as f32 * (1.0 - a)) as u8,
                    (HEAD.1 as f32 * a + DIM.1 as f32 * (1.0 - a)) as u8,
                    (HEAD.2 as f32 * a + DIM.2 as f32 * (1.0 - a)) as u8,
                )
            }
            None => TRACK,
        };
        spans.push((ch.to_string(), Style::default().fg(fg).bg(roles.bg)));
    }
    let lab = label.trim();
    if !lab.is_empty() {
        spans.push(("  ".into(), roles.style_text()));
        spans.push((lab.to_string(), roles.style_muted()));
    }
    StyledLine { spans }
}

/// Draw a Lyn box; returns inner content rect.
pub fn paint_box(
    buf: &mut Buffer,
    area: Rect,
    roles: Roles,
    border: Style,
    title: Option<(&str, Style)>,
) -> Rect {
    if area.width < 2 || area.height < 2 {
        return area;
    }
    buf.fill(area, ' ', Style::default().bg(roles.bg).fg(roles.text));
    let w = area.width as usize;

    if let Some((t, ts)) = title {
        let label = format!(" {t} ");
        let lab_n = label.chars().count().min(w.saturating_sub(4));
        let clipped: String = label.chars().take(lab_n).collect();
        let mut spans = vec![("┌─".into(), border)];
        if lab_n > 0 {
            spans.push((clipped, ts));
        }
        let rest = w.saturating_sub(2 + lab_n + 1);
        if rest > 0 {
            spans.push(("─".repeat(rest), border));
        }
        spans.push(("┐".into(), border));
        buf.put_spans(area.x, area.y, &spans, area.width);
    } else {
        buf.put_str(
            area.x,
            area.y,
            &format!("┌{}┐", "─".repeat(w.saturating_sub(2))),
            border,
            area.width,
        );
    }

    for row in 1..area.height.saturating_sub(1) {
        buf.put_char(area.x, area.y + row, '│', border);
        buf.put_char(area.x + area.width - 1, area.y + row, '│', border);
    }
    buf.put_str(
        area.x,
        area.y + area.height - 1,
        &format!("└{}┘", "─".repeat(w.saturating_sub(2))),
        border,
        area.width,
    );
    area.inner_border()
}

fn paint_pane_frame(
    buf: &mut Buffer,
    area: Rect,
    roles: Roles,
    title: &str,
    focused: bool,
) -> Rect {
    let border = if focused {
        roles.style_accent()
    } else {
        roles.style_border()
    };
    let title_style = if focused {
        roles.style_accent().bold()
    } else {
        roles.style_muted()
    };
    paint_box(buf, area, roles, border, Some((title, title_style)))
}

pub fn paint_pane_nodes(
    buf: &mut Buffer,
    area: Rect,
    roles: Roles,
    title: &str,
    focused: bool,
    nodes: &[Node],
) {
    let inner = paint_pane_frame(buf, area, roles, title, focused);
    if nodes.is_empty() {
        return;
    }

    let mut lead: Vec<Node> = Vec::new();
    let mut table: Option<(String, Vec<String>, Vec<Vec<String>>, i64, i64)> = None;
    let mut trail: Vec<Node> = Vec::new();
    for n in nodes {
        match n {
            Node::Table {
                meta,
                headers,
                rows,
                cursor_row,
                cursor_col,
            } if table.is_none() => {
                table = Some((
                    meta.clone(),
                    headers.clone(),
                    rows.clone(),
                    *cursor_row,
                    *cursor_col,
                ));
            }
            other if table.is_none() => lead.push(other.clone()),
            other => trail.push(other.clone()),
        }
    }

    let lead_l = nodes_to_lines(roles, &lead);
    let trail_l = nodes_to_lines(roles, &trail);
    let sel_idx = lead.iter().position(|n| matches!(n, Node::ListRow { selected: true, .. }));
    let mut y = inner.y;
    if table.is_none() {
        // Explorer / structure / console: scroll list so selection stays visible.
        let h = inner.height as usize;
        let window = scroll_window(&lead_l, sel_idx, h);
        if !window.is_empty() {
            paint_body_lines(
                buf,
                Rect::new(inner.x, y, inner.width, inner.height),
                roles,
                window,
            );
        }
        return;
    }

    let lead_h = (lead_l.len() as u16).min(inner.height);
    if lead_h > 0 {
        let window = scroll_window(&lead_l, sel_idx, lead_h as usize);
        paint_body_lines(
            buf,
            Rect::new(inner.x, y, inner.width, lead_h),
            roles,
            window,
        );
        y = y.saturating_add(lead_h);
    }
    if let Some((meta, headers, rows, crow, ccol)) = table.as_ref() {
        let trail_need = trail_l.len() as u16;
        let h = inner.height.saturating_sub(lead_h).saturating_sub(trail_need);
        if h > 0 {
            paint_table_node(
                buf,
                Rect::new(inner.x, y, inner.width, h),
                roles,
                meta,
                headers,
                rows,
                *crow,
                *ccol,
            );
            y = y.saturating_add(h);
        }
    }
    if !trail_l.is_empty() {
        let h = inner.y.saturating_add(inner.height).saturating_sub(y);
        if h > 0 {
            paint_body_lines(
                buf,
                Rect::new(inner.x, y, inner.width, h),
                roles,
                &trail_l,
            );
        }
    }
}

pub fn col_widths(headers: &[String], rows: &[Vec<String>], max_cell: usize) -> Vec<u16> {
    let cols = headers.len();
    let mut widths: Vec<usize> = headers.iter().map(|h| h.chars().count().max(1)).collect();
    for row in rows {
        for (i, cell) in row.iter().enumerate().take(cols) {
            widths[i] = widths[i].max(cell.chars().count().min(max_cell));
        }
    }
    widths
        .into_iter()
        .map(|w| w.clamp(3, max_cell) as u16)
        .collect()
}

fn table_content_width(widths: &[u16]) -> u16 {
    let cells: u16 = widths.iter().sum();
    let pad = (widths.len() as u16).saturating_mul(2);
    let gaps = (widths.len().saturating_sub(1)) as u16;
    cells.saturating_add(pad).saturating_add(gaps)
}

fn clip_pad(s: &str, w: usize) -> String {
    let n = s.chars().count();
    if n > w {
        s.chars().take(w).collect()
    } else {
        format!("{s}{}", " ".repeat(w - n))
    }
}

fn grid_row_spans(roles: Roles, cells: &[&str], widths: &[u16], style: Style) -> Vec<(String, Style)> {
    let mut spans = Vec::new();
    for (i, w) in widths.iter().enumerate() {
        if i > 0 {
            spans.push((" ".into(), roles.style_border()));
        }
        let raw = cells.get(i).copied().unwrap_or("");
        spans.push((format!(" {} ", clip_pad(raw, *w as usize)), style));
    }
    spans
}

fn paint_grid_lines(
    buf: &mut Buffer,
    area: Rect,
    roles: Roles,
    headers: &[String],
    rows: &[Vec<String>],
    widths: &[u16],
    max_rows: usize,
    cursor_row: i64,
    cursor_col: i64,
) {
    let head_refs: Vec<&str> = headers.iter().map(|s| s.as_str()).collect();
    let head = grid_row_spans(roles, &head_refs, widths, roles.style_header());
    buf.put_spans(area.x, area.y, &head, area.width);
    // Scroll so cursor row stays in the visible window.
    let vis = max_rows.min(rows.len());
    let mut start = 0usize;
    if cursor_row >= 0 && vis > 0 {
        let cr = cursor_row as usize;
        if cr >= start + vis {
            start = cr + 1 - vis;
        }
        if cr < start {
            start = cr;
        }
        if start + vis > rows.len() {
            start = rows.len().saturating_sub(vis);
        }
    }
    for (i, row) in rows.iter().skip(start).take(vis).enumerate() {
        let y = area.y.saturating_add(1 + i as u16);
        if y >= area.y.saturating_add(area.height) {
            break;
        }
        let abs_row = start + i;
        let row_selected = cursor_row >= 0 && abs_row == cursor_row as usize;
        let refs: Vec<&str> = (0..headers.len())
            .map(|ci| row.get(ci).map(|s| s.as_str()).unwrap_or(""))
            .collect();
        if row_selected && cursor_col >= 0 {
            let mut spans = Vec::new();
            for (ci, w) in widths.iter().enumerate() {
                if ci > 0 {
                    spans.push((" ".into(), roles.style_border()));
                }
                let raw = refs.get(ci).copied().unwrap_or("");
                let style = if ci == cursor_col as usize {
                    roles.style_cell_focus()
                } else {
                    roles.style_row_hover()
                };
                spans.push((format!(" {} ", clip_pad(raw, *w as usize)), style));
            }
            buf.put_spans(area.x, y, &spans, area.width);
        } else {
            let style = if row_selected {
                roles.style_row_hover()
            } else if abs_row % 2 == 1 {
                roles.style_muted()
            } else {
                roles.style_text()
            };
            let spans = grid_row_spans(roles, &refs, widths, style);
            buf.put_spans(area.x, y, &spans, area.width);
        }
    }
}

pub fn paint_table_node(
    buf: &mut Buffer,
    area: Rect,
    roles: Roles,
    meta: &str,
    headers: &[String],
    rows: &[Vec<String>],
    cursor_row: i64,
    cursor_col: i64,
) {
    if headers.is_empty() || area.height == 0 || area.width == 0 {
        return;
    }
    let mut y = area.y;
    let mut h = area.height;
    if !meta.is_empty() && h > 0 {
        buf.put_str(area.x, y, &format!(" {meta}"), roles.style_muted(), area.width);
        y = y.saturating_add(1);
        h = h.saturating_sub(1);
    }
    if h == 0 {
        return;
    }
    let max_cell = ((area.width as usize).saturating_sub(4) / headers.len().max(1)).clamp(6, 40);
    let widths = col_widths(headers, rows, max_cell);
    let max_rows = h.saturating_sub(1) as usize;
    paint_grid_lines(
        buf,
        Rect::new(area.x, y, area.width, h),
        roles,
        headers,
        rows,
        &widths,
        max_rows,
        cursor_row,
        cursor_col,
    );
}

fn paint_modal_chrome(
    buf: &mut Buffer,
    screen: Rect,
    roles: Roles,
    title: &str,
    content_w: u16,
    content_h: u16,
) -> Rect {
    buf.fill(screen, ' ', Style::default().bg(roles.bg).fg(roles.text));
    let max_w = screen.width.saturating_sub(4).max(20);
    let max_h = screen.height.saturating_sub(2).max(6);
    let w = content_w.saturating_add(4).clamp(28, max_w);
    let h = content_h.saturating_add(4).clamp(6, max_h);
    let x = screen.x + (screen.width.saturating_sub(w)) / 2;
    let y = screen.y + (screen.height.saturating_sub(h)) / 2;
    let area = Rect::new(x, y, w, h);
    let inner = paint_box(buf, area, roles, roles.style_accent(), None);
    let title_spans = vec![
        (
            " ADMIN ".into(),
            Style::default().fg(roles.bg).bg(roles.text).bold(),
        ),
        (
            format!(" {title} "),
            roles.style_text().bold(),
        ),
    ];
    buf.put_spans(inner.x, inner.y, &title_spans, inner.width);
    inner
}

pub fn paint_modal_state(buf: &mut Buffer, screen: Rect, roles: Roles, modal: &ModalState) {
    match modal {
        ModalState::Text { title, body } => {
            let body_lines: Vec<&str> = body.lines().collect();
            let longest = body_lines
                .iter()
                .map(|l| l.chars().count())
                .max()
                .unwrap_or(20)
                .max(title.chars().count() + 10);
            let content_w = (longest as u16).saturating_add(2);
            let content_h = (body_lines.len() as u16).saturating_add(2);
            let inner = paint_modal_chrome(buf, screen, roles, title, content_w, content_h);
            let mut y = inner.y.saturating_add(1);
            for raw in &body_lines {
                if y >= inner.y.saturating_add(inner.height).saturating_sub(1) {
                    break;
                }
                buf.put_str(
                    inner.x.saturating_add(1),
                    y,
                    raw,
                    roles.style_text(),
                    inner.width.saturating_sub(1),
                );
                y = y.saturating_add(1);
            }
            let hint_y = inner.y.saturating_add(inner.height.saturating_sub(1));
            buf.put_str(
                inner.x,
                hint_y,
                " Esc / Enter  dismiss",
                roles.style_muted(),
                inner.width,
            );
        }
        ModalState::Grid {
            title,
            meta,
            headers,
            rows,
        } => {
            let widths = col_widths(headers, rows, 28);
            let table_w = table_content_width(&widths);
            let meta_w = meta.chars().count() as u16;
            let title_w = (title.chars().count() as u16).saturating_add(10);
            let content_w = table_w.max(meta_w).max(title_w).max(24);
            let show_rows = rows.len().min(24);
            let content_h = (if meta.is_empty() { 0 } else { 1 }) + 1 + (show_rows as u16) + 2;
            let inner = paint_modal_chrome(buf, screen, roles, title, content_w, content_h);
            let mut y = inner.y.saturating_add(1);
            let mut h = inner.height.saturating_sub(1);
            if !meta.is_empty() && h > 0 {
                buf.put_str(
                    inner.x.saturating_add(1),
                    y,
                    &format!(" {meta}"),
                    roles.style_muted(),
                    inner.width.saturating_sub(1),
                );
                y = y.saturating_add(1);
                h = h.saturating_sub(1);
            }
            let table_h = h.saturating_sub(1).max(1);
            let max_rows = table_h.saturating_sub(1) as usize;
            paint_grid_lines(
                buf,
                Rect::new(inner.x.saturating_add(1), y, inner.width.saturating_sub(1).max(1), table_h),
                roles,
                headers,
                rows,
                &widths,
                max_rows,
                0,
                0,
            );
            let hint_y = inner.y.saturating_add(inner.height.saturating_sub(1));
            buf.put_str(
                inner.x,
                hint_y,
                " Esc / Enter  dismiss",
                roles.style_muted(),
                inner.width,
            );
        }
    }
}

pub fn format_grid(meta: &str, headers: &[String], rows: &[Vec<String>], max_rows: usize) -> String {
    if headers.is_empty() {
        return meta.to_string();
    }
    let widths = col_widths(headers, rows, 28);
    let widths: Vec<usize> = widths.iter().map(|w| *w as usize).collect();
    let rule = |left: char, mid: char, sep: char, right: char| -> String {
        let mut s = String::new();
        s.push(left);
        for (i, w) in widths.iter().enumerate() {
            if i > 0 {
                s.push(sep);
            }
            s.push_str(&mid.to_string().repeat(*w + 2));
        }
        s.push(right);
        s
    };
    let mut out = String::new();
    if !meta.is_empty() {
        out.push_str(meta);
        out.push('\n');
    }
    out.push_str(&rule('┌', '─', '┬', '┐'));
    out.push('\n');
    out.push('│');
    for (i, h) in headers.iter().enumerate() {
        if i > 0 {
            out.push('│');
        }
        out.push(' ');
        out.push_str(&clip_pad(h, widths[i]));
        out.push(' ');
    }
    out.push('│');
    out.push('\n');
    out.push_str(&rule('├', '─', '┼', '┤'));
    out.push('\n');
    for row in rows.iter().take(max_rows) {
        out.push('│');
        for (i, w) in widths.iter().enumerate() {
            if i > 0 {
                out.push('│');
            }
            let cell = row.get(i).map(|s| s.as_str()).unwrap_or("");
            let clipped: String = cell.chars().take(*w).collect();
            out.push(' ');
            out.push_str(&clip_pad(&clipped, *w));
            out.push(' ');
        }
        out.push('│');
        out.push('\n');
    }
    out.push_str(&rule('└', '─', '┴', '┘'));
    out.push('\n');
    if rows.len() > max_rows {
        out.push_str(&format!("… +{} more rows\n", rows.len() - max_rows));
    }
    out
}

pub fn nodes_to_lines(roles: Roles, nodes: &[Node]) -> Vec<StyledLine> {
    let mut lines = Vec::new();
    for n in nodes {
        match n {
            Node::Section(t) => lines.push(section_line(roles, t)),
            Node::ListRow { selected, text } => {
                lines.push(list_row_line(roles, *selected, text));
            }
            Node::Scan { indent, label } => lines.push(scan_styled_line(roles, *indent, label)),
            Node::SqlLine {
                text,
                selected,
                cursor,
                caret_col,
                sel_lo,
                sel_hi,
            } => {
                if *caret_col >= 0 || *sel_lo >= 0 {
                    lines.push(sql_styled_line_ex(
                        roles, text, *caret_col, *sel_lo, *sel_hi,
                    ));
                } else {
                    lines.push(sql_styled_line(roles, text, *selected, *cursor));
                }
            }
            Node::Line(t) => {
                if t.contains('✓')
                    || t.starts_with("health")
                    || t.starts_with("e edit")
                    || t.starts_with("No favorites")
                {
                    lines.push(muted_line(roles, t));
                } else {
                    lines.push(text_line(roles, t));
                }
            }
            Node::Aside(t) => lines.push(muted_line(roles, t)),
            Node::Table {
                meta,
                headers,
                rows,
                ..
            } => {
                for raw in format_grid(meta, headers, rows, 200).lines() {
                    if !meta.is_empty() && raw == meta.as_str() {
                        lines.push(muted_line(roles, raw));
                    } else if raw.starts_with('┌')
                        || raw.starts_with('├')
                        || raw.starts_with('└')
                        || raw.contains('─')
                    {
                        lines.push(StyledLine::plain(raw.to_string(), roles.style_border()));
                    } else if raw.starts_with('│') {
                        lines.push(StyledLine::plain(raw.to_string(), roles.style_text()));
                    } else {
                        lines.push(muted_line(roles, raw));
                    }
                }
            }
        }
    }
    lines
}

pub fn nodes_to_dump(nodes: &[Node]) -> Vec<String> {
    let mut lines = Vec::new();
    for n in nodes {
        match n {
            Node::Section(t) => lines.push(format!(" {t}")),
            Node::ListRow { selected, text } => {
                if *selected {
                    lines.push(format!("  [ {text} ]"));
                } else {
                    lines.push(format!("    {text}"));
                }
            }
            Node::Line(t) => lines.push(format!(" {t}")),
            Node::Scan { indent, label } => {
                let bar: String = crate::scan_cells().into_iter().map(|(ch, _)| ch).collect();
                let pad = " ".repeat((*indent as usize).saturating_add(1));
                if label.is_empty() {
                    lines.push(format!("{pad}{bar}"));
                } else {
                    lines.push(format!("{pad}{bar}  {label}"));
                }
            }
            Node::SqlLine {
                text,
                selected,
                cursor,
                caret_col,
                sel_lo,
                ..
            } => {
                let mark = if *selected || *sel_lo >= 0 { "[sel] " } else { "" };
                let cur = if *cursor || *caret_col >= 0 { "▌" } else { "" };
                lines.push(format!(" {mark}{text}{cur}"));
            }
            Node::Aside(t) => lines.push(format!("  {t}")),
            Node::Table {
                meta,
                headers,
                rows,
                ..
            } => {
                for line in format_grid(meta, headers, rows, 40).lines() {
                    lines.push(format!(" {line}"));
                }
            }
        }
    }
    lines
}

fn dump_modal(modal: Option<&ModalState>) -> Vec<String> {
    let mut out = Vec::new();
    match modal {
        Some(ModalState::Text { title, body }) => {
            out.push(format!("modal · {title}"));
            out.push(body.clone());
        }
        Some(ModalState::Grid {
            title,
            meta,
            headers,
            rows,
        }) => {
            out.push(format!("modal · {title}"));
            out.push(format_grid(meta, headers, rows, 40));
        }
        None => {}
    }
    out
}

pub fn dump_home(
    masthead: &str,
    status: &str,
    tabs: Option<(&[String], i64)>,
    body: &[String],
    brand: &str,
    footer: &str,
    modal: Option<&ModalState>,
    cols: usize,
) -> String {
    let _ = cols;
    let mut out = Vec::new();
    out.push(masthead.to_string());
    if !status.is_empty() {
        out.push(format!(" {status}"));
    }
    if let Some((labels, active)) = tabs {
        let mut s = String::new();
        for (i, lab) in labels.iter().enumerate() {
            if i > 0 {
                s.push_str(" · ");
            }
            if i as i64 == active {
                s.push('[');
                s.push_str(lab);
                s.push(']');
            } else {
                s.push(' ');
                s.push_str(lab);
                s.push(' ');
            }
        }
        s.push_str("  (Tab)");
        out.push(s);
    }
    out.push(String::new());
    for line in body {
        out.push(format!("  {line}"));
    }
    out.push(String::new());
    if !footer.is_empty() || !brand.is_empty() {
        if brand.is_empty() {
            out.push(footer.to_string());
        } else {
            out.push(format!("[{brand}]  {footer}"));
        }
    }
    out.extend(dump_modal(modal));
    let mut text = out.join("\n");
    text.push('\n');
    text
}

pub fn dump_studio(
    masthead: &str,
    status: &str,
    titles: &[String; 4],
    focus: i64,
    panes: &[Vec<String>; 4],
    footer: &str,
    modal: Option<&ModalState>,
    cols: usize,
) -> String {
    let mut out = Vec::new();
    out.push(masthead.to_string());
    if !status.is_empty() {
        out.push(format!(" {status}"));
    }
    let inner = cols.saturating_sub(4).max(30);
    let w0 = (inner * 22 / 100).clamp(12, 22);
    let w1 = (inner * 28 / 100).clamp(14, 26);
    let w2 = inner.saturating_sub(w0 + w1).max(16);
    let mark = |i: i64, title: &str| -> String {
        if i == focus {
            format!("[{title}]")
        } else {
            format!(" {title} ")
        }
    };
    out.push(format!(
        "+{}+{}+{}+",
        pad_fill(&mark(0, &titles[0]), w0, '-'),
        pad_fill(&mark(1, &titles[1]), w1, '-'),
        pad_fill(&mark(2, &titles[2]), w2, '-')
    ));
    let n = panes[0]
        .len()
        .max(panes[1].len())
        .max(panes[2].len())
        .max(6);
    for i in 0..n {
        let a = panes[0].get(i).map(|s| s.as_str()).unwrap_or("");
        let b = panes[1].get(i).map(|s| s.as_str()).unwrap_or("");
        let c = panes[2].get(i).map(|s| s.as_str()).unwrap_or("");
        out.push(format!(
            "|{}|{}|{}|",
            trunc(a, w0),
            trunc(b, w1),
            trunc(c, w2)
        ));
    }
    out.push(format!(
        "+{}+{}+{}+",
        pad_fill("", w0, '-'),
        pad_fill("", w1, '-'),
        pad_fill("", w2, '-')
    ));
    let res_w = cols.saturating_sub(2).max(8);
    let res_mark = if focus == 3 {
        format!("[{}]", titles[3])
    } else {
        format!(" {}", titles[3])
    };
    out.push(format!("+{}+", pad_fill(&res_mark, res_w, '-')));
    if panes[3].is_empty() {
        out.push(format!("|{}|", trunc(" F5 run", res_w)));
    } else {
        for line in &panes[3] {
            out.push(format!("|{}|", trunc(line, res_w)));
        }
    }
    out.push(format!("+{}+", pad_fill("", res_w, '-')));
    if !footer.is_empty() {
        out.push(footer.to_string());
    }
    out.extend(dump_modal(modal));
    let mut text = out.join("\n");
    text.push('\n');
    text
}

fn trunc(s: &str, w: usize) -> String {
    let mut out: String = s.chars().take(w).collect();
    while out.chars().count() < w {
        out.push(' ');
    }
    out
}

fn pad_fill(label: &str, w: usize, fill: char) -> String {
    let mut out: String = label.chars().take(w).collect();
    while out.chars().count() < w {
        out.push(fill);
    }
    out
}
