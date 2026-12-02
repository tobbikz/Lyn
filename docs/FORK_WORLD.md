# FORK_WORLD / dry-run CoW (F-HF-03 · F-NS-04 · F-WD-01)

Speculate in an isolated **world** (CoW clone of the `Mem` store), then **commit** or **abort**.

## Builtins

| Builtin | Effect |
|---------|--------|
| `fork_world()` | Push CoW clone; returns depth (`1` = first fork) |
| `commit_world()` | Merge fork into parent; pop |
| `abort_world()` | Discard fork; restore parent |
| `world_depth()` | `0` = root |

Pattern (dry-run):

```lyn
fork_world()
// … probe mem_put / strategy …
abort_world()   // or commit_world()
```

Today the forked state is the **mem graph** only (channels/tasks later). Nested forks supported.

Winner pick across strategies: [MERGE_WORLD.md](MERGE_WORLD.md) (F-WD-02).

Corpus: `corpus/fork_world.lyn`.
