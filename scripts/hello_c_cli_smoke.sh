#!/usr/bin/env bash
# F-ASM-07 — lyn hello-c (C frontend) stdout ≡ lyn examples/hello.lyn
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
if [[ -z "${LYN:-}" ]]; then
  if [[ -x "$ROOT/target/debug/lyn" ]]; then
    LYN="$ROOT/target/debug/lyn"
  else
    LYN="$(command -v lyn 2>/dev/null || true)"
  fi
fi
[[ -x "${LYN:-}" ]] || { echo "E: lyn missing" >&2; exit 1; }

OUT="${TMPDIR:-/tmp}/lyn_hello_c_cli_$$"
mkdir -p "$OUT"
trap 'rm -rf "$OUT"' EXIT

"$LYN" hello-c >"$OUT/c.txt"
"$LYN" examples/hello.lyn >"$OUT/r.txt"
diff -u "$OUT/c.txt" "$OUT/r.txt"
grep -qx 'hello from lyn' "$OUT/c.txt"

echo "hello_c_cli_smoke_ok"
echo "OK hello_c_cli_smoke"
