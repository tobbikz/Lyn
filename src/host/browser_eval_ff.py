#!/usr/bin/env python3
"""Headless WebDriver child for Lyn browser_eval. Prints JSON.
Engine file /tmp/lyn_browser_eng: firefox (default) or chromium.
"""
import json
import os
import socket
import subprocess
import sys
import time
import urllib.error
import urllib.request

HTML = "/tmp/lyn_browser.html"
JS = "/tmp/lyn_browser.js"
ENG = "/tmp/lyn_browser_eng"
FF = os.environ.get("LYN_FIREFOX", "/usr/bin/firefox")
CR = os.environ.get("LYN_CHROMIUM", "/usr/bin/chromium")
TIMEOUT = 60


def free_port():
    s = socket.socket()
    s.bind(("127.0.0.1", 0))
    port = s.getsockname()[1]
    s.close()
    return port


def engine():
    try:
        return open(ENG, encoding="utf-8").read().strip() or "firefox"
    except OSError:
        return "firefox"


def main():
    html = open(HTML, encoding="utf-8").read()
    script = open(JS, encoding="utf-8").read().strip()
    if not script.startswith("return"):
        script = "return (" + script + ")"
    open(HTML, "w", encoding="utf-8").write(html)
    eng = engine()
    port = free_port()
    log = open("/tmp/lyn_webdriver.log", "w", encoding="utf-8")
    if eng == "chromium":
        cmd = ["chromedriver", "--port=%d" % port]
        caps = {
            "browserName": "chrome",
            "goog:chromeOptions": {
                "binary": CR,
                "args": ["--headless=new", "--disable-gpu", "--no-sandbox"],
            },
        }
    elif eng == "firefox":
        cmd = ["geckodriver", "--port", str(port), "-b", FF]
        caps = {
            "browserName": "firefox",
            "moz:firefoxOptions": {"binary": FF, "args": ["-headless"]},
        }
    else:
        raise SystemExit("E543: engine firefox|chromium")
    gd = subprocess.Popen(cmd, stdout=log, stderr=log)
    base = "http://127.0.0.1:%d" % port

    def req(method, path, body=None, timeout=TIMEOUT):
        data = None if body is None else json.dumps(body).encode()
        r = urllib.request.Request(base + path, data=data, method=method)
        if data is not None:
            r.add_header("Content-Type", "application/json")
        with urllib.request.urlopen(r, timeout=timeout) as resp:
            return json.loads(resp.read().decode())

    try:
        up = False
        for _ in range(80):
            try:
                urllib.request.urlopen(base + "/status", timeout=1)
                up = True
                break
            except Exception:
                time.sleep(0.1)
        if not up:
            raise SystemExit("E543: webdriver not ready")
        sess = req("POST", "/session", {"capabilities": {"alwaysMatch": caps}})
        sid = sess["value"]["sessionId"]
        req("POST", "/session/%s/url" % sid, {"url": "file://" + HTML})
        out = req(
            "POST",
            "/session/%s/execute/sync" % sid,
            {"script": script, "args": []},
        )
        req("DELETE", "/session/%s" % sid)
        sys.stdout.write(json.dumps(out.get("value")))
    except urllib.error.HTTPError as e:
        sys.stderr.write(e.read().decode()[:2000])
        raise SystemExit(1)
    finally:
        gd.terminate()
        try:
            gd.wait(timeout=5)
        except Exception:
            gd.kill()
        log.close()


if __name__ == "__main__":
    main()
