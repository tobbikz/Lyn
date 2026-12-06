#!/usr/bin/env bash
# F-PL-25 — real multi-host: two Docker containers, Lyn wire over bridge network.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
LYN="${LYN:-$ROOT/target/debug/lyn}"
if [[ ! -x "$LYN" ]]; then
  echo "E: need built lyn at $LYN" >&2
  exit 1
fi
command -v docker >/dev/null || { echo "E: docker required" >&2; exit 1; }

export LYN_BIN="$LYN"
COMPOSE=(docker compose -f deploy/fleet-peer/docker-compose.yml --project-name lynfleet)

cleanup() {
  "${COMPOSE[@]}" down --remove-orphans >/dev/null 2>&1 || true
}
trap cleanup EXIT

echo "== docker fleet 1) build peer image =="
"${COMPOSE[@]}" build >/tmp/lyn_fleet_docker_build.log

echo "== docker fleet 2) up peer-a + peer-b =="
"${COMPOSE[@]}" up -d
for _ in $(seq 1 80); do
  if "${COMPOSE[@]}" logs 2>/dev/null | grep -q lyn_peer_listen; then
    break
  fi
  sleep 0.25
done
"${COMPOSE[@]}" logs 2>/dev/null | grep -q lyn_peer_listen

NET=lynfleet
docker network inspect "$NET" >/dev/null

echo "== docker fleet 3) client → peer-a on $NET =="
docker run --rm --network "$NET" --entrypoint python lyn-fleet-peer:local - <<'PY'
import socket, time
for _ in range(50):
    try:
        s = socket.create_connection(("peer-a", 7420), timeout=2)
        break
    except OSError:
        time.sleep(0.2)
else:
    raise SystemExit("peer-a not reachable")
s.sendall(b'{"li":1,"k":"chat.ping","c":1,"r":"I","b":"{}","f":8}\n')
out = s.recv(8192).decode().strip()
s.close()
assert "chat.ping" in out or '"k"' in out, out
print("docker_peer_a_ok", out[:100])
PY

echo "== docker fleet 4) client → peer-b rejects prose =="
docker run --rm --network "$NET" --entrypoint python lyn-fleet-peer:local - <<'PY'
import socket, time
for _ in range(50):
    try:
        s = socket.create_connection(("peer-b", 7420), timeout=2)
        break
    except OSError:
        time.sleep(0.2)
else:
    raise SystemExit("peer-b not reachable")
s.sendall(b"Sure, prose from another host.\n")
out = s.recv(8192).decode()
s.close()
assert "E540" in out, out
print("docker_peer_b_reject_ok")
PY

echo "hosts=2 transport=docker-bridge containers=yes"
echo "OK fleet_docker_smoke"
