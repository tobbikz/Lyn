//! Lyn TUI semantic roles + built-in palettes (original kit).

use crate::buffer::{Rgb, Style};

#[derive(Debug, Clone, Copy, PartialEq, Eq, Default)]
pub enum Palette {
    Black,
    #[default]
    Dark,
    Nord,
    Mocha,
    Tokyo,
    Dracula,
    White,
    /// OpenCode-inspired: black/gray chrome + cobalt accents.
    Opencode,
}

impl Palette {
    pub fn parse(name: &str) -> Self {
        match name.trim().to_ascii_lowercase().as_str() {
            "black" | "amoled" => Self::Black,
            "dark" | "datarig" => Self::Dark,
            "nord" => Self::Nord,
            "mocha" | "catppuccin" => Self::Mocha,
            "tokyo" | "tokyonight" => Self::Tokyo,
            "dracula" => Self::Dracula,
            "white" | "light" => Self::White,
            "opencode" | "open-code" | "cobalt" => Self::Opencode,
            _ => Self::Dark,
        }
    }

    pub fn name(self) -> &'static str {
        match self {
            Self::Black => "black",
            Self::Dark => "dark",
            Self::Nord => "nord",
            Self::Mocha => "mocha",
            Self::Tokyo => "tokyo",
            Self::Dracula => "dracula",
            Self::White => "white",
            Self::Opencode => "opencode",
        }
    }
}

#[derive(Debug, Clone, Copy)]
pub struct Roles {
    pub bg: Rgb,
    pub text: Rgb,
    pub muted: Rgb,
    pub border: Rgb,
    pub accent: Rgb,
    pub selection_fg: Rgb,
    pub selection_bg: Rgb,
    /// Soft row hover / focus wash (Results grid) — not full invert.
    pub hover_bg: Rgb,
    pub footer_key: Rgb,
    #[allow(dead_code)]
    pub ok: Rgb,
    #[allow(dead_code)]
    pub err: Rgb,
    pub masthead: Rgb,
}

impl Roles {
    pub fn for_palette(p: Palette) -> Self {
        match p {
            Palette::Black => Self {
                bg: Rgb(0x00, 0x00, 0x00),
                text: Rgb(0xe6, 0xe6, 0xe6),
                muted: Rgb(0x80, 0x80, 0x80),
                border: Rgb(0x40, 0x40, 0x40),
                accent: Rgb(0xe6, 0xe6, 0xe6),
                // Soft selection (tabs/focus) — avoid harsh full invert on Black.
                selection_fg: Rgb(0xe6, 0xe6, 0xe6),
                selection_bg: Rgb(0x2a, 0x2a, 0x2a),
                hover_bg: Rgb(0x1a, 0x1a, 0x1a),
                footer_key: Rgb(0xc0, 0xc0, 0xc0),
                ok: Rgb(0x7c, 0xc4, 0x7c),
                err: Rgb(0xe0, 0x60, 0x60),
                masthead: Rgb(0xff, 0xff, 0xff),
            },
            Palette::Dark => Self {
                bg: Rgb(0x00, 0x00, 0x00),
                text: Rgb(0xe6, 0xe6, 0xe6),
                muted: Rgb(0x88, 0x88, 0x88),
                border: Rgb(0x2e, 0x34, 0x40),
                accent: Rgb(0x4f, 0xb3, 0xa9),
                selection_fg: Rgb(0xe6, 0xe6, 0xe6),
                selection_bg: Rgb(0x2a, 0x3b, 0x4d),
                hover_bg: Rgb(0x16, 0x1f, 0x28),
                footer_key: Rgb(0xc0, 0xc0, 0xc0),
                ok: Rgb(0x7c, 0xc4, 0x7c),
                err: Rgb(0xe0, 0x60, 0x60),
                masthead: Rgb(0x4f, 0xb3, 0xa9),
            },
            Palette::Nord => Self {
                bg: Rgb(0x2e, 0x34, 0x40),
                text: Rgb(0xec, 0xef, 0xf4),
                muted: Rgb(0x7b, 0x88, 0xa1),
                border: Rgb(0x3b, 0x42, 0x52),
                accent: Rgb(0x88, 0xc0, 0xd0),
                selection_fg: Rgb(0xec, 0xef, 0xf4),
                selection_bg: Rgb(0x3b, 0x48, 0x5c),
                hover_bg: Rgb(0x35, 0x3e, 0x4f),
                footer_key: Rgb(0xd8, 0xde, 0xe9),
                ok: Rgb(0xa3, 0xbe, 0x8c),
                err: Rgb(0xbf, 0x61, 0x6a),
                masthead: Rgb(0x88, 0xc0, 0xd0),
            },
            Palette::Mocha => Self {
                bg: Rgb(0x1e, 0x1e, 0x2e),
                text: Rgb(0xcd, 0xd6, 0xf4),
                muted: Rgb(0x6c, 0x70, 0x86),
                border: Rgb(0x31, 0x32, 0x44),
                accent: Rgb(0xcb, 0xa6, 0xf7),
                selection_fg: Rgb(0xcd, 0xd6, 0xf4),
                selection_bg: Rgb(0x35, 0x36, 0x4e),
                hover_bg: Rgb(0x28, 0x28, 0x3c),
                footer_key: Rgb(0xba, 0xc2, 0xde),
                ok: Rgb(0xa6, 0xe3, 0xa1),
                err: Rgb(0xf3, 0x8b, 0xa8),
                masthead: Rgb(0xcb, 0xa6, 0xf7),
            },
            Palette::Tokyo => Self {
                bg: Rgb(0x1a, 0x1b, 0x26),
                text: Rgb(0xc0, 0xca, 0xf5),
                muted: Rgb(0x56, 0x5f, 0x89),
                border: Rgb(0x24, 0x28, 0x3b),
                accent: Rgb(0x7a, 0xa2, 0xf7),
                selection_fg: Rgb(0xc0, 0xca, 0xf5),
                selection_bg: Rgb(0x2a, 0x2e, 0x45),
                hover_bg: Rgb(0x20, 0x22, 0x33),
                footer_key: Rgb(0xa9, 0xb1, 0xd6),
                ok: Rgb(0x9e, 0xce, 0x6a),
                err: Rgb(0xf7, 0x76, 0x8e),
                masthead: Rgb(0x7a, 0xa2, 0xf7),
            },
            Palette::Dracula => Self {
                bg: Rgb(0x28, 0x2a, 0x36),
                text: Rgb(0xf8, 0xf8, 0xf2),
                muted: Rgb(0x62, 0x72, 0xa4),
                border: Rgb(0x44, 0x47, 0x5a),
                accent: Rgb(0xbd, 0x93, 0xf9),
                selection_fg: Rgb(0xf8, 0xf8, 0xf2),
                selection_bg: Rgb(0x3a, 0x3d, 0x4e),
                hover_bg: Rgb(0x31, 0x33, 0x42),
                footer_key: Rgb(0xf8, 0xf8, 0xf2),
                ok: Rgb(0x50, 0xfa, 0x7b),
                err: Rgb(0xff, 0x55, 0x55),
                masthead: Rgb(0xbd, 0x93, 0xf9),
            },
            Palette::White => Self {
                bg: Rgb(0xff, 0xff, 0xff),
                text: Rgb(0x1a, 0x1a, 0x1a),
                muted: Rgb(0x70, 0x70, 0x70),
                border: Rgb(0xc0, 0xc0, 0xc0),
                accent: Rgb(0x1a, 0x1a, 0x1a),
                selection_fg: Rgb(0x1a, 0x1a, 0x1a),
                selection_bg: Rgb(0xe8, 0xe8, 0xe8),
                hover_bg: Rgb(0xf2, 0xf2, 0xf2),
                footer_key: Rgb(0x40, 0x40, 0x40),
                ok: Rgb(0x2e, 0x7d, 0x32),
                err: Rgb(0xc6, 0x28, 0x28),
                masthead: Rgb(0x1a, 0x1a, 0x1a),
            },
            // OpenCode: pure black + charcoal panels + cobalt (#4d78cc) accents.
            Palette::Opencode => Self {
                bg: Rgb(0x00, 0x00, 0x00),
                text: Rgb(0xcc, 0xcc, 0xcc),
                muted: Rgb(0x66, 0x66, 0x66),
                border: Rgb(0x2a, 0x2a, 0x2a),
                accent: Rgb(0x4d, 0x78, 0xcc),
                selection_fg: Rgb(0x00, 0x00, 0x00),
                selection_bg: Rgb(0xc8, 0xc8, 0xc8),
                hover_bg: Rgb(0x1a, 0x1a, 0x1a),
                footer_key: Rgb(0x99, 0x99, 0x99),
                ok: Rgb(0x4d, 0x78, 0xcc),
                err: Rgb(0xe0, 0x60, 0x60),
                masthead: Rgb(0x4d, 0x78, 0xcc),
            },
        }
    }

    pub fn style_text(self) -> Style {
        Style::default().fg(self.text).bg(self.bg)
    }
    pub fn style_muted(self) -> Style {
        Style::default().fg(self.muted).bg(self.bg)
    }
    pub fn style_masthead(self) -> Style {
        Style::default().fg(self.masthead).bg(self.bg).bold()
    }
    pub fn style_accent(self) -> Style {
        Style::default().fg(self.accent).bg(self.bg)
    }
    pub fn style_footer(self) -> Style {
        Style::default().fg(self.footer_key).bg(self.bg)
    }
    pub fn style_tab_on(self) -> Style {
        Style::default()
            .fg(self.selection_fg)
            .bg(self.selection_bg)
            .bold()
    }
    pub fn style_tab_off(self) -> Style {
        self.style_muted()
    }
    pub fn style_border(self) -> Style {
        Style::default().fg(self.border).bg(self.bg)
    }
    pub fn style_selection(self) -> Style {
        Style::default()
            .fg(self.selection_fg)
            .bg(self.selection_bg)
            .bold()
    }
    /// Column header strip — muted bar, not full invert.
    pub fn style_header(self) -> Style {
        Style::default().fg(self.text).bg(self.border).bold()
    }
    /// Soft row hover / selected row wash.
    pub fn style_row_hover(self) -> Style {
        Style::default().fg(self.text).bg(self.hover_bg)
    }
    /// Focused cell — accent edge without washing the whole row.
    pub fn style_cell_focus(self) -> Style {
        Style::default()
            .fg(self.bg)
            .bg(self.accent)
            .bold()
    }
}
