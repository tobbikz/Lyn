# Stdlib packs (generic kits)

Product kits (Zap Studio) are **not** listed here — see [HOST_KITS.md](HOST_KITS.md).

These are **Lyn generic** surfaces already in core or thin packs. Offline CI must not require live network.

| Pack | Effect | Builtins | Offline smoke |
|------|--------|----------|---------------|
| **time** | `/async` (clock) | `now_ms` | `corpus/packs_time_rng.lyn` |
| **rng** | `/io` | `random_seed`, `random_int` | `corpus/packs_time_rng.lyn` |
| **http** | `/net` | `http_get` | live: `examples/dogfood_fetch.lyn`; offline: document gap in `lyn-eval` (no net) |
| **fs** | `/fs` | `read_file`, `write_file` | `corpus/fs_smoke.lyn` |
| **async** | `/async` | `sleep_ms`, `spawn`, `~`, chan_* | `corpus/async_smoke.lyn` |
| **tui** | `/tui` | `tui_*` / `t_*` | `agent_contract` tui smoke |

## Rules

1. Pure programs pay nothing for unused packs ([AI_FIRST_100.md](AI_FIRST_100.md)).
2. New pack → corpus (or explicit offline skip in `lyn-eval`) + row here.
3. Prefer HostCall only for **product** kits; generic packs stay in `stdlib` / `screen` / `host` unless extracted.

## Future

Optional `std/http` fixture mode (recorded responses) — not required for Zap.
