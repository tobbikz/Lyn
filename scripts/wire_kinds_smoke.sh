#!/usr/bin/env bash
# F-PL-29 — every catalog kind gates as valid lyn_intent (compact).
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
VAULT="$("$ROOT/scripts/lyn_vault.sh")"
PACK="$VAULT/pack"
cd "$ROOT"
export LYN="${LYN:-$ROOT/target/debug/lyn}"
CAT="$PACK/wire-kinds.json"
test -f "$CAT"
test -x "$LYN"

python3 - <<PY
import json, subprocess, os
lyn = os.environ["LYN"]
cat = json.load(open("$CAT"))
assert cat.get("lyn_wire_kinds") == 1
n = 0
for row in cat["kinds"]:
    intent = {"li": 1, "k": row["k"], "c": 1.0, "r": row["r"], "b": row["b"], "f": 8}
    raw = json.dumps(intent, separators=(",", ":"))
    p = subprocess.run([lyn, "llm-gate", "check", "-"], input=raw, text=True, capture_output=True)
    assert p.returncode == 0, (row["k"], p.stderr, p.stdout)
    assert row["k"] in p.stdout or '"k"' in p.stdout
    n += 1
print(f"wire_kinds_ok n={n}")
PY
echo "OK wire_kinds_smoke"
