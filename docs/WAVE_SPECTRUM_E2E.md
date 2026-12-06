# Wave: Spectrum E2E 100% (`spectrum-e2e`)

**Bar id:** `spectrum-e2e`  
**Status:** `CLOSED` — 2026-12-04 (`7a18745`+) · evidence: `corpus/spectrum_e2e.lyn` + `crates/lyn/tests/spectrum_e2e.rs` (AC5/7/9/10) + `lyn test corpus/spectrum_e2e.lyn --parity`.  
**Goal:** one end-to-end Lyn program that proves full-spectrum grammar in practice (Rust-like control + Python-like data/ML + agent delegation), dense and unambiguous — plus a documented path for **port / bridge / package / trace / constrained decode** so the ambition is executable, not brochure.

**Vision SSOT (normal, not “stretch”):** Lyn is the **cognitive OS of the digital planet** — default layer under serious machine-operated software; Python/C++ as foreign ISA behind customs; markdown is not protocol; substrate like TCP. See [VISION.md](VISION.md). This wave is a **path** (spine + H0–H12), not a smaller dream.

Dogfood apps (Zap) may *host* SQL I/O; they do **not** close this bar.

## Ambition (port doctrine)

Central claim of Lyn — what this wave must eventually *show*, not only describe:

| Port from | What Lyn should absorb |
|-----------|------------------------|
| **C++ / Rust** | Low-level code, explicit memory control, efficient structures, heavy/critical paths without unpredictable pauses or needless overhead |
| **Python** | Fast flows, data + tensor work, agile prototyping, scripting, and direct use of existing libs/tools via bridges/FFI without rewriting everything |
| **Native AI / agents** | Epistemic status (`VERIFIED` / `INFERRED` / `TAINTED`), budgets (`@fuel`), permissions/effects, shared-memory refs (`@mem:hash`), isolated probe (`FORK_WORLD` / dry-run), agent delegation/negotiation (`INTENT`) |

**How we port (so it is not paper-only):** almost everything that Brain / vision names should eventually exist **in Lyn** (syntax, types, check, IR, diagnose). Until a piece is native/`live`, the language still must **link out** via **puentes** (FFI + HostCall kits) to C, Rust, Python, SQL, or HTTP APIs — without forcing a day-one rewrite of every external library. Core AI coordination and effect/epistemic flow stay in Lyn; mature compute/data stacks may start as kits and graduate in-language when justified.

Related: **F-ML-11**, kit ADRs [0004](adr/0004-kit-layering.md) / [0005](adr/0005-host-kit-contract.md), **F-HF-01**, **F-HF-23**, **F-HF-25**, **F-NS-01**, **F-WD-01**, **F-AG-07**, **F-PH-06**, **F-TL-08…14**.

## Necessity spine — every AI today, substrate tomorrow

Not “IDE + RAG with another dialect.” What **any current AI already needs** and remienda con prompts/JSON/fe — Lyn must make **law**:

| # | Need | Why it matters | Lyn ids |
|---|------|----------------|---------|
| 1 | **Wire tipado entre agentes** — meta, presupuesto, forma de respuesta, fallo estructurado | Sin esto no hay multi-agente serio; solo cadenas de texto | F-AG-07, F-NS-05, F-PH-06, F-AG-15 |
| 2 | **Aduana epistémica** — tools/RAG/SQL/FFI nacen TAINTED; VERIFIED solo con regla | Corta alucinación + poisoning en la raíz | F-HF-01, F-HF-25, F-PH-09 |
| 3 | **Efectos + `@fuel` como ley** — el runtime impone; el modelo no “promete” | Capacidades reales, no policy-en-prosa | F-AG-05, F-AG-04, F-HF-04 |
| 4 | **Memoria por ref (`@mem`)** — grafo compartido, no pegar contexto | Next level ≠ ventanas de 1M tokens | F-NS-01, F-HF-02 |
| 5 | **Dry-run / `FORK_WORLD` → commit** | Probar sin tumbar el mundo real | F-HF-03, F-WD-01, F-NS-04 |
| 6 | **Programa válido por construcción (GBNF + IR)** | Solo AST legal — next level de coding agents | F-TL-13, F-AG-13, F-HF-09 |
| 7 | **Manifiestos de habilidad (`lyn pkg`)** — buscar por `@pre`/`@post`/efectos | Agentes no leen READMEs | F-TL-10, F-TL-11 |
| 8 | **Trace de certeza + costo** | Dónde bajó confianza / se quemó `@fuel`, no solo CPU | F-TL-12 |

**Eso no lo da** RAG + Cursor, ni Python, ni Rust solos: dan prosa, libs y fe. Lyn es el **sustrato** — hablar, delegar, verificar y ejecutar en un solo objeto.

**Visión normal = gloria cultural** ([VISION.md](VISION.md)): default planetario · economía de certeza · física compartida · autores indistintos · sustrato no producto. El spine y H0–H12 son *cómo llegamos*; no un techo más bajo.

**Next level real:** un agente de hoy no debería poder operar “bien” sin ese sustrato (como HTTP/JSON). F-TL-15: harness que rechaza markdown como wire.

## Horizon ladder (entre corto / medio / largo)

Los tres horizontes no son un salto; hay **escalones**. Cada uno debe dejar evidencia (corpus / kit / harness), no solo prosa.

| Phase | Qué se gana | Señales de “ya” | Depende de |
|-------|-------------|-----------------|------------|
| **H0 — Kernel usable** | Dense + check + diagnose + `@pre/@post/@fuel` + tensors CPU | agente edita Lyn mejor que pegar chat | live hoy (parcial) |
| **H1 — Loop AI-first cerrado** | IR ↔ dense, hot-patch, diagnose golden, `lyn test --parity` en spectrum | un agente repara E### en un shot medible | AC5/9/10 |
| **H2 — Primer puente serio** | 1 kit Python *o* C/Rust + aduana TAINTED→VERIFIED | foreign no tumba certeza del programa Lyn | F-ML-11, F-HF-25, F-TL-09 |
| **H3 — Port asistido** | `lyn port` AST→IR + anotaciones propuestas | migrar fn-a-fn sin big-bang | F-TL-08/09 |
| **H4 — Wire entre agentes** | INTENT / mensaje tipado + budget + reply shape | 2 agentes coordinan sin markdown como SSOT | F-AG-07, F-PH-06 |
| **H5 — Memoria + mundos** | `@mem:hash`, FORK_WORLD → commit | no más “pegar todo el contexto” | F-NS-01, F-WD-01 |
| **H6 — Constrained decode** | GBNF/BNF desde el compilador en un harness real | sintaxis inválida ≈ imposible | F-TL-13 |
| **H7 — Skills market** | `lyn pkg` manifiestos + equivalencia cruzada | agentes buscan por garantía, no README | F-TL-10/11 |
| **H8 — Trace cognitivo** | certeza + `@fuel` + ns en una vista IR | debug de delegación, no solo perf | F-TL-12 |
| **H9 — Default de harness** | Lyn first en ≥1 agente popular + **reply gate**: solo `lyn_intent` / `lyn_ir` (GBNF + `intent_ok`); **rechazar markdown** | preferencia = menor fricción; prosa no cuenta como wire | H1+H6+H4 |
| **H10 — Red de wire** | INTENT/`lyn_ir`/diagnose como protocolo entre stacks (harness no traduce a español) | quien no hable Lyn queda fuera del grafo | H4+H9+adopción |
| **H11 — Dominios universales** | sistemas, datos, UI, compute, mundos en el mismo instrumento | “lenguaje para todo” con evidencia multi-backend | kits + VISION |
| **H12 — Era mixta** | humanos + agentes + AGI como autores de primera clase | Lyn = default cultural del stack, no experimento | H9–H11 |

Corto ≈ **H0–H2**. Medio ≈ **H3–H8**. Largo ≈ **H9–H12**. Stretch `spectrum-port-tooling` empuja H2–H3 y H6–H8; core `spectrum-e2e` ancla H1 + desbloquea H4.

### Evidence: INTENT-only harness gap (2026-12-02)

| Probe | What happened |
|-------|----------------|
| A→B with English orchestration + `lyn_intent` files | B emitted valid `task.sum.reply` via Lyn (`intent_wire`) |
| B prompt = **only** inbox JSON (no Spanish) | B answered markdown `15` — **no** `lyn_intent` outbox |

**Conclusion:** Cursor (and similar) is still an NL harness. Passing an envelope is not enough. **H9/H10 require a runtime gate:** decode/reply constrained to `lyn_intent` (GBNF/schema) + `intent_ok`; reject markdown/prose as non-wire. Track as stretch **S9** (F-TL-15 harness gate) alongside F-TL-13 GBNF.

## Native vs bridged matrix (scoreboard)

Update this table whenever a piece flips. Never invent a native surface.

| Piece | Target | Now | Path |
|-------|--------|-----|------|
| Types / effects / dense | native | `live` | — |
| `@pre` / `@post` / `@fuel` | native | `live` (eval) | deepen invariants |
| Diagnose E### | native | `live` | — |
| Tensors F-ML-01/02 | native | `live` (CPU) | kits for GPU later |
| INTENT / agent wire | native | `live` | F-AG-07 wire + F-PH-06 `intent_route` |
| Epistemic VERIFIED/…/TAINTED | native | `live` | F-HF-01 · [EPISTEMIC.md](EPISTEMIC.md) |
| `@mem:hash` | native | `live` | F-NS-01 · `Mem[T]` + ACL tag |
| `FORK_WORLD` / dry-run | native | `live` | F-HF-03 / F-WD-01 · mem CoW stack |
| Python / C++ / Rust libs | bridged→native | `live` (py stdlib) | F-ML-11 `json`/`math` kit; C++/cdylib deepen open |
| SQL / HTTP | bridged | host/dogfood | kits; not Zap-as-bar |
| EXTERNAL customs on FFI | native guard | `live` | F-HF-25 |
| FFI process sandbox | runtime | `live` | F-TL-14 S4 + F-TL-22 Wasm/mem |
| `lyn port` importer | tool | `live` | F-TL-08 S1 py+rs |
| `lyn pkg` skill manifests | tool | `live` | F-TL-10 S5 |
| `lyn trace` hybrid profile | tool | `live` | F-TL-12 S7 |
| Harness INTENT/IR gate | tool | `live` | F-TL-15 S9 E540 |
| Cross-impl equivalence | tool | `live` | F-TL-11 S6 |
| Grammar BNF/GBNF export | tool | `live` | F-TL-13 S8 |

## Kit inventory (minimum bridges)

| Bridge | Kit / HostCall target | Closes with | Status |
|--------|----------------------|-------------|--------|
| Python | typed py kit frontier | F-ML-11, F-TL-21 | live (`py_process_add` + `py_json_*`/`py_math_*`) |
| C / C++ | c-abi / cxx kit | F-ML-11, F-HF-24, **F-PL-11** | **live** `c_eval`/`asm_eval` process path; port ingest F-TL-20; cdylib deepen open |
| Rust | rustc/cdylib kit | F-ML-11, F-TL-21 | planned (process path live; cdylib deepen open) |
| SQL | sql kit (not Zap-owned) | HostCall + effects `! io` | **live** F-PL-15 `sql_eval` (sqlite3); Postgres deepen open |
| HTTP / API | net kit | effects `! net` | **live** F-PL-12 · [NET_KIT.md](NET_KIT.md) |

## Non-goals (this bar)

- Full Zap Studio / IDE parity  
- GPU/TPU/NPU, autodiff, distributed tensor parallel as *required* for CLOSE  
- Experimental F-XC-\*  
- Full trust/crypto stack F-TR-\*  
- Rewriting every upstream lib into Lyn before first useful program  
- **Rewriting `lync` from Rust → C (or hand asm) as a vision milestone** — see below  

## Toolchain host: Rust stays (why C/asm rewrite does not win)

**Not fundamental** to the cognitive-OS vision: migrating the Lyn *compiler/toolchain* off Rust into C or machine language.

| What matters | What does not |
|--------------|----------------|
| Lyn **lowers to** native / `lyn_rt.c` / stable ABI | Which language implements `lex/parse/check` today |
| Wire of certainty (`lyn_ir`, INTENT, F-TL-15) | “Purity” of rewriting `lync` in C |
| FFI/aduana + kits; eventual **Lyn self-host** | Dropping Rust by dogma |
| OS / Linux-for-agents as **other repos** written *in* Lyn | Merging a kernel fork into the language bar |

**Why we gain little by migrating `lync` → C or asm**

1. **The planet does not see the toolchain language.** Glory = Lyn as default substrate (like TCP), not “our frontend is ISO C.” GCC being C++ never blocked C’s ubiquity.  
2. **Wrong scarce resource.** Months of Rust→C rewrite buy zero spine (INTENT harness, `@mem`, pkg, GBNF, aduana). They delay H4–H10.  
3. **We already have the C that matters:** AOT + thin `runtime/lyn_rt.c` + link with `cc` — execution ISA, not compiler cosplay. Asm only for hot runtime kernels if measured need.  
4. **Maintainability / AI-first dogfood.** Agents and humans already extend Lyn via Rust `lync`; a forced C rewrite resets velocity without new wire law.  
5. **Thompson endgame ≠ “C rewrite.”** Real bootstrap is **Lyn compiles Lyn** (self-host), with C/native as backend — not discarding Rust for ideology.  
6. **Hand machine language for the whole toolchain** is worse: unmaintainable, unverifiable, anti-Hopper; conflicts with “small composable tools.”

**Allowed (and encouraged):** deepen native/`lyn_rt.c`/ABI; C/Rust/Python as *foreign* kits behind customs; separate OS/agent-Linux projects that *consume* Lyn.  
**Rejected as spectrum/vision bar:** “we must rewrite lync in C to be real.”

### Where performance *does* win (track these — not Rust→C)

Runtime speed of **Lyn programs** and compile latency of **`lync`** come from design, not from rewriting the frontend in C. Spectrum / follow-on bars should invest here:

| # | Investment | What it buys | Notes / ids |
|---|------------|--------------|-------------|
| # | Investment | What it buys | Feature id |
|---|------------|--------------|------------|
| P1 | **Better codegen / AOT / LLVM (or similar)** | Faster *running* Lyn | **F-TL-16** (ties AOT/`lyn_rt`; F-ML-04 later) |
| P2 | **Hot runtime kernels in C/asm — measured** | Micro-wins where profilers prove need | **F-TL-17** |
| P3 | **Less hot-path work** — IR cache, incremental `check` | Faster agent edit → diagnose → re-check | **F-TL-18** |
| P4 | **Parallel compile** — design, not frontend language | Wall-clock on multi-module / kit graphs | **F-TL-19** |

**Evidence when claiming a P\* win:** before/after bench (corpus or agent_contract path) + note in PROGRESS — never “we switched toolchain language.”  
**Stretch ACs (do not block core `spectrum-e2e` CLOSE):**

| AC | Evidence |
|----|----------|
| S10 | P1/F-TL-16: documented codegen/AOT path + one bench vs current native |
| S11 | P2/F-TL-17: ≥1 kernel moved/annotated with profile evidence |
| S12 | P3/F-TL-18: IR cache or incremental check smoke (hit/miss logged) |
| S13 | P4/F-TL-19: parallel compile design doc or spike on ≥2 units |

## Core acceptance criteria (required for `spectrum-e2e` CLOSED)

| # | AC | Feature deps | Evidence when Done |
|---|-----|--------------|--------------------|
| 1 | Dense module with types + effects | F-AG-01…06 | `corpus/spectrum_e2e.lyn` checks |
| 2 | `@pre` / `@post` / `@fuel` on ≥1 critical fn | F-AG-04, F-HF-04 | pass + fail **E503** / **E504** |
| 3 | Tensor step with static shape/precision where claimed | F-ML-01, F-ML-02 | typed `Ten[…]` + reshape/add smoke |
| 4 | Native **INTENT** (or typed agent message) with budget + confidence | F-AG-07, F-NS-05, F-PH-06 | real wire/schema — not a plain fn fake |
| 5 | Structured **E###** diagnose on intentional break | F-TL-05, F-AG-15 | `lync --diagnose` JSON golden |
| 6 | Epistemic tag and/or `@mem` ref in the same story | F-HF-01 / F-NS-01 | only when `live`; else matrix=`missing` |
| 7 | **Bridge fallback** for any still-`planned` piece via HostCall/FFI kit | F-ML-11 + kit row | corpus labels `native` vs `bridged` |
| 8 | Dry-run / `FORK_WORLD` probe then commit (or explicit skip until live) | F-HF-03, F-WD-01, F-NS-04 | CoW smoke or matrix note |
| 9 | **Hot-patch loop:** diagnose → apply IR patch → re-run same story | F-TL-05, F-AG-12 | golden before/after |
| 10 | **IR round-trip** of `spectrum_e2e` (`lyn_ir` ↔ dense) | F-AG-13, F-HF-09 | parity check |
| 11 | Matrix + kit inventory above match FEATURES statuses | F-TL-07 | `lyn audit` / doc sync |

**Done (core):** `lyn test corpus/spectrum_e2e.lyn --parity` green **and** diagnose + hot-patch goldens **and** AC4 native INTENT **and** Status `CLOSED` with date + commit.  
**Honesty:** AC7 bridges keep the story runnable; they do **not** substitute AC4 for calling the bar 100%.

## Stretch — port / border / pkg / trace / GBNF (same wave doc, separate close)

**Sub-bar `spectrum-port-tooling`: CLOSED** — S1–S9 live (F-TL-08…15 + F-HF-25). Leftover splits/perf → F-TL-16…22 / `spectrum-perf`.

These are **in-wave** so the spectrum ambition includes how we *ingest and govern* foreign code. They do **not** block core CLOSE.

### 1. Transpilador / importador AST (`lyn port`) — F-TL-08, F-TL-09

- **Ingest + contract inference:** read Python / Rust / C++ → `lyn_ir`; agent proposes effects (`! fs`, `! net`, `! ml`), privacy labels (`PUBLIC` / `SECRET` — F-HF-23), and `@fuel` bounds for human/agent approve.
- **Gradual compatibility:** wrap a whole Python module or C/Rust lib as a **typed kit** with a frontier contract; migrate fn-by-fn to native Lyn without breaking the program (F-TL-09 + F-ML-11).

| AC | Evidence |
|----|----------|
| S1 | `lyn port` (or documented CLI) emits `lyn_ir` + proposed annotations for ≥1 tiny py *or* rust fixture |
| S2 | One foreign module runnable as HostCall kit; ≥1 fn replaced by native Lyn with equivalence test |

### 2. Boundary Guards (aduana) — F-HF-25, F-TL-14, F-PH-09

External code does not know VERIFIED/TAINTED.

- **Epistemic customs:** all values from Python / SQL / C++ enter as **EXTERNAL / TAINTED** with runtime schema check; become VERIFIED only via explicit Lyn assert/rule (ties F-HF-01).
- **Process / Wasm sandbox for FFI:** untrusted libs run with memory + time caps so a C++ segfault or Python hang cannot take down the Lyn runtime (F-TL-14; extends F-AG-11).

| AC | Evidence |
|----|----------|
| S3 | Corpus: foreign return is TAINTED; verify-gate → VERIFIED; leak without gate → E### |
| S4 | Sandbox smoke: kill/hang foreign side; Lyn runtime survives + structured error |

### 3. Paquetes / catálogo de habilidades (`lyn pkg`) — F-TL-10, F-TL-11

Packages are verified **capabilities for agents**, not only human libs.

- **Machine manifests:** each package publishes fns with `@pre`/`@post`, estimated compute cost, effect footprint — agents query by *guarantees*, not README prose.
- **Cross-language equivalence tests:** attach a reference oracle (original Python/C++) proving the Lyn port matches outputs (F-TL-11; ties F-HF-13).

| AC | Evidence |
|----|----------|
| S5 | Manifest schema + `lyn pkg` query by effect/`@pre` shape |
| S6 | ≥1 ported fn with cross-impl equivalence harness green |

### 4. Trace unificado (`lyn trace`) — F-TL-12

Hybrid profile: systems + cognitive.

- One structured IR view: wall/CPU (and GPU when present) ns, allocations, **and** where agent certainty dropped / `@fuel` burned on delegation.

| AC | Evidence |
|----|----------|
| S7 | `lyn trace` (or `--trace`) JSON/IR on spectrum story: timing + fuel/certainty fields |

### 5. Constrained decoding grammar — F-TL-13

Agents write Lyn without syntax roulette.

- Export formal grammar **BNF / GBNF** from the Lyn compiler for local LLM / API constrained decoding — only valid ASTs.

| AC | Evidence |
|----|----------|
| S8 | `lync --grammar gbnf` (or equiv) artifact; golden: illegal token rejected by grammar alone |

### 6. Harness gate (INTENT-only runtime) — F-TL-15

Cursor/NL agents answer prose even when the prompt is a raw `lyn_intent`. Close H9/H10 with a harness that:

- Ingests only `lyn_intent` / `lyn_ir` envelopes  
- Constrains decode (GBNF) + validates `intent_ok`  
- **Rejects markdown** as a non-wire reply  

| AC | Evidence |
|----|----------|
| S9 | Blind probe (prompt = inbox JSON only) yields parseable `lyn_intent` outbox — not markdown `15` |

## Suggested story (target syntax — may evolve)

Mixto preferido: **tensor micro-step + contract + INTENT verify**, not full Zap Studio. Missing pieces → explicit kit call until flipped `live`.

```lyn
m spectrum_e2e
f score(xs:Ten[I])>I@pre{tensor_rank(xs)==1}@post{ret>=0}@fuel{64}{
  // … densify when INTENT / epistemic live
  ^tensor_get(xs,0)
}
// INTENT math.verify{…}  — blocked until F-AG-07 / F-PH-06 live
// interim: HostCall kit — label bridged; foreign returns TAINTED until verify
f main()>U/io{
  t:=tensor([1,2,3])
  print(str_int(score(t)))
}
```

## Partial today (honest)

| Piece | Now |
|-------|-----|
| Core ACs 1–11 | **CLOSED** — story + `tests/spectrum_e2e.rs` goldens |
| AC5 diagnose fail-path | `corpus/spectrum_e2e_bad_pre.lyn` → E503 JSON |
| INTENT (AC4) | **live** in story (wire + route + task_contract) |
| Epistemic / `@mem` / `FORK_WORLD` | **live** in story |
| AC7 bridge | `py_process_add` kit smoke in `spectrum_e2e.rs` |
| AC9/10 | hot-patch + IR round-trip goldens |
| F-TL-08 | **live** S1 |
| F-TL-09 | **live** S2 |
| F-HF-25 | **live** S3 |
| F-TL-14 | **live** S4 (process timeout) — Wasm → F-TL-22 |
| F-TL-10 | **live** S5 |
| F-TL-11 | **live** S6 |
| F-TL-12 | **live** S7 |
| F-TL-13 | **live** S8 |
| F-TL-15 | **live** S9 |
| F-TL-16 | **live** S10 |
| F-TL-17 | **live** S11 |
| F-TL-18 | **live** S12 |
| F-TL-19 | **live** S13 |
| F-TL-20 | **live** C++ port |
| F-TL-21 | **live** process frontier |
| F-TL-22 | **live** Wasm/mem caps |

## Close order

**Core**

1. ~~Freeze `corpus/spectrum_e2e.lyn` on live APIs (AC1–2–3)~~ — skeleton landed; extend diagnose fail-path (AC5) next.  
2. IR round-trip + diagnose goldens (AC10, AC5); hot-patch when F-AG-12 enough (AC9).  
3. Bridge rows (AC7) where needed; keep matrix honest (AC11).  
4. Dry-run / epistemic / `@mem` as they go live (AC6, AC8).  
5. F-AG-07 + INTENT → AC4 → flip **`spectrum-e2e` CLOSED**.

**Stretch (`spectrum-port-tooling`)**

6. F-TL-08/09 port + gradual kit wrap (S1–S2).  
7. F-HF-25 + F-TL-14 customs + sandbox (S3–S4).  
8. F-TL-10/11 pkg manifests + equivalence (S5–S6).  
9. F-TL-12 trace (S7) → F-TL-13 GBNF (S8) → F-TL-15 harness gate (S9).  
10. Perf path F-TL-16…19 (S10–S13) as capacity allows — never blocks core CLOSE; never via Rust→C rewrite.  
11. ~~Flip stretch CLOSED when S1–S9 green~~ — **`spectrum-port-tooling` CLOSED** (S1–S9 live); S10–S13 / F-TL-20…22 trail as `spectrum-perf`.

Related: [FEATURES.md](FEATURES.md) · [CONTRACTS.md](CONTRACTS.md) · [VISION.md](VISION.md) · [goalpost honesty](../../knowledge/Craft/goalpost-honesty.md) (vault).
