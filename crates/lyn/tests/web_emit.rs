#[test]
fn emits_html_for_hello() {
    let source = include_str!("../../../examples/hello.lyn");
    let html = lyn::emit_html(source).expect("emit");
    assert!(html.contains("<!DOCTYPE html>"));
    assert!(html.contains("hello from lyn"));
    assert!(html.contains("function main("));
    assert!(html.contains("__lyn_print"));
    assert!(html.contains("id=\"lyn-root\""));
}

#[test]
fn emits_control_loop() {
    let source = include_str!("../../../examples/control.lyn");
    let html = lyn::emit_html(source).unwrap();
    assert!(html.contains("while ("));
    assert!(html.contains("tick"));
    assert!(html.contains("done"));
}

#[test]
fn lyn_ui_builtins_not_raw_html_css_js_in_source() {
    let source = include_str!("../../../examples/web_ui.lyn");
    assert!(!source.to_lowercase().contains("<div"));
    assert!(!source.contains("document."));
    assert!(!source.contains("stylesheet"));
    assert!(!source.contains("--bg"));
    assert!(source.contains("heading("));
    assert!(source.contains("set_bg("));
    assert!(source.contains("set_fg("));

    let html = lyn::emit_html(source).unwrap();
    assert!(html.contains("__lyn_heading"));
    assert!(html.contains("__lyn_set_bg"));
    assert!(html.contains("__lyn_set_accent"));
    assert!(html.contains("Un lenguaje, muchos targets"));
}

#[test]
fn write_web_file() {
    let source = include_str!("../../../examples/effects.lyn");
    let path = std::env::temp_dir().join(format!("lyn_web_{}.html", std::process::id()));
    lyn::write_html_file(source, &path).unwrap();
    let html = std::fs::read_to_string(&path).unwrap();
    let _ = std::fs::remove_file(&path);
    assert!(html.contains("effects ok"));
    assert!(html.contains("__lyn_assert"));
}

#[test]
fn ui_runs_on_tree_walk() {
    let source = include_str!("../../../examples/web_ui.lyn");
    let (_v, out) = lyn::run_to_string(source).unwrap();
    assert!(out.contains("title: Lyn UI"));
    assert!(out.contains("# Un lenguaje, muchos targets"));
    assert!(out.contains("style bg:"));
    assert!(out.contains("style accent:"));
}
