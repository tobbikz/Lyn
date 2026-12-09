# Quantum roadmap — normal compute → quantum-safe security

**Bar:** WIP=1 vertical slices. Status only `live`/`planned` with evidence ([FEATURES.md](FEATURES.md) · [AGENTS.md](../AGENTS.md)).  
**Today:** CPU state-vector sim ≤3 qubits · `qalloc`/`h`/`x`/`measure` · effect `quantum` · [QUANTUM.md](QUANTUM.md) (Q0 docs closed 2026-12-09).  
**Not today:** real QPU in CI, “Lyn makes tokens/s faster,” claiming post-quantum crypto before kits exist.

## North star (destination — both complete)

Closing the inventory / F-QU stubs is **interim**. The product destination is **both**:

| Pillar | End-state | Vision issue | Epic |
|--------|-----------|--------------|------|
| **Real QPU** | Live vendor/HW path with evidence (not stub-only doors) | [#459](https://github.com/tobbikz/Lyn/issues/459) | [#51](https://github.com/tobbikz/Lyn/issues/51) |
| **Complete PQC** | ML-KEM/ML-DSA-class under customs → sign/mem/INTENT/fleet hybrid | [#460](https://github.com/tobbikz/Lyn/issues/460) | [#52](https://github.com/tobbikz/Lyn/issues/52) |

**SSOT outside this repo:** Brain key `lyn.quantum.north-star` · vault ADR `Decisions/lyn/lyn-quantum-north-star-qpu-and-pqc.md`.  
**Honesty:** no HW claim without kit evidence; PQC stays TAINTED until `verify_gate`; HMAC ≠ PQC. Inventory close ≠ north-star done.

```
Phase A — Quantum normal (compute / sim / QPU door → real QPU #459)
    Q0 honesty → gates → measure modes → CLI/diagnose → epistemic → QPU kit → smoke/FEATURES
Phase B — Quantum-safe security (crypto that survives quantum adversaries → complete PQC #460)
    inventory classical crypto → PQC kits (TAINTED) → native Lyn surface → wire/mem/sign upgrade
```

Phase B does **not** start until Phase A has a usable sim + honest docs + effect/epistemic law. Crypto that “uses qubits” (QKD demos) is optional spice; **post-quantum cryptography (PQC)** is the security north for agents — classical algorithms safe against Shor, behind Lyn customs.

## Issue board (batch 1 — inventory filed)

| Tracker | Issue |
|---------|-------|
| Phase A epic | [#51](https://github.com/tobbikz/Lyn/issues/51) |
| Phase B epic | [#52](https://github.com/tobbikz/Lyn/issues/52) |
| Batch 2+ (next ~50 until 100%) | [#53](https://github.com/tobbikz/Lyn/issues/53) |
| Doc honesty seed | [#44](https://github.com/tobbikz/Lyn/issues/44) |

Inventory batch 1 **#1–#62** → GitHub **#54–#115**.
Inventory batch 2 **#63–#112** → GitHub **#117–#167** (noise/ECC/compilers/vendors/PQC lifecycle/tests).
See tables below for per-item links.


---

## Phase A — Quantum normal (priority order)

| Slice | Name | Done when |
|-------|------|-----------|
| **Q0** | Doc/backend honesty | **done** `#44`/`#59`/`#76` — QUANTUM.md matches eval/vm/native (2026-12-09) |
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

| # | Item | Phase | Notes | Issue |
|---|------|-------|------- |-------|
| 1 | Effect `quantum` declare-to-pay | **now** | E301 if missing | [#54](https://github.com/tobbikz/Lyn/issues/54) |
| 2 | Type `Qubit` / dense `Q` | **now** | opaque handle | [#55](https://github.com/tobbikz/Lyn/issues/55) |
| 3 | `qalloc` | **now** | ≤3 | [#56](https://github.com/tobbikz/Lyn/issues/56) |
| 4 | Single-qubit `h`, `x` | **now** | | [#57](https://github.com/tobbikz/Lyn/issues/57) |
| 5 | `measure` → Int | **now** | deterministic threshold | [#58](https://github.com/tobbikz/Lyn/issues/58) |
| 6 | Fix docs VM/native (#44) | **A / Q0** | | [#59](https://github.com/tobbikz/Lyn/issues/59) |
| 7 | Stable E### for cap / bad qubit id | **A / Q1–Q3** | not raw Rust abort | [#60](https://github.com/tobbikz/Lyn/issues/60) |
| 8 | Reset / free / `quantum_reset` world | **A** | today `host::reset` only | [#61](https://github.com/tobbikz/Lyn/issues/61) |

### A2. Gates & circuits (9–20)

| # | Item | Phase | Notes | Issue |
|---|------|-------|------- |-------|
| 9 | `z` / `y` / `s` / `t` | **A / Q1** | Pauli + phase family | [#62](https://github.com/tobbikz/Lyn/issues/62) |
| 10 | `rx` / `ry` / `rz` (angle) | **A / Q1** | | [#63](https://github.com/tobbikz/Lyn/issues/63) |
| 11 | `cnot` / `cx` | **A / Q1** | entanglement | [#64](https://github.com/tobbikz/Lyn/issues/64) |
| 12 | `cz` / controlled-phase | **A** | | [#65](https://github.com/tobbikz/Lyn/issues/65) |
| 13 | `swap` / `toffoli` (ccx) | **A** | appetite-variable | [#66](https://github.com/tobbikz/Lyn/issues/66) |
| 14 | Barrier / noop for tooling | **A** | IR-friendly | [#67](https://github.com/tobbikz/Lyn/issues/67) |
| 15 | Circuit value `Circ` or gate list in IR | **A** | agent-edit friendly | [#68](https://github.com/tobbikz/Lyn/issues/68) |
| 16 | Depth / gate-count introspect | **A / Q3** | | [#69](https://github.com/tobbikz/Lyn/issues/69) |
| 17 | Qubit cap policy (8/16/24) + memory guard | **A / Q1** | 2^n amps | [#70](https://github.com/tobbikz/Lyn/issues/70) |
| 18 | Multi-shot measure (`shots:N`) | **A / Q2** | histogram | [#71](https://github.com/tobbikz/Lyn/issues/71) |
| 19 | Partial measure / mid-circuit measure | **A** | | [#72](https://github.com/tobbikz/Lyn/issues/72) |
| 20 | Conditional classical feed-forward | **later** | hard | [#73](https://github.com/tobbikz/Lyn/issues/73) |

### A3. Backends & parity (21–28)

| # | Item | Phase | Notes | Issue |
|---|------|-------|------- |-------|
| 21 | CPU state-vector sim | **now** | `lyn::quantum` | [#74](https://github.com/tobbikz/Lyn/issues/74) |
| 22 | Eval path | **now** | | [#75](https://github.com/tobbikz/Lyn/issues/75) |
| 23 | VM ops parity (honest) | **A / Q0** | already has ops; document | [#76](https://github.com/tobbikz/Lyn/issues/76) |
| 24 | Native: real lower or explicit bridge notice | **A** | ties `#40` | [#77](https://github.com/tobbikz/Lyn/issues/77) |
| 25 | Density-matrix / noise backend | **later** | | [#78](https://github.com/tobbikz/Lyn/issues/78) |
| 26 | Stabilizer tableau (Clifford-fast) | **later** | | [#79](https://github.com/tobbikz/Lyn/issues/79) |
| 27 | QPU/cloud kit (`qpu_submit`) TAINTED | **A / Q5** | IBM/Braket/etc. shaped | [#80](https://github.com/tobbikz/Lyn/issues/80) |
| 28 | Local vendor sim kit (Qiskit/Cirq via `py_call`) | **A / Q5** | polyglot first | [#81](https://github.com/tobbikz/Lyn/issues/81) |

### A4. Agent / tooling (29–36)

| # | Item | Phase | Notes | Issue |
|---|------|-------|------- |-------|
| 29 | `lyn quantum` CLI (qubits, amps, backend) | **A / Q3** | | [#82](https://github.com/tobbikz/Lyn/issues/82) |
| 30 | Amplitude dump / Bloch summary JSON | **A / Q3** | diagnose-friendly | [#83](https://github.com/tobbikz/Lyn/issues/83) |
| 31 | GBNF/IR fragments for quantum stmts | **A** | constrained decode | [#84](https://github.com/tobbikz/Lyn/issues/84) |
| 32 | Corpus golden: Bell, GHZ, teleport sketch | **A / Q2** | | [#85](https://github.com/tobbikz/Lyn/issues/85) |
| 33 | `quantum_planetary_smoke` deepen | **A / Q6** | | [#86](https://github.com/tobbikz/Lyn/issues/86) |
| 34 | Measure → epistemic Inferred/Tainted | **A / Q4** | | [#87](https://github.com/tobbikz/Lyn/issues/87) |
| 35 | `@fuel` / quota burns on gate+alloc | **A** | | [#88](https://github.com/tobbikz/Lyn/issues/88) |
| 36 | FEATURES ids F-QU-* (or ML/PL family) + audit | **A / Q6** | | [#89](https://github.com/tobbikz/Lyn/issues/89) |

### A5. Algorithms as `.lyn` dogfood (37–42) — apps, not kernel bloat

| # | Item | Phase | Notes | Issue |
|---|------|-------|------- |-------|
| 37 | Bell pair demo module | **A** | after cnot | [#90](https://github.com/tobbikz/Lyn/issues/90) |
| 38 | Deutsch–Jozsa toy | **A** | | [#91](https://github.com/tobbikz/Lyn/issues/91) |
| 39 | Grover tiny (2–3 qubit) | **A** | | [#92](https://github.com/tobbikz/Lyn/issues/92) |
| 40 | QFT sketch (small n) | **A** | | [#93](https://github.com/tobbikz/Lyn/issues/93) |
| 41 | VQE/QAOA **via polyglot** first | **A/B** | real libs TAINTED | [#94](https://github.com/tobbikz/Lyn/issues/94) |
| 42 | Quantum ML demos stay kits until native justified | **later** | | [#95](https://github.com/tobbikz/Lyn/issues/95) |

---

## Phase B — Quantum-safe security (after A usable)

**Meaning:** Lyn’s trust spine (F-TR-*) and wire must not assume “HMAC forever.” Upgrade path = **post-quantum cryptography** under effects + TAINTED customs — same law as `py_call`. Optional: educational QKD sims using Phase A gates (not a product KMS).

### B1. Inventory classical → threat (43–46)

| # | Item | Phase | Notes | Issue |
|---|------|-------|------- |-------|
| 43 | Audit: `sign`/`sign_verify` = HMAC-style (F-TR-01) | **B** | document quantum threat (Shor/Grover) | [#96](https://github.com/tobbikz/Lyn/issues/96) |
| 44 | Audit: TLS fleet / mTLS = classical PKI | **B** | ops note, not Lyn invents TLS | [#97](https://github.com/tobbikz/Lyn/issues/97) |
| 45 | Label secrets SECRET + quantum-risk tag | **B** | extends F-HF-23 | [#98](https://github.com/tobbikz/Lyn/issues/98) |
| 46 | Constitution hook: “forbid classical-only long-term keys” policy option | **B** | F-TR-03 shaped | [#99](https://github.com/tobbikz/Lyn/issues/99) |

### B2. PQC kits first (47–52) — TAINTED until verify_gate

| # | Item | Phase | Notes | Issue |
|---|------|-------|------- |-------|
| 47 | `pqc_kem_encaps` / `decaps` kit (ML-KEM / Kyber-class) | **B** | via liboqs / rustls-pqc / py | [#100](https://github.com/tobbikz/Lyn/issues/100) |
| 48 | `pqc_sign` / `pqc_verify` (ML-DSA / Dilithium-class) | **B** | | [#101](https://github.com/tobbikz/Lyn/issues/101) |
| 49 | Hybrid classical+PQC encaps (transition) | **B** | | [#102](https://github.com/tobbikz/Lyn/issues/102) |
| 50 | Effect `crypto` or reuse `io`+capability cap_block | **B** | declare-to-pay | [#103](https://github.com/tobbikz/Lyn/issues/103) |
| 51 | Corpus: round-trip KEM + sign under sandbox | **B** | | [#104](https://github.com/tobbikz/Lyn/issues/104) |
| 52 | `lyn kits` lists pqc; FEATURES F-TR-PQC-* planned→live | **B** | | [#105](https://github.com/tobbikz/Lyn/issues/105) |

### B3. Lyn-native security surface (53–58)

| # | Item | Phase | Notes | Issue |
|---|------|-------|------- |-------|
| 53 | Upgrade F-TR-01 HMAC with PQC-capable `sign_*` API | **B** | versioned alg id in provenance | [#106](https://github.com/tobbikz/Lyn/issues/106) |
| 54 | Mem write / INTENT optional PQC signature field | **B** | | [#107](https://github.com/tobbikz/Lyn/issues/107) |
| 55 | Audit log entries PQC-signed (F-TR-04 deepen) | **B** | | [#108](https://github.com/tobbikz/Lyn/issues/108) |
| 56 | Harness: reject “alg=sha256-hmac-only” when policy sealed | **B** | | [#109](https://github.com/tobbikz/Lyn/issues/109) |
| 57 | Key handle type `Key[PQC]` epistemic Verified only post-gate | **B** | | [#110](https://github.com/tobbikz/Lyn/issues/110) |
| 58 | Docs: SECURITY_QUANTUM.md — threat model for agents | **B** | | [#111](https://github.com/tobbikz/Lyn/issues/111) |

### B4. Optional quantum *crypto demos* (not PQC substitute) (59–62)

| # | Item | Phase | Notes | Issue |
|---|------|-------|------- |-------|
| 59 | BB84/QKD **simulation** in `.lyn` (teaching) | **later** | uses A gates | [#112](https://github.com/tobbikz/Lyn/issues/112) |
| 60 | Quantum money / no-cloning demos | **later** | | [#113](https://github.com/tobbikz/Lyn/issues/113) |
| 61 | RNG: quantum measure as entropy source (TAINTED) | **B/later** | still need classical DRBG | [#114](https://github.com/tobbikz/Lyn/issues/114) |
| 62 | Explicit non-goal: “Lyn is a HSM/QKD product” | **now** | honesty | [#115](https://github.com/tobbikz/Lyn/issues/115) |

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


## Inventory batch 2 (63–112) — filed
| Tracker | Issue |
|---------|-------|
| Batch 2 items | [#117](https://github.com/tobbikz/Lyn/issues/117)–[#167](https://github.com/tobbikz/Lyn/issues/167) |
| Batch tracker | [#53](https://github.com/tobbikz/Lyn/issues/53) |

### B2. Noise / errors / correction (63–74)

| # | Item | Phase | Notes | Issue |
|---|------|-------|-------|-------|
| 63 | Noise model depolarizing | **A** | Sim channel; corpus + E### | [#117](https://github.com/tobbikz/Lyn/issues/117) |
| 64 | Amplitude damping noise | **A** |  | [#118](https://github.com/tobbikz/Lyn/issues/118) |
| 65 | Phase damping noise | **A** |  | [#119](https://github.com/tobbikz/Lyn/issues/119) |
| 66 | Readout / SPAM error model | **A** |  | [#120](https://github.com/tobbikz/Lyn/issues/120) |
| 67 | Thermal T1/T2 params in sim | **A** |  | [#121](https://github.com/tobbikz/Lyn/issues/121) |
| 68 | noisy_sim backend flag | **A** | Toggle ideal vs noisy | [#122](https://github.com/tobbikz/Lyn/issues/122) |
| 69 | Gate fidelity / error-rate introspect | **A** |  | [#123](https://github.com/tobbikz/Lyn/issues/123) |
| 70 | Bit-flip / phase-flip codes (toy) | **A** | Dogfood .lyn | [#124](https://github.com/tobbikz/Lyn/issues/124) |
| 71 | Shor 9-qubit code sketch | **A** | Doc+sim; cap may force kit | [#125](https://github.com/tobbikz/Lyn/issues/125) |
| 72 | Surface-code interface (no full decode) | **A** | Types/API only first | [#126](https://github.com/tobbikz/Lyn/issues/126) |
| 73 | Decoder kit via polyglot (TAINTED) | **A** | Real decoders stay kits | [#127](https://github.com/tobbikz/Lyn/issues/127) |
| 74 | Syndrome extract builtins (minimal) | **A** |  | [#128](https://github.com/tobbikz/Lyn/issues/128) |

### B2. Compilers / IR / optimization (75–84)

| # | Item | Phase | Notes | Issue |
|---|------|-------|-------|-------|
| 75 | Gate cancel / peephole optimize | **A** |  | [#129](https://github.com/tobbikz/Lyn/issues/129) |
| 76 | Commutation optimization | **A** |  | [#130](https://github.com/tobbikz/Lyn/issues/130) |
| 77 | Basis translation (cx+u3 ↔ native set) | **A** |  | [#131](https://github.com/tobbikz/Lyn/issues/131) |
| 78 | Routing / qubit mapping stub | **A** |  | [#132](https://github.com/tobbikz/Lyn/issues/132) |
| 79 | Circuit depth/width cost model | **A** |  | [#133](https://github.com/tobbikz/Lyn/issues/133) |
| 80 | QASM2/3 ingest (lyn port shaped) | **A** |  | [#134](https://github.com/tobbikz/Lyn/issues/134) |
| 81 | QASM / OpenQASM emit | **A** |  | [#135](https://github.com/tobbikz/Lyn/issues/135) |
| 82 | Layered IR quantum dialect deepen | **A** |  | [#136](https://github.com/tobbikz/Lyn/issues/136) |
| 83 | Parallel gate scheduling hints | **A** |  | [#137](https://github.com/tobbikz/Lyn/issues/137) |
| 84 | Approx compilation (Solovay–Kitaev) | **later** | Later appetite | [#138](https://github.com/tobbikz/Lyn/issues/138) |

### B2. Hardware / vendors (85–94)

| # | Item | Phase | Notes | Issue |
|---|------|-------|-------|-------|
| 85 | IBM Quantum kit stub (TAINTED) | **A** |  | [#139](https://github.com/tobbikz/Lyn/issues/139) |
| 86 | AWS Braket kit stub (TAINTED) | **A** |  | [#140](https://github.com/tobbikz/Lyn/issues/140) |
| 87 | Azure Quantum kit stub (TAINTED) | **A** |  | [#141](https://github.com/tobbikz/Lyn/issues/141) |
| 88 | Google Cirq cloud path | **A** |  | [#142](https://github.com/tobbikz/Lyn/issues/142) |
| 89 | IonQ / Rigetti adapter shape | **A** |  | [#143](https://github.com/tobbikz/Lyn/issues/143) |
| 90 | Local Aer/Qiskit sim via py_call deepen | **A** |  | [#144](https://github.com/tobbikz/Lyn/issues/144) |
| 91 | Device topology / coupling map type | **A** |  | [#145](https://github.com/tobbikz/Lyn/issues/145) |
| 92 | Queue/job status INTENT kinds | **A** |  | [#146](https://github.com/tobbikz/Lyn/issues/146) |
| 93 | Cost/fuel estimate per backend | **A** |  | [#148](https://github.com/tobbikz/Lyn/issues/148) |
| 94 | Offline replay of job results | **A** |  | [#149](https://github.com/tobbikz/Lyn/issues/149) |

### B2. Key lifecycle / PQC ops (95–104)

| # | Item | Phase | Notes | Issue |
|---|------|-------|-------|-------|
| 95 | PQC keygen / rotate / revoke API | **B** |  | [#150](https://github.com/tobbikz/Lyn/issues/150) |
| 96 | KEM ciphertext typed blob | **B** |  | [#151](https://github.com/tobbikz/Lyn/issues/151) |
| 97 | Hybrid TLS policy note for fleet | **B** |  | [#152](https://github.com/tobbikz/Lyn/issues/152) |
| 98 | Side-channel non-goals doc | **B** |  | [#153](https://github.com/tobbikz/Lyn/issues/153) |
| 99 | Constant-time verify_gate path for PQC | **B** |  | [#154](https://github.com/tobbikz/Lyn/issues/154) |
| 100 | Secret zeroization / drop | **B** |  | [#155](https://github.com/tobbikz/Lyn/issues/155) |
| 101 | Multi-alg negotiation in handshake | **B** |  | [#156](https://github.com/tobbikz/Lyn/issues/156) |
| 102 | Backup/export sealed key material | **B** |  | [#157](https://github.com/tobbikz/Lyn/issues/157) |
| 103 | HSM/PKCS#11 kit door (TAINTED) | **B** |  | [#158](https://github.com/tobbikz/Lyn/issues/158) |
| 104 | Compliance matrix (FIPS/CNSA/PQ transition) | **B** |  | [#159](https://github.com/tobbikz/Lyn/issues/159) |

### B2. Formal / tests / product (105–112)

| # | Item | Phase | Notes | Issue |
|---|------|-------|-------|-------|
| 105 | Property tests vs numpy/qiskit oracle | **A** |  | [#160](https://github.com/tobbikz/Lyn/issues/160) |
| 106 | Golden vectors pack (Bell/GHZ/QFT) | **A** |  | [#161](https://github.com/tobbikz/Lyn/issues/161) |
| 107 | Fuzz invalid qubit/gate → E### | **A** |  | [#162](https://github.com/tobbikz/Lyn/issues/162) |
| 108 | Quantum in lyn audit / FEATURES F-QU-* | **A** |  | [#163](https://github.com/tobbikz/Lyn/issues/163) |
| 109 | REPL /quantum helpers | **A** |  | [#164](https://github.com/tobbikz/Lyn/issues/164) |
| 110 | TUI Bloch / amp view (optional) | **A** |  | [#165](https://github.com/tobbikz/Lyn/issues/165) |
| 111 | Benchmark: sim n=3..N wall_ms | **A** |  | [#166](https://github.com/tobbikz/Lyn/issues/166) |
| 112 | Batch-2 closeout: roadmap + #53 | **now** | Update docs; close or roll batch 3 | [#167](https://github.com/tobbikz/Lyn/issues/167) |


## Inventory batch 3 (113–162) — filed

| # | Item | Phase | Issue |
|---|------|-------|-------|
| 113 | Quantum networking / entanglement distribution API sketch | **A** | [#233](https://github.com/tobbikz/Lyn/issues/233) |
| 114 | Photonic backend kit stub | **A** | [#234](https://github.com/tobbikz/Lyn/issues/234) |
| 115 | Annealer (QA) kit stub | **A** | [#235](https://github.com/tobbikz/Lyn/issues/235) |
| 116 | Pulse-level / waveform control interface | **A** | [#236](https://github.com/tobbikz/Lyn/issues/236) |
| 117 | Zero-noise extrapolation (ZNE) mitigation | **A** | [#237](https://github.com/tobbikz/Lyn/issues/237) |
| 118 | Probabilistic error cancellation interface | **A** | [#238](https://github.com/tobbikz/Lyn/issues/238) |
| 119 | Dynamical decoupling sequence helpers | **A** | [#239](https://github.com/tobbikz/Lyn/issues/239) |
| 120 | Quantum volume / CLOPS-style benchmark pack | **A** | [#240](https://github.com/tobbikz/Lyn/issues/240) |
| 121 | Randomized benchmarking smoke | **A** | [#241](https://github.com/tobbikz/Lyn/issues/241) |
| 122 | Process tomography stub (tiny) | **A** | [#242](https://github.com/tobbikz/Lyn/issues/242) |
| 123 | State tomography stub (tiny) | **A** | [#243](https://github.com/tobbikz/Lyn/issues/243) |
| 124 | Hamiltonian / Pauli sum type | **A** | [#244](https://github.com/tobbikz/Lyn/issues/244) |
| 125 | Trotterization helper | **A** | [#245](https://github.com/tobbikz/Lyn/issues/245) |
| 126 | Variational ansatz templates (hardware-efficient) | **A** | [#246](https://github.com/tobbikz/Lyn/issues/246) |
| 127 | Parameter-shift gradient kit | **A** | [#247](https://github.com/tobbikz/Lyn/issues/247) |
| 128 | PennyLane polyglot deepen | **A** | [#248](https://github.com/tobbikz/Lyn/issues/248) |
| 129 | QuTiP kit door | **A** | [#249](https://github.com/tobbikz/Lyn/issues/249) |
| 130 | OpenFermion / chem Hamiltonian ingest | **A** | [#250](https://github.com/tobbikz/Lyn/issues/250) |
| 131 | GPU statevector backend (optional) | **A** | [#251](https://github.com/tobbikz/Lyn/issues/251) |
| 132 | Tensor-network sim backend (MPS) | **A** | [#252](https://github.com/tobbikz/Lyn/issues/252) |
| 133 | Distributed multi-node sim | **A** | [#253](https://github.com/tobbikz/Lyn/issues/253) |
| 134 | Clifford+T count cost model | **A** | [#254](https://github.com/tobbikz/Lyn/issues/254) |
| 135 | Magic-state distillation interface | **A** | [#255](https://github.com/tobbikz/Lyn/issues/255) |
| 136 | Lattice surgery API sketch | **A** | [#256](https://github.com/tobbikz/Lyn/issues/256) |
| 137 | ZX-calculus rewrite kit | **A** | [#257](https://github.com/tobbikz/Lyn/issues/257) |
| 138 | Quantum debugger: breakpoints on measure | **A** | [#258](https://github.com/tobbikz/Lyn/issues/258) |
| 139 | Circuit diff / equality under rewrite | **A** | [#259](https://github.com/tobbikz/Lyn/issues/259) |
| 140 | Resource estimator kit (Azure RE shaped) | **A** | [#260](https://github.com/tobbikz/Lyn/issues/260) |
| 141 | Fault-tolerance threshold docs + non-goals | **A** | [#261](https://github.com/tobbikz/Lyn/issues/261) |
| 142 | Mid-circuit measure + reset deepen | **A** | [#262](https://github.com/tobbikz/Lyn/issues/262) |
| 143 | Classical co-processor callback hooks | **A** | [#263](https://github.com/tobbikz/Lyn/issues/263) |
| 144 | Multi-tenant quantum sim isolation | **A** | [#264](https://github.com/tobbikz/Lyn/issues/264) |
| 145 | Job priority / fair-share INTENT | **A** | [#265](https://github.com/tobbikz/Lyn/issues/265) |
| 146 | Calibration data ingest schema | **A** | [#266](https://github.com/tobbikz/Lyn/issues/266) |
| 147 | Drift detection / recalibrate scar | **A** | [#267](https://github.com/tobbikz/Lyn/issues/267) |
| 148 | Quantum + ML hybrid loop (kit) | **A** | [#268](https://github.com/tobbikz/Lyn/issues/268) |
| 149 | Export to qiskit QuantumCircuit JSON | **A** | [#269](https://github.com/tobbikz/Lyn/issues/269) |
| 150 | Import from Quil / Cirq JSON | **A** | [#270](https://github.com/tobbikz/Lyn/issues/270) |
| 151 | Visualizer SVG/HTML amp bars | **A** | [#271](https://github.com/tobbikz/Lyn/issues/271) |
| 152 | Educational notebook pack (non-PHI) | **A** | [#272](https://github.com/tobbikz/Lyn/issues/272) |
| 153 | F-QU FEATURES family finalize | **A** | [#273](https://github.com/tobbikz/Lyn/issues/273) |
| 154 | lyn quantum doctor (env/backends) | **A** | [#274](https://github.com/tobbikz/Lyn/issues/274) |
| 155 | PQC cert chain / PKI stub | **B** | [#275](https://github.com/tobbikz/Lyn/issues/275) |
| 156 | Quantum-safe VPN note for fleet | **B** | [#276](https://github.com/tobbikz/Lyn/issues/276) |
| 157 | Harvest-now-decrypt-later threat doc | **B** | [#277](https://github.com/tobbikz/Lyn/issues/277) |
| 158 | Crypto-agility test suite | **B** | [#278](https://github.com/tobbikz/Lyn/issues/278) |
| 159 | Deprecate HMAC-only long-term keys (policy) | **B** | [#279](https://github.com/tobbikz/Lyn/issues/279) |
| 160 | Full FTQC stack in-kernel — explicit non-goal near-term | **later** | [#280](https://github.com/tobbikz/Lyn/issues/280) |
| 161 | Custom silicon compiler | **later** | [#281](https://github.com/tobbikz/Lyn/issues/281) |
| 162 | Batch-3 closeout: roadmap + open batch 4 tracker if needed | **now** | [#282](https://github.com/tobbikz/Lyn/issues/282) |


## Inventory batch 4 (163–212) — filed (freeze wave)

| # | Item | Phase | Issue |
|---|------|-------|-------|
| 163 | Quantum internet repeater abstraction | **A** | [#335](https://github.com/tobbikz/Lyn/issues/335) |
| 164 | Blind quantum computation interface sketch | **A** | [#336](https://github.com/tobbikz/Lyn/issues/336) |
| 165 | Quantum memory / buffer type | **A** | [#337](https://github.com/tobbikz/Lyn/issues/337) |
| 166 | Continuous-variable / Gaussian sim stub | **A** | [#338](https://github.com/tobbikz/Lyn/issues/338) |
| 167 | Boson sampling educational stub | **A** | [#339](https://github.com/tobbikz/Lyn/issues/339) |
| 168 | Neutral-atom backend kit shape | **A** | [#340](https://github.com/tobbikz/Lyn/issues/340) |
| 169 | Spin-qubit device profile | **A** | [#341](https://github.com/tobbikz/Lyn/issues/341) |
| 170 | Cryo / control-electronics metadata | **A** | [#342](https://github.com/tobbikz/Lyn/issues/342) |
| 171 | Cross-talk / spectator error model | **A** | [#343](https://github.com/tobbikz/Lyn/issues/343) |
| 172 | Leakage error model | **A** | [#344](https://github.com/tobbikz/Lyn/issues/344) |
| 173 | Measurement-based QC (MBQC) sketch | **A** | [#345](https://github.com/tobbikz/Lyn/issues/345) |
| 174 | Cluster-state helpers | **A** | [#346](https://github.com/tobbikz/Lyn/issues/346) |
| 175 | Quantum Shannon theory demos (tiny) | **A** | [#347](https://github.com/tobbikz/Lyn/issues/347) |
| 176 | Entanglement distillation protocol demo | **A** | [#348](https://github.com/tobbikz/Lyn/issues/348) |
| 177 | Teleportation + classical channel INTENT | **A** | [#349](https://github.com/tobbikz/Lyn/issues/349) |
| 178 | Superdense coding demo module | **A** | [#350](https://github.com/tobbikz/Lyn/issues/350) |
| 179 | Quantum fingerprinting toy | **A** | [#351](https://github.com/tobbikz/Lyn/issues/351) |
| 180 | HHL linear-systems toy (tiny n) | **A** | [#352](https://github.com/tobbikz/Lyn/issues/352) |
| 181 | Quantum walks on graphs dogfood | **A** | [#353](https://github.com/tobbikz/Lyn/issues/353) |
| 182 | Adiabatic / annealing schedule DSL | **A** | [#354](https://github.com/tobbikz/Lyn/issues/354) |
| 183 | QAOA MaxCut corpus (polyglot ok) | **A** | [#355](https://github.com/tobbikz/Lyn/issues/355) |
| 184 | VQE H2 molecule via chem kit | **A** | [#356](https://github.com/tobbikz/Lyn/issues/356) |
| 185 | Active-space selection helper | **A** | [#357](https://github.com/tobbikz/Lyn/issues/357) |
| 186 | Excited-state methods kit door | **A** | [#358](https://github.com/tobbikz/Lyn/issues/358) |
| 187 | Quantum optimal control (GRAPE-shaped) kit | **A** | [#359](https://github.com/tobbikz/Lyn/issues/359) |
| 188 | Compiler to ion native gates | **A** | [#360](https://github.com/tobbikz/Lyn/issues/360) |
| 189 | Compiler to superconducting native gates | **A** | [#361](https://github.com/tobbikz/Lyn/issues/361) |
| 190 | Layout-aware scheduling deepen | **A** | [#362](https://github.com/tobbikz/Lyn/issues/362) |
| 191 | Sabre-like routing deepen | **A** | [#363](https://github.com/tobbikz/Lyn/issues/363) |
| 192 | Circuit cutting / knitting interface | **A** | [#364](https://github.com/tobbikz/Lyn/issues/364) |
| 193 | Wire cutting / entanglement forging | **A** | [#365](https://github.com/tobbikz/Lyn/issues/365) |
| 194 | Shadow tomography kit | **A** | [#366](https://github.com/tobbikz/Lyn/issues/366) |
| 195 | Classical shadows estimator | **A** | [#367](https://github.com/tobbikz/Lyn/issues/367) |
| 196 | Quantum dataset pack (OpenQASM fixtures) | **A** | [#368](https://github.com/tobbikz/Lyn/issues/368) |
| 197 | CI matrix: sim backends × corpus | **A** | [#369](https://github.com/tobbikz/Lyn/issues/369) |
| 198 | Fuzz OpenQASM ingest | **A** | [#370](https://github.com/tobbikz/Lyn/issues/370) |
| 199 | Perf: amp dump size caps | **A** | [#371](https://github.com/tobbikz/Lyn/issues/371) |
| 200 | Docs: QUANTUM_OPERATORS.md full table | **A** | [#372](https://github.com/tobbikz/Lyn/issues/372) |
| 201 | PQC hybrid TLS demo for fleet peers | **B** | [#373](https://github.com/tobbikz/Lyn/issues/373) |
| 202 | Age/minisign-style PQC tool kit | **B** | [#374](https://github.com/tobbikz/Lyn/issues/374) |
| 203 | Backup key ceremony runbook in Lyn | **B** | [#375](https://github.com/tobbikz/Lyn/issues/375) |
| 204 | Crypto bill-of-materials in lyn pkg | **B** | [#376](https://github.com/tobbikz/Lyn/issues/376) |
| 205 | Threat model: side channels on measure RNG | **B** | [#377](https://github.com/tobbikz/Lyn/issues/377) |
| 206 | Full logical-qubit OS — non-goal near-term | **later** | [#378](https://github.com/tobbikz/Lyn/issues/378) |
| 207 | On-chip Lyn runtime — non-goal | **later** | [#379](https://github.com/tobbikz/Lyn/issues/379) |
| 208 | Batch-4 closeout: freeze quantum inventory bar | **now** | [#380](https://github.com/tobbikz/Lyn/issues/380) |
| 209 | Map inventory→FEATURES F-QU-* ids (audit) | **now** | [#381](https://github.com/tobbikz/Lyn/issues/381) |
| 210 | Q0–Q6 checklist issue links only | **now** | [#382](https://github.com/tobbikz/Lyn/issues/382) |
| 211 | Tag gate: quantum section honesty in README | **now** | [#383](https://github.com/tobbikz/Lyn/issues/383) |
| 212 | Close #53 when product bar met (or defer #283) | **now** | [#384](https://github.com/tobbikz/Lyn/issues/384) |

## Non-goals (keep carved)

- Rewriting `lync` to C for quantum glory  
- Claiming hardware QPU without kit evidence  
- Shipping “quantum crypto” that is only HMAC renamed  
- Blocking all product work on 50-item completion — inventory ≠ commitment; appetite is fixed, scope variable  
- Treating inventory close as “full quantum” while [#459](https://github.com/tobbikz/Lyn/issues/459) / [#460](https://github.com/tobbikz/Lyn/issues/460) remain open  

---

## Links

- [QUANTUM.md](QUANTUM.md) · [QA_CAMPAIGN_2026-12.md](QA_CAMPAIGN_2026-12.md) §8  
- Trust today: F-TR-01…05 · Epistemic: [EPISTEMIC.md](EPISTEMIC.md)  
- Issue seed: [#44](https://github.com/tobbikz/Lyn/issues/44)  
- Vision: [#459](https://github.com/tobbikz/Lyn/issues/459) real QPU · [#460](https://github.com/tobbikz/Lyn/issues/460) complete PQC  

**Next action:** continue Phase A toward [#459](https://github.com/tobbikz/Lyn/issues/459); Phase B usable bar → [#460](https://github.com/tobbikz/Lyn/issues/460).
