# std — optional kits

| Module | Role |
|--------|------|
| `ai` | A question to a model of language; its answer is `Inf` |
| `big` | Big numbers for keys and signatures |
| `cli` | Typed `print_result` JSONL (#529) |
| `csv` | Comma separated values |
| `dns` | The addresses of a name |
| `edit` | The text being edited: caret, selection, undo |
| `font` | TrueType files read by Lyn |
| `fs` | `ensure_dir` and path helpers (#526) |
| `gui` | **Desktop GUI** own-drawn canvas primitives — [#531](https://github.com/tobbikz/Lyn/issues/531) · [GUI_BAR.md](../docs/GUI_BAR.md) |
| `hash` | Digests: sha256, sha384, sha512, sha1 and md5 |
| `host` | The interface host |
| `http` | One HTTP request on a connection that is already open |
| `ip` | Addresses in numbers |
| `keys` | The names of the keys |
| `link` | A local socket between a program and the interface host |
| `net` | TCP connections with a time limit |
| `num` | A text that is a number |
| `pack` | Opens tar, zip, and a `.deb` |
| `pattern` | Whether a text has a pattern, and where |
| `pqc` | Keys and signatures that hold against a quantum computer |
| `proc` | Programs that keep running beside us |
| `qamade` | Tests that make a file with `lyn --aot` and run it |
| `scram` | SCRAM: proves a password without sending it |
| `str` | `letter(s,i)` — the number of the letter at byte i; `i_str` / `print_i` — safe int printing (#524) |
| `sys` | Files, folders and streams; `sys.int(s)` and `sys.float(s)`: the number that a text is, or `None` |
| `tls` | TLS, the client side |
| `toml` | Settings files in TOML |
| `tui` | Terminal UI (`! tui`) |
| `tui_merge` | Border symbols, in merge-table order |
| `tui_pixel` | Pixel drawing for the terminal UI |
| `tui_world` | World map, low resolution |
| `ui` | Own-drawn kit: title bar, buttons, field, tabs, rows, popup, status. `lyn --check std/ui.lyn` says `check ok`. A program that imports it and prints `ui.c_bg()` prints `#0f1115` |
| `verify` | Verifiers that are ready, for what comes from outside — [VERIFY.md](../docs/VERIFY.md) |
| `w32` | The windows of Windows |
| `web` | `V[S,url]` says for what |
| `win` | A desktop window drawn by Lyn |
| `x11` | The Linux screen, spoken to directly |
| `x509` | Certificates, and whether a chain ends in one this system trusts |
| `x86` | An assembler and a linker for x86-64 |

Language core → [`../src/lang/`](../src/lang/).  
Product law: [#530](https://github.com/tobbikz/Lyn/issues/530) — no Python/Rust product SSOT.

## A connection, a page, an answer (#710)

What may not come is a `Result`: `Ok` with it, or `Err` with the reason in words. Nobody has to ask for the reason apart, and nobody can take `-1` or `"0"` for an
answer: `--check` asks to open it.

| Function | `Ok` | `Err` |
|---|---|---|
| `net.dial(host,port,ms)` `net.listen(port)` `net.accept(fd)` | the connection | why there is none |
| `http.ask(in,out,method,host,path,heads,body,ms)` `web.fetch(method,url,heads,body,ms)` | `Page{status:I body:S}` | why there is no answer |
| `http.top(h,method,name)` | `Head{status:I how:S size:I value:S first:S}` | what is wrong with the answer |
| `web.save(url,path,ms)` | how many bytes the file has | why it is not there |
| `ai.ask(at,model,key,rules,question,ms)` | what the model says, `Inf` | why it said nothing |

- **A 404 is an answer**: `Ok`, with `status` 404, that is a number. In `web.save` it is an `Err`, as there is no file; in `ai.ask` too, as nobody said anything.
- A head that says `Page` or `Head` needs `i/http`.
- `net.send`, `net.say` and `net.need` stay a `B`: the connection is there, and after a `false` there is only one thing to do, to close it. `net.line` gives `""` at the end,
  and `net.lost` says if it was one. `tls.open` gives the connection at once, and `tls.greeting` says `ok` or the reason when the other side has answered.

Before, and now:

```
a:=web.fetch("GET",url,[],"",5000)          #web.fetch("GET",url,[],"",5000){
?get(a,0)=="0"{print(get(a,1))}:{             Ok(p)>{print(p.body)}
  print(get(a,1))                             Err(e)>{print(e)}
}                                           }

why:=web.save(url,"/tmp/a",60000)           #web.save(url,"/tmp/a",60000){
?why!=""{print(why)}                          Ok(n)>{print(str_join([str_int(n),"bytes"]," "))}
                                              Err(e)>{print(e)}
                                            }

fd:=net.dial("db",5432,5000)                fd:=net.dial("db",5432,5000)?
?fd<0{^["1",net.why()]}                     // in a function that says >Result[..,S]
```

One that works, and hands the reason up:

```lyn
m/size
i/web
f/size(url:V[S,url])>Result[I,S]/io,fs,net{
  p:=web.fetch("GET",url,[],"",2000)?
  ?p.status!=200{^Err(str_concat("the server answered ",str_int(p.status)))}
  ^Ok(str_len(p.body))
}
f/main()>U/io,fs,net{
  #size("http://127.0.0.1:1/"){Ok(n)>{print(n)} Err(e)>{print(e)}}
}
```
```text
connection failed: Connection refused
```
