//! TUI framebuffer + minimal game helpers.

fn parity(source: &str, expect: &str) {
    lyn::check_source(source).unwrap();
    let (_v, out) = lyn::run_to_string(source).unwrap();
    assert_eq!(out, expect, "run");
    assert_eq!(lyn::run_vm_to_string(source).unwrap().1, expect, "vm");
    assert_eq!(lyn::run_native_to_string(source).unwrap().1, expect, "native");
}

#[test]
fn tui_hello_parity() {
    let source = include_str!("../../../examples/tui_hello.lyn");
    parity(source, "\n Hello TUI\n\n cols=20\n q\n");
}

#[test]
fn game_min_parity() {
    let source = include_str!("../../../examples/game_min.lyn");
    // seed 42 → deterministic x; '@' placed; key "right" on row 2
    let out = lyn::run_to_string(source).unwrap().1;
    assert!(out.contains('@'), "frame={out:?}");
    assert!(out.contains("right"), "frame={out:?}");
    assert_eq!(lyn::run_vm_to_string(source).unwrap().1, out);
    assert_eq!(lyn::run_native_to_string(source).unwrap().1, out);
}

#[test]
fn tui_requires_effect() {
    let src = r#"
module m
fn main() -> Unit ! io {
  tui_open(2, 2)
}
"#;
    let err = lyn::check_source(src).unwrap_err().to_string();
    assert!(err.contains("tui") || err.contains("effect"), "{err}");
}

#[test]
fn match_arm_assign_propagates() {
    // Assigns inside match arms must update the parent env (Zap-style loops).
    let source = r#"
module m
fn main() -> Unit ! io {
  let x = 0
  let running = 1
  match Some(7) {
    Some(k) => {
      x = k
      running = 0
    }
    None => { }
  }
  print(str_int(x))
  print(str_int(running))
}
"#;
    parity(source, "7\n0\n");
}

#[test]
fn zap_studio_pane_tour() {
    let source = include_str!("../../../examples/zap_studio.lyn");
    lyn::check_source(source).unwrap();
    let out = lyn::run_to_string(source).unwrap().1;
    assert!(out.contains("active: Home"), "{out}");
    assert!(out.contains("active: Explorer"), "{out}");
    assert!(out.contains("active: Console"), "{out}");
    assert!(out.contains("active: Results"), "{out}");
    assert!(out.contains("Space discover"), "{out}");
    assert!(out.contains("zap_studio: session ok"), "{out}");
    assert_eq!(lyn::run_vm_to_string(source).unwrap().1, out, "vm");
    assert_eq!(lyn::run_native_to_string(source).unwrap().1, out, "native");
}
