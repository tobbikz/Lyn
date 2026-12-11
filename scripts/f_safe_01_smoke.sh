#!/usr/bin/env bash
# F-SAFE-01 — freestanding --safe-check rejects mut / allows clean print subset.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
VAULT="$("$ROOT/scripts/lyn_vault.sh")"
suf="$("$ROOT/scripts/lyn_arch.sh")"
test -f "runtime/asm/lyn_fs_${suf}.S"

OUT="${TMPDIR:-/tmp}/f_safe_01_$$"
mkdir -p "$OUT"
trap 'rm -rf "$OUT"' EXIT

./scripts/build_lyn_fs.sh "$OUT/lyn" "$OUT/lyn-hosted" >/dev/null

"$OUT/lyn" --safe-check "$VAULT/corpus/f_safe_01_ok.lyn" | grep -qx 'safe-check ok'
"$OUT/lyn" --safe-check "$VAULT/examples/hello.lyn" | grep -qx 'safe-check ok'

set +e
"$OUT/lyn" --safe-check "$VAULT/corpus/f_safe_01_bad.lyn" >"$OUT/bad.txt" 2>&1
ec=$?
set -e
[[ "$ec" -ne 0 ]]
grep -q E311 "$OUT/bad.txt"

set +e
"$OUT/lyn" "$VAULT/corpus/f_safe_01_bad.lyn" >"$OUT/bad2.txt" 2>&1
ec2=$?
set -e
[[ "$ec2" -ne 0 ]]
grep -q E311 "$OUT/bad2.txt"

echo "f_safe_01_smoke_ok"
echo "OK f_safe_01_smoke"
