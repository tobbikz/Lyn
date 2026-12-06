//! F-TL-11 S6 — cross-language equivalence harness (Lyn vs Python oracle).

use crate::error::{Error, Result};
use crate::ffi_sandbox::run_capped;

fn lyn_int_lit(n: i64) -> String {
    if n >= 0 {
        n.to_string()
    } else {
        // Lyn has no unary minus in dense call args — use (0-N).
        format!("(0-{})", n.unsigned_abs())
    }
}

/// Run Lyn `add` vs Python `a+b` for one pair; Ok when outputs match.
pub fn lyn_vs_python_add(a: i64, b: i64) -> Result<i64> {
    let lyn_src = format!(
        "m equiv\nf add(x:I,y:I)>I@fuel{{32}}{{^(x+y)}}\nf main()>U/io{{print(str_int(add({},{})))}}\n",
        lyn_int_lit(a),
        lyn_int_lit(b)
    );
    let lyn_out = crate::run_to_string(&lyn_src)
        .map_err(|e| Error::Runtime {
            message: format!("equiv: lyn run: {e}"),
        })?
        .1;
    let lyn_n: i64 = lyn_out.trim().parse().map_err(|_| Error::Runtime {
        message: format!("equiv: lyn stdout not int: {lyn_out:?}"),
    })?;

    let py = format!("print({a}+{b})");
    let py_out = run_capped("python3", &["-c", &py], 3000)?;
    let py_n: i64 = py_out.trim().parse().map_err(|_| Error::Runtime {
        message: format!("equiv: python stdout not int: {py_out:?}"),
    })?;

    if lyn_n != py_n {
        return Err(Error::Runtime {
            message: format!("equiv: mismatch lyn={lyn_n} python={py_n}"),
        });
    }
    Ok(lyn_n)
}

/// Batch smoke used by tests / CLI.
pub fn smoke_add_pairs() -> Result<()> {
    for (a, b) in [(0, 0), (2, 3), (-4, 10), (100, -1)] {
        lyn_vs_python_add(a, b)?;
    }
    Ok(())
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn lyn_matches_python_add() {
        smoke_add_pairs().expect("lyn≡python add");
    }
}
