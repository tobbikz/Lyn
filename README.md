# Lyn

**Systems language · asm-first runtime · peer wire that is not Markdown.**

Humans and agents author the same `.lyn`. Effects, contracts, and INTENT are native — not bolted on. Foreign power enters through kits and stays **TAINTED** until `verify_gate`.

```lyn
m/hello
f/greet(n:S)>S{^str_concat("hi ",n)}
f/main()>U/io{print(greet("lyn"))}
```

## Layout (SSOT)

| Tree | Owns |
|------|------|
| **`~/Projects/lyn`** (this repo) | Toolchain only: `src/**/*.S`, `scripts/`, `std/`, `examples/` |
| **`~/Projects/Lyn-vault`** | **Docs · corpus · pack · examples · scripts** (Obsidian SSOT) |

**Removed from this repo (do not revive):** `corpus/` · `docs/` · `crates/` · `pack/` — live in the vault. Tombstones: [`Lyn-vault/crates/`](../Lyn-vault/crates/).

```bash
export LYN_VAULT="${LYN_VAULT:-$HOME/Projects/Lyn-vault}"
export LYN_ROOT="${LYN_ROOT:-$HOME/Projects/lyn}"

"$LYN_VAULT/scripts/build_lyn_fs.sh"
LYN="$LYN_ROOT/target/debug/lyn"

"$LYN" --version
"$LYN" "$LYN_VAULT/corpus/hello.lyn"
"$LYN_VAULT/scripts/show_30s.sh"
```

## What ships

| Pillar | Reality |
|--------|---------|
| **Language** | Dense / spaced / verbose → parse → check → eval · VM · AOT |
| **Law** | Effects (`/ io` …) · `@pre/@post/@fuel` · E### · epistemic lattice |
| **Wire** | `lyn harness` INTENT · prose → **E540** · fleets |
| **Runtime** | Asm FE (`src/front` · `src/host` · `src/kernel`) — **no** Rust under `crates/` (**F-ASM-99**) |
| **Lower** | `--aot` / `--emit-asm` / `--native` = asm FE emit + host `cc` · gaps → **E400** |

Not Cranelift. Not “Lyn→C transpile.” Not an AI-only DSL.

## Prove it (measured)

```bash
# public 30s: effect seal · TAINTED · E540
"$LYN_VAULT/scripts/show_30s.sh"

# compile lean: Lyn AOT wall+RSS ≤ gcc -O2 and rustc (tiny + larger)
"$LYN_VAULT/scripts/f_lang_10_compile_lean.sh"
"$LYN_VAULT/scripts/f_lang_10b_compile_lean.sh"

# Rust zero under crates/
"$LYN_VAULT/scripts/f_asm_99_smoke.sh"

# AD / AOT / local PQC+QPU bars
"$LYN" "$LYN_VAULT/corpus/autodiff_ten.lyn"          # → 2
"$LYN_VAULT/scripts/f_lang_11_aot_assert_smoke.sh"
"$LYN_VAULT/scripts/f_lang_07b_local_smoke.sh"      # qpu_hw:false; #459 HW open
"$LYN_VAULT/scripts/f_lang_06c_pqc_local.sh"        # #460 HSM open
```

## Agents

| Do | Don’t |
|----|--------|
| Write spaced-dense / compact `.lyn` | Treat Markdown as peer protocol |
| Ship control via `lyn harness` / outbox | Reply to peers in prose (→ **E540**) |
| Put product logic in `.lyn` + asm HostCall | New Rust product surfaces under `crates/` |

## Docs (vault)

| Doc | Topic |
|-----|--------|
| [VISION](../Lyn-vault/docs/VISION.md) | North star |
| [FEATURES](../Lyn-vault/docs/FEATURES.md) | Evidence-backed catalog (WIP=1) |
| [CODEGEN](../Lyn-vault/docs/CODEGEN.md) | Backends · AOT surface · compile lean |
| [SHOW](../Lyn-vault/docs/SHOW.md) | Public post briefing (anti-flank) |
| [ASM_MIGRATION](../Lyn-vault/docs/ASM_MIGRATION.md) | G0–G9 · Rust zero |
| [NEXT_LANGUAGE](../Lyn-vault/docs/NEXT_LANGUAGE.md) | Next verticals |
| [SUPER](../Lyn-vault/docs/SUPER.md) | Superiority bars |

`live` only with evidence. North-star leftovers: QPU HW **#459** · HSM / fleet TLS **#460**.

## FAQ

| Claim | Honest answer |
|-------|----------------|
| “AI DSL / LLM toy” | Full language + runtime + wire. Agents are peers, not the only audience. |
| “Just Rust” | Toolchain is asm; `crates/lyn` **gone**. App logic is `.lyn`. |
| “Native ≡ full language” | AOT is **narrow**; unsupported → E400 or `#40` bridge notice. |
| “Quantum / PQC ready” | Local sim + OpenSSL doors live; vendor HW/HSM still open issues. |

---

Copyright © 2026 [Tomy G. Berrios](https://github.com/tobbikz). MIT — see [LICENSE](LICENSE).
