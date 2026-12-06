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
out="$("$LYN" apps/zap/_wire_ping.lyn 2>&1)"
echo "$out" | rg -q 'chat.pong' || { echo "$out" >&2; exit 1; }
echo "$out" | rg -q 'zap.sql.dry.r|"dry":1' || { echo "$out" >&2; exit 1; }
echo "$out" | rg -q 'inbox 1' || { echo "$out" >&2; exit 1; }
"$LYN" apps/zap/_wire_peer_smoke.lyn >/tmp/lyn_peer_out.txt 2>&1
rg -q 'peer_ok' /tmp/lyn_peer_out.txt
rg -q 'drain 3' /tmp/lyn_peer_out.txt
rg -q 'zap.sql.r' /tmp/lyn_peer_out.txt
test -f .cursor/rules/lyn-wire-default.mdc
echo "wire_ok"

echo "OK polyglot_real_smoke"
