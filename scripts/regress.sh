#!/usr/bin/env bash
# Regression gate for bugs found while dogfooding (issues on tobbikz/Lyn).
# Every tests/dogfood/*.lyn starts with directives in `//` comments:
#   // expect: <exact stdout>         (may repeat; joined with newlines)
#   // expect-err: <substring>        (stderr+stdout must contain it, exit != 0)
#   // env: NAME=value               (extra environment for the run; may repeat)
# Run: scripts/regress.sh [name-substring]
set -uo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
export LYN_ROOT="${LYN_ROOT:-$ROOT}"
LYN="${LYN:-$ROOT/target/debug/lyn}"
[[ -x "$LYN" ]] || { echo "E: no lyn at $LYN (build first)" >&2; exit 2; }
pass=0; fail=0
for f in "$ROOT"/tests/dogfood/*.lyn "$ROOT"/tests/dogfood/*/main.lyn; do
  [[ -f "$f" ]] || continue
  [[ -n "${1:-}" && "$f" != *"$1"* ]] && continue
  name="${f#$ROOT/tests/dogfood/}"
  exp="$(grep -oP '^// expect: \K.*' "$f" | paste -sd '\n')"
  err="$(grep -oP '^// expect-err: \K.*' "$f" | head -1)"
  d="$(dirname "$f")"; base="$(basename "$f")"
  envs=(); while IFS= read -r e; do [[ -n "$e" ]] && envs+=("$e"); done < <(grep -oP '^// env: \K.*' "$f")
  out="$(cd "$d" && /usr/bin/env "${envs[@]}" timeout 60 "$LYN" --eval "$base" 2>&1)"; rc=$?
  if [[ -n "$err" ]]; then
    if [[ $rc -ne 0 && "$out" == *"$err"* ]]; then ok=1; else ok=0; fi
  else
    if [[ $rc -eq 0 && "$out" == "$exp" ]]; then ok=1; else ok=0; fi
  fi
  if [[ $ok == 1 ]]; then pass=$((pass+1)); echo "ok   $name"; else fail=$((fail+1)); echo "FAIL $name (rc=$rc)"; echo "     got: $(echo "$out" | head -3 | tr '\n' '|')"; fi
done
echo "regress: pass=$pass fail=$fail"
[[ $fail -eq 0 ]]
