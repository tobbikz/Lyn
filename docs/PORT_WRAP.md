# Port wrap (F-TL-09 S2)

Gradual foreign compatibility: expose a foreign fn as a **HostCall kit**, migrate fn-by-fn to native Lyn, prove equivalence after the epistemic gate.

| Piece | Role |
|-------|------|
| `oracle_add` | Foreign frontier (kit); returns **TAINTED** int |
| `add` | Native Lyn replacement |
| `verify_gate` | TAINTED → VERIFIED (F-HF-25) |
| Evidence | `crates/lyn/src/port_kit.rs` · `tests/port_wrap.rs` · `corpus/port_wrap.lyn` |

```bash
cargo test -p lyn --test port_wrap
```

Kit registration (ADR 0005): `lyn::register_oracle_kit()` before check/run. Thin `lyn` CLI does not auto-register product kits.

**F-TL-21 (process frontier):** `py_process_add` via real `python3` child — [FRONTIER.md](FRONTIER.md). cdylib deepen still optional follow-on.
