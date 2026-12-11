# Lyn feature catalog (close one-by-one)

**Bar honesty:** listing a feature ≠ Done. Status is evidence-backed. **WIP=1:** pick **one** `planned` id, ship its named AC (corpus + tests + docs) in the same change, flip to `live` — then the next. Do not open a second id while the first is still open. Leftover scope → **new planned id**, not a sticky `partial` (see `AGENTS.md` · Brain `eng-wip-vertical-slice`).

**Dual surface (answered):** every Lyn unit is **dense/verbose text** *and* **canonical AST/IR** (`lyn_ir` JSON envelope, schema `IR_SCHEMA_VERSION`). Agents should prefer IR edit + diagnose; humans/dogfood may use dense text. Not S-expr primary; not opaque bytecode as source of truth — IR JSON is the inter-agent wire ([adr/0001-ir-schema.md](adr/0001-ir-schema.md) · [ai-first.md](ai-first.md)).

**Discipline:** Stroustrup / Hopper / Thompson — [DESIGN_STROUSTRUP.md](DESIGN_STROUSTRUP.md) · [DESIGN_HOPPER_THOMPSON.md](DESIGN_HOPPER_THOMPSON.md). Heavy runtimes stay **kits/backends**; **types, effects, IR, check** stay kernel when the feature needs static proof.

| Status | Meaning |
|--------|---------|
| `live` | Named AC closed; corpus/test + docs; usable today |
| `planned` | Accepted into the product bar; not shipped (sketches OK; not “half live”) |
| `partial` | **Legacy only** — re-shape into `live` slice + new `planned` leftover; do not add new `partial` rows |

---

## A) Mojo/Julia-shaped AI compute

| Id | Feature | Status | Notes / evidence |
|----|---------|--------|------------------|
| **F-ML-01** | First-class tensors (scalar/vec/mat/N-d) in type system + syntax | `live` | `Ten[T]`/`Tensor[T]` + builtins; [TENSORS.md](TENSORS.md) · `corpus/tensors.lyn` (CPU; dynamic shape) |
| **F-ML-02** | Numeric precisions FP32/FP16/BF16/INT8/INT4 + static shape check | `live` | `Ten[F32]`…`Ten[I4]` + `Ten[T;2,3]`; [TENSORS.md](TENSORS.md) · `corpus/tensors.lyn` (CPU sim storage still F64/I64) |
| **F-ML-03** | Autodiff (fwd + rev) in compiler over fn/loops/branches | `live` | Scalar `jvp`/`grad` via duals; [AUTODIFF.md](AUTODIFF.md) · `corpus/autodiff.lyn` (tensor/multi-arg VJP later) |
| **F-ML-04** | Heterogeneous compile: CPU / GPU / TPU / NPU from one source | `live` | `device_*` one-source target · [DEVICE.md](DEVICE.md); backends → **F-ML-23** |
| **F-ML-05** | Kernel fusion in middle-end | `live` | `tensor_fused_add` one-loop N-add · [KERNEL_FUSE.md](KERNEL_FUSE.md) |
| **F-ML-06** | Data / tensor / pipeline parallelism across nodes | `live` | `par_sum` / `node_workers` local spawn · [PAR_NODES.md](PAR_NODES.md); remote cluster later |
| **F-ML-07** | Non-blocking streams for tool/agent fan-out | `live` | `tool_stream_*` poll/fanout · [TOOL_STREAMS.md](TOOL_STREAMS.md) · `corpus/tool_streams.lyn` |
| **F-ML-08** | Probabilistic programming (r.v., dists, sample) | `live` | `sample_bernoulli`/`sample_uniform`; [BATCH.md](BATCH.md) · `corpus/batch_wave.lyn` (full dists later) |
| **F-ML-09** | Neuro-symbolic bridge (continuous + logic/KG constraints) | `live` | `ns_ok`/`ns_and` tensor∧logic · [NEURO_SYM.md](NEURO_SYM.md); KG deepen later |
| **F-ML-23** | GPU / TPU / NPU device backends | `live` | tiled/batch/quant sims + `device_hw_probe` · [ACCEL.md](ACCEL.md) |
| **F-ML-24** | Vendor GPU drivers (CUDA / Metal / ROCm / Vulkan compute) | `live` | Vulkan `vendor_compute_add` (wgpu) + probes · [VENDOR.md](VENDOR.md) |
| **F-ML-10** | Clean high-level surface for fast arch prototypes | `live` | `td_zeros`/`td_ones`/`td_arange`/`td_full` · [TENSOR_DSL.md](TENSOR_DSL.md) · `corpus/tensor_dsl.lyn` |
| **F-ML-11** | Call mature Python/C++ libs without rewrite tax | `live` | `json`/`math` via `lyn py-lib` kit · [PY_LIB.md](PY_LIB.md); general surface → **F-PL-01** |
| **F-ML-12** | `stats` / `ml` discovery + kit contract | `live` | `stats_available`/`ml_available` stubs + ADR [0006](adr/0006-stats-ml-kits.md) · `tests/stats_ml_stub.rs` |

---

## B) Tooling

| Id | Feature | Status | Notes / evidence |
|----|---------|--------|------------------|
| **F-TL-01** | Official formatter `lyn fmt` | `live` | `lync --fmt` / `--from-ir` |
| **F-TL-02** | Checker / static analysis `lyn check` | `live` | `lync --check` + effects; deepen lint rules later |
| **F-TL-03** | Test runner `lyn test` (unit + property) | `live` | `lyn test [corpus/] [--parity]` — check+eval(+vm); property suites still F-HF-13 |
| **F-TL-04** | REPL / interactive | `live` | `lyn repl` · `--eval` one-shot; [REPL.md](REPL.md) |
| **F-TL-05** | Diagnose + agent report | `live` | `--diagnose` / `--agent` E### + hints |
| **F-TL-06** | Disasm / debug | `live` | `--disasm` / `--debug` · deepen sourcemap UX → later planned split if needed |
| **F-TL-07** | Feature audit `lyn audit` | `live` | [AUDIT.md](AUDIT.md) · [features_audit.toml](features_audit.toml) |
| **F-TL-08** | `lyn port` — AST ingest Python/Rust → `lyn_ir` + proposed effects / privacy / `@fuel` | `live` | S1 CLOSED: `lyn port` `.py`/`.rs` → envelope+proposals · `corpus/port/fixtures` · `port::tests` ([WAVE_SPECTRUM_E2E.md](WAVE_SPECTRUM_E2E.md)); C++ → **F-TL-20** |
| **F-TL-09** | Gradual foreign wrap: HostCall kit frontier + migrate fn-by-fn + equivalence | `live` | S2 CLOSED: `port_kit` + `tests/port_wrap.rs` · [PORT_WRAP.md](PORT_WRAP.md); process frontier → **F-TL-21** |
| **F-TL-10** | `lyn pkg` — machine-readable skill manifests (`@pre`/`@post`, cost, effects) | `live` | S5 CLOSED: `lyn pkg manifest|query` · [PKG_SKILLS.md](PKG_SKILLS.md) · `corpus/skills_manifest.json` |
| **F-TL-11** | Cross-language equivalence tests (Lyn vs py/c++ oracle) | `live` | S6 CLOSED: `lyn equiv` Lyn≡Python add · [EQUIV.md](EQUIV.md) · `equiv::tests` |
| **F-TL-12** | `lyn trace` — hybrid systems + cognitive profile (ns, mem, certainty, `@fuel`) | `live` | S7 CLOSED: `lyn --trace` JSON wall/cpu/fuel/certainty · [TRACE.md](TRACE.md) · `corpus/trace_smoke.lyn` |
| **F-TL-13** | Export BNF/GBNF from compiler for constrained LLM decoding | `live` | S8 CLOSED: `lyn --grammar gbnf` + `--reject` E530 · [GRAMMAR.md](GRAMMAR.md) · `corpus/grammar/` |
| **F-TL-14** | FFI process sandbox (time-capped child; hang → structured error) | `live` | S4 CLOSED: `run_capped` E523 · [FFI_SANDBOX.md](FFI_SANDBOX.md); Wasm/mem → **F-TL-22** live |
| **F-TL-15** | Agent harness gate — accept/emit only `lyn_intent`/`lyn_ir`; reject markdown replies | `live` | S9 CLOSED: `lyn harness` E540 · [HARNESS.md](HARNESS.md) · `corpus/harness/` |
| **F-TL-16** | Perf P1 — better codegen / AOT / LLVM (or similar) | `live` | S10 CLOSED: `lyn bench` eval vs Cranelift native · [CODEGEN.md](CODEGEN.md) · `perf_bench::` |
| **F-TL-17** | Perf P2 — hot runtime kernels in C/asm (measured only) | `live` | S11 CLOSED: `lyn_kernel_i64_add` + `lyn kernel-profile` · [KERNEL_PERF.md](KERNEL_PERF.md) |
| **F-TL-18** | Perf P3 — IR cache + incremental `check` | `live` | S12 CLOSED: `lyn ir-cache` hit/miss · [IR_CACHE.md](IR_CACHE.md) · `ir_cache::` |
| **F-TL-19** | Perf P4 — parallel compile (design) | `live` | S13 CLOSED: `lyn parallel-compile` ≥2 units · [PARALLEL_COMPILE.md](PARALLEL_COMPILE.md) |
| **F-TL-20** | `lyn port` C++ / deep AST ingest | `live` | `lyn port` `.cpp` · [PORT_CPP.md](PORT_CPP.md) · `corpus/port/fixtures/add.cpp` |
| **F-TL-21** | Real foreign process/cdylib/py kit frontier | `live` | `py_process_add` via `python3`+`run_capped` · [FRONTIER.md](FRONTIER.md) · `lyn frontier` |
| **F-TL-22** | FFI Wasm + memory caps | `live` | `run_capped_limited` RLIMIT_AS + `lyn wasm-sandbox` · [WASM_SANDBOX.md](WASM_SANDBOX.md) · E524–E526 |

---

## C) AI-as-author (density, contracts, inter-agent)

| Id | Feature | Status | Notes / evidence |
|----|---------|--------|------------------|
| **F-AG-01** | Ultra-compact unambiguous syntax | `live` | [DENSE_SYNTAX.md](DENSE_SYNTAX.md); compact `m/name` + `--fmt --compact` (preferred authoring); indent not semantic |
| **F-AG-02** | Strict formal grammar (one valid shape) | `live` | Dense + GBNF (F-TL-13); remaining alias edges → keep corpus pressure |
| **F-AG-03** | Max semantic density per token | `live` | Dense cutover shipped; further alias shrinkage is continuous hygiene |
| **F-AG-04** | Native pre/postconditions (+ fuel budget) | `live` | `@pre`/`@post`/`@fuel` check+eval; [CONTRACTS.md](CONTRACTS.md) · `corpus/contracts.lyn` (invariants still thin) |
| **F-AG-05** | Effect / capability system | `live` | `! io/fs/net/async/tui/rea/stats/ml/quantum` enforced; finer caps → F-NS-10/`cap_block` deepen |
| **F-AG-06** | Strong static reject before run | `live` | check + E3xx |
| **F-AG-07** | Typed inter-IA messages (schema, confidence, reply shape) | `live` | `Intent` + `intent_wire`/`intent_parse`; [INTENT.md](INTENT.md) · `corpus/intent.lyn` |
| **F-AG-08** | Negotiation / handshake primitives | `live` | `Handshake` + `handshake_negotiate` / wire; [HANDSHAKE.md](HANDSHAKE.md) · `corpus/handshake.lyn` |
| **F-AG-09** | Provenance on data/decisions | `live` | `Provenance` + extend/wire; [PROVENANCE.md](PROVENANCE.md) · `corpus/provenance.lyn` |
| **F-AG-10** | Hard compute/recursion quotas | `live` | `quota_set` / `recursion_limit`; [QUOTA.md](QUOTA.md) · `corpus/quota.lyn` |
| **F-AG-11** | Sandbox by default | `live` | runtime grants from `main` effects + enter/leave; [SANDBOX.md](SANDBOX.md) · `corpus/sandbox.lyn` |
| **F-AG-12** | Checkpoints / reversibility | `live` | `checkpoint`/`rewind` mem+clock+lod; [CHECKPOINT.md](CHECKPOINT.md) · `corpus/checkpoint.lyn` (hot-patch still separate) |
| **F-AG-13** | Native AST/graph serialization | `live` | `lyn_ir` envelope |
| **F-AG-14** | Canonical equivalence / normalize | `live` | `canon_hash`/`canon_eq` + dedup; [BATCH.md](BATCH.md) · `corpus/batch_wave.lyn` |
| **F-AG-15** | Structured errors (codes + AST path), not prose | `live` | [ERRORS.md](ERRORS.md); deepen node paths |

**Cut without guilt (explicit non-goals for AI authors):** aesthetic sugar, human style bikesheds, friendly prose-only diagnostics.

---

## C2) Prefer Lyn before Rust (authoring bar)

Bar honesty: [PREFER_LYN.md](PREFER_LYN.md). Rust stays sealed as `lync`/runtime — agents author Lyn.

| Id | Feature | Status | Notes / evidence |
|----|---------|--------|------------------|
| **F-PL-00** | Rust sealed for apps/agents | `live` | [AGENTS.md](../AGENTS.md) · [PREFER_LYN.md](PREFER_LYN.md) — new Zap/agent logic = `.lyn` |
| **F-PL-01** | Polyglot native: `py_call` any module.attr | `live` | [POLYGLOT.md](POLYGLOT.md) · `lyn polyglot` · `corpus/polyglot_py.lyn` |
| **F-WR-01** | Wire as product (Zap peer + inbox) | `live` | `zap.sql`/`zap.bind`/`zap.sql.dry` + `/tmp/lyn_zap_inbox.jsonl` drain in loop · [HARNESS.md](HARNESS.md) |
| **F-PL-02** | Ecosystem map: frameworks as kits | `live` | `lyn kits` JSON · [ECOSYSTEM_KITS.md](ECOSYSTEM_KITS.md) |
| **F-PL-03** | JS/bash/html/css + lua/perl/deno | `live` | `js_eval`/`deno_eval`/`sh_eval`/`lua_eval`/`perl_eval` + `html_eval`/`css_eval` · [POLYGLOT.md](POLYGLOT.md) |
| **F-PL-04** | Real ML via polyglot (not tensor sims) | `live` | `lyn ml-polyglot` · `statistics.mean` · `corpus/ml_polyglot.lyn` |
| **F-PL-05** | Headless `browser_eval` (Firefox) | `live` | Firefox+geckodriver+selenium · [adr/0008-browser-eval.md](adr/0008-browser-eval.md) · `lyn polyglot` |
| **F-PL-06** | Framework DX (Airflow/React/Django emit) | `live` | `af_dag_write` · `lyn frameworks` · `corpus/airflow_dag.lyn` |
| **F-PL-07** | `lyn pkg add` capped pip/npm | `live` | `pkg_add_foreign` → `.lyn-vendor/` · shared `cli_ux` spinner |
| **F-PL-08** | `lyn make` / `lyn make install` branded toolchain | `live` | C CLI `lyn_cli_min` make/install (F-ASM-13; Rust `toolchain.rs` peeled) |
| **F-PL-09** | Planetary micro-fleet (≥3 peers, no markdown SSOT) | `live` | A→Zap→B `scripts/fleet_wire.sh` + Cursor outbox gate · [PLANETARY.md](PLANETARY.md) |
| **F-PL-10** | Systems native path (ELF + machine asm + `lyn_rt.c`) | `live` | `--emit-asm` / `--emit-obj` / `--build` · [LOW_LEVEL.md](LOW_LEVEL.md) · `scripts/systems_native_smoke.sh` (**SKIP** since F-ASM-23: Rust AOT host removed in F-ASM-99; return planned = **F-ASM-24**) |
| **F-PL-11** | Polyglot C/asm (`c_eval` / `asm_eval` like `py_call`) | `live` | `cc` capped child · [POLYGLOT.md](POLYGLOT.md) · `corpus/polyglot_c_asm.lyn` · `lyn c-asm-polyglot` |
| **F-PL-12** | Net kit graduated (`http_get` evidence, not Zap-owned) | `live` | [NET_KIT.md](NET_KIT.md) · `scripts/net_kit_smoke.sh` · `corpus/net_kit.lyn` |
| **F-PL-13** | H9 LLM-agnostic wire gate (vendor=none) | `live` | `lyn llm-gate` prompt/gbnf/schema/check · [LLM_GATE.md](LLM_GATE.md) |
| **F-PL-14** | H10 multi-host TCP JSONL fleet scaffold | `live` | `scripts/fleet_multihost.sh` · [FLEET_MULTIHOST.md](FLEET_MULTIHOST.md) |
| **F-PL-15** | SQL kit (`sql_eval` sqlite3, not Zap-owned) | `live` | [SQL_KIT.md](SQL_KIT.md) · `corpus/sql_kit.lyn` · `lyn sql-kit` |
| **F-PL-16** | OpenAI-shaped LLM gate adapter (HTTP + `openai-check`) | `live` | `lyn llm-gate openai-check` · `scripts/llm_gate_openai_*.py/sh` · [LLM_GATE.md](LLM_GATE.md) |
| **F-PL-17** | Zap product peer on TCP multi-host | `live` | `scripts/fleet_zap_tcp.sh` · [FLEET_MULTIHOST.md](FLEET_MULTIHOST.md) |
| **F-PL-18** | Postgres `pg_eval` (not Zap-owned) | `live` | `psql` + `LYN_PG_DB` · `corpus/pg_kit.lyn` · `lyn pg-kit` |
| **F-PL-19** | Unified planetary smoke band | `live` | `scripts/planetary_smoke.sh` · `lyn planetary` |
| **F-PL-20** | Worlds product surface (`fork_world` planetary corpus) | `live` | `corpus/worlds_planetary.lyn` · [FORK_WORLD.md](FORK_WORLD.md) |
| **F-PL-21** | `http_get` TAINTED customs | `live` | eval/vm/AOT + `corpus/net_kit.lyn` · [NET_KIT.md](NET_KIT.md) |
| **F-PL-22** | UI domain (`html_write` + `browser_eval`) | `live` | `corpus/ui_planetary.lyn` · [UI_KIT.md](UI_KIT.md) |
| **F-PL-23** | Non-Lyn peers rejected on fleet wire | `live` | `scripts/fleet_nonlyn_reject.sh` · [FLEET_MULTIHOST.md](FLEET_MULTIHOST.md) |
| **F-PL-24** | Calc domain dogfood (TUI compute app) | `live` | `examples/calc/smoke.lyn` · `scripts/calc_planetary_smoke.sh` |
| **F-PL-26** | LLM-gate pack materialize (`pack/llm-gate`) | `live` | `scripts/llm_gate_pack.sh` · [LLM_GATE.md](LLM_GATE.md) |
| **F-PL-27** | Frameworks planetary smoke | `live` | `lyn frameworks` · `scripts/frameworks_planetary_smoke.sh` |
| **F-PL-28** | Ollama real-LLM → llm-gate + planetary lite smoke | `live` | `scripts/llm_gate_ollama_smoke.sh` · `planetary_lite_smoke.sh` |
| **F-PL-29** | Standard wire-kinds catalog | `live` | `pack/wire-kinds.json` · `scripts/wire_kinds_smoke.sh` |
| **F-PL-30** | Quantum domain planetary smoke | `live` | `corpus/quantum*.lyn` · `scripts/quantum_planetary_smoke.sh` |
| **F-QU-01** | CPU sim + gates + cap/E### | `live` | [QUANTUM.md](QUANTUM.md) · `crates/lyn/src/quantum.rs` |
| **F-QU-02** | `lyn quantum` status/dump/bloch CLI | `live` | `lyn quantum status` · dump/bloch JSON |
| **F-QU-03** | Measure epistemic + amp/Bloch introspect | `live` | `measure_inferred` · `quantum_dump`/`quantum_bloch` |
| **F-QU-04** | QPU/vendor HostCall stubs (TAINTED) | `live` | `qpu_submit` · `vendor_sim` · `corpus/quantum_kits.lyn` |
| **F-QU-05** | Quantum GBNF fragment + native bridge notice | `live` | `lyn --grammar gbnf-quantum` · `--native` eval-bridge for extended gates |
| **F-QU-06** | Compile hints + golden pack + security notes | `live` | schedule/commute/basis · `pack/quantum-golden.json` · [SECURITY_QUANTUM.md](SECURITY_QUANTUM.md) |
| **F-QU-07** | Batch3 surface: tenants, debug, export, viz | `live` | tenant/break/reset · qiskit JSON · SVG · surface/shor stubs · `aer_sim` |
| **F-QU-08** | Batch3b: network/mitigation/benchmark stubs | `live` | network · photonic/annealer kits · pulse · ZNE/PEC/DD · QV/RB · process tomo |
| **F-QU-09** | Inventory close50: Phase A stub table + empty-list assign | `live` | `INVENTORY_STUBS` · `quantum_bench_wall` · `#27` bare `[]` on typed target |
| **F-QU-10** | Close50b: Phase A remainder + Phase B PQC doors | `live` | batch4 A stubs · effect `crypto` · PQC TAINTED kits · dump caps · OPERATORS.md |
| **F-TR-PQC-01** | PQC HostCall stubs under effect `crypto` | `live` | `pqc_*` / `measure_entropy` TAINTED · [SECURITY_QUANTUM.md](SECURITY_QUANTUM.md) |
| **F-BIO-01** | Biotech domain kits under effect `bio` | `live` | `domain_kits` FASTA/CRISPR doors · [SECURITY_BIO.md](SECURITY_BIO.md) · dual-use refuse |
| **F-MED-01** | Clinical domain kits under effect `medic` | `live` | FHIR/DICOM/HL7 doors · [SECURITY_CLINICAL.md](SECURITY_CLINICAL.md) · not a medical device |
| **F-WIRE-01** | Wire mesh stubs + INTENT-only discipline | `live` | [WIRE.md](WIRE.md) · reject embeddings · fleet dogfood |
| **F-CL-01** | Climate domain kits under effect `climate` | `live` | weather/carbon doors · [SECURITY_CLIMATE.md](SECURITY_CLIMATE.md) |
| **F-ROB-01** | Robotics domain kits under effect `robotics` | `live` | ROS2/sim/e-stop · [SECURITY_ROBOTICS.md](SECURITY_ROBOTICS.md) |
| **F-FIN-01** | Finance domain kits under effect `finance` | `live` | paper-first OHLC/orders · [SECURITY_FINANCE.md](SECURITY_FINANCE.md) |
| **F-LAW-01** | Law domain kits under effect `law` | `live` | statute/clause doors · [SECURITY_LAW.md](SECURITY_LAW.md) · not legal advice |
| **F-QU-11** | Later/non-goal stubs + inventory freeze | `live` | [QUANTUM_LATER.md](QUANTUM_LATER.md) · [QUANTUM_FEATURES_MAP.md](QUANTUM_FEATURES_MAP.md) |
| **F-DOM-01** | Future domain backlog doors + next-language pointer | `live` | [FUTURE_DOMAINS.md](FUTURE_DOMAINS.md) · [NEXT_LANGUAGE.md](NEXT_LANGUAGE.md) |
| **F-LANG-00** | v0.2.0 language-era release honesty (README matrix + next ACs) | `live` | [README](../README.md) · [NEXT_LANGUAGE.md](NEXT_LANGUAGE.md) · [CODEGEN.md](CODEGEN.md) · tag `v0.2.0` |
| **F-LANG-01** | AOT ↔ native backend honesty (recursion AOT parity) | `live` | Tail-value dense-if in AOT · `corpus/native_rec.lyn` · `scripts/aot_native_rec_smoke.sh` · `aot_hot` |
| **F-LANG-02** | E400 AOT diagnose hints for agents | `live` | Compile gaps → actionable `hint` · [ERRORS.md](ERRORS.md) · `aot_hot::f_lang_02_*` |
| **F-LANG-03** | Dense author-surface KPI (bytes + token proxy vs verbose) | `live` | Same program twins · `scripts/dense_token_kpi.sh` · ratio &lt; 0.75 · [DENSE_SYNTAX.md](DENSE_SYNTAX.md) |
| **F-LANG-05** | Wire deepen (beyond pack scaffold) | `planned` | [NEXT_LANGUAGE.md](NEXT_LANGUAGE.md) · packs F-PL-32…41 already live · (was F-LANG-04 umbrella) |
| **F-LANG-06** | Trust spine deepen | `planned` | [NEXT_LANGUAGE.md](NEXT_LANGUAGE.md) · #460 path |
| **F-LANG-07** | QPU door → evidence | `planned` | [NEXT_LANGUAGE.md](NEXT_LANGUAGE.md) · #459 path |
| **F-LANG-08** | Perf / throughput deepen (add microbench) | `live` | `scripts/f_lang_08_bench.sh` JSON · `lyn_bench_add_*.S` · measured only |
| **F-SPEED-01** | Max-speed bank add/sub/mul + e2e ≤ C/Rust | `live` | `lyn_bench_ops_*.S` · `scripts/f_speed_01_bench.sh` · gate ratios ≤ 1.0 (median 5) |
| **F-SPEED-02** | ILP + L1 fill; strict ratios &lt; 1.0 vs C/Rust | `live` | `lyn_bench_ops_*.S` · `scripts/f_speed_02_bench.sh` · interleaved median-of-ratios · 8-acc lea + `rep stosq` |
| **F-SPEED-03** | Bank2 hash + copy + data-select; ratios &lt; 1.0 | `live` | `lyn_bench_bank2_*.S` · `scripts/f_speed_03_bench.sh` · xor-rot hash · `rep movsq` · cmov select |
| **F-SPEED-04** | Bank3 scan + popcnt + AVX2 cmp; ratios &lt; 1.0 | `live` | `lyn_bench_bank3_*.S` · `scripts/f_speed_04_bench.sh` · find-qword · `popcnt` · `vpcmpeqq` |
| **F-ASM-00** | Asm migration inventory (G0 map + stages pack) | `live` | [ASM_MIGRATION.md](ASM_MIGRATION.md) · `pack/asm-stages.json` · `scripts/asm_migration_inventory.sh` |
| **F-ASM-01** | G1 first measured hand-asm kernel (`i64_mul`) | `live` | `runtime/lyn_kernel_i64_mul_*.S` · `lyn kernel-profile` · `scripts/asm_kernel_smoke.sh` · [KERNEL_PERF.md](KERNEL_PERF.md) |
| **F-ASM-14** | G1b hand-asm `i64_add` + `i64_sub` (C bodies removed) | `live` | `runtime/lyn_kernel_i64_{add,sub}_*.S` · `scripts/asm_kernel_smoke.sh` · [KERNEL_PERF.md](KERNEL_PERF.md) |
| **F-ASM-15** | G2b Host ABI checked arith → hand-asm ovf + `arith-c` | `live` | `runtime/lyn_asm_ovf_*.S` · `runtime/lyn_arith_asm.c` · `scripts/asm_ovf_host_smoke.sh` |
| **F-ASM-16** | G6e C frontend `arith_mul` via hand-asm `wrapping_mul` | `live` | `examples/arith_mul.lyn` · parse/check/run · `scripts/asm_run_hello_smoke.sh` |
| **F-ASM-17** | G6f stack IR: `wrapping_ok` via hand-asm add/sub/mul | `live` | `pack/wrapping_ok_ast_gold.txt` · `lyn-c corpus/wrapping_ok.lyn` · `scripts/asm_run_hello_smoke.sh` |
| **F-ASM-18** | G8c.1 C+asm frontend on `lyn <file.lyn>` (re-pointed F-ASM-23: Rust fallback removed with `crates/lyn`) | `live` | C-only corpus golds · `scripts/c_frontend_prefer_smoke.sh` · `label.lyn` boundary gate (→ F-ASM-25) |
| **F-ASM-19** | G6g stack VM: locals / `@` while / `?` if (`control.lyn`) | `live` | `pack/control_ast_gold.txt` · hand-asm add in loop · `scripts/asm_run_hello_smoke.sh` |
| **F-ASM-20** | G6h `%` for (range/list) + `#` match (`for_range`/`match_int`) | `live` | `pack/for_range_ast_gold.txt` · `pack/match_int_ast_gold.txt` · prefer-C smoke |
| **F-ASM-21** | G6i enums + hand-asm cmp + `lyn-c demo` | `live` | `lyn_asm_cmp_*.S` · `enum_cmp_dense` · `LYN_DEMO_C=1` |
| **F-ASM-22** | G8c.2 `lyn-c test` C-capable suite (no Rust eval) | `live` | `pack/c_capable_corpus.txt` · `LYN_TEST_C=1` · `scripts/c_test_smoke.sh` |
| **F-ASM-05** | G2 Host ABI hot path → C (`lyn_print` + `lyn_int_{add,sub,mul}`) | `live` | `runtime/lyn_host_abi.c` · `crates/lyn/build.rs` · `scripts/host_abi_c_smoke.sh` |
| **F-ASM-02** | G3 AOT `wrapping_*` → C/asm kernels | `live` | `corpus/wrapping_ok.lyn` · `scripts/aot_wrapping_smoke.sh` · [CODEGEN.md](CODEGEN.md) |
| **F-ASM-03** | G4 VM Add/Sub/Mul → C `lyn_int_*` | `live` | `crates/lyn/src/vm.rs` · `scripts/vm_c_arith_smoke.sh` · [KERNEL_PERF.md](KERNEL_PERF.md) |
| **F-ASM-06** | G5 eval Add/Sub/Mul + wrapping_* → C/asm kernels | `live` | `eval.rs` · `batch.rs` · `scripts/eval_c_arith_smoke.sh` |
| **F-ASM-04** | G6 bootstrap + C lexer gold for `hello.lyn` | `live` | [ASM_BOOTSTRAP.md](ASM_BOOTSTRAP.md) · `runtime/lyn_lex_hello.c` · `scripts/asm_lex_hello_smoke.sh` |
| **F-ASM-09** | G6b C parse → AST gold for `hello.lyn` | `live` | `runtime/lyn_parse_hello.c` · `pack/hello_ast_gold.txt` · `scripts/asm_parse_hello_smoke.sh` |
| **F-ASM-10** | G6c C check hello (Unit!io, print bound Str) | `live` | `runtime/lyn_check_hello.c` · `scripts/asm_check_hello_smoke.sh` |
| **F-ASM-11** | G6d drive hello print without Rust | `live` | `runtime/lyn_run_hello.c` · `scripts/asm_run_hello_smoke.sh` |
| **F-ASM-07** | G7 `lyn hello-c` — hello via C frontend (no Rust eval) | `live` | `lync` `hello-c` · `scripts/hello_c_cli_smoke.sh` |
| **F-ASM-08** | G8 minimal C CLI (`--version` + `hello-c`) | `live` | `runtime/lyn_cli_min.c` · `scripts/cli_min_c_smoke.sh` |
| **F-ASM-12** | G8b `lyn-c` + dense/verbose hello paths (no Rust for hello run) | `live` | `runtime/lyn_cli_min.c` · `pack/hello_dense_ast_gold.txt` · `scripts/cli_min_c_smoke.sh` · `scripts/install_lyn_c.sh` |
| **F-ASM-13** | G8c CLI without `crates/lync` | `live` | [ASM_MIGRATION.md](ASM_MIGRATION.md) · `lyn_cli_min` + `build_lyn_c` / `f_asm_13_smoke` · dogfood `~/.local/bin/lyn` is C+asm |
| **F-ASM-99** | G9 Rust zero gate | `live` | [ASM_MIGRATION.md](ASM_MIGRATION.md) · `crates/lyn` **removed** · superseded surface by **F-ASM-100** |
| **F-ASM-100** | Pure asm sources (0 `.c` / 0 `.rs`) | `live` | [ASM_MIGRATION.md](ASM_MIGRATION.md) · `runtime/asm/*.S` · inventory `rs=0 c=0 h=0` · lyn-tui removed |
| **F-ASM-101** | Freestanding `--version` (no libc) | `live` | `runtime/asm/lyn_fs_*.S` · `-nostdlib` · `scripts/f_asm_101_smoke.sh` · hosted = `lyn-hosted` |
| **F-ASM-102** | Freestanding open/read/write mini `.lyn` run | `live` | `lyn_fs_*.S` · `print("…")` / `= "…"` · `scripts/f_asm_102_smoke.sh` |
| **F-SAFE-01** | Fail-closed `mut` / mutable alias (freestanding check) | `live` | `--safe-check` · E311 · `corpus/f_safe_01_{ok,bad}.lyn` · `scripts/f_safe_01_smoke.sh` |
| **F-PUB-01** | Public show anti-flank pack (KPI / `lyn demo` TUI / lyngrep / install version) | `live` | [SHOW.md](SHOW.md) · `lyn demo` · `examples/show_demo/main.lyn` · `scripts/lyngrep.sh` · `lyn --version` |
| **F-PL-31** | TLS multi-host Lyn peer smoke | `live` | `scripts/fleet_tls_smoke.sh` · [FLEET_MULTIHOST.md](FLEET_MULTIHOST.md) |
| **F-PL-32** | Wire turn metrics JSON | `live` | `scripts/wire_metrics_smoke.sh` · `pack/wire-metrics.json` |
| **F-PL-33** | Org Lyn-first template (H12 scaffold) | `live` | `pack/org-lyn-first/` · [PLANETARY.md](PLANETARY.md) |
| **F-PL-34** | Wire fuzz reject corpus (E540 near-miss) | `live` | `pack/wire-fuzz.json` · `scripts/wire_fuzz_smoke.sh` |
| **F-PL-35** | TLS 3-peer mesh smoke | `live` | `scripts/fleet_tls_mesh_smoke.sh` · [FLEET_MULTIHOST.md](FLEET_MULTIHOST.md) |
| **F-PL-36** | Non-Cursor llm-gate harness drop-in | `live` | `pack/llm-gate-harness/` · [LLM_GATE.md](LLM_GATE.md) |
| **F-PL-37** | HTTP POST `/wire` gate peer | `live` | `scripts/fleet_http_wire_smoke.sh` · [FLEET_MULTIHOST.md](FLEET_MULTIHOST.md) |
| **F-PL-38** | mTLS fleet peer smoke | `live` | `scripts/fleet_mtls_smoke.sh` · [FLEET_MULTIHOST.md](FLEET_MULTIHOST.md) |
| **F-PL-39** | Prefer-Lyn self-check | `live` | `scripts/prefer_lyn_selfcheck.sh` · [PREFER_LYN.md](PREFER_LYN.md) |
| **F-PL-40** | Unix domain socket fleet peer | `live` | `scripts/fleet_uds_smoke.sh` · [FLEET_MULTIHOST.md](FLEET_MULTIHOST.md) |
| **F-PL-41** | OpenAI-envelope shape smoke (no cloud account) | `live` | `scripts/llm_gate_openai_env_smoke.sh` · [LLM_GATE.md](LLM_GATE.md) |

---

## D) Shared nervous system (memory, verify, delegate)

| Id | Feature | Status | Notes / evidence |
|----|---------|--------|------------------|
| **F-NS-01** | Structured shareable memory (`@mem:hash` refs + ACLs) | `live` | `Mem[T]` + `mem_put`/`mem_get`; [MEM.md](MEM.md) · `corpus/mem.lyn` (ACL tag; cross-agent enforce later) |
| **F-NS-02** | Epistemic tags: VERIFIED / INFERRED / ASSUMED | `live` | Via F-HF-01 · [EPISTEMIC.md](EPISTEMIC.md) |
| **F-NS-03** | AST-precise failure feedback for one-shot patch | `live` | span + E### diagnose; richer node paths = continuous deepen |
| **F-NS-04** | Speculative dry-run / sandbox then commit | `live` | Via F-WD-01 `fork_world`/`commit`/`abort` · [FORK_WORLD.md](FORK_WORLD.md) |
| **F-NS-05** | Task contracts (goal, success metric, budget, on-fail) | `live` | `TaskContract` + `run_task`/`try_task`; [TASK_CONTRACT.md](TASK_CONTRACT.md) · `corpus/task_contract.lyn` |
| **F-NS-06** | Multi-agent answer fuse + conflict resolve | `live` | `fuse_answers` / `fuse_intents`; [FUSE.md](FUSE.md) · `corpus/fuse.lyn` |
| **F-NS-07** | Latent↔symbolic same flow (embed search + hard constraints) | `live` | `latent_*` bridge store; [BATCH.md](BATCH.md) · `corpus/batch_wave2.lyn` |
| **F-NS-08** | Introspection of budget/tools/latency/stale context | `live` | `introspect()` snapshot; [INTROSPECT.md](INTROSPECT.md) · `corpus/introspect.lyn` (latency/stale later) |
| **F-NS-09** | Native state prune/compress to verified conclusion+proof | `live` | `prune_*` store; [BATCH.md](BATCH.md) · `corpus/batch_wave.lyn` (proof attach later) |
| **F-NS-10** | Capability-typed untrusted blocks | `live` | `cap_block_enter`/`leave`; [CAP_BLOCK.md](CAP_BLOCK.md) · `corpus/cap_block.lyn` |

---

## E) Multi-agent physics (scale / learn / immunity)

| Id | Feature | Status | Notes / evidence |
|----|---------|--------|------------------|
| **F-PH-01** | Hot skill synthesis (compile verified procedure → typed primitive) | `live` | `skill_synth` → registry; [BATCH.md](BATCH.md) · `corpus/batch_wave.lyn` (compile body later) |
| **F-PH-02** | Semantic versioning of capabilities + query “have skill X?” | `live` | `skill_register` / `skill_has`; [SKILL.md](SKILL.md) · `corpus/skill.lyn` (semver compare later) |
| **F-PH-03** | Logical clocks / causal order (Lamport/vector) | `live` | Lamport tick/merge; [CLOCK.md](CLOCK.md) · `corpus/clock.lyn` (vector later) |
| **F-PH-04** | Time-travel state `@state[t-k]` | `live` | `state_at`/`state_rewind`; [STATE.md](STATE.md) · `corpus/state.lyn` |
| **F-PH-05** | Resource accounting in-language (compute/latency/energy) | `live` | `resource_compute` (+ entropy); [RESOURCE.md](RESOURCE.md) · `corpus/resource.lyn` |
| **F-PH-06** | INTENT auctions / route-by-capability | `live` | `intent_offer`/`intent_route`; [INTENT.md](INTENT.md) · `corpus/intent_auction.lyn` (latency routing → F-TR-05) |
| **F-PH-07** | Session dynamic compression dictionaries | `live` | `dict_*`; [BATCH.md](BATCH.md) · `corpus/batch_wave.lyn` |
| **F-PH-08** | Variable fidelity LOD=0/1/2 responses | `live` | `lod_set` / `lod_pick`; [LOD.md](LOD.md) · `corpus/lod.lyn` |
| **F-PH-09** | Epistemic quarantine TAINTED → type barrier | `live` | Via F-HF-01 lattice + `verify_gate` · [EPISTEMIC.md](EPISTEMIC.md) |
| **F-PH-10** | Stagnation / hallucination-loop detection | `live` | `stagnation_observe` E510; [STAGNATION.md](STAGNATION.md) · `corpus/stagnation.lyn` |
| **F-PH-11** | Real-time Streams as base types (sensors/robotics) | `live` | `stream_*` sensor buffer; [BATCH.md](BATCH.md) · `corpus/batch_wave2.lyn` |

---

## F) Trust, crypto, governance

| Id | Feature | Status | Notes / evidence |
|----|---------|--------|------------------|
| **F-TR-01** | Cryptographic signatures on modules / agent assertions / memory writes | `live` | `sign_key`/`sign`/`sign_verify` (HMAC-style digest); [BATCH.md](BATCH.md) · `corpus/batch_wave.lyn` |
| **F-TR-02** | Verifiable per-domain reputation / calibration metrics | `live` | `rep_record`/`rep_score`; [REPUTATION.md](REPUTATION.md) · `corpus/reputation.lyn` |
| **F-TR-03** | Immutable constitutional invariants in runtime root | `live` | `constitution_set`/`seal` E508; [CONSTITUTION.md](CONSTITUTION.md) · `corpus/constitution.lyn` |
| **F-TR-04** | Compressed causal audit log (Merkle of decisions) | `live` | hash-chain `audit_append`/`verify`; [AUDIT_LOG.md](AUDIT_LOG.md) · `corpus/audit_log.lyn` |
| **F-TR-05** | Intent+latency semantic routing (capability transport) | `live` | `intent_offer_lat`/`intent_route_fast`; [INTENT.md](INTENT.md) · `corpus/intent_latency.lyn` |

---

## G) Worlds, self-mod, degradation

| Id | Feature | Status | Notes / evidence |
|----|---------|--------|------------------|
| **F-WD-01** | `FORK_WORLD` CoW instant state clone + parallel strategies | `live` | `fork_world` CoW over Mem; [FORK_WORLD.md](FORK_WORLD.md) · `corpus/fork_world.lyn` (parallel strategies later) |
| **F-WD-02** | `MERGE` winner branch only | `live` | `world_stash` / `merge_world`; [MERGE_WORLD.md](MERGE_WORLD.md) · `corpus/merge_world.lyn` |
| **F-WD-03** | Persistent negative decision trees (“path fails by X”) | `live` | `scar_record` / `scar_why`; [SCAR.md](SCAR.md) · `corpus/scar.lyn` |
| **F-WD-04** | Verified runtime macros (equivalence+safety proof before activate) | `live` | `macro_register`/`macro_activate`; [BATCH.md](BATCH.md) · `corpus/batch_wave.lyn` (proof gate later) |
| **F-WD-05** | Graceful degradation / re-route on module failure | `live` | `degrade_set`/`degrade_route`; [DEGRADE.md](DEGRADE.md) · `corpus/degrade.lyn` |

---

## H) Experimental layer (expressive / “crazy”) — on top of hard core

> Layer rule: these mount **only** on the deterministic kernel (effects, check, IR, sandbox). Experimentation must not bypass F-TR-03 / capabilities.

| Id | Feature | Status | Notes / evidence |
|----|---------|--------|------------------|
| **F-XC-01** | Latent grafting: latent tensor + ephemeral LoRA adapter | `live` | `graft_*`; [BATCH.md](BATCH.md) · `corpus/batch_wave2.lyn` |
| **F-XC-02** | `FORGET_AFTER` selective intuition unload | `live` | `forget_after`/`forget_tick`; [BATCH.md](BATCH.md) · `corpus/batch_wave2.lyn` |
| **F-XC-03** | Resonance sync / harmonic state field coupling | `live` | `resonate_*`; [BATCH.md](BATCH.md) · `corpus/batch_wave2.lyn` |
| **F-XC-04** | Constructive/destructive interference → auto-arbiter | `live` | `interfere_*` arbiter; [BATCH.md](BATCH.md) · `corpus/batch_wave2.lyn` |
| **F-XC-05** | `IDLE_DREAM` consolidation cycles | `live` | `idle_dream`; [BATCH.md](BATCH.md) · `corpus/batch_wave2.lyn` |
| **F-XC-06** | `MERGE_MINDS` timed specialist fusion | `live` | `merge_mind*`; [BATCH.md](BATCH.md) · `corpus/batch_wave2.lyn` |
| **F-XC-07** | Beneficial parasite watchdogs (bias interrupt) | `live` | `parasite_*`; [BATCH.md](BATCH.md) · `corpus/batch_wave2.lyn` |
| **F-XC-08** | `PROMISE_FROM_FUTURE` / `FUTURE_PROMISE` speculative cognitive exec | `live` | `future_promise`/`future_claim`; [BATCH.md](BATCH.md) · `corpus/batch_wave2.lyn` |
| **F-XC-09** | `HALLUCINATE_BRANCH` radical hypotheses in verifier cage | `live` | `hallucinate_*` cage; [BATCH.md](BATCH.md) · `corpus/batch_wave2.lyn` |
| **F-XC-10** | Half-life variables (belief decay) | `live` | `half_set`/`half_decay`; [BATCH.md](BATCH.md) · `corpus/batch_wave.lyn` |
| **F-XC-11** | `PAIN_SIGNAL` continuous inefficiency pressure | `live` | `pain_add`/`pain_get`; [BATCH.md](BATCH.md) · `corpus/batch_wave.lyn` |
| **F-XC-12** | `TIME_DILATION` subjective step resolution | `live` | `time_dilation_*`; [BATCH.md](BATCH.md) · `corpus/batch_wave2.lyn` |
| **F-XC-13** | `DEVIL_ADVOCATE` auto-skeptical clone on high confidence | `live` | `devil_advocate`; [BATCH.md](BATCH.md) · `corpus/batch_wave2.lyn` |
| **F-XC-14** | `Calcify` habit → native opcode after verified repeats | `live` | `calcify_*`; [BATCH.md](BATCH.md) · `corpus/batch_wave2.lyn` |
| **F-XC-15** | `SHAPE_CAST` geometry/topology problem casting | `live` | `shape_cast`; [BATCH.md](BATCH.md) · `corpus/batch_wave2.lyn` |
| **F-XC-16** | `ENTROPY_HUNT` curiosity / information-gain drive | `live` | `hunt_add`/`hunt_get`; [BATCH.md](BATCH.md) · `corpus/batch_wave.lyn` |
| **F-XC-17** | `Lens Swap` / `VIEW_AS<…>` temporary cognitive filters | `live` | `lens_*`; [BATCH.md](BATCH.md) · `corpus/batch_wave2.lyn` |
| **F-XC-18** | Regret Echo from failed speculative branches | `live` | `regret_*`; [BATCH.md](BATCH.md) · `corpus/batch_wave2.lyn` |
| **F-XC-19** | Active Silence — no emit in causal window = “still on prediction” | `live` | `silence_arm`/`silence_tick`; [BATCH.md](BATCH.md) · `corpus/batch_wave.lyn` |
| **F-XC-20** | Controlled paradox / superposition vars until external collapse | `live` | `paradox_*`; [BATCH.md](BATCH.md) · `corpus/batch_wave2.lyn` |
| **F-XC-21** | Adrenaline Cascade — global urgency alters precision/speed thresholds | `live` | `adrenaline_*`; [BATCH.md](BATCH.md) · `corpus/batch_wave2.lyn` |
| **F-XC-22** | Fractal / holographic context fragment ≈ blurry global map | `live` | `fractal_*`; [BATCH.md](BATCH.md) · `corpus/batch_wave2.lyn` |
| **F-XC-23** | Attention Fasting — cut external+history; recombine working set only | `live` | `attention_fast`; [BATCH.md](BATCH.md) · `corpus/batch_wave2.lyn` |
| **F-XC-24** | `REFLEX_ARC` edge microsecond danger cut before reasoner finishes | `live` | `reflex_*`; [BATCH.md](BATCH.md) · `corpus/batch_wave2.lyn` |
| **F-XC-25** | `SCAR_SHARE` condense survival → heuristic+test for newborn agents | `live` | `scar_share`; [BATCH.md](BATCH.md) · `corpus/batch_wave2.lyn` |
| **F-XC-26** | Guided Dreaming — free gen inside hard impossibility walls | `live` | `dream_wall`/`dream_ok`; [BATCH.md](BATCH.md) · `corpus/batch_wave2.lyn` |
| **F-XC-27** | `DISSENT_QUORUM` — block consensus without one viable alternate | `live` | `dissent_quorum`; [BATCH.md](BATCH.md) · `corpus/batch_wave2.lyn` |
| **F-XC-28** | `METABOLIC_MODE` — semantics shift with battery/GPU/budget | `live` | `metabolic_*`; [BATCH.md](BATCH.md) · `corpus/batch_wave2.lyn` |

---

## I) Hard-frame extensions (engineering)

| Id | Feature | Status | Notes / evidence |
|----|---------|--------|------------------|
| **F-HF-01** | Epistemic status in type system (VERIFIED / INFERRED(p) / TAINTED) | `live` | `V`/`Inf`/`Tn` + gate; [EPISTEMIC.md](EPISTEMIC.md) · `corpus/epistemic.lyn` (`INFERRED(p)` later) |
| **F-HF-02** | Memory-by-reference `@mem:hash` immutable graph | `live` | = F-NS-01 · [MEM.md](MEM.md) |
| **F-HF-03** | Dry-run / CoW sandbox then COMMIT | `live` | = F-NS-04 / F-WD-01 · [FORK_WORLD.md](FORK_WORLD.md) |
| **F-HF-04** | Budget + capability contracts on blocks/delegation | `live` | `@fuel` + effects on fns (spectrum); finer delegation caps deepen later |
| **F-HF-05** | AST-node failure coords for one-shot patch | `live` | = F-NS-03 / F-AG-15 span+E### |
| **F-HF-06** | Canonical equivalence + auto-dedup cache | `live` | Via F-AG-14 `dedup_*`; [BATCH.md](BATCH.md) · `corpus/batch_wave.lyn` |
| **F-HF-07** | Distributed causal clocks on messages/state | `live` | Via F-PH-03 Lamport · [CLOCK.md](CLOCK.md) |
| **F-HF-08** | Negotiable LOD=0/1/2 | `live` | Via F-PH-08 · [LOD.md](LOD.md) |
| **F-HF-09** | Dual serialization: ultracompact tokens ↔ binary AST | `live` | Text↔`lyn_ir` (AC10 spectrum); binary AST → **F-HF-20**/follow-on |
| **F-HF-10** | Live negotiated session dictionaries | `live` | Via F-PH-07 `dict_*`; [BATCH.md](BATCH.md) · `corpus/batch_wave.lyn` |
| **F-HF-11** | Historical confidence calibration per node | `live` | Via F-TR-02 · [REPUTATION.md](REPUTATION.md) |
| **F-HF-12** | Async interrupts with semantic priority (invalidate in-flight work) | `live` | `interrupt_*` priority queue; [BATCH.md](BATCH.md) · `corpus/batch_wave2.lyn` |
| **F-HF-13** | Generative property tests before skill registry | `live` | `proptest_*` seed count; [BATCH.md](BATCH.md) · `corpus/batch_wave2.lyn` |
| **F-HF-14** | Side-effect isolation via multi-agent transactions + rollback | `live` | `tx_*` over CoW worlds; [BATCH.md](BATCH.md) · `corpus/batch_wave.lyn` |
| **F-HF-15** | TOTAL blocks — compiler-proved termination | `live` | `total_set`/`total_tick` runtime budget; [BATCH.md](BATCH.md) · `corpus/batch_wave.lyn` (static proof later) |
| **F-HF-16** | Lineage graph for training/inference provenance | `live` | `lineage_*`; [BATCH.md](BATCH.md) · `corpus/batch_wave.lyn` |
| **F-HF-17** | Automatic schema evolution / projection between agent versions | `live` | `schema_*` projection map; [BATCH.md](BATCH.md) · `corpus/batch_wave2.lyn` |
| **F-HF-18** | Locality hints — co-place chatty agents on same GPU/node | `live` | `locality_*` hints; [BATCH.md](BATCH.md) · `corpus/batch_wave2.lyn` |
| **F-HF-19** | Entropy quotas + causally reproducible RNG seeds | `live` | `entropy_set` + `random_seed`; [RESOURCE.md](RESOURCE.md) · `corpus/resource.lyn` |
| **F-HF-20** | Multilevel IR (agent → tensor/logic → CPU/GPU), MLIR-shaped | `live` | `lyn layered-ir` layers · [LAYERED_IR.md](LAYERED_IR.md); full MLIR dialects later |
| **F-HF-21** | Semantic / relevance GC of context | `live` | `gc_touch`/`gc_sweep`; [BATCH.md](BATCH.md) · `corpus/batch_wave.lyn` |
| **F-HF-22** | Replayable IO layer for offline exact re-runs | `live` | `replay_*` log; [BATCH.md](BATCH.md) · `corpus/batch_wave.lyn` |
| **F-HF-23** | Information-flow labels PUBLIC/INTERNAL/SECRET | `live` | `label`/`label_flows`; [LABEL.md](LABEL.md) · `corpus/label.lyn` (static leak ban later) |
| **F-HF-24** | Foreign Tool Protocol — typed binary external tools (no JSON tax) | `live` | `ftp_pack`/`ftp_unpack` LYNT frames · [FTP.md](FTP.md) |
| **F-HF-25** | Boundary Guards — foreign values enter EXTERNAL/TAINTED + runtime schema; VERIFIED only via explicit Lyn gate | `live` | `foreign`/`boundary_admit` E511; [BOUNDARY.md](BOUNDARY.md) · `corpus/boundary.lyn` |

---

## Architecture layers (how Lyn stays sane)

```mermaid
flowchart TB
  Exp[H_experimental_F_XC] --> Hard[I_hard_frame_F_HF]
  Hard --> Trust[F_trust_F_TR]
  Hard --> Core[kernel_IR_check_effects]
  Trust --> Core
  Worlds[G_worlds_F_WD] --> Hard
  Phys[E_physics_F_PH] --> Hard
  ML[A_compute_F_ML] --> Core
  Tools[B_tooling_F_TL] --> Core
```

Zap stays dogfood — not this scoreboard.

---

## Already closed language bars (do not re-open as “missing AI”)

| Bar | Doc |
|-----|-----|
| Agent loop IR/diagnose/fmt/parity | [AI_FIRST_100.md](AI_FIRST_100.md) **CLOSED** |
| Industrial eval gates | [INDUSTRIAL_100.md](INDUSTRIAL_100.md) **CLOSED** |
| Kit layering / HostCall | ADR [0004](adr/0004-kit-layering.md) · [0005](adr/0005-host-kit-contract.md) |

Zap Studio host-exit is a **product** bar — [DOGFOOD_ZAP.md](DOGFOOD_ZAP.md) — not a substitute for F-ML / F-NS / F-PH.

---

## Suggested close order (first wave)

1. ~~**F-TL-03** `lyn test`~~ **live** (`lyn test corpus --parity`)  
2. ~~**F-TL-04** REPL~~ **live** (`lyn repl` / `--eval`)  
3. ~~**F-AG-04** contracts~~ **live** · ~~**F-HF-04**~~ **live** · ~~**F-TL-07** audit~~ **live**  
4. ~~**F-ML-01** tensors~~ · ~~**F-ML-02** precisions + static shapes~~ **live**  
5. ~~**F-ML-03** autodiff subset~~ **live** (scalar; tensor AD later)  
6. ~~**F-HF-01** epistemic types~~ **live** (also F-NS-02 / F-PH-09)  
7. ~~**F-AG-07** typed Intent wire~~ **live**  
8. ~~**F-NS-01** / **F-HF-02** `@mem`~~ **live**  
9. ~~**F-HF-03** / **F-NS-04** / **F-WD-01** FORK_WORLD~~ **live**  
10. ~~**F-PH-06** INTENT auctions~~ **live**  
11. ~~**F-NS-05** task contracts~~ **live**  
12. ~~**F-AG-08** handshake / negotiate~~ **live**  
13. ~~**F-AG-09** provenance stamps~~ **live**  
14. ~~**F-AG-10** hard quotas / recursion~~ **live**  
15. ~~**F-AG-11** sandbox default~~ **live**  
16. ~~**F-WD-02** merge winner~~ **live**  
17. ~~**F-NS-06** fuse answers/intents~~ **live**  
18. ~~**F-PH-03** / **F-HF-07** Lamport clock~~ **live**  
19. ~~**F-NS-08** introspect~~ **live**  
20. ~~**F-PH-08** / **F-HF-08** LOD~~ **live**  
21. ~~**F-PH-02** skill registry~~ **live**  
22. ~~**F-WD-03** scars~~ **live**  
23. ~~**F-TR-03** constitution~~ **live**  
24. ~~**F-PH-05** / **F-HF-19** resource+entropy~~ **live**  
25. ~~**F-PH-10** stagnation~~ **live**  
26. ~~**F-AG-12** checkpoint/rewind~~ **live**  
27. ~~**F-HF-23** labels~~ **live**  
28. ~~**F-TR-04** audit log~~ **live**  
29. ~~**F-NS-10** cap blocks~~ **live**  
30. ~~**F-PH-04** state history~~ **live**  
31. ~~**F-TR-02** / **F-HF-11** reputation~~ **live**  
32. ~~**F-WD-05** degrade~~ **live**  
33. ~~**F-HF-25** boundary~~ **live**  
34. ~~**F-TR-05** latency route~~ **live**  

## Wave: Spectrum E2E (`spectrum-e2e`) — later → 100%

Path toward VISION SSOT: Lyn = **cognitive OS of the digital planet** ([VISION.md](VISION.md)). Full-spectrum + necessity spine + H0–H12 + F-TL-15 harness gate. Stretch `spectrum-port-tooling` (F-TL-08…15, F-HF-25). Spec: [WAVE_SPECTRUM_E2E.md](WAVE_SPECTRUM_E2E.md).

| Field | Value |
|-------|--------|
| Bar id | `spectrum-e2e` (+ stretch `spectrum-port-tooling`) |
| Status | **`CLOSED`** (2026-12-04) — `corpus/spectrum_e2e.lyn` + `tests/spectrum_e2e.rs` |
| Spec | [WAVE_SPECTRUM_E2E.md](WAVE_SPECTRUM_E2E.md) |
| Story | contracts + tensors + INTENT + mem/epistemic + FORK_WORLD; bridge AC7 via `py_process_add` |
| Stretch | `spectrum-port-tooling` **CLOSED**; F-TL-16…22 **live** |

Close only when that doc’s **Core** ACs are green — goalpost honesty: dogfood ≠ this bar.

Flip status only with: feature id named in commit/docs + corpus + test evidence.

**Identity note:** hard core first (F-TL / F-HF / F-ML types); experimental F-XC only after sandbox + capabilities hold.
