#!/usr/bin/env bash
# F-ASM-102 — freestanding open/read/write runs mini print("…") .lyn (no libc).
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
suf="$("$ROOT/scripts/lyn_arch.sh")"
test -f "runtime/asm/lyn_fs_${suf}.S"

OUT="${TMPDIR:-/tmp}/f_asm_102_$$"
mkdir -p "$OUT"
trap 'rm -rf "$OUT"' EXIT

./scripts/build_lyn_fs.sh "$OUT/lyn" "$OUT/lyn-hosted" >/dev/null
ldd_out="$(ldd "$OUT/lyn" 2>&1 || true)"
echo "$ldd_out" | grep -qi 'not a dynamic'

"$OUT/lyn" --version | grep -qx 'lyn 1.0.0'
"$OUT/lyn" examples/hello.lyn | grep -qx 'hello from lyn'
"$OUT/lyn" corpus/hello.lyn | grep -qx 'hello from lyn'

# missing print → fail
printf 'm x\nf main()>U/io{}\n' >"$OUT/noprint.lyn"
set +e
"$OUT/lyn" "$OUT/noprint.lyn" >"$OUT/np.txt" 2>&1
ec=$?
set -e
[[ "$ec" -ne 0 ]]
grep -q 'print' "$OUT/np.txt"

echo "f_asm_102_smoke_ok"
echo "OK f_asm_102_smoke"
