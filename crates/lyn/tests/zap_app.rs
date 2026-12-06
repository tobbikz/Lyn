//! Zap-on-Lyn — Home + Studio (Explorer|Structure|Console|Results).
//! OS kit auto-registers via check/run; session_reset between backends.

use std::path::PathBuf;

fn zap_main() -> PathBuf {
    PathBuf::from(env!("CARGO_MANIFEST_DIR")).join("../../apps/zap/main.lyn")
}

fn ensure_zap_kit() {
    lyn::process_cli::ensure_os_kit();
}

#[test]
fn zap_main_check() {
    ensure_zap_kit();
    lyn::check_path(&zap_main()).expect("zap check");
}

#[test]
fn zap_wire_chat_ping() {
    ensure_zap_kit();
    let path = PathBuf::from(env!("CARGO_MANIFEST_DIR")).join("../../apps/zap/_wire_ping.lyn");
    let mut buf = Vec::new();
    lyn::run_path(&path, &mut buf).expect("wire ping");
    let out = String::from_utf8_lossy(&buf);
    assert!(out.contains("chat.pong"), "{out}");
    assert!(out.contains("zap"), "{out}");
    assert!(out.contains("zap.sql.dry.r") || out.contains("\"dry\":1"), "{out}");
    assert!(out.contains("inbox 1"), "{out}");
}

#[test]
fn zap_scripted_session() {
    ensure_zap_kit();
    let path = zap_main();
    let mut buf = Vec::new();
    lyn::run_path(&path, &mut buf).expect("zap run");
    let out = String::from_utf8_lossy(&buf);
    assert!(out.contains("Zap 1.0.0-lyn"), "{out}");
    assert!(out.contains("[Workspaces]"), "{out}");
    assert!(
        out.contains("Sources") || out.contains("Ungrouped") || out.contains("PostgreSQL"),
        "{out}"
    );
    assert!(
        out.contains("PostgreSQL") || out.contains("MySQL") || out.contains("SQLite"),
        "{out}"
    );
    assert!(out.contains("[Zap]"), "{out}");
    assert!(out.contains("Explorer"), "{out}");
    assert!(out.contains("structure"), "{out}");
    assert!(out.contains("console"), "{out}");
    assert!(out.contains("results"), "{out}");
    assert!(out.contains("CONNECTION") || out.contains("DATABASE") || out.contains("SCHEMA") || out.contains("TABLE") || out.contains("COLUMNS"), "{out}");
    assert!(out.contains("host: 127.0.0.1") || out.contains("schema:") || out.contains("COLUMNS"), "{out}");
    assert!(out.contains("SELECT") || out.contains("LIMIT"), "{out}");
    assert!(out.contains("Admin") || out.contains("❖") || out.contains("▸"), "{out}");
    assert!(out.contains("Ctrl-P palette"), "{out}");
    assert!(out.contains("zap: session ok"), "{out}");
    assert!(out.contains("wire ") && out.contains("chat.pong"), "{out}");
    assert!(out.contains("wire_inbox "), "{out}");
}

#[test]
fn zap_vm_path_parity() {
    ensure_zap_kit();
    let path = zap_main();
    let mut a = Vec::new();
    lyn::run_path(&path, &mut a).expect("run");
    let out_a = String::from_utf8_lossy(&a);
    assert!(out_a.contains("zap: session ok"), "{out_a}");

    // Studio kit + TUI are process-local; clear between backends.
    lyn::process_cli::session_reset();
    lyn::tui::reset();
    ensure_zap_kit();
    let mut b = Vec::new();
    lyn::run_vm_path(&path, &mut b).expect("vm");
    let out_b = String::from_utf8_lossy(&b);
    assert!(out_b.contains("zap: session ok"), "{out_b}");
    // Live Admin/Health SQL can diverge frame-by-frame (pg_stat_*); require same session shape.
    let frames = |s: &str| {
        s.lines()
            .find_map(|l| l.strip_prefix("zap: session ok frames="))
            .unwrap_or("?")
            .to_string()
    };
    assert_eq!(frames(&out_a), frames(&out_b), "run≡vm frame count");
}

#[test]
fn import_rewrites_sibling_calls() {
    let dir = PathBuf::from(env!("CARGO_MANIFEST_DIR")).join("../../apps/zap");
    let tmp = dir.join("_import_theme_smoke.lyn");
    std::fs::write(
        &tmp,
        "module smoke\nimport theme\nfn main() -> Unit ! io {\n  print(theme.masthead(2))\n}\n",
    )
    .unwrap();
    let mut buf = Vec::new();
    lyn::run_path(&tmp, &mut buf).expect("import rewrite");
    let _ = std::fs::remove_file(&tmp);
    assert_eq!(String::from_utf8_lossy(&buf), "Zap\n");
}

#[test]
fn present_trims_trailing_blank_rows() {
    let src = r#"
module m
fn main() -> Unit ! io, tui {
  tui_open(8, 6)
  tui_put(0, 0, "hi")
  tui_present()
  tui_close()
}
"#;
    let out = lyn::run_to_string(src).unwrap().1;
    assert_eq!(out, "hi\n");
}

#[test]
fn tui_kit_studio_four_panes() {
    let src = r#"
module m
fn main() -> Unit ! io, tui {
  tui_open(80, 24)
  tui_clear()
  tui_theme("black")
  tui_layout("studio")
  tui_masthead("Zap")
  tui_header_right("b")
  tui_pane("Explorer", 1)
  tui_list_row(1, "b [admin]")
  tui_pane("Structure", 0)
  tui_line("CONNECTION")
  tui_pane("console", 0)
  tui_line("SELECT 1")
  tui_pane("results", 0)
  tui_line("F5 run")
  tui_footer("Tab focus")
  tui_present()
  tui_close()
}
"#;
    let out = lyn::run_to_string(src).unwrap().1;
    assert!(out.contains("Explorer"), "{out}");
    assert!(out.contains("structure") || out.contains("CONNECTION"), "{out}");
    assert!(out.contains("console"), "{out}");
    assert!(out.contains("results"), "{out}");
    assert!(out.contains("F5 run"), "{out}");
}

#[test]
fn tui_modal_text_dump() {
    let src = r#"
module m
fn main() -> Unit ! io, tui {
  tui_open(60, 20)
  tui_clear()
  tui_theme("dark")
  tui_layout("studio")
  tui_masthead("Zap")
  tui_modal("Cell", "row 0 · metric\n\n8\n")
  tui_present()
  tui_close()
}
"#;
    let out = lyn::run_to_string(src).unwrap().1;
    assert!(out.contains("modal · Cell"), "{out}");
    assert!(out.contains("metric") || out.contains("8"), "{out}");
}

#[test]
fn sql_soft_error_no_panic() {
    ensure_zap_kit();
    // Invalid SQL must soft-fail into Lyn result dict, not abort the process.
    let path = PathBuf::from(env!("CARGO_MANIFEST_DIR")).join("../../apps/zap/_soft_error_smoke.lyn");
    std::fs::write(
        &path,
        r#"m soft_error_smoke
i result
i sql_on
i datasources
.f main()>U/io,fs{
  _:=datasources.load()
  text:=sql_on.run("","SELECT this_is_not_a_valid_zzz FROM nowhere;",0)
  n:=result.store_query("smoke",text)
  print(str_concat("n=",str_int(n)))
  print(datasources.session_status())
}
"#,
    )
    .unwrap();
    let mut buf = Vec::new();
    let run = lyn::run_path(&path, &mut buf);
    let _ = std::fs::remove_file(&path);
    run.expect("soft error smoke");
    let out = String::from_utf8_lossy(&buf);
    assert!(out.contains("n="), "{out}");
    assert!(!out.contains("panic"), "{out}");
}

#[test]
fn sql_tui_eval_vm_parity_smoke() {
    ensure_zap_kit();
    let src = r#"
module m
fn main() -> Unit ! io, tui {
  tui_open(40, 12)
  tui_clear()
  tui_layout("home")
  tui_masthead("parity")
  tui_modal("Cell", "hello-cell")
  tui_present()
  tui_modal_clear()
  tui_close()
  print("ok")
}
"#;
    let a = lyn::run_to_string(src).unwrap().1;
    let b = lyn::run_vm_to_string(src).unwrap().1;
    assert_eq!(a, b, "run≡vm sql/tui smoke");
    assert!(a.contains("ok"), "{a}");
}
