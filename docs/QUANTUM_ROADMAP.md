# Quantum roadmap — normal compute → quantum-safe security

**Bar:** WIP=1 vertical slices. Status only `live`/`planned` with evidence ([FEATURES.md](FEATURES.md) · [AGENTS.md](../AGENTS.md)).  
**Today:** CPU state-vector sim ≤3 qubits · `qalloc`/`h`/`x`/`measure` · effect `quantum` · [QUANTUM.md](QUANTUM.md) (stale CLI note → [#44](https://github.com/tobbikz/Lyn/issues/44)).  
**Not today:** real QPU in CI, “Lyn makes tokens/s faster,” claiming post-quantum crypto before kits exist.

```
Phase A — Quantum normal (compute / sim / QPU door)
    Q0 honesty → gates → measure modes → CLI/diagnose → epistemic → QPU kit → smoke/FEATURES
Phase B — Quantum-safe security (crypto that survives quantum adversaries)
    inventory classical crypto → PQC kits (TAINTED) → native Lyn surface → wire/mem/sign upgrade
```

Phase B does **not** start until Phase A has a usable sim + honest docs + effect/epistemic law. Crypto that “uses qubits” (QKD demos) is optional spice; **post-quantum cryptography (PQC)** is the security north for agents — classical algorithms safe against Shor, behind Lyn customs.

---

## Phase A — Quantum normal (priority order)

| Slice | Name | Done when |
|-------|------|-----------|
| **Q0** | Doc/backend honesty | `#44` closed; QUANTUM.md matches eval/vm/native |
| **Q1** | Gate set + cap | `z`, `cnot`, phase/`rz`; cap >3 with E### + `@fuel`/quota guard |
| **Q2** | Measure modes | deterministic (tests) + stochastic (seeded); golden corpus |
| **Q3** | Agent surface | `lyn quantum` status/dump; diagnose E### on cap/illegal qubit |
| **Q4** | Epistemic customs | `measure` → Inferred/Tainted until `verify_gate` |
| **Q5** | QPU kit door | HostCall to external API/sim vendor; results TAINTED; no fake HW claim |
| **Q6** | Planetary + FEATURES | smoke + audit rows + ids `live` |

---

## Inventory (~50) — track as planned ids when opened

Status key: **now** = shipped skeleton · **A** = Phase A · **B** = Phase B · **later** = after A+B core.

### A1. Kernel / types / effects (1–8)

| # | Item | Phase | Notes |
|---|------|-------|-------|
| 1 | Effect `quantum` declare-to-pay | **now** | E301 if missing |
| 2 | Type `Qubit` / dense `Q` | **now** | opaque handle |
| 3 | `qalloc` | **now** | ≤3 |
| 4 | Single-qubit `h`, `x` | **now** | |
| 5 | `measure` → Int | **now** | deterministic threshold |
| 6 | Fix docs VM/native (#44) | **A / Q0** | |
| 7 | Stable E### for cap / bad qubit id | **A / Q1–Q3** | not raw Rust abort |
| 8 | Reset / free / `quantum_reset` world | **A** | today `host::reset` only |

### A2. Gates & circuits (9–20)

| # | Item | Phase | Notes |
|---|------|-------|-------|
| 9 | `z` / `y` / `s` / `t` | **A / Q1** | Pauli + phase family |
| 10 | `rx` / `ry` / `rz` (angle) | **A / Q1** | |
| 11 | `cnot` / `cx` | **A / Q1** | entanglement |
| 12 | `cz` / controlled-phase | **A** | |
| 13 | `swap` / `toffoli` (ccx) | **A** | appetite-variable |
| 14 | Barrier / noop for tooling | **A** | IR-friendly |
| 15 | Circuit value `Circ` or gate list in IR | **A** | agent-edit friendly |
| 16 | Depth / gate-count introspect | **A / Q3** | |
| 17 | Qubit cap policy (8/16/24) + memory guard | **A / Q1** | 2^n amps |
| 18 | Multi-shot measure (`shots:N`) | **A / Q2** | histogram |
| 19 | Partial measure / mid-circuit measure | **A** | |
| 20 | Conditional classical feed-forward | **later** | hard |

### A3. Backends & parity (21–28)

| # | Item | Phase | Notes |
|---|------|-------|-------|
| 21 | CPU state-vector sim | **now** | `lyn::quantum` |
| 22 | Eval path | **now** | |
| 23 | VM ops parity (honest) | **A / Q0** | already has ops; document |
| 24 | Native: real lower or explicit bridge notice | **A** | ties `#40` |
| 25 | Density-matrix / noise backend | **later** | |
| 26 | Stabilizer tableau (Clifford-fast) | **later** | |
| 27 | QPU/cloud kit (`qpu_submit`) TAINTED | **A / Q5** | IBM/Braket/etc. shaped |
| 28 | Local vendor sim kit (Qiskit/Cirq via `py_call`) | **A / Q5** | polyglot first |

### A4. Agent / tooling (29–36)

| # | Item | Phase | Notes |
|---|------|-------|-------|
| 29 | `lyn quantum` CLI (qubits, amps, backend) | **A / Q3** | |
| 30 | Amplitude dump / Bloch summary JSON | **A / Q3** | diagnose-friendly |
| 31 | GBNF/IR fragments for quantum stmts | **A** | constrained decode |
| 32 | Corpus golden: Bell, GHZ, teleport sketch | **A / Q2** | |
| 33 | `quantum_planetary_smoke` deepen | **A / Q6** | |
| 34 | Measure → epistemic Inferred/Tainted | **A / Q4** | |
| 35 | `@fuel` / quota burns on gate+alloc | **A** | |
| 36 | FEATURES ids F-QU-* (or ML/PL family) + audit | **A / Q6** | |

### A5. Algorithms as `.lyn` dogfood (37–42) — apps, not kernel bloat

| # | Item | Phase | Notes |
|---|------|-------|-------|
| 37 | Bell pair demo module | **A** | after cnot |
| 38 | Deutsch–Jozsa toy | **A** | |
| 39 | Grover tiny (2–3 qubit) | **A** | |
| 40 | QFT sketch (small n) | **A** | |
| 41 | VQE/QAOA **via polyglot** first | **A/B** | real libs TAINTED |
| 42 | Quantum ML demos stay kits until native justified | **later** | |

---

## Phase B — Quantum-safe security (after A usable)

**Meaning:** Lyn’s trust spine (F-TR-*) and wire must not assume “HMAC forever.” Upgrade path = **post-quantum cryptography** under effects + TAINTED customs — same law as `py_call`. Optional: educational QKD sims using Phase A gates (not a product KMS).

### B1. Inventory classical → threat (43–46)

| # | Item | Phase | Notes |
|---|------|-------|-------|
| 43 | Audit: `sign`/`sign_verify` = HMAC-style (F-TR-01) | **B** | document quantum threat (Shor/Grover) |
| 44 | Audit: TLS fleet / mTLS = classical PKI | **B** | ops note, not Lyn invents TLS |
| 45 | Label secrets SECRET + quantum-risk tag | **B** | extends F-HF-23 |
| 46 | Constitution hook: “forbid classical-only long-term keys” policy option | **B** | F-TR-03 shaped |

### B2. PQC kits first (47–52) — TAINTED until verify_gate

| # | Item | Phase | Notes |
|---|------|-------|-------|
| 47 | `pqc_kem_encaps` / `decaps` kit (ML-KEM / Kyber-class) | **B** | via liboqs / rustls-pqc / py |
| 48 | `pqc_sign` / `pqc_verify` (ML-DSA / Dilithium-class) | **B** | |
| 49 | Hybrid classical+PQC encaps (transition) | **B** | |
| 50 | Effect `crypto` or reuse `io`+capability cap_block | **B** | declare-to-pay |
| 51 | Corpus: round-trip KEM + sign under sandbox | **B** | |
| 52 | `lyn kits` lists pqc; FEATURES F-TR-PQC-* planned→live | **B** | |

### B3. Lyn-native security surface (53–58)

| # | Item | Phase | Notes |
|---|------|-------|-------|
| 53 | Upgrade F-TR-01 HMAC with PQC-capable `sign_*` API | **B** | versioned alg id in provenance |
| 54 | Mem write / INTENT optional PQC signature field | **B** | |
| 55 | Audit log entries PQC-signed (F-TR-04 deepen) | **B** | |
| 56 | Harness: reject “alg=sha256-hmac-only” when policy sealed | **B** | |
| 57 | Key handle type `Key[PQC]` epistemic Verified only post-gate | **B** | |
| 58 | Docs: SECURITY_QUANTUM.md — threat model for agents | **B** | |

### B4. Optional quantum *crypto demos* (not PQC substitute) (59–62)

| # | Item | Phase | Notes |
|---|------|-------|-------|
| 59 | BB84/QKD **simulation** in `.lyn` (teaching) | **later** | uses A gates |
| 60 | Quantum money / no-cloning demos | **later** | |
| 61 | RNG: quantum measure as entropy source (TAINTED) | **B/later** | still need classical DRBG |
| 62 | Explicit non-goal: “Lyn is a HSM/QKD product” | **now** | honesty |

---

## Suggested close order (first 10 WIP slices)

1. **Q0** — `#44` docs  
2. **Q1** — `z` + `cnot` + cap error E###  
3. **Q2** — stochastic measure + Bell corpus  
4. **Q3** — `lyn quantum` dump  
5. **Q4** — measure TAINTED  
6. **Q5** — `py_call` Qiskit or liboqs-shaped kit stub  
7. **Q6** — FEATURES + smoke  
8. **B43–46** — threat inventory doc (HMAC/TLS)  
9. **B47–48** — PQC KEM + sign kits  
10. **B53** — wire `sign_*` alg negotiation  

---

## Non-goals (keep carved)

- Rewriting `lync` to C for quantum glory  
- Claiming hardware QPU without kit evidence  
- Shipping “quantum crypto” that is only HMAC renamed  
- Blocking all product work on 50-item completion — inventory ≠ commitment; appetite is fixed, scope variable  

---

## Links

- [QUANTUM.md](QUANTUM.md) · [QA_CAMPAIGN_2026-12.md](QA_CAMPAIGN_2026-12.md) §8  
- Trust today: F-TR-01…05 · Epistemic: [EPISTEMIC.md](EPISTEMIC.md)  
- Issue seed: [#44](https://github.com/tobbikz/Lyn/issues/44)  

**Next action:** start **Q0** (doc honesty) then **Q1** (cnot + z) as the first engineering slices.
