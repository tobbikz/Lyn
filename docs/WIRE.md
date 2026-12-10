# Lyn wire (agent↔agent)

Prose/markdown is **not** wire (E540). Envelopes: compact `lyn_intent` / `lyn_ir`.

| Stub / surface | Role |
|----------------|------|
| `wire_runtime_adapters` | Cursor / OpenCode / custom → INTENT only |
| `wire_ir_pretty` | pretty vs compact outbox toggle (harness) |
| `wire_federation_mtls` | cross-org mTLS + signed INTENT (PQC-ready) |
| `wire_schema_migrate` | schema versioning between agent versions |
| `wire_presence_roster` | who speaks Lyn on the mesh |
| `wire_prose_translator` | legacy chat → INTENT (TAINTED) |
| `wire_audit_replay` | hop replay + provenance + fuel |
| `wire_reject_embeddings` | refuse opaque embeddings-as-protocol |
| `wire_fleet_dogfood` | Lyn-only A↔B (`fleet_wire.sh`) |
| `wire_readme_honesty` | Lyn vs opaque AI-AI slang |

See [HARNESS.md](HARNESS.md) · [PLANETARY.md](PLANETARY.md) · F-WIRE-01.
