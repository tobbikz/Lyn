# Lyn

![A pond of Lyn turtles](docs/art/banner.svg)

![The same pond, as a GIF](docs/art/banner.gif)

![The Lyn turtle](docs/art/turtle.svg) ![The Lyn shell](docs/art/shell.svg)

The banner is a pond. Six turtles swim, and the reeds and the lily pads stay still. The GIF frames were joined with:

```bash
ffmpeg -framerate 10 -i f%03d.png -vf "split[s0][s1];[s0]palettegen=max_colors=16[p];[s1][p]paletteuse" docs/art/banner.gif
```

The palette, and nothing else in these drawings: shell dark `#2F6B4F`, shell mid `#4A8C62`, shell light `#7FA86A`, skin `#B0C68A`, cream `#E8DCBA`, eye `#161816`, paper `#F6F1E7`. The sources are `docs/art/turtle.svg`, `docs/art/shell.svg`, `docs/art/banner.svg` and `docs/art/palette.svg`.

Lyn is a small language where every function becomes machine code at its first call. Effects, contracts, records, enums, closures and three epistemic marks — **Verified**, **Inferred** and **Tainted** — are part of the language. What comes from outside is marked by itself, and `--check` does not let it reach a path, SQL, a command or a page until a verifier says so ([how, and what it does not see](docs/MARKS.md)).

**What works today.** `lyn file.lyn` runs, `lyn --check file.lyn` type-checks and checks effects, `lyn --fmt file.lyn` normalizes spacing, and `lyn --aot file.lyn -o bin` builds a standalone binary. The standard library is in `std/`; `lyn qa` runs the test suite. The [syntax reference](docs/SYNTAX.md) has a tested example of every form.

**Core.** `lyn file.lyn`, `lyn --check`, and `lyn --aot` are the core: a program runs, the marks are checked, and `--aot` writes one binary. **Experimental.** The GUI, `lyn harness`, the pack kernels, and the benchmark table are there, and they are not the first minute. Early and experimental — not for production.

**Limits.** x86_64 only (Linux and Windows); macOS waits for the runtime port. A text ends at its first NUL byte. `recursion_limit_get()` is 1,024; a call of `down(2045)` printed `0`, and `down(2046)` ended with `E506: recursion limit`. Anything from outside stays tainted until a verifier lets it through.

**What a release does not break.** There is no such promise yet.

**Try it.** From a clone, with a Lyn already installed:

```bash
git clone https://github.com/tobbikz/Lyn.git && cd Lyn
lyn build
target/debug/lyn examples/hello.lyn    # → hello from lyn
target/debug/lyn --check examples/hello.lyn
```

![A terminal demo of real lyn commands](docs/art/check.gif)

`docs/art/check.gif` types these commands. The lines under them are what `target/debug/lyn` printed, from the repository root. `--check` does not run a contract or a fuel limit: `examples/pre_fail.lyn` and `examples/fuel_fail.lyn` both printed `check ok`, and the run then failed.

```bash
target/debug/lyn examples/hello.lyn
# hello from lyn
target/debug/lyn --check examples/hello.lyn
# check ok
target/debug/lyn examples/show.lyn
# 100
# 50
# 3
# Some(0)
# Some(1)
# 9
target/debug/lyn --check examples/pre_fail.lyn
# check ok
target/debug/lyn examples/pre_fail.lyn
# lyn: E503: precondition failed in cap (in fn pre_fail.cap) at examples/pre_fail.lyn:2
#   called from pre_fail.main at examples/pre_fail.lyn:3
target/debug/lyn examples/fuel_fail.lyn
# lyn: E504: fuel exhausted (in fn fuel_fail.spin) at examples/fuel_fail.lyn:2
#   called from fuel_fail.main at examples/fuel_fail.lyn:3
target/debug/lyn --check examples/tainted_path.lyn
# lyn: E340: `read_file` takes a path, ...
target/debug/lyn examples/first_minute.lyn
# /tmp/notes
# ok
target/debug/lyn examples/marks.lyn
# /tmp/report-7
# a path has no slash here
target/debug/lyn harness examples/harness_ping.json
# {"li":1,"k":"w.ping","c":1,"r":"U","b":"-","f":"a"}
printf '# hello\n' | target/debug/lyn harness -
# E540: prose/markdown is not wire
target/debug/lyn --aot examples/hello.lyn -o /tmp/hello_lyn
# aot examples/hello.lyn → /tmp/hello_lyn (one file: its code and our runtime, no cc)
/tmp/hello_lyn
# hello from lyn
```

`/tmp/hello_lyn` was 610528 bytes. The GIF is drawn from that output, in the palette above. It is not a screen capture. The frames were written as PNG and joined with:

```bash
ffmpeg -framerate 12 -i f%03d.png -vf "split[s0][s1];[s0]palettegen=max_colors=16[p];[s1][p]paletteuse" docs/art/check.gif
```

A value from outside, the check that refuses it, the verifier, and a binary. `examples/tainted_path.lyn` passes `infer` to `read_file`. From the repository root, with the binary of `main` 5ea408a:

```text
lyn: E340: `read_file` takes a path, and here it gets what `infer` guesses in tainted_path.main at examples/tainted_path.lyn:3: a function that looks at it first, and whose head says >V[S,path], can let it in (in fn tainted_path.main) at examples/tainted_path.lyn:4
```

The line is 4. The mark is the text `infer` guessed. It failed because `read_file` takes a path. The fix is a function that looks at the text and whose head says `>V[S,path]`, as `as_path` does in `examples/first_minute.lyn`. That program printed `/tmp/notes` and `ok`. `lyn --aot examples/first_minute.lyn -o /tmp/first_minute` wrote a binary of 628112 bytes, and the binary printed the same two lines.

No Lyn yet? [Install](#install-easy) first. Domains and what is still open are in [docs/ROADMAP.md](docs/ROADMAP.md). What `--check`, a run and `--aot` keep is in [docs/PROFILES.md](docs/PROFILES.md).

---

## Install (easy)

Linux and Windows x86_64 (see below). Lyn builds itself: its own assembler and linker (`std/x86.lyn`), its own C library. No `cc`, `as`, `ld` or libc.

On a computer without a Lyn, get `lyn-linux-x86_64` from the [last release](https://github.com/tobbikz/Lyn/releases) and run it. It needs no
other program, not even a shell.

The current release is `v1.0.0`. Its file `lyn-linux-x86_64` is 6314307 bytes. The release page does not print a hash. The SHA-256 of that downloaded file is `940e2844b6640f7bbbc9b03b1e614ae72804e0d8abda6418bd4017d78d5db606`. Check it with:

```bash
sha256sum lyn-linux-x86_64
```

```bash
chmod +x lyn-linux-x86_64
./lyn-linux-x86_64               # makes Lyn from its text, looks that it is the same byte by byte, installs it in ~/.local
export PATH="$HOME/.local/bin:$PATH"
lyn --version
```

That one file is a program in Lyn with Lyn and its text inside (`tools/first.lyn`). `--check` only makes it and looks; a PREFIX installs it
somewhere else. When what the text makes is not what the file brings, it says so and installs nothing.

To work on Lyn, with a Lyn installed:

```bash
git clone https://github.com/tobbikz/Lyn.git && cd Lyn
lyn build                        # target/debug/lyn, in half a second
target/debug/lyn install         # ~/.local/lib/lyn and ~/.local/bin/lyn
target/debug/lyn seed            # target/lyn-linux-x86_64: the file of a release
```

`lyn install /opt/lyn` puts it somewhere else. macOS waits for the runtime port: there is nothing to install there yet.

**Windows.** `lyn build --windows` makes `target/lyn.exe`, one file of 470 KB that needs nothing; there `lyn build` makes itself. The sentence that the bytes are the same as from Linux was not checked again here: this change did not compare a Linux build and a Windows build of one commit, byte by byte. The only run the page cites is Wine on 2026-12-23, 163 of 164, and that run counted tests. It
runs programs, `lyn qa`, the commands, `--aot` (a `.exe` of its own), other programs, the network and TLS with the certificates that Windows trusts, windows on the screen
(`std/w32.lyn`), terminals (`proc.start_terminal`), a `fork` that lives beside who made it, `lyn seed`, `lyn install` and `lyn as`. `lyn as --windows` on this Linux binary wrote a file and exited 0. A run of `lyn as` on Windows itself was not repeated here. `sh` is `lyn sh`: nothing else has to be
there. What it asks of the system is in one file, `src/host/x86_64/core/win.S`, by the DLLs that every Windows has. `C:\Users\me` is `/c/Users/me` too.
Tried with Wine on 2026-12-23: 163 of the 164 runs that `lyn qa` had then pass; the other one needs links to folders, that Wine does not make, and passes on Windows. Not there yet: images of the commands (each one
is read when it starts, some 12 ms), and sessions of TLS that are kept from one process to another.

---

## Compile & run

There is one way to run: each function becomes machine code at its first call. There is no interpreter and no virtual machine.

| Mode | Command | Plain | Tech |
|------|---------|-------|------|
| **run** | `lyn file.lyn [ARG...]` | Just run | Machine code made in the process (`jit.S`), no file on disk |
| **check** | `lyn --check file.lyn` | “Does this type-check?” — no run | Type / effect check only |
| **fmt** | `lyn --fmt file.lyn` | Put the spaces in order | Only spaces change; comments stay; Lyn reads the result again before it prints it |
| **AOT** | `lyn --aot in.lyn -o bin` | Build a real binary ahead of time | This binary and the program, already machine code, in one file of about 530 KB that needs nothing |
| **as** | `lyn as -o out a.S b.S` | Assemble and link | x86-64, AT&T syntax. `--windows` writes a Windows file; on this Linux binary that flag exited 0. A run of `lyn as` on Windows itself was not repeated here. `-g` writes the names of the functions (`.symtab`, locals first); `lyn build -g` makes Lyn itself so, for gdb and perf. |
| **harness** | `lyn harness FILE` | Talk to peers / agents on the wire | One `lyn_intent` line. `examples/harness_ping.json` is the smallest example. A line that begins with `#` ends with `E540: prose/markdown is not wire`. |
| **hot-patch** | `lyn --hot-patch base patch` | “What would this patch change?” — no run | Checks that each function keeps the type it gives (`L[I]` stays `L[I]`). It does not reject a patch that adds an effect, or one that changes a parameter from `S` to `Tn[S]`. Both of those printed `hot-patch ok`. |

```bash
lyn examples/hello.lyn
lyn --check examples/hello.lyn
lyn --aot examples/hello.lyn -o /tmp/hi && /tmp/hi
```

```mermaid
flowchart TB
  FE[src/front fe.S] --> Bin[lyn]
  Host[src/host] --> Bin
  Bin --> Run[machine code in the process]
  Bin --> AOT["--aot: one file"]
```

---

## Syntax

**One surface.** Soft keywords take `/` (`m/`, `f/`, `.f/`); one top-level item per line. Humans and agents write the same `.lyn`.

| Role | Form | Notes |
|------|------|--------|
| module | `m/hello` | |
| import | `i/sys` | beside the file, then `std/`, then `src/lang/` |
| fn / pub fn | `f/main()` · `.f/pane(…)` | `.f/` can be called from another module |
| return type | `>S` / `>U` | types: `U I S F B Q` |
| effects | `/io` · `/io,fs` | |
| contracts | `@pre{e}@post{e}@fuel{N}` | `ret` is the returned value in `@post` |
| bind / assign | `n:=0` · `n=1` | |
| if / else | `?cond{t}:{f}` | |
| while | `@cond{…}` | |
| for | `%n~xs{…}` | |
| match | `#e{pat>{…}}` | |
| return | `^expr` | |
| record | `r/Point{x:I y:I}` | make `Point{x:2 y:3}`, read `p.x` |
| enum | `e/Shape{Dot Pt(I)}` | make `Pt(3)`, open with `#` |
| Option | `Some(v)` · `None` | type `Option[T]`; open with `#`, `?` or `or_else` |
| Result | `Ok(v)` · `Err(e)` | type `Result[T,E]`; open with `#`, `?` or `or_else` |
| closure | `\|x\|x+1` · `\|a,b\|{…}` | a value; call it as `g(value)` |
| List / Map / Tensor | `L[I]` · `M[S,I]` · `Ten[F]` | |
| Epistemic | `V[T]` · `Inf[T]` · `Tn[T]` | Verified / Inferred / Tainted. `V[S,path]` is verified for one use |

The complete reference, with one tested example for every form above, is [docs/SYNTAX.md](docs/SYNTAX.md).

```lyn
m/hello
f/main()>U/io{print("hello from lyn")}
```

```lyn
m/control
f/main()>U/io{n:=0@n<3{n=(n+1)}?n==3{print("looped")}:{print("fail")}}
```

```lyn
.f/pane(p:I)>S{#p{0>"Explorer"1>"Structure"_>"Pane"}}
```

---

## Layout

| Path | Role |
|------|------|
| `src/front/` | Frontend — lex → parse → check (`fe.S`) |
| `src/host/x86_64/jit.S` | Machine code from the parsed program |
| `src/host/x86_64/core/` | Our C library: system calls, memory, heap, text, numbers, time |
| `src/host/` | `lyn` entry (`native.S`), debugger, tests, collector, kits, … |
| `src/lang/` | `.lyn` policy / kit wrappers over HostCall |
| `std/` | Library in Lyn: TLS, network, archives, the assembler (`x86.lyn`), … |
| `tools/cmd/` | One file for each `lyn NAME` |

`lyn new NAME` makes a project, whole or not at all, and writes nothing if `NAME` is already there: `README.md`, `main.lyn` (it only starts and calls `greet.hello`),
`src/greet.lyn` (one module for each concern), `tests/greet.lyn` (one `.lyn` for each test, `lyn qa tests` runs them) and `tools/hello.lyn` (one file for each
command). `i/greet` finds `src/greet.lyn` from any file of the project: the project is the nearest folder up with a `main.lyn`. `lyn guide projects` says why.

`lyn code FILE NAME` prints the machine code of one function, 16 bytes a row, and the Lyn file and line where the code of each line begins; `NAME` may be
`module.name` when more modules have it. It prints bytes, not the names of the instructions.

```mermaid
flowchart TB
  FE[src/front] --> Host[src/host]
  Lang[src/lang .lyn] --> Host
  Std[std] --> FE
```

---

## What ships

| Pillar | Reality |
|--------|---------|
| **Language** | `.lyn` → parse → check → machine code. `wrapping_add`, `wrapping_sub` and `wrapping_mul` wrap; `+` still gives `E513` |
| **Law** | Effects · `@pre/@post/@fuel` · E### · epistemic lattice |
| **Wire** | `lyn harness` INTENT · prose → **E540** · fleets |
| **Runtime** | Asm FE (`src/front` · `src/host`) — **no** Rust under `crates/` (**F-ASM-99**). Memory is collected: [docs/MEMORY.md](docs/MEMORY.md) |
| **Network** | TCP, framing, TLS, HTTP in `std/`. The kernel keeps the drivers: [docs/NETWORK.md](docs/NETWORK.md) |
| **Lower** | `lyn file` in the process · `--aot` one file · what cannot be compiled is an error, never a slower way |

---

## What a clone can run

These commands run from a clone of `tobbikz/Lyn`. They do not read `$LYN_VAULT`.

```bash
git clone https://github.com/tobbikz/Lyn.git && cd Lyn
lyn build
target/debug/lyn examples/hello.lyn
target/debug/lyn --check examples/hello.lyn
target/debug/lyn qa
target/debug/lyn bench
```

`lyn bench` prints the times of the machine that runs it. The table below is the measurement of 2026-12-23, not a new run of this commit.

## Not in this repository

The commands under `$LYN_VAULT` are not in this repository. A clone cannot run them. #692 is that gap.

```bash
"$LYN_VAULT/scripts/show_30s.sh"
"$LYN_VAULT/scripts/f_lang_10_compile_lean.sh"
"$LYN_VAULT/scripts/f_lang_10b_compile_lean.sh"
"$LYN_VAULT/scripts/f_asm_99_smoke.sh"
"$LYN" "$LYN_VAULT/corpus/autodiff_ten.lyn"          # → 2
"$LYN_VAULT/scripts/f_ml_03e_smoke.sh"
"$LYN_VAULT/scripts/f_tl_01_fmt_smoke.sh"
"$LYN_VAULT/scripts/f_lang_local_closed.sh"         # PQC+QPU local; HW/HSM → #459/#460
"$LYN_VAULT/scripts/f_lang_11_aot_assert_smoke.sh"
```

---

## Performance

![Milliseconds of Lyn, C, and Rust, from the table below](docs/art/speed.svg)

![The same table, with the bars growing](docs/art/speed.gif)

The picture is a table. Each row is a program. The columns are Lyn with `LYN_MEMO=0`, C `-O3`, and the Rust column. The number and the bar under it belong to that language. The bars use one scale, so a shorter bar is a faster run. The GIF shows the first eight rows of that table. The frames were joined with:

```bash
ffmpeg -framerate 8 -i f%03d.png -vf "split[s0][s1];[s0]palettegen=max_colors=16[p];[s1][p]paletteuse" docs/art/speed.gif
```

A clone can run `lyn bench` on the programs in `tests/bench`. The headline column is Lyn with `LYN_MEMO=0`, so the comparison is the same work. The last column is the same programs with memoization on. A row marked "early exit" skips work that C and Rust still do. A row marked "memo changes the time" is slower when that memory is off. The ratio columns are with `LYN_MEMO=0`. The numbers are the ones measured on 2026-12-23. The method, the compiler versions, and the pack table are in [docs/BENCHMARKS.md](docs/BENCHMARKS.md).

| Program | Lyn, `LYN_MEMO=0` | C `-O3` | Rust | C, native | Rust, native | Lyn / C | Lyn / Rust | Lyn / the best native | Lyn, memo on |
|---|---|---|---|---|---|---|---|---|---|
| 100 million `x * 0.5 + 1.25` — early exit | 0.8 ms | 183.8 ms | 177.9 ms | 125.5 ms | 178.2 ms | 0.00 | 0.00 | 0.01 | 0.8 ms |
| `fib(38)`: recursion — early exit | 1.0 ms | 64.8 ms | 119.5 ms | 62.4 ms | 119.3 ms | 0.02 | 0.01 | 0.02 | 0.9 ms |
| count pairs `i < j`, 20,000 x 10,000 — early exit | 1.1 ms | 68.0 ms | 43.6 ms | 25.6 ms | 23.4 ms | 0.02 | 0.03 | 0.05 | 1.1 ms |
| `ack(2, 300)`, 400 times: recursion — early exit | 1.3 ms | 30.3 ms | 1.5 ms | 30.3 ms | 1.4 ms | 0.04 | 0.87 | 0.93 | 1.4 ms |
| random numbers (multiply, add, 31 bits) | 9.5 ms | 129.2 ms | 64.1 ms | 129.3 ms | 27.9 ms | 0.07 | 0.15 | 0.34 | 9.5 ms |
| build a text of 400,000 letters, two at a time, 20 times | 1.1 ms | 10.1 ms | 3.8 ms | 9.6 ms | 3.9 ms | 0.11 | 0.29 | 0.28 | 1.1 ms |
| go over a list of 100,000 records, 300 times | 9.0 ms | 49.6 ms | 41.5 ms | 48.0 ms | 37.7 ms | 0.18 | 0.22 | 0.24 | 9.0 ms |
| primes by division | 28.5 ms | 97.1 ms | 63.7 ms | 98.4 ms | 65.1 ms | 0.29 | 0.45 | 0.44 | 28.5 ms |
| 200 million `s + (i + i - i / 7)` | 44.9 ms | 137.7 ms | 127.3 ms | 137.5 ms | 93.9 ms | 0.33 | 0.35 | 0.48 | 44.9 ms |
| add what is between two numbers, less one for the others: 20,000, 1,000 times | 5.5 ms | 13.8 ms | 54.8 ms | 13.8 ms | 6.0 ms | 0.40 | 0.10 | 0.92 | 5.5 ms |
| `tak`: recursion — memo changes the time | 21.6 ms | 53.1 ms | 84.0 ms | 53.0 ms | 83.7 ms | 0.41 | 0.26 | 0.41 | 3.3 ms |
| add a list of lists, 300 x 300, 2,000 times | 13.9 ms | 33.6 ms | 63.4 ms | 20.6 ms | 68.1 ms | 0.41 | 0.22 | 0.67 | 13.9 ms |
| biggest of a list, and a list of the even ones, 1,000 times | 8.7 ms | 21.0 ms | 13.4 ms | 13.6 ms | 10.7 ms | 0.41 | 0.65 | 0.81 | 8.7 ms |
| the same record with `fma` | 7.4 ms | 16.0 ms | 28.1 ms | 8.6 ms | 7.8 ms | 0.46 | 0.26 | 0.95 | 7.4 ms |
| go over a list of 1 million, 50 times | 9.6 ms | 20.3 ms | 19.7 ms | 18.7 ms | 19.0 ms | 0.47 | 0.49 | 0.51 | 9.6 ms |
| each record of a list with each other one, 2,000 x 2,000 | 2.1 ms | 4.4 ms | 4.7 ms | 2.4 ms | 3.5 ms | 0.48 | 0.45 | 0.88 | 2.1 ms |
| product of two lists of 10,000 numbers, 5,000 times | 9.1 ms | 19.0 ms | 24.2 ms | 10.5 ms | 10.8 ms | 0.48 | 0.38 | 0.87 | 9.1 ms |
| go over a list of 100,000 Floats and add them, 500 times | 18.1 ms | 32.8 ms | 33.0 ms | 32.8 ms | 33.2 ms | 0.55 | 0.55 | 0.55 | 18.1 ms |
| where is a number in a list of 20,000, 2,000 times | 7.6 ms | 13.2 ms | 13.3 ms | 13.1 ms | 13.3 ms | 0.58 | 0.57 | 0.58 | 7.6 ms |
| build a list of 200,000, 20 times | 2.1 ms | 3.6 ms | 4.7 ms | 3.1 ms | 4.5 ms | 0.58 | 0.45 | 0.68 | 2.1 ms |
| cut a text at its commas, and compare the pieces | 6.4 ms | 10.8 ms | 11.7 ms | 11.3 ms | 11.7 ms | 0.59 | 0.55 | 0.57 | 6.4 ms |
| Mandelbrot, 500 x 500 | 22.1 ms | 37.0 ms | 38.5 ms | 36.0 ms | 38.8 ms | 0.60 | 0.57 | 0.61 | 22.1 ms |
| sum of the numbers up to 1,000 million — early exit | 0.6 ms | 1.0 ms | 1.2 ms | 1.0 ms | 1.2 ms | 0.60 | 0.50 | 0.60 | 0.6 ms |
| count words in a map of 3,000 names, 900,000 times | 11.9 ms | 19.0 ms | 14.0 ms | 19.0 ms | 14.6 ms | 0.63 | 0.85 | 0.82 | 11.9 ms |
| greatest common divisors | 65.0 ms | 102.7 ms | 84.6 ms | 105.0 ms | 84.2 ms | 0.63 | 0.77 | 0.77 | 65.0 ms |
| letters of a text of 737,000, 100 times | 24.6 ms | 38.8 ms | 45.5 ms | 40.0 ms | 53.5 ms | 0.63 | 0.54 | 0.61 | 24.6 ms |
| a list where each number is the sum of those before it, 20,000, 1,000 times | 6.0 ms | 9.4 ms | 17.4 ms | 9.5 ms | 17.5 ms | 0.64 | 0.34 | 0.63 | 6.0 ms |
| Collatz: steps of each number | 135.0 ms | 209.3 ms | 158.8 ms | 206.1 ms | 154.1 ms | 0.65 | 0.85 | 0.88 | 135.0 ms |
| pi as a sum of fractions | 39.3 ms | 59.7 ms | 57.3 ms | 57.6 ms | 56.3 ms | 0.66 | 0.69 | 0.70 | 39.3 ms |
| a tree of calls, each one with another question — memo changes the time | 16.0 ms | 22.9 ms | 37.0 ms | 22.7 ms | 33.2 ms | 0.70 | 0.43 | 0.70 | 1.9 ms |
| make a list of 100,000 records and add them, 20 times | 4.2 ms | 5.6 ms | 8.4 ms | 5.0 ms | 7.5 ms | 0.75 | 0.50 | 0.84 | 4.2 ms |
| eight queens — memo changes the time | 1.3 ms | 1.7 ms | 1.7 ms | 1.7 ms | 1.7 ms | 0.76 | 0.76 | 0.76 | 1.1 ms |
| sum of the digits of 5 million numbers | 20.2 ms | 23.5 ms | 27.3 ms | 23.8 ms | 26.3 ms | 0.86 | 0.74 | 0.85 | 20.2 ms |
| 30 million `x * (1 - x) * 3.9` | 82.3 ms | 85.2 ms | 85.3 ms | 85.0 ms | 85.2 ms | 0.97 | 0.96 | 0.97 | 82.3 ms |
| a record that gets another one, 5 million times | 10.2 ms | 10.4 ms | 12.8 ms | 8.6 ms | 10.6 ms | 0.98 | 0.80 | 1.19 | 10.2 ms |

The pack kernels are not in this table. They are hand-written asm outside this repository, and they say nothing about programs in Lyn. The Top-10 pack table is in [docs/BENCHMARKS.md](docs/BENCHMARKS.md), under the heading that says it is not in this repository.

---

## Agents

Same language as humans — one `.lyn` surface. Peers speak **wire**, not chat.

| Do | Don’t |
|----|--------|
| Author / edit `.lyn` + `lyn_ir` | Invent a second “agent dialect” or revive verbose/spaced |
| Control peers with `lyn harness` / INTENT / outbox | Treat Markdown or prose as protocol (→ **E540**) |
| Put app logic in `.lyn`; primitives in asm HostCall | Grow Rust (or other) product surfaces under `crates/` |
| Check what comes from outside before it gets to SQL, a command or a path | Trust unsealed foreign power as verified |

### No product shortcuts (harness law)

**Product SSOT is `.lyn`.** HostCall / `.S` are for primitives. Foreign power is **TAINTED** kits only.

| Allowed | Forbidden |
|---------|-----------|
| OS/FFI shim marked TAINTED; `.lyn` remains the API | Shipping Lattice/Zap/**product engines** as Python/Node/Rust *SSOT* “to move faster” |
| Thin native **window shell** (e.g. OS webview) while UI logic is Lyn | Growing Studio/DB logic in that shell as the real codebase |
| Track gaps with issues | “We’ll rewrite to Lyn later” without an issue |

Filed: [#530](https://github.com/tobbikz/Lyn/issues/530). Desktop GUI toolkit (P0): [#531](https://github.com/tobbikz/Lyn/issues/531). Banners in `kits.S`.

**TUI bar:** `std/tui.lyn` is the terminal library. The Lyn check and the Ratatui 0.30 screen comparison are in [`docs/TUI.md`](docs/TUI.md).

**GUI own-UI bar:** products paint every pixel on `gui.canvas` (`std/ui.lyn` kit); the host keeps hover/focus/scroll/edit state. Window, letters and pixels are Lyn too: no GTK, cairo or other library. Linux and Windows; macOS waits for the runtime port. Runnable example: `lyn examples/studio.lyn`. Bar + toolchain findings: [`docs/GUI_BAR.md`](docs/GUI_BAR.md).

---

## Contributions

**There is one way to run.** A function that cannot become machine code is an error with a number, not a slower way. A new piece of the language goes in `jit.S`.

| Do | Don’t |
|----|--------|
| Write it in `.lyn`; what needs a system call or speed, in assembly | Link, load, vendor or download the library of someone else |
| Ship each change with a test under `tests/` and a measure before and after | Bring back an interpreter “to compare” |
| Check what comes from outside before it gets to SQL, a command or a path | Claim support without a test |

---

Copyright © 2026 [Tomy G. Berrios](https://github.com/tobbikz). MIT — see [LICENSE](LICENSE).
