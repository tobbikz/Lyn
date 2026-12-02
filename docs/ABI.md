# Lyn host ABI (v0)

C ABI surface for JIT/AOT ↔ `host.rs` / `liblyn.a`. Companion to [MEMORY_MODEL.md](MEMORY_MODEL.md).

## Calling convention

| Item | Rule |
|------|------|
| Handles | `i64`; `0` / negative = invalid; cross-OS-thread use → **E502** |
| Strings to C | **Only** NUL-terminated buffers from `intern_cstring` / `lyn_str_ptr` |
| Null `*const u8` | Defined: `value_from_cstr` → `""`; print family no-ops |
| Foreign / non-interned `*const u8` | Defined refuse: `set_err("cstr: pointer not interned…")` + `""` — **never** `CStr::from_ptr` on unknown memory |
| Boxing | `lyn_box_int/bool/str/unit`, lists/records via `lyn_list_*` / `lyn_record_*` |
| Int `/` | `lyn_int_div(a,b)` — soft-fails with `division by zero` or `integer overflow in division` (`i64::MIN/-1`); not raw `sdiv` |
| Native string / field cstrs | Must be `intern_cstring` pointers (JIT emits intern immediates; Cranelift data symbols are foreign) |
| After soft-fail | `host_aborted()` — subsequent `lyn_*` exports no-op (fail-stop; first error wins) |
| Roots | `lyn_root_checkpoint` / `lyn_root_push` / `lyn_root_restore` around native frames |
| GC | `lyn_gc(root)` or auto when live ≥ threshold |
| Entry AOT | `lyn_main` from Rust object; thin `runtime/lyn_rt.c` calls it |

## Stability

- Symbol names `lyn_*` are **semver-sensitive**: renames need ADR + native/AOT test updates.
- New symbols are additive; removing a symbol requires `lyn_ir` / native major note.
- Parity policy: [adr/0002-parity-policy.md](adr/0002-parity-policy.md).

## Agent duty

When native and eval disagree, treat as **ABI bug** until documented as subset (like [WEB_SUBSET.md](WEB_SUBSET.md)).
