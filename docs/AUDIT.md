# Feature audit (F-TL-07)

Answers: *does Lyn really have what FEATURES claims as `live`?*

```bash
lyn audit
```

## How it works

1. Reads [`features_audit.toml`](features_audit.toml) — machine index of every **live** id.
2. Checks listed **paths** exist under the repo root.
3. Checks [`FEATURES.md`](FEATURES.md) still marks that id `live`.
4. Flags drift: `live` in FEATURES.md but missing from the audit file.

Adding a new `live` feature = update FEATURES.md **and** add a `[[live]]` row here (same change).

`[[planned]]` rows (e.g. spectrum stretch F-TL-08…14 / F-HF-25) document paths early; `lyn audit` does **not** enforce them yet.

Smoke commands in the TOML are documentation for humans/CI; path+status gates are what `lyn audit` enforces today.
