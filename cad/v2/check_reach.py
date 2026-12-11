#!/usr/bin/env python3
"""V2 reach audit: every fastener's tool path (v2.scad tools()) against the parts in place at that assembly step."""
import subprocess, sys, tempfile
from pathlib import Path
import numpy as np, trimesh, manifold3d as m3d
HERE = Path(__file__).parent; P = HERE / "out" / "v2parts"
SHELL = ["shell_lower_L", "shell_lower_R", "shell_upper_L", "shell_upper_R"]
FRONT = ["wood_front", "mouldings", "pilasters", "meter", "bezel_black", "bezel_white", "trims", "trims_lettering", "knobs", "cloth_frame"]
STEPS = {   # step: (what is in place, what it means)
    "shell": (SHELL, "hex key on the shell's bolts, from the open front/back"),
    "plinth": (SHELL + ["plinth_L", "plinth_R"], "screwdriver straight down on the plinth's screws"),
    "front": (SHELL + ["plinth_L", "plinth_R"] + FRONT, "screwdriver from the open back on the front's screws"),
    "baffle": (SHELL + ["plinth_L", "plinth_R"] + FRONT + ["baffle_L", "baffle_R", "speaker"], "screwdriver from the open back on the baffle's screws"),
}
def man(m): return m3d.Manifold(m3d.Mesh(vert_properties=np.asarray(m.vertices, np.float32), tri_verts=np.asarray(m.faces, np.uint32)))
bad = 0
for step, (parts, what) in STEPS.items():
    with tempfile.TemporaryDirectory() as d:
        subprocess.run(["openscad", "-q", "--backend=manifold", "-D", f'v2part="tools_{step}"', "-o", f"{d}/t.stl", str(HERE / "v2.scad")], check=True, capture_output=True)
        tool = trimesh.load(f"{d}/t.stl")
    pieces = tool.split(only_watertight=False)
    T = man(tool); hits = []
    for n in parts:
        v = (T ^ man(trimesh.load(P / f"{n}.stl"))).volume()
        if v > 0.05:
            bb = (T ^ man(trimesh.load(P / f"{n}.stl"))).bounding_box()
            hits.append(f"{n} ({v:.0f} mm3 at x {bb[0]:.0f}..{bb[3]:.0f} y {bb[1]:.0f}..{bb[4]:.0f} z {bb[2]:.0f}..{bb[5]:.0f})")
    print(f"{'PASS' if not hits else 'FAIL'}  {step:7} {len(pieces):3} tools  {what}")
    for h in hits: print("        blocked by", h)
    bad += bool(hits)
sys.exit(1 if bad else 0)
