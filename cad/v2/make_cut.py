#!/usr/bin/env python3
"""V2 laser files: one sheet each (front, rear, mouldings + pilasters, cloth frame, coupon scraps), checked by lasergate.
Every outline is its own <path> (no groups: xTool Studio imports a file as one group, Ungroup then gives one object per
outline). CUT = black, id cut_N; SCORE = blue, id score_N (the front's placing lines: 25 % / 120 mm/s / 1 pass on the M2)."""
import os, re, subprocess, tempfile, xml.etree.ElementTree as ET
HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.environ.get("V2_CUT_OUT", os.path.join(HERE, "cut")); os.makedirs(OUT, exist_ok=True)
BED = (426, 312)   # xTool M2 working area, mm (x, y)
GATE = os.environ.get("LASERGATE", "")   # optional: a laser-file checker; without it the sheets are only written
# (cut part, score part or None, file name)
SHEETS = [("cut_coupons", None, "V2_5_coupon_scraps_120x50"), ("cut_small", None, "V2_4_cloth_frame_A4"),
          ("cut_front", "score_front", "V2_1_front_A3"), ("cut_rear", None, "V2_2_rear_A3_outside_up"),
          ("cut_mouldings", None, "V2_3_mouldings_pilasters_A3")]

def outlines(part):
    """The part's outlines as lists of (x, y) points, in OpenSCAD's SVG coordinates (y negative = up)."""
    with tempfile.TemporaryDirectory() as d:
        subprocess.run(["openscad", "-q", "--backend=manifold", "-D", f'v2part="{part}"', "-o", f"{d}/p.svg", f"{HERE}/v2.scad"], check=True, capture_output=True)
        ds = [e.get("d") for e in ET.parse(f"{d}/p.svg").getroot().iter() if e.tag.endswith("path")]
    subs = [s for d in ds for s in re.split(r"(?=M )", d) if s.strip()]
    return [[(float(a), float(b)) for a, b in re.findall(r"(-?[\d.]+),(-?[\d.]+)", s)] for s in subs]

def path(pts, op, n, colour):
    d = "M " + " L ".join(f"{x:g},{y:g}" for x, y in pts) + " z"
    return f'<path id="{op}_{n}" d="{d}" fill="none" stroke="{colour}" stroke-width="0.1"/>'

ok = True
for cut_part, score_part, name in SHEETS:
    w, h = (297, 210) if "A4" in name else (120, 50) if "120x50" in name else (297, 420)
    land = h > BED[1]                   # A3: lay it LANDSCAPE so it fits the M2 bed (rotated 90 deg, not mirrored)
    tf = (lambda p: (-p[1], p[0])) if land else (lambda p: p)
    if land: w, h = h, w
    assert w <= BED[0] and h <= BED[1], f"{name}: {w} x {h} mm is bigger than the M2 bed {BED}"
    els = [path([tf(p) for p in o], "cut", i, "#000000") for i, o in enumerate(outlines(cut_part))]
    if score_part: els += [path([tf(p) for p in o], "score", i, "#0000FF") for i, o in enumerate(outlines(score_part))]
    vb = f"0 0 {w} {h}" if land else f"0 -{h} {w} {h}"
    f = f"{OUT}/{name}.svg"
    open(f, "w").write(f'<svg xmlns="http://www.w3.org/2000/svg" width="{w}mm" height="{h}mm" viewBox="{vb}">\n' + "\n".join(els) + "\n</svg>\n")
    if GATE:
        r = subprocess.run(["python3", GATE, f, "--sheet", f"{w}x{h}", "--out", OUT], capture_output=True, text=True)
        print(f"== {name}\n{r.stdout.strip()}")
        ok &= r.returncode == 0
    else:
        print(f"wrote {f}  ({w} x {h} mm)")
print("ALL PASS" if ok else "SOMETHING BLOCKS")
