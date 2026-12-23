# Lyn

**The cognitive OS of the digital world** — one shared physics for programs, peers, fleets, and hosts.

Humans and agents author the same `.lyn`. Effects, contracts, and INTENT are native. Foreign power enters through kits and stays **TAINTED** until `verify_gate`. Peer wire is `lyn_ir` / INTENT — **not Markdown** (prose → **E540**).

```lyn
m/hello
f/greet(n:S)>S{^str_concat("hi ",n)}
f/main()>U/io{print(greet("lyn"))}
```

```bash
lyn corpus/hello.lyn    # → hello from lyn
```

---

## North star

Lyn is not a framework you “pick.” Nobody picks TCP every morning: the world runs *on* it. Same bar here — leave optionality until serious software is written and operated **on** Lyn.

**%** = product depth toward that bar (evidence / corpus / kits under law). Inventory filed ≠ 100%. A domain **door** (TAINTED kit + security note) ≈ **20%**; deepen is the rest.

| Layer | Means | % |
|-------|--------|---|
| **Universal default** | Models, IDEs, robots, clouds, orgs speak Lyn first; bridges fade — Lyn replaces dual stacks | **35%** |
| **Certainty economy** | Skills, contracts, reputation trade in Lyn manifests | **100%** |
| **One shared physics** | Same effects / `@fuel` / epistemic law — script → fleets → worlds | **100%** |
| **Indistinguishable authors** | Human, agent, AGI sign the same object (`lyn_ir` + INTENT) | **100%** |

### Domains — pick up work here

**%** = depth toward a usable vertical (not “language core done”). A **door** (TAINTED kit + security note) ≈ **20%**; deepen is corpus, APIs, and real workloads. Anyone (or you) can own a row.

#### Supported (core closed — ship / dogfood)

| Domain | What works today | Still open (optional deepen) |
|--------|------------------|------------------------------|
| **Language / systems** | Parse · check · effects · every function as machine code (`jit.S`) · own C library, assembler and linker · `fmt --compact` | Windows and macOS |
| **Agents / AI↔AI wire** | Harness · INTENT · E540 · fleets | More fleet recipes / peer kits |
| **ML / tensors / AD** | `Ten` · grad/VJP · rewrite twins (`F-ML-03e`) | Auto rewriter **F-ML-04** |
| **Quantum + PQC (local)** | CPU sim · PQC local (`F-LANG-06c`/`07b`) | QPU HW / HSM → [#459](https://github.com/tobbikz/Lyn/issues/459)/[#460](https://github.com/tobbikz/Lyn/issues/460) |

#### Doors open (supported as effect kits — need domain owners)

| Domain | Door (TAINTED) | What's left to develop |
|--------|----------------|------------------------|
| **Biotech** | effect `bio` | Inventory → real pipelines · deepen past 20% |
| **Medicine / clinical** | effect `medic` | Clinical workflows · **not** a medical device |
| **Climate / energy** | effect `climate` | Weather/carbon models · data kits |
| **Robotics / control** | effect `robotics` | ROS2/sim/e-stop · control loops |
| **Finance** | effect `finance` | Paper-first ledgers · market adapters |
| **Law / regtech** | effect `law` | Filing/check helpers · **not** legal advice |

#### Planned (not started — issues ready)

| Domain | Status | Track |
|--------|--------|-------|
| **Crypto / smart contracts / chain** | **0%** | [#499](https://github.com/tobbikz/Lyn/issues/499) |
| **JEPA / world-models** | **0%** | [#505](https://github.com/tobbikz/Lyn/issues/505) |
| **Future stubs** (15) | **~5%** stubs | space · edu · manuf · logistics · materials · ag · mobility · semi · cyber-def · identity · ocean · sim · media · a11y · science-ops |

```mermaid
flowchart LR
  Intent[INTENT / human / agent] --> Src[".lyn + lyn_ir"]
  Src --> Check[check · effects · E###]
  Check --> Run{lower}
  Run --> AutoAOT["lyn FILE · machine code in the process"]
  Run --> AOT["--aot · one file"]
  Run --> Hosts[web · tui · kits]
  Check -.-> Diagnose[diagnose · hot-patch]
  Diagnose -.-> Src
```

```mermaid
timeline
  title Domains — supported → doors → planned
  section Supported
    Language core : live
    Agents wire : live
    ML AD : F-ML-03e live
    Quantum PQC local : 06c+07b live
  section Doors — need owners
    Biotech Medicine Climate : 20% each
    Robotics Finance Law : 20% each
  section Planned
    Crypto chain : 0% #499
    JEPA : 0% #505
    F-ML-04 · QPU HW/HSM : open
    Future 15 stubs : 5%
```

---

## Install (easy)

Linux x86_64. Lyn builds itself: its own assembler and linker (`std/x86.lyn`), its own C library. No `cc`, `as`, `ld` or libc.

On a computer without a Lyn, get `lyn-linux-x86_64` from the [last release](https://github.com/tobbikz/Lyn/releases) and run it. It needs no
other program, not even a shell:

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

`lyn install /opt/lyn` puts it somewhere else. macOS and Windows wait for the runtime port: there is nothing to install there yet.

---

## Compile & run

There is one way to run: each function becomes machine code at its first call. There is no interpreter and no virtual machine.

| Mode | Command | Plain | Tech |
|------|---------|-------|------|
| **run** | `lyn file.lyn [ARG...]` | Just run | Machine code made in the process (`jit.S`), no file on disk |
| **check** | `lyn --check file.lyn` | “Does this type-check?” — no run | Type / effect check only |
| **fmt** | `lyn --fmt file.lyn` | Pretty-print from what Lyn understood | AST reprint |
| **AOT** | `lyn --aot in.lyn -o bin` | Build a real binary ahead of time | This binary and the program, already machine code, in one file of about 340 KB that needs nothing |
| **as** | `lyn as -o out a.S b.S` | Assemble and link | x86-64, AT&T syntax, static Linux program |
| **harness** | `lyn harness …` | Talk to peers / agents on the wire | INTENT / `lyn_ir` — not prose |
| **hot-patch** | `lyn --hot-patch base patch` | Patch a live program under the rules | Hot edit + re-check under law |

```bash
lyn "$LYN_VAULT/corpus/hello.lyn"
lyn --check "$LYN_VAULT/corpus/hello.lyn"
lyn --aot "$LYN_VAULT/corpus/hello.lyn" -o /tmp/hi && /tmp/hi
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
| fn / pub fn | `f/main()` · `.f/pane(…)` | |
| return type | `>S` / `>U` | types: `U I S F B Q` |
| effects | `/io` · `/io,fs` | |
| contracts | `@pre{e}@post{e}@fuel{N}` | |
| bind / assign | `n:=0` · `n=1` | |
| if / else | `?cond{t}:{f}` | |
| while | `@cond{…}` | |
| for | `%n~xs{…}` | |
| match | `#e{pat>{…}}` | |
| return | `^expr` | |
| List / Map / Tensor | `L[I]` · `M[S,I]` · `Ten[F]` | |
| Epistemic | `V[T]` · `Inf[T]` · `Tn[T]` | Verified / Inferred / Tainted |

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
| **Language** | `.lyn` → parse → check → machine code |
| **Law** | Effects · `@pre/@post/@fuel` · E### · epistemic lattice |
| **Wire** | `lyn harness` INTENT · prose → **E540** · fleets |
| **Runtime** | Asm FE (`src/front` · `src/host`) — **no** Rust under `crates/` (**F-ASM-99**) |
| **Lower** | `lyn file` in the process · `--aot` one file · what cannot be compiled is an error, never a slower way |

---

## Prove it (measured)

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

Two things — do not mix the claims:

| Path | What it is | vs C |
|------|------------|------|
| **`.lyn`** | `lyn file.lyn` or `lyn --aot`: the same machine code | Faster than C `-O3` in 26 of the 28 programs of the table below and the same in the 2 last ones, and faster than Rust `opt-level=3` in 27; the other one is said there |
| **Pack kernels** | Hand-written asm, outside of this repo (`$LYN_VAULT`) · #508 | Beats C++ and Rust on Top-10 (table of 2026-12-17). It says nothing about programs in Lyn |

Measured 2026-12-22, the best of 9 runs of each, 2 cores, start of the program included. Whole numbers of Lyn say when they do not fit and lists when a
place is not there; those of C and Rust as measured here do not say the first one. The programs are in `tests/bench`. The C is `gcc -O3` 13 and the Rust
`rustc -C opt-level=3` 1.97, the same algorithm by hand (the map: open addressing and FNV in C, `HashMap` in Rust).

A function of up to three whole numbers that only computes and calls itself from two places remembers its last answers. `LYN_MEMO=0` turns that off: the
second column says it, so nothing wins against C there by asking less:

| Program | Lyn | Lyn, `LYN_MEMO=0` | C `-O3` | Rust | Lyn / C | Lyn / Rust |
|---|---|---|---|---|---|---|
| `fib(38)`: recursion | 0.8 ms | 0.8 ms | 50.7 ms | 93.3 ms | 0.02 | 0.01 |
| `ack(2, 300)`, 400 times: recursion | 1.2 ms | 12.3 ms | 23.8 ms | 1.3 ms | 0.52 | 9.46 |
| `tak`: recursion | 2.8 ms | 18.2 ms | 43.7 ms | 72.2 ms | 0.42 | 0.25 |
| a tree of calls, each one with another question | 1.4 ms | 13.0 ms | 18.5 ms | 30.0 ms | 0.70 | 0.43 |
| eight queens | 1.0 ms | 1.2 ms | 1.4 ms | 1.4 ms | 0.86 | 0.86 |
| sum of the numbers up to 1,000 million | 0.4 ms | same | 0.8 ms | 1.0 ms | 0.50 | 0.40 |
| count pairs `i < j`, 20,000 x 10,000 | 0.8 ms | same | 52.6 ms | 35.5 ms | 0.02 | 0.02 |
| random numbers (multiply, add, 31 bits) | 30.7 ms | same | 116.0 ms | 59.9 ms | 0.26 | 0.51 |
| primes by division | 27.4 ms | same | 95.9 ms | 60.6 ms | 0.29 | 0.45 |
| build a text of 400,000 letters, two at a time, 20 times | 2.9 ms | same | 7.9 ms | 3.2 ms | 0.37 | 0.91 |
| go over a list of 1 million, 50 times | 10.9 ms | same | 21.4 ms | 20.4 ms | 0.51 | 0.53 |
| go over a list of 100,000 Floats and add them, 500 times | 15.9 ms | same | 27.7 ms | 29.5 ms | 0.57 | 0.54 |
| biggest of a list, and a list of the even ones, 1,000 times | 9.8 ms | same | 17.1 ms | 10.9 ms | 0.57 | 0.90 |
| Mandelbrot, 500 x 500 | 17.9 ms | same | 30.2 ms | 30.1 ms | 0.59 | 0.59 |
| letters of a text of 737,000, 100 times | 19.8 ms | same | 32.4 ms | 38.1 ms | 0.61 | 0.52 |
| count words in a map of 3,000 names, 900,000 times | 10.1 ms | same | 16.2 ms | 11.7 ms | 0.62 | 0.86 |
| greatest common divisors | 54.0 ms | same | 85.5 ms | 69.2 ms | 0.63 | 0.78 |
| Collatz: steps of each number | 111.4 ms | same | 175.9 ms | 135.0 ms | 0.63 | 0.83 |
| product of two lists of 10,000 numbers, 5,000 times | 10.9 ms | same | 17.0 ms | 22.4 ms | 0.64 | 0.49 |
| pi as a sum of fractions | 36.7 ms | same | 57.3 ms | 57.7 ms | 0.64 | 0.64 |
| 100 million `x * 0.5 + 1.25` | 97.9 ms | same | 147.0 ms | 147.0 ms | 0.67 | 0.67 |
| go over a list of 100,000 records, 300 times | 31.3 ms | same | 46.8 ms | 36.0 ms | 0.67 | 0.87 |
| add a list of lists, 300 x 300, 2,000 times | 22.8 ms | same | 31.9 ms | 53.0 ms | 0.71 | 0.43 |
| 200 million `s + (i + i - i / 7)` | 81.6 ms | same | 108.1 ms | 100.0 ms | 0.75 | 0.82 |
| cut a text at its commas, and compare the pieces | 8.8 ms | same | 11.1 ms | 11.7 ms | 0.79 | 0.75 |
| sum of the digits of 5 million numbers | 19.9 ms | same | 22.0 ms | 24.9 ms | 0.90 | 0.80 |
| build a list of 200,000, 20 times | 2.8 ms | same | 2.9 ms | 4.5 ms | 0.97 | 0.62 |
| a record that gets another one, 5 million times | 8.0 ms | same | 8.2 ms | 10.2 ms | 0.98 | 0.78 |

The two last columns are with `LYN_MEMO=0`. `ack` is the one that Rust wins there: it sees that the 400 calls are the same one and makes it once. With its
memory Lyn does too, and both take the same. The two last ones are a tie with C; in the record each round waits for the one before it, in both. Up to 3% of difference is noise.

C and Rust made for this very processor (`-march=native`, `target-cpu=native`) are another thing, for they have four numbers at a time too: then C wins the
product of two lists (8.7 ms), the list of lists (16.5) and the record (6.8, with other last digits), and Rust the biggest of a list (8.8), the random
numbers (26.3) and the sum with `i / 7` (74.0). A program in Lyn is made once for every processor and asks where it runs.

Not in the table, and slower than C: comparing each record of a list with each other one (`?dist(p,q)<500`), 7 ms where C takes 5.

What does it: `src/host/x86_64/opt.S`, a compiler of loops and functions of numbers, of lists of numbers and of texts (ranges, inlining, registers, no
repeated work, some rounds at a time when one waits for another). What a loop only adds is worked out at once, as gcc and LLVM do; lists that are added,
filtered or made from another one, and the search of a divisor, go by fours and eights (`fsum.S`; AVX2, where the processor has it). Floats are added with
the same digits as one after another: `fsum.S` says why. `recs.S` writes loops another way before that: a field is a variable, a list of records is a list
for each field, and a function of a text or a record is written in the loop that calls it. `words.S` has the texts and the maps: a text that grows is
written at its end, and a map has an index. What a loop supposes is asked before it, and the usual code is there when it is not so. A file made with
`--aot`, and the image of a command, have both: with FMA and without it; the processor where it runs says which.

`lyn build`, that makes Lyn with Lyn: 170 ms, and 905 before. The commands (`lyn cat`, `lyn grep`, `lyn wc`...) with a small file: half of the time of those
of GNU.

### Hot-path Top-10 (pack asm · fair three-way)

Same algorithms in **Lyn pack asm · C++ (`-O3`) · Rust (`opt-level=3`)** — wall (median of 7, `taskset -c 0`). Suite: [#508](https://github.com/tobbikz/Lyn/issues/508) · `f_speed_algo10_bench.sh`. Same N/algos. No C stand-in. Sieve = 5× reps.

**Δ%** = `(1 − lyn/other) × 100`. Positive = Lyn faster.

| KPI | Lyn | C++ | Rust | vs C++ | vs Rust | Verdict |
|-----|-----|-----|------|--------|---------|---------|
| **Compile loop** wall | ~21 ms | ~28 ms *(gcc)* | ~48 ms | **+25%** | **+56%** | win |
| **Compile loop** RSS | ~22 MB | ~38 MB | ~183 MB | **+42%** | **+88%** | win |
| **Ops binary size** | ~13 KB | ~27 KB | ~479 KB | **+52%** | **+97%** | win |
| **Hot kernels** | ratio &lt; 1.0 | baseline | baseline | **win** | **win** | win |
| **1 · Sort** | ~0.30 ms | ~1.76 ms | ~0.65 ms | **+83%** | **+53%** | win |
| **2 · Binary search** | ~3.85 ms | ~15.7 ms | ~5.11 ms | **+76%** | **+25%** | win |
| **3 · Hash map** | ~0.36 ms | ~2.65 ms | ~2.20 ms | **+87%** | **+84%** | win |
| **4 · BFS** | ~0.024 ms | ~0.033 ms | ~0.049 ms | **+28%** | **+51%** | win |
| **5 · DFS** | ~0.008 ms | ~0.047 ms | ~0.130 ms | **+83%** | **+94%** | win |
| **6 · Matmul** | ~0.21 ms | ~0.42 ms | ~0.42 ms | **+50%** | **+50%** | win |
| **7 · Sieve** ×5 | ~0.22 ms | ~0.63 ms | ~1.38 ms | **+65%** | **+84%** | win |
| **8 · String search** | ~2.13 ms | ~41.4 ms | ~4.68 ms | **+95%** | **+54%** | win |
| **9 · CRC32** | ~0.086 ms | ~7.73 ms | ~4.10 ms | **+99%** | **+98%** | win |
| **10 · SAXPY** | ~0.040 ms | ~0.062 ms | ~0.062 ms | **+36%** | **+36%** | win |

**All Top-10 win** vs C++ and Rust (strict `lyn < other`, median-of-7; 16/16 gate loops). This table is **pack asm**, not programs in Lyn.

```bash
"$LYN_VAULT/scripts/f_speed_algo10_bench.sh"
"$LYN_VAULT/scripts/f_lang_10_compile_lean.sh"
"$LYN_VAULT/scripts/f_speed_product_bench.sh"
"$LYN_VAULT/scripts/f_super_mem_bench.sh"
```

---

## Agents

Same language as humans — one `.lyn` surface. Peers speak **wire**, not chat.

| Do | Don’t |
|----|--------|
| Author / edit `.lyn` + `lyn_ir` | Invent a second “agent dialect” or revive verbose/spaced |
| Control peers with `lyn harness` / INTENT / outbox | Treat Markdown or prose as protocol (→ **E540**) |
| Put app logic in `.lyn`; primitives in asm HostCall | Grow Rust (or other) product surfaces under `crates/` |
| Keep foreign kits **TAINTED** until `verify_gate` | Trust unsealed foreign power as verified |

### No product shortcuts (harness law)

**Product SSOT is `.lyn`.** HostCall / `.S` are for primitives. Foreign power is **TAINTED** kits only.

| Allowed | Forbidden |
|---------|-----------|
| OS/FFI shim marked TAINTED; `.lyn` remains the API | Shipping Lattice/Zap/**product engines** as Python/Node/Rust *SSOT* “to move faster” |
| Thin native **window shell** (e.g. OS webview) while UI logic is Lyn | Growing Studio/DB logic in that shell as the real codebase |
| Track gaps with issues | “We’ll rewrite to Lyn later” without an issue |

Filed: [#530](https://github.com/tobbikz/Lyn/issues/530). Desktop GUI toolkit (P0): [#531](https://github.com/tobbikz/Lyn/issues/531). Banners in `kits.S`.

**GUI own-UI bar:** products paint every pixel on `gui.canvas` (`std/ui.lyn` kit); the host keeps hover/focus/scroll/edit state. Window, letters and pixels are Lyn too: no GTK, cairo or other library. Linux today; Windows and macOS wait for the runtime port. Runnable example: `lyn examples/studio.lyn`. Bar + toolchain findings: [`docs/GUI_BAR.md`](docs/GUI_BAR.md).

---

## Contributions

**There is one way to run.** A function that cannot become machine code is an error with a number, not a slower way. A new piece of the language goes in `jit.S`.

| Do | Don’t |
|----|--------|
| Write it in `.lyn`; what needs a system call or speed, in assembly | Link, load, vendor or download the library of someone else |
| Ship each change with a test under `tests/` and a measure before and after | Bring back an interpreter “to compare” |
| Keep foreign power **TAINTED** until `verify_gate` | Claim support without a test |

---

Copyright © 2026 [Tomy G. Berrios](https://github.com/tobbikz). MIT — see [LICENSE](LICENSE).
