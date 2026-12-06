#!/usr/bin/env python3
"""Convert misc/quake3.svg to a Haiku vector icon (HVIF) as an rdef array.

Handles only what that SVG uses: absolute M/L/C/z paths in a 64x64 canvas,
each filled with a vertical two-stop linear gradient (userSpaceOnUse,
possibly through xlink:href). HVIF's canvas is 64x64 too, so coordinates
carry over unchanged.

Usage: svg2hvif.py misc/quake3.svg  (prints the rdef `array { ... }` body)
"""

import re
import struct
import sys
import xml.etree.ElementTree as ET

SVG = "{http://www.w3.org/2000/svg}"
XLINK = "{http://www.w3.org/1999/xlink}"

# Haiku's FlatIconFormat.h
STYLE_TYPE_GRADIENT = 2
GRADIENT_TYPE_LINEAR = 0
GRADIENT_FLAG_TRANSFORM = 1 << 1
GRADIENT_FLAG_NO_ALPHA = 1 << 2
PATH_FLAG_CLOSED = 1 << 1
SHAPE_TYPE_PATH_SOURCE = 10


def coord(v):
    """HVIF coordinate: one byte for whole numbers in -32..95, else two."""
    if v == int(v) and -32 <= v <= 95:
        return bytes([int(v) + 32])
    n = int(round((v + 128.0) * 102.0))
    if not 0 <= n <= 0x7FFF:
        raise ValueError(f"coordinate out of range: {v}")
    return bytes([0x80 | (n >> 8), n & 0xFF])


def float24(v):
    """HVIF 24-bit float: 1 sign, 6 exponent (bias 32), 17 mantissa bits."""
    if v == 0:
        return b"\0\0\0"
    bits = struct.unpack(">I", struct.pack(">f", v))[0]
    sign = bits >> 31
    exp = ((bits >> 23) & 0xFF) - 127 + 32
    if not 0 < exp < 64:
        raise ValueError(f"float out of range: {v}")
    mant = (bits & 0x7FFFFF) >> 6
    return ((sign << 23) | (exp << 17) | mant).to_bytes(3, "big")


def color(c):
    c = c.lstrip("#")
    return bytes(int(c[i:i + 2], 16) for i in (0, 2, 4))


def parse_path(d):
    """Absolute M/L/C/z to HVIF points: (x, y, in_x, in_y, out_x, out_y)."""
    toks = re.findall(r"[MLCZz]|-?[0-9.]+(?:e-?[0-9]+)?", d)
    nums = lambda n: [float(toks.pop(0)) for _ in range(n)]
    pts = []
    while toks:
        cmd = toks.pop(0)
        if cmd == "M" or cmd == "L":
            x, y = nums(2)
            pts.append([x, y, x, y, x, y])
        elif cmd == "C":
            c1x, c1y, c2x, c2y, x, y = nums(6)
            pts[-1][4:6] = [c1x, c1y]
            pts.append([x, y, c2x, c2y, x, y])
        elif cmd in "Zz":
            break
        else:
            raise ValueError(f"unsupported path command {cmd}")
    # The closing point repeats the first: fold its in-control into it.
    if len(pts) > 1 and abs(pts[-1][0] - pts[0][0]) < 1e-3 \
            and abs(pts[-1][1] - pts[0][1]) < 1e-3:
        pts[0][2:4] = pts.pop()[2:4]
    return pts


def gradient(root, ref):
    grads = {g.get("id"): g for g in root.iter(SVG + "linearGradient")}
    g = grads[ref]
    stops_from = g
    while not list(stops_from.iter(SVG + "stop")):
        stops_from = grads[stops_from.get(XLINK + "href").lstrip("#")]
    stops = []
    for s in stops_from.iter(SVG + "stop"):
        style = dict(kv.split(":") for kv in s.get("style").split(";"))
        stops.append((float(s.get("offset")), style["stop-color"]))
    y1, y2 = float(g.get("y1")), float(g.get("y2"))
    x = (float(g.get("x1")) + float(g.get("x2"))) / 2
    return x, y1, y2, stops


def style_bytes(x, y1, y2, stops):
    # HVIF's linear gradient runs from x=-64 to x=+64 in gradient space;
    # rotate it 90 degrees and scale it so that it runs from y1 to y2.
    k = (y2 - y1) / 128.0
    matrix = [0.0, k, -k, 0.0, x, (y1 + y2) / 2]  # sx shy shx sy tx ty
    out = bytes([STYLE_TYPE_GRADIENT, GRADIENT_TYPE_LINEAR,
                 GRADIENT_FLAG_TRANSFORM | GRADIENT_FLAG_NO_ALPHA, len(stops)])
    out += b"".join(float24(m) for m in matrix)
    for offset, c in stops:
        out += bytes([int(round(offset * 255))]) + color(c)
    return out


def main(path):
    root = ET.parse(path).getroot()
    styles, paths = [], []
    for p in root.iter(SVG + "path"):
        fill = re.search(r"fill:url\(#([^)]+)\)", p.get("style")).group(1)
        styles.append(style_bytes(*gradient(root, fill)))
        paths.append(parse_path(p.get("d")))

    out = b"ncif" + bytes([len(styles)]) + b"".join(styles)
    out += bytes([len(paths)])
    for pts in paths:
        out += bytes([PATH_FLAG_CLOSED, len(pts)])
        out += b"".join(coord(v) for pt in pts for v in pt)
    out += bytes([len(paths)])
    for i in range(len(paths)):
        # path source, style i, one path (i), no flags
        out += bytes([SHAPE_TYPE_PATH_SOURCE, i, 1, i, 0])

    h = out.hex().upper()
    lines = [h[i:i + 64] for i in range(0, len(h), 64)]
    print("array {\n" + "\n".join(f'\t$"{l}"' for l in lines) + "\n}")


if __name__ == "__main__":
    main(sys.argv[1])
