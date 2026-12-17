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
| **Certainty economy** | Skills, contracts, reputation trade in Lyn manifests | **80%** |
| **One shared physics** | Same effects / `@fuel` / epistemic law — script → fleets → worlds | **85%** |
| **Indistinguishable authors** | Human, agent, AGI sign the same object (`lyn_ir` + INTENT) | **90%** |

### Domains (all planned)

| Domain | Means | % |
|--------|--------|---|
| **Language / systems core** | Parse · check · effects · asm FE · AOT/VM | **99%** |
| **Agents / AI↔AI wire** | Harness · INTENT · E540 · fleets | **95%** |
| **ML / tensors / AD** | `Ten` · grad/VJP · leftover AST AD rewrite | **94%** |
| **Quantum + PQC (local)** | CPU sim · PQC kits · vendor/QPU/HSM deepen | **85%** |
| **Biotech** | Effect `bio` doors (TAINTED) · deepen inventory | **20%** |
| **Medicine / clinical** | Effect `medic` doors · not a medical device | **20%** |
| **Climate / energy** | Effect `climate` doors · weather/carbon | **20%** |
| **Robotics / control** | Effect `robotics` doors · ROS2/sim/e-stop | **20%** |
| **Finance** | Effect `finance` doors · paper-first | **20%** |
| **Law / regtech** | Effect `law` doors · not legal advice | **20%** |
| **Crypto / smart contracts / chain** | First-class Lyn domain | **0%** · [#499](https://github.com/tobbikz/Lyn/issues/499) |
| **JEPA / world-models** | Latent predict under Lyn law | **0%** · [#505](https://github.com/tobbikz/Lyn/issues/505) |
| **Future stubs** (15) | Space · edu · manuf · logistics · materials · ag · mobility · semi · cyber-def · identity · ocean · sim · media · a11y · science-ops | **5%** |

```mermaid
flowchart LR
  Intent[INTENT / human / agent] --> Src[".lyn + lyn_ir"]
  Src --> Check[check · effects · E###]
  Check --> Run{lower}
  Run --> Eval[eval]
  Run --> VM[VM LYNBC002]
  Run --> AOT[AOT / native]
  Run --> Hosts[web · tui · kits]
  Check -.-> Diagnose[diagnose · hot-patch]
  Diagnose -.-> Src
```

```mermaid
timeline
  title Domains — shipped → doors → next
  section Shipped
    Language core 99% : done
    Agents wire 95% : done
    ML AD 94% : nearly
    Quantum PQC local 85% : local live
  section Doors open
    Biotech Medicine Climate : 20% each
    Robotics Finance Law : 20% each
  section Next
    Crypto chain : 0% #499
    JEPA : 0% #505
    Future 15 stubs : 5%
    Domain deepen : open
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
| **eval** | `lyn file.lyn` | Just run the program | Reference interpreter — full language + kits |
| **check** | `lyn --check file.lyn` | “Does this type-check?” — no run | Type / effect check only |
| **fmt** | `lyn --fmt file.lyn` | Pretty-print from what Lyn understood | AST reprint |
| **VM** | `lyn --compile in.lyn -o out.bc` · `lyn --vm out.bc` | Compile to bytecode, then run it | `LYNBC002` stack VM image |
| **AOT** | `lyn --aot in.lyn -o bin` · `--emit-asm` · `--build` | Build a real binary ahead of time | Narrow lower; unsupported → **E400** (fail closed) |
| **native** | `lyn --native file.lyn` | Run via the fast path when it can | Same lower as AOT; gap → eval + stderr notice |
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
| **Lower** | `--aot` / `--emit-asm` / `--native` from the asm FE · gaps → **E400** |

---

## Prove it (measured)

```bash
"$LYN_VAULT/scripts/show_30s.sh"
"$LYN_VAULT/scripts/f_lang_10_compile_lean.sh"
"$LYN_VAULT/scripts/f_lang_10b_compile_lean.sh"
"$LYN_VAULT/scripts/f_asm_99_smoke.sh"
"$LYN" "$LYN_VAULT/corpus/autodiff_ten.lyn"          # → 2
"$LYN_VAULT/scripts/f_lang_11_aot_assert_smoke.sh"
"$LYN_VAULT/scripts/f_lang_07b_local_smoke.sh"      # qpu_hw:false; #459 HW open
"$LYN_VAULT/scripts/f_lang_06c_pqc_local.sh"        # #460 HSM open
```

---

## Performance

**Headline target:** same Top-10 algorithms in **Lyn · C++ (`-O3`) · Rust (`opt-level=3`)** — wall + peak RSS. Tracked: [#508](https://github.com/tobbikz/Lyn/issues/508).  
Until that suite lands, the table mixes **measured** micro/KPI bars with **planned** algorithm rows (no fake numbers).

| KPI | Lyn | C++ | Rust | Status |
|-----|-----|-----|------|--------|
| **Compile loop** (tiny AOT vs gcc/rustc today) | ~21 ms · ~22 MB | — (use **g++ -O3** in #508) | ~48 ms · ~183 MB *(rustc)* | **measured** · also vs gcc ~28 ms · ~38 MB |
| **Ops binary size** (freestanding banks) | ~10 KB | ~857 KB *(C -O3 today)* | ~437 KB | **measured** · Lyn ≪ both |
| **Hello RSS** (process, noisy) | ~13.4 MB | ~13.5 MB *(C)* | ~13.4 MB | **measured** · ≈ noise |
| **Hot kernels** (add/sub/mul/fill/hash/copy/branch/scan/…) | ratio **&lt; 1.0** vs C/Rust | C `-O3` baseline | rustc O3 baseline | **measured** · product gate green |
| **Dense surface bytes** vs verbose twin | ratio **&lt; 0.75** | — | — | **measured** (KPI pack) |
| **1 · Sort** (introsort / `N` i64) | — | — | — | **planned** #508 |
| **2 · Binary search** | — | — | — | **planned** #508 |
| **3 · Hash map** insert+lookup | — | — | — | **planned** #508 |
| **4 · BFS** (graph) | — | — | — | **planned** #508 |
| **5 · DFS / tree walk** | — | — | — | **planned** #508 |
| **6 · Matmul** dense `N×N` | — | — | — | **planned** #508 |
| **7 · Sieve** (Eratosthenes) | — | — | — | **planned** #508 |
| **8 · String search** | — | — | — | **planned** #508 |
| **9 · CRC32 / checksum** | — | — | — | **planned** #508 |
| **10 · SAXPY / dot** | — | — | — | **planned** #508 |

Gate for #508: per algorithm, Lyn wall+RSS **≤ C++ and ≤ Rust** (or a documented fail with JSON — no silent win).

Reproduce (today):

```bash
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

---

Copyright © 2026 [Tomy G. Berrios](https://github.com/tobbikz). MIT — see [LICENSE](LICENSE).
