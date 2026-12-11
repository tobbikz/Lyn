#!/usr/bin/env bash
# F-ASM-00 — regenerate Rust/C LOC inventory for asm migration map.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

echo "asm_migration_inventory $(date -Iseconds 2>/dev/null || date)"
echo
echo "== crates (*.rs LOC / file count) =="
for d in crates/*/; do
  name=$(basename "$d")
  files=$(find "$d" -name '*.rs' | wc -l)
  loc=$(find "$d" -name '*.rs' -print0 | xargs -0 cat 2>/dev/null | wc -l)
  note=""
  if [[ "$name" == "lyn-tui" ]]; then
    note="  [kit — out of F-ASM-99]"
  elif [[ "$name" == "lyn" ]]; then
    note="  [F-ASM-99 gate → 0]"
  fi
  printf '%7d lines  %4d files  %s%s\n' "$loc" "$files" "$name" "$note"
done | sort -n
lyn_rs=0
lyn_loc=0
if [[ -d crates/lyn ]]; then
  lyn_rs=$(find crates/lyn -name '*.rs' 2>/dev/null | wc -l | tr -d ' ')
  lyn_loc=$(find crates/lyn -name '*.rs' -print0 2>/dev/null | xargs -0 -r cat 2>/dev/null | wc -l | tr -d ' ')
fi
# B0 = crates/lyn at start of F-ASM-99 peel wave (2026-12-11 inventory): 41497 LOC / 117 files.
# lyn-tui excluded. Gate = 0 LOC under crates/lyn.
B0_LOC=41497
B0_FILES=117
pct_left=100
pct_done=0
if [[ "$B0_LOC" -gt 0 && "$lyn_loc" =~ ^[0-9]+$ ]]; then
  pct_left=$(( lyn_loc * 100 / B0_LOC ))
  pct_done=$(( 100 - pct_left ))
fi
echo
echo "== F-ASM-99 gate (crates/lyn only; lyn-tui excluded) =="
echo "crates/lyn .rs files: $lyn_rs / $B0_FILES   (want 0)"
echo "crates/lyn .rs LOC:   $lyn_loc / $B0_LOC"
echo "migrated (LOC):       ${pct_done}%"
echo "remaining (LOC):      ${pct_left}%   ← falta esto"
if [[ "$lyn_rs" -eq 0 && "$lyn_loc" -eq 0 ]]; then
  echo "gate: CLOSED (crates/lyn absent or 0 .rs)"
fi
echo
echo "== runtime (C) =="
if [[ -d runtime ]]; then
  find runtime -type f \( -name '*.c' -o -name '*.h' -o -name '*.S' -o -name '*.s' -o -name '*.asm' \) \
    -print0 | xargs -0 wc -l 2>/dev/null | sort -n
fi
echo
echo "== top lyn/src modules by LOC (top 25) =="
if [[ -d crates/lyn/src ]]; then
  find crates/lyn/src -maxdepth 1 -name '*.rs' -print0 | xargs -0 -r wc -l 2>/dev/null | sort -n | tail -25
else
  echo "(crates/lyn removed — F-ASM-99)"
fi
echo
echo "== hand asm in-tree (excl. target / vendor) =="
find . \( -path ./target -o -path './.lyn-vendor' -o -path './.git' \) -prune -o \
  \( -name '*.S' -o -name '*.s' -o -name '*.asm' \) -print 2>/dev/null | head -20 || true
echo
echo "OK asm_migration_inventory"
echo "SSOT: docs/ASM_MIGRATION.md"
