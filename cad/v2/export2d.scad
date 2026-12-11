// V2 size study: export V1's 2D art at V1 size (scaled in Python). Hardware is placed separately, at real size.
include <../wood_face.scad>
what = "outline";
layer = "none";            // (wood_face.scad would also draw its front layer)
if (what == "outline") outline2d();
if (what == "sunburst") sunburst_cut2d();
if (what == "grille") grille2d();
if (what == "mould_outer") moulding2d(10, 18);
if (what == "mould_inner") moulding2d(24, 29);
if (what == "pilasters") for (x = pil) translate([x, 0]) layer2d("pilaster_1");
