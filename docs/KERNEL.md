# Lyn kernel vs host drivers

**Lyn is the product.** Apps (Zap, dogfood CLIs, games) are drivers that exercise the kernel — they are not the identity of the language.

**Design referent:** Stroustrup / C++ discipline — [DESIGN_STROUSTRUP.md](DESIGN_STROUSTRUP.md).  
**AI-first bar:** [AI_FIRST_100.md](AI_FIRST_100.md) CLOSED.  
**Industrial bar:** [INDUSTRIAL_100.md](INDUSTRIAL_100.md) CLOSED (`./scripts/lyn-eval.sh`).  
**Open program:** [FEATURES.md](FEATURES.md) (tensors/autodiff/agent-physics — mostly `planned`).  
Scoreboard ≠ Studio FILEMAP; Zap is dogfood after industrial.

## Layers

| Layer | Owns | Examples |
|-------|------|----------|
| **Kernel** | Grammar, AST/IR, check, eval, VM, native/AOT, format, diagnose, agent loop | `lex` `parse` `check` `eval` `vm` `agent` `stdlib` language builtins |
| **Host drivers** | Optional effects + ABI | `! tui` kit, `! rea`, SQL/tree studio helpers |
| **Apps** | Orchestration in `.lyn` | `apps/zap`, `examples/dogfood_*`, `examples/game_min.lyn` |

Rule: if an agent must read Rust to invent a call, that call needs a **host contract doc + test** — or it is not ready for AI-first use.

## Agent contract (language)

Daily loop for agents (not “paste `.lyn` strings”):

1. `lync --diagnose` → JSON diagnostics with `E###` + hints  
2. `lync --ir-envelope` → `{ "lyn_ir": 1, "module": ... }` (versioned)  
3. Edit IR / source → `lync --from-ir` / `--fmt`  
4. `lync --run` and `lync --vm` (parity)  
5. Optional: `lync --agent` full report  

Bare `--ir` (module-only JSON) remains for debugging; **agents should prefer `--ir-envelope`**.

Schema constant: `lyn::IR_SCHEMA_VERSION` (currently `1`).

## What Zap is

Zap Database Studio is **one** dogfood driver for `tui_*` + `sql_*` / `db_*`. Success of Lyn is measured by:

- Language parity + agent IR/diagnose gates (`tests/agent_contract.rs`)
- Multiple non-Zap apps in `examples/`
- Host kits with stable builtins — not by porting the full Rust IDE

See [POST_V1_BACKLOG.md](POST_V1_BACKLOG.md), [ai-first.md](ai-first.md), [TUI.md](TUI.md).
