# ADR 0005 — Host kit / package contract

## Status

Accepted

## Context

Zap Studio left Lyn via `HostCall` + `crates/zap-host`. Without a written contract, agents treat product kits as language surface or forget reset/parity.

## Decision

1. A **kit** is external to Lyn core. It is registered at process start by a host binary (`zap`) or test harness — like linking a C++ library or `import`ing a Python package.
2. Registration is `host_kits::register_kit(builtins, handlers)`:
   - every builtin **name** must have a handler (1:1);
   - builtins declare `params` / `ret` / `effects` for check;
   - handlers are pure host side-effects behind those effects.
3. Missing registration → **runtime** error (and check fails if the name is unknown):  
   `host kit function \`name\` not registered (use the Zap binary / kit)`.
4. **Lifecycle:** `register` once per process (or after `reset_kits`); kits are **thread-local** like the heap; tests that run eval then vm must `reset` kit TLS between backends.
5. Short aliases (`dt_*`, `s_*`) resolve **only** if the long name is in `builtins()` after registration. `t_*` is Lyn TUI (always in core kits).
6. Downloadable packages (`lyn.toml` / registry) are the long-term delivery; until then, in-process `register_kit` is the ABI.

## Consequences

- Spec: [HOST_KITS.md](../HOST_KITS.md) + this ADR.
- Lyn Cargo features must not re-grow product kits.
- Parity tests own their `register` / `reset` pairs.
