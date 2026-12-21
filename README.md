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
| **Language / systems** | Parse · check · effects · asm FE · eval · VM · AOT/native · `fmt --compact` | **F-AOT-100** + **F-AOT-LANG+** (closures/Option/Result/label/prov/epi/enum methods/INTENT) · **F-AOT-DATA** bar · F-PARITY-100 35-file matrix · kits stay E400 — see Performance |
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
  Run --> AutoAOT["auto-AOT · gap→eval"]
  Run --> Eval["--eval tree-walk"]
  Run --> VM[VM LYNBC002]
  Run --> AOT["--aot / pack kernels"]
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

**One command.** Same story on Linux, macOS, and Windows — Lyn installs `lyn` onto your PATH.

```bash
# Linux · macOS · Windows (Git Bash / WSL)
curl -fsSL https://raw.githubusercontent.com/tobbikz/Lyn/main/install.sh | bash
```

```powershell
# Windows PowerShell (same install, native .exe)
irm https://raw.githubusercontent.com/tobbikz/Lyn/main/install.ps1 | iex
```

Then:

```bash
export PATH="${LYN_INSTALL_ROOT:-$HOME/.local}/bin:$PATH"   # Unix if needed
lyn --version
```

| Env | Default | Role |
|-----|---------|------|
| `LYN_INSTALL_ROOT` / `PREFIX` | `~/.local` (Unix) · `%LOCALAPPDATA%\lyn` (Windows) | Where `lyn` lands |
| `LYN_ROOT` | `~/Projects/lyn` | Optional checkout if building from source |
| `LYN_VAULT` | `~/Projects/Lyn-vault` | Optional vault if building from source |

---

## Compile & run

Same `lyn` binary — pick how hard you want to lower.

| Mode | Command | Plain | Tech |
|------|---------|-------|------|
| **auto-AOT** (default) | `lyn file.lyn` | Just run — fast when it can | Try AOT → run binary; surface gap → **eval** + `AOT gap → eval` |
| **eval** | `lyn --eval file.lyn` · `LYN_FORCE_EVAL=1` | Force tree-walk interpreter | Full language + kits; reference / debug |
| **check** | `lyn --check file.lyn` | “Does this type-check?” — no run | Type / effect check only |
| **fmt** | `lyn --fmt file.lyn` | Pretty-print from what Lyn understood | AST reprint |
| **VM** | `lyn --compile in.lyn -o out.bc` · `lyn --vm out.bc` | Compile to bytecode, then run it | `LYNBC002` stack VM image |
| **AOT** | `lyn --aot in.lyn -o bin` · `--emit-asm` · `--build` | Build a real binary ahead of time | Narrow lower; unsupported → **E400** (fail closed) |
| **native** | `lyn --native file.lyn` | Same as default auto-AOT (explicit) | Same lower as AOT; gap → eval + stderr notice |
| **harness** | `lyn harness …` | Talk to peers / agents on the wire | INTENT / `lyn_ir` — not prose |
| **hot-patch** | `lyn --hot-patch base patch` | Patch a live program under the rules | Hot edit + re-check under law |

```bash
lyn "$LYN_VAULT/corpus/hello.lyn"
lyn --check "$LYN_VAULT/corpus/hello.lyn"
lyn --aot "$LYN_VAULT/corpus/hello.lyn" -o /tmp/hi && /tmp/hi
lyn --emit-asm "$LYN_VAULT/corpus/hello.lyn" -o /tmp/hi.S
```

```mermaid
flowchart TB
  FE[src/front fe.S] --> Bin[lyn]
  Host[src/host · kernel · cli] --> Bin
  Bin --> Eval[eval]
  Bin --> VM[VM]
  Bin --> AOT[AOT / native]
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
| `src/front/` | Frontend — lex → check → eval / compile (`fe.S`) |
| `src/host/` | Host surface — kits, spine, native, quantum, tui, … |
| `src/kernel/` | Hot int / cmp / overflow primitives |
| `src/cli/` | `lyn` entry |
| `src/lang/` | `.lyn` policy / kit wrappers over HostCall |
| `runtime/` | Extra asm helpers |
| `std/` | Prelude |

```mermaid
flowchart TB
  CLI[src/cli] --> FE[src/front]
  FE --> Host[src/host]
  FE --> Kernel[src/kernel]
  Lang[src/lang .lyn] --> Host
  Std[std] --> FE
```

---

## What ships

| Pillar | Reality |
|--------|---------|
| **Language** | `.lyn` → parse → check → eval · VM · AOT |
| **Law** | Effects · `@pre/@post/@fuel` · E### · epistemic lattice |
| **Wire** | `lyn harness` INTENT · prose → **E540** · fleets |
| **Runtime** | Asm FE (`src/front` · `src/host` · `src/kernel`) — **no** Rust under `crates/` (**F-ASM-99**) |
| **Lower** | default `lyn file` = auto-AOT · `--aot` / `--emit-asm` / `--native` · soft gap → eval · hard `--aot` → **E400** |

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

Three speeds — do not mix the claims:

| Path | What it is | Role | vs C++/Rust |
|------|------------|------|-------------|
| **Pack kernels** | Freestanding asm (`algo10_x86_64.S`) · F-SPEED / #508 | Hand hot loops | **Beats both** on Top-10 (below) |
| **`.lyn` → AOT** | `lyn --aot file.lyn` lowers to native · F-SUP-02/03 | **Language** hot path | **Beats both** on supported loops (sum/saxpy/hash/while) |
| **`.lyn` tree-walk (eval)** | `lyn --eval file.lyn` (or AOT gap fallback) walks the AST | Correctness · full language · kits | **~100×+ slower** than C on tight loops — reference / debug, not the race |

**Tree-walk** = eval visits each AST node in software. Measured (N=5 000 increment loop): eval ≈ **139×** C `-O3`; same program via **`--aot`** is in the C/Rust band and **wins** on F-SUP gates. So we do **not** try to make the interpreter beat `-O3` — we **lower** `.lyn` (widen AOT / fewer E400 fallbacks). That is how the *language* wins.

**Bars (2026-12-17):** **F-AOT-100** 64/64 · **F-PARITY-100** 35-file language matrix (`vm_parity_smoke`) · **F-AOT-LANG+** · **F-AOT-DATA 100%** · **#522/#519/#517/#518** AOT ports · **polyglot language doors dropped** (E541; sql/sh/pg/net/browser hosts remain) · quantum stays E400.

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

**All Top-10 win** vs C++ and Rust (strict `lyn < other`, median-of-7; 16/16 gate loops). This table is **pack asm**, not tree-walk eval.

### `.lyn` → AOT (language path · F-SUP)

Same idea as Top-10, but the **source is `.lyn`** lowered with `lyn --aot` (not tree-walk). Gate: each algo Lyn/C and Lyn/Rust **&lt; 1.0**.

| Algo | vs C++ | vs Rust | Suite |
|------|--------|---------|-------|
| hot-while | **~+58%** | **~+59%** | F-SUP-02 |
| sum / saxpy / hash / while | **all win** (hash ~+2%, while ~+60%) | **all win** | F-SUP-03 |

### Recursion + parallelism (AOT)

Honest baselines: recursion vs `gcc -O3 -fno-optimize-sibling-calls` (stock `-O3` turns `down` into `xor;ret` and `fact` into a loop). Parallel list sum vs serial C and OpenMP 2-thread (anti-DCE).

| Workload | Result | Notes |
|----------|--------|-------|
| Tail-rec `down(100)` | **win ~3×** vs C no-sib | Dynamic frames + self-TCO (`jmp`) |
| `fact(12)` (non-tail) | **win** vs C no-sib | Param in `%rbx`, `lea -1`, `imul %rbx`, `jcc` on flags |
| `par_sum` on int lists | **win** vs serial C **and** OpenMP×2 | `aot_rt.S` main+1 pthread, 4× unroll, `-pthread` |
| Pack Top-10 + F-SUP-02/03 | **all win** | unchanged |

Stock `gcc -O3` without `-fno-optimize-sibling-calls` is **not** the recursion bar — it deletes the work. Tree-walk eval is still the slow path; these wins are **`.lyn` → AOT**.

```bash
"$LYN_VAULT/scripts/f_speed_algo10_bench.sh"
"$LYN_VAULT/scripts/f_sup_02_bench.sh"
"$LYN_VAULT/scripts/f_sup_03_multi_algo.sh"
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
| Track gaps with issues + AOT ports | “We’ll rewrite to Lyn later” without an issue |

Filed: [#530](https://github.com/tobbikz/Lyn/issues/530). Desktop GUI toolkit (P0): [#531](https://github.com/tobbikz/Lyn/issues/531). Banners in `kits.S` / `aot_rt.S`.

**GUI own-UI bar:** products paint every pixel on `gui.canvas` (`std/ui.lyn` kit); the host keeps hover/focus/scroll/edit state. Window, letters and pixels are Lyn too: no GTK, cairo or other library. Linux today; Windows and macOS wait for the runtime port. Runnable example: `scripts/run_example_studio.sh` (`examples/studio.lyn`). Bar + toolchain findings: [`docs/GUI_BAR.md`](docs/GUI_BAR.md).

**AOT arguments (#525):** user functions lower with up to 48 arguments; the first six travel in registers.

---

## Contributions

**Default path is AOT.** Lyn’s production hot path is `lyn --aot` (fail-closed **E400** when something cannot lower). Eval is the reference interpreter — not where new product work should stop.

| Do | Don’t |
|----|--------|
| Ship new builtins/kits with **`aot_rt.S` + `aot_kit_call`** + corpus **AOT ≡ eval** | Land HostCall-only surfaces that stay forever-E400 without an issue |
| Widen AOT for language/data/kit work (same bar as INTENT / Ten / `col_*`) | Assume `std/` or a `.lyn` wrapper makes a kit AOT automatically |
| Open/track gaps under [#515](https://github.com/tobbikz/Lyn/issues/515) if a port is large | Silent `--native` bridges for new work (honesty notice is legacy, not the goal) |
| Keep foreign power **TAINTED** until `verify_gate` | Claim AOT support without a smoke |

Port queue (kits still E400 today): [#515](https://github.com/tobbikz/Lyn/issues/515) · children #516–#522.

---

Copyright © 2026 [Tomy G. Berrios](https://github.com/tobbikz). MIT — see [LICENSE](LICENSE).
