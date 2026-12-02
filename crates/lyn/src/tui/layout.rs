//! Frame regions for the Lyn TUI kit (no third-party layout).

use super::buffer::{split_h, Rect};

/// Master–detail split inside the body (left list / right aside).
#[allow(dead_code)]
pub fn master_detail(body: Rect, left_pct: u16) -> (Rect, Rect) {
    let cols = split_h(body, &[left_pct.clamp(20, 80), 100]);
    (cols[0], cols[1])
}
