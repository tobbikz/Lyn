# Lyn design referents — Grace Hopper + Ken Thompson

Complements Stroustrup ([DESIGN_STROUSTRUP.md](DESIGN_STROUSTRUP.md)). Hopper and Thompson shape **how Lyn talks to machines and tools**; Stroustrup shapes **evolution and cost**.

## Grace Hopper

Machine-independent languages, compilers that catch mistakes before run, domain-shaped surface for the author (here: AI/AGI).

| Hopper | Lyn rule |
|--------|----------|
| **Write once, run via compilers/hosts** | Stable `lyn_ir` + backends (eval/vm/native/web); hosts are not the source |
| **Verify before you ship** | `lync --diagnose` / check + effects before `--run`; E### actionable |
| **Closer to the problem than to the metal** | Dense/verbose Lyn for intent; kits for domain (SQL Studio, stats, ML) — not raw host glue in every program |
| **Automation over heroics** | Agent loop: intent → IR → check → run → hot-patch ([ai-first.md](ai-first.md)) |

## Ken Thompson

Small tools that compose; simplicity; toolchain you can trust by verification.

| Thompson | Lyn rule |
|----------|----------|
| **Do one job well** | `lyn`/`lync` stay thin; product binaries (`zap`) register kits — [HOST_KITS.md](HOST_KITS.md) |
| **Compose, don’t monolith** | Effects + HostCall kits (`/tui`, `/stats`, `/ml`, Zap `db_*`) over grammar growth |
| **Unix-shaped CLIs** | `--diagnose` / `--ir-envelope` / `--from-ir` / `--run` / `--vm` as pipeable stages |
| **Trust the toolchain, verify outputs** | Corpus + `agent_contract` + eval≡vm≡native; dogfood ≠ Done ([goalpost](../apps/zap/MIGRATION_PCT.md) honesty) |

## Scoreboard

Language bars stay [AI_FIRST_100.md](AI_FIRST_100.md) + [INDUSTRIAL_100.md](INDUSTRIAL_100.md).  
Stats/ML surface: [STATS_ML.md](STATS_ML.md) · ADR [0006](adr/0006-stats-ml-kits.md).  
Zap host-exit is a **product** bar, not the language scoreboard.

## Explicit non-goals

- COBOL/C syntax cloning  
- Baking training loops or GPU runtimes into the grammar  
- Measuring Lyn by “feels like Unix” prose without CLI/corpus evidence
