# Lyn

**v0.3.0 — language verticals.** Inventory closed; **F-LANG-01/02** live. Public show briefing: [SHOW.md](docs/SHOW.md).

**AI-first language + runtime (eval-first)** — agents author compact Lyn / `lyn_ir`, check effects, speak INTENT wire. Cranelift `--native` / AOT `--build` are real but **narrow** (matrix below) — not “compiled everywhere.” Foreign power (Python, JS, C, SQL, …) enters through **customs**, not as the protocol.

Lyn is built so **agents author Lyn**, not Markdown-as-source-of-truth and not a pile of one-off scripts in five languages. Humans can read it; machines prefer **compact** text and canonical **`lyn_ir`**. Agent↔agent traffic is **INTENT/wire**, not opaque model-slang or embeddings-as-protocol ([WIRE.md](docs/WIRE.md) · E540).

| | |
|--|--|
| Vision | [docs/VISION.md](docs/VISION.md) |
| Feature catalog (evidence-backed) | [docs/FEATURES.md](docs/FEATURES.md) |
| Next language verticals | [docs/NEXT_LANGUAGE.md](docs/NEXT_LANGUAGE.md) |
| Compact syntax | [docs/DENSE_SYNTAX.md](docs/DENSE_SYNTAX.md) |
| Prefer Lyn (authoring bar) | [docs/PREFER_LYN.md](docs/PREFER_LYN.md) |
| Polyglot kits | [docs/POLYGLOT.md](docs/POLYGLOT.md) |
| Spectrum / necessity spine | [docs/WAVE_SPECTRUM_E2E.md](docs/WAVE_SPECTRUM_E2E.md) |

---

## One-sentence claim (precise)

Agents write **Lyn** (compact text or `lyn_ir`); Lyn **checks effects/contracts**, runs via **eval / VM / Cranelift native**, and reaches other stacks by **calling** them (kits), **ingesting** them (`lyn port`), or **lowering Lyn itself** to machine code — not by pretending every ecosystem is a source-to-source transpile.

---

## Architecture (kernel ≠ kits ≠ apps)

| Layer | Owns | Examples |
|-------|------|----------|
| **Kernel** | Grammar, AST/`lyn_ir`, check, eval, VM, Cranelift native/AOT, format, diagnose, agent loop | `lex` `parse` `check` `eval` `vm` `agent` language builtins |
| **Host kits** | Optional effects + HostCall ABI; foreign runtimes behind customs | `py_call`, `js_eval`, `c_eval`, `sql_eval`, `browser_eval`, net/fs/tui/… |
| **Apps** | Product orchestration in `.lyn` | [Zap](https://github.com/tobbikz/Zap) DB Studio, `examples/calc`, corpus dogfood |

**Lyn is the product.** Zap and other apps **demonstrate** the law; they do not define the language ([KERNEL.md](docs/KERNEL.md) · ADR [0004](docs/adr/0004-kit-layering.md)).

**F-PL-00 — Rust sealed for apps:** new app/agent/product logic lands in `.lyn`. Rust is the **sealed implementation** of `lync` / runtime / HostCall kits — not a parallel product surface ([PREFER_LYN.md](docs/PREFER_LYN.md) · [AGENTS.md](AGENTS.md)).

Design referents: Stroustrup discipline ([DESIGN_STROUSTRUP.md](docs/DESIGN_STROUSTRUP.md)) · Hopper/Thompson tooling ([DESIGN_HOPPER_THOMPSON.md](docs/DESIGN_HOPPER_THOMPSON.md)).

```
INTENT / agent / human
        │
        ▼
   Lyn source  ←→  lyn_ir (schema v1 envelope)
        │
        ▼
   check + effects + @pre/@post/@fuel + epistemic
        │
        ├─► eval  ─┐
        ├─► VM    ─┼─► parity corpus (eval ≡ vm ≡ native core)
        └─► Cranelift native / AOT / --build (ELF + lyn_rt.c)
                │
                ├─► HostCall kits → python3 / node / cc / psql / … → TAINTED → verify_gate
                └─► fleet wire (TCP / TLS / mTLS / HTTP / UDS) — lyn_intent / lyn_ir only
```

---

## Dual surface: compact text + `lyn_ir`

Every Lyn unit is both:

1. **Dense / compact text** — preferred agent authoring (`m/name`, packed bodies, one item/line). Indentation is **not** semantic. Spaced dense still parses and may coexist. `lyn --fmt --compact`.
2. **Canonical AST/IR** — JSON envelope `{ "lyn_ir": 1, "module": … }` (`IR_SCHEMA_VERSION = 1`). Agents edit IR; pretty-print with `--from-ir`. Round-trip is a compatibility gate ([adr/0001-ir-schema.md](docs/adr/0001-ir-schema.md)).

Not S-expr primary. Not opaque bytecode as source of truth. Inter-agent wire is IR/INTENT — **not** prose ([HARNESS.md](docs/HARNESS.md)).

Navigate packed modules without dumping mega-lines:

```bash
lyn outline path/to/mod.lyn
lyn locate fn_name path/to/mod.lyn
```

Constrained decoding: `lyn --grammar gbnf` exports grammar for LLM decode; invalid shape → reject ([GRAMMAR.md](docs/GRAMMAR.md)).

---

## Why Lyn (vs “just use Python / Rust / Markdown”)

| Need any serious multi-agent stack already remends with prompts | Lyn makes it **law** |
|----------------------------------------------------------------|----------------------|
| Typed wire between agents (budget, reply shape, structured fail) | `lyn_intent` / handshake / provenance / quotas |
| Foreign tools/RAG/SQL/FFI don’t silently poison certainty | Epistemic lattice: `Verified ⊑ Inferred ⊑ Tainted`; `verify_gate` |
| Capabilities are real, not policy-in-prose | Effects `! io/fs/net/…` enforced at check+runtime |
| Shared graph memory, not paste-the-context | `@mem` / `mem_put` / `mem_get` |
| Speculative dry-run before commit | `fork_world` → commit/abort |
| Only legal AST | GBNF + IR + check |
| Skills discoverable by contract | `lyn pkg` manifests (`@pre`/`@post`, cost, effects) |
| Debug certainty, not only CPU | `lyn --trace` (fuel / certainty / wall) |

RAG + IDE chat give prose and faith. Lyn is the **substrate**: speak, delegate, verify, and execute in one object ([WAVE_SPECTRUM_E2E.md](docs/WAVE_SPECTRUM_E2E.md) necessity spine).

---

## Polyglot — what we claim (and what we do not)

### Honest model

Lyn does **not** claim “transpile Lyn → every language.” That slogan is false for every serious language and we refuse it.

What ships:

| Door | Meaning | Evidence |
|------|---------|----------|
| **Author in Lyn** | Types, effects, contracts, IR under one checker | corpus + `lyn check` |
| **Call** | Real runtimes via kits: `py_call`, `js_eval`, `deno_eval`, `sh_eval`, `lua_eval`, `perl_eval`, `c_eval`, `asm_eval`, `sql_eval` / `pg_eval`, `browser_eval`, Airflow emit, … | [POLYGLOT.md](docs/POLYGLOT.md) · `lyn polyglot` · `lyn kits` |
| **Ingest** | `lyn port` on `.py` / `.rs` / `.cpp` → `lyn_ir` + proposed effects / privacy / `@fuel` | [PORT_WRAP.md](docs/PORT_WRAP.md) · [PORT_CPP.md](docs/PORT_CPP.md) |
| **Emit / lower** | Lyn itself → Cranelift JIT/AOT, `--emit-asm`, `--emit-obj`, `--build` (link `runtime/lyn_rt.c`) | [LOW_LEVEL.md](docs/LOW_LEVEL.md) · [CODEGEN.md](docs/CODEGEN.md) |
| **Equivalence** | Cross-language oracles (`lyn equiv`) | [EQUIV.md](docs/EQUIV.md) |

```
.lyn authoring ──► HostCall kit ──► python3/node/cc/… (capped child) ──► TAINTED ──► verify_gate
```

Two distinct low-level doors ([LOW_LEVEL.md](docs/LOW_LEVEL.md)):

```
A) Polyglot C/asm (like py_call):  .lyn --c_eval/asm_eval--> cc/gas --> TAINTED
B) Native lower (Lyn itself):      .lyn --Cranelift--> ELF / .s listing / --build
```

**No Lyn→C source transpile** as a product claim. You supply C strings for `c_eval`; Lyn lowers **itself** to machine via Cranelift.

Foreign results are **TAINTED** until an explicit Lyn `verify_gate` / boundary admit ([EPISTEMIC.md](docs/EPISTEMIC.md) · [BOUNDARY.md](docs/BOUNDARY.md)). Tensor sims ≠ production ML; real ML libs enter via polyglot (`lyn ml-polyglot`) — [adr/0006](docs/adr/0006-stats-ml-kits.md).

---

## Execution & parity (honest matrix — v0.3.0)

| Path | Role | Honesty (measured) |
|------|------|--------------------|
| **eval** | Reference interpreter | Full language + kits surface |
| **VM** | Bytecode (`--vm`, `--disasm`) | Core compute OK; re-verify contracts/`@pre` before claiming full parity |
| **native** | Cranelift JIT (`--native`) | Self-recursion + Str path fixed (#35/#38); `lyn test … --parity` diffs **eval ≡ vm ≡ native**. Remaining gaps **skip** or bridge with #40 stderr notice — not false greens |
| **AOT** | `--emit-obj` / `--emit-asm` / `--build <out> <file>` | Narrow surface: Int/`print`/Str/records + **self-recursion dense-if** (F-LANG-01). Unsupported builtins / `for`/`return` → honest **E400** + hint (F-LANG-02). Not full-language AOT |

Core bar for agents: **eval ≡ vm ≡ native** on corpus via `lyn test … --parity`. AOT is a **narrow** lower; see [CODEGEN.md](docs/CODEGEN.md). Post-0.3 themes: [NEXT_LANGUAGE.md](docs/NEXT_LANGUAGE.md). Perf work is measured (F-TL-16…19) — not ideology.

Standards surface: [MEMORY_MODEL.md](docs/MEMORY_MODEL.md) · [ABI.md](docs/ABI.md) · [UB.md](docs/UB.md) · [ERRORS.md](docs/ERRORS.md) (`E###` + hints, machine-parseable).

---

## AI-as-author loop (what “AI-first” means)

Pasting `.lyn` strings without diagnose/IR **does not** count as AI-first use ([ai-first.md](docs/ai-first.md)):

```text
intent → --diagnose (E###) → --ir-envelope → edit IR/source → --from-ir / --fmt
       → --run + --vm (parity) → optional --agent report
```

| Gate | Behavior |
|------|----------|
| `lyn harness` | Accepts only `lyn_intent` / `lyn_ir`; **rejects Markdown as wire** (`E540`) |
| `lyn llm-gate` | Vendor-agnostic prompt / GBNF / schema / check (+ OpenAI-shaped adapter) |
| Sandbox | Runtime grants from `main` effects; FFI time/mem caps (`run_capped`, Wasm limits) |

Anti-goals for kernel: ambiguous macros, significant whitespace, aesthetic sugar as protocol, friendly prose-only diagnostics.

---

## What you get (live — evidence or it isn’t shipped)

Status is only **`live`** or **`planned`** in [FEATURES.md](docs/FEATURES.md). Listing ≠ done. WIP=1: one vertical slice at a time.

### AI-as-author
- Compact preferred surface · outline/locate · `@pre`/`@post`/`@fuel`
- Effect system (`io`/`fs`/`net`/`async`/`tui`/`rea`/`stats`/`ml`/`quantum`/…)
- Structured **E###** diagnose · GBNF export · harness gate

### Inter-agent nervous system
- `lyn_ir` + INTENT / handshake / provenance / quotas
- Shared `@mem`, epistemic tags, `fork_world` / merge / scars
- Fleet wire: TCP / TLS / mTLS / HTTP `/wire` / UDS; non-Lyn peers rejected
- Task contracts, fuse, LOD, reputation, constitution seal, audit hash-chain

### Polyglot + frameworks
- Python / Node / Deno / bash / Lua / Perl / HTML/CSS / Firefox browser / C / asm children
- SQL (sqlite) + Postgres kits (not Zap-owned)
- Framework helpers (e.g. `af_dag_write` Airflow) · `lyn frameworks`
- `lyn port` Python/Rust/C++ · gradual wrap · `lyn pkg` skill manifests

### Compute & systems
- Tensors + autodiff (CPU; device probes; vendor Vulkan path) · kernel fusion · tool streams
- Neuro-symbolic bridge · probabilistic sample builtins
- Cranelift native / AOT / `lyn_rt.c` · layered IR (`lyn layered-ir`)
- Quantum effect + CPU sim (≤3 qubits) — kit doors only; not a hardware claim — [QUANTUM.md](docs/QUANTUM.md)

Full close-one-by-one catalog with corpus paths: **[docs/FEATURES.md](docs/FEATURES.md)**.

---

## FAQ / anticipated objections

**“It’s just another language written in Rust.”**  
The *toolchain* is Rust today (`lync`). That is intentional and **not** a vision milestone to rewrite into C ([WAVE_SPECTRUM_E2E.md](docs/WAVE_SPECTRUM_E2E.md) — *Toolchain host*). Glory is Lyn as substrate (wire, effects, epistemic, native lower) — not the host language of the compiler. Real bootstrap endgame is **Lyn compiles Lyn**, with C/native as backend. Agents do not open Rust to ship product logic (**F-PL-00**).

**“Why not just Python / TypeScript for agents?”**  
Those are excellent *foreign ISAs*. They do not give you typed inter-agent wire, effect law, TAINTED customs, IR round-trip, or Markdown-reject harness as a single object. Lyn **calls** them; it does not replace every library.

**“So it translates to any language?”**  
**Reach**, not mythic transpile. Call (kits) · ingest (`port`) · lower Lyn to machine (Cranelift). Claiming universal source-to-source would be dishonest; we document the doors instead ([POLYGLOT.md](docs/POLYGLOT.md) · [LOW_LEVEL.md](docs/LOW_LEVEL.md)).

**“AI hype wrapper / Mojo clone / LLM DSL.”**  
Tensors/autodiff exist with **named limits** (CPU sim storage — not PyTorch). Production ML is via **polyglot kits** (`lyn ml-polyglot` / `py_call`), not “sim tensors = training stack.” Constrained decode and harness are **engineering gates** with corpus evidence (`E540`, GBNF). Demo: `./scripts/show_30s.sh`.

**“Does Lyn make LLMs faster (tokens/s)?”**  
**No** decoder tok/s — that is the inference runtime (vLLM, GPU, batching, quantization). Lyn raises **effective agent throughput**: useful work per turn via **machine-checkable wire** and **fewer retries** (GBNF + harness `E540` rejects invalid replies; `outline` / `locate` / `--diagnose` for one-shot patches). Bytes are **secondary**: `scripts/agent_throughput_bench.sh` measures compact 3-turn wire vs chatty prose (`ratio_wire_over_prose` **&lt; 0.5**, `e540_markdown_rejected`). North-star KPIs: issue #49.

**“Effects/epistemic are just types cosplay.”**  
Check rejects illegal effects (**E301**); runtime sandbox grants from `main`; foreign values enter **TAINTED**; `verify_gate` / `boundary_admit` are explicit. Prove in 30s: `./scripts/show_30s.sh` · corpus `contracts.lyn`, `epistemic.lyn`, `sandbox.lyn`, `boundary.lyn`.

**“Zap is Lyn / Lyn is a DB IDE.”**  
No. Zap is dogfood in a **separate repo**. Lyn core has no Studio SQL product surface (ADR 0004). Measure Lyn by language parity + agent IR/diagnose gates + multi-app corpus — not by one IDE FILEMAP.

**“Show me proof, not vision.”**  
`lyn audit` · [features_audit.toml](docs/features_audit.toml) · `corpus/` · `scripts/*_smoke.sh` · `tests/agent_contract.rs`. Status without evidence stays `planned`.

**“Markdown is fine as the agent protocol.”**  
Harness disagrees: prose inbox → **E540**. Humans may speak NL to Cursor; agent↔agent outbox is wire ([HARNESS.md](docs/HARNESS.md)).

---

## Install

```bash
# Unix
curl -fsSL https://raw.githubusercontent.com/tobbikz/lyn/main/scripts/install.sh | bash
export PATH="$HOME/.local/bin:$PATH"
lyn --version                    # must match the release you expect (anti-stale)
```

```powershell
# Windows
irm https://raw.githubusercontent.com/tobbikz/lyn/main/scripts/install.ps1 -OutFile install-lyn.ps1
.\install-lyn.ps1
```

**One minute after install / clone:**

```bash
lyn examples/hello.lyn           # needs a clone or copied examples/
lyn harness corpus/harness/inbox_markdown.txt   # expect E540
./scripts/show_30s.sh            # E301 + TAINTED + E540 + version
```

Details: [docs/INSTALL.md](docs/INSTALL.md) · [docs/SHOW.md](docs/SHOW.md). From a clone:

```bash
cargo build -p lync --bin lyn    # bootstrap once
lyn make && lyn make install     # branded build → ~/.local/bin/lyn
./scripts/install_version_smoke.sh
```

If a mid-feature tree is broken, use last good `target/debug/lyn`. Soften PATH lyn when testing in-tree features (`LYN=./target/debug/lyn`).

---

## Quick start

```bash
lyn examples/hello.lyn
lyn --check examples/hello.lyn
lyn test corpus/hello.lyn
lyn test corpus/hello.lyn --parity
lyn --fmt --compact examples/hello.lyn
lyn outline examples/hello.lyn
lyn --ir-envelope examples/hello.lyn
lyn --diagnose examples/hello.lyn
lyn audit
lyn polyglot
lyn kits
lyn harness corpus/harness/inbox_intent.json   # ok
lyn harness corpus/harness/inbox_markdown.txt  # E540
```

**Compact sketch** (preferred agent style):

```lyn
m/hello
.f/greet(n:S)>S{str_concat("hi ",n)}
f/main()>U/io{print(greet("lyn"))}
```

Zap product (separate repo):

```bash
lyn ~/Projects/zap/app/main.lyn
# or: export ZAP_ROOT=~/Projects/zap/app
```

Self-check Prefer-Lyn bar:

```bash
./scripts/prefer_lyn_selfcheck.sh
```

---

## Repo map

| Path | Role |
|------|------|
| `crates/lyn` | Language core (lib) |
| `crates/lync` | CLI binary `lyn` |
| `crates/lyn-tui` | TUI kit (re-exported builtins) |
| `corpus/` | Regression / feature dogfood (`.lyn`) |
| `std/` · `deps/` | Lyn stdlib packs + vendored packages |
| `runtime/` | `lyn_rt.c` and native link pieces |
| `scripts/` | Smokes that back `live` features |
| `pack/` | Wire kinds, llm-gate packs, org template |
| `docs/` | Vision, ADRs, feature evidence |
| `docs/features_audit.toml` | Machine audit map for `lyn audit` |

---

## Docs index

| Topic | Doc |
|-------|-----|
| Vision / planetary | [VISION.md](docs/VISION.md) · [PLANETARY.md](docs/PLANETARY.md) |
| Spectrum spine | [WAVE_SPECTRUM_E2E.md](docs/WAVE_SPECTRUM_E2E.md) |
| Dense / compact | [DENSE_SYNTAX.md](docs/DENSE_SYNTAX.md) |
| IR · errors · harness | [adr/0001-ir-schema.md](docs/adr/0001-ir-schema.md) · [ERRORS.md](docs/ERRORS.md) · [HARNESS.md](docs/HARNESS.md) |
| INTENT · mem · contracts | [INTENT.md](docs/INTENT.md) · [MEM.md](docs/MEM.md) · [CONTRACTS.md](docs/CONTRACTS.md) |
| Epistemic · boundary | [EPISTEMIC.md](docs/EPISTEMIC.md) · [BOUNDARY.md](docs/BOUNDARY.md) |
| Polyglot · low-level | [POLYGLOT.md](docs/POLYGLOT.md) · [LOW_LEVEL.md](docs/LOW_LEVEL.md) |
| Tensors · kernel | [TENSORS.md](docs/TENSORS.md) · [KERNEL.md](docs/KERNEL.md) |
| Memory / ABI / UB | [MEMORY_MODEL.md](docs/MEMORY_MODEL.md) · [ABI.md](docs/ABI.md) · [UB.md](docs/UB.md) |
| Progress | [PROGRESS.md](docs/PROGRESS.md) |
| Language next (post-inventory) | [NEXT_LANGUAGE.md](docs/NEXT_LANGUAGE.md) |
| QA campaign (historical briefing) | [QA_CAMPAIGN_2026-12.md](docs/QA_CAMPAIGN_2026-12.md) |
| Domains (wire · quantum · bio · medic · …) | [DOMAINS.md](docs/DOMAINS.md) · [QUANTUM_ROADMAP.md](docs/QUANTUM_ROADMAP.md) · [QUANTUM_LATER.md](docs/QUANTUM_LATER.md) |
| Quantum honesty | CPU sim + kit doors only — **not** a “quantum language” marketing claim; real QPU / complete PQC = north star [#459](https://github.com/tobbikz/Lyn/issues/459)/[#460](https://github.com/tobbikz/Lyn/issues/460) |
| Public show / anti-flank | [SHOW.md](docs/SHOW.md) · `scripts/show_30s.sh` · `scripts/agent_throughput_bench.sh` |

---

**Lyn is the product.** Apps and fleets demonstrate the law; they do not replace it. Claims without corpus/script evidence are not `live`.
