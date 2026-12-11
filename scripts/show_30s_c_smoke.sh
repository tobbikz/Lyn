#!/usr/bin/env bash
# F-ASM-99 — C dogfood slice of show_30s (version · hello · E301) without Rust.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
LYN="${LYN:-$(./scripts/resolve_lyn.sh)}"
export LYN_ROOT="$ROOT"

"$LYN" --version | grep -qE '^lyn [0-9]+\.[0-9]+\.[0-9]+$'
"$LYN" examples/hello.lyn | grep -q 'hello'
set +e
out=$("$LYN" --diagnose corpus/effect_fs_required.lyn 2>&1)
rc=$?
set -e
test "$rc" -ne 0
echo "$out" | grep -q E301
echo "show_30s_c_smoke_ok"
echo "OK show_30s_c_smoke"
