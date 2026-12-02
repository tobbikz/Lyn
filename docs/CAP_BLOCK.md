# Capability-typed untrusted blocks (F-NS-10)

Nested sandbox with an explicit allow-list. Extends [SANDBOX.md](SANDBOX.md).

| Builtin | Sketch |
|---------|--------|
| `cap_block_enter(caps)` | push grants; set only comma-separated caps |
| `cap_block_leave()` | restore prior grants |

Corpus: `corpus/cap_block.lyn`.
