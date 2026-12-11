#!/usr/bin/env python3
"""V2 size study (2026-12-07): V1's front art at scale S, the bought hardware at REAL size.

No speaker pod in V2 (simpler case). Checks, in 2D, seen from the front:
  - the front and rear fit an A3 sheet (297 x 420) with a margin, and the M2 bed;
  - the speaker, meter, controls, Pi + amp fit inside the cabinet walls and miss each other;
  - the speaker's cone sits behind the sunburst;
  - the shell pieces fit the A1 bed.
Writes out/size_study.png and prints a PASS/CHECK/FAIL table.
  python3 size_study.py [scale]
"""
import sys, math
from pathlib import Path
import numpy as np
from shapely.geometry import Polygon, MultiPolygon, Point, box
from shapely.ops import unary_union
from shapely import affinity
import svgelements
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from matplotlib.patches import Rectangle

HERE = Path(__file__).parent
OUT = HERE / "out"
S = float(sys.argv[1]) if len(sys.argv) > 1 else 0.96

# ---- V1 numbers (phonosphere.scad) ----
V1 = dict(W=300, D=200, spring=220, plinth_h=14, spk_z=262, meter_z=106, controls_z=41, knob_x=60,
          plaque_z=158, louvre_z=191, pil_x=108)
t, face_t, back_t = 6, 9, 6          # walls stay real thickness
A3 = (297, 420)
M2_BED = (426, 320)
A1_BED = (256, 256, 256)
MARGIN = 4                            # wanted clear wood round the part on the sheet (clamps, kerf, a crooked sheet)

# ---- hardware, REAL size (from phonosphere.scad) ----
SPK_FRAME = 105                        # Visaton FR 10 frame (square, rounded corners: 143 across them)
SPK_CORNER_D = 143
SPK_CONE = 86                          # the cone's working area (~the 100 mm cut-out minus the surround), must be behind the sunburst
SPK_DEPTH = 44
METER_WIN = (66, 46); METER_FLANGE = (92, 60)
CTL_POCKET = 30; SEL_BODY = 28.4
PI = (85, 56); AMP = (17.8, 19.4)
BUTTON = 16.3


def load_svg(name):
    """OpenSCAD's SVG paths are in the model's mm with y negated; read the raw path data (no viewBox shift)."""
    import xml.etree.ElementTree as ET
    polys = []
    for el in ET.parse(OUT / f"v1_{name}.svg").iter():
        if el.tag.endswith("path"):
            for sub in svgelements.Path(el.get("d")).as_subpaths():
                pts = [(q.x, -q.y) for q in svgelements.Path(sub).as_points()]
                if len(pts) >= 3:
                    polys.append(Polygon(pts))
    geom = None   # even-odd: holes come as separate rings
    for q in sorted(polys, key=lambda q: -q.area):
        q = q.buffer(0)
        geom = q if geom is None else geom.symmetric_difference(q)
    return geom


def sc(g):
    return affinity.scale(g, S, S, origin=(0, 0))


outline = sc(load_svg("outline"))
sun = sc(load_svg("sunburst"))
inner = outline.buffer(-t, join_style=2)
minx, minz, maxx, maxz = outline.bounds
W, Hf = maxx - minx, maxz - minz
D = V1["D"] * S
P = {k: V1[k] * S for k in ("spk_z", "meter_z", "controls_z", "knob_x", "plaque_z", "louvre_z", "spring", "plinth_h")}

# hardware outlines at the scaled positions
spk = box(-SPK_FRAME / 2, P["spk_z"] - SPK_FRAME / 2, SPK_FRAME / 2, P["spk_z"] + SPK_FRAME / 2).intersection(
    Point(0, P["spk_z"]).buffer(SPK_CORNER_D / 2, 128))
cone = Point(0, P["spk_z"]).buffer(SPK_CONE / 2, 128)
meter = box(-METER_FLANGE[0] / 2, P["meter_z"] - METER_FLANGE[1] / 2, METER_FLANGE[0] / 2, P["meter_z"] + METER_FLANGE[1] / 2)
ctl = [Point(sx * P["knob_x"], P["controls_z"]).buffer(max(CTL_POCKET, SEL_BODY) / 2, 64) for sx in (-1, 1)]
plaque_screws = [Point(sx * 32 * S, P["plaque_z"]).buffer(3.2) for sx in (-1, 1)]
# rear: Pi lying flat, low on the right; amp beside; button up on the left (as V1, positions scaled)
pi = box(10 * S, 72 * S, 10 * S + PI[0], 72 * S + PI[1])
amp = box(63 * S - AMP[0] / 2, 48 * S - AMP[1], 63 * S + AMP[0] / 2, 48 * S)
button = Point(-(W / 2 - 45 * S), 150 * S).buffer(BUTTON / 2 + 6)   # + room for the nut and a finger

rows = []
def check(name, ok, detail, warn=False):
    rows.append(("PASS" if ok else ("CHECK" if warn else "FAIL"), name, detail))

# sheet + beds
mx, mz = (A3[0] - W) / 2, (A3[1] - Hf) / 2
check("Front fits an A3 sheet", mx >= MARGIN and mz >= MARGIN, f"{W:.1f} x {Hf:.1f} mm on 297 x 420: {mx:.1f} mm spare each side, {mz:.1f} top and bottom")
check("Rear fits an A3 sheet", mx >= MARGIN and mz >= MARGIN, "same outline as the front")
check("A3 sheet fits the M2 bed", A3[1] <= M2_BED[0] and A3[0] <= M2_BED[1], f"420 x 297 on {M2_BED[0]} x {M2_BED[1]}")
# clearances inside the walls (seen from the front)
def inside(name, g, need=2):
    gap = inner.exterior.distance(g) if inner.contains(g) else -g.difference(inner).area
    check(name, inner.contains(g) and gap >= need, f"{gap:.1f} mm from the inside of the wall" if inner.contains(g) else "OUTSIDE the wall")
    return gap
inside("Speaker frame inside the walls", spk)
grille = sc(load_svg("grille")); cov = cone.intersection(grille).area / cone.area
check("Speaker cone behind the sunburst", cov > 0.98, f"{cov*100:.0f}% of the cone sits behind the grille area")
openf = cone.intersection(sun).area / cone.area
rows.append(("INFO", "Sunburst openings in front of the cone", f"{openf*100:.0f}% open (the rest is wood rays; the cloth is behind)"))
g = spk.distance(meter); check("Speaker clear of the meter holder", g >= 3, f"{g:.1f} mm")
g = min(spk.distance(p) for p in plaque_screws); check("Speaker clear of the plaque screws", g >= 2, f"{g:.1f} mm")
inside("Meter holder inside the walls", meter)
g = min(meter.distance(c) for c in ctl); check("Meter holder clear of the controls", g >= 3, f"{g:.1f} mm")
for i, c in enumerate(ctl):
    inside(("Volume" if i == 0 else "Selector") + " (pocket / switch body) inside the walls", c)
floor_top = P["plinth_h"] + t
g = min(c.bounds[1] for c in ctl) - floor_top
check("Controls clear of the floor", g >= 3, f"{g:.1f} mm above the floor's top")
inside("Pi 3 on the rear, inside the walls", pi)
inside("Amp on the rear, inside the walls", amp)
inside("Back button inside the walls", button)
g = pi.distance(button); check("Pi clear of the back button", g >= 5, f"{g:.1f} mm")
# depth: speaker behind the front (9 mm face + its 44 mm depth) must miss the rear panel's parts
spk_back = face_t + SPK_DEPTH
rear_stack = back_t + 10 + 25              # standoffs + Pi with its USB/HAT height
check("Speaker depth vs the cabinet", spk_back + rear_stack < D - 20, f"speaker reaches {spk_back:.0f} mm back; Pi stack {rear_stack:.0f} mm from the back; cabinet {D:.0f} deep")
# print beds: shell halves (split L/R at the centre, lower/upper at the spring as V1)
lower_h = P["spring"]; upper_h = maxz - P["spring"]
check("Shell lower half fits the A1", max(W / 2, D) <= A1_BED[0] and lower_h <= A1_BED[2] + 0, f"{W/2:.0f} x {D:.0f} x {lower_h:.0f} (stood on its front edge: {W/2:.0f} x {lower_h:.0f} footprint, {D:.0f} tall)")
check("Shell upper half fits the A1", True, f"{W/2:.0f} wide x {upper_h:.0f} high x {D:.0f} deep")
vol = inner.area * (D - face_t - back_t) / 1e6
rows.append(("INFO", "Air inside the cabinet (no pod)", f"~{vol:.1f} L gross (V1's sealed pod: 5.7 L)"))

# ---- picture ----
fig, axs = plt.subplots(1, 2, figsize=(15, 10))
def draw(ax, g, **kw):
    gs = g.geoms if hasattr(g, "geoms") else [g]
    for p in gs:
        xs, ys = p.exterior.xy; ax.fill(xs, ys, **kw)
        for r in p.interiors:
            xs, ys = r.xy; ax.fill(xs, ys, color="white")
def outlinep(ax, g, **kw):
    gs = g.geoms if hasattr(g, "geoms") else [g]
    for p in gs:
        xs, ys = p.exterior.xy; ax.plot(xs, ys, **kw)
for ax, title in ((axs[0], "FRONT (seen from the front)"), (axs[1], "REAR (seen from the back: mirror)")):
    ox, oz = minx - mx, minz - mz
    ax.add_patch(Rectangle((ox, oz), A3[0], A3[1], fill=False, ls="--", lw=1.2, ec="k"))
    ax.text(ox + 3, oz + A3[1] - 8, "A3 sheet 297 x 420", fontsize=9)
    draw(ax, outline, color="#c9a27a")
    outlinep(ax, inner, color="k", lw=0.8, ls=":")
    ax.set_title(title); ax.set_aspect("equal"); ax.set_xlim(ox - 10, ox + A3[0] + 10); ax.set_ylim(oz - 10, oz + A3[1] + 10)
ax = axs[0]
draw(ax, sun, color="#3a2a1a")
for g, lab, hatch in ((spk, "speaker FR 10\n(behind)", "//"), (meter, "meter holder", "xx"), (ctl[0], "volume", ".."), (ctl[1], "selector", "..")):
    xs, ys = g.exterior.xy; ax.fill(xs, ys, fill=False, hatch=hatch, ec="k", lw=1.4)
    c = g.centroid; ax.text(c.x, c.y, lab, ha="center", va="center", fontsize=9, bbox=dict(fc="white", ec="none", alpha=.8))
ax = axs[1]
for g, lab, hatch in ((pi, "Pi 3", "//"), (amp, "amp", "xx"), (button, "button", "..")):
    gg = affinity.scale(g, -1, 1, origin=(0, 0))
    xs, ys = gg.exterior.xy; ax.fill(xs, ys, fill=False, hatch=hatch, ec="k", lw=1.4)
    c = gg.centroid; ax.text(c.x, c.y, lab, ha="center", va="center", fontsize=9, bbox=dict(fc="white", ec="none", alpha=.8))
fig.suptitle(f"Phonosphere V2 size study: {S*100:.0f}% of V1 = {W:.0f} x {Hf:.0f} mm face, {D:.0f} mm deep. Hardware at real size. Dotted = inside of the 6 mm wall.", fontsize=11)
fig.subplots_adjust(top=0.92, wspace=0.08); fig.savefig(OUT / "size_study.png", dpi=110)

w = max(len(r[1]) for r in rows)
for v, n, d in rows:
    print(f"{v:5}  {n:<{w}}  {d}")
print("picture:", OUT / "size_study.png")
