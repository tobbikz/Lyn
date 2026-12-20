#!/usr/bin/env python3
"""lyn-gui host protocol smoke (headless build, no display). Drives the real op dispatcher with the same
framing Lyn uses (`@<nbytes> {json}\\n<bytes>\\n`) and checks cells, events and rendered pixels."""
import json, subprocess, sys, zlib, struct, os

CLI = sys.argv[1]
OUT = sys.argv[2] if len(sys.argv) > 2 else "/tmp"

ops, expect = [], []
def op(j, raw=None):
    if raw is None:
        ops.append(json.dumps(j, separators=(",", ":")).encode() + b"\n")
    else:
        b = raw.encode()
        ops.append(b"@%d " % len(b) + json.dumps(j, separators=(",", ":")).encode() + b"\n" + b + b"\n")
    return len(ops) - 1

def png_px(path):
    d = open(path, "rb").read()
    assert d[:8] == b"\x89PNG\r\n\x1a\n"
    pos, idat, w = 8, b"", 0
    while pos < len(d):
        n, t = struct.unpack(">I4s", d[pos:pos + 8])
        c = d[pos + 8:pos + 8 + n]
        if t == b"IHDR":
            w, h, bd, ct = struct.unpack(">IIBB", c[:10]); assert bd == 8 and ct in (2, 6)
        if t == b"IDAT": idat += c
        pos += 12 + n
    raw = zlib.decompress(idat); bpp = 4 if ct == 6 else 3; st = w * bpp
    rows, prev = [], bytearray(st)
    for y in range(h):
        f = raw[y * (st + 1)]; cur = bytearray(raw[y * (st + 1) + 1:(y + 1) * (st + 1)])
        for i in range(st):
            a = cur[i - bpp] if i >= bpp else 0; b = prev[i]; c = prev[i - bpp] if i >= bpp else 0
            if f == 1: cur[i] = (cur[i] + a) & 255
            elif f == 2: cur[i] = (cur[i] + b) & 255
            elif f == 3: cur[i] = (cur[i] + (a + b) // 2) & 255
            elif f == 4:
                p = a + b - c; pa, pb, pc = abs(p - a), abs(p - b), abs(p - c)
                pr = a if pa <= pb and pa <= pc else (b if pb <= pc else c)
                cur[i] = (cur[i] + pr) & 255
        rows.append(cur); prev = cur
    return lambda x, y: tuple(rows[y][x * bpp:x * bpp + 3])  # PNG is RGB(A)

CV = 2
i_ver = op({"op": "version"})
op({"op": "window_open", "title": "t", "w": 640, "h": 400})
op({"op": "canvas", "parent": 0})
op({"op": "window_decorated", "id": 1, "decorated": 0})
op({"op": "canvas_reset", "id": CV})
op({"op": "draw_fill", "id": CV, "color": "#101018"})
# painted title bar: drag + close
op({"op": "region", "id": CV, "name": "drag", "x": 0, "y": 0, "w": 560, "h": 30, "kind": "drag"})
op({"op": "region", "id": CV, "name": "close", "x": 600, "y": 0, "w": 40, "h": 30, "kind": "button", "act": "close", "tab": 0})
# button with host-side hover colour
op({"op": "region", "id": CV, "name": "b1", "x": 20, "y": 50, "w": 100, "h": 30, "kind": "button"})
op({"op": "draw_rect", "id": CV, "x": 20, "y": 50, "w": 100, "h": 30, "color": "#202020", "on": "b1", "hv": "#00ff00", "pr": "#0000ff"})
op({"op": "region", "id": CV, "name": "b2", "x": 140, "y": 50, "w": 100, "h": 30, "kind": "button"})
# multiline editor
op({"op": "region", "id": CV, "name": "ed", "x": 20, "y": 100, "w": 300, "h": 120, "kind": "edit"})
op({"op": "edit_cfg", "name": "ed", "multiline": 1})
op({"op": "draw_edit", "id": CV, "name": "ed", "x": 24, "y": 104, "w": 292, "h": 112, "size": 13, "mono": 1}, raw="placeholder")
# scroll area with 40 rows
op({"op": "scroll_begin", "id": CV, "name": "sc", "x": 340, "y": 100, "w": 200, "h": 120, "content": 1200})
op({"op": "region", "id": CV, "name": "r0", "x": 340, "y": 100, "w": 200, "h": 28, "kind": "button", "in": "sc"})
op({"op": "scroll_end", "id": CV, "name": "sc"})
op({"op": "canvas_present", "id": CV})
NASTY = "it's \"q\" \\ \n\tnew line, ñandú 日本語 😀 {\"op\":\"x\"}"
i_set = op({"op": "edit_set", "name": "ed"}, raw=NASTY)
i_get = op({"op": "edit_get", "name": "ed"})
op({"op": "snapshot", "id": CV, "path": OUT + "/gui_smoke_a.png"})
# hover / press / click
op({"op": "sim", "kind": "move", "x": 30, "y": 60})
i_ev1 = [op({"op": "next_event"}) for _ in range(2)]
op({"op": "snapshot", "id": CV, "path": OUT + "/gui_smoke_hover.png"})
op({"op": "sim", "kind": "down", "x": 30, "y": 60})
op({"op": "snapshot", "id": CV, "path": OUT + "/gui_smoke_press.png"})
op({"op": "sim", "kind": "up", "x": 30, "y": 60})
i_ev2 = [op({"op": "next_event"}) for _ in range(3)]
# Tab order: b1 -> b2 -> ed ; Shift+Tab goes back
op({"op": "focus", "id": CV, "name": ""})
op({"op": "sim", "kind": "key", "key": "Tab"})
i_f1 = op({"op": "get", "id": CV, "k": "focus"})
op({"op": "sim", "kind": "key", "key": "Tab"})
i_f2 = op({"op": "get", "id": CV, "k": "focus"})
op({"op": "sim", "kind": "key", "key": "ISO_Left_Tab", "mods": 1})
i_f3 = op({"op": "get", "id": CV, "k": "focus"})
# editing: click editor, select all, type, undo
op({"op": "sim", "kind": "click", "x": 100, "y": 150})
op({"op": "sim", "kind": "key", "key": "a", "mods": 2})
op({"op": "sim", "kind": "text", "text": "héllo"})
i_e1 = op({"op": "edit_get", "name": "ed"})
op({"op": "sim", "kind": "key", "key": "z", "mods": 2})
i_e2 = op({"op": "edit_get", "name": "ed"})
i_len = op({"op": "get", "id": CV, "k": "len.ed"})
# scroll clamps at content-h
op({"op": "sim", "kind": "scroll", "x": 400, "y": 150, "dy": 5})
i_s1 = op({"op": "get", "id": CV, "k": "scroll.sc"})
op({"op": "sim", "kind": "scroll", "x": 400, "y": 150, "dy": 100000})
i_s2 = op({"op": "get", "id": CV, "k": "scroll.sc"})
i_sm = op({"op": "get", "id": CV, "k": "scrollmax.sc"})
# drain events then close via painted button (act=close -> quit)
for _ in range(40): ops.append(json.dumps({"op": "next_event"}).encode() + b"\n")
i_drain = len(ops) - 40
op({"op": "sim", "kind": "click", "x": 620, "y": 10})
i_q = [op({"op": "next_event"}) for _ in range(6)]
# overflow / truncation are reported, not silent
op({"op": "canvas_reset", "id": CV})
op({"op": "draw_text", "id": CV, "x": 0, "y": 0, "size": 12, "color": "#fff"}, raw="x" * 70000)
op({"op": "canvas_present", "id": CV})
i_t = [op({"op": "next_event"}) for _ in range(3)]
i_bad = op({"op": "nope"})
i_json = len(ops); ops.append(b"{not json}\n")

p = subprocess.run([CLI, "--file", "/dev/stdin"], input=b"".join(ops), capture_output=True,
                   env=dict(os.environ, LYN_GUI="dump"))
res = {}
for l in p.stdout.decode().splitlines():
    j = json.loads(l); res[j["i"]] = j
v = lambda i: res[i].get("v")
fails = []
def check(name, cond, extra=""):
    if not cond: fails.append(f"{name} {extra}")
    print(("ok   " if cond else "FAIL ") + name, extra if not cond else "")

check("version", v(i_ver) == "gui-5.0.0-own", v(i_ver))
check("raw framing roundtrip (quotes, \\, newline, tab, unicode, emoji, json-looking)", v(i_get) == NASTY, repr(v(i_get)))
check("hover then focus events", [v(i) for i in i_ev1] == ["hover:b1", "none"] or v(i_ev1[0]) == "hover:b1", [v(i) for i in i_ev1])
check("down/click events", [v(i) for i in i_ev2][:2] == ["down:b1", "click:b1"] or "click:b1" in [v(i) for i in i_ev2], [v(i) for i in i_ev2])
check("Tab focuses first focusable", v(i_f1) == "b1", v(i_f1))
check("Tab moves on", v(i_f2) == "b2", v(i_f2))
check("Shift+Tab moves back", v(i_f3) == "b1", v(i_f3))
check("select-all + typed text replaces", v(i_e1) == "héllo", repr(v(i_e1)))
check("undo restores", v(i_e2) == NASTY, repr(v(i_e2)))
check("scroll wheel moves", int(v(i_s1)) > 0, v(i_s1))
check("scroll clamps to max", v(i_s2) == v(i_sm) and int(v(i_sm)) == 1200 - 120, (v(i_s2), v(i_sm)))
check("painted close button (act=close) emits quit", "quit" in [v(i) for i in i_q], [v(i) for i in i_q])
check("truncation reported", any(str(v(i)).startswith("truncated:") for i in i_t), [v(i) for i in i_t])
check("unknown op is an error", res[i_bad]["ok"] is False)
check("bad json is an error", res[i_json]["ok"] is False)

try:
    a, h, pr = png_px(OUT + "/gui_smoke_a.png"), png_px(OUT + "/gui_smoke_hover.png"), png_px(OUT + "/gui_smoke_press.png")
    check("pixel: background", a(5, 380) == (0x10, 0x10, 0x18), a(5, 380))
    check("pixel: button idle colour", a(70, 65) == (0x20, 0x20, 0x20), a(70, 65))
    check("pixel: hover colour resolved host-side", h(70, 65) == (0x00, 0xff, 0x00), h(70, 65))
    check("pixel: pressed colour resolved host-side", pr(70, 65) == (0x00, 0x00, 0xff), pr(70, 65))
    txt = any(a(x, y) != (0x10, 0x10, 0x18) for x in range(26, 120) for y in range(106, 124))
    check("pixel: editor text/placeholder painted", txt)
except Exception as e:
    check("png decode", False, repr(e))

print("OK lyn-gui host smoke" if not fails else f"{len(fails)} FAILED")
sys.exit(1 if fails else 0)
