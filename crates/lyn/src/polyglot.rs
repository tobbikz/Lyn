//! F-PL-01 / F-PL-03 — polyglot surface: popular languages + html/css from Lyn.
//!
//! Lyn syntax is the authoring plane; Rust HostCall kits invoke real runtimes (TAINTED).

use std::collections::HashMap;
use std::io::Write;
use std::path::PathBuf;

use crate::ast::{Effect, EpistemicTag, Type};
use crate::boundary;
use crate::error::{Error, Result};
use crate::eval::Value;
use crate::ffi_sandbox::{run_capped, run_capped_env};
use crate::host_kits::{register_kit, HostHandler};
use crate::stdlib::Builtin;

fn ident_ok(s: &str) -> bool {
    !s.is_empty()
        && s.chars()
            .all(|c| c.is_ascii_alphanumeric() || c == '_' || c == '.')
}

fn temp_payload(prefix: &str, body: &str) -> Result<PathBuf> {
    let mut path = PathBuf::from(std::env::temp_dir());
    path.push(format!(
        "{prefix}_{}_{}.json",
        std::process::id(),
        std::time::SystemTime::now()
            .duration_since(std::time::UNIX_EPOCH)
            .map(|d| d.as_nanos())
            .unwrap_or(0)
    ));
    std::fs::write(&path, body).map_err(|e| Error::Runtime {
        message: format!("E541: polyglot write payload: {e}"),
    })?;
    Ok(path)
}

fn path_lit(path: &std::path::Path) -> String {
    path.to_string_lossy().replace('\\', "\\\\").replace('\'', "\\'")
}

/// #406: walk cwd→parents for `.lyn-vendor/<rel>` (cargo test cwd ≠ repo
/// root; same pattern as `browser_eval`). Returns the existing vendor dir.
fn vendor_dir(rel: &str) -> Option<PathBuf> {
    let mut cur = std::env::current_dir().unwrap_or_else(|_| PathBuf::from("."));
    for _ in 0..8 {
        let cand = cur.join(".lyn-vendor").join(rel);
        if cand.is_dir() {
            return Some(cand);
        }
        if !cur.pop() {
            break;
        }
    }
    None
}

/// `py_call(module, attr, args_json)` → TAINTED JSON string from real CPython.
fn py_call(_name: &str, args: &[Value], _out: &mut dyn Write) -> Result<Value> {
    let (Some(Value::Str(module)), Some(Value::Str(attr)), Some(Value::Str(args_json))) =
        (args.first(), args.get(1), args.get(2))
    else {
        return Err(Error::Runtime {
            message: "py_call expects (Str module, Str attr, Str args_json)".into(),
        });
    };
    if !ident_ok(module) || !ident_ok(attr) {
        return Err(Error::Runtime {
            message: "E541: py_call module/attr must match [A-Za-z0-9_.]+".into(),
        });
    }
    let parsed: serde_json::Value =
        serde_json::from_str(args_json).map_err(|e| Error::Runtime {
            message: format!("E541: py_call args_json invalid: {e}"),
        })?;
    if !parsed.is_array() {
        return Err(Error::Runtime {
            message: "E541: py_call args_json must be a JSON array".into(),
        });
    }

    let payload = serde_json::json!({
        "m": module,
        "a": attr,
        "args": parsed,
    });
    let path = temp_payload("lyn_py_call", &payload.to_string())?;
    let path_s = path_lit(&path);
    let py = format!(
        "import json,importlib\n\
         spec=json.load(open(r'{path_s}'))\n\
         m=importlib.import_module(spec['m'])\n\
         fn=getattr(m,spec['a'])\n\
         r=fn(*spec.get('args',[]))\n\
         print(json.dumps(r),end='')"
    );
    // #406: make `pkg add pip:X` packages importable without manual env.
    let mut env: Vec<(&str, String)> = Vec::new();
    if let Some(v) = vendor_dir("pip") {
        let cur = std::env::var("PYTHONPATH").unwrap_or_default();
        let joined = if cur.is_empty() {
            v.to_string_lossy().into_owned()
        } else {
            format!("{}:{cur}", v.display())
        };
        env.push(("PYTHONPATH", joined));
    }
    let raw = run_capped_env("python3", &["-c", &py], 8000, &env);
    let _ = std::fs::remove_file(&path);
    Ok(boundary::foreign(Value::Str(raw?)))
}

/// `js_eval(expr)` → TAINTED JSON from Node (expression must be JSON-serializable).
fn js_eval(_name: &str, args: &[Value], _out: &mut dyn Write) -> Result<Value> {
    let Some(Value::Str(expr)) = args.first() else {
        return Err(Error::Runtime {
            message: "js_eval expects Str expression".into(),
        });
    };
    if expr.trim().is_empty() {
        return Err(Error::Runtime {
            message: "E541: js_eval empty expression".into(),
        });
    }
    let payload = serde_json::json!({ "expr": expr });
    let path = temp_payload("lyn_js_eval", &payload.to_string())?;
    let path_s = path_lit(&path);
    let js = format!(
        "const fs=require('fs');\n\
         const spec=JSON.parse(fs.readFileSync('{path_s}','utf8'));\n\
         const r=(new Function('return ('+spec.expr+')'))();\n\
         process.stdout.write(JSON.stringify(r));"
    );
    // #406: make `pkg add npm:X` packages require-able without manual env.
    let mut env: Vec<(&str, String)> = Vec::new();
    if let Some(v) = vendor_dir("npm") {
        let mods = v.join("node_modules");
        if mods.is_dir() {
            let cur = std::env::var("NODE_PATH").unwrap_or_default();
            let joined = if cur.is_empty() {
                mods.to_string_lossy().into_owned()
            } else {
                format!("{}:{cur}", mods.display())
            };
            env.push(("NODE_PATH", joined));
        }
    }
    let raw = run_capped_env("node", &["-e", &js], 8000, &env);
    let _ = std::fs::remove_file(&path);
    Ok(boundary::foreign(Value::Str(raw?)))
}

/// `sh_eval(script)` → TAINTED stdout string (JSON-encoded) from bash.
fn sh_eval(_name: &str, args: &[Value], _out: &mut dyn Write) -> Result<Value> {
    let Some(Value::Str(script)) = args.first() else {
        return Err(Error::Runtime {
            message: "sh_eval expects Str script".into(),
        });
    };
    if script.trim().is_empty() {
        return Err(Error::Runtime {
            message: "E541: sh_eval empty script".into(),
        });
    }
    // Deny-list for destructive/system-level patterns (#456). This is NOT a
    // sandbox — the ulimit prologue below is the real containment for renamed
    // fork bombs and CPU hogs; the wall-clock cap stays in run_capped.
    let lower = script.to_ascii_lowercase();
    for bad in [
        ":()", "():{", ":|:", "|:&", "mkfs", "/dev/sd", "dd if=", "dd of=/dev",
        "rm -rf /", "rm -rf --no-preserve-root", "> /dev/", ">& /dev/",
        "shutdown", "reboot", "poweroff", "init 0",
        "chmod -r 777 /", "chmod -r 000 /", "chown -r ", "kill -9 1", "killall", "pkill",
    ] {
        if lower.contains(bad) {
            return Err(Error::Runtime {
                message: format!("E541: sh_eval refused pattern `{bad}`"),
            });
        }
    }
    let mut path = PathBuf::from(std::env::temp_dir());
    path.push(format!(
        "lyn_sh_{}_{}.sh",
        std::process::id(),
        std::time::SystemTime::now()
            .duration_since(std::time::UNIX_EPOCH)
            .map(|d| d.as_nanos())
            .unwrap_or(0)
    ));
    // Containment prologue (#456): cap CPU time and process count so renamed
    // fork bombs die instead of forking the box away; failures are tolerated
    // (e.g. -u when the user already runs many processes) — wall cap still in run_capped.
    let guarded = format!(
        "ulimit -t 4 2>/dev/null || true\nulimit -u 512 2>/dev/null || true\n{script}"
    );
    std::fs::write(&path, guarded).map_err(|e| Error::Runtime {
        message: format!("E541: sh_eval write script: {e}"),
    })?;
    let raw = run_capped("bash", &[path.to_str().unwrap_or("/dev/null")], 5000);
    let _ = std::fs::remove_file(&path);
    let raw = raw?;
    // Encode as JSON string so wire is uniform with py/js.
    let encoded = serde_json::to_string(&raw).unwrap_or_else(|_| "\"\"".into());
    Ok(boundary::foreign(Value::Str(encoded)))
}

/// `html_write(path, html)` / `css_write(path, css)` — Lyn-authored assets on disk (TAINTED path).
fn asset_write(kind: &str, args: &[Value], _out: &mut dyn Write) -> Result<Value> {
    let (Some(Value::Str(path)), Some(Value::Str(body))) = (args.first(), args.get(1)) else {
        return Err(Error::Runtime {
            message: format!("{kind} expects (Str path, Str body)"),
        });
    };
    if path.is_empty() || path.contains("..") {
        return Err(Error::Runtime {
            message: format!("E541: {kind} refused path"),
        });
    }
    if let Some(parent) = std::path::Path::new(path).parent() {
        if !parent.as_os_str().is_empty() {
            let _ = std::fs::create_dir_all(parent);
        }
    }
    std::fs::write(path, body).map_err(|e| Error::Runtime {
        message: format!("E541: {kind} write: {e}"),
    })?;
    Ok(boundary::foreign(Value::Str(path.clone())))
}

fn html_write(name: &str, args: &[Value], out: &mut dyn Write) -> Result<Value> {
    asset_write(name, args, out)
}
fn css_write(name: &str, args: &[Value], out: &mut dyn Write) -> Result<Value> {
    asset_write(name, args, out)
}

/// `html_eval(html, mode)` — parse/run HTML via CPython html.parser (not just write).
/// mode: `text` | `tags` | `summary`
fn html_eval(_name: &str, args: &[Value], _out: &mut dyn Write) -> Result<Value> {
    let (Some(Value::Str(html)), Some(Value::Str(mode))) = (args.first(), args.get(1)) else {
        return Err(Error::Runtime {
            message: "html_eval expects (Str html, Str mode)".into(),
        });
    };
    let mode = mode.as_str();
    if !matches!(mode, "text" | "tags" | "summary") {
        return Err(Error::Runtime {
            message: "E541: html_eval mode must be text|tags|summary".into(),
        });
    }
    let payload = serde_json::json!({ "html": html, "mode": mode });
    let path = temp_payload("lyn_html_eval", &payload.to_string())?;
    let path_s = path_lit(&path);
    // Keep indents: do not use `\` line-continuation (strips leading spaces).
    let py = format!(
        "import json\nfrom html.parser import HTMLParser\nspec=json.load(open(r'{path_s}'))\nclass P(HTMLParser):\n def __init__(self):\n  super().__init__(); self.text=[]; self.tags=[]\n def handle_starttag(self,t,a): self.tags.append(t)\n def handle_data(self,d):\n  s=d.strip()\n  if s: self.text.append(s)\np=P(); p.feed(spec['html'])\nm=spec['mode']\nif m=='text': r=' '.join(p.text)\nelif m=='tags': r=p.tags\nelse: r={{'tags':p.tags,'text':' '.join(p.text),'n_tags':len(p.tags)}}\nprint(json.dumps(r),end='')"
    );
    let raw = run_capped("python3", &["-c", &py], 8000);
    let _ = std::fs::remove_file(&path);
    Ok(boundary::foreign(Value::Str(raw?)))
}

/// `css_eval(css, mode)` — parse CSS via Python (rules/selectors). Not a browser layout engine.
fn css_eval(_name: &str, args: &[Value], _out: &mut dyn Write) -> Result<Value> {
    let (Some(Value::Str(css)), Some(Value::Str(mode))) = (args.first(), args.get(1)) else {
        return Err(Error::Runtime {
            message: "css_eval expects (Str css, Str mode)".into(),
        });
    };
    let mode = mode.as_str();
    if !matches!(mode, "rules" | "selectors" | "summary") {
        return Err(Error::Runtime {
            message: "E541: css_eval mode must be rules|selectors|summary".into(),
        });
    }
    let payload = serde_json::json!({ "css": css, "mode": mode });
    let path = temp_payload("lyn_css_eval", &payload.to_string())?;
    let path_s = path_lit(&path);
    let py = format!(
        "import json\nspec=json.load(open(r'{path_s}'))\ncss=spec['css']\nblocks=[b.strip() for b in css.split('}}') if b.strip()]\nsels=[]\nfor b in blocks:\n if '{{' in b: sels.append(b.split('{{',1)[0].strip())\nm=spec['mode']\nif m=='rules': r=len(sels)\nelif m=='selectors': r=sels\nelse: r={{'rules':len(sels),'selectors':sels}}\nprint(json.dumps(r),end='')"
    );
    let raw = run_capped("python3", &["-c", &py], 8000);
    let _ = std::fs::remove_file(&path);
    Ok(boundary::foreign(Value::Str(raw?)))
}

fn json_stdout_foreign(raw: String) -> Result<Value> {
    let encoded = serde_json::to_string(raw.trim_end()).unwrap_or_else(|_| "\"\"".into());
    Ok(boundary::foreign(Value::Str(encoded)))
}

fn which(bin: &str) -> bool {
    std::process::Command::new("sh")
        .args(["-c", &format!("command -v {bin} >/dev/null 2>&1")])
        .status()
        .map(|s| s.success())
        .unwrap_or(false)
}

fn need_bin(bin: &str) -> Result<()> {
    if which(bin) {
        Ok(())
    } else {
        Err(Error::Runtime {
            message: format!("E544: runtime `{bin}` not installed (see runtime_probe)"),
        })
    }
}

fn firefox_bin() -> &'static str {
    for c in [
        "/usr/lib/firefox/firefox",
        "/usr/bin/firefox",
        "/bin/firefox",
    ] {
        if PathBuf::from(c).exists() {
            return c;
        }
    }
    "firefox"
}

fn chromium_bin() -> &'static str {
    for c in [
        "/usr/bin/chromium",
        "/usr/bin/chromium-browser",
        "/usr/bin/google-chrome-stable",
    ] {
        if PathBuf::from(c).exists() {
            return c;
        }
    }
    "chromium"
}

/// `runtime_probe()` → JSON map of available foreign binaries.
fn runtime_probe(_name: &str, _args: &[Value], _out: &mut dyn Write) -> Result<Value> {
    let bins = [
        "python3", "node", "deno", "bash", "lua", "perl", "ruby", "php", "Rscript", "java",
        "geckodriver",
    ];
    let mut map = serde_json::Map::new();
    for b in bins {
        map.insert(b.to_string(), serde_json::Value::Bool(which(b)));
    }
    map.insert(
        "firefox".into(),
        serde_json::Value::Bool(PathBuf::from(firefox_bin()).exists() || which("firefox")),
    );
    map.insert(
        "chromium".into(),
        serde_json::Value::Bool(PathBuf::from(chromium_bin()).exists() || which("chromium")),
    );
    map.insert(
        "chromedriver".into(),
        serde_json::Value::Bool(which("chromedriver")),
    );
    map.insert(
        "jshell".into(),
        serde_json::Value::Bool(
            PathBuf::from("/usr/lib/jvm/default/bin/jshell").exists() || which("jshell"),
        ),
    );
    map.insert(
        "selenium_vendor".into(),
        serde_json::Value::Bool(
            std::env::current_dir()
                .map(|c| c.join(".lyn-vendor/pip/selenium").exists())
                .unwrap_or(false),
        ),
    );
    Ok(boundary::foreign(Value::Str(
        serde_json::Value::Object(map).to_string(),
    )))
}

fn soft_eval(
    bin: &str,
    argv_prefix: &[&str],
    code: &str,
) -> Result<Value> {
    need_bin(bin)?;
    let mut args: Vec<&str> = argv_prefix.to_vec();
    args.push(code);
    let raw = run_capped(bin, &args, 5000)?;
    json_stdout_foreign(raw)
}

fn ruby_eval(_name: &str, args: &[Value], _out: &mut dyn Write) -> Result<Value> {
    let Some(Value::Str(code)) = args.first() else {
        return Err(Error::Runtime {
            message: "ruby_eval expects Str".into(),
        });
    };
    soft_eval("ruby", &["-e"], code)
}

fn php_eval(_name: &str, args: &[Value], _out: &mut dyn Write) -> Result<Value> {
    let Some(Value::Str(code)) = args.first() else {
        return Err(Error::Runtime {
            message: "php_eval expects Str".into(),
        });
    };
    soft_eval("php", &["-r"], code)
}

fn r_eval(_name: &str, args: &[Value], _out: &mut dyn Write) -> Result<Value> {
    let Some(Value::Str(code)) = args.first() else {
        return Err(Error::Runtime {
            message: "r_eval expects Str".into(),
        });
    };
    soft_eval("Rscript", &["-e"], code)
}

fn java_eval(_name: &str, args: &[Value], _out: &mut dyn Write) -> Result<Value> {
    let Some(Value::Str(code)) = args.first() else {
        return Err(Error::Runtime {
            message: "java_eval expects Str expression".into(),
        });
    };
    let code = code.trim();
    if code.is_empty() {
        return Err(Error::Runtime {
            message: "E541: java_eval empty".into(),
        });
    }
    // Expression-only AC: reject obvious injection into the generated class.
    if code.contains('{') || code.contains('}') || code.contains(';') {
        return Err(Error::Runtime {
            message: "E541: java_eval expression only (no ;/{})".into(),
        });
    }
    need_bin("java")?;
    need_bin("javac")?;
    let dir = PathBuf::from(std::env::temp_dir()).join(format!("lyn_java_{}", std::process::id()));
    let _ = std::fs::create_dir_all(&dir);
    let src_path = dir.join("LynEval.java");
    let src = format!(
        "public class LynEval {{ public static void main(String[] a) {{ System.out.print({code}); }} }}\n"
    );
    std::fs::write(&src_path, src).map_err(|e| Error::Runtime {
        message: format!("E541: java_eval write: {e}"),
    })?;
    let src_s = src_path.to_string_lossy().into_owned();
    let dir_s = dir.to_string_lossy().into_owned();
    run_capped("javac", &[&src_s], 15000)?;
    let raw = run_capped("java", &["-cp", &dir_s, "LynEval"], 8000);
    let _ = std::fs::remove_dir_all(&dir);
    json_stdout_foreign(raw?)
}

fn refuse_native_patterns(kind: &str, code: &str) -> Result<()> {
    let lower = code.to_ascii_lowercase();
    for bad in [
        "system(",
        "execve",
        "popen(",
        "/dev/sd",
        "unlink(",
        "__asm__", // keep asm_eval as the asm door; refuse inline in c_eval
        "fork(",
    ] {
        if kind == "asm_eval" && bad == "__asm__" {
            continue;
        }
        if lower.contains(bad) {
            return Err(Error::Runtime {
                message: format!("E541: {kind} refused pattern `{bad}`"),
            });
        }
    }
    if code.len() > 65_536 {
        return Err(Error::Runtime {
            message: format!("E541: {kind} source too large"),
        });
    }
    Ok(())
}

fn temp_workdir(prefix: &str) -> Result<PathBuf> {
    let dir = PathBuf::from(std::env::temp_dir()).join(format!(
        "{prefix}_{}_{}",
        std::process::id(),
        std::time::SystemTime::now()
            .duration_since(std::time::UNIX_EPOCH)
            .map(|d| d.as_nanos())
            .unwrap_or(0)
    ));
    std::fs::create_dir_all(&dir).map_err(|e| Error::Runtime {
        message: format!("E541: polyglot mkdir: {e}"),
    })?;
    Ok(dir)
}

/// `c_eval(source)` — compile+run real C via `cc` (py_call-shaped foreign). TAINTED stdout JSON.
///
/// If `source` has no `main(`, wrap as `int main(void){ …; return 0; }` with stdio headers.
fn c_eval(_name: &str, args: &[Value], _out: &mut dyn Write) -> Result<Value> {
    let Some(Value::Str(code)) = args.first() else {
        return Err(Error::Runtime {
            message: "c_eval expects Str C source".into(),
        });
    };
    let code = code.trim();
    if code.is_empty() {
        return Err(Error::Runtime {
            message: "E541: c_eval empty".into(),
        });
    }
    refuse_native_patterns("c_eval", code)?;
    need_bin("cc")?;
    let body = if code.contains("main(") || code.contains("main (") {
        code.to_string()
    } else {
        format!(
            "#include <stdio.h>\n#include <stdint.h>\nint main(void) {{\n{code}\nreturn 0;\n}}\n"
        )
    };
    let dir = temp_workdir("lyn_c_eval")?;
    let c_path = dir.join("lyn_c_eval.c");
    let bin_path = dir.join("lyn_c_eval.bin");
    std::fs::write(&c_path, body).map_err(|e| Error::Runtime {
        message: format!("E541: c_eval write: {e}"),
    })?;
    let c_s = c_path.to_string_lossy().into_owned();
    let bin_s = bin_path.to_string_lossy().into_owned();
    // Surface cc errors (run_capped returns stdout only on success).
    match run_capped("cc", &["-O0", "-o", &bin_s, &c_s], 15000) {
        Ok(_) => {}
        Err(e) => {
            let _ = std::fs::remove_dir_all(&dir);
            return Err(e);
        }
    }
    let raw = run_capped(&bin_s, &[], 5000);
    let _ = std::fs::remove_dir_all(&dir);
    json_stdout_foreign(raw?)
}

/// `pg_eval(sql)` — run SQL via `psql` (Postgres kit deepen, not Zap). TAINTED JSON.
fn pg_eval(_name: &str, args: &[Value], _out: &mut dyn Write) -> Result<Value> {
    let Some(Value::Str(sql)) = args.first() else {
        return Err(Error::Runtime {
            message: "pg_eval expects Str SQL".into(),
        });
    };
    let sql = sql.trim();
    if sql.is_empty() {
        return Err(Error::Runtime {
            message: "E541: pg_eval empty".into(),
        });
    }
    if sql.len() > 65_536 {
        return Err(Error::Runtime {
            message: "E541: pg_eval too large".into(),
        });
    }
    let lower = sql.to_ascii_lowercase();
    for bad in ["copy ", "\\!", "lo_import", "lo_export", "pg_read_file"] {
        if lower.contains(bad) {
            return Err(Error::Runtime {
                message: format!("E541: pg_eval refused `{bad}`"),
            });
        }
    }
    need_bin("psql")?;
    let db = std::env::var("LYN_PG_DB").unwrap_or_else(|_| "postgres".into());
    // Wrap as json_agg so stdout is one JSON value (portable vs --json flag variance).
    let wrapped = format!("select coalesce(json_agg(t),'[]'::json) from ({sql}) t;");
    let raw = run_capped(
        "psql",
        &["-d", &db, "-t", "-A", "-v", "ON_ERROR_STOP=1", "-c", &wrapped],
        10000,
    )?;
    let trimmed = raw.trim();
    let v: serde_json::Value = serde_json::from_str(trimmed).map_err(|e| Error::Runtime {
        message: format!("E541: pg_eval json: {e} (is Postgres up? LYN_PG_DB={db})"),
    })?;
    let encoded = serde_json::to_string(&v).unwrap_or_else(|_| "[]".into());
    Ok(boundary::foreign(Value::Str(encoded)))
}

/// `sql_eval(sql)` — run SQL via `sqlite3 :memory:` (Lyn kit, not Zap). TAINTED JSON stdout.
fn sql_eval(_name: &str, args: &[Value], _out: &mut dyn Write) -> Result<Value> {
    let Some(Value::Str(sql)) = args.first() else {
        return Err(Error::Runtime {
            message: "sql_eval expects Str SQL".into(),
        });
    };
    let sql = sql.trim();
    if sql.is_empty() {
        return Err(Error::Runtime {
            message: "E541: sql_eval empty".into(),
        });
    }
    if sql.len() > 65_536 {
        return Err(Error::Runtime {
            message: "E541: sql_eval too large".into(),
        });
    }
    let lower = sql.to_ascii_lowercase();
    for bad in ["attach ", "load_extension", "readfile(", "writefile(", "edit("] {
        if lower.contains(bad) {
            return Err(Error::Runtime {
                message: format!("E541: sql_eval refused `{bad}`"),
            });
        }
    }
    need_bin("sqlite3")?;
    // -json: one JSON object/array per row; empty result → empty stdout.
    let raw = run_capped("sqlite3", &["-json", ":memory:", sql], 8000)?;
    let trimmed = raw.trim();
    if trimmed.is_empty() {
        return Ok(boundary::foreign(Value::Str("[]".into())));
    }
    // Validate JSON then re-emit compact (TAINTED).
    let v: serde_json::Value = serde_json::from_str(trimmed).map_err(|e| Error::Runtime {
        message: format!("E541: sql_eval sqlite json: {e}"),
    })?;
    let encoded = serde_json::to_string(&v).unwrap_or_else(|_| "[]".into());
    Ok(boundary::foreign(Value::Str(encoded)))
}

/// `asm_eval(source)` — assemble+link via `cc` (GAS). TAINTED stdout JSON.
///
/// Without `main`/`main:`, treat body as `lyn_asm_entry` (x86_64 AT&T, return in `%rax`)
/// and link a tiny C driver that `printf`s the return value.
fn asm_eval(_name: &str, args: &[Value], _out: &mut dyn Write) -> Result<Value> {
    let Some(Value::Str(code)) = args.first() else {
        return Err(Error::Runtime {
            message: "asm_eval expects Str assembly source".into(),
        });
    };
    let code = code.trim();
    if code.is_empty() {
        return Err(Error::Runtime {
            message: "E541: asm_eval empty".into(),
        });
    }
    refuse_native_patterns("asm_eval", code)?;
    need_bin("cc")?;
    let has_main = code.contains("main:")
        || code.contains("main :")
        || code.contains("globl main")
        || code.contains("global main");
    let dir = temp_workdir("lyn_asm_eval")?;
    let s_path = dir.join("lyn_asm_eval.s");
    let c_path = dir.join("lyn_asm_driver.c");
    let bin_path = dir.join("lyn_asm_eval.bin");
    let asm_body = if has_main {
        format!("{code}\n")
    } else {
        format!(
            ".text\n.globl lyn_asm_entry\n.type lyn_asm_entry, @function\nlyn_asm_entry:\n{code}\nret\n"
        )
    };
    std::fs::write(&s_path, asm_body).map_err(|e| Error::Runtime {
        message: format!("E541: asm_eval write: {e}"),
    })?;
    let s_s = s_path.to_string_lossy().into_owned();
    let bin_s = bin_path.to_string_lossy().into_owned();
    let raw = if has_main {
        match run_capped("cc", &["-O0", "-o", &bin_s, &s_s], 15000) {
            Ok(_) => run_capped(&bin_s, &[], 5000),
            Err(e) => {
                let _ = std::fs::remove_dir_all(&dir);
                return Err(e);
            }
        }
    } else {
        let driver = "\
#include <stdio.h>\n\
extern long lyn_asm_entry(void);\n\
int main(void){ printf(\"%ld\", (long)lyn_asm_entry()); return 0; }\n";
        std::fs::write(&c_path, driver).map_err(|e| Error::Runtime {
            message: format!("E541: asm_eval driver: {e}"),
        })?;
        let c_s = c_path.to_string_lossy().into_owned();
        match run_capped("cc", &["-O0", "-o", &bin_s, &c_s, &s_s], 15000) {
            Ok(_) => run_capped(&bin_s, &[], 5000),
            Err(e) => {
                let _ = std::fs::remove_dir_all(&dir);
                return Err(e);
            }
        }
    };
    let _ = std::fs::remove_dir_all(&dir);
    json_stdout_foreign(raw?)
}

/// F-PL-05 — `browser_eval(html, js, engine)` engine=`firefox`|`chromium`|`auto`.
fn browser_eval(_name: &str, args: &[Value], _out: &mut dyn Write) -> Result<Value> {
    let (Some(Value::Str(html)), Some(Value::Str(js)), Some(Value::Str(engine))) =
        (args.first(), args.get(1), args.get(2))
    else {
        return Err(Error::Runtime {
            message: "browser_eval expects (Str html, Str js, Str engine=firefox|chromium|auto)"
                .into(),
        });
    };
    if html.trim().is_empty() || js.trim().is_empty() {
        return Err(Error::Runtime {
            message: "E541: browser_eval empty html/js".into(),
        });
    }
    let engine = engine.trim().to_ascii_lowercase();
    let engine = if engine.is_empty() {
        "auto".to_string()
    } else {
        engine
    };
    // Walk cwd→parents for `.lyn-vendor/pip` (cargo test cwd ≠ repo root).
    let vendor = {
        let mut cur = std::env::current_dir().unwrap_or_else(|_| PathBuf::from("."));
        let mut found = None;
        for _ in 0..8 {
            let cand = cur.join(".lyn-vendor/pip");
            if cand.join("selenium").exists() || cand.join("selenium-4.54.0.dist-info").exists() {
                found = Some(cand);
                break;
            }
            // any selenium*.dist-info
            if let Ok(rd) = std::fs::read_dir(&cand) {
                if rd.flatten().any(|e| {
                    let n = e.file_name().to_string_lossy().into_owned();
                    n.starts_with("selenium")
                }) {
                    found = Some(cand);
                    break;
                }
            }
            if !cur.pop() {
                break;
            }
        }
        found.unwrap_or_else(|| {
            std::env::current_dir()
                .unwrap_or_else(|_| PathBuf::from("."))
                .join(".lyn-vendor/pip")
        })
    };
    let payload = serde_json::json!({
        "html": html,
        "js": js,
        "engine": engine,
        "firefox": firefox_bin(),
        "geckodriver": "/usr/bin/geckodriver",
        "chromium": chromium_bin(),
        "chromedriver": "/usr/bin/chromedriver",
        "vendor": vendor,
    });
    let path = temp_payload("lyn_browser_eval", &payload.to_string())?;
    // Driver as a real .py file so indentation is preserved.
    let mut driver = PathBuf::from(std::env::temp_dir());
    driver.push(format!("lyn_browser_driver_{}.py", std::process::id()));
    let driver_src = format!(
        r#"import json, sys, urllib.parse, os
spec = json.load(open({path:?}))
sys.path.insert(0, spec["vendor"])
from selenium import webdriver

def make_driver(engine):
    if engine == "chromium":
        from selenium.webdriver.chrome.options import Options
        from selenium.webdriver.chrome.service import Service
        opts = Options()
        opts.add_argument("--headless=new")
        opts.add_argument("--no-sandbox")
        opts.binary_location = spec["chromium"]
        return webdriver.Chrome(service=Service(executable_path=spec["chromedriver"]), options=opts)
    from selenium.webdriver.firefox.options import Options
    from selenium.webdriver.firefox.service import Service
    opts = Options()
    opts.add_argument("-headless")
    opts.binary_location = spec["firefox"]
    return webdriver.Firefox(service=Service(executable_path=spec["geckodriver"]), options=opts)

eng = spec.get("engine") or "auto"
order = ["firefox", "chromium"] if eng == "auto" else [eng]
last = None
d = None
for e in order:
    try:
        d = make_driver(e)
        break
    except Exception as ex:
        last = ex
if d is None:
    raise SystemExit(f"no browser driver: {{last}}")
try:
    html = spec["html"]
    if not html.lstrip().lower().startswith("<!doctype") and "<html" not in html.lower():
        html = "<!DOCTYPE html><html><body>" + html + "</body></html>"
    d.get("data:text/html;charset=utf-8," + urllib.parse.quote(html))
    js = spec["js"].strip()
    if not js.startswith("return "):
        js = "return (" + js + ")"
    r = d.execute_script(js)
    print(json.dumps(r), end="")
finally:
    d.quit()
"#,
        path = path
    );
    std::fs::write(&driver, driver_src).map_err(|e| Error::Runtime {
        message: format!("E543: browser_eval write driver: {e}"),
    })?;
    let driver_s = driver.to_string_lossy().into_owned();
    let raw = run_capped("python3", &[&driver_s], 60_000);
    let _ = std::fs::remove_file(&path);
    let _ = std::fs::remove_file(&driver);
    let raw = raw.map_err(|e| Error::Runtime {
        message: format!(
            "E543: browser_eval failed ({e}); need geckodriver+firefox+selenium (`lyn pkg add pip:selenium`)"
        ),
    })?;
    Ok(boundary::foreign(Value::Str(raw)))
}

/// `lua_eval(code)` — real Lua; stdout JSON-string encoded.
fn lua_eval(_name: &str, args: &[Value], _out: &mut dyn Write) -> Result<Value> {
    let Some(Value::Str(code)) = args.first() else {
        return Err(Error::Runtime {
            message: "lua_eval expects Str code".into(),
        });
    };
    if code.trim().is_empty() {
        return Err(Error::Runtime {
            message: "E541: lua_eval empty".into(),
        });
    }
    let raw = run_capped("lua", &["-e", code], 5000)?;
    json_stdout_foreign(raw)
}

/// `perl_eval(code)` — real Perl `-e`.
fn perl_eval(_name: &str, args: &[Value], _out: &mut dyn Write) -> Result<Value> {
    let Some(Value::Str(code)) = args.first() else {
        return Err(Error::Runtime {
            message: "perl_eval expects Str code".into(),
        });
    };
    if code.trim().is_empty() {
        return Err(Error::Runtime {
            message: "E541: perl_eval empty".into(),
        });
    }
    let raw = run_capped("perl", &["-e", code], 5000)?;
    json_stdout_foreign(raw)
}

/// `deno_eval(expr)` — Deno expression → JSON (TS/modern JS path).
fn deno_eval(_name: &str, args: &[Value], _out: &mut dyn Write) -> Result<Value> {
    let Some(Value::Str(expr)) = args.first() else {
        return Err(Error::Runtime {
            message: "deno_eval expects Str expression".into(),
        });
    };
    if expr.trim().is_empty() {
        return Err(Error::Runtime {
            message: "E541: deno_eval empty".into(),
        });
    }
    let payload = serde_json::json!({ "expr": expr });
    let path = temp_payload("lyn_deno_eval", &payload.to_string())?;
    let path_s = path_lit(&path);
    let js = format!(
        "const spec=JSON.parse(await Deno.readTextFile('{path_s}'));\n\
         const r=(new Function('return ('+spec.expr+')'))();\n\
         await Deno.stdout.write(new TextEncoder().encode(JSON.stringify(r)));"
    );
    let raw = run_capped("deno", &["eval", "--quiet", "--allow-read", &js], 8000);
    let _ = std::fs::remove_file(&path);
    Ok(boundary::foreign(Value::Str(raw?)))
}

fn tainted_str() -> Type {
    Type::Epistemic {
        tag: EpistemicTag::Tainted,
        elem: Box::new(Type::Str),
    }
}

fn one_str_io(name: &'static str) -> Builtin {
    Builtin {
        name,
        params: &[Type::Str],
        ret: tainted_str(),
        effects: &[Effect::Io],
    }
}

/// Register polyglot HostCall kit (ADR 0005).
pub fn register_polyglot_kit() -> Result<()> {
    let builtins = vec![
        Builtin {
            name: "py_call",
            params: &[Type::Str, Type::Str, Type::Str],
            ret: tainted_str(),
            effects: &[Effect::Io],
        },
        one_str_io("js_eval"),
        one_str_io("sh_eval"),
        one_str_io("lua_eval"),
        one_str_io("perl_eval"),
        one_str_io("deno_eval"),
        Builtin {
            name: "html_eval",
            params: &[Type::Str, Type::Str],
            ret: tainted_str(),
            effects: &[Effect::Io],
        },
        Builtin {
            name: "css_eval",
            params: &[Type::Str, Type::Str],
            ret: tainted_str(),
            effects: &[Effect::Io],
        },
        Builtin {
            name: "html_write",
            params: &[Type::Str, Type::Str],
            ret: tainted_str(),
            effects: &[Effect::Io, Effect::Fs],
        },
        Builtin {
            name: "css_write",
            params: &[Type::Str, Type::Str],
            ret: tainted_str(),
            effects: &[Effect::Io, Effect::Fs],
        },
        Builtin {
            name: "runtime_probe",
            params: &[],
            ret: tainted_str(),
            effects: &[Effect::Io],
        },
        one_str_io("ruby_eval"),
        one_str_io("php_eval"),
        one_str_io("r_eval"),
        one_str_io("java_eval"),
        Builtin {
            name: "browser_eval",
            params: &[Type::Str, Type::Str, Type::Str],
            ret: tainted_str(),
            effects: &[Effect::Io],
        },
        one_str_io("c_eval"),
        one_str_io("asm_eval"),
        one_str_io("sql_eval"),
        one_str_io("pg_eval"),
    ];
    let mut handlers = HashMap::new();
    handlers.insert("py_call".into(), py_call as HostHandler);
    handlers.insert("js_eval".into(), js_eval as HostHandler);
    handlers.insert("sh_eval".into(), sh_eval as HostHandler);
    handlers.insert("lua_eval".into(), lua_eval as HostHandler);
    handlers.insert("perl_eval".into(), perl_eval as HostHandler);
    handlers.insert("deno_eval".into(), deno_eval as HostHandler);
    handlers.insert("html_eval".into(), html_eval as HostHandler);
    handlers.insert("css_eval".into(), css_eval as HostHandler);
    handlers.insert("html_write".into(), html_write as HostHandler);
    handlers.insert("css_write".into(), css_write as HostHandler);
    handlers.insert("runtime_probe".into(), runtime_probe as HostHandler);
    handlers.insert("ruby_eval".into(), ruby_eval as HostHandler);
    handlers.insert("php_eval".into(), php_eval as HostHandler);
    handlers.insert("r_eval".into(), r_eval as HostHandler);
    handlers.insert("java_eval".into(), java_eval as HostHandler);
    handlers.insert("browser_eval".into(), browser_eval as HostHandler);
    handlers.insert("c_eval".into(), c_eval as HostHandler);
    handlers.insert("asm_eval".into(), asm_eval as HostHandler);
    handlers.insert("sql_eval".into(), sql_eval as HostHandler);
    handlers.insert("pg_eval".into(), pg_eval as HostHandler);
    register_kit(builtins, handlers)
}

/// Human-readable kit map for F-PL-02 (`lyn kits`).
pub fn kit_ecosystem_json() -> String {
    serde_json::to_string(&serde_json::json!({
        "lyn_kits": 1,
        "polyglot": [
            {"fn": "py_call", "runtime": "python3"},
            {"fn": "js_eval", "runtime": "node"},
            {"fn": "deno_eval", "runtime": "deno"},
            {"fn": "sh_eval", "runtime": "bash"},
            {"fn": "lua_eval", "runtime": "lua"},
            {"fn": "perl_eval", "runtime": "perl"},
            {"fn": "html_eval", "runtime": "python3.html.parser", "note": "parse/run HTML (not Chromium)"},
            {"fn": "css_eval", "runtime": "python3", "note": "parse CSS rules (not layout engine)"},
            {"fn": "html_write", "runtime": "fs"},
            {"fn": "css_write", "runtime": "fs"},
            {"fn": "c_eval", "runtime": "cc", "note": "compile+run C (TAINTED) — F-PL-11"},
            {"fn": "asm_eval", "runtime": "cc/gas", "note": "assemble+run (TAINTED) — F-PL-11"},
            {"fn": "sql_eval", "runtime": "sqlite3", "note": "SQL kit not Zap — F-PL-15"},
            {"fn": "pg_eval", "runtime": "psql", "note": "Postgres kit deepen — F-PL-18"},
        ],
        "gaps": ["jshell", "more framework packs", "cdylib deepen"],
        "frameworks": "af_dag_write / react_page_write / django_urls_write + py_call",
        "prefer": "docs/PREFER_LYN.md",
        "missing": "docs/POLYGLOT_GAPS.md",
        "browser": "live — headless Firefox browser_eval (F-PL-05) — docs/adr/0008-browser-eval.md"
    }))
    .unwrap_or_else(|_| "{}".into())
}

pub fn polyglot_smoke_source() -> &'static str {
    r#"m polyglot_smoke
f main()>U/io,fs{
  j:=py_call("json","loads","[\"7\"]")
  assert(is_foreign(j))
  assert(epi_unwrap(verify_gate(j))=="7")
  r:=py_call("math","isqrt","[16]")
  assert(epi_unwrap(verify_gate(r))=="4")
  n:=js_eval("1+2")
  assert(epi_unwrap(verify_gate(n))=="3")
  s:=sh_eval("printf hi")
  assert(epi_unwrap(verify_gate(s))=="\"hi\"")
  ht:=html_eval("<p>hi</p>","text")
  assert(epi_unwrap(verify_gate(ht))=="\"hi\"")
  cr:=css_eval("a{x:1} b{y:2}","rules")
  assert(epi_unwrap(verify_gate(cr))=="2")
  lu:=lua_eval("print(1+2)")
  assert(epi_unwrap(verify_gate(lu))=="\"3\"")
  pe:=perl_eval("print 2+2")
  assert(epi_unwrap(verify_gate(pe))=="\"4\"")
  de:=deno_eval("1+2")
  assert(epi_unwrap(verify_gate(de))=="3")
  ru:=ruby_eval("print 1+2")
  assert(epi_unwrap(verify_gate(ru))=="\"3\"")
  ph:=php_eval("echo 1+2;")
  assert(epi_unwrap(verify_gate(ph))=="\"3\"")
  rv:=r_eval("cat(1+2)")
  assert(epi_unwrap(verify_gate(rv))=="\"3\"")
  jv:=java_eval("1+2")
  assert(epi_unwrap(verify_gate(jv))=="\"3\"")
  be:=browser_eval("<html><title>T</title><body><p id=a>hi</p></body></html>","document.getElementById('a').textContent","firefox")
  assert(epi_unwrap(verify_gate(be))=="\"hi\"")
  bc:=browser_eval("<html><title>C</title><body><p id=a>hi</p></body></html>","document.getElementById('a').textContent","chromium")
  assert(epi_unwrap(verify_gate(bc))=="\"hi\"")
  hp:=html_write("/tmp/lyn_polyglot_smoke.html","<html><body>ok</body></html>")
  assert(is_foreign(hp))
  cp:=css_write("/tmp/lyn_polyglot_smoke.css","body{margin:0}")
  assert(is_foreign(cp))
  print("ok")
}
"#
}

pub fn smoke_polyglot() -> Result<()> {
    crate::host_kits::reset_kits();
    register_polyglot_kit()?;
    let src = polyglot_smoke_source();
    crate::check_source(src)?;
    let out = crate::run_to_string(src)?.1;
    if out.trim() != "ok" {
        return Err(Error::Runtime {
            message: format!("polyglot smoke expected ok, got {out:?}"),
        });
    }
    crate::host_kits::reset_kits();
    Ok(())
}

pub fn ml_polyglot_smoke_source() -> &'static str {
    // Real stdlib statistics (not Lyn tensor sims).
    r#"m ml_polyglot
f main()>U/io{
  m:=py_call("statistics","mean","[[1,2,3,4]]")
  assert(is_foreign(m))
  assert(epi_unwrap(verify_gate(m))=="2.5")
  print("ml_ok")
}
"#
}

pub fn smoke_ml_polyglot() -> Result<()> {
    crate::host_kits::reset_kits();
    register_polyglot_kit()?;
    let src = ml_polyglot_smoke_source();
    crate::check_source(src)?;
    let out = crate::run_to_string(src)?.1;
    if out.trim() != "ml_ok" {
        return Err(Error::Runtime {
            message: format!("ml polyglot expected ml_ok, got {out:?}"),
        });
    }
    crate::host_kits::reset_kits();
    Ok(())
}

pub fn c_asm_polyglot_smoke_source() -> &'static str {
    // Mirror py_call shape: Lyn authors foreign C/asm strings → real cc → TAINTED.
    r#"m polyglot_c_asm
f main()>U/io{
  c:=c_eval("printf(\"%d\",2+2);")
  assert(is_foreign(c))
  assert(epi_unwrap(verify_gate(c))=="\"4\"")
  a:=asm_eval("mov $7, %rax")
  assert(is_foreign(a))
  assert(epi_unwrap(verify_gate(a))=="\"7\"")
  print("c_asm_ok")
}
"#
}

pub fn smoke_c_asm_polyglot() -> Result<()> {
    crate::host_kits::reset_kits();
    register_polyglot_kit()?;
    let src = c_asm_polyglot_smoke_source();
    crate::check_source(src)?;
    let out = crate::run_to_string(src)?.1;
    if out.trim() != "c_asm_ok" {
        return Err(Error::Runtime {
            message: format!("c/asm polyglot expected c_asm_ok, got {out:?}"),
        });
    }
    crate::host_kits::reset_kits();
    Ok(())
}

pub fn sql_kit_smoke_source() -> &'static str {
    r#"m sql_kit
f main()>U/io{
  r:=sql_eval("select 1+2 as n;")
  assert(is_foreign(r))
  assert(epi_unwrap(verify_gate(r))=="[{\"n\":3}]")
  print("sql_kit_ok")
}
"#
}

pub fn smoke_sql_kit() -> Result<()> {
    crate::host_kits::reset_kits();
    register_polyglot_kit()?;
    let src = sql_kit_smoke_source();
    crate::check_source(src)?;
    let out = crate::run_to_string(src)?.1;
    if out.trim() != "sql_kit_ok" {
        return Err(Error::Runtime {
            message: format!("sql kit expected sql_kit_ok, got {out:?}"),
        });
    }
    crate::host_kits::reset_kits();
    Ok(())
}

pub fn pg_kit_smoke_source() -> &'static str {
    r#"m pg_kit
f main()>U/io{
  r:=pg_eval("select 1+2 as n")
  assert(is_foreign(r))
  assert(epi_unwrap(verify_gate(r))=="[{\"n\":3}]")
  print("pg_kit_ok")
}
"#
}

pub fn smoke_pg_kit() -> Result<()> {
    crate::host_kits::reset_kits();
    register_polyglot_kit()?;
    let src = pg_kit_smoke_source();
    crate::check_source(src)?;
    let out = crate::run_to_string(src)?.1;
    if out.trim() != "pg_kit_ok" {
        return Err(Error::Runtime {
            message: format!("pg kit expected pg_kit_ok, got {out:?}"),
        });
    }
    crate::host_kits::reset_kits();
    Ok(())
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn py_js_sh_html_css_smoke() {
        smoke_polyglot().expect("polyglot");
    }

    #[test]
    fn ml_via_statistics() {
        smoke_ml_polyglot().expect("ml polyglot");
    }

    #[test]
    fn c_and_asm_eval_smoke() {
        smoke_c_asm_polyglot().expect("c/asm polyglot");
    }

    #[test]
    fn sql_eval_kit_smoke() {
        smoke_sql_kit().expect("sql kit");
    }

    #[test]
    fn pg_eval_kit_smoke() {
        smoke_pg_kit().expect("pg kit");
    }

    #[test]
    fn rejects_bad_ident() {
        crate::host_kits::reset_kits();
        register_polyglot_kit().unwrap();
        let err = crate::run_to_string(
            r#"m bad
f main()>U/io{
  x:=py_call("os;import","system","[]")
  assert(is_foreign(x))
}
"#,
        )
        .unwrap_err();
        assert!(err.to_string().contains("E541"), "{err}");
        crate::host_kits::reset_kits();
    }
}
