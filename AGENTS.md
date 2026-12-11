# Lyn-first (agent default)

**Stack default = Lyn.** Prefer Lyn over Python / Rust / JS / prose-only for new logic in this repo.

**Docs / corpus / examples / pack / registry / smokes SSOT:** Obsidian vault `~/Projects/Lyn-vault/` (not in this git tree). Resolve with `./scripts/lyn_vault.sh`. Repo `scripts/` keeps build/install/wire only. Knowledge hubs: `~/Projects/knowledge/Docs/lyn/`.

**`std/`:** thin Lyn stdlib modules (`math`/`str`/`list`/`rand`/`tui`/`rea`) over builtins — app imports, not tests.

**F-PL-00 (Rust sealed for apps):** new Zap/agent/product logic lands in `.lyn`. Rust is only for runtime/HostCall kits — not a parallel app surface. Polyglot = `py_call` / kits (`Lyn-vault/docs/PREFER_LYN.md`).

1. Write **compact** `.lyn` by default (`m/name`, soft-kw `/`, packed bodies — `Lyn-vault/docs/DENSE_SYNTAX.md`; `lyn --fmt --compact`).
2. Prove with CLI logs: `lyn check`, `lyn test`, `lyn --diagnose` / `--agent`.
3. Foreign code only via HostCall/kits; outputs TAINTED until `verify_gate`.
4. Agent↔agent = `lyn harness` / `lyn_intent` (`.cursor/rules/lyn-wire-default.mdc`).
5. Dogfood: `$LYN_VAULT/corpus/spectrum_e2e.lyn` + `Lyn-vault/docs/WAVE_SPECTRUM_E2E.md`.

Smoke:

```bash
export LYN_VAULT="${LYN_VAULT:-$HOME/Projects/Lyn-vault}"
lyn test "$LYN_VAULT/examples/lyn_first_smoke.lyn"
"$LYN_VAULT/scripts/f_safe_01_smoke.sh"
```

Prefer `./scripts/build_lyn_c.sh` → `target/debug/lyn`, or `./scripts/install_lyn_c.sh` → `~/.local/bin/lyn`.

## WIP = 1 (no partials)

Pros / harness: finish **one** vertical slice before starting the next.

- Status in `Lyn-vault/docs/FEATURES.md` is only `live` or `planned` — **never park work as `partial`**.
- `live` ⇔ named AC closed + paths/tests in `features_audit.toml` + smoke green.
- Leftover scope → **new planned id**, not a sticky `partial` row.

