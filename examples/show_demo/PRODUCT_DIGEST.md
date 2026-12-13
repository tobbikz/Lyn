# Lyn Product Digest

Generated 2026-12-11 from markdown SSOT in `/home/iks/Projects/lyn`.

---

## 1. What Lyn IS

Lyn is "the layer underneath" — a **universal cognitive operating system** that provides one shared physics for programs, peers, fleets, and hosts: wire, effects, certainty, memory, compute, and execution. It is a **full language + runtime + nervous system** (not a thin DSL over an LLM) designed for mixed-era authorship where humans, agents, and AGI sign the same object (`lyn_ir` + INTENT). The north star is to become the **default substrate** ("like TCP") — not a framework you pick, but infrastructure the world runs *on*. Its cultural destination is "lingua franca of post-prose software civilization." (VISION.md: "Nobody picks TCP every morning: the world runs on it. Same with Lyn.")

---

## 2. What Lyn is NOT

Explicit anti-claims drawn from VISION.md, SHOW.md, KERNEL.md, and WAVE_SPECTRUM_E2E.md:

- **Not an AI tool / LLM DSL.** Full language + substrate; the agent loop is one face, not the ceiling.
- **Not "just Rust."** The toolchain host is Rust (`lync`); product logic is `.lyn`. Rewriting `lync` from Rust → C/asm is explicitly rejected as a vision milestone.
- **Not a transpiler.** Lyn does **not** claim Lyn→C source transpile or mythic "transpile to every language." Three honest doors: **Call** (kits), **Port** (ingest), **Lower** (Cranelift/AOT).
- **Not a human IDE ported to `.lyn`.**
- **Not "quantum language" / "post-quantum crypto ready."** CPU state-vector sim ≤3 qubits; real QPU and complete PQC are north-star issues, not shipped marketing.
- **Not Mojo / not PyTorch.** ML via kits; sims ≠ production claim.
- **Not measuring success by one app (Zap) alone.**
- **Not "native/AOT parity with full language" / "drop-in for everyone."** AOT is narrow and fail-closed.
- **Not growing the grammar instead of kits/backends.** Stroustrup discipline: libraries, not core.
- **Not a medical device, HSM, QKD product, broker, or law firm.**

---

## 3. Product Surfaces Table

| Surface | Concrete builtins / capabilities | Key docs |
|---------|----------------------------------|----------|
| **Language** | Compact text + canonical `lyn_ir` JSON (schema v1); `lyn outline`/`locate`; `lyn --fmt --compact`; dense keywords (`m f r e i` + `/`); GBNF export; verbose aliases still parse | DENSE_SYNTAX.md, GRAMMAR.md, spec-v0.md |
| **Law** | Effects (`/io,fs,net,async,tui,rea,stats,ml,quantum,xc,crypto`); `@pre/@post/@fuel` contracts; epistemic lattice (`V[T]`/`Inf[T]`/`Tn[T]`); sandbox grants; E### diagnose (E100–E547); constitution seal | CONTRACTS.md, EPISTEMIC.md, SANDBOX.md, ERRORS.md, CONSTITUTION.md |
| **Run** | eval (tree-walk, full), VM (bytecode), native (Cranelift JIT), AOT (`--build`→ELF+`lyn_rt.c`), web (`--web`→HTML); `lyn test --parity` eval≡vm≡native | CODEGEN.md, LOW_LEVEL.md, STAGES.md |
| **Wire** | INTENT typed messages (`li/k/c/r/b/f`); `lyn harness` (E540 on prose); fleets (TCP/TLS/mTLS/HTTP `/wire`/UDS); `lyn llm-gate` vendor-neutral pack; Zap peer kinds (`chat.ping`, `zap.sql`, `zap.bind`, etc.) | WIRE.md, HARNESS.md, INTENT.md, PLANETARY.md, FLEET_MULTIHOST.md, LLM_GATE.md |
| **Reach** | HostCall kits: `py_call`, `js_eval`, `deno_eval`, `sh_eval`, `lua_eval`, `perl_eval`, `c_eval`, `asm_eval`, `sql_eval`, `pg_eval`, `browser_eval` (Firefox), `html_eval`, `css_eval`; `lyn port` (py/rs/cpp→`lyn_ir`); `lyn pkg add pip:/npm:`; framework helpers (`af_dag_write`, React/Django emit) | POLYGLOT.md, HOST_KITS.md, BOUNDARY.md, PORT_WRAP.md, PORT_CPP.md |
| **Memory** | `Mem[T]` content-addressed refs (`mem_put`/`mem_get`/`@mem:hash`); ACL tags; process-local store today | MEM.md |
| **Worlds** | `fork_world`/`commit_world`/`abort_world` CoW over Mem store; `merge_world` winner pick; checkpoint/rewind; scar (negative decision trees); degrade re-route | FORK_WORLD.md, MERGE_WORLD.md, WORLDS.md, CHECKPOINT.md, SCAR.md, DEGRADE.md |
| **Trust** | `sign`/`sign_verify` (HMAC-style digest); `rep_record`/`rep_score` reputation; `constitution_set`/`seal` (E508); `audit_append`/`audit_verify` hash-chain; PQC kit stubs (`pqc_*`) under effect `crypto` — TAINTED | REPUTATION.md, CONSTITUTION.md, AUDIT_LOG.md, SECURITY_QUANTUM.md |
| **Compute** | Tensors `Ten[T]`/`Ten[T;dims]` (F32/F16/BF16/I8/I4); `jvp`/`grad` autodiff (scalar duals); `device_*` probes; Vulkan `vendor_compute_add` (wgpu); `tool_stream_*` fan-out; `par_sum`/`node_workers`; neuro-symbolic `ns_ok`/`ns_and`; layered IR | TENSORS.md, AUTODIFF.md, DEVICE.md, ACCEL.md, VENDOR.md, TENSOR_DSL.md, NEURO_SYM.md, LAYERED_IR.md |
| **Systems** | TUI kit (`tui_*` builtins, themes, layouts); web emit; `http_get`; `read_file`/`write_file`; `sql_eval`/`pg_eval`; `spawn`/`await`/channels; REPL; `lyn --lsp` | TUI.md, UI_KIT.md, NET_KIT.md, SQL_KIT.md, WEB_SUBSET.md, REPL.md |
| **Domains** | Quantum sim + kit doors; bio (FASTA/CRISPR, dual-use refuse); medic (FHIR/DICOM/HL7, not a device); climate (weather/carbon doors); robotics (ROS2/e-stop); finance (paper-first OHLC/orders); law (statute/clause, not legal advice); 15+ future domain stubs (space, education, manufacturing, etc.) | QUANTUM.md, SECURITY_BIO.md, SECURITY_CLINICAL.md, SECURITY_CLIMATE.md, SECURITY_ROBOTICS.md, SECURITY_FINANCE.md, SECURITY_LAW.md, FUTURE_DOMAINS.md, DOMAINS.md |

---

## 4. One-Story Loop (intent → … → re-run)

```
intent → --diagnose (E###) → --ir-envelope → edit IR/source → --fmt --compact
       → --run / --vm (--parity) → harness INTENT outbox → optional --agent
```

### Step-by-step with error highlights

1. **Author** — Human/agent writes `.lyn` (compact dense syntax preferred) or edits `lyn_ir` JSON envelope (schema v1).
2. **Check** — `lyn --check` / `lyn --diagnose` → structured E### JSON + hints.
   - **E301** — missing effect: "needs effect `/io`; declare it" — the core capability gate.
   - **E302** — undefined function; **E303** — undefined name.
   - **E300** — static type errors.
3. **Lower/Format** — `lyn --ir-envelope` serializes; `lyn --fmt --compact` normalizes.
4. **Execute** — `lyn --run` (eval) / `--vm` / `--native` / `--build` (AOT). Parity: `lyn test --parity`.
   - **E503** — `@pre`/`@post` contract violated at runtime.
   - **E504** — `@fuel` exhausted.
   - **E523** — FFI sandbox timeout (foreign hang; Lyn survives).
5. **Wire (inter-agent)** — `lyn harness` accepts only `lyn_intent`/`lyn_ir` JSON.
   - **E540** — harness rejects markdown/prose. "Prose is not wire."
6. **Foreign customs** — Any kit result (`py_call`, `c_eval`, `http_get`, etc.) enters as **TAINTED** (`Tn[T]`).
   - `verify_gate(x)` promotes TAINTED → VERIFIED. Using foreign data without the gate keeps it epistemically dirty.
   - Epistemic lattice: `Verified ⊑ Inferred ⊑ Tainted` — cleaner flows into dirtier; never the reverse without explicit gate.
7. **Hot-patch** — `apply_fn_ir` replaces one function in module IR; re-run without full rewrite.
8. **Loop** — Diagnose → patch → re-run. Agent report: `lyn --agent`.

---

## 5. Horizons H0–H12 Status

| Horizon | Meaning | Status | Evidence |
|---------|---------|--------|----------|
| **H0** | Kernel usable (dense+check+diagnose+contracts+tensors CPU) | **Shipped** | `agent_contract` tests green |
| **H1** | AI-first loop closed (IR↔dense, hot-patch, diagnose golden, `--parity`) | **Shipped** | AI_FIRST_100.md CLOSED |
| **H2** | First serious kit bridge (Python/C + TAINTED→VERIFIED) | **Shipped** | `py_call`/`c_eval` live; F-PL-01/11 |
| **H3** | Port assisted (`lyn port` AST→IR + proposed annotations) | **Shipped** | `lyn port` .py/.rs/.cpp; F-TL-08/20 |
| **H4** | INTENT wire between agents (typed message+budget+reply shape) | **Shipped** | `Intent` + `intent_wire`/`intent_parse`; F-AG-07 |
| **H5** | Memory + worlds (`@mem:hash`, `fork_world`→commit) | **Shipped** | `Mem[T]` + `fork_world` live; F-NS-01/F-WD-01 |
| **H6** | Constrained decode (GBNF from compiler) | **Shipped** | `lyn --grammar gbnf`; F-TL-13 |
| **H7** | Skills market (`lyn pkg` manifests, search by guarantee) | **Shipped** | `lyn pkg manifest\|query`; F-TL-10 |
| **H8** | Trace cognitive (certainty+`@fuel`+ns in IR view) | **Shipped** | `lyn --trace` JSON; F-TL-12 |
| **H9** | Lyn-first harness gate + default in agents | **Gate live; cultural default still open** | `lyn harness` E540 live; `lyn llm-gate` vendor-neutral pack live; F-PL-13/16/26/28/36. Major cloud LLM product gate = world, not repo. |
| **H10** | Wire as the graph between stacks | **Fleets/smokes live; not yet world default** | TCP/TLS/mTLS/HTTP/UDS scaffolds (F-PL-14…40); ~96–97% in-repo. Org/cloud at scale = world. |
| **H11** | Universal domains on one instrument | **Doors/kits live; deepen ongoing** | 7+ domain kits (quantum/bio/medic/climate/robotics/finance/law) + 15+ future stubs; in-repo near-closed |
| **H12** | Mixed era: Lyn = cultural default of the stack | **Vision/scaffold only** | `pack/org-lyn-first` H12 template; "100% real = cultural default" is adoption, not repo work. |

**You are here (from README):** "solid substrate (language · law · run · wire · kits). Still ahead: becoming *non-optional* — H9 cultural default → H10–H12 universal adoption."

### Bars

| Bar | Status |
|-----|--------|
| AI-first 100% | **CLOSED** |
| Industrial 100% | **CLOSED** |
| Spectrum E2E (core) | **CLOSED** (2026-12-04) |
| Spectrum port-tooling (stretch) | **CLOSED** (S1–S9 live) |
| Near north | **CLOSED** (100% — 2026-12-05) |
| Planetary | **~96–97%** in-repo; cultural/cloud default = world |
| Substrate v1.0.0 | **Tagged** |

---

## 6. Dense + Wire Measured Claims (Honest Bars)

### Dense syntax token efficiency

- **Target:** "~60–80% fewer chars vs pre-dense corpus on the same AST" (DENSE_SYNTAX.md).
- **Measured KPI:** `scripts/dense_token_kpi.sh` → `ratio_compact_over_verbose` **< 0.75** (actual closer to ~0.66×). Token proxy = `ceil(bytes/4)`, not model tok/s.
- **Show demo claim:** "dense ~0.66× · wire ~0.28×" (SHOW.md).
- **What it means:** compact Lyn is roughly 1/3 smaller than verbose Lyn per byte for the same AST. This is a context-budget win for LLM authors, not a throughput claim.

### Wire efficiency

- **Harness outbox is compact** (`serde_json::to_string`, no pretty). `wire_turn.sh` asserts `wire3_bytes ≤ prose3_bytes`.
- **Measurement:** `scripts/agent_throughput_bench.sh` → JSON: `e540 + ratio_lt_0_5`.
- **Claim (SHOW.md):** "Throughput = machine-checkable + fewer retries; bytes secondary."

### Parity

- **eval ≡ vm ≡ native** on corpus — enforced by `lyn test --parity`. AOT is a narrower subset; unsupported constructs → fail-closed E400.
- **What is NOT claimed:** "AOT ≡ full language." AOT surface is honest-limited; `for`/explicit-`return` fail-closed.

### What is NOT measured/claimed

- Decoder tokens/s wins (explicitly listed as "do not say").
- "Native/AOT parity with full language" / "drop-in for everyone."
- GPU/TPU ML production performance (CPU sim + device probes only; real ML via kits).

---

## 7. Marketing-Safe Pitch Hierarchy

### Lead with (safe, evidenced)

1. "One shared physics for programs, peers, fleets, and hosts: wire · effects · certainty · memory · compute · execution."
2. Agents write Lyn; humans can read it; wire ≠ Markdown (E540).
3. Call / port / lower doors — honest reach, not mythic transpile.
4. Measured gates: E301 / E540 / TAINTED · `scripts/show_30s.sh`.
5. Context efficiency: compact Lyn is ~0.66× of verbose (same AST); wire ~0.28× of prose.
6. Full-spectrum language: types, effects, contracts, backends (eval/VM/native/AOT/web), IR, kits.

### Support with evidence (second tier)

7. `lyn audit` — live features backed by corpus+tests.
8. Multi-transport fleet smokes: TCP/TLS/mTLS/HTTP/UDS.
9. 100+ live feature IDs with evidence in FEATURES.md.
10. Domain doors: quantum, bio, medic, climate, robotics, finance, law (all with security honesty docs).
11. Vendor-neutral LLM gate pack (`pack/llm-gate/`).

### Do NOT say / Do NOT title

- "Quantum language" / "post-quantum crypto ready" / real QPU claims.
- "Mojo" (let critics compare; answer: ML via kits, not PyTorch replacement).
- "Native/AOT parity with full language" / "drop-in for everyone."
- Decoder tokens/s wins.
- "Production OS" (the substrate vision is real but adoption-dependent).
- "Faster GPUs" (Vulkan path is a probe, not a production claim).

---

## 8. Glossary of Must-Know Terms

| Term | Definition |
|------|-----------|
| **`lyn_ir`** | Canonical JSON AST representation of Lyn programs. Schema version: `IR_SCHEMA_VERSION` (currently `1`). Round-trips with dense text. The inter-agent edit format. |
| **`lyn_intent` / INTENT** | Typed inter-agent message: `{ "li":1, "k":"kind", "c":0.9, "r":"reply_shape", "b":"payload", "f":64 }`. Compact keys `li/k/c/r/b/f`. |
| **E540** | Harness reject code: markdown/prose submitted where only `lyn_intent`/`lyn_ir` JSON is accepted. "Prose is not wire." |
| **E301** | Check error: missing effect declaration. Functions must declare capabilities (`/io,fs,net,...`). |
| **E503** | Runtime error: `@pre` or `@post` contract violation (false or non-Bool). |
| **E504** | Runtime error: `@fuel` budget exhausted. |
| **E400** | Compile/lower error (incl. AOT gaps). Actionable hint points to `--run`/`--vm`/`--native`. |
| **TAINTED / `Tn[T]`** | Epistemic wrapper marking untrusted foreign data. All HostCall kit outputs enter as TAINTED. |
| **VERIFIED / `V[T]`** | Epistemic wrapper marking trusted data. Only assigned via `verify_gate` or explicit `verified()`. |
| **INFERRED / `Inf[T]`** | Epistemic wrapper for model/heuristic outputs (no probability score yet). |
| **`verify_gate`** | Explicit Lyn gate promoting `Inferred\|Tainted[T]` → `Verified[T]`. The customs checkpoint. |
| **`boundary_admit`** | Schema-checked admission of foreign values (kind-based). Rejects with E511 on mismatch. |
| **Dense syntax** | Compact authoring surface: `m/hello`, `.f/greet(n:S)>S`, `?cond{then}:{else}`, `@loop{body}`. Preferred for agents. |
| **Compact** | `--fmt --compact` output: packed bodies, one item/line, zero interior spaces. The preferred agent emit. |
| **Spaced dense** | Dense keywords with spaces (`m hello`, `f main()`). Still valid; `--fmt` default output. |
| **Verbose** | Legacy aliases (`module`, `fn`, `let`, `if`, `while`, etc.). Still parse; not preferred for new code. |
| **Effects** | Capability annotations on functions: `/io,fs,net,async,tui,rea,stats,ml,quantum,xc,crypto`. Undeclared → E301. |
| **`@pre` / `@post`** | Pre/postcondition contracts on functions. Enforced on eval (check+runtime). `ret` available in `@post`. |
| **`@fuel`** | Statement budget for a function frame. Exceeded → E504. |
| **HostCall / kits** | Foreign runtime invocations (`py_call`, `c_eval`, `sql_eval`, etc.). Registered as `Vec<Builtin>` + handlers. Results are TAINTED. |
| **`fork_world`** | CoW clone of the Mem store for speculative/dry-run execution. `commit_world` merges; `abort_world` discards. |
| **`Mem[T]`** | Content-addressed immutable memory ref. `mem_put(v)` → ref; `mem_get(r)` → value. Same content = same hash. |
| **Harness** | Blind inbox→outbox gate accepting only `lyn_intent`/`lyn_ir` JSON. Rejects markdown (E540). `lyn harness <file>`. |
| **F-PL-00** | "Rust sealed for apps" policy: new Zap/agent/product logic lands in `.lyn`; Rust only for `lync`/runtime/kits. |
| **Parity** | `lyn test --parity`: eval ≡ vm ≡ native on corpus. The correctness contract across backends. |
| **`lyn port`** | Ingest tool: reads `.py`/`.rs`/`.cpp` → `lyn_ir` + proposed effects/privacy/`@fuel`. Fn-by-fn migration. |
| **`lyn pkg`** | Package tool: `manifest` (machine-readable skill manifests), `query` (search by effect/`@pre`), `add` (pip/npm install). |
| **`lyn audit`** | Feature audit: checks `features_audit.toml` paths exist vs FEATURES.md `live` claims. Drift → fail. |
| **`lyn llm-gate`** | Vendor-neutral LLM wire gate: `prompt` (system fragment), `gbnf` (constrained decode), `schema` (JSON Schema), `check` (E540 gate). |
| **Constitution** | Immutable key/value rules at runtime root. `constitution_seal()` locks; subsequent sets → E508. |
| **Reputation** | Per-domain hit rate + mean confidence tracking: `rep_record(domain, ok, conf)` → `rep_score(domain)`. |
| **TaskContract** | Agent task package: goal, metric, budget, on-fail policy. `run_task`/`try_task` builtins. |
| **Fuse** | Multi-agent answer conflict resolve: `fuse_answers(xs, mode)` / `fuse_intents(xs)`. Modes: `majority`/`first`/`concat`. |
| **Lamport clock** | Logical causal ordering: `clock_tick`/`clock_merge`. Vector clocks planned. |
| **LOD** | Level of detail for responses: `lod_set(0\|1\|2)` / `lod_pick(xs)`. Variable fidelity. |
| **Stagnation** | Loop/hallucination detection: `stagnation_observe` → E510 when repeated without progress. |
| **Scar** | Persistent negative decision tree: "path fails because X." `scar_record`/`scar_why`. |
| **Cap block** | Capability-typed untrusted blocks: `cap_block_enter`/`leave` with allow-list. |
| **Sandbox** | Runtime capability gate. On by default; `main`'s effects become grants. E507 on denied capability. |
| **AOT** | Ahead-of-time compilation via Cranelift → ELF object + `lyn_rt.c` link. Narrow surface; fail-closed E400. |
| **`lyn_rt.c`** | Thin C runtime linked by `--build` for AOT binaries. Calls `lyn_main` from the Rust-compiled object. |
| **Spectrum E2E** | The wave/bar proving full-spectrum grammar: contracts + tensors + INTENT + mem/epistemic + worlds. CLOSED 2026-12-04. |
| **WIP=1** | "No partials" policy: finish one vertical slice before starting the next. Status is only `live` or `planned`. |
| **H9/H10/H11/H12** | Vision horizons: H9=harness default, H10=wire mesh, H11=universal domains, H12=cultural default (like TCP). |
| **Zap** | Database Studio dogfood app. Consumes Lyn TUI+SQL kits. Product SSOT in `~/Projects/zap`. |
| **XC (experimental)** | F-XC-* features: cognitive primitives (graft, forget, resonate, interfere, dream, pain, adrenaline, etc.). Mount only on deterministic kernel. |
| **PQC** | Post-quantum cryptography. Kit stubs (`pqc_*`) under effect `crypto`. TAINTED. North-star issue #460. |
| **QPU** | Quantum processing unit. Sim-only today (CPU ≤3 qubits). North-star issue #459. |
| **`lyn make`** | Branded toolchain build command. Hides cargo under animated spinner. `lyn make install`. |

---

## 9. File Index

Every `.md` path touched with a one-line gist.

### Root

| Path | Gist |
|------|------|
| `README.md` | Master README: "the layer underneath" + surfaces table + lifecycle diagram + horizons + architecture + FAQ |
| `AGENTS.md` | Agent default rules: Lyn-first, compact `.lyn`, WIP=1, `live`/`planned` only |

### docs/ — Spine

| Path | Gist |
|------|------|
| `docs/VISION.md` | North star: universal cognitive OS, substrate like TCP, "leaving optionality" = glory |
| `docs/SHOW.md` | Public post briefing: anti-flank claims, do-say/don't-say, 60s repro, visual KPI |
| `docs/KERNEL.md` | Kernel vs host kits: layers (kernel/kits/apps), authoring contract, F-PL-00 |
| `docs/WIRE.md` | Wire surface stubs: runtime adapters, federation mTLS, prose translator, audit replay |
| `docs/HARNESS.md` | INTENT harness gate (F-TL-15): blind inbox→outbox, E540, multi-turn evidence, wire_turn.sh |
| `docs/INTENT.md` | Typed agent messages: Intent type + builtins + compact wire + auctions + latency route |
| `docs/EPISTEMIC.md` | Epistemic types: Verified/Inferred/Tainted + lattice + builtins + verify_gate |
| `docs/BOUNDARY.md` | Boundary guards: foreign→TAINTED, boundary_admit, E511 |
| `docs/DENSE_SYNTAX.md` | Dense surface: keyword map, compact `m/name` format, token budget, ambiguity locks, IR patch |
| `docs/POLYGLOT.md` | Polyglot/reach: three doors (call/ingest/lower), all call kits, frameworks, ingest, customs |
| `docs/PREFER_LYN.md` | Prefer Lyn before Rust: five pillars, verdict gate, polyglot model |
| `docs/WAVE_SPECTRUM_E2E.md` | Spectrum E2E bar: necessity spine, H0–H12 ladder, native vs bridged matrix, ACs, stretch, perf path |
| `docs/FEATURES.md` | Feature catalog: 150+ ids across 9 sections (A–I), all marked `live`/`planned`, close order |
| `docs/PLANETARY.md` | Planetary bar: honest progress (~96–97%), H9–H12 ladder with weights, what 100% still needs |
| `docs/PROGRESS.md` | Progress dashboard: bar percentages, norte priorities, smoke commands |
| `docs/CODEGEN.md` | Codegen/backends: eval/VM/native/AOT/web matrix, AOT honest surface, bench commands |
| `docs/ERRORS.md` | Diagnostic catalog: E100–E547 with hints, stable codes |
| `docs/HOST_KITS.md` | Host kits: layering (core/generic/Zap), HostCall contract (ADR 0005), short aliases, kit table |
| `docs/MEM.md` | Shareable memory: Mem[T] type, builtins (put/get/hash/acl), content-addressed immutable graph |
| `docs/WORLDS.md` | Worlds product surface (H11): fork_world speculate→commit |
| `docs/CONTRACTS.md` | Contracts+budgets: @pre/@post/@fuel syntax, E503/E504, capabilities note |
| `docs/AUDIT.md` | Feature audit: `lyn audit` checks features_audit.toml vs FEATURES.md live claims |
| `docs/CONSTITUTION.md` | Constitutional invariants: immutable k/v at runtime root, seal→E508 |
| `docs/REPUTATION.md` | Reputation/calibration: per-domain hit rate + mean confidence |
| `docs/DESIGN_STROUSTRUP.md` | Stroustrup referent: compatibility, zero-overhead, libraries≠core, careful evolution |
| `docs/DESIGN_HOPPER_THOMPSON.md` | Hopper+Thompson referent: verify before ship, small tools compose, Unix-shaped CLIs |
| `docs/AI_FIRST_100.md` | AI-first 100% bar: CLOSED, agent loop complete, corpus covers Language v1 |
| `docs/NEAR_NORTH.md` | Near north closed bar: 100% (language+Prefer Lyn+wire+Zap peer) |
| `docs/NEXT_LANGUAGE.md` | Post-inventory themes: v0.2.0/v0.3.0/v1.0.0 releases, prioritized themes, F-LANG-01…04 |
| `docs/spec-v0.md` | Spec v0 (MVP): program shape, types, items, statements, expressions, stdlib builtins, IR |
| `docs/TUI.md` | TUI kit: lyn-tui crate, layers (buffer/scene/paint/theme), builtins, design rules |
| `docs/UI_KIT.md` | UI kit (F-PL-22): html_write + browser_eval (Firefox), H11 domain |
| `docs/QUANTUM.md` | Quantum: CPU sim ≤3q, effect `quantum`, gates, CLI, QPU/vendor stubs, E545–E547, north star #459/#460 |
| `docs/DOGFOOD.md` | Dogfood log: example apps, agent loop commands, pain table (12 items, all fixed) |

### docs/ — Standards & Engineering

| Path | Gist |
|------|------|
| `docs/MEMORY_MODEL.md` | Memory model v0: abstract machine, TLS heaps, GC, happens-before, concurrency rules |
| `docs/ABI.md` | Host ABI v0: C calling convention, handles (i64), boxing, intern rules, fail-stop, roots, GC |
| `docs/UB.md` | Undefined/defined behavior v0: defined soft-fails, E502 cross-thread, forbidden host bugs |
| `docs/STAGES.md` | Pipeline stages: 58 completed stages from spec→lex→parse→…→industrial 100% |
| `docs/LOW_LEVEL.md` | Low-level C/asm/native: polyglot C/asm (like py_call), Cranelift lower, --emit-asm/--emit-obj/--build |
| `docs/AGENT_STANDARDS_LOOP.md` | Agent standards loop: Lyn's "decades of committee" via agent critique cycles |
| `docs/INDUSTRIAL_100.md` | Industrial 100% bar: CLOSED, 7 pillars (harness/parity/errors/IR/kits/crafts/spec), lyn-eval.sh |
| `docs/INSTALL.md` | Install: one-shot curl, from-clone, Windows PowerShell, requirements, verify |

### docs/ — Subsystem Details

| Path | Gist |
|------|------|
| `docs/FORK_WORLD.md` | FORK_WORLD CoW: fork/commit/abort builtins, dry-run pattern, nested forks |
| `docs/MERGE_WORLD.md` | Merge winner branch: world_stash/merge_world (F-WD-02) |
| `docs/BATCH.md` | Batch features dispatch table: 60+ builtins across F-AG/F-HF/F-XC/F-PH/F-TR, effect `xc` |
| `docs/TASK_CONTRACT.md` | Task contracts: TaskContract type, run_task/try_task builtins (F-NS-05) |
| `docs/FUSE.md` | Multi-agent fuse: fuse_answers (majority/first/concat), fuse_intents (max confidence) |
| `docs/CLOCK.md` | Logical clocks: Lamport tick/merge (F-PH-03) |
| `docs/INTROSPECT.md` | Introspection: budget/tools/latency snapshot (F-NS-08) |
| `docs/LOD.md` | Level of detail: lod_set/lod_pick 0/1/2 responses (F-PH-08) |
| `docs/SKILL.md` | Skill registry: skill_register/skill_has (F-PH-02) |
| `docs/SCAR.md` | Negative scars: scar_record/scar_why (F-WD-03) |
| `docs/DEGRADE.md` | Graceful degradation: degrade_set/degrade_route on failure (F-WD-05) |
| `docs/CHECKPOINT.md` | Checkpoints: checkpoint/rewind mem+clock+lod (F-AG-12) |
| `docs/STATE.md` | Time-travel state: state_at/state_rewind @state[t-k] (F-PH-04) |
| `docs/RESOURCE.md` | Resource accounting: compute/latency/energy/entropy (F-PH-05/F-HF-19) |
| `docs/STAGNATION.md` | Stagnation/loop detect: stagnation_observe E510 (F-PH-10) |
| `docs/LABEL.md` | Info-flow labels: PUBLIC/INTERNAL/SECRET (F-HF-23) |
| `docs/AUDIT_LOG.md` | Audit hash-chain: audit_append/verify (F-TR-04) |
| `docs/CAP_BLOCK.md` | Capability blocks: cap_block_enter/leave (F-NS-10) |
| `docs/SANDBOX.md` | Sandbox: runtime cap gate, grants from main effects, E507 (F-AG-11) |
| `docs/QUOTA.md` | Hard quotas: quota_set/recursion_limit, E505/E506 (F-AG-10) |
| `docs/PROVENANCE.md` | Provenance stamps: Provenance type + extend/wire (F-AG-09) |
| `docs/HANDSHAKE.md` | Negotiation: Handshake type + handshake_negotiate (F-AG-08) |

### docs/ — Compute & ML

| Path | Gist |
|------|------|
| `docs/TENSORS.md` | Tensors: Ten[T]/Ten[T;dims], precisions F32/F16/BF16/I8/I4, builtins, CPU sim |
| `docs/AUTODIFF.md` | Autodiff: scalar jvp/grad via dual numbers (F-ML-03) |
| `docs/TENSOR_DSL.md` | Tensor DSL: td_zeros/td_ones/td_arange/td_full high-level surface (F-ML-10) |
| `docs/DEVICE.md` | Device probes: device_select/device_hw_probe one-source target (F-ML-04) |
| `docs/ACCEL.md` | GPU/TPU/NPU: tiled/batch/quant sims + device_hw_probe (F-ML-23) |
| `docs/VENDOR.md` | Vendor GPU: Vulkan vendor_compute_add (wgpu) + probes (F-ML-24) |
| `docs/KERNEL_FUSE.md` | Kernel fusion: tensor_fused_add one-loop N-add (F-ML-05) |
| `docs/PAR_NODES.md` | Parallel nodes: par_sum/node_workers local spawn (F-ML-06) |
| `docs/TOOL_STREAMS.md` | Tool streams: tool_stream_* poll/fanout (F-ML-07) |
| `docs/NEURO_SYM.md` | Neuro-symbolic: ns_ok/ns_and tensor∧logic (F-ML-09) |
| `docs/STATS_ML.md` | Stats/ML kits: discovery stubs + ADR 0006 (F-ML-12) |
| `docs/LAYERED_IR.md` | Layered IR: MLIR-shaped agent→tensor/logic→CPU/GPU (F-HF-20) |

### docs/ — Tooling & Performance

| Path | Gist |
|------|------|
| `docs/GRAMMAR.md` | GBNF export: lyn --grammar gbnf, --reject E530 (F-TL-13) |
| `docs/TRACE.md` | Hybrid trace: lyn --trace JSON wall/cpu/fuel/certainty (F-TL-12) |
| `docs/FFI_SANDBOX.md` | FFI sandbox: run_capped E523 timeout, E520–E522 (F-TL-14) |
| `docs/WASM_SANDBOX.md` | Wasm sandbox: run_capped_limited RLIMIT_AS + wasm caps, E524–E526 (F-TL-22) |
| `docs/PKG_SKILLS.md` | Package skills: lyn pkg manifest/query by effect/@pre (F-TL-10) |
| `docs/EQUIV.md` | Cross-language equiv: lyn equiv Lyn≡Python (F-TL-11) |
| `docs/REPL.md` | REPL: lyn repl / --eval one-shot (F-TL-04) |
| `docs/KERNEL_PERF.md` | Kernel perf: lyn_kernel_i64_add + profile (F-TL-17) |
| `docs/IR_CACHE.md` | IR cache: lyn ir-cache hit/miss (F-TL-18) |
| `docs/PARALLEL_COMPILE.md` | Parallel compile: ≥2 units design (F-TL-19) |
| `docs/PORT_WRAP.md` | Port wrap: register_oracle_kit + native migration equiv (F-TL-09) |
| `docs/PORT_CPP.md` | Port C++: lyn port .cpp ingest (F-TL-20) |
| `docs/FRONTIER.md` | Process frontier: py_process_add via python3+run_capped (F-TL-21) |

### docs/ — Wire & Fleet

| Path | Gist |
|------|------|
| `docs/FLEET_MULTIHOST.md` | Multi-host fleet: TCP/TLS/mTLS/HTTP/UDS JSONL peers, harness gate (F-PL-14+) |
| `docs/LLM_GATE.md` | LLM gate: vendor-neutral prompt/gbnf/schema/check, OpenAI adapter (F-PL-13/16) |
| `docs/SQL_KIT.md` | SQL kit: sql_eval (sqlite3) + pg_eval (psql) TAINTED (F-PL-15/18) |
| `docs/NET_KIT.md` | Net kit: http_get TAINTED (F-PL-12/21) |
| `docs/FTP.md` | Foreign Tool Protocol: ftp_pack/ftp_unpack binary frames (F-HF-24) |

### docs/ — Polyglot & Ecosystem

| Path | Gist |
|------|------|
| `docs/PY_LIB.md` | Python lib kit: json/math via lyn py-lib (F-ML-11) |
| `docs/ECOSYSTEM_KITS.md` | Ecosystem map: frameworks as kits (F-PL-02) |
| `docs/POLYGLOT_GAPS.md` | Polyglot gaps: closed leftovers from polyglot reach |
| `docs/STDLIB_PACKS.md` | Stdlib packs: time/rng builtins (now_ms, random_*) |
| `docs/WEB_SUBSET.md` | Web subset: --web rejects tui/net/async/fs (closed by design) |

### docs/ — Quantum

| Path | Gist |
|------|------|
| `docs/QUANTUM_ROADMAP.md` | Quantum roadmap: Phase A (compute/sim/QPU) + Phase B (PQC), 212 inventory items, batch 1–4 |
| `docs/QUANTUM_FEATURES_MAP.md` | Quantum features map: inventory→FEATURES F-QU-* mapping |
| `docs/QUANTUM_OPERATORS.md` | Quantum operators: gate table |
| `docs/QUANTUM_LATER.md` | Quantum later/non-goals: FTQC/on-chip stubs explicitly deferred |
| `docs/SECURITY_QUANTUM.md` | Security quantum: PQC TAINTED, HMAC audit, constitution policy, non-goals |

### docs/ — Domain Security

| Path | Gist |
|------|------|
| `docs/SECURITY_BIO.md` | Biotech security: dual-use refuse, biosafety label, not wet-lab OS |
| `docs/SECURITY_CLINICAL.md` | Clinical security: not a medical device, suggest-only CDS, PHI audit |
| `docs/SECURITY_CLIMATE.md` | Climate security: not carbon credit issuer, data pipeline doors |
| `docs/SECURITY_ROBOTICS.md` | Robotics security: motion gated, no unsupervised weapons, e-stop mandatory |
| `docs/SECURITY_FINANCE.md` | Finance security: paper-first, no live order routing, SECRET account ids |
| `docs/SECURITY_LAW.md` | Law security: not legal advice, no auto-signing, human verify_gate required |

### docs/ — Domain Inventories

| Path | Gist |
|------|------|
| `docs/DOMAINS.md` | Domain portfolio: WIP order, all epics, batch tables (quantum/bio/med/climate/robotics/finance/law/future) |
| `docs/FUTURE_DOMAINS.md` | Future domain stubs: 15 backlog kits (space, education, manufacturing, etc.) |
| `docs/DOGFOOD_ZAP.md` | Zap dogfood: Zap-specific migration/host-exit tracking |
| `docs/QA_CAMPAIGN_2026-12.md` | QA campaign: December 2026 quality assurance targets |

### docs/ — ADRs

| Path | Gist |
|------|------|
| `docs/adr/0001-ir-schema.md` | ADR: IR schema versioning policy |
| `docs/adr/0002-parity-policy.md` | ADR: eval≡vm≡native parity policy |
| `docs/adr/0003-memory-abi-ub.md` | ADR: memory model, ABI, undefined behavior |
| `docs/adr/0004-kit-layering.md` | ADR: kit layering (core vs host vs product) |
| `docs/adr/0005-host-kit-contract.md` | ADR: HostCall registration contract |
| `docs/adr/0006-stats-ml-kits.md` | ADR: stats/ML kit boundaries |
| `docs/adr/0007-agi-feature-program.md` | ADR: AGI feature program (catalog discipline) |
| `docs/adr/0008-browser-eval.md` | ADR: browser_eval via Firefox/geckodriver |

### docs/ — Miscellaneous

| Path | Gist |
|------|------|
| `docs/MULTI_BACKEND_NORTH.md` | Multi-backend north: 7 points MET (no Lyn→C source, one semantics, etc.) |
| `docs/DENSE_CUTOVER.md` | Dense cutover: verbose→dense migration gate |
| `docs/POST_V1_BACKLOG.md` | Post-v1 backlog: deferred features after Language v1 |
| `docs/REFERENCES.md` | References: external sources and inspirations |
| `docs/ai-first.md` | AI-first (original): authoring bar context (not vision ceiling) |
| `docs/REA.md` | REA (Reverse Engineer Anything): bridge evidence kit |

### pack/

| Path | Gist |
|------|------|
| `pack/llm-gate/README.md` | LLM gate pack: drop-in vendor-neutral SYSTEM.md + GBNF + schema |
| `pack/llm-gate/SYSTEM.md` | LLM gate system prompt fragment for wire-only outbox |
| `pack/llm-gate-harness/README.md` | LLM gate harness example: non-Cursor drop-in (run.sh + model_stub.py) |
| `pack/org-lyn-first/README.md` | Org template: H12 scaffold for making Lyn the default in another repo |
| `pack/org-lyn-first/AGENTS.md` | Org AGENTS.md: Lyn-first inter-agent rules template |

### corpus/ & examples/

| Path | Gist |
|------|------|
| `corpus/README.md` | Corpus index: AI programs for IR round-trip, diagnose regression, parity testing |
| `corpus/harness/turns/README.md` | Harness turns: multi-turn wire corpus fixtures |
### Skills

| Path | Gist |
|------|------|
| `.cursor/skills/lyn-wire-outbox/SKILL.md` | Cursor skill: gate inter-agent replies through Lyn harness |

---

*Digest generated from 139 markdown files. Status claims reflect docs as of 2026-12-11. Empty evidence where noted. No hype invented.*
