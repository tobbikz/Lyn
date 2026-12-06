# Near north — closed bar (2026-12-05)

**Verdict: 100% of the near north** (language + Prefer Lyn + wire + Zap peer).  
Planetary “default layer” vision: **~30–35%** after F-PL-09 micro-fleet — [PLANETARY.md](PLANETARY.md).

## Checklist (evidence)

| Bar | Evidence |
|-----|----------|
| Multi-backend 7 pts | [MULTI_BACKEND_NORTH.md](MULTI_BACKEND_NORTH.md) MET |
| Prefer Lyn pillars | [PREFER_LYN.md](PREFER_LYN.md) · [POLYGLOT_GAPS.md](POLYGLOT_GAPS.md) YES |
| Host-exit Zap | product in `apps/zap/**/*.lyn` |
| Agent wire A↔B | `./scripts/wire_turn.sh` OK |
| Zap peer kinds | `chat.ping` · `zap.status` · `zap.sql` · `zap.sql.dry` · `zap.bind` |
| Inbox drain | `$LYN_ZAP_INBOX` / `/tmp/lyn_zap_inbox.jsonl` in loop |
| Spine in product | `mem_put` on sql/bind · `fork_world` on `zap.sql.dry` |
| Cursor rule | global *Lyn wire if present* · repo `.cursor/rules/lyn-wire-default.mdc` |
| Smokes | `cargo test -p lyn --test zap_app` · `apps/zap/_wire_ping.lyn` · `_wire_peer_smoke.lyn` · `scripts/polyglot_real_smoke.sh` |

## Not in this bar

IDE/org productization, org-scale fleets, “cannot operate well without Lyn” — still open on [PLANETARY.md](PLANETARY.md).
