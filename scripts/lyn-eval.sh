#!/usr/bin/env bash
# Lyn industrial harness (Brain harness-eval analogue).
# Exit 0 only when industrial_pct == 100.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

pass=0
fail=0
pillars=()

ok() { pillars+=("{\"$1\": true}"); pass=$((pass + 1)); echo "PASS  $1"; }
ko() { pillars+=("{\"$1\": false}"); fail=$((fail + 1)); echo "FAIL  $1 — $2"; }

echo "== Lyn industrial eval =="

# I1 — harness tests
if cargo test -p lyn --test agent_contract --test format_lsp --quiet 2>/dev/null; then
  ok I1_harness_tests
else
  ko I1_harness_tests "cargo test agent_contract/format_lsp failed"
fi

# I1b — every corpus file checks
corpus_ok=1
shopt -s nullglob
for f in corpus/*.lyn; do
  if ! cargo run -p lync --bin lync --quiet -- --check "$f" >/dev/null 2>&1; then
    echo "  corpus check failed: $f"
    corpus_ok=0
  fi
done
if [[ $corpus_ok -eq 1 ]]; then
  ok I1_corpus_check
else
  ko I1_corpus_check "one or more corpus/*.lyn failed --check"
fi

# I2 — parity covered by agent_contract (native core + eval/vm all)
if cargo test -p lyn --test agent_contract corpus_eval_vm_parity --quiet 2>/dev/null \
  && cargo test -p lyn --test agent_contract corpus_native_parity_core --quiet 2>/dev/null; then
  ok I2_parity_matrix
else
  ko I2_parity_matrix "parity tests failed"
fi

# I3 — errors doc + diagnose goldens
if [[ -f docs/ERRORS.md ]] && cargo test -p lyn --test agent_contract diagnose_ --quiet 2>/dev/null; then
  ok I3_error_catalog
else
  ko I3_error_catalog "missing docs/ERRORS.md or diagnose_* tests"
fi

# I4 — ADR IR + format regression tests
if [[ -f docs/adr/0001-ir-schema.md ]] && [[ -f docs/adr/0002-parity-policy.md ]] \
  && cargo test -p lyn --test agent_contract ir_round_trip_ --quiet 2>/dev/null; then
  ok I4_ir_compat
else
  ko I4_ir_compat "missing ADR 0001/0002 or ir_round_trip_* tests"
fi

# I5 — host kits doc + kit smokes
if [[ -f docs/HOST_KITS.md ]] \
  && cargo test -p lyn --test agent_contract tui_kit_surface_smoke_not_zap --quiet 2>/dev/null \
  && [[ -f corpus/fs_smoke.lyn ]] && [[ -f corpus/async_smoke.lyn ]]; then
  ok I5_host_kits
else
  ko I5_host_kits "HOST_KITS / tui smoke / corpus fs_smoke+async_smoke"
fi

# I6 — craft absorption documented in INDUSTRIAL_100
if grep -q 'harness-eval' docs/INDUSTRIAL_100.md && grep -q 'agent-correction-tree' docs/INDUSTRIAL_100.md; then
  ok I6_craft_absorption
else
  ko I6_craft_absorption "INDUSTRIAL_100 missing craft mapping"
fi

# I7 — spec clusters present in corpus
need=(hello control data for_range closures try_result enum_methods option_result generics_id stdlib_wave2 match_int)
miss=0
for n in "${need[@]}"; do
  [[ -f "corpus/${n}.lyn" ]] || { echo "  missing corpus/${n}.lyn"; miss=1; }
done
if [[ $miss -eq 0 ]]; then
  ok I7_spec_corpus
else
  ko I7_spec_corpus "spec feature cluster missing from corpus/"
fi

total=$((pass + fail))
if [[ $total -eq 0 ]]; then
  pct=0
else
  pct=$((pass * 100 / total))
fi

echo
echo "{\"industrial_pct\": $pct, \"pass\": $pass, \"fail\": $fail, \"pillars\": $pass}"
echo "industrial_pct: $pct"

if [[ $pct -eq 100 ]]; then
  echo "INDUSTRIAL_100: CLOSED"
  exit 0
fi
echo "INDUSTRIAL_100: OPEN (Zap blocked)"
exit 1
