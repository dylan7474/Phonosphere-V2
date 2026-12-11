// The Phonosphere's face in real wood: flat layers for a laser cutter, as DXF.
//
// As on the 1930s sets, the sunburst is cut into the face itself (no separate fretwork):
//   front  - 3 mm walnut-veneered ply: the face, the fret cut into it
//   back   - 6 mm birch ply behind it: the same fret (it doubles the rays' strength), the
//            controls' D pockets, the cloth frame's screw holes
// together the 9 mm face the cabinet is drawn for (face_t). The "stepped" option adds the
// mouldings and the fluted pilasters as 3 mm walnut layers glued on the front.
//
//   openscad -D 'layer="front"' -o front_3mm_walnut.dxf wood_face.scad      (see make_wood.sh)
//
// Drawn as seen from the front: x across, y up (the cabinet's z). mm.

include <phonosphere.scad>
part = "none";              // (the cabinet itself draws nothing here)
layer = "front";

port_mouth2d = [[-port_w / 2, port_z0], [port_w / 2, port_z0 + port_h]];
module holes2d(d, pts) for (p = pts) translate(p) circle(d = d, $fn = 32);
module port2d() translate([-port_w / 2, port_z0]) square([port_w, port_h]);
module meter2d() translate([0, meter_z]) offset(r = 4) square(meter_win - [8, 8], center = true);
module fret_holes2d() sunburst_cut2d();                              // the gaps between the rays, slivers left as wood

module front2d() difference() {
    outline2d();
    fret_holes2d();
    port2d();
    translate([-port_w / 2, port_z0]) square([port_w, grille_base - port_z0 + 1]);   // the port joined to the grille:
    meter2d();                                       // no 6 mm strip of 3 mm ply to snap (the louvre covers it)
    holes2d(ctl_hole, [for (sx = [-1, 1]) [sx * knob_x, controls_z]]);
    holes2d(clear_d, concat(trim_fix, meter_fix));   // (no screws through the front: the face is screwed from inside)
}
module back2d() difference() {
    outline2d();
    fret_holes2d();
    port2d();
    meter2d();
    for (sx = [-1, 1]) translate([sx * knob_x, controls_z]) mirror([0, 1]) ctl_d2d(0.15);   // flat at the bottom
    holes2d(clear_d, concat(trim_fix, meter_fix));
    holes2d(2.5, edge_lugs());                               // the face fixes from inside: wood screws (3 x 12) through the lugs
    holes2d(2, cloth_fix);                                   // the cloth frame: wood screws (3 x 8) into this layer
}

// The stepped option: mouldings round the arch (two steps) and the pilasters (three layers).
pil = [for (sx = [-1, 1]) sx * pil_x];
module pil_shaft2d() translate([-11, plinth_h + 20]) square([22, spring - plinth_h - 26]);
module pil_ends2d() { translate([-15, plinth_h + 12]) square([30, 9]); translate([-15, spring - 17]) square([30, 7]); }
module pil_top2d() translate([-12, spring - 11]) square([24, 5]);
module flutes2d() for (fx = [-6, 0, 6]) hull() for (z = [plinth_h + 30, spring - 20]) translate([fx, z]) circle(d = 3.2, $fn = 16);
module pilasters_clear2d() for (x = pil) translate([x, 0]) offset(delta = 0.5) { pil_shaft2d(); pil_ends2d(); }
module moulding2d(d0, d1) difference() { mould2d(d0, d1); pilasters_clear2d(); }

module layer2d(name) {
    if (name == "front") front2d();
    if (name == "back") back2d();
    if (name == "moulding_outer") moulding2d(10, 18);
    if (name == "moulding_inner") moulding2d(24, 29);
    if (name == "moulding_inner_top") moulding2d(24.75, 28.25);
    // one pilaster's three layers (two of each: the pair are the same)
    if (name == "pilaster_1") union() { pil_shaft2d(); pil_ends2d(); }
    if (name == "pilaster_2") union() { difference() { pil_shaft2d(); flutes2d(); } pil_ends2d(); }
    if (name == "pilaster_3") union() { pil_ends2d(); pil_top2d(); }
}

// Previews: the whole face, layers coloured.
module preview(stepped) {
    color("#3b2314") linear_extrude(6) back2d();
    color("#7a4a2a") translate([0, 0, 6]) linear_extrude(3) front2d();
    if (stepped) {
        color("#6b3f22") translate([0, 0, 9]) linear_extrude(3) { moulding2d(10, 18); moulding2d(24, 29); }
        color("#7a4a2a") translate([0, 0, 12]) linear_extrude(3) moulding2d(24.75, 28.25);
        for (x = pil) translate([x, 0]) {
            color("#6b3f22") translate([0, 0, 9]) linear_extrude(3) layer2d("pilaster_1");
            color("#7a4a2a") translate([0, 0, 12]) linear_extrude(3) layer2d("pilaster_2");
            color("#6b3f22") translate([0, 0, 15]) linear_extrude(3) layer2d("pilaster_3");
        }
    }
}

if (layer == "preview_flat") preview(false);
else if (layer == "preview_stepped") preview(true);
else layer2d(layer);

// Printed proofs (before the wood is cut): sections of the 3 mm front in PLA, and the matching
// sections of the real backing pieces (with their lap joints, bolts and nut traps), to check the fit
// of everything that fixes to the face and the joints. Each fits the MK2.5's bed.
//   lower (z 14-136): the controls, their plates, nuts and knobs, the escutcheon, the meter's window and
//     holes, the bottom fixings' inserts; the backing's left/right lap and its bolts
//   upper (z 136-278): the plaque, the louvre over the port, the fret's foot; all four backing pieces
//     meeting, the lower/upper lap and its bolts
// The front and backing clamp together with M3 x 12 + nuts through the trims' and meter's holes.
proof_z = [["lower", plinth_h - 1, 136], ["upper", 136, grille_base + 76]];   // (up past the fret's first ring: no loose rays)
module proof_slab(which) for (c = proof_z) if (c[0] == which) translate([-120, -50, c[1]]) cube([240, 100, c[2] - c[1]]);
module proof_front(which) rotate([90, 0, 0]) intersection() { yext(0, ctl_skin) front2d(); proof_slab(which); }   // front down
module proof_backing(which, s, upper) rotate([90, 0, 0]) translate([0, -ctl_skin, 0])
    intersection() { face_piece(s, upper, true); proof_slab(which); }                                        // glued face down
if (layer == "proof_lower_front") proof_front("lower");
if (layer == "proof_upper_front") proof_front("upper");
if (layer == "proof_lower_backing_L") proof_backing("lower", -1, false);
if (layer == "proof_lower_backing_R") proof_backing("lower", 1, false);
if (layer == "proof_upper_backing_LL") proof_backing("upper", -1, false);
if (layer == "proof_upper_backing_LR") proof_backing("upper", 1, false);
if (layer == "proof_upper_backing_UL") proof_backing("upper", -1, true);
if (layer == "proof_upper_backing_UR") proof_backing("upper", 1, true);
