#!/usr/bin/env bash
# F-PL-12 — graduate Lyn net kit: local HTTP server + http_get (not Zap-owned).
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

PORT="${LYN_NET_PORT:-18771}"
DIR=$(mktemp -d)
trap 'kill ${SRV_PID:-} 2>/dev/null || true; rm -rf "$DIR"' EXIT
echo 'lyn-net-ok' >"$DIR/probe.txt"

python3 -m http.server "$PORT" --bind 127.0.0.1 --directory "$DIR" >/dev/null 2>&1 &
SRV_PID=$!
# wait until up
for _ in $(seq 1 50); do
  if python3 -c "import urllib.request; urllib.request.urlopen('http://127.0.0.1:$PORT/probe.txt', timeout=0.2).read()" 2>/dev/null; then
    break
  fi
  sleep 0.05
done

export LYN_NET_PROBE_URL="http://127.0.0.1:${PORT}/probe.txt"
out=$("$LYN" "$ROOT/corpus/net_kit.lyn")
echo "$out" | grep -q 'net_kit_ok'
echo "OK net_kit_smoke"
