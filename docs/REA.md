# Lyn ↔ REA bridge

REA is **not** in the language grammar. Lyn embeds a **host bridge** so agents can pull Evidence JSON into the same AI-first loop.

## Surface

| Piece | Role |
|-------|------|
| Effect `! rea` | Declares reverse-engineer host use |
| `rea_available() -> Bool` | Probe CLI / stub |
| `rea_analyze(path: Str) -> Str` | `rea analyze <path> --format json` |
| `lync --rea [path]` | Agent envelope JSON (probe or analyze) |
| `std/rea.lyn` | Thin wrappers |

## Env

| Var | Meaning |
|-----|---------|
| `LYN_REA_STUB=1` | No real REA; return stub JSON (tests/CI) |
| `LYN_REA_BIN` | Override path to `rea` binary |

## Design

- Core stays lean: shell-out + JSON, no Ghidra/Hopper inside the VM.
- Web/AOT: builtins rejected (host-only).
- Prefer MCP REA in the agent IDE when available; this bridge is the portable CLI path.
