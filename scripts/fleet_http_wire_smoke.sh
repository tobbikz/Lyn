#!/usr/bin/env bash
# F-PL-37 — H10 HTTP JSON wire: POST body → lyn harness (cloud-shaped transport).
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
LYN="${LYN:-$ROOT/target/debug/lyn}"
PORT="${LYN_HTTP_WIRE_PORT:-17480}"

LYN_BIN="$LYN" PORT="$PORT" python3 - <<'PY' >/dev/null &
import os, json, subprocess, tempfile
from http.server import BaseHTTPRequestHandler, HTTPServer

lyn = os.environ["LYN_BIN"]
port = int(os.environ["PORT"])

class H(BaseHTTPRequestHandler):
    def log_message(self, *a):
        pass
    def do_POST(self):
        if self.path not in ("/wire", "/v1/wire"):
            self.send_response(404)
            self.end_headers()
            return
        n = int(self.headers.get("Content-Length", "0"))
        body = self.rfile.read(n)
        with tempfile.NamedTemporaryFile("wb", delete=False, suffix=".json") as f:
            f.write(body)
            path = f.name
        p = subprocess.run([lyn, "harness", path], capture_output=True, text=True)
        try:
            os.remove(path)
        except OSError:
            pass
        if p.returncode == 0:
            out = p.stdout.strip().encode()
            self.send_response(200)
            self.send_header("Content-Type", "application/json")
            self.send_header("Content-Length", str(len(out)))
            self.end_headers()
            self.wfile.write(out)
        else:
            err = (p.stderr or p.stdout or "E540").strip().encode()
            self.send_response(400)
            self.send_header("Content-Type", "text/plain")
            self.send_header("Content-Length", str(len(err)))
            self.end_headers()
            self.wfile.write(err)

srv = HTTPServer(("127.0.0.1", port), H)
srv.handle_request()
srv.handle_request()
srv.server_close()
PY
PID=$!
trap 'kill $PID 2>/dev/null || true' EXIT
sleep 0.25

echo "== http /wire chat.ping =="
code=$(curl -sS -o /tmp/lyn_http_wire_out.json -w "%{http_code}" \
  -X POST "http://127.0.0.1:${PORT}/wire" \
  -H "Content-Type: application/json" \
  -d '{"li":1,"k":"chat.ping","c":1,"r":"I","b":"{}","f":8}')
[[ "$code" == "200" ]]
grep -q chat.ping /tmp/lyn_http_wire_out.json

echo "== http /wire prose → 400 E540 =="
code=$(curl -sS -o /tmp/lyn_http_wire_err.txt -w "%{http_code}" \
  -X POST "http://127.0.0.1:${PORT}/v1/wire" \
  -H "Content-Type: text/plain" \
  -d 'Sure, HTTP prose.')
[[ "$code" == "400" ]]
grep -q E540 /tmp/lyn_http_wire_err.txt

wait "$PID" 2>/dev/null || true
echo "OK fleet_http_wire_smoke"
