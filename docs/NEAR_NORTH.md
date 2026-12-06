# Near north — closed bar (2026-12-05)

**Verdict: 100% of the near north** (language + Prefer Lyn + wire + Zap peer).  
Planetary “default layer” vision: **~96–97%** after F-PL-09…41 — [PLANETARY.md](PLANETARY.md).

## Checklist (evidence)

| Bar | Evidence |
|-----|----------|
| Multi-backend 7 pts | [MULTI_BACKEND_NORTH.md](MULTI_BACKEND_NORTH.md) MET |
| Prefer Lyn pillars | [PREFER_LYN.md](PREFER_LYN.md) · [POLYGLOT_GAPS.md](POLYGLOT_GAPS.md) YES |
| Host-exit Zap | product in `~/Projects/zap/app/**/*.lyn` (SSOT; no Lyn `apps/` mirror) |
| Agent wire A↔B | `./scripts/wire_turn.sh` OK |
| Zap peer kinds | `chat.ping` · `zap.status` · `zap.sql` · `zap.sql.dry` · `zap.bind` |
| Inbox drain | `$LYN_ZAP_INBOX` / `/tmp/lyn_zap_inbox.jsonl` in loop |
| Spine in product | `mem_put` on sql/bind · `fork_world` on `zap.sql.dry` |
| Cursor rule | global *Lyn wire if present* · repo `.cursor/rules/lyn-wire-default.mdc` |
| Smokes | `cargo test -p lyn --test zap_app` (needs `$ZAP_ROOT` / sibling Zap) · `scripts/polyglot_real_smoke.sh` · `corpus/harness/fleet/zap_peer.lyn` |

## Not in this bar

IDE/org productization, org-scale fleets, “cannot operate well without Lyn” — still open on [PLANETARY.md](PLANETARY.md).
