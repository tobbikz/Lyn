# Lyn

**AI-first language + runtime** — one surface any model can author, check, wire, and run; foreign power (Python, JS, C, SQL, frameworks, …) enters through customs, not as the protocol.

Lyn is built so **agents write Lyn**, not Markdown-as-source-of-truth and not a pile of one-off scripts in five languages. Humans can read it; machines prefer **compact** text and canonical **`lyn_ir`**.

| | |
|--|--|
| Vision | [docs/VISION.md](docs/VISION.md) |
| Feature catalog (evidence-backed) | [docs/FEATURES.md](docs/FEATURES.md) |
| Compact syntax | [docs/DENSE_SYNTAX.md](docs/DENSE_SYNTAX.md) |
| Polyglot kits | [docs/POLYGLOT.md](docs/POLYGLOT.md) |
| Prefer Lyn (authoring bar) | [docs/PREFER_LYN.md](docs/PREFER_LYN.md) |

---

## Why Lyn

**One authoring dialect for AIs.** Compact Lyn (`m/name`, packed bodies, `lyn --fmt --compact`) maximizes meaning per token. Agents also edit **`lyn_ir`** (typed JSON AST envelope) and talk over **`lyn_intent`** — not free-form Markdown wire ([HARNESS.md](docs/HARNESS.md)).

**Reach every stack without rewriting the world.** Lyn does **not** claim “transpile Lyn → every language.” It does something more useful for agents:

1. **Author in Lyn** (types, effects, contracts, IR).
2. **Call** real runtimes via kits: `py_call`, `js_eval`, `c_eval`, `sql_eval`, Airflow emit, browser, …
3. **Ingest** existing code with `lyn port` (Python / Rust / C++ → `lyn_ir` + effect proposals).
4. **Emit** native paths when needed (`--emit-asm`, `--emit-obj`, `--build`).

Foreign results are **TAINTED** until `verify_gate` — Lyn keeps effects, certainty, and wire under one law.

**Zap is dogfood, not the product.** The language/runtime is Lyn. [Zap](https://github.com/tobbikz/Zap) (DB Studio) is a large Lyn app that proves the bar.

---

## What you get (live)

### AI-as-author
- **Compact** preferred surface + spaced dense (they coexist) · [DENSE_SYNTAX.md](docs/DENSE_SYNTAX.md)
- **`lyn outline` / `lyn locate`** — navigate packed modules without mega-line dumps
- **`@pre` / `@post` / `@fuel`**, effect system (`/io,/fs,/net,…`), structured **E###** diagnose
- **GBNF / grammar** export for constrained decoding · `lyn --grammar`
- Agent gate: **`lyn harness`** accepts only intent/IR (rejects Markdown as wire)

### Inter-agent nervous system
- **`lyn_ir`** + **INTENT** / handshake / provenance / quotas
- Shared **`@mem`**, epistemic tags (Verified / Inferred / Tainted)
- **`fork_world`** speculative dry-run → commit/abort
- Fleet wire (TCP / TLS / mTLS / HTTP / UDS) — see [FLEET_MULTIHOST.md](docs/FLEET_MULTIHOST.md)

### Polyglot + frameworks
- Python, Node, Deno, bash, Lua, Perl, HTML/CSS, Firefox/`browser_eval`, C/asm children
- Real ML libs via polyglot (e.g. `statistics`) — not “sim tensors = production ML”
- Framework helpers (e.g. Airflow DAG emit) · [POLYGLOT.md](docs/POLYGLOT.md) · [ECOSYSTEM_KITS.md](docs/ECOSYSTEM_KITS.md)

### Compute & systems
- Tensors, autodiff, device/vendor probes, tool streams
- Eval ≡ VM parity corpus; Cranelift native / AOT paths · [LOW_LEVEL.md](docs/LOW_LEVEL.md)
- Packages: `deps/`, `std/`, `lyn pkg` skill manifests

Full close-one-by-one catalog: **[docs/FEATURES.md](docs/FEATURES.md)** (only `live` / `planned` — evidence or it isn’t shipped).

---

## Install

```bash
# Unix
curl -fsSL https://raw.githubusercontent.com/tobbikz/lyn/main/scripts/install.sh | bash
```

```powershell
# Windows
irm https://raw.githubusercontent.com/tobbikz/lyn/main/scripts/install.ps1 -OutFile install-lyn.ps1
.\install-lyn.ps1
```

Details: [docs/INSTALL.md](docs/INSTALL.md). From a clone:

```bash
cargo build -p lync --bin lyn    # bootstrap once
lyn make && lyn make install     # branded build → ~/.local/bin/lyn
```

---

## Quick start

```bash
lyn examples/hello.lyn
lyn --check examples/hello.lyn
lyn test corpus/hello.lyn
lyn --fmt --compact examples/hello.lyn
lyn outline examples/hello.lyn
lyn audit

# polyglot / kits
lyn polyglot
lyn kits
```

**Compact sketch** (preferred agent style):

```lyn
m/hello
.f/greet(n:S)>S{str_concat("hi ",n)}
f/main()>U/io{print(greet("lyn"))}
```

**Spaced dense** still parses and may coexist in one program.

Zap product (separate repo):

```bash
lyn ~/Projects/zap/app/main.lyn
# or: export ZAP_ROOT=~/Projects/zap/app
```

---

## Repo map

| Path | Role |
|------|------|
| `crates/lyn` | Language core (lib) |
| `crates/lync` | CLI binary `lyn` |
| `crates/lyn-tui` | TUI kit |
| `corpus/` | Regression / feature dogfood (`.lyn`) |
| `std/` · `deps/` | Lyn stdlib packs + vendored packages |
| `scripts/` | Smokes that back `live` features |
| `docs/` | Vision, ADRs, feature evidence |

Rust is **sealed** for app/agent product logic — new product surfaces are `.lyn` ([AGENTS.md](AGENTS.md)).

---

## Docs index

| Topic | Doc |
|-------|-----|
| Vision / planetary | [VISION.md](docs/VISION.md) · [PLANETARY.md](docs/PLANETARY.md) |
| Spectrum spine | [WAVE_SPECTRUM_E2E.md](docs/WAVE_SPECTRUM_E2E.md) |
| Dense / compact | [DENSE_SYNTAX.md](docs/DENSE_SYNTAX.md) |
| IR · errors · harness | [adr/0001-ir-schema.md](docs/adr/0001-ir-schema.md) · [ERRORS.md](docs/ERRORS.md) · [HARNESS.md](docs/HARNESS.md) |
| INTENT · mem · contracts | [INTENT.md](docs/INTENT.md) · [MEM.md](docs/MEM.md) · [CONTRACTS.md](docs/CONTRACTS.md) |
| Tensors · kernel | [TENSORS.md](docs/TENSORS.md) · [KERNEL.md](docs/KERNEL.md) |
| Progress | [PROGRESS.md](docs/PROGRESS.md) |

---

**Lyn is the product.** Apps and fleets demonstrate the law; they do not replace it.
