#!/usr/bin/env bash
# F-PL-39 — Prefer Lyn self-check: binary + pack + rule files present; gate rejects prose.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
VAULT="$("$ROOT/scripts/lyn_vault.sh")"
PACK="$VAULT/pack"
cd "$ROOT"
# Prefer the installed `lyn` on PATH (#42); fall back to the repo build.
LYN="${LYN:-$(command -v lyn 2>/dev/null || echo "$ROOT/target/debug/lyn")}"

need=(
  "$LYN"
  "$PACK/llm-gate/SYSTEM.md"
  "$PACK/llm-gate/intent.gbnf"
  "$PACK/llm-gate/intent.schema.json"
  "$PACK/org-lyn-first/AGENTS.md"
  "$PACK/org-lyn-first/.cursor/rules/lyn-wire-default.mdc"
  "$VAULT/docs/PREFER_LYN.md"
)
for f in "${need[@]}"; do
  [[ -e "$f" ]] || { echo "E: missing $f" >&2; exit 1; }
done

printf '%s\n' '{"li":1,"k":"chat.ping","c":1,"r":"I","b":"{}","f":8}' | "$LYN" llm-gate check - >/dev/null
set +e
err=$(printf '%s\n' 'Sure, prefer prose.' | "$LYN" llm-gate check - 2>&1)
rc=$?
set -e
test "$rc" -ne 0
echo "$err" | grep -q E540

echo "prefer_lyn_selfcheck_ok"
echo "OK prefer_lyn_selfcheck"
