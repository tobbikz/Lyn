#!/usr/bin/env python3
"""TCP JSONL Lyn peer: one line in → `lyn harness` → one line out."""
from __future__ import annotations

import os
import socket
import subprocess
import tempfile

PORT = int(os.environ.get("LYN_PEER_PORT", "7420"))
LYN = os.environ.get("LYN", "/lyn")
BIND = os.environ.get("LYN_PEER_BIND", "0.0.0.0")


def main() -> None:
    srv = socket.socket()
    srv.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
    srv.bind((BIND, PORT))
    srv.listen(8)
    print(f"lyn_peer_listen {BIND}:{PORT}", flush=True)
    while True:
        conn, _ = srv.accept()
        try:
            conn.settimeout(30)
            buf = b""
            while b"\n" not in buf:
                chunk = conn.recv(4096)
                if not chunk:
                    break
                buf += chunk
            line = buf.split(b"\n", 1)[0]
            with tempfile.NamedTemporaryFile("wb", delete=False, suffix=".json") as f:
                f.write(line)
                path = f.name
            p = subprocess.run([LYN, "harness", path], capture_output=True, text=True)
            try:
                os.remove(path)
            except OSError:
                pass
            if p.returncode != 0:
                msg = (p.stderr or p.stdout or "E540").strip()
            else:
                msg = (p.stdout or "").strip()
            conn.sendall(msg.encode() + b"\n")
        finally:
            conn.close()


if __name__ == "__main__":
    main()
