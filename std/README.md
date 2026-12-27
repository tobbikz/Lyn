# std — optional kits

| Module | Role |
|--------|------|
| `tui` | Terminal UI (`! tui`) |
| `str` | `letter(s,i)` — the number of the letter at byte i; `i_str` / `print_i` — safe int printing (#524) |
| `fs` | `ensure_dir` and path helpers (#526) |
| `gui` | **Desktop GUI** own-drawn canvas primitives — [#531](https://github.com/tobbikz/Lyn/issues/531) · [GUI_BAR.md](../docs/GUI_BAR.md) |
| `ui` | Own-drawn kit: title bar, buttons, field, tabs, rows, popup, status (eval only; see GUI_BAR toolchain notes) |
| `sys` | Files, folders and streams; `sys.int(s)` and `sys.float(s)`: the number that a text is, or `None` |
| `verify` | Verifiers that are ready, for what comes from outside — [VERIFY.md](../docs/VERIFY.md) |
| `ai` | A question to a model of language; its answer is `Inf` |
| `cli` | Typed `print_result` JSONL (#529) |
| `contract` | The form of data between teams: `contract.rows` gives the rows or stops where the data break it — [CONTRACT.md](../docs/CONTRACT.md) |

| `pack` | Opens tar (with gzip, bzip2, zstd, xz), zip and `.deb`; `pack.bytes(kind,at,n)` opens gzip or DEFLATE in memory |
| `deflate` | Makes gzip and DEFLATE: `deflate.gzip(at,n)`, `deflate.raw`, `deflate.gzip_text(s)`; `deflate.state()` to reuse one (#816) |
| `unicode` | Unicode 16.0: `category`, `ccc`, `upper` `lower` `title` `fold` (full, with `ß` and final `Σ`), `nfc` `nfd` `nfkc` `nfkd` (#821) |
| `set` | A set of texts: `add` `remove` `has` `size` `names`, `union` `intersection` `difference` `subset` `same` (#814) |
| `omap` | A map ordered by its names: `put` `value` `remove`, `names` sorted, `first` `last` `after` `before` `between` in O(log n) (#814) |
| `queue` | A queue of anything, first in first out: `put(q,[x])` `front` `pop` `take` `size`; it gives memory back (#814) |
| `yaml` | YAML 1.2 to JSON text: `json(text)` one document, `docs(text)` all of them; `Err` with line and column, never a wrong value (#818) |
| `xml` | XML 1.0 that checks it is well formed, with the DTD inside: `read` gives a `Node`, `attr` `child` `children`; UTF-8 only, no other files, no namespaces (#818) |
| `retry` | Try again, with a wait that doubles (#819) |
| `rate` | At most so many calls inside a window of milliseconds (#819) |
| `cache` | Values that end after a time (#819) |
| `jwt` | JWT HS256 and random tokens. Own cryptography, no outside review (#820) |
| `source` | A program read from its text: functions, calls, where a value goes, and copies that are watched — [SOURCE.md](../docs/SOURCE.md) |
| `vote` | A value that N sources with their own names agree on; the difference when they do not — [VOTE.md](../docs/VOTE.md) |
| `contract` | The form of data between teams: `contract.rows` gives the rows or stops where the data break it — [CONTRACT.md](../docs/CONTRACT.md) |
| `sabotage` | The calls that fail on purpose in a copy of a program, for `lyn qa --sabotage` — [SABOTAGE.md](../docs/SABOTAGE.md) |
| `debate` | Two functions compute the same; when they do not agree the program stops and shows both, with the margin written in the code — [DEBATE.md](../docs/DEBATE.md) |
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
