# Negotiation / handshake (F-AG-08)

Cap intersection between agents before Intent traffic. Complements [INTENT.md](INTENT.md).

## Type `Handshake`

Builtin named type (not a user `record`). Fields:

| Field | Type | Role |
|-------|------|------|
| `phase` | `Str` | `"hello"` \| `"ack"` \| `"nack"` |
| `from` | `Str` | Offering agent id (non-empty) |
| `to` | `Str` | Peer id (set on `ack`) |
| `caps` | `Str` | Comma-separated capability ids |
| `nonce` | `Str` | Correlation token |
| `note` | `Str` | Reason / meta (`nack` reason, negotiate tag, …) |

## Builtins

| Builtin | Sketch |
|---------|--------|
| `handshake_hello(from, caps)` | → `Handshake` phase=`hello` |
| `handshake_ack(h, to)` | hello → ack with peer `to` |
| `handshake_nack(h, reason)` | hello → nack |
| `handshake_ok(h)` | schema check → `B` |
| `handshake_done(h)` | `true` iff phase=`ack` |
| `handshake_wire(h)` | → JSON Str (`lyn_handshake` envelope) |
| `handshake_parse(s)` | JSON Str → `Handshake` |
| `handshake_negotiate(a, b)` | two hellos → `Option[Handshake]` ack with ∩ caps |

Wire envelope: `{ "lyn_handshake": 1, "phase", "from", "to", "caps", "nonce", "note" }`.

`negotiate`: both must be `hello`, distinct `from`; empty intersection → `None`; else `Some(ack)` with sorted shared caps and combined nonce.

Corpus: `corpus/handshake.lyn`. Gaps: multi-round offers, transport-level handshake (F-TR-*).
