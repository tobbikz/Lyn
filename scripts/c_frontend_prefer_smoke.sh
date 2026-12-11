#!/usr/bin/env bash
# F-ASM-18/23 — C+asm frontend gate. Rust was removed in F-ASM-99, so there is
# no LYN_FORCE_RUST and no fallback: the C frontend IS the frontend.
#   1) every file in $PACK/c_capable_corpus.txt prints its gold first line
#   2) boundary: corpus/label.lyn (label_* builtins) is NOT C-capable yet → rc≠0
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
VAULT="$("$ROOT/scripts/lyn_vault.sh")"
PACK="$VAULT/pack"
CORPUS="$VAULT/corpus"
EX="$VAULT/examples"
cd "$ROOT"
LYN="${LYN:-$(./scripts/resolve_lyn.sh)}"
export LYN_ROOT="$ROOT"

gold_for() {
  case "$1" in
    corpus/hello.lyn)        echo "hello from lyn" ;;
    corpus/wrapping_ok.lyn)  echo "0" ;;
    corpus/control.lyn)      echo "looped" ;;
    corpus/for_range.lyn)    echo "6" ;;
    corpus/match_int.lyn)    echo "one" ;;
    corpus/enum_cmp_dense.lyn) echo "neq" ;;
    examples/arith_mul.lyn)  echo "42" ;;
    examples/print_int.lyn)  echo "42" ;;
    *) echo "" ;;
  esac
}

n=0
while IFS= read -r f; do
  [[ -z "$f" || "$f" == \#* ]] && continue
  want="$(gold_for "$f")"
  [[ -n "$want" ]] || { echo "E: no gold for $f (update c_frontend_prefer_smoke)" >&2; exit 1; }
  got="$("$LYN" "$VAULT/$f" 2>/dev/null | head -1)"
  [[ "$got" == "$want" ]] || { echo "E: $f got '$got' want '$want'" >&2; exit 1; }
  n=$((n+1))
done < "$PACK/c_capable_corpus.txt"
[[ "$n" -ge 8 ]] || { echo "E: only $n corpus files checked" >&2; exit 1; }

# Boundary gate: label.lyn needs label_* builtins the C frontend lacks (F-ASM-25).
# When it starts running, this fails loudly → promote to C-capable + update golds.
if "$LYN" "$CORPUS/label.lyn" >/dev/null 2>&1; then
  echo "E: label.lyn now runs — promote to C-capable (F-ASM-25) and update this gate" >&2
  exit 1
fi

echo "c_frontend_prefer_smoke_ok ($n files)"
echo "OK c_frontend_prefer_smoke"
