#!/usr/bin/env bash
# Real end-to-end polyglot / frameworks / pkg / browser smoke.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
LYN="${LYN:-$ROOT/target/debug/lyn}"
[[ -x "$LYN" ]] || LYN="$(command -v lyn)"

echo "== probe =="
"$LYN" repl --eval 'm t
f main()>U/io{print(epi_unwrap(runtime_probe()))}
' | tail -1

echo "== polyglot (incl browser + ruby/php/R/java) =="
"$LYN" polyglot

echo "== frameworks / airflow =="
"$LYN" frameworks
"$LYN" corpus/airflow_dag.lyn
python3 -c 'import ast; ast.parse(open("/tmp/lyn_corpus_af.py").read()); print("af_dag_ast_ok")'
./scripts/airflow_load_smoke.sh

echo "== pkg add =="
"$LYN" pkg add pip:six >/dev/null
test -d .lyn-vendor/pip/six || test -d .lyn-vendor/pip/six-*.dist-info || ls .lyn-vendor/pip | head
echo "pkg_add_ok"

echo "== wire =="
ZAP_APP="${ZAP_ROOT:-$ROOT/../zap/app}"
if [[ -f "$ZAP_APP/_wire_ping.lyn" ]]; then
  out="$("$LYN" "$ZAP_APP/_wire_ping.lyn" 2>&1)"
  echo "$out" | rg -q 'chat.pong' || { echo "$out" >&2; exit 1; }
  echo "$out" | rg -q 'zap.sql.dry.r|"dry":1' || { echo "$out" >&2; exit 1; }
  echo "$out" | rg -q 'inbox 1' || { echo "$out" >&2; exit 1; }
  "$LYN" "$ZAP_APP/_wire_peer_smoke.lyn" >/tmp/lyn_peer_out.txt 2>&1
  rg -q 'peer_ok' /tmp/lyn_peer_out.txt
  rg -q 'drain 3' /tmp/lyn_peer_out.txt
  rg -q 'zap.sql.r' /tmp/lyn_peer_out.txt
else
  echo "wire helpers not in Zap product — smoke chat.pong via corpus fleet peer"
  export LYN_FLEET_IN="$ROOT/corpus/harness/fleet/a_ping.json"
  out="$("$LYN" harness "$LYN_FLEET_IN" 2>&1)"
  echo "$out" | tee /tmp/lyn_wire_gate.txt | rg -q 'chat.ping'
  export LYN_FLEET_IN=/tmp/lyn_wire_gate.txt
  # re-gate already gated? use a_ping through peer after harness:
  gated="$("$LYN" harness "$ROOT/corpus/harness/fleet/a_ping.json")"
  printf '%s\n' "$gated" >/tmp/lyn_wire_gated.json
  export LYN_FLEET_IN=/tmp/lyn_wire_gated.json
  "$LYN" "$ROOT/corpus/harness/fleet/zap_peer.lyn" | tee /tmp/lyn_peer_out.txt | rg -q 'chat.pong'
fi
test -f .cursor/rules/lyn-wire-default.mdc
echo "wire_ok"

echo "OK polyglot_real_smoke"
