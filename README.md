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
| **`.lyn`** | `lyn file.lyn` or `lyn --aot`: the same machine code | Faster than C `-O3` in 32 of the 33 programs of the table below and the same in the last one, and faster than Rust `opt-level=3` in 32; the other one is said there. Also against C and Rust made for the processor of the test, in 30 of the 33 |
| **Pack kernels** | Hand-written asm, outside of this repo (`$LYN_VAULT`) · #508 | Beats C++ and Rust on Top-10 (table of 2026-12-17). It says nothing about programs in Lyn |

Measured 2026-12-23, the best of 11 runs of each, 2 cores, start of the program included. Whole numbers of Lyn say when they do not fit and lists when a
place is not there; those of C and Rust as measured here do not say the first one. The programs are in `tests/bench`. The C is `gcc -O3` 13 and the Rust
`rustc -C opt-level=3` 1.97, the same algorithm by hand (the map: open addressing and FNV in C, `HashMap` in Rust).

A function of up to three whole numbers that only computes and calls itself from two places remembers its last answers. `LYN_MEMO=0` turns that off: the
second column says it, so nothing wins against C there by asking less:

| Program | Lyn | Lyn, `LYN_MEMO=0` | C `-O3` | Rust | C, native | Rust, native | Lyn / C | Lyn / Rust | Lyn / the best native |
|---|---|---|---|---|---|---|---|---|---|
| `fib(38)`: recursion | 0.9 ms | 0.9 ms | 66.0 ms | 120.9 ms | 65.2 ms | 120.9 ms | 0.01 | 0.01 | 0.01 |
| count pairs `i < j`, 20,000 x 10,000 | 1.2 ms | same | 69.7 ms | 47.2 ms | 26.1 ms | 23.9 ms | 0.02 | 0.03 | 0.05 |
| random numbers (multiply, add, 31 bits) | 10.8 ms | same | 151.7 ms | 74.2 ms | 153.1 ms | 31.9 ms | 0.07 | 0.15 | 0.34 |
| build a text of 400,000 letters, two at a time, 20 times | 1.2 ms | same | 10.4 ms | 4.2 ms | 10.3 ms | 4.1 ms | 0.12 | 0.29 | 0.29 |
| go over a list of 100,000 records, 300 times | 10.5 ms | same | 51.3 ms | 42.7 ms | 48.9 ms | 40.0 ms | 0.20 | 0.25 | 0.26 |
| primes by division | 31.4 ms | same | 109.4 ms | 68.4 ms | 108.8 ms | 67.8 ms | 0.29 | 0.46 | 0.46 |
| 200 million `s + (i + i - i / 7)` | 45.7 ms | same | 142.5 ms | 131.8 ms | 143.9 ms | 99.1 ms | 0.32 | 0.35 | 0.46 |
| add what is between two numbers, less one for the others: 20,000, 1,000 times | 5.7 ms | same | 14.4 ms | 58.4 ms | 14.6 ms | 6.6 ms | 0.40 | 0.10 | 0.86 |
| biggest of a list, and a list of the even ones, 1,000 times | 9.3 ms | same | 22.5 ms | 14.6 ms | 14.5 ms | 11.8 ms | 0.41 | 0.64 | 0.79 |
| add a list of lists, 300 x 300, 2,000 times | 15.4 ms | same | 37.1 ms | 70.0 ms | 22.4 ms | 72.3 ms | 0.42 | 0.22 | 0.69 |
| `tak`: recursion | 3.6 ms | 24.1 ms | 57.9 ms | 94.6 ms | 58.8 ms | 94.5 ms | 0.42 | 0.25 | 0.41 |
| go over a list of 1 million, 50 times | 8.7 ms | same | 19.4 ms | 19.0 ms | 18.4 ms | 18.4 ms | 0.45 | 0.46 | 0.47 |
| each record of a list with each other one, 2,000 x 2,000 | 2.3 ms | same | 4.6 ms | 4.9 ms | 2.4 ms | 3.6 ms | 0.50 | 0.47 | 0.96 |
| product of two lists of 10,000 numbers, 5,000 times | 11.1 ms | same | 21.4 ms | 27.6 ms | 12.4 ms | 13.0 ms | 0.52 | 0.40 | 0.90 |
| `ack(2, 300)`, 400 times: recursion | 1.5 ms | 16.5 ms | 31.7 ms | 1.8 ms | 32.0 ms | 1.5 ms | 0.52 | 9.17 | 11.00 |
| go over a list of 100,000 Floats and add them, 500 times | 18.9 ms | same | 33.4 ms | 33.5 ms | 33.4 ms | 34.5 ms | 0.57 | 0.56 | 0.57 |
| where is a number in a list of 20,000, 2,000 times | 7.8 ms | same | 13.6 ms | 13.8 ms | 13.3 ms | 13.7 ms | 0.57 | 0.57 | 0.59 |
| cut a text at its commas, and compare the pieces | 6.9 ms | same | 11.9 ms | 12.9 ms | 11.8 ms | 12.7 ms | 0.58 | 0.53 | 0.58 |
| Mandelbrot, 500 x 500 | 23.1 ms | same | 39.2 ms | 39.0 ms | 36.9 ms | 39.3 ms | 0.59 | 0.59 | 0.63 |
| sum of the numbers up to 1,000 million | 0.6 ms | same | 1.0 ms | 1.3 ms | 0.9 ms | 1.2 ms | 0.60 | 0.46 | 0.67 |
| letters of a text of 737,000, 100 times | 24.9 ms | same | 41.4 ms | 45.8 ms | 41.0 ms | 55.2 ms | 0.60 | 0.54 | 0.61 |
| greatest common divisors | 69.6 ms | same | 110.7 ms | 89.2 ms | 110.2 ms | 90.5 ms | 0.63 | 0.78 | 0.77 |
| a list where each number is the sum of those before it, 20,000, 1,000 times | 6.3 ms | same | 10.0 ms | 18.6 ms | 10.2 ms | 18.5 ms | 0.63 | 0.34 | 0.62 |
| count words in a map of 3,000 names, 900,000 times | 12.6 ms | same | 20.0 ms | 14.7 ms | 20.3 ms | 15.6 ms | 0.63 | 0.86 | 0.81 |
| Collatz: steps of each number | 144.8 ms | same | 229.7 ms | 174.4 ms | 231.1 ms | 167.3 ms | 0.63 | 0.83 | 0.87 |
| 100 million `x * 0.5 + 1.25` | 125.9 ms | same | 189.0 ms | 188.7 ms | 127.2 ms | 189.4 ms | 0.67 | 0.67 | 0.99 |
| pi as a sum of fractions | 43.1 ms | same | 63.9 ms | 64.6 ms | 64.3 ms | 64.9 ms | 0.67 | 0.67 | 0.67 |
| a tree of calls, each one with another question | 1.9 ms | 17.2 ms | 24.5 ms | 38.1 ms | 24.1 ms | 34.8 ms | 0.70 | 0.45 | 0.71 |
| build a list of 200,000, 20 times | 3.1 ms | same | 4.3 ms | 5.8 ms | 4.0 ms | 5.7 ms | 0.72 | 0.53 | 0.78 |
| make a list of 100,000 records and add them, 20 times | 4.1 ms | same | 5.4 ms | 8.1 ms | 4.8 ms | 8.1 ms | 0.76 | 0.51 | 0.85 |
| sum of the digits of 5 million numbers | 23.1 ms | same | 26.9 ms | 29.9 ms | 26.8 ms | 29.2 ms | 0.86 | 0.77 | 0.86 |
| eight queens | 1.2 ms | 1.5 ms | 1.7 ms | 1.8 ms | 1.7 ms | 1.9 ms | 0.88 | 0.83 | 0.88 |
| a record that gets another one, 5 million times | 10.4 ms | same | 10.8 ms | 13.2 ms | 9.1 ms | 11.0 ms | 0.96 | 0.79 | 1.14 |

"Native" is C with `-march=native` and Rust with `target-cpu=native`: made for this very processor, that has four and eight numbers at a time (AVX2, AVX-512).
Lyn is the same file for all of them, and asks where it runs; it uses AVX2.

The three last columns are with `LYN_MEMO=0`. Up to 3% of difference is noise. Where Lyn does not win:

- `ack`: Rust sees that the 400 calls are the same one and makes it once. With its memory Lyn does too, and both take the same.
- The record that gets another one is a tie with C `-O3`, or little more: each round waits for the one before it, in both. Native C multiplies and adds in one
  step, that rounds once: it takes less and says other last digits. When it has to say the same ones (`-ffp-contract=off`) it takes 11.7 ms, and Lyn 10.4.
- 100 million `x * 0.5 + 1.25` is a tie with native C: there one step gives the same digits, Lyn does it too, and each round waits for the one before it.

With another compiler and processor (gcc 11, i7-1355U) it is the same: C `-O3` wins in none of them, native C in the record, and the ties are that one with C
`-O3`, `x * 0.5 + 1.25` with native C and the sum up to 1,000 million, where both take what a program takes to begin.

What does it: `src/host/x86_64/opt.S`, a compiler of loops and functions of numbers, of lists of numbers and of texts (ranges, inlining, registers, no
repeated work, some rounds at a time when one waits for another). What a loop only adds is worked out at once, as gcc and LLVM do; lists that are added,
filtered or made from another one, and the search of a divisor, go by fours and eights (`fsum.S`; AVX2, where the processor has it). Any other loop of
numbers whose rounds do not wait for one another, with `?` in it or not, that adds, counts, looks for the biggest, makes lists or takes random numbers, is
done sixteen rounds at a time, also when a list gets what the sum has in each round: what is supposed of its numbers is asked in each block, and the loop as
it was does what is left and says the errors. Floats are added with the same digits as one after another: `fsum.S` says why. `recs.S` writes loops another way
before that: a field is a variable, a list of records is a list for each field, also while it is made, and a function of a text or a record is written in the
loop that calls it. A loop that looks for a letter or a number asks for 64 or 16 at once where the next one is. `words.S` has the texts and the maps: a text
that grows is written at its end, and a map has an index. What a loop supposes is asked before it, and the usual code is there when it is not so. A file made with
`--aot`, and the image of a command, have both: with FMA and without it; the processor where it runs says which.

`lyn build`, that makes Lyn with Lyn: 150 ms, and 905 before. The commands (`lyn cat`, `lyn grep`, `lyn wc`...) with a small file: half of the time of those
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
