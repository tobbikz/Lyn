//! Sourcemaps, line tables, and a minimal VM debugger.

use serde::Serialize;

use crate::error::{Error, Result};
use crate::vm::{Chunk, Op, Program};

/// Maps byte offsets ↔ line/column.
#[derive(Debug, Clone)]
pub struct SourceMap {
    pub file: String,
    /// Byte offset of the start of each line (0-based lines).
    pub line_starts: Vec<usize>,
}

impl SourceMap {
    pub fn from_source(file: impl Into<String>, source: &str) -> Self {
        let mut line_starts = vec![0usize];
        for (i, c) in source.char_indices() {
            if c == '\n' {
                line_starts.push(i + c.len_utf8());
            }
        }
        Self {
            file: file.into(),
            line_starts,
        }
    }

    pub fn line_col(&self, offset: usize) -> (u32, u32) {
        let mut lo = 0usize;
        let mut hi = self.line_starts.len();
        while lo + 1 < hi {
            let mid = (lo + hi) / 2;
            if self.line_starts[mid] <= offset {
                lo = mid;
            } else {
                hi = mid;
            }
        }
        let line = lo as u32;
        let col = offset.saturating_sub(self.line_starts[lo]) as u32;
        (line, col)
    }
}

/// One bytecode instruction mapped back to source.
#[derive(Debug, Clone, Serialize)]
pub struct DebugLoc {
    pub chunk: String,
    pub ip: usize,
    pub line: u32,
    pub col: u32,
    pub offset: usize,
}

pub const UNKNOWN_OFFSET: u32 = u32::MAX;

/// Resolve IP → source location using chunk line_table (byte offsets) + sourcemap.
pub fn locate(map: &SourceMap, chunk: &Chunk, ip: usize) -> Option<DebugLoc> {
    let off = *chunk.line_table.get(ip)?;
    if off == UNKNOWN_OFFSET {
        return None;
    }
    let offset = off as usize;
    let (line, col) = map.line_col(offset);
    Some(DebugLoc {
        chunk: chunk.name.clone(),
        ip,
        line: line + 1,
        col: col + 1,
        offset,
    })
}

#[derive(Debug, Default)]
pub struct Debugger {
    pub breakpoints: Vec<u32>,
    pub step_mode: bool,
    pub log: Vec<String>,
}

impl Debugger {
    pub fn with_breakpoints(lines: Vec<u32>) -> Self {
        Self {
            breakpoints: lines,
            step_mode: false,
            log: Vec::new(),
        }
    }

    pub fn should_break(&self, line_1based: u32) -> bool {
        self.step_mode || self.breakpoints.contains(&line_1based)
    }

    pub fn on_break(&mut self, loc: &DebugLoc, op: &Op) {
        self.log.push(format!(
            "break {}:{}:{} ip={} {:?}",
            loc.chunk, loc.line, loc.col, loc.ip, op
        ));
    }
}

pub fn execute_debug(
    program: &Program,
    source: &str,
    file: &str,
    dbg: &mut Debugger,
    out: &mut dyn std::io::Write,
) -> Result<crate::eval::Value> {
    let map = SourceMap::from_source(file, source);
    crate::vm::execute_with_hook(program, out, &mut |chunk_idx, ip, op| {
        let chunk = &program.chunks[chunk_idx];
        if let Some(loc) = locate(&map, chunk, ip) {
            if dbg.should_break(loc.line) {
                dbg.on_break(&loc, op);
            }
        }
        Ok(())
    })
}

pub fn disassemble(chunk: &Chunk, map: Option<&SourceMap>) -> String {
    let mut s = format!("; chunk {}\n", chunk.name);
    for (ip, op) in chunk.code.iter().enumerate() {
        let ann = map
            .and_then(|m| locate(m, chunk, ip))
            .map(|l| format!("  ; {}:{}", l.line, l.col))
            .unwrap_or_default();
        s.push_str(&format!("{ip:04} {:?}{}\n", op, ann));
    }
    s
}

pub fn compile_error_at(source: &str, err: &Error) -> Option<String> {
    let offset = err.offset()?;
    let map = SourceMap::from_source("<input>", source);
    let (line, col) = map.line_col(offset);
    Some(format!("{}:{}: {}", line + 1, col + 1, err))
}
