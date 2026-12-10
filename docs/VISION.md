# Lyn vision

## North star (normal vision — not “stretch”)

**Lyn is the universal cognitive operating system of the digital world** — the default layer under *all* serious software written or operated by machines (and by humans who accept that law).

It is not a framework you “pick.” Nobody picks TCP every morning: the world runs *on* it. Same with Lyn: glory ≠ closing 100 ids in [FEATURES.md](FEATURES.md). Glory = **leaving optionality** — tomorrow you do not operate “well” without Lyn, the way you do not operate “well” today without HTTP/JSON.

| Layer | Means |
|-------|--------|
| **Universal default** | Models, IDEs, robots, clouds, and orgs speak Lyn first; Python/C++ remain foreign ISAs behind customs |
| **Certainty economy** | Skills, contracts, and reputation trade in Lyn manifests; Markdown stops being protocol |
| **One shared physics** | Same effects / `@fuel` / epistemic law from a local script to multi-agent fleets and simulated worlds |
| **Indistinguishable authors** | Human, agent, and AGI sign the same object (`lyn_ir` + INTENT); software civilization does not change language by who writes |
| **Substrate, not product** | The world runs *on* Lyn the way it runs on TCP |

Cultural destination: **lingua franca of post-prose software civilization.**

Executable path (spine + H0–H12): [WAVE_SPECTRUM_E2E.md](WAVE_SPECTRUM_E2E.md). One-by-one catalog: [FEATURES.md](FEATURES.md). Kernel ≠ apps: [KERNEL.md](KERNEL.md).

## Shape of the instrument

Same ambition as Stroustrup (universality, zero-overhead, libraries ≠ core) + Hopper (verify before you run) + Thompson (small tools that compose) — applied to machine and human authors.

| C++ (human era) | Lyn (mixed era) |
|-----------------|-----------------|
| Pros write C++ for almost any domain | Agent / AGI / human write Lyn for almost any domain |
| Compilers + ABI + libs | IR + diagnose + effects + backends + kits |
| “You can do everything” | **One story:** INTENT → Lyn → check/effects → run/vm/native/web/… |

Discipline: [DESIGN_STROUSTRUP.md](DESIGN_STROUSTRUP.md) · [DESIGN_HOPPER_THOMPSON.md](DESIGN_HOPPER_THOMPSON.md). AI-loop (subset): [AI_FIRST_100.md](AI_FIRST_100.md) — closed as a *tooling bar*, not the vision ceiling.

## Why it exists

When software is written and operated by machines (and humans under the same law), the bottleneck stops being “human readability at all costs” and becomes:

- **Structural determinism** — one parse, one AST
- **Typed wire** — `lyn_ir` / INTENT / E###, not prose
- **Certainty as law** — effects, `@fuel`, epistemic, foreign customs
- **Machine editability** — stable IR, hot-patch, diagnose
- **Speed** — native binary when it matters
- **Universality** — one core, many hosts (TUI, web, fs/net/sql, ml, quantum, …)

## “You can do everything”

Lyn is not HTML, not Zap, not a framework. You write **Lyn**; backends lower to hosts:

```
INTENT / agent / human → Lyn (logic + UI + effects + certainty)
                              → native / AOT     → binary
                              → web              → HTML/DOM host
                              → tui kit          → terminal
                              → net / fs / sql…  → kits
                              → stats / ml       → kits / FFI (TAINTED customs)
                              → quantum          → sim today / QPU later
```

Mature Python/C++/SQL live behind **bridges** until they graduate to native. `.html`, the TTY, Postgres… are **hosts** — not the source of truth.

## One story

A single loop: **intent → Lyn source/IR → check+effects → run → diagnose E### → hot-patch → re-run**, without losing the certainty graph. Serious harness: only `lyn_intent`/`lyn_ir` (F-TL-15); Markdown is not wire.

Apps (Zap, calc, games) **demonstrate**; they do **not** define the language or replace this vision.

## Quantum

Effect `quantum` + CPU sim (≤3 qubits) in `lync --run`. Real QPU stays on the same north star — [QUANTUM.md](QUANTUM.md).

## Living standard

- [MEMORY_MODEL.md](MEMORY_MODEL.md) · [ABI.md](ABI.md) · [UB.md](UB.md)
- [AGENT_STANDARDS_LOOP.md](AGENT_STANDARDS_LOOP.md)
- Wire: IR + INTENT + diagnose — not loose prose

## What the vision is not

- A human IDE ported to `.lyn`
- Measuring success by one app (Zap) alone
- “AI-first dialect” as the ceiling
- Growing the grammar instead of kits/backends
- Staying in chat without real pressure (dogfood + harness + wire mesh)
- **Rewriting `lync` from Rust → C/asm as a glory milestone** — the planet does not see the toolchain host language; what matters is Lyn lowering to native/`lyn_rt.c` and being the substrate. Detail: [WAVE_SPECTRUM_E2E.md](WAVE_SPECTRUM_E2E.md) (*Toolchain host* + *Where performance does win*: F-TL-16…19). Real bootstrap = Lyn compiles Lyn, not anti-Rust dogma.
