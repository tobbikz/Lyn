# Lyn

**Everything serious runs on Lyn underneath** — the shared physics (wire, effects, certainty, execution) the way the stack runs on TCP: you don’t re-pick it every morning.  
Agents, humans, fleets, and apps author the **same object** (`lyn_ir` + INTENT). Python/C++/SQL/Markdown aren’t the protocol — they’re foreign ISAs (or rejected as wire). Not a chat dialect.

`v0.3.x` is that substrate **shipping eval-first** (native/AOT real but narrow) — glory = leaving optionality, not another LLM DSL. [vision](docs/VISION.md) · [show](docs/SHOW.md) · [features](docs/FEATURES.md)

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

## Why Lyn (30 seconds)

Lyn aims to be **default infrastructure** for software written and operated by machines — like TCP: you don’t “pick” it every morning ([VISION.md](docs/VISION.md)). Today that means a shipped substrate with evidence; glory is leaving optionality, not shipping another LLM DSL.

| Prompt / Markdown / five-language pile | Lyn makes it **shared physics** |
|----------------------------------------|----------------------------------|
| Agent replies are prose hope | INTENT / `lyn_ir` only — prose → **E540** |
| Foreign Python/SQL silently “trusted” | Kits return **TAINTED** until `verify_gate` |
| Capabilities = README policy | Effects checked + sandboxed (`E301`) |
| “Fix it” = another chat turn | `--diagnose` **E###** + IR round-trip |
| “Compile somewhere somehow” | **eval ≡ vm ≡ native** on corpus; AOT is **narrow** |

Not decoder tok/s. Effective throughput = machine-checkable wire + fewer retries ([KPI](scripts/agent_throughput_bench.sh)).  
Not mythic transpile. **Call** kits · **ingest** `port` · **lower** Cranelift.  
Not Zap. Zap is [dogfood](https://github.com/tobbikz/Zap); Lyn is the substrate (ADR 0004).

---

## Lifecycle (agent turn)

```mermaid
flowchart LR
  A[Intent / human] --> B[Lyn source ↔ lyn_ir]
  B --> C[check · effects · contracts]
  C --> D{run}
  D --> E[eval]
  D --> F[VM]
  D --> G[native / AOT]
  C --> H[harness wire]
  H -->|prose| X[E540 reject]
  H -->|INTENT| I[peer / fleet]
  C --> J[HostCall kits]
  J --> K[TAINTED]
  K --> L[verify_gate]
```

**AI-first loop:** diagnose → edit IR/source → fmt → run/parity → optional `--agent`.  
Pasting strings without diagnose/IR does **not** count ([ai-first.md](docs/ai-first.md)).

---

## Architecture

```mermaid
flowchart TB
  subgraph product [Lyn product]
    KERN[Kernel: lex parse check eval VM native AOT diagnose]
    IR[lyn_ir schema v1]
    KERN --- IR
  end
  subgraph kits [Host kits — customs]
    PY[py_call / js / c / sql / browser / …]
  end
  subgraph apps [Apps in .lyn]
    ZAP[Zap · arcade · corpus]
  end
  product --> kits
  product --> apps
  kits -->|TAINTED| product
```

| Layer | Owns |
|-------|------|
| **Kernel** | Grammar, IR, check, runtimes, diagnose |
| **Kits** | Foreign power behind HostCall |
| **Apps** | Product logic in `.lyn` only (**F-PL-00** — Rust sealed for apps) |

---

## Reach (not “transpile to everything”)

```mermaid
flowchart LR
  L[.lyn] -->|call| R[python / node / cc / psql / …]
  L -->|port| I[lyn_ir + proposals]
  L -->|lower| M[Cranelift JIT / AOT ELF]
  R --> T[TAINTED]
  T --> V[verify_gate]
```

| Backend | Honesty |
|---------|---------|
| **eval** | Full surface |
| **VM** | Fast path; core compute |
| **native** | `lyn test --parity` → eval ≡ vm ≡ native |
| **AOT** | Narrow (`--build`); `for`/`return` fail-closed **E400** |

Details: [CODEGEN.md](docs/CODEGEN.md) · [POLYGLOT.md](docs/POLYGLOT.md) · [LOW_LEVEL.md](docs/LOW_LEVEL.md)

---

## Prove it (60s)

```bash
lyn --version
lyn examples/hello.lyn
lyn harness corpus/harness/inbox_markdown.txt   # E540
./scripts/show_30s.sh                           # E301 + TAINTED + E540
./scripts/agent_throughput_bench.sh             # ratio < 0.5 + e540
lyn audit                                       # live ⇔ evidence
```

```bash
# from clone
cargo build -p lync --bin lyn && lyn make install
```

---

## FAQ (short)

| Objection | Answer |
|-----------|--------|
| “Just Rust” | Toolchain is Rust; **product logic is `.lyn`**. Endgame: Lyn compiles Lyn. |
| “Use Python/TS” | Great foreign ISAs — Lyn **calls** them; they don’t give wire + effects + E540 as one object. |
| “Transpiles anywhere?” | No. Call / port / lower — doors, not mythology. |
| “Mojo / AI DSL” | Tensors = CPU sim; ML via kits. Gates have corpus evidence. |
| “Faster tok/s?” | No. Fewer retries + checkable wire. |
| “Types cosplay?” | `./scripts/show_30s.sh` |
| “Zap?” | Separate repo. |

Full show copy: [SHOW.md](docs/SHOW.md)

---

## Docs

[VISION](docs/VISION.md) · [FEATURES](docs/FEATURES.md) · [DENSE](docs/DENSE_SYNTAX.md) · [WIRE](docs/WIRE.md) · [HARNESS](docs/HARNESS.md) · [ERRORS](docs/ERRORS.md) · [PREFER_LYN](docs/PREFER_LYN.md) · [NEXT](docs/NEXT_LANGUAGE.md) · [INSTALL](docs/INSTALL.md)

`live` only with evidence (`features_audit.toml` · `corpus/` · `scripts/*_smoke.sh`). Claims without proof stay `planned`.
