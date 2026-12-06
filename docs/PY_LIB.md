# Mature Python libs without rewrite (F-ML-11)

Call **stdlib** Python (`json`, `math`) through a HostCall kit + process sandbox. Lyn does **not** reimplement those libraries. Returns are **TAINTED** until `verify_gate`.

| Fn | Foreign lib |
|----|-------------|
| `py_json_dumps_int` | `json.dumps` |
| `py_math_isqrt` | `math.isqrt` |

```bash
lyn py-lib
cargo test -p lyn --lib py_lib::
```

Register: `lyn::register_py_lib_kit()` (ADR 0005).

**General surface:** arbitrary modules → [POLYGLOT.md](POLYGLOT.md) `py_call` (F-PL-01). This file stays the narrow json/math AC.

Evidence: `crates/lyn/src/py_lib.rs` · F-TL-21 process frontier · F-HF-25 customs.
