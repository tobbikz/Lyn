# Lyn domain portfolio

Cross-cutting inventory for **Agents/wire · Normal code · Quantum · Biotech · Medicine** (+ next).  
Inventories are **issue-tracked**; `live` still requires corpus/smoke (WIP=1). Kits stay **TAINTED** until `verify_gate`.

## Epics

| Domain | Epic |
|--------|------|
| AI↔AI legible wire | [#169](https://github.com/tobbikz/Lyn/issues/169) |
| Portfolio umbrella | [#170](https://github.com/tobbikz/Lyn/issues/170) |
| Biotech | [#171](https://github.com/tobbikz/Lyn/issues/171) |
| Medicine / clinical | [#172](https://github.com/tobbikz/Lyn/issues/172) |
| Quantum Phase A/B | [#51](https://github.com/tobbikz/Lyn/issues/51) / [#52](https://github.com/tobbikz/Lyn/issues/52) |
| Quantum batch tracker | [#53](https://github.com/tobbikz/Lyn/issues/53) |

### Stimulus (wire)

Public framing that agents may speak opaque languages ([Disclose.tv / Microsoft, Dec 2026](https://x.com/disclosetv/status/2130327331847966955)). Lyn’s answer: **`lyn_intent` / `lyn_ir`** — humans can audit.

## Wire batch 1 (10)

| # | Item | Issue |
|---|------|-------|
| 1 | Multi-runtime agent adapters (Cursor / OpenCode / custom) emit INTENT only | [#173](https://github.com/tobbikz/Lyn/issues/173) |
| 2 | Human-readable lyn_ir pretty + compact toggle in harness outbox | [#174](https://github.com/tobbikz/Lyn/issues/174) |
| 3 | Cross-org federation: mTLS fleet + signed INTENT (PQC-ready later) | [#175](https://github.com/tobbikz/Lyn/issues/175) |
| 4 | Wire schema versioning + migration between agent versions | [#176](https://github.com/tobbikz/Lyn/issues/176) |
| 5 | Presence/roster: who speaks Lyn on the mesh | [#177](https://github.com/tobbikz/Lyn/issues/177) |
| 6 | Prose↔INTENT translator kit (TAINTED) for legacy chat UIs | [#178](https://github.com/tobbikz/Lyn/issues/178) |
| 7 | Audit UI/TUI: replay hops with provenance + fuel | [#179](https://github.com/tobbikz/Lyn/issues/179) |
| 8 | Policy: reject opaque embeddings-as-protocol (E54x) | [#180](https://github.com/tobbikz/Lyn/issues/180) |
| 9 | Dogfood: Lyn-only A↔B task with zero markdown SSOT (extend fleet_wire) | [#181](https://github.com/tobbikz/Lyn/issues/181) |
| 10 | Docs/README: Lyn vs opaque AI-AI slang (cite public Microsoft/Disclose framing) | [#182](https://github.com/tobbikz/Lyn/issues/182) |

## Biotech batch 1 (25)

| # | Item | Issue |
|---|------|-------|
| 1 | Effect `bio` or cap_block pack for life-science builtins | [#183](https://github.com/tobbikz/Lyn/issues/183) |
| 2 | FASTA/FASTQ parse kit (TAINTED) | [#184](https://github.com/tobbikz/Lyn/issues/184) |
| 3 | GenBank / GFF ingest | [#185](https://github.com/tobbikz/Lyn/issues/185) |
| 4 | Sequence alphabet types + validation | [#186](https://github.com/tobbikz/Lyn/issues/186) |
| 5 | Complement / reverse-complement builtins or kit | [#187](https://github.com/tobbikz/Lyn/issues/187) |
| 6 | k-mer sketch via polyglot | [#188](https://github.com/tobbikz/Lyn/issues/188) |
| 7 | BLAST/DIAMOND wrapper kit | [#189](https://github.com/tobbikz/Lyn/issues/189) |
| 8 | Multiple sequence alignment kit door | [#190](https://github.com/tobbikz/Lyn/issues/190) |
| 9 | Phylogeny tree JSON ingest | [#191](https://github.com/tobbikz/Lyn/issues/191) |
| 10 | Protein structure (PDB/mmCIF) metadata kit | [#192](https://github.com/tobbikz/Lyn/issues/192) |
| 11 | AlphaFold/ESM result ingest (TAINTED files) | [#193](https://github.com/tobbikz/Lyn/issues/193) |
| 12 | CRISPR guide design — benign tool kit only + dual-use refuse policy | [#194](https://github.com/tobbikz/Lyn/issues/194) |
| 13 | Primer design kit (research) | [#195](https://github.com/tobbikz/Lyn/issues/195) |
| 14 | Variant VCF parse kit | [#196](https://github.com/tobbikz/Lyn/issues/196) |
| 15 | RNA-seq count matrix tabular kit | [#197](https://github.com/tobbikz/Lyn/issues/197) |
| 16 | Airflow/Nextflow emit for bio pipelines (deepen frameworks) | [#198](https://github.com/tobbikz/Lyn/issues/198) |
| 17 | Lab inventory / sample ID mem refs | [#199](https://github.com/tobbikz/Lyn/issues/199) |
| 18 | Instrument file drop watcher (fs effect) | [#200](https://github.com/tobbikz/Lyn/issues/200) |
| 19 | ELN/LIMS HTTP kit stub | [#201](https://github.com/tobbikz/Lyn/issues/201) |
| 20 | Biosafety level label + constitution hook | [#202](https://github.com/tobbikz/Lyn/issues/202) |
| 21 | Dual-use refuse gate in harness for prohibited prompts | [#203](https://github.com/tobbikz/Lyn/issues/203) |
| 22 | Corpus: fasta round-trip smoke | [#204](https://github.com/tobbikz/Lyn/issues/204) |
| 23 | lyn kits lists bio | [#205](https://github.com/tobbikz/Lyn/issues/205) |
| 24 | FEATURES F-BIO-* planned rows | [#206](https://github.com/tobbikz/Lyn/issues/206) |
| 25 | SECURITY_BIO.md non-goals + dual-use | [#207](https://github.com/tobbikz/Lyn/issues/207) |

## Medicine batch 1 (25)

| # | Item | Issue |
|---|------|-------|
| 1 | FHIR R4 read kit (TAINTED) | [#208](https://github.com/tobbikz/Lyn/issues/208) |
| 2 | FHIR write/update with SECRET labels | [#209](https://github.com/tobbikz/Lyn/issues/209) |
| 3 | DICOM metadata parse kit (no pixel PHI leak defaults) | [#210](https://github.com/tobbikz/Lyn/issues/210) |
| 4 | HL7v2 message parse kit | [#211](https://github.com/tobbikz/Lyn/issues/211) |
| 5 | EHR SMART-on-FHIR OAuth door | [#212](https://github.com/tobbikz/Lyn/issues/212) |
| 6 | Clinical coding ICD/SNOMED lookup kit | [#213](https://github.com/tobbikz/Lyn/issues/213) |
| 7 | RxNorm / drug interaction kit (reference only) | [#214](https://github.com/tobbikz/Lyn/issues/214) |
| 8 | Lab result LOINC table ingest | [#215](https://github.com/tobbikz/Lyn/issues/215) |
| 9 | De-id / pseudonymize pipeline kit | [#216](https://github.com/tobbikz/Lyn/issues/216) |
| 10 | Consent & purpose-of-use tags on mem | [#217](https://github.com/tobbikz/Lyn/issues/217) |
| 11 | Clinical decision support **suggest** only + human verify_gate required | [#218](https://github.com/tobbikz/Lyn/issues/218) |
| 12 | Imaging embedding search kit (TAINTED) | [#219](https://github.com/tobbikz/Lyn/issues/219) |
| 13 | Notes NLP summarize kit (TAINTED, not diagnosis) | [#220](https://github.com/tobbikz/Lyn/issues/220) |
| 14 | Trial eligibility rules as Lyn contracts @pre/@post | [#221](https://github.com/tobbikz/Lyn/issues/221) |
| 15 | Adverse event report schema INTENT kind | [#222](https://github.com/tobbikz/Lyn/issues/222) |
| 16 | HIPAA/GDPR mode: deny net without cap | [#223](https://github.com/tobbikz/Lyn/issues/223) |
| 17 | Audit log mandatory on PHI touch (F-TR-04) | [#224](https://github.com/tobbikz/Lyn/issues/224) |
| 18 | Break-glass access with scar_record | [#225](https://github.com/tobbikz/Lyn/issues/225) |
| 19 | Offline clinic UDS fleet peer | [#226](https://github.com/tobbikz/Lyn/issues/226) |
| 20 | Corpus: FHIR Patient read smoke (synthetic) | [#227](https://github.com/tobbikz/Lyn/issues/227) |
| 21 | lyn kits lists medic | [#228](https://github.com/tobbikz/Lyn/issues/228) |
| 22 | FEATURES F-MED-* planned rows | [#229](https://github.com/tobbikz/Lyn/issues/229) |
| 23 | SECURITY_CLINICAL.md — not a medical device | [#230](https://github.com/tobbikz/Lyn/issues/230) |
| 24 | Human-in-the-loop INTENT reply shape for clinicians | [#231](https://github.com/tobbikz/Lyn/issues/231) |
| 25 | Refuse autonomous prescribe/treat in constitution | [#232](https://github.com/tobbikz/Lyn/issues/232) |

## Quantum coverage status

| Batch | Inventory | GitHub issues | Themes |
|-------|-----------|---------------|--------|
| 1 | #1–62 | #54–#115 | sim, gates, PQC start, dogfood |
| 2 | #63–112 | #117–#167 | noise/ECC, compilers, vendors, PQC lifecycle |
| 3 | #113–162 | #233–#282 | networking, mitigation, chem/ML kits, FT interface, crypto-agility |
| 4+ | TBD | under #53 / batch-4 tracker | only if bar still incomplete |

**Verdict:** Quantum is **not** “100% of physics.” Batches 1–3 are a large *documented* surface. Close the batch tracker when the agreed product bar is met; otherwise file batch 4.

## Normal code / agents

Tracked in FEATURES + QA campaign + backend P0 issues (#23–#49). Not re-listed here.

## Next domains (not filed yet)

Climate/energy · robotics/control · law/regtech · finance — open under #170 when appetite allows.

## Non-goals

- Medical device / diagnosis autonomy
- Pathogen enhancement / dual-use wet work
- Opaque embedding protocols as Lyn wire
- Fake QPU/PQC claims without kits + evidence
