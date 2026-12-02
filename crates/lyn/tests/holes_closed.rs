//! Regression for dogfood holes #10–12 (+ spawn soft keyword).

fn parity(source: &str, expect: &str) {
    lyn::check_source(source).unwrap();
    let out = lyn::run_to_string(source).unwrap().1;
    assert_eq!(out, expect, "run");
    assert_eq!(lyn::run_vm_to_string(source).unwrap().1, expect, "vm");
}

#[test]
fn empty_list_ascription() {
    parity(
        r#"
module m
fn main() -> Unit ! io {
  let xs = ([]: List[Int])
  print(str_int(len(xs)))
  let ys = push(xs, 7)
  print(str_int(get(ys, 0)))
}
"#,
        "0\n7\n",
    );
}

#[test]
fn float_arith_and_str() {
    parity(
        r#"
module m
fn main() -> Unit ! io {
  let x = 1.5
  let y = x + 2
  print(str_float(y))
  if y > 3.0 {
    print("gt")
  } else {
    print("le")
  }
}
"#,
        "3.5\ngt\n",
    );
}

#[test]
fn spawn_soft_keyword_allows_fn_named_spawn_helper() {
    // `spawn` expr still works; a fn may be named with spawn_ prefix / soft keyword.
    parity(
        r#"
module m
fn spawn_helper() -> Int {
  9
}
fn main() -> Unit ! io, async {
  print(str_int(spawn_helper()))
  let t = spawn sleep_ms(1)
  join(t)
  print("ok")
}
"#,
        "9\nok\n",
    );
}

#[test]
fn dogfood_offline_path() {
    use std::path::PathBuf;
    let root = PathBuf::from(env!("CARGO_MANIFEST_DIR")).join("../..");
    let path = root.join("examples/dogfood_offline.lyn");
    // run from repo root so relative fixture path resolves
    let prev = std::env::current_dir().unwrap();
    std::env::set_current_dir(&root).unwrap();
    let mut buf = Vec::new();
    let res = lyn::run_path(&path, &mut buf);
    std::env::set_current_dir(prev).unwrap();
    res.expect("offline dogfood");
    let out = String::from_utf8_lossy(&buf);
    assert!(out.contains("start"), "{out}");
    assert!(out.contains("got"), "{out}");
    assert!(out.contains("httpbin.org") || out.contains("url"), "{out}");
    assert!(out.contains("done"), "{out}");
}
