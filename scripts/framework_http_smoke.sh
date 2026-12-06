#!/usr/bin/env bash
# Emit Flask/FastAPI/Express via Lyn, serve, curl — live HTTP smoke.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
LYN="${LYN:-$ROOT/target/debug/lyn}"
export PYTHONPATH="$ROOT/.lyn-vendor/pip${PYTHONPATH:+:$PYTHONPATH}"
export NODE_PATH="$ROOT/.lyn-vendor/npm/node_modules${NODE_PATH:+:$NODE_PATH}"

TMP=/tmp/lyn_http_smoke
mkdir -p "$TMP"
cleanup() {
  for pidf in "$TMP"/*.pid; do
    [[ -f "$pidf" ]] || continue
    kill "$(cat "$pidf")" 2>/dev/null || true
  done
}
trap cleanup EXIT

"$LYN" corpus/framework_http.lyn >/dev/null

if [[ ! -d "$ROOT/.lyn-vendor/npm/node_modules/express" ]]; then
  "$LYN" pkg add npm:express
fi

wait_http() {
  local url="$1" expect="$2" n=0 body=""
  while (( n < 50 )); do
    body="$(curl -fsS --max-time 1 "$url" 2>/dev/null || true)"
    if [[ "$body" == *"$expect"* ]]; then
      echo "http_ok $url → $expect"
      return 0
    fi
    sleep 0.15
    n=$((n + 1))
  done
  echo "http_fail $url want=$expect got=${body:-<empty>}" >&2
  return 1
}

LYN_PORT=18765 python3 "$TMP/flask_app.py" >/tmp/lyn_flask.log 2>&1 &
echo $! >"$TMP/flask.pid"
wait_http "http://127.0.0.1:18765/" "lyn-flask"

python3 -m uvicorn --app-dir "$TMP" fastapi_app:app --host 127.0.0.1 --port 18766 >/tmp/lyn_fastapi.log 2>&1 &
echo $! >"$TMP/fastapi.pid"
wait_http "http://127.0.0.1:18766/" "lyn-fastapi"

LYN_PORT=18767 node "$TMP/express_app.js" >/tmp/lyn_express.log 2>&1 &
echo $! >"$TMP/express.pid"
wait_http "http://127.0.0.1:18767/" "lyn-express"

echo "framework_http_ok flask fastapi express"
