# Lyn

## EVERYTHING RUNS WITH LYN

Stop bolting certainty onto prompts. Stop trusting foreign code because the README said so. Stop speaking five languages and hoping the agents agree.

**Lyn is the layer underneath** — one shared physics for programs, peers, fleets, and hosts: wire · effects · certainty · memory · compute · execution.  
You don’t re-choose it every morning. The stack runs *on* it. Humans and machines sign the **same object** (`lyn_ir` + INTENT). Python / C++ / SQL stay power behind customs. Markdown is not wire.

```lyn
m/hello
.f/greet(n:S)>S{str_concat("hi ",n)}
f/main()>U/io{print(greet("lyn"))}
```

```bash
curl -fsSL https://raw.githubusercontent.com/tobbikz/lyn/main/scripts/install.sh | bash
export PATH="$HOME/.local/bin:$PATH"
lyn --version && lyn examples/hello.lyn && ./scripts/show_30s.sh   # needs a clone for examples/
```

---

## Why Lyn

One substrate for the whole stack — not a niche AI gadget. Evidence: [FEATURES.md](docs/FEATURES.md).

| Surface | What Lyn is |
|---------|-------------|
| **Language** | Compact text + canonical `lyn_ir`; outline/locate; fmt; GBNF |
| **Law** | Effects · `@pre/@post/@fuel` · epistemic lattice · sandbox · E### diagnose |
| **Run** | eval · VM · Cranelift native · AOT `--build` · web emit |
| **Wire** | INTENT / harness · fleets (TCP/TLS/mTLS/HTTP/UDS) · prose → **E540** |
| **Reach** | Call kits (py/js/c/sql/browser/…) · `lyn port` ingest · lower to machine — **not** mythic transpile |
| **Memory / worlds** | `@mem` · `fork_world` · task contracts · fuse · clocks · LOD · stagnation |
| **Trust** | sign / reputation / constitution seal / audit hash-chain · TAINTED → `verify_gate` |
| **Compute** | Tensors + autodiff (CPU sim) · device probes · Vulkan path · streams · neuro-sym |
| **Systems** | TUI · net/fs · SQL/Postgres · frameworks (e.g. Airflow) · Wasm/FFI caps |
| **Domains** | Quantum sim + kit doors · bio/medic/climate/robotics/finance/law (customs, not hype titles) |

---

## Lifecycle

How the world moves through Lyn — write once, check as law, then run, speak, or reach out:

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

Same physics whether you’re shipping a TUI, a fleet hop, or a foreign call. Patch with **E###** + IR — not another essay in chat ([VISION.md](docs/VISION.md)).

---

## Architecture

```mermaid
flowchart TB
  subgraph product [Lyn]
    KERN[Kernel: lex parse check eval VM native AOT diagnose]
    IR[lyn_ir schema v1]
    KERN --- IR
  end
  subgraph kits [Host kits — customs]
    PY[py / js / c / sql / browser / net / fs / tui / …]
  end
  subgraph apps [Anything in .lyn]
    APP[products · fleets · corpus · your stack]
  end
  product --> kits
  product --> apps
  kits -->|TAINTED| product
```

| Layer | Owns |
|-------|------|
| **Kernel** | Grammar, IR, check, runtimes, diagnose |
| **Kits** | Foreign power behind HostCall |
| **Apps** | Whatever you build in `.lyn` |

---

## Reach

```mermaid
flowchart LR
  L[.lyn] -->|call| R[python / node / cc / psql / …]
  L -->|port| I[lyn_ir + proposals]
  L -->|lower| M[Cranelift JIT / AOT ELF]
  R --> T[TAINTED]
  T --> V[verify_gate]
```

| Backend | Role |
|---------|------|
| **eval** | Full surface |
| **VM** | Bytecode fast path |
| **native** | Cranelift JIT — corpus parity with eval/VM |
| **AOT** | `--build` ELF — narrow surface; gaps fail closed (**E400**) |

[CODEGEN.md](docs/CODEGEN.md) · [POLYGLOT.md](docs/POLYGLOT.md) · [LOW_LEVEL.md](docs/LOW_LEVEL.md)

---

## Prove it

```bash
lyn --version
lyn examples/hello.lyn
lyn harness corpus/harness/inbox_markdown.txt   # E540
./scripts/show_30s.sh                           # E301 + TAINTED + E540
lyn audit                                       # live ⇔ evidence
```

```bash
cargo build -p lync --bin lyn && lyn make install
```

---

## FAQ

| Objection | Answer |
|-----------|--------|
| “Just an AI tool / LLM DSL” | No — substrate for programs, wire, hosts, and fleets. Agent loop is one face. |
| “Just Rust” | Toolchain is Rust; **product logic is `.lyn`**. Endgame: Lyn compiles Lyn. |
| “Use Python/TS” | Foreign ISAs — Lyn **calls** them; they don’t give this physics as one object. |
| “Transpiles anywhere?” | No. Call / port / lower. |
| “Zap?” | Separate dogfood repo. |
| “Proof?” | `lyn audit` · corpus · smokes · [SHOW.md](docs/SHOW.md) |

---

## Docs

[VISION](docs/VISION.md) · [FEATURES](docs/FEATURES.md) · [DENSE](docs/DENSE_SYNTAX.md) · [WIRE](docs/WIRE.md) · [HARNESS](docs/HARNESS.md) · [ERRORS](docs/ERRORS.md) · [PREFER_LYN](docs/PREFER_LYN.md) · [NEXT](docs/NEXT_LANGUAGE.md) · [INSTALL](docs/INSTALL.md) · [SHOW](docs/SHOW.md)

`live` only with evidence. Claims without proof stay `planned`.
