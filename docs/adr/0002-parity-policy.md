# ADR 0002 — Execution parity policy

## Status

Accepted

## Context

Stroustrup zero-overhead: abstractions must not invent a second semantics. Lyn has tree-walk, VM, and native.

## Decision

- **Language corpus** (`corpus/*.lyn` Language v1 + stdlib_wave2): `run` ≡ `vm` ≡ `native` (enforced in `agent_contract`).
- **Kit smokes** (tui/fs/async): at least `run` ≡ `vm`; native when the host ABI supports it.
- **Web / AOT subsets:** documented exclusions ([WEB_SUBSET.md](../WEB_SUBSET.md)); never silent wrong behavior.
- **Net kit:** may require network; not part of offline `lyn-eval` parity matrix.

## Consequences

New language feature ships with corpus golden stdout and parity tests in the same PR (continuous-improvement-law).
