# ADR 0001 — IR schema version (`lyn_ir`)

## Status

Accepted

## Context

Agents edit Lyn via JSON IR. Breaking the shape silently breaks the AI-first loop.

## Decision

- Envelope: `{ "lyn_ir": 1, "module": { … } }` (`IR_SCHEMA_VERSION = 1`).
- Bare module JSON remains accepted for debugging; agents prefer `--ir-envelope`.
- Bump `lyn_ir` only with migration notes + `agent_contract` failures that force the bump.
- Pretty-print (`format` / `--from-ir`) must round-trip check for all `corpus/*.lyn`.

## Consequences

Format bugs (called closures, generic `record Box[T]`) are **compatibility bugs** — fix + regression test in the same change (agent-correction-tree craft: redesign/tests before prose).
