#!/usr/bin/env python3
"""F-PL-16 — vendor-neutral OpenAI-shaped wire adapter (no OpenAI SDK required).

POST /v1/wire/check  body = chat.completion JSON OR {"content":"<lyn_intent>"}
GET  /v1/lyn/prompt|gbnf|schema|pack  → proxies `lyn llm-gate …`

Any LLM stack that speaks this HTTP shape can be Lyn-gated without Cursor.
"""
from __future__ import annotations

import json
import os
import subprocess
import sys
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

LYN = os.environ.get("LYN", "lyn")
HOST = os.environ.get("LYN_OA_HOST", "127.0.0.1")
PORT = int(os.environ.get("LYN_OA_PORT", "18780"))


def lyn_out(args: list[str], stdin: str | None = None) -> tuple[int, str, str]:
    p = subprocess.run(
        [LYN, *args],
        input=stdin,
        capture_output=True,
        text=True,
    )
    return p.returncode, p.stdout, p.stderr


class Handler(BaseHTTPRequestHandler):
    def log_message(self, fmt: str, *args) -> None:  # quieter smoke
        sys.stderr.write("adapter: " + (fmt % args) + "\n")

    def _send(self, code: int, body: dict | str, ctype: str = "application/json") -> None:
        raw = body if isinstance(body, str) else json.dumps(body)
        data = raw.encode()
        self.send_response(code)
        self.send_header("Content-Type", ctype)
        self.send_header("Content-Length", str(len(data)))
        self.end_headers()
        self.wfile.write(data)

    def do_GET(self) -> None:  # noqa: N802
        routes = {
            "/v1/lyn/prompt": ["llm-gate", "prompt"],
            "/v1/lyn/gbnf": ["llm-gate", "gbnf"],
            "/v1/lyn/schema": ["llm-gate", "schema"],
            "/v1/lyn/pack": ["llm-gate", "pack"],
            "/healthz": None,
        }
        if self.path.split("?", 1)[0] == "/healthz":
            self._send(200, {"ok": 1, "lyn_llm_gate": 1, "vendor": "none"})
            return
        args = routes.get(self.path.split("?", 1)[0])
        if not args:
            self._send(404, {"error": "not_found"})
            return
        code, out, err = lyn_out(args)
        if code != 0:
            self._send(500, {"error": err.strip() or out.strip() or "lyn_failed"})
            return
        ctype = "text/plain" if args[-1] in ("prompt", "gbnf") else "application/json"
        self._send(200, out if ctype == "text/plain" else json.loads(out), ctype)

    def do_POST(self) -> None:  # noqa: N802
        if self.path.split("?", 1)[0] != "/v1/wire/check":
            self._send(404, {"error": "not_found"})
            return
        n = int(self.headers.get("Content-Length", "0"))
        raw = self.rfile.read(n).decode()
        code, out, err = lyn_out(["llm-gate", "openai-check", "-"], stdin=raw)
        if code != 0:
            self._send(
                400,
                {
                    "ok": 0,
                    "error": "E540",
                    "detail": (err or out).strip()[:500],
                },
            )
            return
        self._send(200, {"ok": 1, "wire": json.loads(out)})


def main() -> None:
    httpd = ThreadingHTTPServer((HOST, PORT), Handler)
    print(f"lyn_openai_adapter {HOST}:{PORT}", flush=True)
    httpd.serve_forever()


if __name__ == "__main__":
    main()
