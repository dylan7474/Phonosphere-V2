#!/usr/bin/env python3
"""Pull-apart 3D viewer of the REAL V2 model, from the checked parts in out/v2parts (run build_parts.sh first)."""
import json, os
import numpy as np, trimesh
HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.environ.get("V2_VIEW_OUT", os.path.join(os.path.dirname(os.path.abspath(__file__)), "view")); os.makedirs(OUT, exist_ok=True)   # in the repo (cad/v2/view); was the media share only
# file, name shown, colour, pull-apart direction (viewer: x right, y up, z towards you = the front)
PARTS = [
 ("knobs", "Knobs (V1's)", (.25,.16,.1), (0,0,7.5)),
 ("trims", "Plaque, escutcheon (black, flush lettering)", (.17,.17,.17), (0,0,6.5)),
 ("trims_lettering", "Plaque name + 1-6 numbers (white inlay)", (.95,.92,.87), (0,0,6.5)),
 ("pilasters", "Pilasters (3 mm ply, 3 layers)", (.45,.27,.14), (0,0,5.5)),
 ("mouldings", "Mouldings (3 mm ply, 2 rings)", (.5,.3,.16), (0,0,5)),
 ("wood_front", "Wooden front (3 mm ply, ONE sheet)", (.72,.5,.28), (0,0,4)),
 ("meter", "Meter + holder, clamp", (.75,.75,.72), (0,0,2.2)),
 ("bezel_black", "Meter bezel (black)", (.17,.17,.17), (0,0,2.2)),
 ("bezel_white", "Meter bezel: white collar + grooves", (.95,.92,.87), (0,0,2.2)),
 ("hw_screws_trims", "Trim screws (M3 x 8, from behind)", (.85,.86,.9), (0,0,3.0)),
 ("controls", "Volume encoder + selector switch (bodies)", (.15,.15,.17), (0,0,1.9)),
 ("cloth", "Grille cloth", (.83,.76,.6), (0,0,1.7)),
 ("cloth_frame", "Cloth frame (3 mm ply, on the baffle's posts)", (.95,.9,.78), (0,0,1.4)),
 ("hw_screws_cloth", "Cloth frame screws (wood 3 x 12)", (.85,.86,.9), (0,0,1.1)),
 ("led_strip", "LED strip (COB, in the baffle's channel)", (1,.85,.3), (0,0,.45)),
 ("hw_screws_baffle", "Baffle + speaker screws", (.85,.86,.9), (0,0,-.35)),
 ("speaker", "Speaker FR 10 (on the baffle's front)", (.12,.12,.12), (0,0,.7)),
 ("baffle_L", "Speaker baffle, left (LED channel, cloth posts)", (.55,.55,.58), (-.3,0,0)),
 ("baffle_R", "Speaker baffle, right", (.48,.48,.5), (.3,0,0)),
 ("shell_lower_L", "Shell, lower left", (.8,.8,.82), (-1.6,-.4,-1.6)),
 ("shell_lower_R", "Shell, lower right", (.72,.72,.74), (1.6,-.4,-1.6)),
 ("shell_upper_L", "Shell, upper left", (.72,.72,.74), (-1.6,1.4,-1.6)),
 ("shell_upper_R", "Shell, upper right", (.8,.8,.82), (1.6,1.4,-1.6)),
 ("electronics", "Pi 3 + amp, on the base", (.2,.55,.3), (0,1.8,-1.6)),
 ("hw_screws_front", "Front screws (wood 3 x 12, from inside)", (.85,.86,.9), (0,0,-1.0)),
 ("hw_bolts_shell", "Shell bolts + nuts (M3)", (.85,.86,.9), (0,.6,-1.6)),
 ("hw_screws_plinth", "Plinth screws (M3 x 12, from inside)", (.85,.86,.9), (0,-1.1,-1.6)),
 ("plinth_L", "Plinth, left (lip holds the front's bottom edge)", (.45,.28,.15), (-.8,-2.2,-1.6)),
 ("plinth_R", "Plinth, right", (.42,.26,.14), (.8,-2.2,-1.6)),
 ("rear", "Wooden rear (3 mm ply, A3)", (.72,.5,.28), (0,0,-5)),
 ("rear_screws", "Rear screws + washers (M3 x 8)", (.85,.86,.9), (0,0,-6.5)),
 ("button", "Back button (16 mm)", (.8,.8,.82), (0,0,-5.7)),
]
def verts(m):
    v = []; vf = m.vertex_faces; fn = m.face_normals; fa = m.area_faces
    for fi, face in enumerate(m.faces):
        n0 = fn[fi]
        for vi in face:
            near = vf[vi][vf[vi] >= 0]; ns = fn[near]; ok = ns @ n0 > 0.906
            n = (ns[ok] * fa[near][ok][:, None]).sum(0); n = n / (np.linalg.norm(n) or 1)
            x, y, z = m.vertices[vi]
            v += [round(float(x), 2), round(float(z), 2), round(float(-y), 2), round(float(n[0]), 2), round(float(n[2]), 2), round(float(-n[1]), 2)]
    return v
parts = []
for key, name, col, k in PARTS:
    m = trimesh.load(f"{HERE}/out/v2parts/{key}.stl")
    parts.append(dict(name=name, col=col, k=k, v=verts(m)))
h = open(f"{HERE}/viewer_template.html").read().replace("/*DATA*/[]", json.dumps(parts, separators=(",", ":")))
h = h.replace("Phonosphere V2 mock-up", "Phonosphere V2").replace("Not for printing yet.", "The real model: every part checked (fits the A1, no overlaps).")
open(f"{OUT}/V2_model_3d.html", "w").write(h)
print("wrote", f"{OUT}/V2_model_3d.html", round(os.path.getsize(f"{OUT}/V2_model_3d.html") / 1e6, 1), "MB")
