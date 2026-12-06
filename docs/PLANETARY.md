# Planetary bar — default layer vision

**Ceiling:** [VISION.md](VISION.md) — Lyn stops being optional (like HTTP/JSON).  
**Near north is closed** ([NEAR_NORTH.md](NEAR_NORTH.md)); this bar is the *other* scale.

## Honest progress

| When | Of planetary ceiling | What moved |
|------|----------------------|------------|
| 2026-12-05 (near-north close) | **~15–25%** | Spine + Prefer Lyn + Zap peer + Cursor rule — still no fleet graph / H9 product gate |
| 2026-12-05 (F-PL-09) | **~30–35%** | Micro-fleet A→Zap→B + Cursor outbox gate skill/script |
| 2026-12-05 (F-PL-10) | **~38–42%** | Systems native path: `--emit-asm` / ELF / `lyn_rt.c` link — H11 systems evidence |
| 2026-12-05 (F-PL-11) | **~42–48%** | Polyglot C/asm (`c_eval`/`asm_eval`) — same door as `py_call` |
| 2026-12-05 (F-PL-12) | **~48–52%** | Net kit graduated (`http_get` smoke, not Zap-owned) |
| 2026-12-05 (F-PL-13…15) | **~58–65%** | H9 LLM-agnostic gate + H10 TCP multi-host + SQL kit |
| 2026-12-05 (F-PL-16…18) | **~65–72%** | OpenAI-shaped HTTP adapter + Zap TCP peer + Postgres `pg_eval` |
| 2026-12-05 (F-PL-19…21) | **~72–78%** | Planetary smoke band + worlds corpus + `http_get` TAINTED |
| 2026-12-05 (F-PL-22…24) | **~78–82%** | UI browser domain + non-Lyn peer reject + calc dogfood |
| 2026-12-05 (F-PL-25…27) | **~82–88%** | Docker multi-host fleet + llm-gate pack + frameworks smoke |
| 2026-12-05 (F-PL-28…30) | **~88–92%** | Ollama real LLM gate + wire-kinds + quantum + CI lite |
| 2026-12-05 (F-PL-31…33) | **~92–95%** | TLS fleet peers + wire metrics + org Lyn-first H12 scaffold |
| 2026-12-05 (F-PL-34…36) | **~94–96%** | Wire fuzz E540 + TLS 3-peer mesh + non-Cursor llm-gate harness |
| 2026-12-05 (F-PL-37…39) | **~95–97%** | HTTP /wire + mTLS peers + Prefer-Lyn self-check |
| 2026-12-05 (F-PL-40…41) | **~96–97%** | UDS peer + OpenAI-envelope shape smoke (cloud default still world) |

**100% real = cultural default** (VISION): the world cannot operate well without Lyn. Repo scaffolds H9–H11; H12 is adoption.

## Ladder (weights ≈ ambition share)

| Gate | ~Weight | Done when | Now |
|------|---------|-----------|-----|
| **H9 local** | 10% | This machine: outbox through `lyn harness`; markdown E540 | **live** |
| **H9 LLM product (vendor-neutral)** | 15% | Portable gate any LLM harness can use — **not** tied to Cursor/X/Y | **live++++** — F-PL-13/16/26/28 + **F-PL-36** harness drop-in (major cloud runtime still open) |
| **H10 micro-fleet** | 10% | ≥3 peers without markdown SSOT | **live** — F-PL-09 |
| **H10 multi-host wire** | 20% | INTENT over network between hosts | **live++++** — F-PL-14…38 TCP/TLS/mTLS/HTTP (org clouds still open) |
| **H11 domains** | 20% | Systems/data/UI/compute as one instrument | **near-closed in-repo** — F-PL-10…34; deepen forever |
| **H12 culture** | 25% | Lyn = default like HTTP | **scaffold** — F-PL-33/36 packs (adoption still open) |

### H9 clarified

Not “ship a Cursor plugin.” **Ship a Lyn wire law + artifacts** (prompt / GBNF / schema / check) so *any* LLM stack can be Lyn-first. Cursor is optional wallpaper.

### What “100%” still needs (honest)

| Remaining | Why | In-repo vs world |
|-----------|-----|------------------|
| H9 pack default in a *major cloud* LLM product | Local Ollama dogfood live (F-PL-28); OpenAI *shape* live (F-PL-41); cloud default still open | **world** |
| H10 org/cloud fleets | Real multi-machine at org scale; transports scaffolded (TCP/TLS/mTLS/HTTP/UDS/Docker) | mostly **world** |
| H11 deepen (UI/worlds, more engines) | Broader domains | **in-repo** (optional forever) |
| H12 culture | TCP-like necessity | **cannot fake** — org template only (F-PL-33) |

**In-repo soft ceiling:** H9–H11 transport/gate scaffolds are effectively saturated (~96–97%). Further % without world adoption is noise.

Horizon defs: [WAVE_SPECTRUM_E2E.md](WAVE_SPECTRUM_E2E.md) H9–H12.

## F-PL-09 AC (micro-fleet)

| AC | Evidence |
|----|----------|
| A intent → `lyn harness` compact | `scripts/fleet_wire.sh` step 1 |
| Zap peer handles gated ping (product wire) | `wire.handle(chat.ping)` → `chat.pong` |
| Zap reply re-gated | harness accepts peer outbox |
| B ack gated | `t.a` through harness |
| Markdown mid-fleet rejected | E540 |
| Cursor outbox helper | `scripts/cursor_wire_outbox.sh` + `.cursor/skills/lyn-wire-outbox/` |

```bash
./scripts/fleet_wire.sh
./scripts/cursor_wire_outbox.sh corpus/harness/turns/chat_ping.json
```

## F-PL-10 AC (systems native)

| AC | Evidence |
|----|----------|
| AOT object | `lyn --emit-obj` → ELF relocatable |
| Machine asm listing | `lyn --emit-asm` → objdump listing (≠ VM `--disasm`) |
| C runtime link | `lyn --build` links `runtime/lyn_rt.c` → runnable binary |
| Smoke | `./scripts/systems_native_smoke.sh` · [LOW_LEVEL.md](LOW_LEVEL.md) |

## F-PL-11 AC (C/asm polyglot)

| AC | Evidence |
|----|----------|
| `c_eval` like `py_call` | `printf` snippet → TAINTED `"4"` |
| `asm_eval` x86_64 | `mov $7, %rax` → TAINTED `"7"` |
| Smoke | `lyn c-asm-polyglot` · `corpus/polyglot_c_asm.lyn` |

## Explicitly not this bar

Rewriting `lync` off Rust · automatic Lyn→C source transpile · full IDE in Lyn · claiming global adoption from local dogfood.
