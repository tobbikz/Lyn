# Build, test, search, debug

```bash
lyn build                        # for this system, by itself (--windows, --linux: for the other one): std/x86.lyn assembles and links; src/lyn.txt says what goes in
lyn install                      # to ~/.local, whole: lib/lyn and bin/lyn. Another place: lyn install /opt/lyn
lyn qa                           # every test under $LYN_ROOT/tests, in parallel
lyn qa -k 553 -t 5 -j 2 tests    # filter by path text, seconds per run, jobs
lyn grep [-ivwnclqhrEFo] PATTERN [PATH...]  
lyn debug app.lyn                # stop at the first statement
lyn debug app.lyn 42 util_fn     # stop at line 42 and on entry to util_fn; after -- the arguments of the program
```

It takes half a second and needs a Lyn that runs, of any version since 2026-12-22; the README says how to get the first one. The same sources give the same bytes.

## How a program runs

| Command | What happens |
|---|---|
| `lyn FILE [ARG...]`, `lyn --eval FILE` | each function becomes x86-64 machine code inside the process at its first call (`src/host/x86_64/jit.S`). No file on disk |
| `lyn --aot FILE -o OUT`, `lyn --alone FILE OUT` | one file with this binary and the program, its machine code included. It takes its own arguments and does not need `lyn` |

There is no interpreter. What cannot become machine code is an error. `lyn debug` and `lyn prof` run the same machine code; while they do, the
functions of only numbers use the usual form, so that every value can be seen.

A function of a module goes before one of the language with the same name, any of them, `print` too, but only in that module: the others go on with the one of the language,
and call it as `module.name`. Inside of `f/str_len`, `str_len` is itself; the one of the language is reached by a function of another module.

A function sees its parameters, its own variables and those of its module, not the ones of who called it: a name that is not there is `E311`.

## What `lyn --check` finds

`E300` a function that does not exist · `E303` a wrong number of arguments, built-ins too · `E304` `break` or `continue` outside of a loop ·
`E311` an effect (`/io`, `/fs`, `/net`) that a called function has and this one does not declare, or a name that nothing gives a value to.
`E305` a field, or a method, that a record does not have · `E306` a record made without one of its fields · `E307` a field given twice ·
`E308` a type or a record that nobody declares, or of a module that this one does not import. `Option` and `Result` are names of types until #709 and #710 say what they are ·
`E309` a field that gets a value of another type than the one it declares ·
`E310` a list or a map whose things are of another type than the function says that it takes, or gives (`L[S]` where there is `L[I]`), and another
record than the one that it takes, although it has the same fields.
`E313` a function that says that it gives something, and has a way through it that ends without it: what counts is a `^`, or what is last, also in each case of a
`?` or a `#` that is last. A loop gives nothing, unless it is `@true` without a `break`; a `#` needs a case for everything (`_`, or each one of an enum).
`E314` a function that is not `.f/`, used from another module · `E315` two functions, types, parameters or fields with the same name.
A whole number that is written where an `F` is declared is that `F`: `1`, `-3`, `2*3-1`, as an argument, in a field, in a list and as what a function gives, and
so it is beside an `F` in `+ - * /` and comparisons: `2*x+1`. Anything else of type `I` is refused there (`E309`, `E310`, `E318`; a comparison knows both): `to_float(n)`.
`1/2*x` is refused too, because `1/2` is 0: `1.0/2`. `E317` is a written number that no `F` is, over 2^53. What nobody knows before it runs is not said:
an `I` that gets to an `F` then (json, a function in a variable, a list with both) is made that `F` when it gets there.
It compiles the whole file, also a module without `main`.
While it runs, `E515` is `get` outside of a list: it does not give 0 any more.
Where the kind of record is not known before (json, what a closure gets, a list of different things), `E305` ends the run.

## Words

`and`, `or` and `not` work on booleans and stop as soon as they know; `break` and `continue` are for the nearest loop; `%x~xs{...}` goes over a list.
They are words only where they can be one, so a variable named `not` still works.

`str_len`, `str_slice` and `str_find` count bytes. `txt_len`, `txt_slice` and `txt_list` count letters: `str_len("ñandú")` is 7, `txt_len("ñandú")` is 5.

## Tests are `.lyn` files

Expectations are `//` comments; each test runs once:

| Comment | Meaning |
|---|---|
| `// expect: TEXT` | output, one per line; exit 0 |
| `// expect-err: TEXT` | output contains TEXT; exit is not 0 |
| `// expect-out: a\|b` | exit is not 0; line N starts with part N |
| `// env: K=V` | environment for the run |
| `// args: --flag` | run once as `lyn --flag FILE` |
| `// limit: 90` | it may take so many seconds (the others, 10, or `-t`) |

`tests/language` has the language, `tests/dogfood` what programs of ours found, `tests/cmd` the commands. Benchmarks: `lyn bench`.

## Errors

`lyn: E514: division by zero (in fn util.half) at util.lyn:3`, then one `called from`
line per active call.

Debugger commands: `s` step, `n` next, `c` continue, `b LINE|FN`, `l` locals,
`p NAME`, `t` calls, `q` quit. An empty line repeats the last one.

In the debugger `m` prints time, memory, disk and collector totals, and `w` prints what
each step cost. They include the network: bytes in and out and connections, also those of the process that does TLS.

## Measure

```bash
lyn prof app.lyn [ARGS]   # totals, then functions and lines by CPU time
lyn stat [-n 5] app.lyn   # in the process, build, and the built file: wall, cpu, peak memory, disk, faults
```

`LYN_OPT=0 lyn FILE` runs a program without the optimizer (`opt.S`, `recs.S`, and lists and texts that only one variable has): the code of `jit.S` as
`lyn debug` has it, and only the output of the program. It is to compare both, and to go on when the optimizer is wrong; loops take several times as long. It says
how code is made: a file of `--aot` and the image of a command have theirs already.

`lyn debug` and `lyn prof` use the code of `jit.S`, a line at a time, not that of the optimizer (`opt.S`): `lyn stat` measures what really runs.

`lyn prof` samples CPU time about every millisecond; calls and allocated bytes are exact.
`disk` is what reached the device; `files` also counts cached reads, pipes and the terminal.

## Memory

Programs collect garbage (`src/host/x86_64/gc.S`), after 4 MB of it or as much as what lives. `LYN_GC_STRESS=1 lyn qa`
collects on every allocation and poisons freed cells: run it after touching `jit.S`, `opt.S` or kits. What the collector never has to look at goes in the section `.bss.zz`.
`LYN_MEMO=0` turns off the memory of answers of the functions that call themselves: to measure without it.

## Scripts in Lyn, not Python

`src/host/x86_64/text.S` adds what scripts need: `str_find`, `str_count`, `str_replace`,
`str_split`, `str_join`, `str_trim`, `str_lower`, `str_upper`, `args`, `exit`,
`file_exists`, `list_dir`, and `proc_run(argv, stdin)`, which starts a program without a
shell and returns the TAINTED text `Tn|CODE|STDOUT`.

```bash
lyn script.lyn one two                              # args() is ["one","two"]
lyn tools/patch.lyn FILE OLD_FILE NEW_FILE [COUNT]  # exact, counted replacement
```

`push(list, value)` adds to the end of a list. `json_parse` reads all of JSON: escapes, nested
objects, arrays, decimals, `true`, `null`. `map_or(m, key, other)` reads a map, record or JSON
object with a default. `keys(m)` gives its names in order. `json_ok(text)` says whether all of a
text is JSON: `json_parse` of anything else is an empty value. Numbers keep every digit; a whole
number longer than 64 bits becomes a decimal one.

`std/proc.lyn` runs other programs without a shell: `proc.run(argv, env, input, ms)` gives how it
ended and what it wrote, `run_quiet` leaves its errors out, `run_to` writes to a file, `run_here`
shares this terminal, `start` keeps pipes open and `leave` lets it go on alone.

`std/net.lyn` opens TCP connections with a time limit and reads lines or exact pieces from them;
`std/http.lyn` asks one HTTP question on such a connection. `std/web.lyn` does both for an
address, `https://` too: `web.fetch("GET", url, [], "", 20000)` gives the status and the body.
`web.save(url, path, 60000)` brings a file: it follows redirections and uses the proxy of the system.

`std/hash.lyn` has SHA-256, 384 and 512, SHA-1, MD5, HMAC, PBKDF2 and base64; `std/scram.lyn` signs in
with SCRAM. `std/tls.lyn` is a TLS client, 1.3 and 1.2 (ChaCha20-Poly1305 or
AES-GCM of 128 or 256 bits, with X25519, P-256 or P-384), over
`std/big.lyn` (keys and signatures) and `std/x509.lyn` (certificates). The slow steps are ours, in
`src/host/x86_64/crypt.S`. **It has had no outside review.** It is only the client side.
A second connection to the same server goes on from the first one (TLS 1.3, `psk_dhe_ke`): new keys, and no certificates nor signatures; from 17 to 5 ms with a
local server. A ticket is used once and for an hour at most, only by who asks with the same name, mode and files, and it is in memory that the connections of the
process share, so that memory has a secret that could open a new connection, never the ones there were. Sessions of 1.2 are not resumed, and none on Windows, where connections
share no memory.
Revoked certificates are refused when there is a list of them (PEM `X509 CRL`), in the file `ca` or in the one
that `SSL_CRL_FILE` names; then each authority of the chain must have one, signed and in date. They are refused too when the server brings an answer of its
authority that says so (OCSP stapling), and when the certificate says that it always brings one and there is no good one. Without any of that a revoked certificate
is accepted until it expires, as `curl` and `psql` do. Nobody goes to the network for lists, nor for OCSP.

`std/pqc.lyn` has the ciphers that a quantum computer would not break: ML-KEM-1024 (`kem_keys`, `kem_lock`, `kem_open`), ML-DSA-87
(`dsa_keys`, `dsa_sign`, `dsa_ok`) and SLH-DSA-SHA2-128s (`slh_keys`, `slh_sign`, `slh_ok`), and SHA-3. It gives the same bytes as OpenSSL
3.6.5; it has had no outside review either. The `pqc_` functions use it by `tools/pqc_tool.lyn`, with the keys in `/tmp/lyn_pqc_<user>`, that only this
user can open. `http_get` uses `tools/fetch.lyn`. Neither `openssl` nor `curl` is started any more.

`std/pattern.lyn` looks for patterns: `p := pattern.make("er+or|fail(ed)?", "")`, `pattern.find(p, s, 0)` gives where,
`pattern.has(p, s)`, `pattern.swap(p, s, "new")`. No pattern can make it wait for ever.

`std/pack.lyn` opens tar (also gzip, bzip2, zstd and xz), zip and `.deb`: `pack.open("a.tgz", "folder", [], 0)` gives `""` or what is
wrong. No name can leave the folder. `lyn unpack` does it from a terminal. `mem_unpack` and `mem_msgpack` are the same for memory.

`list_sort(xs, 0)` sorts by bytes and `list_sort(xs, 1)` by number; equal ones keep their order.
`str_code(s, i)` is the letter at byte `i` times 8, plus how many bytes it takes: divide by 8.

`read_file` reads to the end, also what says no size (`/proc`, pipes). A file that is not there ends the program. `sys.own_tmp("name")` is a folder for temporary files that only this user can open.

`mem_rows(job)` turns the rows of a database that are in memory into JSON in one step: see `src/host/x86_64/crypt.S`.

`sin cos tan asin acos atan atan2 exp ln pow sqrt floor ceil` are ours (`src/host/x86_64/mathf.S`); no libm. Against the exact value, 20,000 of each:
within 0.75 units of the last place, and 0.89 for `atan`, 0.96 for `atan2` and 1.73 for `tan`. Without FMA they use the x87 unit, slower.

`fma(a, b, c)` is `a*b + c` rounded once, and `a*b + c` is still rounded twice: a program that wants the first one says so. The digits are the same in any
processor: the ones without that instruction do it with whole numbers, some thirty times slower. Against the instruction, 100 million of each kind of number: the same bits.

## A program in one file

A first line that starts with `#!` is ignored, so a `.lyn` file can be run by its name:

```lyn
#!/usr/bin/env lyn
m/hello
f/main()>U/io{print("hello")}
```

`chmod +x hello.lyn`, then `./hello.lyn`.

## Commands written in Lyn

`lyn help` lists them: `as build install cat ls cp mv rm mkdir touch head tail wc sort uniq find tree du tee cmp
pwd which env sleep date echo printf seq basename dirname sh stty tput clear seed gui unpack bench`. Each is one file in `tools/cmd`; a new
command is a new file, and `lyn NAME` runs it. An option they do not know is an error, never ignored. `std/sys.lyn` is the only one that knows the system.

```bash
lyn cat > notes.txt <<'EOF'
any text, $as 'it' is
EOF
lyn find src -name '*.lyn' | lyn wc -l
```

They go through big files in assembly (`src/host/x86_64/scan.S`, `grep.S`, `sort.S`), 256 KB at a time: `io_count`, `io_lines`,
`io_last`, `io_number`, `io_uniq`, `io_cmp`, `io_grep`, `io_sort` and `io_walk` are for any program. With 40 MB they are faster than
those of GNU (`wc` 14 times, `sort` 3.7, `grep` 2 to 7); `wc -l`, `du`, `cat` and `grep -r` are about equal. With small files the
start decides: `ls`, `sort` and `find` are faster than those of GNU (0.78 to 0.96 of their time); `echo`, `cat`, `grep`, `wc` and `head` are slower (1.04 to 1.10). A command is started with only what it uses of its modules
(`src/front/x86_64/prune.S`) and already read: `lyn --images`, that the build calls, leaves one file for each in `target/debug/lyn.images`
(`src/front/x86_64/image.S`). When the binary, the command or a module of it changed, its text is read as before. `LYN_IMAGES=why` says why
an image was not used. They start without `--check`: `tests/cmd/bulk.lyn` checks them all. `sort` goes by bytes, as with `LC_ALL=C`.

`lyn sh` is a shell: pipes, `&&`, `for`, `while`, `case`, functions, `<<`, `$((..))`, its files as `#!`. 82 texts give the same as `dash`.
On Windows it is what `sh` and `/bin/sh` are, for programs of Lyn, and the other commands are `/usr/bin/NAME` there. A program made with `--aot`
has them when a Lyn started it.

`rm -r` refuses `/`, the current folder and any folder above it, and never follows links.

## Calling the system from Lyn

`src/host/x86_64/ffi.S`: `ffi_call(ffi_sym(0, "getpid"), [])` calls any function of the C
library with integers, texts and decimals; `ffi_mem`, `ffi_get`, `ffi_put` work on raw memory.
Calls are made from the machine code too, and the place of each function is remembered.

`tests/dogfood/only_lyn.lyn` fails when a file in another language appears or grows, shell
included, or when our assembly starts one more foreign program. Its lists are debt: they only shrink.
