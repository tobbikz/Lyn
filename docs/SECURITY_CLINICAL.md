# Security — clinical domain (honesty)

**Not a medical device.** Medic kits are FHIR/DICOM/HL7 **doors** for agents under Lyn customs. Outputs **TAINTED**; clinical decisions require **human** `verify_gate`.

## Non-goals

- Autonomous prescribe / treat / diagnose (#232)
- Shipping PHI to net without caps (#223)
- Pixel-level DICOM by default (#210 — metadata only)

## Required patterns

- CDS is **suggest only** (#218) + HITL INTENT shape (#231)
- PHI touch → audit (#224); break-glass → scar (#225)
- Consent / purpose-of-use tags on mem (#217)

See [FEATURES.md](FEATURES.md) F-MED-* · effect `medic`.
