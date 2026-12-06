//! Lyn TUI cell buffer — product paint target (not ratatui Frame).

use crossterm::style::{Color as CtColor, SetBackgroundColor, SetForegroundColor};
use crossterm::{cursor, QueueableCommand};
use std::io::{self, Write};

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub struct Rgb(pub u8, pub u8, pub u8);

impl Rgb {
    pub fn to_crossterm(self) -> CtColor {
        CtColor::Rgb {
            r: self.0,
            g: self.1,
            b: self.2,
        }
    }
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Default)]
pub struct Style {
    pub fg: Option<Rgb>,
    pub bg: Option<Rgb>,
    pub bold: bool,
}

impl Style {
    pub fn fg(mut self, c: Rgb) -> Self {
        self.fg = Some(c);
        self
    }
    pub fn bg(mut self, c: Rgb) -> Self {
        self.bg = Some(c);
        self
    }
    pub fn bold(mut self) -> Self {
        self.bold = true;
        self
    }
}

#[derive(Debug, Clone, Copy)]
pub struct Cell {
    pub ch: char,
    pub style: Style,
}

impl Default for Cell {
    fn default() -> Self {
        Self {
            ch: ' ',
            style: Style::default(),
        }
    }
}

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub struct Rect {
    pub x: u16,
    pub y: u16,
    pub width: u16,
    pub height: u16,
}

impl Rect {
    pub fn new(x: u16, y: u16, width: u16, height: u16) -> Self {
        Self {
            x,
            y,
            width,
            height,
        }
    }

    pub fn inner_border(self) -> Self {
        if self.width < 2 || self.height < 2 {
            return self;
        }
        Self {
            x: self.x.saturating_add(1),
            y: self.y.saturating_add(1),
            width: self.width.saturating_sub(2).max(1),
            height: self.height.saturating_sub(2).max(1),
        }
    }
}

#[derive(Debug, Clone)]
pub struct Buffer {
    pub width: u16,
    pub height: u16,
    cells: Vec<Cell>,
}

impl Buffer {
    pub fn new(width: u16, height: u16) -> Self {
        let n = (width as usize).saturating_mul(height as usize);
        Self {
            width,
            height,
            cells: vec![Cell::default(); n.max(1)],
        }
    }

    pub fn area(&self) -> Rect {
        Rect::new(0, 0, self.width, self.height)
    }

    fn idx(&self, x: u16, y: u16) -> Option<usize> {
        if x >= self.width || y >= self.height {
            return None;
        }
        Some(y as usize * self.width as usize + x as usize)
    }

    pub fn fill(&mut self, area: Rect, ch: char, style: Style) {
        for y in area.y..area.y.saturating_add(area.height).min(self.height) {
            for x in area.x..area.x.saturating_add(area.width).min(self.width) {
                if let Some(i) = self.idx(x, y) {
                    self.cells[i] = Cell { ch, style };
                }
            }
        }
    }

    pub fn put_char(&mut self, x: u16, y: u16, ch: char, style: Style) {
        if let Some(i) = self.idx(x, y) {
            self.cells[i] = Cell { ch, style };
        }
    }

    /// Write a string at (x,y) clipped to `max_w` columns (does not wrap).
    pub fn put_str(&mut self, x: u16, y: u16, s: &str, style: Style, max_w: u16) {
        let mut cx = x;
        let end = x.saturating_add(max_w);
        for ch in s.chars() {
            if cx >= end || cx >= self.width {
                break;
            }
            self.put_char(cx, y, ch, style);
            cx = cx.saturating_add(1);
        }
    }

    pub fn put_spans(&mut self, x: u16, y: u16, spans: &[(String, Style)], max_w: u16) {
        let mut cx = x;
        let end = x.saturating_add(max_w);
        for (text, style) in spans {
            for ch in text.chars() {
                if cx >= end || cx >= self.width {
                    return;
                }
                self.put_char(cx, y, ch, *style);
                cx = cx.saturating_add(1);
            }
        }
    }

    pub fn dump_text(&self) -> String {
        let mut lines = Vec::with_capacity(self.height as usize);
        for y in 0..self.height {
            let mut s = String::new();
            for x in 0..self.width {
                if let Some(i) = self.idx(x, y) {
                    s.push(self.cells[i].ch);
                }
            }
            lines.push(s.trim_end().to_string());
        }
        while lines.last().is_some_and(|l| l.is_empty()) {
            lines.pop();
        }
        let mut out = lines.join("\n");
        out.push('\n');
        out
    }

    /// Flush buffer to stdout via crossterm (live TTY).
    /// Overwrites in place — no full-screen Clear (that caused visible flicker).
    pub fn flush_tty(&self) -> io::Result<()> {
        let mut out = io::stdout();
        out.queue(cursor::Hide)?;
        out.queue(cursor::MoveTo(0, 0))?;
        let mut last = Style::default();
        // Force a style reset once so stale attrs from the previous frame don't leak.
        out.queue(crossterm::style::SetAttribute(
            crossterm::style::Attribute::Reset,
        ))?;
        out.queue(SetForegroundColor(CtColor::Reset))?;
        out.queue(SetBackgroundColor(CtColor::Reset))?;
        for y in 0..self.height {
            out.queue(cursor::MoveTo(0, y))?;
            for x in 0..self.width {
                let cell = self.cells[self.idx(x, y).unwrap()];
                if cell.style.fg != last.fg {
                    match cell.style.fg {
                        Some(fg) => out.queue(SetForegroundColor(fg.to_crossterm()))?,
                        None => out.queue(SetForegroundColor(CtColor::Reset))?,
                    };
                }
                if cell.style.bg != last.bg {
                    match cell.style.bg {
                        Some(bg) => out.queue(SetBackgroundColor(bg.to_crossterm()))?,
                        None => out.queue(SetBackgroundColor(CtColor::Reset))?,
                    };
                }
                if cell.style.bold != last.bold {
                    if cell.style.bold {
                        out.queue(crossterm::style::SetAttribute(
                            crossterm::style::Attribute::Bold,
                        ))?;
                    } else {
                        out.queue(crossterm::style::SetAttribute(
                            crossterm::style::Attribute::NormalIntensity,
                        ))?;
                    }
                }
                last = cell.style;
                write!(out, "{}", cell.ch)?;
            }
        }
        out.queue(crossterm::style::SetAttribute(
            crossterm::style::Attribute::Reset,
        ))?;
        out.queue(cursor::MoveTo(0, 0))?;
        out.flush()?;
        Ok(())
    }
}

/// Horizontal split by percentages (sum need not be 100 — last takes remainder).
pub fn split_h(area: Rect, pcts: &[u16]) -> Vec<Rect> {
    if pcts.is_empty() {
        return vec![area];
    }
    let mut out = Vec::with_capacity(pcts.len());
    let mut x = area.x;
    let mut used = 0u16;
    for (i, p) in pcts.iter().enumerate() {
        let w = if i + 1 == pcts.len() {
            area.width.saturating_sub(used)
        } else {
            ((area.width as u32 * *p as u32) / 100) as u16
        };
        out.push(Rect::new(x, area.y, w.max(1), area.height));
        x = x.saturating_add(w);
        used = used.saturating_add(w);
    }
    out
}

/// Vertical split by fixed lengths; last `0` means Min(remainder).
pub fn split_v(area: Rect, lengths: &[u16]) -> Vec<Rect> {
    if lengths.is_empty() {
        return vec![area];
    }
    let mut out = Vec::with_capacity(lengths.len());
    // Sum fixed, give remainder to zeros (flex).
    let fixed: u16 = lengths.iter().filter(|&&l| l > 0).sum();
    let zeros = lengths.iter().filter(|&&l| l == 0).count() as u16;
    let rem = area.height.saturating_sub(fixed);
    let each_flex = if zeros == 0 {
        0
    } else {
        rem / zeros.max(1)
    };
    let mut flex_left = rem;
    let mut y = area.y;
    for (i, len) in lengths.iter().enumerate() {
        let h = if *len == 0 {
            if i + 1 == lengths.len() {
                flex_left
            } else {
                let h = each_flex;
                flex_left = flex_left.saturating_sub(h);
                h
            }
        } else {
            *len
        };
        let max_h = area.height.saturating_sub(y.saturating_sub(area.y));
        out.push(Rect::new(area.x, y, area.width, h.max(1).min(max_h)));
        y = y.saturating_add(h);
    }
    out
}

pub fn inset(area: Rect, x: u16, y: u16) -> Rect {
    let x = x.min(area.width.saturating_sub(1));
    let y = y.min(area.height.saturating_sub(1));
    Rect {
        x: area.x.saturating_add(x),
        y: area.y.saturating_add(y),
        width: area.width.saturating_sub(x.saturating_mul(2)).max(1),
        height: area.height.saturating_sub(y.saturating_mul(2)).max(1),
    }
}
