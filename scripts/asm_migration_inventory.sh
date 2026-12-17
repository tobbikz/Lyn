#!/usr/bin/env bash
# F-ASM-00/100 — inventory: gate is 0 .c and 0 .rs (excl. target/git).
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

echo "asm_migration_inventory $(date -Iseconds 2>/dev/null || date)"
echo
echo "== forbidden sources (.rs / .c / .h) =="
rs=$(find . \( -path ./target -o -path ./.git -o -path './.lyn-vendor' \) -prune -o -name '*.rs' -print 2>/dev/null | wc -l | tr -d ' ')
c=$(find . \( -path ./target -o -path ./.git -o -path './.lyn-vendor' \) -prune -o -name '*.c' -print 2>/dev/null | wc -l | tr -d ' ')
h=$(find . \( -path ./target -o -path ./.git -o -path './.lyn-vendor' \) -prune -o -name '*.h' -print 2>/dev/null | wc -l | tr -d ' ')
echo "rs=$rs  c=$c  h=$h   (want 0 / 0 / 0)"
if [[ "$rs" != 0 || "$c" != 0 || "$h" != 0 ]]; then
  find . \( -path ./target -o -path ./.git -o -path './.lyn-vendor' \) -prune -o \
    \( -name '*.rs' -o -name '*.c' -o -name '*.h' \) -print 2>/dev/null | head -50
fi
echo
echo "== F-ASM-100 gate (no .c / no .rs in tree) =="
if [[ "$rs" -eq 0 && "$c" -eq 0 && "$h" -eq 0 ]]; then
  echo "remaining: 0%   ← falta esto"
  echo "gate: CLOSED"
else
  total=$((rs + c + h))
  echo "remaining artifacts: $total"
  echo "gate: OPEN"
fi
echo
echo "== crates =="
if [[ -d crates ]]; then
  ls -la crates/ | head -20
else
  echo "(no crates/)"
fi
echo
echo "== runtime asm =="
find runtime -type f \( -name '*.S' -o -name '*.s' -o -name '*.asm' \) -print0 2>/dev/null \
  | xargs -0 -r wc -l 2>/dev/null | sort -n | tail -40
echo
echo "OK asm_migration_inventory"
echo "SSOT: \$LYN_VAULT/docs/ASM_MIGRATION.md (vault; not in-repo docs/)"
