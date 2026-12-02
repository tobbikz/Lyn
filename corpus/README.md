# Corpus AI

Programs for **machine authors**: IR envelope round-trips, diagnose regressions, eval≡vm≡native.

Policy: [AI_FIRST_100.md](../docs/AI_FIRST_100.md) · [DESIGN_STROUSTRUP.md](../docs/DESIGN_STROUSTRUP.md)

| File | Cluster |
|------|---------|
| `hello.lyn` | smoke + io |
| `control.lyn` | while / if |
| `data.lyn` | record + list |
| `effects.lyn` | pure vs `! io` |
| `for_range.lyn` | `for` / `range` |
| `closures.lyn` | closures + capture |
| `try_result.lyn` | `Result` + `?` |
| `enum_methods.lyn` | enum + methods/`Self` |
| `option_result.lyn` | Option/Result + record match |
| `generics_id.lyn` | generics fn/record |
| `stdlib_wave2.lyn` | Map / list / json |
| `match_int.lyn` | match ints |
| `quantum.lyn` | optional quantum |
| `fs_smoke.lyn` | `! fs` kit |
| `async_smoke.lyn` | `! async` kit |
| `stats_ml_stub.lyn` | `! stats` / `! ml` discovery stubs |
| `contracts.lyn` | `@pre` / `@post` / `@fuel` (F-AG-04) |
| `tensors.lyn` | `Ten[T]` / `Ten[T;dims]` / dtypes (F-ML-01/02) |
| `autodiff.lyn` | `jvp` / `grad` scalar duals (F-ML-03) |
| `epistemic.lyn` | Verified/Inferred/Tainted (F-HF-01) |
| `intent.lyn` | Intent schema + wire (F-AG-07) |
| `intent_auction.lyn` | intent_offer / intent_route (F-PH-06) |
| `handshake.lyn` | Handshake + negotiate (F-AG-08) |
| `provenance.lyn` | Provenance stamps (F-AG-09) |
| `quota.lyn` | Hard quota / recursion limit (F-AG-10) |
| `sandbox.lyn` | Sandbox grants / enter (F-AG-11) |
| `merge_world.lyn` | MERGE winner stash (F-WD-02) |
| `fuse.lyn` | fuse answers / intents (F-NS-06) |
| `clock.lyn` | Lamport clock (F-PH-03) |
| `introspect.lyn` | introspect snapshot (F-NS-08) |
| `lod.lyn` | LOD 0/1/2 (F-PH-08) |
| `skill.lyn` | skill registry (F-PH-02) |
| `scar.lyn` | negative path scars (F-WD-03) |
| `constitution.lyn` | constitution seal (F-TR-03) |
| `resource.lyn` | compute + entropy (F-PH-05/F-HF-19) |
| `stagnation.lyn` | stagnation loop detect (F-PH-10) |
| `checkpoint.lyn` | checkpoint / rewind (F-AG-12) |
| `label.lyn` | info-flow labels (F-HF-23) |
| `audit_log.lyn` | audit hash chain (F-TR-04) |
| `cap_block.lyn` | cap allow-list block (F-NS-10) |
| `state.lyn` | state history rewind (F-PH-04) |
| `reputation.lyn` | reputation scores (F-TR-02) |
| `degrade.lyn` | degrade re-route (F-WD-05) |
| `boundary.lyn` | foreign/boundary (F-HF-25) |
| `intent_latency.lyn` | latency intent route (F-TR-05) |
| `task_contract.lyn` | TaskContract + run_task (F-NS-05) |
| `mem.lyn` | Mem[T] / @mem:hash (F-NS-01) |
| `fork_world.lyn` | fork/commit/abort CoW (F-WD-01) |

```bash
# F-TL-03 — preferred agent surface
lyn test corpus --parity
# or: cargo run -p lync --bin lyn -- test corpus --parity

cargo test -p lyn --test agent_contract
./scripts/lyn-eval.sh
```
