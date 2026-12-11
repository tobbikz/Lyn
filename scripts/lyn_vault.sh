#!/usr/bin/env bash
# Resolve Lyn Obsidian vault root (docs/corpus/examples SSOT).
# Override: export LYN_VAULT=/path/to/Lyn-vault
if [[ -n "${LYN_VAULT:-}" && -d "$LYN_VAULT" ]]; then
  printf '%s\n' "$LYN_VAULT"
  exit 0
fi
for cand in \
  "${HOME}/Projects/Lyn-vault" \
  "$(cd "$(dirname "$0")/../.." && pwd)/Lyn-vault" \
  "$(cd "$(dirname "$0")/.." && pwd)/../Lyn-vault"
do
  if [[ -d "$cand/corpus" || -d "$cand/docs" ]]; then
    printf '%s\n' "$(cd "$cand" && pwd)"
    exit 0
  fi
done
echo "E: Lyn-vault not found (set LYN_VAULT)" >&2
exit 1
