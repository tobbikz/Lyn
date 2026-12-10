# Lyn kernel vs host kits

**Lyn is the product** — the universal substrate under programs, peers, fleets, and hosts ([VISION.md](VISION.md)). Apps dogfood the law; they are not the identity of the language.

**Design:** Stroustrup / C++ discipline — [DESIGN_STROUSTRUP.md](DESIGN_STROUSTRUP.md) · Hopper/Thompson — [DESIGN_HOPPER_THOMPSON.md](DESIGN_HOPPER_THOMPSON.md).  
**Closed bars:** [AI_FIRST_100.md](AI_FIRST_100.md) (authoring loop tooling) · [INDUSTRIAL_100.md](INDUSTRIAL_100.md) (`./scripts/lyn-eval.sh`).  
**Catalog:** [FEATURES.md](FEATURES.md) — `live` only with evidence.

## Layers

| Layer | Owns | Examples |
|-------|------|----------|
| **Kernel** | Grammar, AST/`lyn_ir`, check, effects, contracts, epistemic, eval, VM, native/AOT, web emit, format, diagnose, outline/locate, agent report | `lex` `parse` `check` `eval` `vm` `native` `stdlib` |
| **Host kits** | Optional effects + HostCall ABI; foreign runtimes behind customs | `py_call`, `sql_eval`, `browser_eval`, `! tui`, net/fs, domain doors |
| **Apps** | Product orchestration in `.lyn` only (**F-PL-00**) | fleets, tools, Zap/arcade dogfood, your stack |

Rule: if an author must read Rust to invent a call, that call needs a **host contract doc + test** — or it is not ready for the substrate surface.

## Authoring contract (language)

Daily loop (not “paste `.lyn` strings and hope”):

1. `lyn --diagnose` → JSON diagnostics with `E###` + hints
2. `lyn --ir-envelope` → `{ "lyn_ir": 1, "module": ... }` (versioned)
3. Edit IR / source → `lyn --from-ir` / `--fmt` / `--fmt --compact`
4. `lyn --run` and `lyn --vm` (parity); optional `--native` / `--build`
5. Optional: `lyn --agent` full report · `lyn harness` for wire

Bare `--ir` (module-only JSON) remains for debugging; prefer **`--ir-envelope`**.

Schema constant: `lyn::IR_SCHEMA_VERSION` (currently `1`).

## Kernel surface (what “language” means here)

| Area | Live pieces |
|------|-------------|
| **Dual surface** | Compact/dense text ↔ `lyn_ir` envelope |
| **Law** | Effects · `@pre/@post/@fuel` · epistemic · sandbox · E### |
| **Run** | eval · VM · Cranelift native · AOT · web |
| **Wire** | INTENT / harness · fleets — prose → **E540** |
| **Nervous system** | `@mem` · `fork_world` · task contracts · fuse · clocks · LOD · stagnation · trust chain |
| **Reach** | Kits / port / lower — [POLYGLOT.md](POLYGLOT.md) · [CODEGEN.md](CODEGEN.md) |

Success of Lyn is measured by language parity + IR/diagnose gates + multi-app corpus + kit contracts — **not** by one IDE FILEMAP.

See [PREFER_LYN.md](PREFER_LYN.md) · [ai-first.md](ai-first.md) (authoring bar, not vision ceiling) · [TUI.md](TUI.md).
