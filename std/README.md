# std — optional kits

Short programs for several of these kits are in [`../examples/`](../examples/): `csv`, `toml`, `yaml`, `xml`, `set`, `queue`, `hash`, `date`, `dec`, `pattern`, `schema` and `conf`.

## Text and files

| Module | Role |
|--------|------|
| `csv` | Comma separated values, as spreadsheets write them |
| `edit` | The text being edited: caret, selection, undo, words, mouse, and painting |
| `from_easy` | The easy form of [EASY.md](../docs/EASY.md) to the compact one: `compact(text,file,lines)`; `is(text)` says whether a text is in it |
| `to_easy` | The compact form to the easy one: `easy(text,file,uses)` |
| `easy_layout` | The layout of a file in the easy form, for `lyn --fmt` and `lyn easy`: `layout(text)`; `bare(text)` is the same without comments |
| `fs` | `ensure_dir` and path helpers (#526) |
| `num` | A text that is a number: `sys.int` and `sys.float` read it here |
| `pattern` | Whether a text has a pattern, and where |
| `str` | `letter(s,i)` — the number of the letter at byte i; `str_packed` is that times 8, plus how many bytes it takes; `i_str` / `print_i` — safe int printing (#524) |
| `ends` | Line ends of a file: `ends.of` and `ends.require`. A mismatch names the file (#1041) |
| `sys` | Files, folders and streams; `sys.int(s)` and `sys.float(s)`: the number that a text is, or `None` |
| `toml` | Settings files in TOML, read into the same shape as JSON |
| `unicode` | Unicode 16.0: `category`, `ccc`, `upper` `lower` `title` `fold` (full, with `ß` and final `Σ`), `nfc` `nfd` `nfkc` `nfkd` (#821) |
| `unicode_data` | The Unicode 16.0 data that `unicode` reads. Do not change it by hand |
| `xml` | XML 1.0 that checks it is well formed, with the DTD inside: `read` gives a `Node`, `attr` `child` `children`; UTF-8 only, no other files, no namespaces (#818) |
| `yaml` | YAML 1.2 to JSON text: `json(text)` one document, `docs(text)` all of them; `Err` with line and column, never a wrong value (#818) |

## Data

| Module | Role |
|--------|------|
| `cache` | Values that end after a time (#819) |
| `omap` | A map ordered by its names: `put` `value` `remove`, `names` sorted, `first` `last` `after` `before` `between` in O(log n) (#814) |
| `queue` | A queue of anything, first in first out: `put(q,[x])` `front` `pop` `take` `size`; it gives memory back (#814) |
| `rate` | At most so many calls inside a window of milliseconds (#819) |
| `retry` | Try again, with a wait that doubles (#819) |
| `set` | A set of texts: `add` `remove` `has` `size` `names`, `union` `intersection` `difference` `subset` `same` (#814) |
| `task` | Several things at once, in blocks that wait for all of them: `all` `each` `race` `within` `group` `start` `go` `value`; channels; `map` and `cores` for several cores; `lock`; `wait` and `write` for who waits for something from outside ([TASKS.md](../docs/TASKS.md), #782) |
| `date` | `date.at`, `date.across` and `date.show`: a date across `UTC`, `UTC+H`, `UTC-H:MM`, or a name the system knows (#812) |
| `dec` | Exact decimals for money, as texts: `dec.sum` `dec.sub` `dec.mul` `dec.cmp`, without Float (#813) |
| `fake` | A world for a test: files in memory, a clock and a network of its own, for code that stays as it is ([FAKE.md](../docs/FAKE.md), #699) |
| `prop` | `prop.holds`: a property from a seed; a failure shrinks and prints the command that repeats it (#700) |
| `seed` | `seed.require`: two runs with the same `rand` seed. A mismatch names the seed (#1050) |

## Network

| Module | Role |
|--------|------|
| `dns` | The addresses of a name, from `/etc/hosts` and then the servers of `/etc/resolv.conf` |
| `db` | sqlite and PostgreSQL: a question and its values apart, all of several or none, and other tasks go on while one waits ([DB.md](../docs/DB.md), #880) |
| `log` | A log: one line of JSON for each thing, where what is secret is `***`; how long a piece of work took ([WATCH.md](../docs/WATCH.md), #791) |
| `http` | One HTTP request on a connection that is already open |
| `serve` | A server of HTTP/1.1: routes, connections that stay, limits of size and time, and an end that waits for the answers; events, metrics, and `call` for a test without a socket ([SERVE.md](../docs/SERVE.md), #713) |
| `page` | A page in Lyn: what it has, how it looks and what it does, as values ([PAGE.md](../docs/PAGE.md)) |
| `screen` | Draws a page in a window of Lyn, and gives it the mouse and the keys. No browser, HTML, CSS nor JavaScript |
| `visit` | Opens pages of this computer or of a server, `lyn://`, each one in a process of its own |
| `far` | The side of a page that runs in that process |
| `ip` | Addresses in numbers: `ip.parse` and `ip.place` |
| `link` | A local socket between a program and the interface host |
| `net` | TCP connections with a time limit, and a reader of lines |
| `tls` | TLS, the client side: 1.3, and 1.2 for a server that has nothing newer |
| `web` | One request to an address, with the certificate checked when it is `https` |
| `x509` | Certificates: reads them, and says whether a chain ends in one this system trusts |
| `ai` | A question to a model of language; its answer is `Inf` |

## Window

| Module | Role |
|--------|------|
| `cff` | PostScript outlines in a CFF or CFF2 table, for `font` |
| `font` | TrueType and PostScript outlines, for the letters of a window |
| `gui` | Desktop GUI canvas primitives — [#531](https://github.com/tobbikz/Lyn/issues/531) · [GUI_BAR.md](../docs/GUI_BAR.md) |
| `host` | The interface host: drawing, hover, focus, scroll, and text editing |
| `ui` | Own-drawn kit: title bar, buttons, field, tabs, rows, popup, status. `lyn --check std/ui.lyn` printed `check ok`. A program that imports it and prints `ui.c_bg()` printed `#0f1115` |
| `w32` | The windows of Windows, for `win` |
| `win` | A desktop window drawn by Lyn: its own pixels, letters, and events |
| `x11` | The Linux screen, spoken to directly |

## Terminal

| Module | Role |
|--------|------|
| `cli` | Typed `print_result` JSONL (#529) |
| `keys` | The names of the keys, the same on each system |
| `tui` | Terminal UI (`! tui`) |
| `tui_merge` | Ratatui 0.30 border symbols, in merge-table order |
| `tui_pixel` | Quadrant and sextant letters for the terminal kit |
| `tui_world` | Ratatui 0.30 world map, low resolution and high resolution |

## Crypto

| Module | Role |
|--------|------|
| `big` | Big numbers for keys and signatures |
| `hash` | `sha256`, `sha384`, `sha512`, `sha1` and `md5` |
| `jwt` | JWT HS256 and random tokens. Own cryptography, no outside review (#820) |
| `pqc` | ML-KEM-1024, ML-DSA-87, and SLH-DSA-SHA2-128s |
| `scram` | Proves a password without sending it |

## Checks

| Module | Role |
|--------|------|
| `bait` | What a watched copy calls in `lyn bait`: where a false value came in, left, or was counted (#966) — [BAIT.md](../docs/BAIT.md) |
| `guest` | Runs a program of others with only the effects granted, and limits of steps, memory and time (#871) — [GUEST.md](../docs/GUEST.md) |
| `capsule` | The day of a `/// @capsule` note, and whether it has come (#984) — [CAPSULE.md](../docs/CAPSULE.md) |
| `conf` | A configuration whose form is a record of the program, checked at `--check` and when it is read (#976) — [CONF.md](../docs/CONF.md) |
| `contract` | The form of data between teams: `contract.rows` gives the rows or stops where the data break it — [CONTRACT.md](../docs/CONTRACT.md) |
| `save` | A save that keeps a version: the check and the write are under a lock (#990) — [SAVE.md](../docs/SAVE.md) |
| `debate` | Two functions compute the same; when they do not agree the program stops and shows both, with the margin written in the code — [DEBATE.md](../docs/DEBATE.md) |
| `face` | An error as a user text and a repair text, found by the same code; uncoded stops are `E_RUN` (#993) — [FACE.md](../docs/FACE.md) |
| `know` | What `lyn try` knows of Lyn: `builtins`, `recipes`, `errors`, `aliases` and `card` — [TRY.md](../docs/TRY.md) |
| `lessons` | The broken programs, solutions and hints of `lyn learn` (#958) — [LEARN.md](../docs/LEARN.md) |
| `plan` | A trusted plan of typed slots; the action word is a literal, the reader of a document cannot act, and fill never adds or drops a step (#1064) — [PLAN.md](../docs/PLAN.md) |
| `qamade` | A test that writes a file with `lyn --aot` and runs it |
| `rehearse` | Recorders that stand in for effects in a watched copy, for `lyn rehearse` (#962) — [REHEARSE.md](../docs/REHEARSE.md) |
| `sabotage` | The calls that fail on purpose in a copy of a program, for `lyn qa --sabotage` — [SABOTAGE.md](../docs/SABOTAGE.md) |
| `schema` | JSON Schema: what fits comes out as `V` for one use, and what does not is an `Err` that says where (#817) — [VERIFY.md](../docs/VERIFY.md) |
| `approve` | Two keys for a dangerous operation: two identities, one a person, for that operation and those data, until a day — [TWO_KEYS.md](../docs/TWO_KEYS.md) |
| `shadow` | What the new version of `lyn shadow` calls: `hold` installs a seccomp allow list; the other functions record an effect and do not act — [SHADOW.md](../docs/SHADOW.md) |
| `confine` | An allow list of system calls, built here and given to the kernel: a watched copy may read and print, and may not write, send or start another process. `confine.watch` is that list for `lyn diff` (#946) — [WHATIF.md](../docs/WHATIF.md), [DIFF.md](../docs/DIFF.md) |
| `memory` | What an agent remembers, with where it came from and its mark, and a day when it expires — [REMEMBER.md](../docs/REMEMBER.md) |
| `prove` | A range, an index, `@pre` or `@post` from the text: `proved`, `failed`, or `checked at run time` (#697) |
| `source` | A program read from its text: functions, calls, where a value goes, and copies that are watched — [SOURCE.md](../docs/SOURCE.md) |
| `undo` | An action as steps that can be undone: the journal keeps what was there, and `lyn undo back` puts it back — [UNDO.md](../docs/UNDO.md) |
| `whatif` | What a watched copy of `lyn whatif` calls instead of `write_file` and `http_get` — [WHATIF.md](../docs/WHATIF.md) |
| `toolcall` | A tool call of a model runs only when the tool is allowed and its arguments fit their schema (#870) — [VERIFY.md](../docs/VERIFY.md) |
| `examples` | One example for each command of `tools/cmd`: `lyn help NAME` prints it, and `lyn qa` runs it (#1033) |
| `helpex` | The example of one command, read by `lyn help`. `tools/cmd/examples.lyn` is the document command, so help cannot import `examples` from its own folder (#950) |
| `verify` | Verifiers that are ready, for what comes from outside — [VERIFY.md](../docs/VERIFY.md) |
| `vote` | A value that N sources with their own names agree on; the difference when they do not — [VOTE.md](../docs/VOTE.md) |

## Build and archives

| Module | Role |
|--------|------|
| `deflate` | Makes gzip and DEFLATE: `deflate.gzip(at,n)`, `deflate.raw`, `deflate.gzip_text(s)`; `deflate.state()` to reuse one (#816) |
| `pack` | Opens tar (with gzip, bzip2, zstd, xz), zip and `.deb`; `pack.bytes(kind,at,n)` opens gzip or DEFLATE in memory |
| `proc` | Programs that keep running beside this one, started without a shell |
| `x86` | An assembler and a linker for x86-64 |

Language core → [`../src/lang/`](../src/lang/).  
Product law: [#530](https://github.com/tobbikz/Lyn/issues/530) — no Python/Rust product SSOT.

## A connection, a page, an answer (#710)

What may not come is a `Result`: `Ok` with it, or `Err` with the reason in words. Nobody has to ask for the reason apart, and nobody can take `-1` or `"0"` for an
answer: `--check` asks to open it.

| Function | `Ok` | `Err` |
|---|---|---|
| `net.dial(host,port,ms)` `net.listen(port)` `net.listen_on(addr,port)` `net.accept(fd)` | the connection | why there is none |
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
