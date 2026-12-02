# Lyn design referent — Bjarne Stroustrup / C++

Lyn’s **language evolution** follows Stroustrup’s discipline (not C++ syntax). Zap and other apps are dogfood drivers; they do not set the scoreboard.

Primary sources: *The Design and Evolution of C++*, *The C++ Programming Language*, talks on zero-overhead and compatibility.

## Principles → Lyn rules

| Stroustrup | Lyn rule |
|------------|----------|
| **Compatibility is a feature** | Never silently break `lyn_ir` schema, corpus check, or eval≡vm without a versioned change + tests |
| **What you don’t use, you don’t pay for** | Pure code stays effect-free (`E301`); unused host kits (`tui`/`sql`) are not required to run language programs |
| **Zero-overhead abstractions** | Closures, enums, `?`, generics must keep eval≡vm≡native parity on corpus — no “slow path only in VM” without a documented subset |
| **Direct map to the machine** | Prefer a small IR agents can edit; backends (native/web) are hosts, like C++ ABIs — not the source language |
| **Multi-paradigm, one type system** | Imperative + functional + ADTs under one checker; no ad-hoc overloading / ambiguous whitespace |
| **Evolve carefully** | Feature cluster = `corpus/*.lyn` + `tests/agent_contract.rs` (or wave test) in the **same** change |
| **Libraries, not the core** | Host kits (`tui_*`, `sql_*`, net/fs) are **stdlib surfaces with contracts** — not grammar growth |

## Scoreboard (language product)

**100% bar for AI/AGI (not “be C++”):** [AI_FIRST_100.md](AI_FIRST_100.md).

1. `tests/agent_contract.rs` — IR envelope, diagnose E###, corpus round-trip, eval≡vm≡native (core)  
2. `corpus/` — one file per Language v1 feature cluster  
3. Kit docs (`docs/TUI.md`, [HOST_KITS.md](HOST_KITS.md)) + kit smoke (no Studio FILEMAP)

## Explicit non-goals for kernel work

- Porting desktop IDE features into Lyn grammar  
- Measuring Lyn success by Zap FILEMAP / deleting Rust Zap  
- Adding macros or ambiguous syntax “because AI”

See [KERNEL.md](KERNEL.md), [ai-first.md](ai-first.md), [POST_V1_BACKLOG.md](POST_V1_BACKLOG.md).
