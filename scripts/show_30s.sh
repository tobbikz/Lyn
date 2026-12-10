#!/usr/bin/env bash
# F-PUB-01 — 30s public demo: E301 · TAINTED · E540 · hello · version.
# Paste-friendly for Reddit / Show HN. Not a marketing claim beyond measured gates.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
if [[ -z "${LYN:-}" ]]; then
  if [[ -x "$ROOT/target/debug/lyn" ]]; then
    LYN="$ROOT/target/debug/lyn"
  elif [[ -x "$ROOT/target/release/lyn" ]]; then
    LYN="$ROOT/target/release/lyn"
  else
    LYN="$(command -v lyn 2>/dev/null || true)"
  fi
fi
[[ -x "${LYN:-}" ]] || { echo "E: lyn missing — cargo build -p lync --bin lyn" >&2; exit 1; }

echo "== lyn --version =="
ver=$("$LYN" --version)
echo "$ver"
echo "$ver" | grep -qE '^lyn [0-9]+\.[0-9]+\.[0-9]+$'

echo "== hello =="
"$LYN" examples/hello.lyn | grep -q 'hello'

echo "== E301 illegal effect (io-only + fs builtin) =="
set +e
out=$("$LYN" --diagnose corpus/effect_fs_required.lyn 2>&1)
rc=$?
set -e
test "$rc" -ne 0
echo "$out" | grep -q E301
echo "E301_ok"

echo "== TAINTED / verify_gate =="
"$LYN" --run corpus/epistemic.lyn >/dev/null
"$LYN" --run corpus/boundary.lyn >/dev/null
echo "TAINTED_ok"

echo "== E540 prose is not wire =="
set +e
herr=$("$LYN" harness corpus/harness/inbox_markdown.txt 2>&1)
hrc=$?
set -e
test "$hrc" -ne 0
echo "$herr" | grep -q E540
echo "E540_ok"

echo "show_30s_ok"
echo "OK show_30s"
