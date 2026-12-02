# Task contracts (F-NS-05)

Agent-facing **task** package: goal, success metric, budget, on-fail policy. Complements fn `@pre/@post/@fuel` ([CONTRACTS.md](CONTRACTS.md)) and Intent ([INTENT.md](INTENT.md)).

## Type `TaskContract`

| Field | Type | Role |
|-------|------|------|
| `goal` | `Str` | What success means (prose / id) |
| `metric` | `Str` | Success metric label (agent-readable; not auto-eval yet) |
| `budget` | `I` | Step fuel for `run_task` / `try_task` |
| `on_fail` | `Str` | `"abort"` \| `"none"` \| `"retry"` |

## Builtins

| Builtin | Sketch |
|---------|--------|
| `task_contract(goal, metric, budget, on_fail)` | → `TaskContract` |
| `task_contract_ok(c)` | schema check → `B` |
| `run_task(c, thunk)` | nullary `Fn` under `c.budget`; requires `on_fail="abort"` |
| `try_task(c, thunk)` | → `Option[T]`; errors → `None` when `on_fail` is `none`/`retry` |
| `intent_from_task(c, kind, conf, reply, body)` | → `Intent` with `fuel=c.budget` |

Corpus: `corpus/task_contract.lyn`. Gaps: metric expression eval, automatic retry loops.
