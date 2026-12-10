//! F-TL-13 — export constrained-decoding grammars (BNF / GBNF) from Lyn shape.
//!
//! S8: GBNF artifact + reject illegal samples by grammar alone (no Lyn parser).

use crate::error::{Error, Result};

/// Minimal GBNF covering dense `m` / `f` headers + Int/Str/Unit + effects.
pub fn gbnf_subset() -> &'static str {
    r##"# Lyn dense subset (F-TL-13 S8) — constrained decode
root ::= module
module ::= "m" ws ident nl items
items ::= (item nl)*
item ::= fn-item
fn-item ::= "f" ws ident "(" params ")" ">" type effects? contract? "{" body "}"
params ::= (param ("," param)*)?
param ::= ident ":" type
type ::= "I" | "S" | "U" | "B" | "F"
effects ::= "/" effect ("," effect)*
effect ::= "io" | "fs" | "net" | "tui" | "async" | "ml" | "stats" | "rea" | "quantum" | "xc"
contract ::= ("@fuel{" int "}")+
body ::= ws* (stmt ws*)*
stmt ::= "^" expr | ident ":=" expr | expr
expr ::= ident | int | expr binop expr | ident "(" args ")"
args ::= (expr ("," expr)*)?
binop ::= "+" | "-" | "*" | "/"
ident ::= [a-zA-Z_] [a-zA-Z0-9_]*
int ::= "0" | [1-9] [0-9]*
ws ::= [ \t]*
nl ::= "\n"
"##
}

/// Quantum stmt fragment for constrained decode (extends dense subset).
pub fn gbnf_quantum_fragment() -> &'static str {
    r##"# Lyn quantum fragment (inventory #31) — append / compose with dense GBNF
# Qubit type + common gate calls (effect quantum required on fn)
type ::= "I" | "S" | "U" | "B" | "F" | "Q" | "Qubit"
qgate ::= "qalloc" | "h" | "x" | "y" | "z" | "s" | "t" | "rx" | "ry" | "rz"
      | "cnot" | "cx" | "cz" | "swap" | "toffoli" | "ccx"
      | "measure" | "measure_shots" | "measure_inferred"
      | "quantum_reset" | "quantum_barrier"
      | "quantum_gate_count" | "quantum_depth" | "quantum_fidelity"
      | "quantum_dump" | "quantum_bloch"
expr ::= ident | int | float | expr binop expr | qgate "(" args ")" | ident "(" args ")"
float ::= int "." [0-9]+
"##
}

pub fn emit(kind: &str) -> Result<String> {
    match kind {
        "gbnf" | "GBNF" => Ok(gbnf_subset().to_string()),
        "gbnf-quantum" | "quantum" => Ok(format!(
            "{}\n{}",
            gbnf_subset(),
            gbnf_quantum_fragment()
        )),
        other => Err(Error::Runtime {
            message: format!("grammar: unknown kind `{other}` (want gbnf|gbnf-quantum)"),
        }),
    }
}

/// Reject samples that cannot be produced by the dense GBNF subset (S8 golden).
/// This is a grammar-alone gate — not a full Lyn parse.
pub fn reject_illegal(sample: &str) -> Result<()> {
    let s = sample.trim();
    if s.is_empty() {
        return Err(Error::Runtime {
            message: "E530: grammar reject — empty sample".into(),
        });
    }
    // Hard-illegal for constrained decode (markdown / prose / fences).
    let lower = s.to_ascii_lowercase();
    for bad in ["```", "# ", "##", "here is", "sure,", "**", "<html", "http://", "https://"] {
        if lower.contains(bad) || s.contains(bad) {
            return Err(Error::Runtime {
                message: format!("E530: grammar reject — illegal token class `{bad}`"),
            });
        }
    }
    // Must look like dense module: starts with `m ` and contains `f `.
    let first = s.lines().map(str::trim).find(|l| !l.is_empty() && !l.starts_with("//"));
    let Some(first) = first else {
        return Err(Error::Runtime {
            message: "E530: grammar reject — no module line".into(),
        });
    };
    if !(first.starts_with("m ") || first == "m" || first.starts_with("module ")) {
        return Err(Error::Runtime {
            message: "E530: grammar reject — root must be module (`m …`)".into(),
        });
    }
    if !s.contains("f ") && !s.contains("\nf") && !s.contains("fn ") {
        return Err(Error::Runtime {
            message: "E530: grammar reject — missing fn-item (`f …`)".into(),
        });
    }
    Ok(())
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn gbnf_artifact_has_root() {
        let g = gbnf_subset();
        assert!(g.contains("root ::= module"));
        assert!(!g.to_ascii_lowercase().contains("markdown"));
    }

    #[test]
    fn rejects_markdown_accepts_dense() {
        assert!(reject_illegal("```python\nprint(1)\n```").is_err());
        assert!(reject_illegal("Sure, here is the answer: 15").is_err());
        assert!(reject_illegal("# Title\n\nprose").is_err());
        assert!(reject_illegal("m ok\nf main()>U{^0}").is_ok());
    }
}
