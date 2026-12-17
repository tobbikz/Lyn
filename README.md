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
| **Universal default** | Models, IDEs, robots, clouds speak Lyn first; Python/C++ stay foreign ISAs behind customs |
| **Certainty economy** | Skills, contracts, reputation trade in Lyn manifests |
| **One shared physics** | Same effects / `@fuel` / epistemic law — local script → fleets → worlds |
| **Indistinguishable authors** | Human, agent, and AGI sign the same object (`lyn_ir` + INTENT) |
| **Substrate, not product** | Apps (Zap, calc, demos) demonstrate; they do not define the language |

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

**Needs:** `cc` (gcc/clang). **No cargo.** Toolchain in this repo; scripts/docs/corpus in **Lyn-vault**.

```bash
# sibling layout (recommended)
export LYN_ROOT="${LYN_ROOT:-$HOME/Projects/lyn}"
export LYN_VAULT="${LYN_VAULT:-$HOME/Projects/Lyn-vault}"

"$LYN_VAULT/scripts/install.sh"
export PATH="${LYN_INSTALL_ROOT:-$HOME/.local}/bin:$PATH"

lyn --version
lyn "$LYN_VAULT/corpus/hello.lyn"
```

| Env | Default | Role |
|-----|---------|------|
| `LYN_ROOT` | `~/Projects/lyn` | This repo (`src/**/*.S`) |
| `LYN_VAULT` | `~/Projects/Lyn-vault` | Docs · corpus · pack · examples · **scripts** |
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

Asm FE (`src/front/$arch/fe.S`) is the compiler SSOT. Host `cc` only assembles/links emit.

| Mode | Command | Honesty |
|------|---------|---------|
| **eval** | `lyn file.lyn` | Full language + kits (reference) |
| **check** | `lyn --check file.lyn` | Type / effect surface |
| **fmt** | `lyn --fmt [--compact] file.lyn` | AST reprint (comments dropped) |
| **VM** | `lyn --compile in.lyn -o out.bc` · `lyn --vm out.bc` | LYNBC002 |
| **AOT** | `lyn --aot in.lyn -o bin` · `--emit-asm` · `--build` | **Narrow** surface; gaps → **E400** |
| **native** | `lyn --native file.lyn` | AOT twin; may notice `native: AOT gap → eval` (#40) |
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
  subgraph repo ["lyn (toolchain)"]
    FE[src/front fe.S]
    Host[src/host · kernel · cli]
  end
  subgraph vault ["Lyn-vault (SSOT content)"]
    Corp[corpus · examples]
    Pack[pack golds]
    Scr[scripts build / smoke]
  end
  Scr -->|build_lyn_fs.sh + cc| Bin[target/debug/lyn]
  FE --> Bin
  Host --> Bin
  Bin --> Corp
  Pack -.->|diff golds| Scr
```

Not Cranelift. Not “Lyn→C transpile.” Compile-lean bar (tiny hello wall+RSS ≤ gcc/rustc):  
`"$LYN_VAULT/scripts/f_lang_10_compile_lean.sh"`.

Backends matrix: [`CODEGEN.md`](../Lyn-vault/docs/CODEGEN.md).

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

Full map + ambiguity locks: [`DENSE_SYNTAX.md`](../Lyn-vault/docs/DENSE_SYNTAX.md) · grammar: [`GRAMMAR.md`](../Lyn-vault/docs/GRAMMAR.md).

---

## Layout (SSOT)

| Tree | Owns |
|------|------|
| **`~/Projects/lyn`** (this repo) | Toolchain only: `src/**/*.S`, `runtime/`, `std/` |
| **`~/Projects/Lyn-vault`** | Docs · corpus · pack · examples · **scripts** |

**Removed from this repo (do not revive):** `corpus/` · `docs/` · `crates/` · `pack/` · `scripts/` · `examples/`.  
Tombstones: [`Lyn-vault/crates/`](../Lyn-vault/crates/). `target/` = local build only (gitignored).

```mermaid
flowchart TB
  subgraph hard [Hard frame]
    Core[IR · check · effects]
    Trust[trust / constitution]
  end
  Exp[experimental] --> hard
  Worlds[worlds / fork] --> hard
  Phys[physics / clocks] --> hard
  ML[tensors / AD] --> Core
  Tools[harness / diagnose] --> Core
  Trust --> Core
```

Zap stays dogfood — separate product (`~/Projects/zap`).

---

## What ships

| Pillar | Reality |
|--------|---------|
| **Language** | Compact → parse → check → eval · VM · AOT |
| **Law** | Effects · `@pre/@post/@fuel` · E### · epistemic lattice |
| **Wire** | `lyn harness` INTENT · prose → **E540** · fleets |
| **Runtime** | Asm FE (`src/front` · `src/host` · `src/kernel`) — **no** Rust under `crates/` (**F-ASM-99**) |
| **Lower** | `--aot` / `--emit-asm` / `--native` = asm FE emit + host `cc` · gaps → **E400** |

---

## Prove it (measured)

```bash
# public 30s: effect seal · TAINTED · E540
"$LYN_VAULT/scripts/show_30s.sh"

# compile lean: Lyn AOT wall+RSS ≤ gcc -O2 and rustc
"$LYN_VAULT/scripts/f_lang_10_compile_lean.sh"
"$LYN_VAULT/scripts/f_lang_10b_compile_lean.sh"

# Rust zero under crates/
"$LYN_VAULT/scripts/f_asm_99_smoke.sh"

# AD / AOT / local PQC+QPU
"$LYN" "$LYN_VAULT/corpus/autodiff_ten.lyn"          # → 2
"$LYN_VAULT/scripts/f_lang_11_aot_assert_smoke.sh"
"$LYN_VAULT/scripts/f_lang_07b_local_smoke.sh"      # qpu_hw:false; #459 HW open
"$LYN_VAULT/scripts/f_lang_06c_pqc_local.sh"        # #460 HSM open
```

Show / anti-flank copy: [`SHOW.md`](../Lyn-vault/docs/SHOW.md).

---

## Agents

| Do | Don’t |
|----|--------|
| Write full-compact `.lyn` | Treat Markdown as peer protocol |
| Ship control via `lyn harness` / outbox | Reply to peers in prose (→ **E540**) |
| Put product logic in `.lyn` + asm HostCall | New Rust product surfaces under `crates/` |
| Prefer `lyn outline` / `lyn locate` on dense files | Ripgrep mega-lines as the edit API |

Wire dialect (Speak): [`SPEAK.md`](../Lyn-vault/docs/SPEAK.md) · harness: [`HARNESS.md`](../Lyn-vault/docs/HARNESS.md).

---

## Docs (vault)

| Doc | Topic |
|-----|--------|
| [VISION](../Lyn-vault/docs/VISION.md) | North star |
| [INSTALL](../Lyn-vault/docs/INSTALL.md) | Install paths |
| [DENSE_SYNTAX](../Lyn-vault/docs/DENSE_SYNTAX.md) | Compact surface |
| [FEATURES](../Lyn-vault/docs/FEATURES.md) | Evidence-backed catalog (WIP=1) |
| [CODEGEN](../Lyn-vault/docs/CODEGEN.md) | Backends · AOT · compile lean |
| [SHOW](../Lyn-vault/docs/SHOW.md) | Public post briefing |
| [ASM_MIGRATION](../Lyn-vault/docs/ASM_MIGRATION.md) | G0–G9 · Rust zero |
| [NEXT_LANGUAGE](../Lyn-vault/docs/NEXT_LANGUAGE.md) | Next verticals |
| [SUPER](../Lyn-vault/docs/SUPER.md) | Superiority bars |
| [AUTODIFF](../Lyn-vault/docs/AUTODIFF.md) | AD surface |

`live` only with evidence. North-star leftovers: QPU HW **#459** · HSM / fleet TLS **#460**.

---

## FAQ

| Claim | Honest answer |
|-------|----------------|
| “AI DSL / LLM toy” | Full language + runtime + wire. Agents are peers, not the only audience. |
| “Just Rust” | Dogfood toolchain is **asm**; `crates/lyn` **gone**. App logic is `.lyn`. |
| “Native ≡ full language” | AOT is **narrow**; unsupported → E400 or `#40` bridge notice. |
| “Quantum / PQC ready” | Local sim + OpenSSL doors live; vendor HW/HSM still open issues. |
| “Where are examples?” | `$LYN_VAULT/examples` and `$LYN_VAULT/corpus` — not in this git tree. |

---

Copyright © 2026 [Tomy G. Berrios](https://github.com/tobbikz). MIT — see [LICENSE](LICENSE).
