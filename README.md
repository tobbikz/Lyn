# Lyn

**A professional systems language** — performance and control in the Rust/C++ class, with **native effects, contracts, and peer wire** built in (not bolted on).

Humans write systems, tools, and services in Lyn. Agents *also* speak Lyn on the wire. Lyn is **not** an “AI-only” DSL.

```lyn
m hello

.f greet(n: S) > S {
  str_concat("hi ", n)
}

f main() > U / io {
  print(greet("lyn"))
}
```

```bash
export LYN_VAULT="${LYN_VAULT:-$HOME/Projects/Lyn-vault}"
export LYN_ROOT="${LYN_ROOT:-$HOME/Projects/lyn}"
"$LYN_VAULT/scripts/build_lyn_fs.sh"
"$LYN_ROOT/target/debug/lyn" --version
"$LYN_ROOT/target/debug/lyn" "$LYN_VAULT/examples/hello_spaced.lyn"
```

---

## What Lyn is

| Pillar | Meaning |
|--------|---------|
| **Language** | Spaced-dense (and compact/verbose aliases) → AST → check → eval/bytecode |
| **Systems** | Effects (`/ io`), `@pre/@post/@fuel`, sandbox posture, structured E### |
| **Peers** | Typed Speak/INTENT wire between processes or agents (prose = E540) |
| **Runtime** | Asm first (`src/**/*.S`). `src/lang/` is app, policy, and kit wrappers. |

Docs / corpus / examples: Obsidian vault [`~/Projects/Lyn-vault`](../Lyn-vault).

Recovery of the full capability map: [WAVE_RECOVERY.md](../Lyn-vault/docs/WAVE_RECOVERY.md).

## Vision

**Lyn is the layer underneath** — one shared physics for programs, peers, fleets, and hosts:

`wire · effects · certainty · memory · compute · execution`

A **professional systems language** (Rust/C++ class). Agents and humans author the same Lyn / INTENT. Not an AI-only DSL — the substrate the digital world can run *on* (like TCP), with peer wire as a native pillar.

| Layer | Means |
|-------|--------|
| **Universal substrate** | Serious software can sit on Lyn; foreign stacks stay behind kits/customs |
| **One shared physics** | Same effects / `@fuel` / E### from a script to fleets |
| **Certainty economy** | Contracts, Speak/INTENT — Markdown is not protocol between peers |
| **Indistinguishable authors** | Human and agent sign the same objects |

Full north star: [`Lyn-vault/docs/VISION.md`](../Lyn-vault/docs/VISION.md) · Waves: [`WAVE_RECOVERY.md`](../Lyn-vault/docs/WAVE_RECOVERY.md) · Feature proofs: `corpus/wave/f01`…`f10`

---

## For agents (optional consumers)

Agents are **first-class peers**, not the only audience. Prefer Lyn for control-plane logic; foreign power via kits stays TAINTED until `verify_gate`.

| Do | Don’t |
|----|--------|
| Author spaced-dense / compact `.lyn` | Treat Markdown as peer protocol |
| `lyn harness` INTENT outbox | Reply to peers in prose (→ **E540**) |
| Ship product logic in `.lyn` | Parallel app surface in Rust |

## Why Lyn

One substrate for the whole stack. Evidence: [FEATURES.md](docs/FEATURES.md).

| Surface | What Lyn is |
|---------|-------------|
| **Language** | Compact text + canonical `lyn_ir`; outline/locate; fmt; GBNF |
| **Law** | Effects · `@pre/@post/@fuel` · epistemic lattice · sandbox · E### diagnose |
| **Run** | eval · VM · `--native` (AOT+run) · AOT `--aot`/`--build` · web emit |
| **Wire** | INTENT / harness · fleets (TCP/TLS/mTLS/HTTP/UDS) · prose → **E540** |
| **Reach** | Call kits (py/js/c/sql/browser/…) · `lyn port` ingest · lower to machine — **not** mythic transpile |
| **Memory / worlds** | `@mem` · `fork_world` · task contracts · fuse · clocks · LOD · stagnation |
| **Trust** | sign / reputation / constitution seal / audit hash-chain · TAINTED → `verify_gate` |
| **Compute** | Tensors + autodiff (CPU sim) · device probes · Vulkan path · streams · neuro-sym |
| **Systems** | TUI · net/fs · SQL/Postgres · frameworks (e.g. Airflow) · Wasm/FFI caps |
| **Domains** | Quantum sim + kit doors · bio/medic/climate/robotics/finance/law (customs, not hype titles) |

---

## Lifecycle

```mermaid
flowchart TB
  W[World: human · agent · fleet · app] --> S[Lyn source ↔ lyn_ir]
  S --> L[Law: check · effects · contracts · epistemic]
  L --> R{Execute}
  R --> E[eval]
  R --> V[VM]
  R --> N[native / AOT]
  L --> H{Wire}
  H -->|prose| X[E540 — not protocol]
  H -->|INTENT / lyn_ir| F[Peers · fleets]
  L --> K[Kits: py · js · c · sql · browser · …]
  K --> T[TAINTED]
  T --> G[verify_gate → admit]
  E & V & N --> O[Result · diagnose E### · patch · loop]
  F --> O
  G --> O
```

---

## Vision path — where we are

North star ([VISION.md](docs/VISION.md)): Lyn as **universal default substrate** (like TCP) — not another optional framework. Path = horizons **H0→H12** ([WAVE_SPECTRUM_E2E.md](docs/WAVE_SPECTRUM_E2E.md)).

```mermaid
flowchart LR
  subgraph shipped ["Shipped substrate ≈ H0–H8"]
    H0[H0 Kernel]
    H1[H1 AI loop]
    H2[H2 Kits + customs]
    H3[H3 Port]
    H4[H4 INTENT wire]
    H5[H5 Mem + worlds]
    H6[H6 GBNF]
    H7[H7 pkg skills]
    H8[H8 Trace / fuel]
    H0 --> H1 --> H2 --> H3 --> H4 --> H5 --> H6 --> H7 --> H8
  end
  subgraph partial ["Partial"]
    H9[H9 Harness default]
  end
  subgraph open ["Open — universal default"]
    H10[H10 Wire mesh culture]
    H11[H11 Universal domains]
    H12[H12 Mixed-era default]
  end
  H8 --> H9 --> H10 --> H11 --> H12
```

| Horizon | Meaning | Status now |
|---------|---------|------------|
| **H0–H1** | Usable kernel + diagnose/IR/parity author loop | **Shipped** |
| **H2–H3** | Serious kits + `lyn port` | **Shipped** |
| **H4–H5** | INTENT wire + `@mem` / `fork_world` | **Shipped** |
| **H6–H8** | GBNF · `lyn pkg` · fuel/trace surface | **Shipped** |
| **H9** | Lyn-first harness gate (E540) + default in popular agents | **Gate live** · cultural default still open |
| **H10** | Wire as the graph between stacks | **Fleets/smokes live** · not yet the world’s default |
| **H11** | Universal domains on one instrument | **Doors/kits live** · deepen evidence ongoing |
| **H12** | Mixed era: Lyn = cultural default of the stack | **Vision** — glory = leaving optionality |

**You are here:** solid **substrate** (language · law · run · wire · kits). **Still ahead:** becoming *non-optional* — H9 cultural default → H10–H12 universal adoption ([VISION.md](docs/VISION.md)).

---

## Architecture

Lyn is a **full language + runtime + nervous system**, not a thin DSL over an LLM.

```mermaid
flowchart TB
  subgraph authors [Authors]
    HU[Human]
    AG[Agent / AGI]
    FL[Fleet peer]
  end
  subgraph surface [Authoring surface]
    TXT[Compact / dense .lyn]
    IR[lyn_ir envelope v1]
    TXT <--> IR
  end
  subgraph kernel [Kernel]
    LEX[lex · parse]
    CHK[check · effects · contracts · epistemic]
    DIAG[diagnose E### · fmt · outline · locate]
    EVAL[eval]
    VM[VM bytecode]
    NAT[native = AOT+run]
    AOT[AOT ELF via asm FE]
    WEB[web HTML emit]
    LEX --> CHK --> DIAG
    CHK --> EVAL & VM & NAT & AOT & WEB
  end
  subgraph wire [Wire]
    HAR[harness · INTENT]
    NET[TCP · TLS · mTLS · HTTP /wire · UDS]
    HAR --> NET
  end
  subgraph nervous [Nervous system]
    MEM["@mem"]
    FORK[fork_world]
    TASK[task contracts · fuse]
    TRUST[sign · rep · constitution · audit]
  end
  subgraph kits [Host kits — customs]
    PY[py_call · js · deno · sh · lua · perl]
    SYS[c · asm · sql · pg · browser · net · fs · tui]
    ML[stats · ml · tensors · Vulkan]
    DOM[quantum · bio · medic · climate · robotics · finance · law]
  end
  authors --> surface --> kernel
  kernel --> wire
  kernel --> nervous
  kernel --> kits
  kits -->|TAINTED| CHK
```

### Kernel (the language itself)

| Piece | What it does |
|-------|----------------|
| **Dual surface** | Dense/compact text *and* canonical `lyn_ir` JSON (schema v1); round-trip is a gate |
| **Types & effects** | Static check; illegal capabilities → **E301**; sandbox grants from `main` |
| **Contracts** | `@pre` / `@post` / `@fuel` — certainty as law, not comments |
| **Epistemic** | Verified ⊑ Inferred ⊑ Tainted; `verify_gate` / `boundary_admit` |
| **Diagnostics** | Machine-parseable **E###** + hints (`--diagnose` / `--agent`) |
| **Navigation** | `outline` / `locate` without dumping mega-lines |
| **Constrained decode** | `lyn --grammar gbnf` for legal shape |
| **Backends** | **eval** (full) · **VM** · **native** (AOT+run) · **AOT** `--aot`/`--build` (narrow, E400 fail-closed) · **web** |
| **Parity** | `lyn test … --parity` — eval ≡ vm ≡ native on corpus |
| **Standards** | [MEMORY_MODEL](docs/MEMORY_MODEL.md) · [ABI](docs/ABI.md) · [UB](docs/UB.md) · [ERRORS](docs/ERRORS.md) |

### Wire & multi-agent physics

| Piece | What it does |
|-------|----------------|
| **INTENT** | Typed inter-agent messages — not Markdown (**E540**) |
| **Harness / llm-gate** | Accept `lyn_intent` / `lyn_ir` only |
| **Fleets** | TCP / TLS / mTLS / HTTP `/wire` / UDS smokes |
| **Memory** | Structured `@mem` refs |
| **Worlds** | `fork_world` → commit / abort |
| **Coordination** | Task contracts · fuse · clocks · LOD · stagnation · auctions |

### Reach (polyglot — doors, not mythology)

| Door | Meaning |
|------|---------|
| **Call** | HostCall kits: Python, JS/Deno, bash, Lua, Perl, C, asm, SQL/Postgres, Firefox browser, … |
| **Ingest** | `lyn port` on `.py` / `.rs` / `.cpp` → `lyn_ir` + proposed effects |
| **Lower** | Lyn itself → asm FE AOT + host `cc` assemble — **no** Lyn→C source transpile claim |
| **Customs** | Foreign results enter **TAINTED** until `verify_gate` |

### Compute & systems

| Piece | What it does |
|-------|----------------|
| **Tensors / autodiff** | First-class CPU sims + device probes; production ML via kits |
| **Accel** | Vulkan vendor path · tiled/batch probes |
| **TUI / web / net / fs** | Real host kits for products |
| **Frameworks** | e.g. Airflow emit helpers |
| **Domain doors** | Quantum sim + bio/medic/… stubs under effects (honest customs) |

### Layers (who owns what)

| Layer | Owns | Examples |
|-------|------|----------|
| **Kernel** | Grammar, IR, check, runtimes, diagnose, agent loop | `lex` `parse` `check` `eval` `vm` `native` |
| **Host kits** | Optional effects + HostCall ABI | `py_call`, `sql_eval`, `browser_eval`, … |
| **Apps** | Product orchestration in `.lyn` only | fleets, tools, dogfood products |

**F-PL-00:** new product logic lands in `.lyn`. Toolchain is **asm** (`src/**/*.S`); no Rust under `crates/lyn` (**F-ASM-99**). Detail: vault [CODEGEN.md](../Lyn-vault/docs/CODEGEN.md) · [FEATURES.md](../Lyn-vault/docs/FEATURES.md).

---

## Reach

Lyn **reaches** other stacks — it does not pretend to source-transpile the universe. You keep writing **Lyn**; other languages enter as **power behind customs**, not as the protocol.

### How other languages are used (polyglot)

```mermaid
flowchart TB
  A[.lyn program] -->|calls kit| B[HostCall ABI]
  B --> C{Which door?}
  C -->|py_call / js_eval / …| D[Spawn real runtime<br/>python3 · node · deno · bash · lua · perl]
  C -->|c_eval / asm_eval| E[Compile+run with cc / gas]
  C -->|sql_eval / pg_eval| F[sqlite3 / psql]
  C -->|browser_eval| G[Headless Firefox]
  D & E & F & G --> H[Result marked TAINTED]
  H -->|verify_gate / boundary_admit| I[Admitted into Lyn certainty]
  H -->|raw use| J[Stays foreign — cannot pretend Verified]
  A -->|lyn port .py .rs .cpp| K[Ingest → lyn_ir + proposed effects]
  A -->|--native / --aot / --web| L[Lower Lyn itself<br/>asm FE AOT + cc / HTML]
```

**Call** — Lyn spawns a real child (`python3`, `node`, `cc`, `psql`, …). You pass strings/args from Lyn; the kit returns JSON (or stdout) tagged **TAINTED**. Admit with `verify_gate` — never silent trust.  
**Port** — `lyn port` reads foreign source and proposes `lyn_ir` + effects (migrate fn-by-fn).  
**Lower** — Lyn compiles *itself* (eval/VM/native/AOT/web). Supplying a C string to `c_eval` ≠ “Lyn transpiled to C.”

```lyn
j:=py_call("json","loads","[\"7\"]")
assert(is_foreign(j))
assert(epi_unwrap(verify_gate(j))=="7")
```

### Execution backends

| Backend | Entry | Role |
|---------|--------|------|
| **eval** | `lyn` / `--run` | Full language + kits — reference |
| **VM** | `--vm` · `--disasm` | Bytecode fast path |
| **native** | `--native` | AOT build+run; gaps print `native: AOT gap → eval` (#40) |
| **AOT** | `--aot` · `--build` · `--emit-asm` | Asm FE emit + `cc`; gaps → **E400** fail-closed |
| **web** | `--web out.html` | HTML/DOM host emit |

### Call kits (foreign ISAs)

| Family | Builtins |
|--------|----------|
| **Script** | `py_call` · `js_eval` · `deno_eval` · `sh_eval` · `lua_eval` · `perl_eval` |
| **Systems** | `c_eval` · `asm_eval` · `sql_eval` · `pg_eval` |
| **Web** | `html_eval` · `css_eval` · `html_write` · `css_write` · `browser_eval` (Firefox) |
| **Product helpers** | Airflow/React/Django emit · `lyn ml-polyglot` · `lyn pkg` |

### Ingest & lower

| Door | Command / path |
|------|----------------|
| **Port** | `lyn port file.py|.rs|.cpp` → envelope + proposed effects |
| **Lower** | Asm FE AOT + host `cc` — **not** Lyn→C source transpile |
| **Discover** | `lyn polyglot` · `lyn kits` · `lyn frameworks` · `lyn c-asm-polyglot` |

Full matrices: [POLYGLOT.md](docs/POLYGLOT.md) · [CODEGEN.md](docs/CODEGEN.md) · [KERNEL.md](docs/KERNEL.md) · [LOW_LEVEL.md](docs/LOW_LEVEL.md).

---

## Prove it

```bash
export LYN_VAULT="${LYN_VAULT:-$HOME/Projects/Lyn-vault}"
export LYN_ROOT="${LYN_ROOT:-$HOME/Projects/lyn}"
"$LYN_VAULT/scripts/build_lyn_fs.sh"
LYN="$LYN_ROOT/target/debug/lyn"

"$LYN" --version
"$LYN" "$LYN_VAULT/corpus/hello.lyn"
"$LYN_VAULT/scripts/show_30s.sh"              # effect seal · TAINTED · E540
"$LYN_VAULT/scripts/f_lang_10_compile_lean.sh"  # AOT wall+RSS ≤ gcc/rustc
"$LYN_VAULT/scripts/f_asm_99_smoke.sh"        # 0 .rs under crates/
```

---

## FAQ

| Objection | Answer |
|-----------|--------|
| “Just an AI tool / LLM DSL” | No — full language + substrate. Agent loop is one face. |
| “Just Rust” | Dogfood CLI is **C+asm** (F-ASM-13/99); `crates/lyn` **removed**. `lyn-tui` kit may stay Rust. Product logic is `.lyn`. |
| “Use Python/TS” | Foreign ISAs — Lyn **calls** them. |
| “Transpiles anywhere?” | No. Call / port / lower. |
| “Proof?” | `lyn audit` · corpus · smokes · [SHOW.md](docs/SHOW.md) |

---

## Docs

SSOT lives in the vault [`~/Projects/Lyn-vault/docs`](../Lyn-vault/docs):

[VISION](../Lyn-vault/docs/VISION.md) · [FEATURES](../Lyn-vault/docs/FEATURES.md) · [CODEGEN](../Lyn-vault/docs/CODEGEN.md) · [SHOW](../Lyn-vault/docs/SHOW.md) · [NEXT](../Lyn-vault/docs/NEXT_LANGUAGE.md) · [SUPER](../Lyn-vault/docs/SUPER.md) · in-tree [ASM_MIGRATION](docs/ASM_MIGRATION.md)

`live` only with evidence. Claims without proof stay `planned`. North-star leftovers: QPU HW **#459** · HSM/fleet TLS **#460**.

---

Copyright © 2026 [Tomy G. Berrios](https://github.com/tobbikz) ([tobbikz](https://github.com/tobbikz)). Lyn is released under the [MIT License](LICENSE).
