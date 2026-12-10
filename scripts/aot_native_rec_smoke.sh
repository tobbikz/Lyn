#!/usr/bin/env bash
# F-LANG-01 — AOT recursion parity smoke (native_rec.lyn).
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
# Prefer in-tree binary for this honesty smoke (PATH lyn may be older).
if [[ -z "${LYN:-}" ]]; then
  if [[ -x "$ROOT/target/debug/lyn" ]]; then
    LYN="$ROOT/target/debug/lyn"
  else
    LYN="$(command -v lyn 2>/dev/null || true)"
  fi
fi
[[ -x "${LYN:-}" ]] || { echo "E: lyn binary missing (build or set LYN=)" >&2; exit 1; }
SRC=corpus/native_rec.lyn
OUT="${TMPDIR:-/tmp}/lyn_aot_native_rec_$$"

native=$("$LYN" --native "$SRC" 2>/dev/null)
"$LYN" --build "$OUT" "$SRC" >/dev/null
set +e
aot=$("$OUT" 2>/dev/null)
rc=$?
set -e
rm -f "$OUT"
test "$rc" -eq 0
test "$native" = "$aot"
echo "aot_native_rec_smoke_ok"
echo "OK aot_native_rec_smoke"
