#[test]
fn parses_hello_example() {
    let source = include_str!("../../../examples/hello.lyn");
    let module = lyn::parse(source).expect("parse hello.lyn");
    assert_eq!(module.name, "hello");
    assert_eq!(module.items.len(), 1);
}

#[test]
fn ir_json_round_shape() {
    let source = r#"
module demo
fn main() -> Unit ! io {
  print("x")
}
"#;
    let json = lyn::to_ir_json(source).expect("ir");
    assert!(json.contains("\"name\": \"demo\""));
    assert!(json.contains("\"kind\": \"call\""));
}
