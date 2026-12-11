// Phonosphere V2: the real model (2026-12-07). See PLAN.md.
//
// V1's master model (phonosphere.scad, via wood_face.scad) with its LAYOUT moved to 96%, so the front and the rear each
// fit an A3 sheet of 3 mm ply. RULE: only positions scale; every component keeps its real size and its own fixing
// pattern (meter, trims, speaker, controls, knobs, Pi, amp). V1's modules for those parts are used as they are.
// What V2 changes is defined here: no sealed pod; the speaker on a printed baffle behind the grille, with the LED ring;
// the shell's joints (bolts only, no pins); one wooden rear; the electronics on the base.
//
// Frame as V1: x across (0 = centre), y front to back (0 = the wooden front's face), z up (0 = under the plinth). mm.
//   openscad --backend=manifold -D 'v2part="shell_lower_L"' -o x.stl v2.scad

include <../wood_face.scad>
layer = "none";              // wood_face.scad: draw nothing by itself
part = "none";               // phonosphere.scad: likewise
front_style = "wood";        // the front is wood on a printed backing
v2part = "assembly";

/* ---------- V2's layout: V1's x 0.96 ---------- */
// PLAIN NUMBERS ONLY here: OpenSCAD works out an overriding value at the place of the FIRST assignment (in V1's file),
// where nothing defined in this file exists yet ("300 * k" came out undefined). Each is V1's value x 0.96.
k = 0.96;
W = 288;  D = 192;  spring = 211.2;  arch_off = 14.4;  plinth_h = 13.44;     // V1: 300, 200, 220, 15, 14
plinth_xs = [-96, -38.4, 38.4, 96];                                          // V1: +-100, +-40
plinth_ys = [28.8, 163.2];                                                   // V1: 30, 170
ply_t = 2.7;                                  // the XREE A3 basswood ply as MEASURED (2026-12-07): sold as 3 mm, 2.7 thick
back_t = 2.7;                                 // the rear: one sheet of that ply (V1: a 6 mm printed back)
face_t = 2.7;                                 // ONE ply front (ply_t), nothing glued behind it (2026-12-07; V1: a 9 mm face)
ctl_skin = 2.7;                               // the one front sheet: also the controls' mounting plate (bushing holes, nut on the front)
cloth_t = 2.7;                                // the cloth frame: the same ply
// the cloth frame's 4 screws, into posts on the baffle (V1: 6 into the face). On V1's ring (cloth_r = R - grille_inset + 7
// = 123.16) at 12 and 35 degrees: each post is 6+ mm clear of the LED ring and sits behind the front's solid border.
cloth_fix = [[-106.07, 236.81], [-86.49, 281.84], [106.07, 236.81], [86.49, 281.84]];
grille_inset = 42.24;  grille_base = 193.92;                                 // V1: 44, 202
spk_z = 251.52;  plaque_z = 151.68;  meter_z = 101.76;  controls_z = 39.36;  knob_x = 57.6;  pil_x = 103.68;   // V1: 262, 158, 106, 41, 60, 108
port_z0 = 178.56;                             // V1: 186. V2 has NO port slot and NO louvre (2026-12-09: no pod, so no bass port; the LED strip
                                              // would have shown through it). Kept only as the cloth frame's reference height.
button_z = 144;                               // V1: 150
// the trims' screws: each trim's own pattern (V1: +-32 plaque, +-68 louvre, knob_x +-26 escutcheon) at the trim's new place
// (plaque_z 151.68, louvre_z = port_z0 + port_h / 2 = 183.56, controls_z - 4 = 35.36, knob_x 57.6)
trim_fix = [[-32, 151.68], [32, 151.68], [31.6, 35.36], [83.6, 35.36]];   // (the louvre's pair dropped 2026-12-09: no louvre, no slot)
// the sunburst's art scales with the face (V1's numbers x k; the rays stay 6 mm: wood strength)
module fret2d() {
    rib = 6; hub_r = 26 * k;
    module ray(a, r0) rotate(90 + a) translate([r0, -rib / 2]) square([H, rib]);
    intersection() {
        grille2d();
        translate([0, grille_base]) union() {
            circle(r = hub_r);
            for (a = [-75 : 25 : 75]) ray(a, 0);
            for (a = [-62.5 : 25 : 62.5]) ray(a, 70 * k);
            for (a = [-68.75 : 12.5 : 68.75]) ray(a, 125 * k);
            for (r = [70, 125] * k) difference() { circle(r = r + rib / 2); circle(r = r - rib / 2); }
        }
    }
    difference() { offset(delta = 7) grille2d(); grille2d(); }
}

// V1's pod is not built in V2: its top plates' load-time checks don't apply (V1 itself is unchanged)
top_plates = [[0, 0, -1e6]];
function tp_arch_in(x) = 1e6;
pod_top = 1e6;

/* ---------- V2's own numbers ---------- */
// The crown, rounded (2026-12-09, user: "a peak at the top rather than a smooth curve"): V1's gothic arch is two arcs
// (radius R, centres +-arch_off) meeting at a 10 degree point. A circle of radius arch_f, tangent inside both arcs, replaces
// the top between x = +-45: no point, the top 2.3 mm lower, the rest of the arch exactly V1's.
arch_f  = 120;
arch_zc = spring + sqrt(pow(R - arch_f, 2) - arch_off * arch_off);    // the rounding's centre (on x = 0)
crown_in = arch_zc + arch_f - t;                                      // the inside of the arch at x = 0
module outline2d(grow = 0) {
    zt = spring + (arch_zc - spring) * (R + grow) / (R - arch_f);    // where the rounding meets the arcs (on the line from each arc's centre)
    union() {
        translate([-W / 2 - grow, plinth_h]) square([W + 2 * grow, spring - plinth_h + 0.01]);
        intersection() {
            translate([-arch_off, spring]) circle(r = R + grow);
            translate([arch_off, spring]) circle(r = R + grow);
            translate([-W / 2 - grow, spring]) square([W + 2 * grow, zt - spring + 0.01]);
        }
        translate([0, arch_zc]) circle(r = arch_f + grow);
    }
}
// The speaker's baffle: a printed plate across the top of the cabinet, behind the grille cloth. The LED ring on its
// front lights the cloth; the speaker screws to it. It sits on a lip round the walls and is screwed to it from behind.
baf_z0 = 160 * k + 6;        // its bottom edge (clear of the meter (top 132) and the plaque's screws (149-155))
lip_y0 = 18;  lip_w = 10;    // the lip: stepped out of the wall from y = 18 (45 degrees: prints standing on the front edge); its screws
                             // 5 mm from the wall (at 4, a screwdriver scraped the wall: reach audit)
baf_y  = lip_y0 + lip_w;     // ...its face, where the baffle sits: y = 28
baf_t  = 6;
baf_fl = 3;                  // the baffle's bottom flange, forward to the backing: closes the glow chamber's floor
led_r  = 77;  led_w = 9;  led_d = 1.2;   // the LED strip's channel round the speaker (the frame's corners are 143 across)
cnr_clr = 0.5;               // clearance round notches

/* ---------- lugs: the front (screwed from inside into the backing) and the rear (screwed from outside) ---------- */
function edge_lugs() = concat(
    [for (sx = [-1, 1]) for (z = [bay_floor + 14, 106, 186]) [sx * (W / 2 - t - 6), z]],
    [for (a = [30, 60]) for (sx = [-1, 1]) let (r = R - t - arch_lug_off) [sx * (r * cos(a) - arch_off), spring + r * sin(a)]],
    [for (sx = [-1, 1]) [sx * 24, bay_floor + 6]]);
// the front lugs sit 12-14 mm along the wall from the rear ones, so a screwdriver from the open back reaches them
fl_shift = [[0, 14], [0, 14], [0, -14], [0, 14], [0, 14], [0, -14],
            [-7, -12.1], [7, -12.1], [-12.1, -7], [12.1, -7],
            [12, 0], [-12, 0]];                     // floor lugs: INWARD (outward they met the volume control)
// the FRONT is fixed by the 10 side and arch lugs only: their wood screws (3 x 12, through the 8 mm lug) bite the 2.7 mm front and
// 1.3 mm of the 2.7 mm outer moulding glued over it (the lugs sit 11-12 mm in from the edge: inside the moulding's band, 9.6-17.3)
function front_lugs() = [for (i = [0 : 9]) edge_lugs()[i] + fl_shift[i]];
fl_t = 8;              // 3 x 12 wood screw: 8 through the lug, 4 into the 5.4 mm of front + outer moulding (1.4 mm left over its tip)
arch_lug_hw = 6;             // no pod now: the arch lugs can be 12 wide, as the others
arch_lug_pilot = 4.5;
lug_pilot = 5;
// a rear lug as V1's wedge, without the pod
module back_lug(i) intersection() {
    let (l = edge_lugs()[i], d = edge_lug_dirs()[i], e = [-d[1], d[0]],
         hw = (i >= 6 && i < 10) ? arch_lug_hw : 6,
         c = [for (sd = [-1, 1]) for (se = [-1, 1]) [l[0] + sd * hw * d[0] + se * hw * e[0], l[1] + sd * hw * d[1] + se * hw * e[1]]],
         p = [for (q = c) q[0] * d[0] + q[1] * d[1]], pm = min(p))
    hull() {
        for (k2 = [0 : 3]) translate([c[k2][0] - 0.005, y_back_in - 0.01, c[k2][1] - 0.005]) cube([0.01, 0.01, 0.01]);
        for (k2 = [0 : 3]) translate([c[k2][0] - 0.005, y_back_in - min(lug_g * (p[k2] - pm), lug_max) - 0.01, c[k2][1] - 0.005]) cube([0.01, 0.01, 0.01]);
        for (k2 = [0 : 3]) translate([c[k2][0] + d[0] * lug_embed - 0.005, y_back_in - min(lug_g * (p[k2] - pm), lug_max) - 0.01, c[k2][1] + d[1] * lug_embed - 0.005]) cube([0.01, 0.01, 0.01]);
        for (k2 = [0 : 3]) translate([c[k2][0] + d[0] * lug_embed - 0.005, y_back_in - 0.01, c[k2][1] + d[1] * lug_embed - 0.005]) cube([0.01, 0.01, 0.01]);
    }
    yext(y_front_in, y_back_in) outline2d();
}

/* ---------- the baffle's lip and its screws ---------- */
module lip_band2d(w) intersection() { difference() { inner2d(0.5); inner2d(-w); } translate([-W, baf_z0 + baf_fl + cnr_clr]) square([2 * W, H]); }   // (0.5 into the wall; above the baffle's flange)
// the baffle's screws into the lip (from behind, through the baffle): on the lip's centre line
function lip_pts() = concat(
    [for (sx = [-1, 1]) for (z = [198, spring + 22]) [sx * (W / 2 - t - lip_w / 2), z]],   // 198 (was baf_z0 + 12 = 171.6: inside the front lug's screwdriver slot (z 167.5-176.5), no lip to bite; 192 put the driver on the rear lug at z 180-192; 2026-12-09)
    [for (a = [45, 75]) for (sx = [-1, 1]) let (r = R - t - lip_w / 2) [sx * (r * cos(a) - arch_off), spring + r * sin(a)]]);
lip_st = 0.4;   // step: 0.4 mm (two layers). At 1 mm the step's corner at a screwdriver slot leaned out 1.4 mm (Fit2Print BLOCK)
module lip() for (i = [0 : round(lip_w / lip_st) - 1]) yext(lip_y0 + i * lip_st, min(baf_y, lip_y0 + (i + 1) * lip_st + 0.01)) lip_band2d((i + 1) * lip_st);

/* ---------- the shell ---------- */
// Four pieces (as V1), each printed standing on its front edge. Joints, all bolts (no pins), each reached with a hex
// key from the open front or back before the face and the rear go on:
//   the floor's centre seam: flanges either side of x = 0, M3 x 12 + nut (trap in the right half), along x;
//   the crown: the same, at the top of the arch (V1 had no bolt here: its pod was in the way);
//   the lower/upper seam on each side: a ledge, M3 x 12 UP through it, the head under it, the nut trapped on top.
// The one-piece wooden front and rear also tie all four pieces together.
ledge_ys = [y_front_in + 36, 75, 120, y_back_in - 20];       // (the first behind the baffle)
seam_ys  = [y_front_in + 21, 75, 120, y_back_in - 20];
crown_ys = [y_front_in + 36, y_back_in - 25];
crown_fl = 20;               // the crown's flanges hang this far; the bolt 14 below the arch (at 5 below, the arch hid the head: reach audit)
crown_bz = crown_in - 14;                 // reached from the open front (behind the baffle's place) and back
module shell_body() difference() {
    intersection() {
        union() {
            yext(y_front_in, y_back_in) difference() { outline2d(); inner2d(); }
            translate([-flange_t, y_front_in, bay_floor - 1]) cube([2 * flange_t, y_back_in - y_front_in - 4, flange + 1]);   // (1 mm into the floor: touching only, it came out loose)
            translate([-flange_t, baf_y + baf_t + cnr_clr, crown_in - crown_fl]) cube([2 * flange_t, y_back_in - baf_y - baf_t - cnr_clr - 4, crown_fl + 2]);
            for (sx = [-1, 1]) translate([sx > 0 ? W / 2 - t - flange : -W / 2 + t - 1, baf_y + baf_t + cnr_clr, spring - flange_t])
                cube([flange + 1, y_back_in - baf_y - baf_t - cnr_clr - 4, 2 * flange_t]);    // (1 mm into the wall)
            for (i = [0 : len(front_lugs()) - 1]) let (l = front_lugs()[i], d = edge_lug_dirs()[i])     // (each reaches 1.5 mm into its wall)
                hull() for (j = [0, 1.5]) translate([l[0] - 6 + j * d[0], y_front_in, l[1] - 6 + j * d[1]]) cube([12, fl_t, 12]);
            for (i = [0 : len(edge_lugs()) - 1]) back_lug(i);
            lip();
            base_posts();
        }
        yext(y_front_in, y_back_in) outline2d();
    }
    // floor seam and crown: along x, nut trap in the right half
    for (y = seam_ys) xbolt(y, bay_floor + flange / 2);
    for (y = crown_ys) xbolt(y, crown_bz);
    // the side seams: up through the ledges, the nut's trap from the top
    for (sx = [-1, 1]) for (y = ledge_ys) {
        zcyl(sx * (W / 2 - t - flange / 2), y, spring - flange_t - 1, spring + flange_t + 1, clear_d);
        translate([sx * (W / 2 - t - flange / 2), y, spring + flange_t - nut_h]) rotate(30) cylinder(d = nut_d, h = nut_h + 1, $fn = 6);
    }
    for (x = plinth_xs) for (y = plinth_ys) zcyl(x, y, plinth_h - 1, bay_floor + 1, clear_d);   // the plinth's screws
    for (l = front_lugs()) ycyl(l[0], l[1], y_front_in - 1, y_front_in + 9, clear_d);
    // the screwdriver's way through the lip: a SLOT right across the lip's width (a 9 mm hole left a 0.5 mm sliver of lip on its far
    // side, which printed in mid-air: Fit2Print BLOCK on both upper shells, 2026-12-07). From 0.5 off the wall to past the lip's edge.
    for (i = [0 : len(front_lugs()) - 1]) let (l = front_lugs()[i], d = edge_lug_dirs()[i]) if (l[1] > baf_z0 - 4)
        hull() for (j = [0, 8]) ycyl(l[0] - j * d[0], l[1] - j * d[1], lip_y0 - 1, baf_y + 1, 9);
    for (i = [0 : len(edge_lugs()) - 1]) let (l = edge_lugs()[i]) ycyl(l[0], l[1], y_back_in - ((i >= 6 && i < 10) ? arch_lug_pilot : lug_pilot), y_back_in + 1, insert_d);
    for (p = lip_pts()) ycyl(p[0], p[1], baf_y - 4, baf_y + 1, insert_d);                     // the baffle's screws' pilots
    for (h = pi_holes()) zcyl(h[0], h[1], bay_floor - 4, bay_floor + 4, 2.1);                     // the Pi's M2.5 male-female standoffs screw in here
    base_voids();
}
module xbolt(y, z) {
    xcyl(-flange_t - 1, flange_t + 1, y, z, clear_d);
    translate([flange_t - nut_h, y, z]) rotate([0, 90, 0]) rotate(30) cylinder(d = nut_d, h = nut_h + 1, $fn = 6);
}
module shell_lower(s) intersection() { shell_body(); side(s); zslab(0, spring); }
module shell_upper(s) intersection() { shell_body(); side(s); zslab(spring, H + 1); }

/* ---------- the baffle (two halves, a half-lap at x = 0) ---------- */
module baffle2d() difference() {
    intersection() { inner2d(-cnr_clr); translate([-W, baf_z0]) square([2 * W, H]); }
    translate([0, spk_z]) circle(d = spk_cutout);
    for (sx = [-1, 1]) translate([sx > 0 ? W / 2 - t - flange - cnr_clr : -W / 2, spring - flange_t - cnr_clr]) square([flange + t + cnr_clr, 2 * flange_t + 2 * cnr_clr]);   // the ledges
    translate([-flange_t - cnr_clr, crown_in - crown_fl - cnr_clr]) square([2 * (flange_t + cnr_clr), H]);                                                    // the crown flange
    for (p = lip_pts()) translate(p) circle(d = clear_d, $fn = 24);
    for (a = [45 : 90 : 315]) translate([0, spk_z] + spk_slot_c / 2 * [cos(a), sin(a)]) circle(d = insert_d, $fn = 24);   // the speaker's screws (its own pattern)
    translate([-led_r - 14, spk_z - 30]) circle(d = 7, $fn = 24);                                                          // the LED strip's wires, through to the back
}
module baffle_whole() difference() {
    union() {
        yext(baf_y, baf_y + baf_t) baffle2d();
        for (p = cloth_fix) ycyl(p[0], p[1], face_t + spacer_h + cloth_t, baf_y + 0.5, 8);   // the cloth frame's posts
        intersection() {        // the flange along the bottom, forward to the front (0.5 mm short of it)
            yext(y_front_in + cnr_clr, baf_y + 0.01) intersection() { inner2d(-cnr_clr); translate([-W, baf_z0]) square([2 * W, baf_fl]); }
        }
    }
    translate([0, baf_y - 0.01, spk_z]) rotate([-90, 0, 0]) difference() { cylinder(r = led_r + led_w / 2, h = led_d); cylinder(r = led_r - led_w / 2, h = led_d + 1); }
    for (p = cloth_fix) ycyl(p[0], p[1], face_t + spacer_h + cloth_t - 1, face_t + spacer_h + cloth_t + 10, ply_pilot);
    for (l = front_lugs()) if (l[1] > baf_z0 - 8 && l[1] < baf_z0 + 8) ycyl(l[0], l[1], y_front_in, baf_y + 1, 13);   // clear of a front lug and its screw
}
ply_pilot = 2.2;   // a 3 mm wood screw's pilot
lap_b = 12;     // the baffle halves' half-lap
// the lap's two M3 x 8 screws (2026-12-09: was M3 x 6 at baf_z0 + 15 and the crown; one screw length for the whole radio):
// 63 above/below the speaker's centre, between its 105 mm frame (edge 52.5) and the LED strip (inner edge 73). A 2 mm boss
// on the right half's front takes the longer thread (at the old places the tip would have hit the LED strip).
lap_zs = [spk_z - 63, spk_z + 63];  lap_boss_d = 7;  lap_boss_h = 2;
lip_cb = 2;     // the lip screws' heads sink 2 mm into the baffle's back: M3 x 8 bites the lip as deep as M3 x 10 did (the 45-degree lip can't take a deeper pilot)
module baffle_half(s) difference() {
    union() {
        intersection() { baffle_whole(); side(s); }
        if (s < 0) intersection() { baffle_whole(); translate([0, baf_y + baf_t / 2, -1000]) cube([lap_b, baf_t, 3000]); }   // the left half's tab, behind the right
        if (s > 0) for (z = lap_zs) ycyl(lap_b / 2, z, baf_y - lap_boss_h, baf_y + 0.01, lap_boss_d);                        // the bosses for the lap screws
    }
    if (s > 0) translate([-0.01, baf_y + baf_t / 2 - 0.2, -1000]) cube([lap_b + 0.2, baf_t, 3000]);                       // the right half's rebate
    for (z = lap_zs) ycyl(lap_b / 2, z, baf_y - lap_boss_h - 1, baf_y + baf_t + 1, s < 0 ? clear_d : insert_d);   // a screw through the lap
    for (p = lip_pts()) ycyl(p[0], p[1], baf_y + baf_t - lip_cb, baf_y + baf_t + 1, 6.6);                     // the lip screws' head pockets (on the bed face: no overhang)
}

/* ---------- the electronics, on the base (right of the centre seam, the amp left of it) ---------- */
// The Pi lies with its long side front-to-back (2026-12-11, user: the power socket should face the lead's hole): SD card end at
// the back, GPIO header edge on the left (towards the amp), the edge with the micro-USB power socket on the RIGHT, the socket
// 10.6 mm from the SD end, so the lead runs a few cm from the rear hole. Its back end stays 5 mm short of the plinth screws at
// y 163.2, so a screwdriver still reaches them straight down.
pwr_keep = 45;               // room kept clear straight out from it for the plug and the cable's bend: MEASURED by the user with a real lead, 2026-12-11 (V1 allowed 30)
pi_at  = [W / 2 - t - 1 - pwr_keep - pi3_w, 158 - pi3_l];   // as far right as the plug's room allows (x 36)  // the board's corner nearest (x min = header edge, y min = USB/Ethernet end); it spans pi3_w x pi3_l
pi_pwr = [pi_at[0] + pi3_w, pi_at[1] + pi3_l - 10.6];     // the micro-USB power socket, on the right edge
amp_at = [-40, 80];
function pi_holes() = [for (u = pi3_hole_u) for (v = pi3_hole_v) [pi_at[0] + v, pi_at[1] + pi3_l - u]];   // u from the SD end, v from the header edge
function base_pilots() = concat(pi_holes(), [for (dx = [-1, 1]) [amp_at[0] + dx * amp_hole_dx / 2, amp_at[1] + amp_hole_in]]);
// The amp's reservoir capacitor (470-1000 uF, up to 10 mm across, across the amp's VIN and GND) lies on its side between two
// fins beside the amp, held by a cable tie through both fins; and two cable-tie anchors hold the power lead on its way from the
// rear hole to the Pi (the first just inside the hole: a pull from outside never reaches the Pi). V1 had both on its back panel;
// they were missed when V2 moved the electronics to the base (2026-12-11). Every piece's -y end (downward as the shell prints,
// standing on its front edge) slopes at 45 degrees.
cap_at   = [amp_at[0] - amp_w / 2 - 2 - cap_d / 2 - 2.4, amp_at[1] + 8];   // the capacitor's centre (its axis along y), left of the amp
// The fins (fixed 2026-12-11 after the first lower_L): they were 1.2 mm thick and 14 long, and the 45 degree slope cut away the
// front of the tie slot, so it printed as an open notch (and the slicer stood 77 mm support columns under it). Now 2.4 thick,
// 18 long, 10 high, and the slot sits wholly behind the slope, pointed at +y (up as it prints): a closed hole, no support.
cap_fin_h = 10;  cap_fin_t = 2.4;  cap_fin_l = 18;
cap_fin_x = cap_d / 2 + 0.3 + cap_fin_t / 2;          // each fin's centre from the capacitor's axis (0.3 clear of it)
cap_fin_y0 = cap_at[1] - 9;                            // the fin's sloped (-y) end
// The shell prints standing on its front edge, so +y is UP on the printer: the slot's pointed end faces +y (the first fix
// pointed it at +z, model up, and the slicer still stood columns under the flat +y end).
cap_slot = [4.4, 2.2];                                 // the tie's slot: its flat length along y, its height (z); the point adds height/2 in +y
cap_slot_y0 = cap_fin_y0 + 9.5;                        // 4.3 behind the slope at the slot's top; the point ends 3 short of the fin's back
cap_slot_z0 = bay_floor + 2;
tie_at   = [[124, 165], [112, 181]];                                        // the power lead's anchors: just past the plug, and by the rear hole
module slope_y(len, h) rotate([90, 0, 90]) linear_extrude(1, center = true) polygon([[0, 0], [len, 0], [len, h], [h, h]]);   // (y, z) profile, 45 deg at y = 0
module cap_fins() for (sx = [-1, 1]) translate([cap_at[0] + sx * cap_fin_x, cap_fin_y0, bay_floor - 1])
    scale([cap_fin_t, 1, 1]) slope_y(cap_fin_l, cap_fin_h + 1);
module cap_slot2d() polygon([[0, 0], [cap_slot[0], 0], [cap_slot[0] + cap_slot[1] / 2, cap_slot[1] / 2], [cap_slot[0], cap_slot[1]], [0, cap_slot[1]]]);   // (y, z): pointed at +y, 45 degrees
module tie_anchor(p) translate([p[0], p[1] - 5, bay_floor - 1]) scale([8, 1, 1]) slope_y(10, 7);
module base_voids() {
    for (sx = [-1, 1]) translate([cap_at[0] + sx * cap_fin_x, cap_slot_y0, cap_slot_z0]) rotate([90, 0, 90])
        linear_extrude(cap_fin_t + 2, center = true) cap_slot2d();                                                                  // the tie's slot through each fin
    for (p = tie_at) translate([p[0] - 2.2, p[1] - 6, bay_floor + 1.6]) cube([4.4, 12, 2.6]);                                      // the tie's tunnel under the bar
}
module base_posts() {
    cap_fins();
    for (p = tie_at) tie_anchor(p);
    for (h = pi_holes()) zcyl(h[0], h[1], bay_floor - 1, bay_floor + 3, 7);                 // a 3 mm pad under each brass standoff
    for (dx = [-1, 1]) difference() {      // the amp's posts, each with a 45 degree buttress on its -y side (down as the shell prints, on
        // its front edge): the round posts printed as pegs sticking out sideways and stood on 77 mm support columns (2026-12-11).
        // The buttress grows out of the floor, so every layer sits on the one before; it stays outside the board (y < 80).
        translate([amp_at[0] + dx * amp_hole_dx / 2, amp_at[1] + amp_hole_in, bay_floor - 1]) hull() {
            cylinder(d = amp_post_d, h = amp_lift + 5, $fn = 48);
            translate([-amp_post_d / 2, -amp_post_d / 2 - (amp_lift + 5), 0]) cube([amp_post_d, 0.01, 0.01]);
        }
        zcyl(amp_at[0] + dx * amp_hole_dx / 2, amp_at[1] + amp_hole_in, bay_floor, bay_floor + amp_lift + 5, amp_pilot);
    }
}
module electronics_v2() {
    floor = bay_floor + 3;
    for (h = pi_holes()) color("gold") zcyl(h[0], h[1], floor, floor + standoff_h, 5);
    color("green") translate([pi_at[0], pi_at[1], floor + standoff_h]) cube([pi3_w, pi3_l, 1.6]);
    color("silver") translate([pi_at[0] + 2, pi_at[1] - 2, floor + standoff_h + 1.6]) cube([52, 23, 16]);   // USB + Ethernet (front end)
    color("black") translate([pi_pwr[0] - 1, pi_pwr[1] - 5.5, floor + standoff_h + 1.6]) cube([pwr_keep, 11, 8]);   // the power plug + its bend, kept clear (45 mm measured with a real lead)
    color("navy") translate([amp_at[0] - amp_w / 2, amp_at[1], bay_floor + amp_lift + 4]) cube([amp_w, amp_h, amp_pcb]);
    color("#226") translate([cap_at[0], cap_at[1] - 8, bay_floor + cap_d / 2]) rotate([-90, 0, 0]) cylinder(d = 10, h = 16);   // the capacitor
}

/* ---------- the wooden rear (3 mm, laser cut) ---------- */
module rear2d() difference() {
    outline2d();
    for (l = edge_lugs()) translate(l) circle(d = clear_d, $fn = 24);
    translate([W / 2 - 40, bay_floor + 20]) circle(d = 12);                  // the power lead (V1's hole)
    translate([button_x, button_z]) circle(d = button_d);                     // the back button
    for (x = [-84 : 12 : 84]) translate([x, bay_floor + 18]) offset(r = 2.5) square([0.01, 50], center = false);    // vents, low (the Pi's warmth)...
    for (x = [-60 : 12 : 60]) translate([x, spk_z - 45]) offset(r = 2.5) square([0.01, 90]);                       // ...and high, behind the speaker
}

/* ---------- the wooden front (3 mm, laser cut) = wood_face.scad's front2d with V2's numbers ---------- */
module rear_screws() for (l = edge_lugs()) translate([l[0], D, l[1]]) {   // M3 x 8 pan head + washer: outside the rear, the thread 8 mm in
    rotate([-90, 0, 0]) { cylinder(d = 7, h = 0.5); translate([0, 0, 0.5]) cylinder(d = 5.5, h = 2.4); }
    rotate([90, 0, 0]) cylinder(d = 2.9, h = 8);
}

// V1's face_piece, copied for the backing, with its seam at bk_seam = 0.5 mm BELOW the sunburst's foot (V1: at the foot):
// there, the openings' corners landed exactly on the seam and left edges shared by four faces (not watertight).
// Also its lower pieces' top tab overlaps the piece by 0.01 (it only touched: a loose body).
bk_seam = grille_base - 0.5;
module face_piece(s, upper, backing = false) {
    difference() {
        union() {
            intersection() { face_src(backing); side(s); zslab(upper ? bk_seam : -100, upper ? H + 1 : bk_seam); }
            // tabs past the seams, in the back half of the face's thickness
            if (!upper) intersection() { face_src(backing); side(s); zslab(bk_seam - 0.01, bk_seam + lap);   // V2: overlaps its piece by 0.01 so the two merge (they only touched: a loose tab)
                                         translate([-1000, face_t - lap_t, -1000]) cube([2000, lap_t, 3000]); }
            if (s < 0) intersection() { face_src(backing); zslab(upper ? bk_seam : -100, upper ? H + 1 : bk_seam + (upper ? 0 : lap));
                                        translate([0, face_t - lap_t, -1000]) cube([lap, lap_t, 3000]); }
        }
        // the rebates the neighbours' tabs sit in
        // (tab_clr: 0.25 mm of clearance round each tab, and a shallow countersink at every blind pilot's mouth for the ring of plastic the first print pushed up round the
        // mouth, which stopped the tab seating, 2026-10-29)
        if (upper) translate([-1000, face_t - lap_t - tab_clr, bk_seam - 1]) cube([2000, lap_t + 1 + tab_clr, lap + 1 + tab_clr]);
        if (s > 0) translate([-0.01, face_t - lap_t - tab_clr, -1000]) cube([lap + 0.01 + tab_clr, lap_t + 1 + tab_clr, 3000]);
        // screw holes in the laps: M3 x 8 self-tappers from the BACK, through the tab (a clear hole) into a BLIND pilot in the rebated piece, which stops lap_skin
        // short of the front, so the front face has no holes in it
        if (!backing) {
            for (x = [-120 : 40 : 120]) if (abs(x) > 8) { if (upper) { ypilot(x, bk_seam + lap / 2, lap_skin, face_t + 1, insert_d); pilot_relief(x, bk_seam + lap / 2); } else ycyl(x, bk_seam + lap / 2, -20, face_t + 1, clear_d); }
            for (z = [plinth_h + 30 : 50 : bk_seam - 10]) { if (s > 0) { ypilot(lap / 2, z, lap_skin, face_t + 1, insert_d); pilot_relief(lap / 2, z); } else ycyl(lap / 2, z, -20, face_t + 1, clear_d); }
        }
        // a backing's laps: M3 x 6 bolts from behind into nuts trapped in the rebated piece's glued face
        // (the wood covers them), where there's material (not the fret's gaps or the meter's window)
        if (backing) {
            for (x = backing_row_x) {
                ycyl(x, bk_seam + lap / 2, -20, face_t + 1, clear_d);
                if (upper) translate([x, ctl_skin - 0.01, bk_seam + lap / 2]) rotate([-90, 0, 0]) cylinder(d = nut_d, h = nut_h, $fn = 6);
            }
            for (z = backing_col_z) {
                ycyl(lap / 2, z, -20, face_t + 1, clear_d);
                if (s > 0) translate([lap / 2, ctl_skin - 0.01, z]) rotate([-90, 0, 0]) cylinder(d = nut_d, h = nut_h, $fn = 6);
            }
        }
    }
}



// The pilasters and the mouldings are DECORATION (not components): their shapes scale with the face, like the sunburst.
// (With V1's widths at V2's positions, the inner moulding's legs were 0.8 mm wide beside the pilasters: laser gate, 2026-12-07.)
mould_d = [10, 18, 24, 29] * k;              // V1's moulding offsets (outer ring 10-18, inner 24-29), x k
module pil_shaft2d() translate([-11 * k, plinth_h + 20 * k]) square([22 * k, spring - plinth_h - 26 * k]);
module pil_ends2d() { translate([-15 * k, plinth_h + 12 * k]) square([30 * k, 9 * k]); translate([-15 * k, spring - 17 * k]) square([30 * k, 7 * k]); }
module pil_top2d() translate([-12 * k, spring - 11 * k]) square([24 * k, 5 * k]);
module flutes2d() for (fx = [-6, 0, 6] * k) hull() for (z = [plinth_h + 30 * k, spring - 20 * k]) translate([fx, z]) circle(d = 3.2 * k, $fn = 16);

// The wooden front: wood_face.scad's front2d, plus the pilots for the screws from inside (2.2 mm, hidden under the outer moulding)
// and the slot for the selector's anti-turn pin (V1's slot, under the escutcheon)
module front2d() difference() {
    outline2d();
    fret_holes2d();
    meter2d();
    // The controls mount straight through the 2.7 mm front (2026-12-10): bushing-size holes, the nut on the front under the knob /
    // escutcheon. (Was V1's 16 mm hole + a plate glued behind: on one thin sheet that left nothing for the nut to clamp, and the
    // hole showed; the first front was saved with washers.)
    holes2d(enc_bush_d, [[-knob_x, controls_z]]);
    holes2d(sel_bush_d, [[knob_x, controls_z]]);
    holes2d(clear_d, concat(trim_fix, meter_fix));
    holes2d(2.2, front_lugs());
    // the selector's anti-turn pin: a short slot above the bushing (pin radius 11 measured roughly, so +-1.5); 3 mm of wood to the bushing hole
    translate([knob_x, controls_z]) hull() for (r = [sel_pin_r - 1.5, sel_pin_r + 1.5]) translate([0, r]) circle(d = sel_pin_d + sel_slot_play, $fn = 24);
}
// The controls' plates: V1's (the part's nut sits in the front's 16 mm hole and clamps the plate), laser-cut in 3 mm ply and glued
// behind the front, flat side down as V1 fitted them. The selector's has V1's pin slot.
module ctl_plate2d(sx) translate([sx * knob_x, controls_z]) mirror([0, 1]) difference() {
    if (sx < 0) ctl_d2d(); else circle(d = 36);    // the selector's a 36 mm disc: in V1's 30 mm D its pin slot left a 0.9 mm web (fine printed, not in ply)
    circle(d = sx < 0 ? enc_bush_d : sel_bush_d);
    if (sx > 0) hull() for (r = [sel_pin_r - 1.5, sel_pin_r + 1.5]) translate([0, -r]) circle(d = sel_pin_d + sel_slot_play, $fn = 24);
}
// the cloth frame: V1's shape, laser-cut in 3 mm ply, screwed to the baffle's posts
module cloth_frame2d_v2() difference() { cloth_frame2d(); for (p = cloth_fix) translate(p) circle(d = clear_d, $fn = 24); }
module cloth_frame_v2() yext(face_t + spacer_h, face_t + spacer_h + cloth_t) cloth_frame2d_v2();
// the plinth with a low lip along its top front: the front's bottom edge sits behind it (no lugs there)
module plinth_whole() difference() {
    union() {
        translate([-W / 2 - plinth_out, -plinth_out - 6, 0]) cube([W + 2 * plinth_out, D + 2 * plinth_out + 6, plinth_h]);
        translate([-(W / 2 - 20), -4, plinth_h - 0.01]) cube([W - 40, 3.8, 3]);
    }
    for (x = plinth_xs) for (y = plinth_ys) zcyl(x, y, plinth_h - 10, plinth_h + 1, insert_d);
}



/* ---------- laser sheets (A3 portrait, 297 x 420; 2D, already placed on the sheet) ---------- */
// Kerf: offset by half the kerf (0.10 assumed: the mini front cut this way lined up). Each part is cut with its SEEN face
// UP (masked): the front as drawn, the rear MIRRORED (its outside is the face that shows).
kerf = 0.10;                 // MEASURED 2026-12-07 on the XREE 2.7 mm ply: a 50 mm square cut to 49.9 both ways (user's normal cut setting)
sheet = [297, 420];
module on_sheet() translate([sheet[0] / 2, sheet[1] / 2 - (plinth_h + H) / 2]) children();
module cut_front() on_sheet() offset(delta = kerf / 2) front2d();
// placing lines for the mouldings and pilasters (2026-12-11, proven on a scrap: score 25 % / 120 mm/s / 1 pass): each piece's
// footprint 0.75 mm inside its edge, only on wood, so the glued piece hides it. Bottom pilaster layer = the pilaster footprint.
module score_front() on_sheet() intersection() {
    offset(delta = -0.75) { moulding2d(mould_d[0], mould_d[1]); moulding2d(mould_d[2], mould_d[3]); for (x = pil) translate([x, 0]) layer2d("pilaster_1"); }
    offset(delta = -0.75) difference() { outline2d(); fret_holes2d(); }   // on wood, but not round the screw pilots (hidden anyway)
}
module cut_rear() on_sheet() offset(delta = kerf / 2) mirror([1, 0]) rear2d();
// mouldings sheet: both rings where they sit on the front (they nest), the 6 pilaster layers side by side inside them
// small parts sheet, A4 landscape (297 x 210): the cloth frame (the control plates are gone: the controls mount in the front)
module cut_small() offset(delta = kerf / 2) {
    translate([297 / 2, 33 - (port_z0 + port_h + 3)]) cloth_frame2d_v2();                       // the frame's foot 33 mm up the sheet
}
pil_layers = ["pilaster_1", "pilaster_1", "pilaster_2", "pilaster_2", "pilaster_3", "pilaster_3"];
module cut_mouldings() on_sheet() offset(delta = kerf / 2) {
    moulding2d(mould_d[0], mould_d[1]); moulding2d(mould_d[2], mould_d[3]);
    for (i = [0 : 5]) translate([(i - 2.5) * 35, 0]) layer2d(pil_layers[i]);
}



/* ---------- everything else in the radio: cloth, LED strip, controls, spacers, button, and every screw, bolt and nut ---------- */
// (for the viewer and the checks; parts named hw_* are fasteners: their threads bite their pilots on purpose)
module scr_y(x, z, yh, dirn, len, hd = 5.5) {        // a screw along y: head at yh (outside the part it holds), thread towards dirn (-1/+1)
    translate([x, yh, z]) rotate([dirn < 0 ? -90 : 90, 0, 0]) { cylinder(d = hd, h = 2.4); mirror([0, 0, 1]) cylinder(d = 2.9, h = len); }
}
module cloth_v2() difference() {
    yext(face_t + spacer_h - 0.6, face_t + spacer_h) intersection() {
        offset(delta = -(grille_inset - 14)) outline2d(); translate([-W, port_z0 + port_h + 3]) square([2 * W, H]); }
    for (p = cloth_fix) ycyl(p[0], p[1], 0, 40, 4);
}
module led_strip_v2() translate([0, baf_y - led_d, spk_z]) rotate([-90, 0, 0]) difference() { cylinder(r = led_r + 4, h = 1); cylinder(r = led_r - 4, h = 3, center = true); }
module controls_v2() {      // the bodies, straight behind the front (V1's stand-ins)
    translate([knob_x, face_t, controls_z]) rotate([-90, 0, 0]) cylinder(d = 30, h = 32);
    translate([-knob_x, face_t, controls_z]) rotate([-90, 0, 0]) cylinder(d = 14, h = 22);
}
module button_v2() translate([button_x, 0, button_z]) { ycyl(0, 0, y_back_in - 22, y_back_in, button_d - 0.4); ycyl(0, 0, D, D + 2.5, 19); }
module hw_screws_front() for (l = front_lugs()) scr_y(l[0], l[1], y_front_in + fl_t, -1, 12);              // wood 3 x 12, from inside: 1 mm short of the moulding's face
module hw_screws_cloth() for (p = cloth_fix) scr_y(p[0], p[1], face_t + spacer_h - 0.6, 1, 12);             // wood 3 x 12 through the frame into the post (behind solid wood)
module hw_screws_trims() for (p = trim_fix) scr_y(p[0], p[1], face_t, -1, 8);                             // M3 x 8 from behind into the trims
module hw_screws_baffle() {
    for (p = lip_pts()) scr_y(p[0], p[1], baf_y + baf_t - lip_cb, -1, 8);                                 // M3 x 8 into the lip (head in its 2 mm pocket)
    for (z = lap_zs) scr_y(lap_b / 2, z, baf_y + baf_t, -1, 8);                                            // M3 x 8 through the half-lap into the boss
    for (a = [45 : 90 : 315]) let (q = [0, spk_z] + spk_slot_c / 2 * [cos(a), sin(a)])
        scr_y(q[0], q[1], baf_y - spk_flange, 1, 8);                                                       // the speaker: M3 x 8 from the front
}
module hw_bolts_shell() {
    module xb(y, z) { translate([-flange_t, y, z]) rotate([0, 90, 0]) { mirror([0, 0, 1]) cylinder(d = 5.5, h = 2.4); cylinder(d = 2.9, h = 12); }
                      translate([flange_t - nut_h + 0.1, y, z]) rotate([0, 90, 0]) rotate(30) cylinder(d = 6.2, h = nut_h - 0.2, $fn = 6); }
    for (y = seam_ys) xb(y, bay_floor + flange / 2);
    for (y = crown_ys) xb(y, crown_bz);
    for (sx = [-1, 1]) for (y = ledge_ys) let (x = sx * (W / 2 - t - flange / 2)) {
        translate([x, y, spring - flange_t]) { mirror([0, 0, 1]) cylinder(d = 5.5, h = 2.4); cylinder(d = 2.9, h = 12); }   // M3 x 12 (tip 2 mm above the nut)
        translate([x, y, spring + flange_t - nut_h + 0.1]) rotate(30) cylinder(d = 6.2, h = nut_h - 0.2, $fn = 6);
    }
}
module hw_screws_plinth() for (x = plinth_xs) for (y = plinth_ys) translate([x, y, bay_floor]) { cylinder(d = 5.5, h = 2.4); mirror([0, 0, 1]) cylinder(d = 2.9, h = 12); }


/* ---------- joint coupons: pieces of the REAL shell at each joint, printed the same way up as the shell (standing on y) ---------- */
// front lug: the lowest right-side front lug (wood screw from inside into a scrap of front + moulding)
// rear lug:  the lowest right-side rear wedge lug (M3 x 8 + washer through a scrap of rear)
// ledge:     the right side's lower/upper seam at its second bolt (M3 x 12 up from below, nut in the trap)
// floor:     the floor's centre seam at its second bolt (M3 x 12 along x, nut in the right half's trap)
module coupon(n) {
    fl = front_lugs()[3];                                    // right side, lowest
    rl = edge_lugs()[3];
    if (n == "front_lug") rotate([90, 0, 0]) translate([0, -y_front_in, 0])
        intersection() { shell_lower(1); translate([fl[0] - 18, y_front_in, fl[1] - 14]) cube([30, 22, 28]); }
    if (n == "rear_lug") rotate([90, 0, 0]) translate([0, -(y_back_in - 24), 0])
        intersection() { shell_lower(1); translate([rl[0] - 18, y_back_in - 24, rl[1] - 14]) cube([30, 24, 28]); }
    if (n == "ledge_lower") rotate([90, 0, 0]) translate([0, -(ledge_ys[1] - 12), 0])
        intersection() { shell_lower(1); translate([W / 2 - 30, ledge_ys[1] - 12, spring - 22]) cube([30, 24, 22]); }
    if (n == "ledge_upper") rotate([90, 0, 0]) translate([0, -(ledge_ys[1] - 12), 0])
        intersection() { shell_upper(1); translate([W / 2 - 30, ledge_ys[1] - 12, spring]) cube([30, 24, 22]); }
    if (n == "floor_L") rotate([90, 0, 0]) translate([0, -(seam_ys[1] - 12), 0])
        intersection() { shell_lower(-1); translate([-30, seam_ys[1] - 12, plinth_h]) cube([30, 24, 22]); }
    if (n == "floor_R") rotate([90, 0, 0]) translate([0, -(seam_ys[1] - 12), 0])
        intersection() { shell_lower(1); translate([0, seam_ys[1] - 12, plinth_h]) cube([30, 24, 22]); }
}
// the wood scraps for the coupons (laser): a piece of front with a screw pilot, a piece of moulding to glue on it, a piece of rear with a clear hole
module coupon_wood2d() offset(delta = kerf / 2) {
    difference() { square([30, 30]); translate([15, 15]) circle(d = 2.2, $fn = 24); }
    translate([35, 0]) square([30, 30]);
    translate([70, 0]) difference() { square([30, 30]); translate([15, 15]) circle(d = clear_d, $fn = 24); }
}

/* ---------- tool paths, for the reach audit (check_reach.py) ---------- */
// Each fastener's tool as a solid, at the step it's done. Hex key (2.5 mm, for M3 socket heads): the short leg (20 mm)
// in the head plus room round it (d 7), then the long leg (d 4, 70 mm) held inside the open case. Screwdriver: d 6 shaft.
gap0 = 0.3;                                                     // the tool starts this far off the surface it works on
function near_end(y) = y - y_front_in < y_back_in - y ? y_front_in - 30 : y_back_in + 30;
module key_x(y, z, up) {                                        // a bolt along x, head on the left (x = -flange_t); long leg up or down
    xcyl(-flange_t - 20, -flange_t - gap0, y, z, 7);
    hull() { translate([-flange_t - 20, y, z]) sphere(d = 4); translate([-flange_t - 20, y, z + (up ? 70 : -70)]) sphere(d = 4); }
}
module key_z(x, y, z) {                                         // a bolt up from below, head at z; long leg in towards the middle
    zcyl(x, y, z - 20, z - gap0, 7);
    hull() { translate([x, y, z - 20]) sphere(d = 4); translate([x - sign(x) * 70, y, z - 20]) sphere(d = 4); }
}
module tools(step) {
    if (step == "shell") {
        for (y = seam_ys) key_x(y, bay_floor + flange / 2, true);
        for (y = crown_ys) key_x(y, crown_bz, false);
        for (sx = [-1, 1]) for (y = ledge_ys) key_z(sx * (W / 2 - t - flange / 2), y, spring - flange_t);
    }
    if (step == "plinth") for (x = plinth_xs) for (y = plinth_ys) zcyl(x, y, bay_floor + gap0, bay_floor + 130, 8);
    if (step == "front") for (l = front_lugs()) ycyl(l[0], l[1], y_front_in + fl_t + gap0, y_back_in + 30, 6);
    if (step == "baffle") {
        for (p = lip_pts()) ycyl(p[0], p[1], baf_y + baf_t - lip_cb + gap0, y_back_in + 30, 6);
        for (z = lap_zs) ycyl(lap_b / 2, z, baf_y + baf_t + gap0, y_back_in + 30, 6);
    }
}

/* ---------- parts ---------- */
module v2(p) {
    if (p == "shell_lower_L" || p == "assembly") shell_lower(-1);
    if (p == "shell_lower_R" || p == "assembly") shell_lower(1);
    if (p == "shell_upper_L" || p == "assembly") shell_upper(-1);
    if (p == "shell_upper_R" || p == "assembly") shell_upper(1);
    if (p == "baffle_L" || p == "assembly") baffle_half(-1);
    if (p == "baffle_R" || p == "assembly") baffle_half(1);
    if (p == "wood_front" || p == "assembly") yext(0, ctl_skin) front2d();
    if (p == "mouldings" || p == "assembly") { yext(-ply_t, 0) moulding2d(mould_d[0], mould_d[1]); yext(-2 * ply_t, -ply_t) moulding2d(mould_d[2], mould_d[3]); }
    if (p == "pilasters" || p == "assembly") for (x = pil) translate([x, 0, 0]) { yext(-ply_t, 0) layer2d("pilaster_1"); yext(-2 * ply_t, -ply_t) layer2d("pilaster_2"); yext(-3 * ply_t, -2 * ply_t) layer2d("pilaster_3"); }
    if (p == "rear" || p == "assembly") yext(y_back_in, D) rear2d();
    if (p == "rear_screws" || p == "assembly") rear_screws();
    if (p == "base_posts" || p == "assembly") base_posts();
    if (p == "electronics" || p == "assembly") electronics_v2();
    if (p == "speaker" || p == "assembly") translate([0, baf_y, 0]) speaker_v2();
    if (p == "meter" || p == "assembly") translate([0, 0, meter_z]) { meter_holder(); meter_clamp(); meter_model(); }
    if (p == "bezel_black" || p == "assembly") translate([0, 0, meter_z]) bezel_black();      // the bezel's black body
    if (p == "bezel_white" || p == "assembly") translate([0, 0, meter_z]) bezel_white();      // the bezel's white collar + grooves
    if (p == "trims" || p == "assembly") trims_flush(false);             // flush lettering (2026-12-10): black part ...
    if (p == "trims_lettering" || p == "assembly") trims_flush(true);   // ... and its white inlay
    if (p == "knobs" || p == "assembly") {
        translate([-knob_x, -4, controls_z]) rotate([90, 0, 0]) volume_knob();
        translate([knob_x, -trim_t - 0.5, controls_z]) rotate([90, 0, 0]) rotate(-sel_angles[1]) selector_knob();
    }
    if (p == "cloth_frame" || p == "assembly") cloth_frame_v2();
    for (st = ["shell", "plinth", "front", "baffle"]) if (p == str("tools_", st)) tools(st);
    if (p == "cut_front") cut_front();
    if (p == "score_front") score_front();
    if (p == "cut_small") cut_small();
    if (p == "cut_coupons") translate([10, 10]) coupon_wood2d();
    if (p == "cut_rear") cut_rear();
    if (p == "cut_mouldings") cut_mouldings();
    if (p == "cloth" || p == "assembly") cloth_v2();
    if (p == "led_strip" || p == "assembly") led_strip_v2();
    if (p == "controls" || p == "assembly") controls_v2();
    if (p == "button" || p == "assembly") button_v2();
    if (p == "hw_screws_front" || p == "assembly") hw_screws_front();
    if (p == "hw_screws_cloth" || p == "assembly") hw_screws_cloth();
    if (p == "hw_screws_trims" || p == "assembly") hw_screws_trims();
    if (p == "hw_screws_baffle" || p == "assembly") hw_screws_baffle();
    if (p == "hw_bolts_shell" || p == "assembly") hw_bolts_shell();
    if (p == "hw_screws_plinth" || p == "assembly") hw_screws_plinth();
    if (p == "plinth_L" || p == "assembly") plinth(-1);
    if (p == "plinth_R" || p == "assembly") plinth(1);
}
// the speaker, on the baffle's FRONT (its flange against it, the magnet through the cut-out)
module speaker_v2() translate([0, 0, spk_z]) rotate([-90, 0, 0]) {
    translate([0, 0, -spk_flange]) intersection() { translate([-spk_frame / 2, -spk_frame / 2, 0]) cube([spk_frame, spk_frame, spk_flange]); cylinder(d = 143, h = spk_flange); }   // its frame: 105 square, corners rounded to 143 across (V1's note)
    cylinder(d1 = spk_cutout - 4, d2 = 40, h = 30);
    translate([0, 0, 30]) cylinder(d = spk_magnet, h = spk_depth - 30);
}
if (v2part != "none") v2(v2part);

/* ---------- V1 parts changed so they print without a CHECK (2026-12-09) ---------- */
// Meter holder: the hole in front of the meter is SQUARE (was round): 36.6 mm at the front, widening at 45 degrees to the
// pocket, so there is no flat shelf to bridge (it was a 24.5 mm bridge across the pocket's corners). The meter's case seats
// its front edges on the slope (0.2 mm further forward). The square's corners sit behind the bezel's round 36.6 mm opening.
module meter_holder() difference() {
    union() {
        yext(mtr_y_sq0 - mtr_lip, face_t + 0.01) offset(r = 3.7) square(meter_win - [7.4 + 0.6, 7.4 + 0.6], center = true);
        yext(face_t, mtr_y_back) offset(r = 4) square(mtr_flange - [8, 8], center = true);
    }
    yext(mtr_y_sq0, mtr_y_back + 1) square([mtr_sq + 2 * mtr_fit, mtr_sq + 2 * mtr_fit], center = true);   // the pocket
    hull() {                                                                                                  // the front, through the lip: a square
        yext(-1, mtr_y_sq0 - 1.9) square([mtr_front_d + 0.6, mtr_front_d + 0.6], center = true);              // 36.6 mm, widening at 45 degrees to
        yext(mtr_y_sq0 - 0.01, mtr_y_sq0 + 0.01) square([mtr_sq + 2 * mtr_fit, mtr_sq + 2 * mtr_fit], center = true);   // the pocket: the case's edges seat on the slope
    }
    for (p = mtr_fix) {
        ycyl(p[0], p[1], face_t - 1, mtr_y_back + 1, clear_d);
        ycyl(p[0], p[1], mtr_y_back - 3.5, mtr_y_back + 1, 6.5);
    }
    for (p = mtr_clamp_fix) ycyl(p[0], p[1], mtr_y_back - 10, mtr_y_back + 1, insert_d);
    for (sz = [-1, 1]) {
        zcyl(0, led_y, sz * (mtr_sq / 2 + mtr_fit - 1), sz * (mtr_flange[1] / 2 + 1), led_d);
        zcyl(0, led_y, sz * (mtr_flange[1] / 2 - 1), sz * (mtr_flange[1] / 2 + 1), 6.2);
    }
}
// Selector knob: the pointer's tip, past the 24 mm disc, has a 45 degree underside (it started 3.9 mm out in the air).
// Seen from the front it is unchanged; it still prints hub down in two colours.
module selector_knob() difference() {
    union() {
        cylinder(d = 24, h = 7);
        translate([0, 0, 7]) cylinder(d1 = 24, d2 = 20, h = 5);
        hull() { cylinder(d = 10, h = 15); translate([0, 14, 0]) cylinder(d = 3.5, h = 15); }
        translate([0, 0, -sel_hub_h]) cylinder(d1 = sel_hub_d0, d2 = 24, h = sel_hub_h + 0.01);
    }
    translate([0, 0, -sel_hub_h - 0.01]) bore(knob_bore_sel, sel_hub_h + 5.5);
    translate([0, 0, -sel_hub_h - 0.01]) cylinder(d1 = sel_rib_tip + 3.0, d2 = sel_rib_tip, h = 1.5, $fn = 48);
    translate([0, 11.5, 0]) rotate([45, 0, 0]) translate([-10, 0, -20]) cube([20, 20, 20]);   // the tip's 45 degree underside
}

// FLUSH two-colour trims (2026-12-10, user): the lettering is an INLAY, flush with the face, not raised. The black part is the
// trim plus inlay_t on top (its outline at the top), with the letters' shapes cut inlay_t deep; the white part fills them.
// The trim's screw pilots (from the back, 5.5 deep) stay well under the inlay.
inlay_t = 0.6;                                   // 3 layers at 0.20 mm: thick enough that white hides the black under it
module flush_base(top) difference() {
    union() { children(0); translate([0, 0, top - 0.01]) linear_extrude(inlay_t + 0.01) projection(cut = true) translate([0, 0, -(top - 0.2)]) children(0); }
    translate([0, 0, top - 0.01]) linear_extrude(inlay_t + 0.02) projection() children(1);   // the pockets, a hair deeper than the letters
}
module flush_letters(top) translate([0, 0, top]) linear_extrude(inlay_t) projection() children();
module below_z(z) intersection() { children(); translate([-500, -500, -1]) cube([1000, 1000, z + 1]); }
module above_z(z) intersection() { children(); translate([-500, -500, z]) cube([1000, 1000, 100]); }
// the two flush trims, as they print (back down) ...
module flush_plaque_base()  flush_base(trim_t) { print_plaque_base(); print_plaque_name(); }
module flush_plaque_name()  flush_letters(trim_t) print_plaque_name();
module flush_esc_base()     flush_base(trim_t) { below_z(trim_t + 0.01) print_escutcheon(); above_z(trim_t + 0.01) print_escutcheon(); }
module flush_esc_numbers()  flush_letters(trim_t) above_z(trim_t + 0.01) print_escutcheon();
// ... and where they sit on the radio (the print routines undone: print_* = rotate([-90, 0, 0]) translate(-place))
module trims_flush(letters) {
    translate([0, 0, plaque_z]) rotate([90, 0, 0]) if (letters) flush_plaque_name(); else flush_plaque_base();
    translate([knob_x, 0, controls_z]) rotate([90, 0, 0]) if (letters) flush_esc_numbers(); else flush_esc_base();
}
// The meter bezel in two colours (2026-12-10, user chose "C"): the round collar round the meter (in front of the step, y < -trim_t)
// and its three grooves each side (0.6 deep in the step's face) in white, flush; the rest black. Same shape as V1's bezel.
module bezel_grooves_fill() for (sx = [-1, 1]) for (z = [-6, 0, 6]) translate([sx > 0 ? 28 : -41, -trim_t, z - 0.6]) cube([13, 0.6, 1.2]);
module bezel_black() intersection() { meter_bezel(); translate([-100, -trim_t, -100]) cube([200, 100, 200]); }
module bezel_white() { intersection() { meter_bezel(); translate([-100, -trim_t - 50, -100]) cube([200, 50 - 0.01, 200]); } bezel_grooves_fill(); }   // 0.01 off the step: a cut ON its face leaves a zero-thick sheet
