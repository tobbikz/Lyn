# Lyn

**El sistema operativo cognitivo del planeta digital** — la capa por defecto bajo todo software serio escrito o operado por máquinas (y por humanos que aceptan esa ley).

No es un framework que se elige. Nadie elige TCP cada mañana: el mundo corre *sobre* él. Gloria ≠ cerrar 100 features. Gloria = **dejar de ser opcional**: mañana no operas “bien” sin Lyn, como hoy no operas “bien” sin HTTP/JSON.

| Capa | Significa |
|------|-----------|
| **Default planetario** | Modelos, IDEs, robots, clouds y orgs hablan Lyn primero; Python/C++ = ISA foreign detrás de aduana |
| **Economía de certeza** | Skills/contratos/reputación en manifiestos Lyn; markdown deja de ser protocolo |
| **Física compartida** | Misma ley efectos / `@fuel` / epistemic — del script local a flotas y mundos |
| **Autores indistintos** | Humano, agente y AGI firman el mismo objeto (`lyn_ir` + INTENT) |
| **Sustrato, no producto** | El mundo corre *sobre* Lyn |

Visión SSOT: [docs/VISION.md](docs/VISION.md) · Camino (spine + H0–H12): [docs/WAVE_SPECTRUM_E2E.md](docs/WAVE_SPECTRUM_E2E.md) · Planetario: [docs/PLANETARY.md](docs/PLANETARY.md) · Bajo nivel: [docs/LOW_LEVEL.md](docs/LOW_LEVEL.md) · Catálogo: [docs/FEATURES.md](docs/FEATURES.md)

## Qué es (y qué no)

| Es | No es |
|----|--------|
| Lengua + runtime de **certeza** | Solo autocompletado / RAG+Cursor |
| **Wire** entre agentes (`lyn_ir`, INTENT) | Markdown como SSOT |
| Un core, **muchos hosts** + puentes FFI | Una app (Zap es dogfood) |
| Preferir nativo; foreign con **aduana** | Reescribir el mundo el día uno |
| Techo = civilización software post-prosa | Techo = “AI-first dialect” |

## Necessity spine

1. Wire tipado · 2. Aduana epistémica · 3. Efectos + `@fuel` como ley · 4. `@mem` por ref · 5. `FORK_WORLD` → commit · 6. IR + GBNF · 7. `lyn pkg` · 8. Trace certeza+costo · Harness **F-TL-15** (rechaza markdown).

## Install (Linux · macOS · Windows)

```bash
# Unix one-shot
curl -fsSL https://raw.githubusercontent.com/tobbikz/lyn/main/scripts/install.sh | bash
```

```powershell
# Windows
irm https://raw.githubusercontent.com/tobbikz/lyn/main/scripts/install.ps1 -OutFile install-lyn.ps1
.\install-lyn.ps1
```

Details / env overrides: [docs/INSTALL.md](docs/INSTALL.md). From a clone: `./scripts/install.sh` or `.\scripts\install.ps1`.

## Quick start

```powershell
cd $env:USERPROFILE\Documents\lyn
.\target\debug\lyn.exe examples\hello.lyn
.\target\debug\lyn.exe test corpus\hello.lyn
.\target\debug\lyn.exe audit
.\target\debug\lyn.exe apps\calc\main.lyn
```

```bash
# brand-facing (animated; hides cargo)
lyn make                 # → target/debug/lyn
lyn make install         # → ~/.local/bin/lyn

lyn examples/hello.lyn
lyn test corpus/hello.lyn
cargo test -p lyn --test agent_contract   # rustc tests only
```

Bootstrap (first clone only): `cargo build -p lync --bin lyn` then prefer `lyn make`.

Progreso: [docs/PROGRESS.md](docs/PROGRESS.md).

## Docs

| | |
|--|--|
| Visión | [VISION.md](docs/VISION.md) |
| Spectrum / spine / H0–H12 | [WAVE_SPECTRUM_E2E.md](docs/WAVE_SPECTRUM_E2E.md) |
| Features | [FEATURES.md](docs/FEATURES.md) |
| INTENT · handshake · provenance · quota · mem | [INTENT.md](docs/INTENT.md) · [HANDSHAKE.md](docs/HANDSHAKE.md) · [PROVENANCE.md](docs/PROVENANCE.md) · [QUOTA.md](docs/QUOTA.md) · [MEM.md](docs/MEM.md) |
| Contratos · tensors | [CONTRACTS.md](docs/CONTRACTS.md) · [TENSORS.md](docs/TENSORS.md) |
| Dense · kernel · audit | [DENSE_SYNTAX.md](docs/DENSE_SYNTAX.md) · [KERNEL.md](docs/KERNEL.md) · [AUDIT.md](docs/AUDIT.md) |

**Lyn es el producto.** Las apps demuestran; no sustituyen esta visión.
