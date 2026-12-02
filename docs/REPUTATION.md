# Reputation / calibration (F-TR-02 · F-HF-11)

Per-domain hit rate + mean confidence.

| Builtin | Sketch |
|---------|--------|
| `rep_record(domain, ok, conf)` | update stats |
| `rep_score(domain)` | hits/(hits+miss) |
| `rep_calibration(domain)` | mean conf |
| `rep_has` / `rep_len` | query |

Corpus: `corpus/reputation.lyn`.
