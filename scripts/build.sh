#!/usr/bin/env bash
# Build `lyn` from this checkout alone (Linux x86_64). Needs: bash, cc, binutils.
# Usage: scripts/build.sh [OUT]          default OUT: target/debug/lyn
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
OUT="${1:-$ROOT/target/debug/lyn}"
CC="${CC:-cc}"
[[ "$(uname -s)-$(uname -m)" == Linux-x86_64 ]] || { echo "E: build.sh supports Linux x86_64 only" >&2; exit 2; }
command -v "$CC" >/dev/null || { echo "E: no C compiler ($CC) for assembling/linking" >&2; exit 2; }
OBJ="$(mktemp -d)"; trap 'rm -rf "$OBJ"' EXIT
mkdir -p "$(dirname "$OUT")"

# `.base64` needs binutils >= 2.43: expand it to .byte so older assemblers work.
expand_b64() {
  if ! grep -q '^[[:space:]]*\.base64' "$1"; then cat "$1"; return; fi
  local line re='^[[:space:]]*\.base64[[:space:]]+"([^"]*)"'
  while IFS= read -r line || [[ -n "$line" ]]; do
    if [[ "$line" =~ $re ]]; then
      printf '\t.byte %s\n' "$(printf '%s' "${BASH_REMATCH[1]}" | base64 -d | od -An -v -tu1 | tr -s ' \n' ',' | sed 's/^,//;s/,$//')"
    else printf '%s\n' "$line"; fi
  done < "$1"
}

SRC=(front/x86_64/fe front/x86_64/fe_surface front/x86_64/prune front/x86_64/image)
for m in agent crypt debug ffi gc grep json kits native png pq prof qa raster quantum scan sort spine text tui unpack vm2; do SRC+=("host/x86_64/$m"); done
for k in cmp i64_add i64_mul i64_sub ovf; do SRC+=("kernel/x86_64/$k"); done
objs=()
for s in "${SRC[@]}"; do
  o="$OBJ/${s//\//_}"
  expand_b64 "$ROOT/src/$s.S" > "$o.S"
  "$CC" -c -o "$o.o" "$o.S"
  objs+=("$o.o")
done
"$CC" -no-pie -rdynamic -o "$OUT" "${objs[@]}" -ldl -lpthread
rm -rf "$OUT.images"; "$OUT" --images; echo "built $OUT ($("$OUT" --version))"
