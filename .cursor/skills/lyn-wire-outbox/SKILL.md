---
name: lyn-wire-outbox
description: >-
  Gate inter-agent / machine-control replies through Lyn harness. Use when Lyn
  is on the machine and the agent would emit wire to peers (Zap, other agents,
  fleets) — never treat markdown as outbox.
---

# Lyn wire outbox (H9 local)

**Detect:** `lyn` on PATH or this repo (`runtime/lyn_cli_min.c`); Zap product via `$ZAP_ROOT` / sibling `../zap`.

## Rule

Agent↔agent and agent↔Zap outbox = **only** compact `lyn_intent` / `lyn_ir`.  
Prose/markdown is **not** wire (E540).

## Before claiming a peer reply

1. Write compact JSON (`li`/`k`/`c`/`r`/`b`/`f` or full `lyn_intent`).
2. Gate it:

```bash
$LYN_VAULT/Lyn-vault/scripts/cursor_wire_outbox.sh path/to/outbox.json
# or
echo '{"li":1,"k":"chat.ping","c":1,"r":"I","b":"{}","f":8}' | $LYN_VAULT/Lyn-vault/scripts/cursor_wire_outbox.sh -
```

3. Ship the **harness stdout** (gated outbox), not the draft prose.

## Fleet

Multi-peer smoke: `$LYN_VAULT/scripts/fleet_wire.sh` (A→Zap→B). Docs: `docs/PLANETARY.md` · `docs/HARNESS.md`.

## Human chat

Cursor↔human may stay NL. This skill applies to **machine wire**, not casual chat answers.
