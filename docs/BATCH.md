# Batch FEATURES surface (`batch.rs` · `Op::RuntimeBuiltin`)

Live subset shipped as one dispatch table so new builtins need eval+check only (VM via `RuntimeBuiltin`).

| Id | Builtins |
|----|----------|
| F-AG-14 / F-HF-06 | `canon_hash` `canon_eq` `dedup_*` |
| F-HF-16 | `lineage_link` `lineage_parents` `lineage_has` |
| F-NS-09 | `prune_put` `prune_get` `prune_drop` `prune_len` |
| F-PH-01 | `skill_synth` |
| F-PH-07 / F-HF-10 | `dict_set` `dict_get` `dict_has` `dict_len` |
| F-TR-01 | `sign_key` `sign` `sign_verify` |
| F-WD-04 | `macro_register` `macro_activate` `macro_active` `macro_body` |
| F-HF-14 | `tx_begin` `tx_commit` `tx_abort` `tx_depth` |
| F-HF-15 | `total_set` `total_left` `total_clear` `total_tick` |
| F-HF-21 | `gc_touch` `gc_sweep` `gc_len` |
| F-HF-22 | `replay_push` `replay_next` `replay_len` `replay_reset` |
| F-ML-08 | `sample_bernoulli` `sample_uniform` |
| F-XC-10 | `half_set` `half_get` `half_decay` |
| F-XC-11 | `pain_add` `pain_get` `pain_clear` |
| F-XC-16 | `hunt_add` `hunt_get` `hunt_clear` |
| F-XC-19 | `silence_arm` `silence_tick` `silence_left` `silence_active` |
| F-XC-01 | `graft_set` `graft_get` |
| F-XC-02 | `forget_after` `forget_tick` `forget_has` |
| F-XC-03 | `resonate_set` `resonate_get` `resonate_couple` |
| F-XC-04 | `interfere_push` `interfere_resolve` |
| F-XC-05 | `idle_dream` `idle_dream_get` |
| F-XC-06 | `merge_mind` `merge_minds_get` `merge_minds_has` |
| F-XC-07 | `parasite_set` `parasite_trip` |
| F-XC-08 | `future_promise` `future_claim` `future_has` |
| F-XC-09 | `hallucinate_branch` `hallucinate_verify` `hallucinate_ok` |
| F-XC-12 | `time_dilation_set` `time_dilation_get` |
| F-XC-13 | `devil_advocate` `devil_advocate_get` |
| F-XC-14 | `calcify_hit` `calcify_count` `calcify_ready` |
| F-XC-15 | `shape_cast` `shape_of` |
| F-XC-17 | `lens_push` `lens_pop` `lens_current` |
| F-XC-18 | `regret_push` `regret_last` `regret_len` |
| F-XC-20 | `paradox_set` `paradox_collapse` `paradox_has` |
| F-XC-21 | `adrenaline_set` `adrenaline_get` |
| F-XC-22 | `fractal_set` `fractal_get` |
| F-XC-23 | `attention_fast` `attention_fast_get` |
| F-XC-24 | `reflex_arm` `reflex_fire` `reflex_clear` |
| F-XC-25 | `scar_share` |
| F-XC-26 | `dream_wall` `dream_ok` |
| F-XC-27 | `dissent_push` `dissent_quorum` |
| F-XC-28 | `metabolic_set` `metabolic_get` |
| F-HF-12 | `interrupt_push` `interrupt_pop` |
| F-HF-13 | `proptest_seed` `proptest_count` |
| F-HF-17 | `schema_put` `schema_get` `schema_has` |
| F-HF-18 | `locality_set` `locality_get` |
| F-PH-11 | `stream_push` `stream_take` `stream_len` |
| F-NS-07 | `latent_put` `latent_get` `latent_has` |

Corpus: `corpus/batch_wave.lyn`, `corpus/batch_wave2.lyn`. Module: `batch_xc.rs` for wave-2.

## Effect contract (#466)

XC mutators write hidden global kernel state (the thread-local `batch_xc`
world: graft, forget, resonance, dissent, …). Every state-mutating name
requires the `xc` effect — `batch_xc::is_mutator` derives the list from
`dispatch` (every arm that writes a thread-local static). A pure `>U`
function calling any mutator fails check with **E301**; declare it dense:
`f main()>U/io,xc{…}` (alias `! io, xc`). Pure getters (`*_get`, `*_len`,
`*_has`, …) need no effect. Corpus regression: `corpus/effect_xc_required.lyn`
(expect-fail E301) and `corpus/batch_wave2.lyn` (declares `/xc`).
