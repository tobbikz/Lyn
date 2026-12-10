# Lyn

**EVERYTHING RUNS WITH LYN** — the shared physics underneath: wire, effects, certainty, memory, compute, and execution.  
Like TCP: the stack runs *on* it. Humans, agents, fleets, and apps author the **same object** (`lyn_ir` + INTENT). Python / C++ / SQL / Markdown are not the protocol — foreign ISAs behind customs, or rejected as wire.

```lyn
m/hello
.f/greet(n:S)>S{str_concat("hi ",n)}
f/main()>U/io{print(greet("lyn"))}
```

```bash
curl -fsSL https://raw.githubusercontent.com/tobbikz/lyn/main/scripts/install.sh | bash
export PATH="$HOME/.local/bin:$PATH"
# clone for examples, then:
lyn --version && lyn examples/hello.lyn && ./scripts/show_30s.sh
```

---

## Why Lyn

Lyn is the **substrate**, not a single-purpose AI tool. One language + runtime for programs, peers, and hosts — with evidence in [FEATURES.md](docs/FEATURES.md).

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
| **Domains** | Quantum sim + kit doors · bio/medic/climate/robotics/finance/law stubs (customs, not hype titles) |

Apps like [Zap](https://github.com/tobbikz/Zap) **dogfood** the law; they do not define it (ADR 0004). Product logic stays `.lyn` (**F-PL-00**).

---

## Lifecycle

```mermaid
flowchart LR
  A[Intent / human / peer] --> B[Lyn source ↔ lyn_ir]
  B --> C[check · effects · contracts]
  C --> D{run}
  D --> E[eval]
  D --> F[VM]
  D --> G[native / AOT]
  C --> H[harness wire]
  H -->|prose| X[E540 reject]
  H -->|INTENT| I[fleet / peer]
  C --> J[HostCall kits]
  J --> K[TAINTED]
  K --> L[verify_gate]
```

Author → check → run / wire / kits. Diagnose **E###** → patch IR/source → re-run. Same loop for humans and machines ([ai-first.md](docs/ai-first.md) is the authoring bar, not the ceiling — [VISION.md](docs/VISION.md)).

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
  subgraph apps [Apps in .lyn]
    ZAP[Zap · arcade · corpus · your fleet]
  end
  product --> kits
  product --> apps
  kits -->|TAINTED| product
```

| Layer | Owns |
|-------|------|
| **Kernel** | Grammar, IR, check, runtimes, diagnose |
| **Kits** | Foreign power behind HostCall |
| **Apps** | Product orchestration in `.lyn` |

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
