#!/usr/bin/env bash
# F-PL-34 — wire fuzz: near-miss / prose → E540; valid compact → accept.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
VAULT="$("$ROOT/scripts/lyn_vault.sh")"
PACK="$VAULT/pack"
cd "$ROOT"
export LYN="${LYN:-$ROOT/target/debug/lyn}"
export LYN_WIRE_FUZZ="${LYN_WIRE_FUZZ:-$PACK/wire-fuzz.json}"

python3 - <<'PY'
import json, os, subprocess
lyn = os.environ["LYN"]
corpus = json.load(open(os.environ["LYN_WIRE_FUZZ"]))
n_ok = n_rej = 0
for case in corpus["cases"]:
    raw = case["raw"]
    expect = case["expect"]
    p = subprocess.run([lyn, "llm-gate", "check", "-"], input=raw, text=True, capture_output=True)
    ok = p.returncode == 0
    err = (p.stderr or "") + (p.stdout or "")
    if expect == "accept":
        assert ok, (case["name"], err)
        n_ok += 1
    else:
        assert not ok, case["name"]
        assert "E540" in err or p.returncode != 0, (case["name"], err)
        n_rej += 1
        assert "E540" in err, (case["name"], err)
print(json.dumps({"ok": 1, "accepted": n_ok, "rejected_e540": n_rej, "n": n_ok + n_rej}))
PY
echo "OK wire_fuzz_smoke"
