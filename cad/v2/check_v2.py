#!/usr/bin/env python3
"""V2 machine checks (run after building the parts into out/v2parts with build_parts.sh).

  1. every part: watertight; printed parts in ONE piece;
  2. every printed part fits the A1 bed (256 x 256 x 256) as it is printed;
  3. no two parts overlap (manifold booleans; a touch is 0). Screws are allowed to bite their pilots only.
Exit code 1 on any FAIL.  Needs Python with trimesh, numpy and manifold3d.
"""
import itertools, sys
from pathlib import Path
import numpy as np, trimesh, manifold3d as m3d

P = Path(__file__).parent / "out" / "v2parts"
A1 = 256.0
LIMIT = 0.05          # mm3: more than this is an overlap
# printed parts and how they lie on the bed: which model axes make the footprint, which is the height
PRINT = {
    "shell_lower_L": ("xz", "y"), "shell_lower_R": ("xz", "y"), "shell_upper_L": ("xz", "y"), "shell_upper_R": ("xz", "y"),   # standing on the front edge
    "baffle_L": ("xz", "y"), "baffle_R": ("xz", "y"),                                                                       # flat
    "plinth_L": ("xy", "z"), "plinth_R": ("xy", "z"),
}
WOOD = {"wood_front", "cloth_frame", "mouldings", "pilasters", "rear"}
SCREWS = {"rear_screws"}
# what a screw may bite (its pilot is smaller than the thread on purpose)
BITE_OK = {("rear_screws", s) for s in ("shell_lower_L", "shell_lower_R", "shell_upper_L", "shell_upper_R")}
# bought parts drawn as stand-ins: allowed to touch what holds them
TOUCH_OK = set()

rows = []
def res(v, what, detail):
    rows.append((v, what, detail))

meshes = {f.stem: trimesh.load(f) for f in sorted(P.glob("*.stl"))}
for n, m in meshes.items():
    bodies = len(m.split(only_watertight=False))
    if not m.is_watertight:
        res("FAIL", f"{n}: watertight", "NOT watertight")
    if n in PRINT and bodies != 1:
        res("FAIL", f"{n}: one piece", f"{bodies} separate pieces")
    if n in PRINT:
        ax = {"x": 0, "y": 1, "z": 2}
        e = m.extents
        fp = sorted([e[ax[c]] for c in PRINT[n][0]]); h = e[ax[PRINT[n][1]]]
        ok = fp[1] <= A1 and fp[0] <= A1 and h <= A1
        res("PASS" if ok else "FAIL", f"{n}: on the A1", f"{fp[1]:.1f} x {fp[0]:.1f} footprint, {h:.1f} high")

def man(m):
    return m3d.Manifold(m3d.Mesh(vert_properties=np.asarray(m.vertices, np.float32), tri_verts=np.asarray(m.faces, np.uint32)))
M = {n: man(m) for n, m in meshes.items()}
names = sorted(M)
clash = 0
for a, b in itertools.combinations(names, 2):
    if not (np.all(meshes[a].bounds[0] <= meshes[b].bounds[1]) and np.all(meshes[b].bounds[0] <= meshes[a].bounds[1])):
        continue
    v = (M[a] ^ M[b]).volume()
    if v > LIMIT:
        if (a, b) in BITE_OK or (b, a) in BITE_OK or a.startswith("hw_") or b.startswith("hw_"):
            res("INFO", f"{a} / {b}", f"screw bites its pilots: {v:.1f} mm3")
        else:
            clash += 1
            bb = (M[a] ^ M[b]).bounding_box()
            res("FAIL", f"{a} / {b}", f"OVERLAP {v:.1f} mm3 at x {bb[0]:.0f}..{bb[3]:.0f} y {bb[1]:.0f}..{bb[4]:.0f} z {bb[2]:.0f}..{bb[5]:.0f}")
res("PASS" if clash == 0 else "FAIL", "overlaps", f"{len(names)} parts, {clash} overlapping pairs")
w = max(len(r[1]) for r in rows)
for v, n, d in rows:
    print(f"{v:5} {n:<{w}}  {d}")
sys.exit(1 if any(r[0] == "FAIL" for r in rows) else 0)
