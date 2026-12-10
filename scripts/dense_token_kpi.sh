#!/usr/bin/env bash
# F-LANG-03 — dense vs verbose author-surface KPI (byte + token *proxy*).
#
# Decoder tok/s is NOT claimed. This measures context size when an agent
# reads/writes the same program as compact vs verbose Lyn.
# token_proxy = ceil(bytes / 4) — rough UTF-8 byte heuristic, not tiktoken.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
if [[ -z "${LYN:-}" ]]; then
  if [[ -x "$ROOT/target/debug/lyn" ]]; then
    LYN="$ROOT/target/debug/lyn"
  elif [[ -x "$ROOT/target/release/lyn" ]]; then
    LYN="$ROOT/target/release/lyn"
  else
    LYN="$(command -v lyn 2>/dev/null || true)"
  fi
fi
[[ -x "${LYN:-}" ]] || { echo "E: lyn missing" >&2; exit 1; }

COMPACT=corpus/dense_kpi_compact.lyn
VERBOSE=corpus/dense_kpi_verbose.lyn

# Same stdout from both surfaces.
out_c=$("$LYN" --run "$COMPACT")
out_v=$("$LYN" --run "$VERBOSE")
test "$out_c" = "$out_v"

# Strip comment/blank lines for author-surface byte count (what agents edit).
strip() {
  python3 - "$1" <<'PY'
import pathlib, sys
p = pathlib.Path(sys.argv[1])
lines = []
for line in p.read_text(encoding="utf8").splitlines():
    s = line.strip()
    if not s or s.startswith("//"):
        continue
    lines.append(line.rstrip())
text = "\n".join(lines) + ("\n" if lines else "")
sys.stdout.buffer.write(text.encode("utf8"))
PY
}

c_bytes=$(strip "$COMPACT" | wc -c | tr -d ' ')
v_bytes=$(strip "$VERBOSE" | wc -c | tr -d ' ')
# bash arithmetic
ratio=$(python3 -c "print(round($c_bytes / $v_bytes, 4))")
c_tok=$(python3 -c "import math; print(math.ceil($c_bytes / 4))")
v_tok=$(python3 -c "import math; print(math.ceil($v_bytes / 4))")
tok_ratio=$(python3 -c "print(round($c_tok / $v_tok, 4))")

python3 - <<PY
import json
c, v = $c_bytes, $v_bytes
assert c < v, (c, v)
assert c / v < 0.75, (c, v)  # public bar: compact clearly smaller
print(json.dumps({
    "metric_pack": "dense_author_surface_v1",
    "note": "Same program compact vs verbose. token_proxy=ceil(bytes/4) — not model tok/s.",
    "compact_file": "$COMPACT",
    "verbose_file": "$VERBOSE",
    "compact_bytes": c,
    "verbose_bytes": v,
    "ratio_compact_over_verbose": $ratio,
    "compact_token_proxy": $c_tok,
    "verbose_token_proxy": $v_tok,
    "ratio_token_proxy": $tok_ratio,
    "stdout_match": True,
}, indent=2))
PY

echo "dense_token_kpi_ok"
echo "OK dense_token_kpi"
