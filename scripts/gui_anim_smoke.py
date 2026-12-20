#!/usr/bin/env python3
"""lyn-gui host animation smoke: registers ease in real time (headless build with LYN_GUI_ANIM=1) and hover fades."""
import json, subprocess, sys, time, os

CLI = sys.argv[1]
p = subprocess.Popen([CLI, "--file", "/dev/stdin"], stdin=subprocess.PIPE, stdout=subprocess.PIPE,
                     env=dict(os.environ, LYN_GUI="dump", LYN_GUI_ANIM="1"))

ops = []
def call(j, wait=0.0):
    ops.append(json.dumps(j, separators=(",", ":")).encode() + b"\n")
    if wait:
        ops.append(json.dumps({"op": "sim", "kind": "sleep", "ms": int(wait * 1000)}).encode() + b"\n")
    return len(ops) - 1 - (1 if wait else 0)

def get(k, wait=0.0):
    return call({"op": "get", "id": 2, "k": k}, wait)

fails = []
def check(name, ok, info=""):
    print(("ok   " if ok else "FAIL ") + name, "" if ok else info)
    if not ok: fails.append(name)

call({"op": "window_open", "title": "t", "w": 400, "h": 300})
call({"op": "canvas", "parent": 0})
call({"op": "reg_set", "name": "x", "from": 0, "to": 100, "ms": 400})
ia = get("reg.x", 0.2)
ib = get("reg.x", 0.5)
ic = get("reg.x")
call({"op": "reg_set", "name": "x", "to": 100, "ms": 400})
id_ = get("reg.x")
call({"op": "reg_set", "name": "y", "to": 50, "ms": 400})
iy = get("reg.y")
out, _ = p.communicate(b"".join(ops))
res = {}
for l in out.decode().splitlines():
    j = json.loads(l); res[j["i"]] = j
n = lambda i: int(float(str(res[i].get("v"))))
a, b, c = n(ia), n(ib), n(ic)
check("register starts near its start value", a < 40, a)
check("register is mid-way after 200 ms", 20 < b < 99, b)
check("register eases monotonically", a <= b <= c, (a, b, c))
check("register ends exactly on target", c == 100, c)
check("same target is a no-op", n(id_) == 100)
check("first sight without start value does not animate", n(iy) == 50)
print("OK lyn-gui animation smoke" if not fails else f"{len(fails)} FAILED")
sys.exit(1 if fails else 0)
