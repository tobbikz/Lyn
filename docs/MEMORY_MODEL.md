# Lyn memory model (v0)

Living standard — agents critique and extend this; tests encode the rules.

```mermaid
flowchart TB
  Src[Lyn values] --> TW[tree-walk Value]
  Src --> VM[VM stack + heap handles]
  Src --> Native[native/AOT i64 handles]
  TW --> Host[host.rs heap]
  VM --> Host
  Native --> Host
  Host --> GC[mark-sweep + freelist]
```

## Abstract machine

1. **Values** are immutable by default at the Lyn level (`Int`, `Bool`, `Str`, `List`, records, closures, `Task`, …).
2. **Identity:** only heap **handles** (`i64`, 1-based index into host heap) have identity across native/VM.
3. **Thread model (v0):** one Lyn worker / **thread-local heap**. Concurrent Tasks may run on OS threads, but **handles are not shared** across workers.
4. **GC:** mark-sweep from shadow root stack (`lyn_root_*`). Collecting a live rooted handle is a **host bug**, not Lyn UB.
5. **Effects** do not invent memory; `! fs` / `! net` touch the OS, outside this model.

## Happens-before (v0, sequential)

Within one `main` / one Task body: statements execute in order. `await` synchronizes with the awaited Task completion on the host scheduler.

## Concurrency (v0 — explicit unsupported shared memory)

| Allowed | Forbidden / unsupported |
|---------|-------------------------|
| `spawn` / `await` returning **owned** Values | Mutating the same heap handle from two OS threads |
| Channels carrying owned Values | Treating a handle from thread A as live on thread B’s TLS heap |
| Host `sleep_ms` / task wrap of a finished Value | Assuming C++11-style data-race UB rules — we refuse the model instead |

Crossing threads with a raw handle yields **another TLS heap** (often empty) → dangling / wrong, not a defined shared race. Documented in [UB.md](UB.md).

## Open (to harden like C++)

- Typed `Send` / shared heaps (lift TLS) — **E502** already refuses foreign-owner handles at `get_value`  
- Weak refs / finalizers  
- Generational GC  
- Formal opsem (K / Wasm-style)  

Agent feedback target: every open item becomes a test or an explicit “undefined / unsupported” row in [UB.md](UB.md).
