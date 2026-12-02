//! Runtime hot-patch: replace or **append** live bytecode functions without full relaunch.
//!
//! AI-first differentiator: agents can emit a patch module and swap/add function bodies.

use std::collections::HashMap;
use std::io::Write;

use crate::ast::Item;
use crate::check;
use crate::compile::compile_fn;
use crate::error::{Error, Result};
use crate::eval::Value;
use crate::vm::{self, Program};

/// Patch `program` from `patch_source` (full Lyn module).
///
/// - Existing fn names → replace chunk in place (call indices stable).
/// - New fn names → **append** chunk + `fn_asts` (agent can grow API at runtime).
pub fn hot_patch(program: &mut Program, patch_source: &str) -> Result<Vec<String>> {
    let module = crate::parse(patch_source)?;
    check::check(&module)?;

    let mut patched = Vec::new();
    for item in &module.items {
        match item {
            Item::Fn(f) => {
                let names: Vec<String> = program.chunks.iter().map(|c| c.name.clone()).collect();
                let fn_index: HashMap<&str, u16> = names
                    .iter()
                    .enumerate()
                    .map(|(i, n)| (n.as_str(), i as u16))
                    .collect();
                if let Some(&idx) = fn_index.get(f.name.as_str()) {
                    let chunk = compile_fn(f, &fn_index, &mut program.closures)?;
                    program.chunks[idx as usize] = chunk;
                    program.fn_asts.insert(f.name.clone(), f.clone());
                    patched.push(f.name.clone());
                } else {
                    // Append new API
                    let mut fn_index = fn_index;
                    let idx = program.chunks.len() as u16;
                    if idx == u16::MAX {
                        return Err(Error::Compile {
                            message: "hot_patch: too many functions".into(),
                        });
                    }
                    fn_index.insert(f.name.as_str(), idx);
                    let chunk = compile_fn(f, &fn_index, &mut program.closures)?;
                    program.chunks.push(chunk);
                    program.fn_asts.insert(f.name.clone(), f.clone());
                    patched.push(f.name.clone());
                }
            }
            Item::Record(_) | Item::Enum(_) | Item::Import { .. } => {}
        }
    }
    if patched.is_empty() {
        return Err(Error::Compile {
            message: "hot_patch: no functions in patch module".into(),
        });
    }
    Ok(patched)
}

/// Compile, run once, hot-patch from `patch_source`, run again; return both values and patched names.
pub fn run_with_hot_patch(
    source: &str,
    patch_source: &str,
    out: &mut dyn Write,
) -> Result<(Value, Value, Vec<String>)> {
    let mut program = crate::compile::compile_source(source)?;
    let v1 = vm::execute(&program, out)?;
    let names = hot_patch(&mut program, patch_source)?;
    let v2 = vm::execute(&program, out)?;
    Ok((v1, v2, names))
}
