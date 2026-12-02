# MERGE winner branch (F-WD-02)

Named stashes over FORK_WORLD mem graphs. Pick **one** winner; no blend of losers.

## Builtins

| Builtin | Sketch |
|---------|--------|
| `world_stash(name)` | snapshot current top world |
| `world_has_stash(name)` | → `B` |
| `world_drop_stash(name)` | delete stash |
| `merge_world(name)` | replace **current top** with stashed winner |

Pattern:

```lyn
fork_world()
// … strategy A …
world_stash("a")
abort_world()
fork_world()
// … strategy B …
world_stash("b")
abort_world()
merge_world("a")   // winner only
```

Corpus: `corpus/merge_world.lyn`. Builds on [FORK_WORLD.md](FORK_WORLD.md).
