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
| **`.lyn`** | `lyn file.lyn` or `lyn --aot`: the same machine code | As fast as C `-O3` or faster in the programs of the table below |
| **Pack kernels** | Hand-written asm, outside of this repo (`$LYN_VAULT`) · #508 | Beats C++ and Rust on Top-10 (table of 2026-12-17). It says nothing about programs in Lyn |

Measured 2026-12-22, median of 5 runs, 2 cores, start of the program included. `before` is the version without an optimizer. Whole numbers of
Lyn say when they do not fit and lists when a place is not there; those of C do not. The programs are in `tests/bench`. The C is `gcc -O3` 13, the same algorithm by hand:

| Program | before | now | C `-O3` | now / C |
|---|---|---|---|---|
| `ack(2, 300)`, 400 times: recursion | 169.0 ms | 1.5 ms | 28.2 ms | 0.05 |
| `fib(35)` | 54.9 ms | 1.0 ms | 14.1 ms | 0.07 |
| `tak`: recursion | 178.1 ms | 3.6 ms | 48.8 ms | 0.07 |
| random numbers (multiply, add, 31 bits) | 500.8 ms | 69.9 ms | 126.5 ms | 0.55 |
| product of two lists of 10,000 numbers, 5,000 times | 285.5 ms | 10.9 ms | 18.1 ms | 0.60 |
| eight queens | 1.5 ms | 1.2 ms | 1.8 ms | 0.66 |
| primes by division | 64.0 ms | 62.8 ms | 94.8 ms | 0.66 |
| 100 million `x * 0.5 + 1.25` | 623.6 ms | 108.8 ms | 161.5 ms | 0.67 |
| biggest of a list, and a list of the even ones, 1,000 times | 577.3 ms | 13.1 ms | 18.9 ms | 0.69 |
| 200 million `s + (i + i - i / 7)` | 339.2 ms | 88.5 ms | 119.2 ms | 0.74 |
| Collatz: steps of each number | 349.0 ms | 149.8 ms | 190.9 ms | 0.78 |
| build a list of 200,000, 20 times | 304.2 ms | 3.8 ms | 4.2 ms | 0.91 |
| Mandelbrot, 500 x 500 | 140.1 ms | 33.3 ms | 35.0 ms | 0.95 |
| sum of the digits of 5 million numbers | 118.3 ms | 22.2 ms | 22.7 ms | 0.98 |
| go over a list of 1 million, 50 times | 269.0 ms | 26.0 ms | 26.1 ms | 1.00 |
| go over a list of Floats and add them | 739.2 ms | 28.5 ms | 28.2 ms | 1.01 |
| greatest common divisors | 109.8 ms | 100.5 ms | 100.0 ms | 1.01 |
| pi as a sum of fractions | 226.0 ms | 56.8 ms | 55.4 ms | 1.03 |

`fib`, `ack` and `tak` win by asking less: a function of up to three whole numbers that only computes, and calls itself from two places,
remembers its last answers. With that turned off, `ack` and `tak` took 53 and 72 ms: twice and 1.5 times those of C. A recursion that never asks the
same twice is still that slow. Up to 3% of difference is noise.

What does it: `src/host/x86_64/opt.S`, a compiler of loops and functions of numbers and of lists of numbers (ranges, inlining, registers, no
repeated work), 8 bytes for each number of a list, and four numbers at a time (AVX2, where the processor has it) for sums, products and
the biggest or smallest of a list. A file made with `--aot` may go to another processor: it does not use FMA, and
`x * 0.5 + 1.25` takes there 160 ms, as in C. Loops with texts, maps, records or lists of lists are not in it: they run as before.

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
