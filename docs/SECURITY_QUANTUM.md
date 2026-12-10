# Security notes — quantum / PQC (honesty)

Lyn’s CPU quantum sim is **not** a crypto product. Phase B PQC kits stay **TAINTED** until `verify_gate`. Effect **`crypto`** (#103) gates PQC HostCalls separately from `quantum` compute.

## Classical crypto audit (inventory #96 / #97)

- `sign` / `sign_verify` today are **HMAC-style** (F-TR-01) — not PQC.
- Fleet peers use **classical TLS / mTLS** ([FLEET_MULTIHOST.md](FLEET_MULTIHOST.md)).
- **Policy:** prefer hybrid classical+PQC KEM when kits deepen; until then label long-term keys as classical-only risk (#98 SECRET + quantum-risk).
- Do not claim “quantum-safe fleet” from the state-vector sim alone (#276 VPN note: classical VPN ≠ PQC).

## Constitution / harness policy (#99 / #109 / #279)

- Optional constitution hook: forbid classical-only long-term keys when policy sealed.
- Harness should reject `alg=sha256-hmac-only` when that policy is sealed (kit/policy deepen).
- Deprecate HMAC-only long-lived agent keys as a **policy goal**, not a silent rename.

## PQC kits (TAINTED) (#100–#102 / #150–#158 / #275 / #373)

Shipped as HostCall stubs under effect `crypto`: `pqc_kem_encaps`/`decaps`, `pqc_sign`/`verify`, `pqc_hybrid_encaps`, `pqc_keygen`/`rotate`/`revoke`, `pqc_kem_blob`, `pqc_negotiate`, `pqc_backup_export`, `pqc_hsm_kit`, `pqc_cert_chain`, `pqc_hybrid_tls_demo`.

- Not NIST-certified implementations — deepen via audited libs + `verify_gate`.
- `Key[PQC]` (#110) and mem/INTENT/audit PQC fields (#106–#108) are **planned deepen** on top of these doors.
- Constant-time verify path (#154) and secret zeroization (#155) are **requirements for native deepen**, not claims of the stub layer.
- Compliance matrix FIPS/CNSA/PQ transition (#159): track in docs; stubs are not certifications.
- Crypto-agility suite (#278): corpus round-trip under sandbox (`corpus/pqc_roundtrip.lyn`).

## Measure RNG / side channels (#98 / #114 / #377)

- `measure_entropy` is **TAINTED** educational entropy — not a CSPRNG.
- Non-goals: power/EM constant-time measure RNG; HSM product path (kit door only); timing-safe gate schedules as security boundary.
- Threat model: treat measure RNG as **adversary-observable** in shared hosts; do not seed long-term keys from it.

## PQC tooling deepen (#374–#376)

- `pqc_age_kit` / `pqc_key_ceremony` / `pqc_crypto_bom` are TAINTED doors (age/minisign-shaped tooling, ceremony runbook metadata, crypto BOM listing) — not audited releases.

## Harvest-now decrypt-later (#277)

Agents that store ciphertext under classical PKI today face HNDL risk. Prefer PQC/hybrid encaps for durable secrets; Lyn docs must not claim safety from sim alone.

## Fault-tolerance thresholds (inventory #141)

- In-kernel full FTQC / lattice surgery / magic-state factories are **non-goals near-term**.
- `surface_code_stub` / `shor9_stub` and inventory stubs are **interfaces + educational sketches**, not threshold proofs.
- Do not advertise a logical-qubit OS from this sim.

See also [QUANTUM.md](QUANTUM.md) · north star #459/#460 · Brain `lyn.quantum.north-star`.
