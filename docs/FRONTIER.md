# Real foreign process frontier (F-TL-21)

S2 `oracle_add` is in-process HostCall. F-TL-21 adds a **real OS child**:

| Fn | Backend |
|----|---------|
| `py_process_add` | `python3 -c` via `run_capped` (F-TL-14) → **TAINTED** |
| `add` | Native Lyn |
| `verify_gate` | TAINTED → VERIFIED |

```bash
lyn frontier
cargo test -p lyn --lib frontier::
```

cdylib load is still open as a later deepen; this closes the **process/py** frontier AC.

Evidence: `crates/lyn/src/frontier.rs` · [PORT_WRAP.md](PORT_WRAP.md).
