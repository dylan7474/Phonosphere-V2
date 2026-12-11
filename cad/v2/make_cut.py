#!/usr/bin/env python3
"""V2 laser files: one A3 sheet each (front, rear, mouldings + pilasters), checked by lasergate."""
import os, subprocess, tempfile, xml.etree.ElementTree as ET
HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.environ.get("V2_CUT_OUT", os.path.join(HERE, "cut")); os.makedirs(OUT, exist_ok=True)
BED = (426, 312)   # xTool M2 working area, mm (x, y)
GATE = os.environ.get("LASERGATE", "")   # optional: a laser-file checker; without it the sheets are only written
SHEETS = [("cut_coupons", "V2_5_coupon_scraps_120x50"), ("cut_small", "V2_4_cloth_frame_A4"), ("cut_front", "V2_1_front_A3"), ("cut_rear", "V2_2_rear_A3_outside_up"), ("cut_mouldings", "V2_3_mouldings_pilasters_A3")]
ok = True
for part, name in SHEETS:
    with tempfile.TemporaryDirectory() as d:
        subprocess.run(["openscad", "-q", "--backend=manifold", "-D", f'v2part="{part}"', "-o", f"{d}/p.svg", f"{HERE}/v2.scad"], check=True, capture_output=True)
        body = "".join(f'<path d="{e.get("d")}"/>' for e in ET.parse(f"{d}/p.svg").getroot().iter() if e.tag.endswith("path"))
    f = f"{OUT}/{name}.svg"
    w, h = (297, 210) if "A4" in name else (120, 50) if "120x50" in name else (297, 420)
    if h > BED[1]:   # A3: lay it LANDSCAPE so it fits the M2 bed (rotated 90 deg, not mirrored: x' = -y, y' = x)
        w, h = h, w
        open(f, "w").write(f'<svg xmlns="http://www.w3.org/2000/svg" width="{w}mm" height="{h}mm" viewBox="0 0 {w} {h}">\n'
                           f'<g id="cut" fill="none" stroke="#000000" stroke-width="0.1" transform="matrix(0 1 -1 0 0 0)">{body}</g>\n</svg>\n')
    else:
        open(f, "w").write(f'<svg xmlns="http://www.w3.org/2000/svg" width="{w}mm" height="{h}mm" viewBox="0 -{h} {w} {h}">\n'
                           f'<g id="cut" fill="none" stroke="#000000" stroke-width="0.1">{body}</g>\n</svg>\n')
    assert w <= BED[0] and h <= BED[1], f"{name}: {w} x {h} mm is bigger than the M2 bed {BED}"
    if GATE:
        r = subprocess.run(["python3", GATE, f, "--sheet", f"{w}x{h}", "--out", OUT], capture_output=True, text=True)
        print(f"== {name}\n{r.stdout.strip()}")
        ok &= r.returncode == 0
    else:
        print(f"wrote {f}  ({w} x {h} mm)")
print("ALL PASS" if ok else "SOMETHING BLOCKS")
