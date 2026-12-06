# Dense / verbose cutover policy

## Today (cutover window)

| Surface | Rule |
|---------|------|
| Parse | Dense **and** verbose aliases both accepted; Matrix soft-kw `/` glue (`m/hello`) also accepted |
| `--fmt` / `--from-ir` | Emit **spaced dense** by default |
| `--fmt --matrix` | Emit Matrix pack (additive; does not replace spaced dense) |
| Corpus / new apps | Prefer dense; Matrix OK for agent-authored micro files |
| Product apps (Zap) | Stay on **spaced dense** forever — Matrix is optional, not a rewrite mandate |
| Agents | Author dense or Matrix; may read verbose |

## When we drop verbose parse aliases

Verbose keywords (`module`, `fn`, `let`, `if`, `else`, `while`, `match`, `return`, `import`, `! effects`, `->`) stop parsing when **all** are true:

1. `corpus/` + `apps/zap/` + `examples/` are dense (or explicitly exempt).
2. `agent_contract` + `lyn-eval` green on dense-only.
3. ADR notes the parse break (bump guidance in [DENSE_SYNTAX.md](DENSE_SYNTAX.md); IR schema unchanged if AST unchanged).

Until then: **no silent removal** — this doc is the gate.

## Not in scope

- Kit long names (`tui_line` vs `t_line`) — aliases stay as long as builtins exist ([HOST_KITS.md](HOST_KITS.md)).
- String content / SQL inside Zap — not Lyn surface.
