//! Zap product dogfood — SSOT is the Zap repo (`ZAP_ROOT` or sibling `../zap/app`).
//! OS kit auto-registers via check/run; session_reset between backends.

use std::path::{Path, PathBuf};

fn zap_app_dir() -> PathBuf {
    if let Ok(root) = std::env::var("ZAP_ROOT") {
        let p = PathBuf::from(root);
        if p.is_dir() {
            return p;
        }
    }
    // crates/lyn → repo root → sibling zap/app
    let sib = PathBuf::from(env!("CARGO_MANIFEST_DIR")).join("../../../zap/app");
    if sib.is_dir() {
        return sib;
    }
    panic!(
        "Zap product not found (set ZAP_ROOT to …/zap/app; expected sibling {})",
        sib.display()
    );
}

fn zap_main() -> PathBuf {
    zap_app_dir().join("main.lyn")
}

fn zap_file(name: &str) -> PathBuf {
    zap_app_dir().join(name)
}

fn ensure_zap_kit() {
    lyn::process_cli::ensure_os_kit();
}

fn require_file(path: &Path) {
    assert!(
        path.is_file(),
        "missing Zap file {} (clone tobbikz/Zap next to lyn or set ZAP_ROOT)",
        path.display()
    );
}

#[test]
fn zap_main_check() {
    ensure_zap_kit();
    let path = zap_main();
    require_file(&path);
    lyn::check_path(&path).expect("zap check");
}

#[test]
fn zap_wire_chat_ping() {
    ensure_zap_kit();
    let path = zap_file("_wire_ping.lyn");
    if !path.is_file() {
        eprintln!("skip zap_wire_chat_ping: no {}", path.display());
        return;
    }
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
    require_file(&path);
    let mut buf = Vec::new();
    lyn::run_path(&path, &mut buf).expect("zap run");
    let out = String::from_utf8_lossy(&buf);
    assert!(out.contains("Zap 1.0.0-lyn") || out.contains("Zap 2.0.0"), "{out}");
    assert!(out.contains("[Workspaces]") || out.contains("Explorer"), "{out}");
    assert!(
        out.contains("Sources") || out.contains("Ungrouped") || out.contains("PostgreSQL"),
        "{out}"
    );
    assert!(
        out.contains("PostgreSQL") || out.contains("MySQL") || out.contains("SQLite"),
        "{out}"
    );
    assert!(out.contains("[Zap]") || out.contains("Zap"), "{out}");
    assert!(out.contains("Explorer"), "{out}");
    assert!(out.contains("structure") || out.contains("Structure"), "{out}");
    assert!(out.contains("console") || out.contains("Console"), "{out}");
    assert!(out.contains("results") || out.contains("Results"), "{out}");
    assert!(out.contains("CONNECTION") || out.contains("DATABASE") || out.contains("SCHEMA") || out.contains("TABLE") || out.contains("COLUMNS"), "{out}");
    assert!(out.contains("host: 127.0.0.1") || out.contains("schema:") || out.contains("COLUMNS"), "{out}");
    assert!(out.contains("SELECT") || out.contains("LIMIT"), "{out}");
    assert!(out.contains("Admin") || out.contains("❖") || out.contains("▸"), "{out}");
    assert!(out.contains("Ctrl-P palette") || out.contains("palette"), "{out}");
    assert!(out.contains("zap: session ok"), "{out}");
    assert!(out.contains("wire ") && out.contains("chat.pong"), "{out}");
    assert!(out.contains("wire_inbox "), "{out}");
}

#[test]
fn zap_vm_path_parity() {
    ensure_zap_kit();
    let path = zap_main();
    require_file(&path);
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
    let dir = zap_app_dir();
    require_file(&dir.join("theme.lyn"));
    let tmp = std::env::temp_dir().join("lyn_zap_import_theme_smoke.lyn");
    std::fs::write(
        &tmp,
        "m smoke\ni theme\nf main()>U/io{print(theme.masthead(2))}\n",
    )
    .unwrap();
    // run_path resolves imports relative to the file's directory — place next to theme.
    let in_tree = dir.join("_import_theme_smoke.lyn");
    std::fs::write(
        &in_tree,
        "m smoke\ni theme\nf main()>U/io{print(theme.masthead(2))}\n",
    )
    .unwrap();
    let mut buf = Vec::new();
    let res = lyn::run_path(&in_tree, &mut buf);
    let _ = std::fs::remove_file(&in_tree);
    let _ = std::fs::remove_file(&tmp);
    res.expect("import rewrite");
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
    let path = zap_file("_soft_error_smoke.lyn");
    if !path.is_file() {
        // Inline soft-error smoke against product modules when helper file absent.
        let dir = zap_app_dir();
        require_file(&dir.join("sql_on.lyn"));
        let tmp = dir.join("_soft_error_smoke.lyn");
        std::fs::write(
            &tmp,
            r#"m soft_error_smoke
i result
i sql_on
i datasources
.f main()>U/io,fs{
  _:=datasources.load()
  text:=sql_on.run("","SELECT this_is_not_a_valid_zzz FROM nowhere;",0)
  n:=result.store_query("smoke",text)
  print(str_concat("n=",str_int(n)))
  print(str_concat("err=",result.dget("result.meta")))
}
"#,
        )
        .unwrap();
        let mut buf = Vec::new();
        let res = lyn::run_path(&tmp, &mut buf);
        let _ = std::fs::remove_file(&tmp);
        res.expect("soft error smoke");
        let out = String::from_utf8_lossy(&buf);
        assert!(out.contains("n="), "{out}");
        return;
    }
    let mut buf = Vec::new();
    lyn::run_path(&path, &mut buf).expect("soft error smoke");
    let out = String::from_utf8_lossy(&buf);
    assert!(out.contains("n="), "{out}");
}
