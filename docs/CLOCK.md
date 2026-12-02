# Logical clocks (F-PH-03 · F-HF-07)

In-process **Lamport** clock for causal order. Vector clocks later.

## Builtins

| Builtin | Sketch |
|---------|--------|
| `clock_now()` | → current `I` (no bump) |
| `clock_tick()` | local event: `C:=C+1` → new time |
| `clock_merge(remote)` | receive: `C:=max(C,remote)+1` |
| `happens_before(a,b)` | → `a < b` (both `≥ 0`) |

Corpus: `corpus/clock.lyn`. Gaps: vector clocks, wire stamps on Intent (F-TR-05).
