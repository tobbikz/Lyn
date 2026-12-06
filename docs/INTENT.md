# Typed agent messages / INTENT (F-AG-07 + F-PH-06)

Inter-agent wire type **`Intent`**: schema + confidence + reply shape + body + fuel budget. Auctions / routing = **F-PH-06** (below).

## Type

Builtin named type `Intent` (not a user `record`). Fields:

| Field | Type | Role |
|-------|------|------|
| `kind` | `Str` | Capability / intent id (`math.verify`, …) |
| `confidence` | `F` | ∈ `[0,1]` |
| `reply` | `Str` | Expected reply shape hint (`I`, `Result[I,S]`, …) |
| `body` | `Str` | Payload (often JSON text) |
| `fuel` | `I` | Step budget for the callee |

## Builtins

| Builtin | Sketch |
|---------|--------|
| `intent(kind, conf, reply, body, fuel)` | → `Intent` |
| `intent_ok(m)` | schema check → `B` |
| `intent_wire(m)` | → JSON Str (`lyn_intent` envelope) |
| `intent_parse(s)` | JSON Str → `Intent` |

Wire envelope (long keys still accepted):

- Verbose: `{ "lyn_intent": 1, "kind", "confidence", "reply", "body", "fuel" }`
- **Compact (default emit):** `{ "li": 1, "k", "c", "r", "b", "f" }`

`intent_wire` emits compact. `intent_parse` / `lyn harness` accept both.

## Auctions / route-by-capability (F-PH-06)

In-process offer registry (multi-agent transport later / F-TR-05):

| Builtin | Sketch |
|---------|--------|
| `intent_offer(kind, conf, fuel)` | register capability bid |
| `intent_clear_offers()` | reset registry |
| `intent_offers_len()` | → `I` |
| `intent_route(m)` | → `Option[Intent]` — same `kind`, `offer.fuel ≤ m.fuel`, max conf (tie → lower fuel) |

## Latency route (F-TR-05)

| Builtin | Sketch |
|---------|--------|
| `intent_offer_lat(kind, conf, fuel, latency)` | bid with latency (lower wins on `intent_route_fast`) |
| `intent_route_fast(m)` | → `Option[Intent]` min latency, then max conf |

Corpus: `corpus/intent.lyn` · `corpus/intent_auction.lyn` · `corpus/intent_latency.lyn`. Negotiation: [HANDSHAKE.md](HANDSHAKE.md) (F-AG-08). Gaps: binary AST wire, transport.
