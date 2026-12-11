#!/usr/bin/env bash
# F-PL-28 CI band — no Docker / Firefox / Ollama / Postgres required.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
VAULT="$("$ROOT/scripts/lyn_vault.sh")"
PACK="$VAULT/pack"
cd "$ROOT"
export LYN="${LYN:-$ROOT/target/debug/lyn}"
[[ -x "$LYN" ]] || { echo "E: build lyn first" >&2; exit 1; }

run() { echo "######## $* ########"; "$@"; }

run "$LYN" llm-gate smoke
run ./scripts/llm_gate_smoke.sh
run ./scripts/llm_gate_pack.sh
run ./scripts/wire_kinds_smoke.sh
run ./scripts/wire_turn.sh
run ./scripts/fleet_wire.sh
run ./scripts/fleet_multihost.sh
run ./scripts/fleet_nonlyn_reject.sh
run ./scripts/fleet_tls_smoke.sh
run ./scripts/fleet_tls_mesh_smoke.sh
run ./scripts/fleet_http_wire_smoke.sh
run ./scripts/fleet_mtls_smoke.sh
run ./scripts/fleet_uds_smoke.sh
run ./scripts/wire_metrics_smoke.sh
run ./scripts/wire_fuzz_smoke.sh
run "$PACK/llm-gate-harness/run.sh"
run ./scripts/prefer_lyn_selfcheck.sh
run ./scripts/llm_gate_openai_env_smoke.sh
run "$LYN" c-asm-polyglot
run "$LYN" sql-kit
run ./scripts/systems_native_smoke.sh
run "$LYN" corpus/worlds_planetary.lyn
run ./scripts/calc_planetary_smoke.sh
run ./scripts/frameworks_planetary_smoke.sh
run ./scripts/quantum_planetary_smoke.sh

echo "OK planetary_lite_smoke"
