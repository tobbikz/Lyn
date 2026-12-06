//! Lyn TUI library — terminal scene, buffer, themes, widgets.
//!
//! Owned outside the Lyn language crate. Lyn wires builtins + optional
//! `ResultsProvider` (e.g. Zap `result.*` dict) at process start.

mod buffer;
mod layout;
mod scene;
mod theme;
mod widgets;

pub use buffer::Buffer;
pub use scene::*;
pub use theme::Palette;
pub use widgets::{ModalState, Node};

pub type Result<T> = std::result::Result<T, String>;

pub fn now_ms() -> i64 {
    use std::time::{SystemTime, UNIX_EPOCH};
    SystemTime::now()
        .duration_since(UNIX_EPOCH)
        .map(|d| d.as_millis() as i64)
        .unwrap_or(0)
}
