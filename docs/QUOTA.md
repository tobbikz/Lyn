# Hard compute / recursion quotas (F-AG-10)

Process-wide limits beyond per-fn `@fuel` ([CONTRACTS.md](CONTRACTS.md)). Enforced on **eval + VM** user frames.

## Compute quota

Burns **1** per user function call (including `main`). Unlimited until `quota_set`.

| Builtin | Sketch |
|---------|--------|
| `quota_set(n)` | remaining calls = `n` (`n >= 0`) |
| `quota_left()` | → `I` remaining, or `-1` if unlimited |
| `quota_clear()` | disable hard quota |

Exhaustion → **E505**.

## Recursion limit

| Builtin | Sketch |
|---------|--------|
| `recursion_limit(n)` | max user-frame depth (`n >= 1`) |
| `recursion_limit_get()` | → limit or `-1` unlimited |
| `recursion_depth()` | → current depth |
| `recursion_limit_clear()` | disable |

Exceed → **E506**.

Corpus: `corpus/quota.lyn`. Gaps: statement-level hard burn, energy/latency accounting (F-PH-05). Sandbox: [SANDBOX.md](SANDBOX.md).
