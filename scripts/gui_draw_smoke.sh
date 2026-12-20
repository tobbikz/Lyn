#!/usr/bin/env bash
# lyn-gui paint primitives: every draw op renders (headless snapshot + pixel probes).
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
bash "$ROOT/scripts/build_gui.sh" --headless >/dev/null
CLI="$ROOT/target/lyn_gui_cli_headless"
OUT="${TMPDIR:-/tmp}/lyn_gui_draw.png"
LYN_GUI=dump "$CLI" >/dev/null <<EOS
{"op":"window_open","title":"d","w":320,"h":200}
{"op":"canvas","parent":0}
{"op":"draw_fill","id":2,"color":"#000000"}
{"op":"draw_rect","id":2,"x":10,"y":10,"w":40,"h":40,"color":"#ff0000"}
{"op":"draw_round","id":2,"x":60,"y":10,"w":40,"h":40,"r":10,"color":"#00ff00"}
{"op":"draw_circle","id":2,"x":130,"y":30,"r":18,"color":"#0000ff"}
{"op":"draw_line","id":2,"x":160,"y":10,"x2":200,"y2":50,"width":3,"color":"#ffff00"}
{"op":"draw_grad","id":2,"x":10,"y":70,"w":100,"h":40,"c0":"#ffffff","c1":"#000000","vertical":0}
{"op":"draw_clip","id":2,"x":130,"y":70,"w":20,"h":20}
{"op":"draw_rect","id":2,"x":120,"y":60,"w":80,"h":80,"color":"#ff00ff"}
{"op":"draw_unclip","id":2}
{"op":"draw_text","id":2,"x":10,"y":130,"size":20,"color":"#ffffff","text":"Lyn"}
{"op":"snapshot","id":2,"path":"$OUT"}
EOS
python3 - "$OUT" <<'PY'
import sys, struct, zlib
d = open(sys.argv[1], 'rb').read(); pos = 8; idat = b""
while pos < len(d):
    n, t = struct.unpack(">I4s", d[pos:pos+8]); c = d[pos+8:pos+8+n]
    if t == b"IHDR": w, h, _, ct = struct.unpack(">IIBB", c[:10])
    if t == b"IDAT": idat += c
    pos += 12 + n
bpp = 4 if ct == 6 else 3; st = w * bpp; raw = zlib.decompress(idat); rows = []; prev = bytearray(st)
for y in range(h):
    f = raw[y*(st+1)]; cur = bytearray(raw[y*(st+1)+1:(y+1)*(st+1)])
    for i in range(st):
        a = cur[i-bpp] if i >= bpp else 0; b = prev[i]; c = prev[i-bpp] if i >= bpp else 0
        if f == 1: cur[i] = (cur[i]+a) & 255
        elif f == 2: cur[i] = (cur[i]+b) & 255
        elif f == 3: cur[i] = (cur[i]+(a+b)//2) & 255
        elif f == 4:
            p = a+b-c; pa, pb, pc = abs(p-a), abs(p-b), abs(p-c)
            cur[i] = (cur[i] + (a if pa <= pb and pa <= pc else (b if pb <= pc else c))) & 255
    rows.append(cur); prev = cur
px = lambda x, y: tuple(rows[y][x*bpp:x*bpp+3])
checks = {
 "fill": (px(300, 190) == (0, 0, 0)), "rect": px(30, 30) == (255, 0, 0), "round": px(80, 30) == (0, 255, 0),
 "round corner is cut": px(60, 10) == (0, 0, 0), "circle": px(130, 30) == (0, 0, 255),
 "line": px(180, 30)[0] > 200 and px(180, 30)[2] < 80, "grad": px(15, 90)[0] > px(100, 90)[0] + 100,
 "clip inside": px(140, 80) == (255, 0, 255), "clip outside": px(180, 120) == (0, 0, 0),
 "text": any(px(x, y) != (0, 0, 0) for x in range(10, 60) for y in range(130, 156)),
}
bad = [k for k, v in checks.items() if not v]
for k, v in checks.items(): print(("ok   " if v else "FAIL ") + k)
sys.exit(1 if bad else 0)
PY
echo "OK lyn-gui draw smoke"
