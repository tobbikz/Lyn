# INTENT harness gate (F-TL-15 S9)

Blind inbox → outbox. Accepts only `lyn_intent` / `lyn_ir` JSON. Rejects markdown (E540).

**Inter-agent wire lives in Lyn** — not Spanish chat, not vault English. Humans/Cursor may still speak NL; the gate between agents is this harness.

```bash
lyn harness corpus/harness/inbox_intent.json    # outbox wire
lyn harness corpus/harness/inbox_markdown.txt   # E540
./scripts/wire_turn.sh                          # REAL A→B→A multi-turn smoke
./scripts/fleet_wire.sh                         # A→Zap→B micro-fleet (F-PL-09)
./scripts/cursor_wire_outbox.sh intent.json     # optional Cursor consumer of the gate
lyn llm-gate prompt|gbnf|schema|check           # H9 LLM-agnostic (vendor=none)
./scripts/llm_gate_smoke.sh
./scripts/fleet_multihost.sh                    # H10 TCP multi-host scaffold
```

### Real multi-turn evidence (`wire_turn.sh`)

| Step | What | Result |
|------|------|--------|
| A task | compact `li`/`k=t.sum` body `[7,8,15]` | gated |
| B prose | markdown `Sure, here is…` | **E540** |
| B reply | `t.sum.r` body `15` | gated |
| A ack | `t.sum.a` body `1` | gated |
| IR | `--ir-envelope` → harness | `harness: ok` |

**Bytes (2026-12-05):** harness outbox is **compact** (`serde_json::to_string`, no pretty). Fixtures use short kinds + dense body keys. `wire_turn.sh` asserts `wire3_bytes ≤ prose3_bytes`.

**Efficiency:** machine-checkable + E540 + compact budget. Cursor↔human may stay NL; agent↔agent = this wire.

Evidence: `crates/lyn/src/harness.rs` · `corpus/harness/` · `corpus/harness/turns/` · `scripts/wire_turn.sh`.
