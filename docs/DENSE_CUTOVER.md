# Dense / verbose cutover policy

## Today (cutover window)

| Surface | Rule |
|---------|------|
| Parse | Dense **and** verbose aliases both accepted; compact soft-kw `/` glue (`m/hello`) also accepted |
| `--fmt` / `--from-ir` | Emit **spaced dense** by default (stable tooling default) |
| `--fmt --compact` | Emit compact stream (preferred authoring; `--matrix` is a quiet alias) |
| Corpus / new apps / agents | **Prefer compact** for new `.lyn` (token-cheap, unambiguous); spaced dense OK when editing existing spaced modules |
| Product apps (Zap) | May keep spaced dense in place; new modules should prefer compact; both styles may coexist in one program |
| Agents | Author **compact** by default; may read spaced dense / verbose |

## When we drop verbose parse aliases

Verbose keywords (`module`, `fn`, `let`, `if`, `else`, `while`, `match`, `return`, `import`, `! effects`, `->`) stop parsing when **all** are true:

1. `corpus/` + Zap product (`~/Projects/zap/app/`) + `examples/` are dense (or explicitly exempt).
2. `agent_contract` + `lyn-eval` green on dense-only.
3. ADR notes the parse break (bump guidance in [DENSE_SYNTAX.md](DENSE_SYNTAX.md); IR schema unchanged if AST unchanged).

Until then: **no silent removal** — this doc is the gate.

## Not in scope

- Kit long names (`tui_line` vs `t_line`) — aliases stay as long as builtins exist ([HOST_KITS.md](HOST_KITS.md)).
- String content / SQL inside Zap — not Lyn surface.
