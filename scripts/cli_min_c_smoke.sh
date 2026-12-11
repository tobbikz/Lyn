#!/usr/bin/env bash
# F-ASM-08/12/13 — pure C CLI: version + hello + make install (no crates/lync).
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

OUT="${TMPDIR:-/tmp}/lyn_cli_min_$$"
mkdir -p "$OUT"
trap 'rm -rf "$OUT"' EXIT

cc -O2 -std=c11 runtime/lyn_cli_min.c -o "$OUT/lyn_cli_min"
"$OUT/lyn_cli_min" --version | grep -qx 'lyn 1.0.0'
LYN_ROOT="$ROOT" "$OUT/lyn_cli_min" hello-c >"$OUT/a.txt"
grep -qx 'hello from lyn' "$OUT/a.txt"
LYN_ROOT="$ROOT" "$OUT/lyn_cli_min" examples/hello.lyn >"$OUT/b.txt"
grep -qx 'hello from lyn' "$OUT/b.txt"
LYN_ROOT="$ROOT" "$OUT/lyn_cli_min" corpus/hello.lyn >"$OUT/c.txt"
grep -qx 'hello from lyn' "$OUT/c.txt"
diff -u "$OUT/a.txt" "$OUT/b.txt"
diff -u "$OUT/b.txt" "$OUT/c.txt"

# F-ASM-13: make / make install without cargo
export LYN_INSTALL_ROOT="$OUT/prefix"
LYN_ROOT="$ROOT" "$OUT/lyn_cli_min" make
test -x "$OUT/prefix/bin/lyn-c"
"$OUT/prefix/bin/lyn-c" --version | grep -qx 'lyn 1.0.0'
LYN_ROOT="$ROOT" "$OUT/lyn_cli_min" make install
test -f "$OUT/prefix/share/lyn/examples/show_demo/main.lyn"
LYN_ROOT="$ROOT" "$OUT/prefix/bin/lyn-c" corpus/hello.lyn | grep -qx 'hello from lyn'
LYN_ROOT="$ROOT" "$OUT/prefix/bin/lyn-c" examples/arith_mul.lyn | grep -qx '42'
# Fixed golds (no Rust lyn) — F-ASM-13 dogfood without crates/lync
LYN_ROOT="$ROOT" "$OUT/prefix/bin/lyn-c" corpus/wrapping_ok.lyn >"$OUT/wrap.txt"
printf '%s\n' '0' '-9223372036854775808' '-9223372036854775808' >"$OUT/wrap_gold.txt"
diff -u "$OUT/wrap_gold.txt" "$OUT/wrap.txt"
LYN_ROOT="$ROOT" "$OUT/prefix/bin/lyn-c" corpus/control.lyn | grep -qx 'looped'
LYN_ROOT="$ROOT" "$OUT/prefix/bin/lyn-c" corpus/for_range.lyn >"$OUT/fr.txt"
printf '%s\n' '6' '10' '20' >"$OUT/fr_gold.txt"
diff -u "$OUT/fr_gold.txt" "$OUT/fr.txt"
# F-ASM-13: primary `lyn` install is C
test -x "$OUT/prefix/bin/lyn"
"$OUT/prefix/bin/lyn" --version | grep -qx 'lyn 1.0.0'
LYN_ROOT="$ROOT" "$OUT/prefix/bin/lyn" test | grep -q 'failed=0'
LYN_ROOT="$ROOT" "$OUT/prefix/bin/lyn" kernel-profile | grep -q '"impl_lang": "asm"'
LYN_ROOT="$ROOT" "$OUT/prefix/bin/lyn-c" corpus/match_int.lyn | grep -qx 'one'
LYN_ROOT="$ROOT" "$OUT/prefix/bin/lyn-c" demo | grep -q 'C frontend'
LYN_ROOT="$ROOT" "$OUT/prefix/bin/lyn-c" corpus/enum_cmp_dense.lyn >"$OUT/en.txt"
grep -qx neq "$OUT/en.txt"
grep -qx geq "$OUT/en.txt"

echo "cli_min_c_smoke_ok"
echo "OK cli_min_c_smoke"
