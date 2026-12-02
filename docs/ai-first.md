# Diseño AI-first

Reglas que hacen a Lyn fácil para agentes:

1. **Sin ambigüedad léxica/sintáctica** — delimitadores explícitos; indentación no es semántica.
2. **Keywords cortas y estables** — vocabulario fijo versionado (`module`, `fn`, `let`, `effect`).
3. **AST/IR = fuente de verdad** — `lync --ir-envelope` emite JSON versionado; la AI edita IR y pretty-print con `--from-ir`.
4. **Nombres calificados** — `module.path.symbol` reduce colisiones.
5. **Efectos explícitos** — lo que toca I/O, red, azar, medida cuántica se declara.
6. **Errores estructurados** — span + código `E###` + hint (máquina-parseable) vía `--diagnose` / `--agent`.
7. **Round-trip** — parse → IR → print → parse; gates en `tests/agent_contract.rs`.
8. **Kernel ≠ app** — Zap/SQL son drivers; el contrato AI-first es del lenguaje ([KERNEL.md](KERNEL.md)).
9. **Barra 100%** — [AI_FIRST_100.md](AI_FIRST_100.md) (Stroustrup × máquinas); no confundir con “ser C++”.

## Loop diario del agente (obligatorio para “AI-first de verdad”)

```text
intent → --diagnose (E###) → --ir-envelope → edit IR/source → --from-ir/--fmt
       → --run + --vm (parity) → optional --agent report
```

Pegar solo strings `.lyn` sin diagnose/IR **no** cuenta como uso AI-first.

Anti-goals del MVP: macros potentes ambiguas, overloading ad-hoc, significant whitespace.

## REA (plataforma)

Bridge host, no gramática: efecto `! rea`, builtins `rea_available` / `rea_analyze`, CLI `lync --rea`. Ver [REA.md](REA.md).
