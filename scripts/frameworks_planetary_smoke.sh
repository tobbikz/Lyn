#!/usr/bin/env bash
# F-PL-27 — H11 frameworks domain: Airflow/React/Django emit via lyn frameworks.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
LYN="${LYN:-$ROOT/target/debug/lyn}"
if [[ ! -x "$LYN" ]]; then
  LYN="$(command -v lyn || true)"
fi
out=$("$LYN" frameworks)
echo "$out" | grep -qi 'frameworks ok\|airflow\|react\|django'
echo "OK frameworks_planetary_smoke"
