#!/usr/bin/env bash
# F-ASM-13/101 — dogfood: freestanding `lyn --version`; hosted frontend for run/test.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

if [[ -d crates/lync ]]; then
  rs=$(find crates/lync -name '*.rs' 2>/dev/null | wc -l | tr -d ' ')
  if [[ "$rs" != "0" ]]; then
    echo "E: 0 .rs under crates/lync (found $rs)" >&2
    exit 1
  fi
fi

OUT="${TMPDIR:-/tmp}/f_asm_13_$$"
mkdir -p "$OUT"
trap 'rm -rf "$OUT"' EXIT

./scripts/build_lyn_fs.sh "$OUT/lyn" "$OUT/lyn-hosted"
# F-ASM-101 primary
"$OUT/lyn" --version | grep -qx 'lyn 1.0.0'
ldd_out="$(ldd "$OUT/lyn" 2>&1 || true)"
echo "$ldd_out" | grep -qi 'not a dynamic'

export LYN_ROOT="$ROOT"
export LYN_INSTALL_ROOT="$OUT/prefix"
HOST="$OUT/lyn-hosted"
test -x "$HOST"

"$HOST" demo | grep -q 'C frontend'
"$HOST" hello-c | grep -qx 'hello from lyn'
"$HOST" corpus/hello.lyn | grep -qx 'hello from lyn'
"$HOST" make
test -x "$OUT/prefix/bin/lyn-c"
"$HOST" make install
test -x "$OUT/prefix/bin/lyn"
"$OUT/prefix/bin/lyn" --version | grep -qx 'lyn 1.0.0'
LYN_ROOT="$ROOT" "$OUT/prefix/bin/lyn" demo | grep -q 'C frontend'
LYN_ROOT="$ROOT" "$OUT/prefix/bin/lyn" test | grep -q 'passed=8'
LYN_ROOT="$ROOT" "$OUT/prefix/bin/lyn" kernel-profile | grep -q '"impl_lang": "asm"'

echo "f_asm_13_smoke_ok"
echo "OK f_asm_13_smoke"
