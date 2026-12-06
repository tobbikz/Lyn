# Parallelism across local nodes (F-ML-06)

Logical workers via `spawn`/`join_all` (same process). Remote cluster later.

| Fn | Role |
|----|------|
| `node_workers()` | → `2` |
| `par_sum(xs)` | split list, sum on 2 workers |

```bash
cargo test -p lyn --lib par_nodes::
```

Requires `/async`. Evidence: `crates/lyn/src/par_nodes.rs`.
