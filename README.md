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

| Layer | Means |
|-------|--------|
| **Universal default** | Models, IDEs, robots, clouds, and orgs speak Lyn first. Bridges can talk to other languages for a while; the destination is those languages **fade** because Lyn is the better default — not a permanent dual stack |
| **Certainty economy** | Skills, contracts, reputation trade in Lyn manifests |
| **One shared physics** | Same effects / `@fuel` / epistemic law — local script → fleets → worlds |
| **Indistinguishable authors** | Human, agent, and AGI sign the same object (`lyn_ir` + INTENT) |
| **Full domains** | Systems, agents, ML, quantum — and **crypto / smart contracts / blockchain** as first-class Lyn work ([#499](https://github.com/tobbikz/Lyn/issues/499)) |

Full vision: [`Lyn-vault/docs/VISION.md`](../Lyn-vault/docs/VISION.md).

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

---

## Install (easy)

Asm + Lyn — **no Cargo**, no “bring your own C toolchain” story for the user. One installer puts `lyn` on your PATH.

```bash
export LYN_ROOT="${LYN_ROOT:-$HOME/Projects/lyn}"
export LYN_VAULT="${LYN_VAULT:-$HOME/Projects/Lyn-vault}"

"$LYN_VAULT/scripts/install.sh"
export PATH="${LYN_INSTALL_ROOT:-$HOME/.local}/bin:$PATH"

lyn --version
lyn "$LYN_VAULT/corpus/hello.lyn"
```

| Env | Default | Role |
|-----|---------|------|
| `LYN_ROOT` | `~/Projects/lyn` | This repo |
| `LYN_VAULT` | `~/Projects/Lyn-vault` | Docs · corpus · pack · examples · scripts |
| `LYN_INSTALL_ROOT` / `PREFIX` | `~/.local` | Where `bin/lyn` lands |

Detail: [`Lyn-vault/docs/INSTALL.md`](../Lyn-vault/docs/INSTALL.md).

### Dev build (no install)

```bash
"$LYN_VAULT/scripts/build_lyn_fs.sh"
LYN="$LYN_ROOT/target/debug/lyn"
"$LYN" --version
"$LYN_VAULT/scripts/show_30s.sh"
```

Uninstall: `rm -f ~/.local/bin/lyn ~/.local/bin/lyn-c`

---

## Compile & run

Asm FE (`src/front/$arch/fe.S`) is the compiler. Pick a mode by what you need:

| Mode | Command | What you get |
|------|---------|--------------|
| **eval** | `lyn file.lyn` | Full language + kits — the reference runner |
| **check** | `lyn --check file.lyn` | Types / effects only (no run) |
| **fmt** | `lyn --fmt [--compact] file.lyn` | Reprint from the AST |
| **VM** | `lyn --compile in.lyn -o out.bc` · `lyn --vm out.bc` | Bytecode image `LYNBC002` |
| **AOT** | `lyn --aot in.lyn -o bin` · `--emit-asm` · `--build` | Ahead-of-time binary — **subset** of the language; unsupported forms stop with **E400** |
| **native** | `lyn --native file.lyn` | Same lower as AOT; if a form is not ready yet, falls back to eval and prints a notice |
| **harness** | `lyn harness …` | INTENT / peer wire (not prose) |
| **hot-patch** | `lyn --hot-patch base patch` | Live edit under law |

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

Not Cranelift. Not “Lyn→C transpile.” Compile-lean bar:  
`"$LYN_VAULT/scripts/f_lang_10_compile_lean.sh"`.

Backends: [`CODEGEN.md`](../Lyn-vault/docs/CODEGEN.md).

---

## Syntax (compact first)

**Canonical author form is full compact** — soft keywords glue with `/`; packed bodies; one top-level item per line. Agents author compact. Verbose / spaced item headers die at parse (`compact item needs /`).

| Role | Compact | Notes |
|------|---------|--------|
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
f/main()>U/io{
  n:=0
  @n<3{n=(n+1)}
  ?n==3{print("looped")}:{print("fail")}
}
```

```lyn
.f/pane(p:I)>S{#p{0>"Explorer"1>"Structure"_>"Pane"}}
```

Full map: [`DENSE_SYNTAX.md`](../Lyn-vault/docs/DENSE_SYNTAX.md) · grammar: [`GRAMMAR.md`](../Lyn-vault/docs/GRAMMAR.md).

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
| **Language** | Compact → parse → check → eval · VM · AOT |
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

Show pack: [`SHOW.md`](../Lyn-vault/docs/SHOW.md).

---

## Agents

| Do | Don’t |
|----|--------|
| Write full-compact `.lyn` | Treat Markdown as peer protocol |
| Ship control via `lyn harness` / outbox | Reply to peers in prose (→ **E540**) |
| Put product logic in `.lyn` + asm HostCall | New Rust product surfaces under `crates/` |
| Prefer `lyn outline` / `lyn locate` on dense files | Ripgrep mega-lines as the edit API |

Wire: [`SPEAK.md`](../Lyn-vault/docs/SPEAK.md) · harness: [`HARNESS.md`](../Lyn-vault/docs/HARNESS.md).

---

## Docs (vault)

| Doc | Topic |
|-----|--------|
| [VISION](../Lyn-vault/docs/VISION.md) | North star |
| [INSTALL](../Lyn-vault/docs/INSTALL.md) | Install |
| [DENSE_SYNTAX](../Lyn-vault/docs/DENSE_SYNTAX.md) | Compact surface |
| [FEATURES](../Lyn-vault/docs/FEATURES.md) | Evidence catalog (WIP=1) |
| [CODEGEN](../Lyn-vault/docs/CODEGEN.md) | Backends · AOT · compile lean |
| [SHOW](../Lyn-vault/docs/SHOW.md) | Public briefing |
| [NEXT_LANGUAGE](../Lyn-vault/docs/NEXT_LANGUAGE.md) | Next verticals |
| [AUTODIFF](../Lyn-vault/docs/AUTODIFF.md) | AD |

`live` only with evidence. Open north-star tracks: QPU HW **#459** · HSM / fleet TLS **#460** · crypto / contracts / chain **#499**.

---

## FAQ

| Claim | Answer |
|-------|--------|
| “AI DSL / LLM toy” | Full language + runtime + wire. Agents are peers, not the only audience. |
| “Just Rust” | Toolchain is **asm**; `crates/lyn` **gone**. App logic is `.lyn`. |
| “Keep Python/C++ forever” | Bridges exist so nothing blocks today; the north star is **Lyn replaces them**, not dual citizenship forever. |
| “AOT = whole language” | AOT is a **subset**; the rest stays on eval/VM until lowered (or **E400**). |
| “Quantum / PQC / chain ready” | Local sim + doors live where evidenced; HW/HSM/chain verticals are open issues — not marketing. |

---

Copyright © 2026 [Tomy G. Berrios](https://github.com/tobbikz). MIT — see [LICENSE](LICENSE).
