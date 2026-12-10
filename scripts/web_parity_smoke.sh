#!/usr/bin/env bash
# #450 — web parity: for programs `--web` accepts, the generated JS (run
# under node with a DOM stub) must print exactly what `lyn --run` prints.
# Same spirit as `lyn test --parity` (#35): web had no parity at all.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
LYN="${LYN:-$ROOT/target/debug/lyn}"
if [[ ! -x "$LYN" ]]; then
  LYN="$(command -v lyn || true)"
fi
if [[ -z "${LYN}" || ! -x "$LYN" ]]; then
  echo "E: lyn binary not found" >&2
  exit 1
fi
NODE="${NODE:-node}"
if ! command -v "$NODE" >/dev/null 2>&1; then
  echo "skip: node not found"
  exit 0
fi
HARNESS="$ROOT/scripts/web_parity_harness.js"

OUT="${TMPDIR:-/tmp}/lyn_web_parity_$$"
mkdir -p "$OUT"
trap 'rm -rf "$OUT"' EXIT

pass=0
fail=0
skip=0

check_parity() {
  local src="$1"
  local html="$OUT/$(basename "$src" .lyn).html"
  # negative tests (expect-fail) are not parity candidates
  if head -12 "$src" | grep -q "lyn-test: expect-fail"; then
    skip=$((skip + 1))
    return
  fi
  if ! "$LYN" --web "$html" "$src" >/dev/null 2>&1; then
    skip=$((skip + 1))
    return
  fi
  local want got
  want="$("$LYN" --run "$src" 2>/dev/null)" || { echo "FAIL $src  (eval error)" >&2; fail=$((fail + 1)); return; }
  if ! got="$("$NODE" "$HARNESS" "$html" 2>/dev/null)"; then
    echo "FAIL $src  (node harness error)" >&2
    fail=$((fail + 1))
    return
  fi
  if [[ "$want" == "$got" ]]; then
    pass=$((pass + 1))
  else
    echo "FAIL $src  eval≢web" >&2
    echo "--- eval:" >&2
    echo "$want" >&2
    echo "--- web:" >&2
    echo "$got" >&2
    fail=$((fail + 1))
  fi
}

# 1) #450 regression fixture — branch/match tail values must survive the
#    transpile (were: statement exprs → `return null`, silent nulls).
cat > "$OUT/tail450.lyn" <<'EOF'
m tail450
f g(m:I)>I{
  match m {
    1 => { 10 }
    _ => { 20 }
  }
}
f f2(n:I)>I{
  if n<2 { n } else { n+1 }
}
f main()>U/io{
  print(str_int(g(1)))
  print(str_int(g(2)))
  print(str_int(f2(5)))
}
EOF
check_parity "$OUT/tail450.lyn"
if [[ $fail -gt 0 ]]; then
  echo "web parity: fixture FAILED (see above)" >&2
  exit 1
fi

# 2) corpus sweep — every file `--web` accepts must match eval.
for f in corpus/*.lyn; do
  check_parity "$f"
done

echo "web parity: $pass passed, $fail failed, $skip skipped (--web unsupported / expect-fail)"
[[ $fail -eq 0 ]]