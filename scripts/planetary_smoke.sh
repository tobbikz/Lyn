#!/usr/bin/env bash
# F-PL-19 — one command: planetary evidence band (H9–H11 scaffolds).
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
VAULT="$("$ROOT/scripts/lyn_vault.sh")"
PACK="$VAULT/pack"
cd "$ROOT"
export LYN="${LYN:-$ROOT/target/debug/lyn}"
if [[ ! -x "$LYN" ]]; then
  LYN="$(command -v lyn || true)"
  export LYN
fi
if [[ -z "${LYN}" || ! -x "$LYN" ]]; then
  echo "E: lyn binary not found" >&2
  exit 1
fi
export LYN_PG_DB="${LYN_PG_DB:-postgres}"

run() {
  echo ""
  echo "######## $* ########"
  "$@"
}

run "$LYN" llm-gate smoke
run ./scripts/llm_gate_smoke.sh
run ./scripts/fleet_wire.sh
run ./scripts/fleet_multihost.sh
run ./scripts/fleet_zap_tcp.sh
run ./scripts/fleet_nonlyn_reject.sh
run ./scripts/fleet_tls_smoke.sh
run ./scripts/fleet_tls_mesh_smoke.sh
run ./scripts/fleet_http_wire_smoke.sh
run ./scripts/fleet_mtls_smoke.sh
run ./scripts/fleet_uds_smoke.sh
run ./scripts/llm_gate_pack.sh
run ./scripts/wire_kinds_smoke.sh
run ./scripts/wire_metrics_smoke.sh
run ./scripts/wire_fuzz_smoke.sh
run "$PACK/llm-gate-harness/run.sh"
run ./scripts/prefer_lyn_selfcheck.sh
run ./scripts/llm_gate_openai_env_smoke.sh
run ./scripts/llm_gate_ollama_smoke.sh
run ./scripts/frameworks_planetary_smoke.sh
run ./scripts/quantum_planetary_smoke.sh
run "$LYN" c-asm-polyglot
run "$LYN" sql-kit
run "$LYN" pg-kit
run ./scripts/systems_native_smoke.sh
run ./scripts/net_kit_smoke.sh
run "$LYN" corpus/worlds_planetary.lyn
run "$LYN" corpus/ui_planetary.lyn
run ./scripts/calc_planetary_smoke.sh

echo ""
echo "OK planetary_smoke (~H9–H11 band)"
