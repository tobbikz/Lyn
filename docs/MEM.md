# Shareable memory by reference (F-NS-01 / F-HF-02)

Content-addressed **`Mem[T]`** refs — share `@mem:hash`, not giant payloads.

## Type / literal

| Form | Meaning |
|------|---------|
| `Mem[T]` | Typed ref to an immutable stored value |
| `@mem:hex` | Literal ref (needs ascription: `(@mem:abc:Mem[I])`) |

## Builtins

| Builtin | Sketch |
|---------|--------|
| `mem_put(v)` | `T → Mem[T]` (ACL `public`) |
| `mem_put_acl(v, acl)` | `acl` = `"public"` \| `"private"` |
| `mem_get(r)` | `Mem[T] → T` |
| `mem_hash(r)` | → `Str` hex |
| `mem_acl(r)` | → `Str` |
| `mem_has(r\|hash)` | → `B` |
| `mem_ref(hash)` | `Str → Mem[U]` then ascribe `Mem[T]` |

Same content → same hash (immutable graph). Store is process-local today; multi-agent ACL enforcement is thin (tag only).

Worlds: `fork_world` / `commit_world` / `abort_world` CoW the mem store — [FORK_WORLD.md](FORK_WORLD.md).

Corpus: `corpus/mem.lyn`.
