# 100% bar — language for machines (AI / AGI)

**Status: CLOSED** — `cargo test -p lyn --test agent_contract` green. Dense agent surface: [DENSE_SYNTAX.md](DENSE_SYNTAX.md). Zap dogfood resumes after dense port of `apps/zap`.

> Note: an earlier “~25%” was Stroustrup’s *industrial C++* yardstick (ecosystem, decades). That is **not** this scoreboard. This file is the product 100% for AI/AGI authors.

Stroustrup’s **discipline** (compatibility, zero-overhead, careful evolution, libraries ≠ core) applied to Lyn’s **mission**: a language agents and AGI write, verify, and transform — not a C++ clone for humans.

## What “100%” means here

| Done when | Evidence |
|-----------|----------|
| **Agent loop is complete** | diagnose E### + hint → IR envelope `lyn_ir=1` → from-ir/fmt → run≡vm (≡native on language corpus) |
| **Corpus covers Language v1** | one `.lyn` per feature cluster; all check + IR round-trip + parity |
| **Compatibility is enforced** | `IR_SCHEMA_VERSION` stable; breaking print/IR bugs get regression tests |
| **Pay only for what you use** | pure programs need no `tui`/`sql`/`net`; kits documented separately |
| **Kits ≠ language** | host contracts in docs; Zap/SQL optional drivers |
| **Spec matches gates** | [spec-v0.md](spec-v0.md) features that ship have corpus + `agent_contract` coverage |

**Explicitly not required for this 100%:** human IDE polish, full C++ feature parity, deleting Rust Zap, QPU, generational GC.

## Scoreboard command

```bash
cargo test -p lyn --test agent_contract
```

When that suite is green and PROGRESS marks **AI-first 100%**, the language product bar for machine authors is met; apps keep dogfooding forever.
