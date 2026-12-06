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

**100% real = cultural default** (VISION): orgs/IDEs/fleets cannot operate well without Lyn. That is **not** a feature checklist sprint — open weight below ≈ **~50%+** still outside the repo.

## Ladder (weights ≈ ambition share)

| Gate | ~Weight | Done when | Now |
|------|---------|-----------|-----|
| **H9 local** | 10% | This machine: agents pipe outbox through `lyn harness`; markdown E540 | **live** — skill + `scripts/cursor_wire_outbox.sh` |
| **H9 product** | 15% | ≥1 *popular* agent product ships Lyn-first reply gate (not only a user rule) | **open** — biggest next product lever |
| **H10 micro-fleet** | 10% | ≥3 peers (agent + Zap + agent) coordinate without markdown SSOT | **live** — `scripts/fleet_wire.sh` · **F-PL-09** |
| **H10 org network** | 20% | INTENT/`lyn_ir` between stacks; non-Lyn peers drop out of the graph | **open** — multi-host wire beyond this laptop |
| **H11 domains** | 20% | Systems/data/UI/compute/worlds as one instrument (kits graduated) | **partial++** — F-PL-10/11/12; SQL kit still Zap/host |
| **H12 culture** | 25% | Humans + agents + AGI author the same object by default | **open** — years of adoption |

### What “100%” still needs (honest)

| Remaining | Why it matters | In-repo vs world |
|-----------|----------------|------------------|
| H9 product gate | Cursor/Claude/… ships Lyn wire as default outbox | mostly **product/partners** |
| H10 org network | Fleets across machines/clouds; non-Lyn peers excluded | **infra + protocol adoption** |
| H11 SQL kit (not Zap) | Data plane as Lyn HostCall, not Studio-only | **in-repo next** after net |
| H11 worlds/UI packs | One instrument story with evidence | in-repo kits deepen |
| H12 culture | Lyn = TCP-like default | **cannot fake with commits** |

Repo can keep climbing H11 and scaffolding H9/H10; claiming 100% without H9-product + H12 would be goalpost fraud.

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
