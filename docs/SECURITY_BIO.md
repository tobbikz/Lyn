# Security — biotech domain (honesty)

Lyn bio kits are **research tooling doors**, not a wet-lab OS. HostCall outputs are **TAINTED** until `verify_gate`.

## Non-goals

- Pathogen enhancement / weaponization assistance
- Autonomous “design a bioweapon” flows
- Claiming clinical validity from stubs

## Dual-use (#203 / #194)

- `dual_use_refuse` / `crispr_guide_kit` refuse prompts matching weaponization heuristics.
- Benign primer/CRISPR *research* shapes may return stub metadata only.
- Constitution hook: keep refuse policy sealed for prohibited prompt classes.

## Biosafety (#202)

- `biosafety_label` is metadata only — not BSL certification.

See [FEATURES.md](FEATURES.md) F-BIO-* · effect `bio`.
