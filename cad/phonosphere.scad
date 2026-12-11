// Phonosphere: the cathedral radio -- the master model and its printable parts.
//
// The speaker's chamber is a sealed POD of its own: two printed halves (left
// and right, bolted through a flange along the centre seam with a gasket;
// the front wall is the speaker's baffle, the port built in) closed by a lid
// on one continuous gasket, sitting on a shelf inside the arch. The cabinet round it is the
// wooden outside, so its joints needn't be airtight. The grille's LEDs sit on
// the pod's face, between it and the cloth, outside the seal.
//
// Parts (all fit a Prusa MK2.5's 250 x 210 x 210 mm bed; `part="bed_check"`
// echoes each one's size as printed):
//   shell_lower_L/R, shell_upper_L/R - the cabinet: sides, arch, floor, shelf.
//        They print standing on their front edge (the shell is one profile
//        front to back, so every wall is vertical: no supports).
//   face_lower_L/R, face_upper_L/R - the face, with its mouldings and
//        pilasters in relief; printed face up. Lap joints between them.
//   back_lower_L/R, back_upper_L/R - the back (the Pi on back_lower_R).
//   pod_L/R, pod_lid_L/R - the speaker's sealed chamber.
//   (the sunburst is cut in the face, as in wood.) port_sleeve - joins the face's port
//        mouth to the pod. plinth_L/R.
//   encoder_plate, selector_plate - the controls' plates (in the face's pockets).
//   controls_test - a control's hole and pocket in a scrap of face, the encoder's
//        plate, and the back button's hole in a scrap of back (~20 min).
//   speaker_test - a 150 mm square of the pod's front wall round the speaker (both halves, side by side):
//        the cone hole, the 4 screw holes, the glow channel and the seam flange, to check the FR 10 fits.
//   amp_test - the amp's mount on a scrap of panel: print it first (~10 min)
//        and check the MAX98357A module's holes meet the posts (M2 x 6 screws).
//   plaque, louvre, escutcheon - the brass trims (gold silk PLA or paint), screwed
//        on from behind (M3 x 12, heads sunk in the face). cloth_frame - the grille cloth's stretcher.
//   volume_knob, selector_knob - check each part's shaft first (knob_bore_*).
//   meter_holder, meter_clamp, meter_bezel - the VU meter (TS-R36W): the holder sits in the
//        face's window from behind, the clamp presses the meter into it, the bezel covers the
//        window in front. meter_test - all three and a scrap of face, to check the fit first.
//
// Frame: x across (0 = centre, +x = right seen from the front), y front to
// back (y = 0 is the face's front surface), z up (0 = under the plinth). mm.
//
//   openscad --backend=manifold -D 'part="pod"' -o pod.stl phonosphere.scad

part = "assembly";

// The front: "printed" (V1: the whole 9 mm face printed, with the sunburst and mouldings) or "wood" (a 3 mm laser-cut front glued on a
// printed 6 mm backing). Both are 9 mm thick, with the same holes, trims and fixings, so everything else is the same.
// The cabinet, the exploded view and the checks follow it; the parts to PRINT are face_* (printed) or backing_* (wood).
include <printer_offsets.scad>   // hole_comp / outer_comp from the calibration card (defaults 0); new features use hole_d()
front_style = "printed";

bed = [250, 210, 210];   // Prusa MK2.5

/* ---------- The cabinet ---------- */
W        = 300;
D        = 200;
spring   = 220;          // where the sides turn into the arch (also the shell's lower/upper seam)
arch_off = 15;
plinth_h = 14;
plinth_out = 8;
plinth_xs = [-100, -40, 40, 100];   // the plinth's 8 screws (2026-11-09: the shell floor now has the matching clearance holes)
plinth_ys = [30, 170];             // (D - 30)
t        = 6;            // shell walls
face_t   = 9;           // printed, or in wood: 3 mm walnut-veneered ply on 6 mm birch (wood_face.scad)
back_t   = 6;
shelf_t  = 6;
shelf_top = 181;

/* ---------- The speaker: Visaton FR 10, 4 ohm ---------- */
spk_frame  = 105;
spk_slot_c = 115;        // 4 slots on this circle, at 45 degrees
spk_cutout = 100;
spk_flange = 3;
spk_depth  = 44;
spk_magnet = 70;
spk_z      = 262;
spk_clear  = 112;        // nothing of the pod's inside stands in this circle behind the baffle (the frame's corners are 143 across)

/* ---------- The pod: the speaker's sealed, ported chamber ---------- */
pod_gap    = 2;          // round it, inside the shell
cable_x = 40; cable_y = 165; cable_d = 8;   // the speaker's cable hole through the pod's floor and the shelf (amp side, behind the speaker's magnet)
lug_g       = 1.0;       // the back lugs' wedges: mm of depth gained per mm towards the wall (the underside is ~39 degrees from vertical)
lug_apex    = 6;          // (unused now)
lug_max     = 99;          // ...but never deeper than this (the pod and its lid sit just in front of the lugs)
lug_style   = "wedge";
lug_pilot   = 5;        // the pilot's depth in a back lug    // "wedge" | "block" (the old 8 mm blocks) | "none"
lug_embed   = 3;          // each back lug's wedge reaches this far INTO the wall, so every layer grows out of the wall (at 0 the wall-side corner touched it by 0.2 mm and the upper shell's arch lug started an island in mid-air at z 176, 2026-10-28)
arch_lug_off = 5;         // the arch lugs sit this far from the wall's inside face, and are 2 x arch_lug_hw wide: 8 and 12 before 2026-10-30. The pod's rear face cuts every wedge short, and the cut left a flat shelf 3.8-5 mm deep under the arch lug (lug coupon, 2026-10-30: ragged). Flush on the wall and 10 wide, the 45-degree underside reaches the wall at the cut and nothing is left hanging.
arch_lug_hw  = 5;
arch_lug_pilot = 3;       // the arch lugs' pilot: the 10 mm lug is only 5 mm deep at its screw, so a 5 mm pilot broke out through the slope (coupon photo 2026-10-30); 3 leaves a roof. The other lugs keep lug_pilot (proven on back_lower_R).
lug_clr     = 1;          // clearance round a shell lug where the pod's lid steps round it
ledge_clr_z = 6;          // the pod's side steps in round the shell's ledges, this far above and below them (the bolts' heads and nuts)
pod_w      = W - 2 * t - 2 * pod_gap;   // the full width: printed as two halves, one gasketed seam at x = 0
led_gap    = 15;         // between the face and the pod's front: the LED ring, lighting the cloth
pod_wall   = 5;
pod_front_t = 8;         // the pod's front wall: the speaker's baffle
lid_t      = 5;
gasket     = 2;          // foam gasket under the lid (compressed)

seam_t     = 5;          // the pod's centre-seam flange: each side's thickness...
seam_d     = 9;          // ...and how far it stands in from the walls

/* ---------- The port: a slot along the pod's floor, out through the louvre ---------- */
port_w   = 126;
port_h   = 10;
port_in  = 131;          // how far it reaches into the pod, past its front wall (tunes it: echoed; ~58 Hz suits ~5.9 L)
port_wall = 4;

/* ---------- The face ---------- */
grille_inset = 44;
grille_base  = 202;      // also the face's lower/upper seam (the sunburst's foot)
plaque_z = 158;
meter_z  = 106;
meter_win = [66, 46];
controls_z = 41;
knob_x   = 60;           // volume (the encoder) at -knob_x, the selector at +knob_x
// The two controls mount on small printed plates, so a different part only means a new plate:
// the face has a 16 mm hole and, behind it, a D-shaped pocket down to a 3 mm ledge; the plate
// (the part's bushing hole) sits in the pocket and the part's nut, in the hole, clamps it to the
// ledge. The knob covers the nut. The volume: an EC11, bare or on a KY-040 board.
ctl_hole   = 16;
ctl_skin   = 3;          // the ledge, from the face's front
ctl_pocket = 30;         // the pocket (and plate) across...
ctl_flat   = 12;         // ...flat at the bottom, this far below the centre (the plate can't turn)
ctl_plate_t = 3;
enc_bush_d = 7.4;        // EC11: M7
sel_plate_t = 4;         // the selector's plate: its anti-turn pin stands ~4 mm, so the plate is as thick (the encoder's is ctl_plate_t)
sel_body_d = 28.4;       // the switch's round body over its four black clips (calipers 2026-10-25; the white body alone is 26.4); the keyed pocket clears it (a flat 12 mm down would not)
sel_body_t = 10.8;       // its thickness (which part it covers is not recorded: the clips may stand proud)
sel_key_w  = 6;          // the plate's key (a tab at the bottom, in a slot in the face) stops it turning
sel_pin_r  = 11;         // the anti-turn pin's centre from the shaft (calipers, approximate): the slot spans +-1.5 round it
sel_pin_d  = 3;
sel_slot_play = 0.4;     // the pin slot is the pin plus this (a Prusa test said 3.4 for the 3.0 pin was too tight; the A1 quick test prints 3.4 and 3.7)
sel_hub_h  = 6;          // the knob's hub (a cone, 12 -> 24 mm: it prints without supports) drops into the escutcheon's centre so the splined shaft is gripped over ~10 mm
sel_bush_d = 9.6;        // the selector (1P12T rotary switch): thread 9.2 mm (calipers 2026-10-25) + 0.4 clearance, as the encoder's M7 (7.4)
// Trims screw on from behind: M3 screws through these holes into pilot holes in the trims. The heads sink trim_cb into the
// face's back (trim_cb_d across), so an M3 x 12 self-tapper reaches as far as an M3 x 14 would (9 - 2 + 5 mm into the trim).
trim_cb_d = 6.4;
trim_cb   = 2;
trim_fix = concat([for (sx = [-1, 1]) [sx * 32, 158]],          // the plaque (plaque_z)
                  [for (sx = [-1, 1]) [sx * 68, 191]],          // the louvre's frame (louvre_z)
                  [[knob_x - 26, controls_z - 4], [knob_x + 26, controls_z - 4]]);   // the escutcheon
// The meter: its plate behind the face and its bezel in front, screwed together through the face.
meter_fix = [for (sx = [-1, 1]) for (sz = [-1, 1]) [sx * 41, meter_z + sz * 18]];
// The meter itself: a TS-R36W (500 uA, 650 ohm, no backlight). A 40 x 40 x 9 mm square case,
// clear at its top and bottom edges, a 36 mm round front standing 4.5 mm proud of it, and on its
// back a 17 x 18 mm block (14.5 mm deep, centred, in the lower half) with the two solder tabs. It
// has no screw holes: it drops into a pocket in the holder, its round front through a lip, and a
// clamp plate presses it forward on a strip of foam. The round front ends flush with the face.
// A 5 mm warm LED, down through the holder's top, lights the scale through the case's clear top.
mtr_sq      = 40;
mtr_sq_t    = 9;
mtr_front_d = 36;
mtr_front_t = 4.5;
mtr_fit     = 0.2;       // clearance round the square case, each side
mtr_lip     = 2;         // the holder's lip in front of the square case
mtr_foam    = 2;         // between the case's back and the clamp: a 3 mm foam strip, squashed
mtr_plate_t = 3;
mtr_slot_w  = 21;        // the clamp's slot, round the block on the back (17 mm across its lugs)
mtr_flange  = [92, 60];  // the holder's part behind the face
mtr_clamp_fix = [[-27, 0], [27, 0]];   // the clamp's two M3 x 12 self-tappers (from the meter's centre)
led_d       = 5.3;       // the 5 mm LED...
led_y       = 12.2;      // ...over the case's clear top edge, behind the face
// The grille cloth's frame screws to inserts in bosses on the face's back, round the grille.
boss_d = 9;
boss_h = 6;        // the back's electronics-plate bosses
spacer_h = 8;      // the cloth frame's spacers (M3 x 16: frame 3 + spacer 8 + 5 into the pilot, from the 12/16 mm screws in the kit)
cloth_pilot = 5;   // the cloth frame's pilots go this deep into the face's back (no bosses: they held the whole back off the bed when printing)
// The glow: the LED strip (COB, ~8 mm) in a channel on the pod's front, round the speaker, clear
// of the port's mouth; its wires down through the shelf at the front.
led_ch_r = 70;
led_ch_w = 9;
led_ch_d = 1.2;
// The back button: a 16 mm stainless momentary button (Gebildet, as the box radio's presets)
// through the back, nut inside; up on the left of the back, under the shelf, where a hand finds
// it (the Pi's on the right).
button_d   = 16.3;
button_x   = -(W / 2 - 45);
button_z   = 150;
// The back's inside: an electronics plate (the clock, the LED dimmer, the meter's trimmer) on four
// inserts on the left, vents above and below the Pi, and cable-tie anchors.
elec_fix  = [for (sx = [-1, 1]) for (sz = [-1, 1]) [-55 + sx * 30, 90 + sz * 25]];
tie_fix   = [[118, 100], [15, 150], [-20, 40], [-20, 140]];   // (the first was at 15, 90: the Pi's USB end sits right over that; now beside its SD end)
sel_angles = [for (i = [0 : 5]) -75 + i * 30];
pil_x    = 108;
lap      = 12;           // lap joints between the face's pieces: tab width
lap_t    = 3.35;         // ...and thickness: was 3.0; 3.35 in a 3.6 rebate (tab_clr 0.25) fitted tight and level in the 2026-11-06 plain-lap test (c1); the skin left over the rebate is face_t - lap_t - tab_clr = 5.4
lap_skin = 1.5;          // the front skin left over a lap's blind pilot (the pilot is 4.5 deep from the rebate's floor)

/* ---------- Joints ---------- */
fixings    = "self_tap";  // the screws into plastic: "self_tap" (M3 self-tapping screws into pilots, as the box
                          // radio) or "insert" (M3 brass heat-set inserts, 4.6 mm OD: threads that last)
insert_d   = fixings == "insert" ? 4.0 : 2.5;   // (named for the insert: a 2.5 mm pilot when self-tapping)
clear_d    = 3.4;        // M3 clearance
flange     = 10;         // flanges and ledges reach this far in
flange_t   = 5;
pitch      = 45;         // bolt spacing along a flange

/* ---------- The electronics: a Pi 3 and a MAX98357A amp on back_lower_R ---------- */
// On the back's inside face, under the shelf, seen from the front (x as the cabinet's).
// The Pi 3 lies flat on brass M2.5 standoffs, its header edge down and its power
// socket edge up (room above for the plug); the amp screws to two posts just below
// the header. Screws come in from the outside, heads sunk, as the box radio's back.
pi3_l      = 85;         // Raspberry Pi 3 B / B+
pi3_w      = 56;
pi3_hole_u = [3.5, 61.5];   // holes from the SD card end...
pi3_hole_v = [3.5, 52.5];   // ...and from the header edge
pi_flip    = true;       // the Pi's real layout seen from its component side: with the header edge DOWN (next to the amp) the USB end is on the
                         // LEFT (towards the centre) and the SD card end on the right; false = the usual way up (header on top, USB on the right).
                         // The four holes are in the same places either way.
pi3_x0     = pi_flip ? 10 : 30;   // x of the board's left edge
pi3_z0     = 72;         // ...and z of its header edge
standoff_h = 10;         // brass standoffs (anything from 6 mm)
pi_screw_d = 2.9;        // M2.5 clearance
pi_head_d  = 5.6;        // the head's pocket in the outside face
pi_floor   = 2.6;        // panel left under the head: an M2.5 x 6 goes 3.4 mm into the standoff

amp_w      = 17.8;       // MAX98357A module: along its header and terminal edges (clones 17.5-17.8)...
amp_h      = 19.4;       // ...and from the header edge to the terminal edge (clones 18.8-19.4)
amp_pcb    = 1.6;
amp_lift   = 4;          // the board stands this far off the panel: room for the solder tails
// Screwed on by its own two holes (a snap-in cradle held it too well to get out again): they
// flank the speaker terminal, 13 mm apart, ~2 mm in from that edge. M2 x 6 self-tapping screws.
amp_hole_dx = 13;        // between the holes' centres: the spacing test's 13.0 mm pair fitted the user's module best
amp_hole_in = 2;         // the holes' centres from the terminal edge
amp_post_d = 5;          // the posts
amp_pilot  = 1.7;        // M2 self-tapping into PLA
amp_rest_in = 5;         // the rest bar under the header end (no holes there): its centre from that edge,
amp_rest_w = 12;         // inside the pins' solder tails (2.4 mm in), on the board's bare underside
amp_side   = 1.2;        // (room beside the board, for placing the capacitor's saddle)
amp_x      = 63;         // the cradle's centre: under the Pi's header...
amp_z      = 48;         // ...the module's header edge up, towards the Pi's
cap_d      = 10.5;       // the reservoir capacitor's saddle (470-1000 uF, up to 10 mm across), beside the amp's VIN end

$fn = 96;

/* ---------- Derived ---------- */
R  = W / 2 + arch_off;
H  = spring + sqrt(R * R - arch_off * arch_off);          // the crown
cloth_r = R - grille_inset + 7;                            // the cloth frame's inserts or pilots (see boss_d)
cloth_fix = [for (sx = [-1, 1]) for (a = [15, 45, 72]) [sx * (cloth_r * cos(a) - arch_off), spring + cloth_r * sin(a)]];
zs0 = shelf_top - shelf_t;
bay_floor = plinth_h + t;
y_front_in = face_t;                                       // the shell runs from the face...
y_back_in  = D - back_t;                                   // ...to the back
mtr_y_sq0  = mtr_front_t;                                  // the square case's front...
mtr_y_sq1  = mtr_front_t + mtr_sq_t;                       // ...and back
mtr_y_back = mtr_y_sq1 + mtr_foam;                         // the holder's back, where the clamp sits
mtr_fix = [for (p = meter_fix) p - [0, meter_z]];          // the bezel's screws, from the meter's centre
pod_y0 = face_t + led_gap;                                 // the pod's front face
back_gap = 1;          // the clear space between the pod lid and the back panel (nothing stands in it: the back's seams are jointed by pins inside the panel's thickness)
pod_y1 = y_back_in - back_gap - lid_t - gasket;              // its open back (the lid goes on here)
pod_z0 = shelf_top;
port_z0 = pod_z0 + pod_wall;                               // the slot's floor (the pod's floor)
louvre_z = port_z0 + port_h / 2;

function half_w_in(z) = z <= spring ? W / 2 - t
    : max(sqrt(max(pow(R - t, 2) - pow(z - spring, 2), 0)) - arch_off, 0);
function pod_half(z) = min(pod_w / 2, half_w_in(z) - pod_gap,
    abs(z - spring) < flange_t + ledge_clr_z ? W / 2 - t - flange - pod_gap : 1e9);   // (steps in round the shell's ledges)
pod_top = spring + sqrt(pow(R - t - pod_gap, 2) - arch_off * arch_off);   // (approx.)

// The pod's inside volume, by slices, less the speaker and the port.
slices = 300;
pod_area = let (z0 = pod_z0 + pod_wall, z1 = pod_top - pod_wall, h = (z1 - z0) / slices)
    h * [for (i = [0 : slices - 1]) 2 * max(pod_half(z0 + (i + 0.5) * h) - pod_wall, 0)] * [for (i = [0 : slices - 1]) 1];
pod_depth_in = pod_y1 - pod_y0 - pod_front_t;
port_len = face_t + led_gap + pod_front_t + port_in;       // the louvre's front to the port's inner end
pod_added = 0.055;       // litres of plastic and screws added INSIDE the pod on 2026-10-29: the floor flange block, the top ribs, the baffle posts, 4 bridge plates (13 cm3), 8 screws (the pod's halves grew 40 cm3)
pod_net = pod_area * pod_depth_in / 1e6 - 0.35 - pod_added                  // speaker, and the fixings' plastic
          - (port_w + 2 * port_wall) * (port_h + port_wall) * port_in / 1e6; // the port inside it
port_A = port_w * port_h;
port_fb = 343000 / (2 * PI) * sqrt(port_A / (pod_net * 1e6 * (port_len + 1.46 * sqrt(port_A / PI))));
echo(str("Phonosphere: ", W, " x ", D, " x ", round(H), " mm; the pod: ", pod_w, " x ",
         round(pod_top - pod_z0), " x ", round(pod_y1 - pod_y0), " mm, ", round(pod_net * 100) / 100,
         " L net; port ", port_w, " x ", port_h, " x ", round(port_len), " mm -> ~", round(port_fb), " Hz"));

/* ---------- Helpers ---------- */
module yext(y0, y1) translate([0, y1, 0]) rotate([90, 0, 0]) linear_extrude(y1 - y0) children();
module ycyl(x, z, y0, y1, d) translate([x, y0, z]) rotate([-90, 0, 0]) cylinder(d = d, h = y1 - y0);
module ypilot(x, z, y0, y1, d) {   // a blind pilot open toward +y, closed at y0: the closed end is a 45-degree cone (a drill point) so its roof needs no support (the slicer filled flat-roofed pilots with support: 2026-10-27)
    ycyl(x, z, y0 + d / 2, y1, d);
    translate([x, y0 + d / 2, z]) rotate([90, 0, 0]) cylinder(d1 = d, d2 = 0.01, h = d / 2, $fn = 24);
}
module xcyl(x0, x1, y, z, d) translate([x0, y, z]) rotate([0, 90, 0]) cylinder(d = d, h = x1 - x0);
module zcyl(x, y, z0, z1, d) translate([x, y, z0]) cylinder(d = d, h = z1 - z0);

module outline2d(grow = 0) {
    union() {
        translate([-W / 2 - grow, plinth_h]) square([W + 2 * grow, spring - plinth_h + 0.01]);
        intersection() {
            translate([-arch_off, spring]) circle(r = R + grow);
            translate([arch_off, spring]) circle(r = R + grow);
            translate([-W / 2 - grow, spring]) square([W + 2 * grow, H]);
        }
    }
}
module inner2d(grow = 0) offset(delta = -t + grow) outline2d();
module grille2d() intersection() { offset(delta = -grille_inset) outline2d(); translate([-W, grille_base]) square([2 * W, H]); }
module band2d(d0, d1) difference() { offset(delta = -d0) outline2d(); offset(delta = -d1) outline2d(); }
module pod2d(inset = 0) difference() {
    intersection() {
        inner2d(-pod_gap - inset);
        translate([-pod_w / 2 + inset, pod_z0 + inset]) square([pod_w - 2 * inset, H]);
    }
    // the shell's ledges at the lower/upper seam stand 10 mm in from each side wall (with their bolts up through
    // them): the pod steps in round them
    for (m = [0, 1]) mirror([m, 0]) translate([W / 2 - t - flange - pod_gap - inset, spring - flange_t - ledge_clr_z - inset])
        square([100, 2 * (flange_t + ledge_clr_z + inset)]);
}

// Halves and slabs, for cutting the pieces.
module side(s) translate([s < 0 ? -1000 : 0, -1000, -1000]) cube([1000, 3000, 3000]);
module zslab(z0, z1) translate([-1000, -1000, z0]) cube([2000, 3000, z1 - z0]);

// The lower/upper shell seam's pins: 8 in blind holes across the seam, 3.5 mm deep into each ledge half (the ledge is 5 mm thick, so 1.5 mm is left under each hole).
lp_deep = 3.5;  lp_hole = 3.4;  lp_pin_len = 2 * lp_deep - 0.3;
lp_pin_d = 3.15;     // measured 2026-11-13 with a ladder (3.0 / 3.15 / 3.3): 3.15 is the one that presses into the 3.4 mm holes and stays; 3.0 was loose
module ledge_pin(d = lp_pin_d) hull() {         // 3.15 mm, a 0.4 mm chamfer at each end (as seam_pin), 6.7 mm long: 0.15 mm short of each hole's bottom
    cylinder(d = d - 0.8, h = 0.01, $fn = 32);
    translate([0, 0, 0.4]) cylinder(d = d, h = lp_pin_len - 0.8, $fn = 32);
    translate([0, 0, lp_pin_len - 0.01]) cylinder(d = d - 0.8, h = 0.01, $fn = 32);
}
/* ---------- The shell ---------- */
// Walls, arch, floor and shelf, plus the flanges that hold its four pieces
// together: under the floor seam and the shelf seam (bolted across x = 0), and
// ledges either side of the lower/upper seam (bolted up through them).
module shell_body() {
    difference() {
        union() {
            yext(y_front_in, y_back_in) difference() { outline2d(); inner2d(); }
            yext(y_front_in, y_back_in) intersection() { inner2d(0.01); translate([-W, plinth_h - 1]) square([2 * W, t + 1]); }   // floor
            yext(y_front_in, y_back_in) intersection() { inner2d(0.01); translate([-W, zs0]) square([2 * W, shelf_t]); }        // shelf
            // flanges either side of x = 0, on the floor and under the shelf
            for (z = [bay_floor, zs0 - flange]) translate([-flange_t, y_front_in, z]) cube([2 * flange_t, y_back_in - y_front_in - 4, flange]);   // (down to the front edge: it prints standing on it, so nothing hangs above the bed)
            // ledges at the lower/upper seam, on both side walls
            for (sx = [-1, 1]) translate([sx > 0 ? W / 2 - t - flange : -W / 2 + t, y_front_in, spring - flange_t])
                cube([flange, y_back_in - y_front_in - 4, 2 * flange_t]);
            // a splice block at the crown's front (the only room there: in front of the pod)
            translate([-15, y_front_in, H - t - 12]) cube([30, led_gap - 2, 12]);
            // lugs round the front and back edges: the face and the back screw to these
            for (l = front_lugs()) translate([l[0] - 6, y_front_in, l[1] - 6]) cube([12, 8, 12]);     // the front lugs stand on the bed: no overhang
            // the back lugs are wedges: the underside slopes at lug_g mm deeper per mm towards the wall (about 40 degrees from vertical), so each
            // layer grows out of the one below and the shell prints standing on its front edge without supports (an inverted pyramid
            // would float: its tip touches nothing). lug_style "none" drops them, for the support test.
            if (lug_style == "wedge") for (i = [0 : len(edge_lugs()) - 1]) back_lug(i);
            if (lug_style == "block") for (l = edge_lugs()) translate([l[0] - 6, y_back_in - 8, l[1] - 6]) cube([12, 8, 12]);
        }
        // bolt holes across the centre flanges (M3 x 16 + nut), and up through the ledges
        // the centre seam's bolts (M3 x 16 + nut): the right half has the nut's hex trap (none before 2026-10-29: the nut would spin). The LEFT wall has NO access
        // hole (removed 2026-11-09: the user tightens the bolts with a hex key from the open front and back, before the face and back go on). The shell lower_L/upper_L
        // printed before that date still have 8 holes (9 mm, with plug seats): shell_plugs fitted them; a reprint drops the holes.
        for (z = [bay_floor + flange / 2, zs0 - flange / 2]) for (y = [y_front_in + 20 : pitch : y_back_in - 15]) {
            xcyl(-flange_t - 1, flange_t + 1, y, z, clear_d);
            translate([flange_t - nut_h, y, z]) rotate([0, 90, 0]) cylinder(d = nut_d, h = nut_h + 0.01, $fn = 6);
        }
        // the plinth's screws (added 2026-11-09; the plinth had pilot holes but the floor had nothing to pass a screw): 8 M3 clearance holes through the floor,
        // driven from inside the cabinet (before the face and back go on, at an angle from the open end) into the plinth's 2.5 mm pilots.
        for (x = plinth_xs) for (y = plinth_ys) zcyl(x, y, plinth_h - 1, bay_floor + 1, clear_d);
        // the lower/upper seam (2026-10-29): NOT bolted. A screwdriver has 19 mm above the ledge and 33 mm below it (rule: 100 mm), so the 8 vertical bolts are replaced by
        // 8 printed PINS in blind holes across the seam (the method that worked on the back seams), plus glue on the ledge's land when the shell is final. The upper
        // piece is lowered onto pins standing in the lower piece's holes. (The lower shell printed on day one has through holes here: the pins fit those too.)
        for (sx = [-1, 1]) for (y = [y_front_in + 20 : pitch : y_back_in - 15])
            zcyl(sx * (W / 2 - t - flange / 2), y, spring - lp_deep, spring + lp_deep, lp_hole);
        // (no bolt across the crown splice block any more: a 6 mm rod along it is blocked by 49 mm of the arch wall, which runs almost along its line, and the face
        // and back panels, screwed to lugs on both upper halves, hold the crown seam; the block stays as a locating key)
        // the lugs: the face is screwed from inside, through the front lugs into inserts in its back (no
        // screws show on the front); the back is screwed from outside into inserts in the back lugs
        for (l = front_lugs()) ycyl(l[0], l[1], y_front_in - 1, y_front_in + 9, clear_d);
        for (i = [0 : len(edge_lugs()) - 1]) let (l = edge_lugs()[i]) ycyl(l[0], l[1], y_back_in - ((i >= 6 && i < 10) ? arch_lug_pilot : lug_pilot), y_back_in + 1, insert_d);   // the pilot in the back lug (M3 x 12: the 6 mm back + this)
        // the pod's two rear screws into the shelf
        for (sx = [-1, 1]) zcyl(sx * 90, pod_y1 - 12, zs0 - 1, shelf_top + 1, insert_d);
        // the speaker's cable hole through the shelf: inside the pod's footprint, straight under the matching hole in the pod's floor
        zcyl(cable_x, cable_y, zs0 - 1, shelf_top + 1, cable_d);
        zcyl(-80, face_t + led_gap / 2, zs0 - 1, shelf_top + 1, 7);           // ...and the glow's, at the front (in front of the pod)
    }
}
// Where the face and the back fix to the shell's edges: round the sides and arch, and the floor.
function edge_lugs() = concat(
    [for (sx = [-1, 1]) for (z = [plinth_h + t + 14, 110, 205]) [sx * (W / 2 - t - 6), z]],
    [for (a = [30, 60]) for (sx = [-1, 1]) let (r = R - t - arch_lug_off) [sx * (r * cos(a) - arch_off), spring + r * sin(a)]],
    [for (sx = [-1, 1]) [sx * 25, bay_floor + 6]]);      // (two at the bottom: clear of the face's centre seam)

// One back lug as a wedge (see above), trimmed to the shell's outside
module back_lug(i) difference() {
  intersection() {
    // The lug's 12 mm square is turned so its edges run along the wall (d = the way to the wall, e = along it): a layer's cross-section is then a
    // strip of constant width beside the wall. With an axis-aligned square on the arch's slanted wall, each layer ended in a thin sliver (a tail
    // narrower than the nozzle) and the upper shell's arch lug started an island in mid-air at z 176 (2026-10-28). Side and floor lugs have
    // axis-aligned d, so nothing changes for them (nor for the lower shells).
    let (l = edge_lugs()[i], d = edge_lug_dirs()[i], e = [-d[1], d[0]],
         hw = (i >= 6 && i < 10) ? arch_lug_hw : 6,
         c = [for (sd = [-1, 1]) for (se = [-1, 1]) [l[0] + sd * hw * d[0] + se * hw * e[0], l[1] + sd * hw * d[1] + se * hw * e[1]]],
         p = [for (q = c) q[0] * d[0] + q[1] * d[1]], pm = min(p))
    hull() {
        for (k = [0 : 3]) translate([c[k][0] - 0.005, y_back_in - 0.01, c[k][1] - 0.005]) cube([0.01, 0.01, 0.01]);
        for (k = [0 : 3]) translate([c[k][0] - 0.005, y_back_in - min(lug_g * (p[k] - pm), lug_max) - 0.01, c[k][1] - 0.005]) cube([0.01, 0.01, 0.01]);
        // the same corners pushed lug_embed into the wall at the SAME depth: inside the wall, so no overhang, and the wedge is anchored on it
        if (lug_embed > 0) for (k = [0 : 3]) translate([c[k][0] + d[0] * lug_embed - 0.005, y_back_in - min(lug_g * (p[k] - pm), lug_max) - 0.01, c[k][1] + d[1] * lug_embed - 0.005]) cube([0.01, 0.01, 0.01]);
        if (lug_embed > 0) for (k = [0 : 3]) translate([c[k][0] + d[0] * lug_embed - 0.005, y_back_in - 0.01, c[k][1] + d[1] * lug_embed - 0.005]) cube([0.01, 0.01, 0.01]);
    }
    yext(y_front_in, y_back_in) outline2d();
  }
  pod();      // where the pod already is, the wedge stops (6 of the 12 lugs touch its rear rim)
}
// The FRONT lugs (the face is screwed to them from inside) are the edge lugs moved 12-14 mm along the wall. A screwdriver reaching a front lug's screw from the
// open back runs straight along y, and the BACK lug (same x, z) stood right in its way (2026-10-29 reach audit: all 12 blocked); beside the back lugs the run is
// clear. The shifts keep clear of the floor, the ledge (z 215-225), the knob pockets and the other lugs. Same order as edge_lugs().
fl_shift = [[0, 14], [0, 14], [0, -14], [0, 14], [0, 14], [0, -14],            // side lugs: up, up, down (the top one would meet the ledge)
            [-7, -12.1], [7, -12.1], [-12.1, -7], [12.1, -7],                  // arch lugs: 14 mm down the wall
            [-12, 0], [12, 0]];                                                // floor lugs: outward
function front_lugs() = [for (i = [0 : len(edge_lugs()) - 1]) edge_lugs()[i] + fl_shift[i]];
// Which way the wall is from each lug (x, z), in the order of edge_lugs()
function edge_lug_dirs() = concat(
    [for (sx = [-1, 1]) for (z = [0 : 2]) [sx, 0]],
    [for (a = [30, 60]) for (sx = [-1, 1]) [sx * cos(a), sin(a)]],
    [for (sx = [-1, 1]) [0, -1]]);
module shell_lower(s) intersection() { shell_body(); side(s); zslab(0, spring); }
module shell_upper(s) intersection() { shell_body(); side(s); zslab(spring, H + 1); }

/* ---------- The face: mouldings and pilasters in relief; four pieces ---------- */
module face_whole() {
    difference() {
        union() {
            yext(0, face_t) outline2d();
            // the stepped mouldings round the arch, and the pilasters, standing proud
            yext(-3, 0.01) mould2d(10, 18);
            yext(-5, 0.01) mould2d(24, 29);
            for (sx = [-1, 1]) translate([sx * pil_x, 0, 0]) difference() {
                union() {
                    translate([-11, -10, plinth_h + 20]) cube([22, 10.01, spring - plinth_h - 26]);
                    translate([-15, -13, plinth_h + 12]) cube([30, 13.01, 9]);
                    translate([-15, -13, spring - 17]) cube([30, 13.01, 7]);
                    translate([-12, -15, spring - 11]) cube([24, 15.01, 5]);
                }
                for (fx = [-6, 0, 6]) translate([fx, -10.5, plinth_h + 30]) rotate([-90, 0, 0])
                    hull() { cylinder(d = 3.2, h = 3); translate([0, -(spring - plinth_h - 50), 0]) cylinder(d = 3.2, h = 3); }
            }
        }
        yext(-20, face_t + 1) difference() { grille2d(); fret2d(); }                               // the sunburst, cut in the face (as the 1930s sets)
        translate([-port_w / 2, -20, port_z0]) cube([port_w, face_t + 21, port_h]);               // the port's mouth: the louvre
        translate([0, 0, meter_z]) yext(-20, face_t + 1) offset(r = 4) square(meter_win - [8, 8], center = true);
        for (sx = [-1, 1]) {                                                                       // the controls' holes and pockets
            ycyl(sx * knob_x, controls_z, -20, face_t + 1, ctl_hole);
            translate([sx * knob_x, ctl_skin, controls_z]) rotate([-90, 0, 0]) linear_extrude(face_t) if (sx > 0) ctl_key2d(0.15); else ctl_d2d(0.15);
        }
        for (p = concat(trim_fix, meter_fix)) ycyl(p[0], p[1], -20, face_t + 1, clear_d);        // trims and the meter's sandwich
        for (p = trim_fix) ycyl(p[0], p[1], face_t - trim_cb, face_t + 1, trim_cb_d);            // the trim screws' heads sink into the back
        for (p = cloth_fix) ypilot(p[0], p[1], face_t - cloth_pilot, face_t + 1, insert_d);          // the cloth frame's pilots (a spacer sits between the frame and the face)
        for (l = front_lugs()) ypilot(l[0], l[1], face_t - 6.5, face_t + 1, insert_d);              // inserts or pilots: screwed from inside, through the (front) lugs
    }
}
module zslab2d(z) translate([-W, 0]) square([2 * W, z]);
// A moulding: round the arch and down the sides, not across the bottom (the knobs are there).
module mould2d(d0, d1) difference() { band2d(d0, d1); zslab2d(plinth_h + 10); translate([-(W / 2 - d1 - 0.5), 0]) square([W - 2 * d1 - 1, plinth_h + d1 + 1]); }
// The controls' D shape (pocket and plate): a circle with a flat at the bottom (v = +ctl_flat, as rotated into the face).
module ctl_key2d(grow = 0) union() { circle(d = ctl_pocket + 2 * grow); translate([-(sel_key_w / 2 + grow), 0]) square([sel_key_w + 2 * grow, ctl_pocket / 2 + 3 + grow]); }
module ctl_d2d(grow = 0) intersection() { circle(d = ctl_pocket + 2 * grow); translate([-ctl_pocket, -ctl_pocket]) square([2 * ctl_pocket, ctl_pocket + ctl_flat + grow]); }
// Lap joints: the lower pieces' tabs run up behind the upper pieces; the left
// pieces' tabs run behind the right ones. Screws through the tabs into inserts.
// The face, or (backing) the printed 6 mm backing behind a 3 mm laser-cut wooden front.
backing_row_x = [-112, -18, 20, 112];          // the bolts across the backing's lower/upper seam (solid there:
backing_col_z = [30, 60, 145, 170, 360];       // the sides, the fret's hub) and up its left/right seam
nut_d = 6.4;                                   // an M3 nut's trap, across the corners...
nut_h = 2.6;                                   // ...and deep
module front_whole() { if (front_style == "wood") backing_whole(); else face_whole(); }
module face_src(backing) if (backing) backing_whole(); else face_whole();
tab_clr = 0.25;      // clearance round each lap tab (the rebate is this much deeper and longer)
module pilot_relief(x, z) translate([x, face_t - lap_t - tab_clr - 0.8, z]) rotate([-90, 0, 0]) cylinder(d1 = insert_d, d2 = insert_d + 1.8, h = 0.81, $fn = 32);   // 45-degree countersink at the pilot's mouth
module face_piece(s, upper, backing = false) {
    difference() {
        union() {
            intersection() { face_src(backing); side(s); zslab(upper ? grille_base : -100, upper ? H + 1 : grille_base); }
            // tabs past the seams, in the back half of the face's thickness
            if (!upper) intersection() { face_src(backing); side(s); zslab(grille_base, grille_base + lap);
                                         translate([-1000, face_t - lap_t, -1000]) cube([2000, lap_t, 3000]); }
            if (s < 0) intersection() { face_src(backing); zslab(upper ? grille_base : -100, upper ? H + 1 : grille_base + (upper ? 0 : lap));
                                        translate([0, face_t - lap_t, -1000]) cube([lap, lap_t, 3000]); }
        }
        // the rebates the neighbours' tabs sit in
        // (tab_clr: 0.25 mm of clearance round each tab, and a shallow countersink at every blind pilot's mouth for the ring of plastic the first print pushed up round the
        // mouth, which stopped the tab seating, 2026-10-29)
        if (upper) translate([-1000, face_t - lap_t - tab_clr, grille_base - 1]) cube([2000, lap_t + 1 + tab_clr, lap + 1 + tab_clr]);
        if (s > 0) translate([-0.01, face_t - lap_t - tab_clr, -1000]) cube([lap + 0.01 + tab_clr, lap_t + 1 + tab_clr, 3000]);
        // screw holes in the laps: M3 x 8 self-tappers from the BACK, through the tab (a clear hole) into a BLIND pilot in the rebated piece, which stops lap_skin
        // short of the front, so the front face has no holes in it
        if (!backing) {
            for (x = [-120 : 40 : 120]) if (abs(x) > 8) { if (upper) { ypilot(x, grille_base + lap / 2, lap_skin, face_t + 1, insert_d); pilot_relief(x, grille_base + lap / 2); } else ycyl(x, grille_base + lap / 2, -20, face_t + 1, clear_d); }
            for (z = [plinth_h + 30 : 50 : grille_base - 10]) { if (s > 0) { ypilot(lap / 2, z, lap_skin, face_t + 1, insert_d); pilot_relief(lap / 2, z); } else ycyl(lap / 2, z, -20, face_t + 1, clear_d); }
        }
        // a backing's laps: M3 x 6 bolts from behind into nuts trapped in the rebated piece's glued face
        // (the wood covers them), where there's material (not the fret's gaps or the meter's window)
        if (backing) {
            for (x = backing_row_x) {
                ycyl(x, grille_base + lap / 2, -20, face_t + 1, clear_d);
                if (upper) translate([x, ctl_skin - 0.01, grille_base + lap / 2]) rotate([-90, 0, 0]) cylinder(d = nut_d, h = nut_h, $fn = 6);
            }
            for (z = backing_col_z) {
                ycyl(lap / 2, z, -20, face_t + 1, clear_d);
                if (s > 0) translate([lap / 2, ctl_skin - 0.01, z]) rotate([-90, 0, 0]) cylinder(d = nut_d, h = nut_h, $fn = 6);
            }
        }
    }
}

// The sunburst's openings for the laser-cut wood (and its backing): anything narrower than 2 x cut_tidy is left
// as wood. Where the third ring runs into the arch it left hair-thin tails and a 0.2 mm web (2026-12-05).
cut_tidy = 1;
module sunburst_cut2d() offset(r = cut_tidy) offset(delta = -cut_tidy) difference() { grille2d(); fret2d(); }

// The backing for a wooden front (cad/wood: front_3mm): the face's last 6 mm, printed. The
// wood is the front 3 mm (with the sunburst, the 16 mm holes: the controls' ledge); the backing
// has the same sunburst, the D pockets, the trims' and the meter's holes, and the cloth bosses.
module backing2d() difference() {
    outline2d();
    sunburst_cut2d();
    translate([-port_w / 2, port_z0]) square([port_w, port_h]);
    translate([0, meter_z]) offset(r = 4) square(meter_win - [8, 8], center = true);
    for (sx = [-1, 1]) translate([sx * knob_x, controls_z]) mirror([0, 1]) ctl_d2d(0.15);
    for (p = concat(trim_fix, meter_fix)) translate(p) circle(d = clear_d, $fn = 24);
    for (p = front_lugs()) translate(p) circle(d = insert_d, $fn = 24);   // inserts (set before gluing) or pilots: screwed from inside
}
module backing_whole() difference() {
    yext(ctl_skin, face_t) backing2d();
    for (p = cloth_fix) ypilot(p[0], p[1], face_t - cloth_pilot, face_t + 1, insert_d);
}

/* ---------- The back: four pieces, the Pi on the lower right ---------- */
module back_whole() difference() {
    union() {
        yext(y_back_in, D) outline2d();
        translate([0, y_back_in, 0]) electronics_mounts();
    }
    seam_pin_holes();
    seam_grooves();
    for (p = disc_fix()) { ycyl(p[0], p[1], y_back_in - 1, D + 1, clear_d); ycyl(p[0], p[1], y_back_in - 1, y_back_in + cov_cb, cov_cb_d); }   // the disc's screws, heads sunk
    for (l = edge_lugs()) ycyl(l[0], l[1], y_back_in - 1, D + 1, clear_d);
    if (back_covers) for (p = cover_fix()) { ycyl(p[0], p[1], y_back_in - 1, D + 1, clear_d); ycyl(p[0], p[1], y_back_in - 1, y_back_in + cov_cb, cov_cb_d); }   // the seam covers' screws, heads sunk
    if (back_covers) for (p = cover_dowels()) ycyl(p[0], p[1], D - cov_dowel_deep, D + 1, cov_dowel_d);                                                       // ...and the locating dowels' holes, blind from the outside (the cover hides them)
    ycyl(W / 2 - 40, bay_floor + 20, y_back_in - 1, D + 1, 12);           // the power lead
    ycyl(button_x, button_z, y_back_in - 1, D + 1, button_d);               // the back button
    for (x = [32 : 7 : 95]) translate([x - 1.5, y_back_in - 1, 22]) cube([3, back_t + 2, 12]);    // vents: in below the Pi...
    for (x = [46 : 7 : 110]) translate([x - 1.5, y_back_in - 1, 140]) cube([3, back_t + 2, 28]);  // ...and out above it
    for (h = pi3_holes()) {                                                 // the Pi's standoffs: screws from outside
        ycyl(h[0], h[1], y_back_in - 1, D + 1, pi_screw_d);
        ycyl(h[0], h[1], y_back_in + pi_floor, D + 1, pi_head_d);
    }
}
function pi_x(u) = pi_flip ? pi3_x0 + pi3_l - u : pi3_x0 + u;           // board coordinate u (from the SD card end) -> x
function pi_xs(u0, u1) = pi_flip ? pi3_x0 + pi3_l - u1 : pi3_x0 + u0;   // the left x of a part spanning u0..u1
function pi3_pt(u, v) = [pi_x(u), pi3_z0 + v];   // board coords -> (x, z)   // board coords -> (x, z)
function pi3_holes() = [for (u = pi3_hole_u) for (v = pi3_hole_v) pi3_pt(u, v)];

// The amp's mount: two posts for the screws at the terminal end (down), a rest bar under the
// header end (up, towards the Pi's) so pushing the jumpers on doesn't bend it. -y into the cabinet.
module amp_mount() {
    for (sx = [-1, 1]) translate([sx * amp_hole_dx / 2, 0, -amp_h / 2 + amp_hole_in]) rotate([90, 0, 0]) difference() {
        cylinder(d = amp_post_d, h = amp_lift, $fn = 32);
        translate([0, 0, -1.2]) cylinder(d = amp_pilot, h = amp_lift + 2, $fn = 16);   // (a little into the panel)
    }
    translate([-amp_rest_w / 2, -amp_lift, amp_h / 2 - amp_rest_in - 1]) cube([amp_rest_w, amp_lift, 2]);
}
module cap_saddle() for (sx = [-1, 1]) translate([sx * (cap_d / 2 + 0.6) - 0.6, 0, -7]) mirror([0, 1, 0]) cube([1.2, 4, 14]);

// The LED dimmer (DollaTek LR7843 module; calipers 2026-10-25): 33.3 x 16.6 mm, ONE pair of M2 holes at the PWM/GND (input) end,
// the output end carries a 3-pin 5.08 mm screw terminal (15 x 7.8 mm, ~10 tall: height assumed), the input a 2-pin 3.5 mm one
// (size assumed). The parts are on the top; the underside has only the terminals' solder tails, so it stands dim_lift off the
// plate on two posts (screwed by its own holes, as the amp) with a rest bar under the output end.
dim_l = 33.3; dim_w = 16.6; dim_pcb = 1.6;
dim_hole_dx = 12.3;      // between the holes' centres: a ladder said the closest of 10.4 ... 12.4 was the 12.4 one (17 mm over the posts), so 12.3 (the 11.4 from a caliper sum and a 12.9 from a misread were both wrong)
dim_hole_in = 2;         // the holes' centres from the input end
dim_lift = 4;
dim_rest_in = 8; dim_rest_w = 10;
dim_c = [0, -10];        // the board's centre on the plate (u, v): the lower half, input end (+u) towards the Pi
dim_plate = [74, 64, 3]; // on the four elec_fix bosses; the upper half is free for the clock and the trimmer
module dimmer_plate() difference() {
    union() {
        translate([-dim_plate[0] / 2, -dim_plate[1] / 2, 0]) linear_extrude(dim_plate[2]) offset(r = 4) offset(delta = -4) square([dim_plate[0], dim_plate[1]]);
        for (sv = [-1, 1]) translate([dim_c[0] + dim_l / 2 - dim_hole_in, dim_c[1] + sv * dim_hole_dx / 2, dim_plate[2] - 0.01])
            cylinder(d = amp_post_d, h = dim_lift + 0.01, $fn = 32);
        translate([dim_c[0] - dim_l / 2 + dim_rest_in - 1, dim_c[1] - dim_rest_w / 2, dim_plate[2] - 0.01]) cube([2, dim_rest_w, dim_lift + 0.01]);
    }
    for (sx = [-1, 1]) for (sz = [-1, 1]) translate([sx * 30, sz * 25, -1]) cylinder(d = clear_d, h = dim_plate[2] + 2, $fn = 24);
    for (sv = [-1, 1]) translate([dim_c[0] + dim_l / 2 - dim_hole_in, dim_c[1] + sv * dim_hole_dx / 2, dim_plate[2] - 1.2])
        cylinder(d = amp_pilot, h = dim_lift + 2, $fn = 16);
}

// Six pairs of posts for the dimmer module's two corner holes, 10.4 to 12.4 mm apart (centre to centre) in 0.4 mm steps, one to six notches on the plate's edge beside each
// pair: the pair its holes drop straight over is the spacing (dim_hole_dx). (The Prusa test said "about 2 mm further apart" than 11.4; the photo says ~12.2.)
dim_ladder = [10.4, 10.8, 11.2, 11.6, 12.0, 12.4];
module dimmer_spacing_test() difference() {
    union() {
        translate([-14, -6.5, 0]) cube([28, 13 * len(dim_ladder) + 1, 2.4]);
        for (i = [0 : len(dim_ladder) - 1]) for (sx = [-1, 1]) translate([sx * dim_ladder[i] / 2, 13 * i, 2.4 - 0.01])
            difference() { cylinder(d = amp_post_d, h = dim_lift, $fn = 32); translate([0, 0, -0.5]) cylinder(d = amp_pilot, h = dim_lift + 1, $fn = 16); }
    }
    for (i = [0 : len(dim_ladder) - 1]) for (k = [0 : i]) translate([-14 - 0.01, 13 * i - 3 + 1.2 * k, -1]) cube([1.2, 0.8, 5]);   // the notches
}
// The module in place (for the checks): in the plate's own coordinates, w up from the plate's top
module dimmer_model() translate([dim_c[0], dim_c[1], dim_plate[2] + dim_lift]) {
    translate([-dim_l / 2, -dim_w / 2, 0]) cube([dim_l, dim_w, dim_pcb]);
    translate([-dim_l / 2 + 1, -7.5, dim_pcb]) cube([7.8, 15, 10]);                              // the output terminal
    translate([dim_l / 2 - 1 - 6.5, -4.25, dim_pcb]) cube([6.5, 8.5, 8]);                        // the input terminal
    translate([-3, -4, dim_pcb]) cube([8, 8, 3]);                                                 // the MOSFET and the optocoupler, roughly
}

// The dimmer mounted DIRECTLY on the back (as the amp is): two posts for its corner holes and a rest bar under the output end, no plate (2026-10-25)
dimmer_c = [-55, 80];    // the board's centre on the back (x, z): left half, input end (the two holes) towards the Pi
module dimmer_posts() {
    for (sv = [-1, 1]) translate([dimmer_c[0] + dim_l / 2 - dim_hole_in, 0, dimmer_c[1] + sv * dim_hole_dx / 2]) rotate([90, 0, 0]) difference() {
        cylinder(d = amp_post_d, h = dim_lift, $fn = 32);
        translate([0, 0, -1.2]) cylinder(d = amp_pilot, h = dim_lift + 2, $fn = 16);       // M2 self-tapper (a little into the panel)
    }
    translate([dimmer_c[0] - dim_l / 2 + dim_rest_in - 1, -dim_lift, dimmer_c[1] - dim_rest_w / 2]) cube([2, dim_lift, dim_rest_w]);
}
// The dimmer's mount on a scrap of panel, to check the holes line up before the real back (like amp_test): 12.3 mm posts, the rest bar, flat, posts up
module dimmer_mount_test() rotate([-90, 0, 0]) union() {
    translate([-14, 0, -13]) cube([33.5, 2.4, 26]);
    translate([-dimmer_c[0], 0, -dimmer_c[1]]) dimmer_posts();
}
module dimmer_model_direct() translate([dimmer_c[0], y_back_in, dimmer_c[1]]) rotate([90, 0, 0]) translate([0, 0, dim_lift]) {
    translate([-dim_l / 2, -dim_w / 2, 0]) cube([dim_l, dim_w, dim_pcb]);
    translate([-dim_l / 2 + 1, -7.5, dim_pcb]) cube([7.8, 15, 10]);
    translate([dim_l / 2 - 1 - 6.5, -4.25, dim_pcb]) cube([6.5, 8.5, 8]);
    translate([-3, -4, dim_pcb]) cube([8, 8, 3]);
}
// (the plate version, no longer used) The plate in the cabinet: panel coordinates (y = 0 at the back's inside, the cabinet towards -y)
module dimmer_placed() translate([-55, 0, 90]) rotate([90, 0, 0]) translate([0, 0, boss_h + 1]) children();   // on the bosses' tips

module electronics_mounts() {
    dimmer_posts();
    for (p = tie_fix) translate([p[0], 0, p[1]]) difference() {                                 // cable-tie anchors: a bar to thread under
        translate([-3, -6, -5]) cube([6, 6, 10]);
        translate([-4, -4.2, -2.2]) cube([8, 2.6, 4.4]);
    }
    translate([amp_x, 0, amp_z]) amp_mount();
    translate([amp_x - amp_w / 2 - amp_side - cap_d / 2 - 3, 0, amp_z]) cap_saddle();
}
module back_piece(s, upper) intersection() { back_whole(); side(s); zslab(upper ? spring : 0, upper ? H + 1 : spring); }


/* ---------- The back's seam covers (art deco): stepped strips and a sunburst medallion on the OUTSIDE of the back ---------- */
// They cover the seams between the four back pieces and tie them together; screws come from INSIDE through the back (heads sunk in
// counterbores, so the pod lid, 1 mm away, is clear) into blind pilots in the covers, so no screw shows outside. The arm and the
// medallion each print flat (flat face down); the strip is a ziggurat: wide base, narrower step, a centre bead.
back_covers = false;     // the art deco seam covers (a PARKED design: 2026-10-25, the user did not like it); false = a plain back
cov_w = 26;  cov_base = 4;  cov_step = 2;  cov_bead = 2;      // 8 mm in all
cov_off = 8;             // the screws sit this far each side of a seam: one in each piece
cov_pil = 5;             // pilot depth (the 2.5 mm pilot stops 1 mm short of the top of the step)
cov_cb_d = 6.4;  cov_cb = 2.4;                                  // the sunk head on the back's inside: an M3 x 8 pan head
cov_med = 60;            // the medallion, across its flats
cov_z0 = 220;            // the horizontal seam (the spring line)
cov_L_lower = 170;  cov_L_upper = 125;  cov_L_side = 95;       // the arms' lengths (from the medallion's edge)
cov_rows_lower = [36, 80, 125, 170];  cov_rows_upper = [262, 300, 338];  cov_rows_side = [45, 100];   // screw rows: z, z, |x|

// The sunburst: slim rays fanning out above the horizon (the horizontal seam), like the face's sunburst. Defined for the right-hand side; the
// left-hand rays are the mirror images (180 - angle). Each: [angle from +x, width, end radius from the medallion's centre, screw radii, dowel radii].
// Every ray starts at the medallion and is cut along the main arms' edges (a 2 mm gap), so it seems to come out from behind them.
cov_ray_defs = [ [30, 14, 130, [62, 112], []],
                 [60, 14, 120, [60, 105], []],
                 [45, 10,  90, [48, 78], []],
                 [15, 10, 105, [84], [96]],         // one screw + one locating dowel (a 5.5 mm piece of 1.75 mm filament in 2 mm blind holes)
                 [75, 10, 100, [80], [92]] ];
cov_dowel_d = 2.0;  cov_dowel_deep = 3;
cov_gap = 2;
// ray i: 0..4 = the right-hand rays in the order above, 5..9 = their mirror images
cov_rays = concat([for (d = cov_ray_defs) d], [for (d = cov_ray_defs) [180 - d[0], d[1], d[2], d[3], d[4]]]);
function ray_start(r) = let (th = min(r[0] % 180 > 90 ? 180 - r[0] : r[0], 90 - (r[0] % 180 > 90 ? 180 - r[0] : r[0]))) max(cov_med / 2 + cov_gap, (cov_w / 2 + cov_gap) / sin(max(th, 1)));
function ray_pts(r) = [for (x = r[3]) [x * cos(r[0]), cov_z0 + x * sin(r[0])]];
function ray_dowels(r) = [for (x = r[4]) [x * cos(r[0]), cov_z0 + x * sin(r[0])]];
function cover_dowels() = [for (r = cov_rays) for (p = ray_dowels(r)) p];
function cover_fix() = concat(
    [for (z = cov_rows_lower) for (sx = [-1, 1]) [sx * cov_off, z]],
    [for (z = cov_rows_upper) for (sx = [-1, 1]) [sx * cov_off, z]],
    [for (x = cov_rows_side) for (sx = [-1, 1]) for (sz = [-1, 1]) [sx * x, cov_z0 + sz * cov_off]],
    [for (sx = [-1, 1]) for (sz = [-1, 1]) [sx * 12, cov_z0 + sz * 12]],
    [for (r = cov_rays) for (p = ray_pts(r)) p]);
module cov_arm2d(L, w) polygon([[0, -w / 2], [L - w / 2, -w / 2], [L, 0], [L - w / 2, w / 2], [0, w / 2]]);
// One arm, flat, running along +x from the medallion (x = 0) to its pointed tip; pil = the screw rows' distances from the medallion
module cover_arm(L, pil) difference() {
    union() {
        linear_extrude(cov_base) cov_arm2d(L, cov_w);
        translate([0, 0, cov_base - 0.01]) linear_extrude(cov_step + 0.01) offset(delta = -2) cov_arm2d(L, cov_w);
        translate([0, 0, cov_base + cov_step - 0.01]) linear_extrude(cov_bead + 0.01) polygon([[6, -4], [L - 14, -4], [L - 8, 0], [L - 14, 4], [6, 4]]);
    }
    for (x = pil) if (x < L - 12) for (sy = [-1, 1]) translate([x, sy * cov_off, -0.01]) cylinder(d = 2.5, h = cov_pil + 0.01, $fn = 20);
}
module cov_oct(af, h) rotate(22.5) cylinder(d = af / cos(22.5), h = h, $fn = 8);
module cover_medallion() difference() {
    union() {
        cov_oct(cov_med, cov_base);
        translate([0, 0, cov_base - 0.01]) cov_oct(cov_med - 10, cov_step + 0.01);
        translate([0, 0, cov_base + cov_step - 0.01]) cov_oct(cov_med - 20, cov_step + 0.01);
        // the sunburst: 12 ribs and a hub on the top step
        translate([0, 0, cov_base + 2 * cov_step - 0.01]) union() {
            cylinder(d = 8, h = 2.01, $fn = 24);
            for (i = [0 : 11]) rotate(i * 30) translate([6, -1.1, 0]) cube([11, 2.2, 2.01]);
        }
    }
    for (sx = [-1, 1]) for (sz = [-1, 1]) translate([sx * 12, sz * 12, -0.01]) cylinder(d = 2.5, h = cov_pil + 0.01, $fn = 20);
}

// The arms' footprint (with the gap) and the medallion's: what a ray is cut by (2D, in the print frame: x across, y = -z up the back)
module cov_zone2d() {
    translate([-(cov_w / 2 + cov_gap), -500]) square([cov_w + 2 * cov_gap, 1000]);
    translate([-500, -(cov_w / 2 + cov_gap)]) square([1000, cov_w + 2 * cov_gap]);
    rotate(22.5) circle(r = (cov_med + 2 * cov_gap) / 2 / cos(22.5), $fn = 8);
}
module cov_ray2d(r) difference() {
    rotate(-r[0]) translate([ray_start(r), 0]) cov_arm2d(r[2] - ray_start(r), r[1]);
    cov_zone2d();
}
// A decorative ray, flat, in the same frame as the medallion (placed with its matrix); pilots 4.5 deep (base 4 + step 2), centreline screws
module cover_ray(i) let (r = cov_rays[i]) difference() {
    union() {
        linear_extrude(cov_base) cov_ray2d(r);
        translate([0, 0, cov_base - 0.01]) linear_extrude(cov_step + 0.01) offset(delta = -2) cov_ray2d(r);
    }
    for (x = r[3]) translate([x * cos(r[0]), -x * sin(r[0]), -0.01]) cylinder(d = 2.5, h = 4.5 + 0.01, $fn = 20);
    for (x = r[4]) translate([x * cos(r[0]), -x * sin(r[0]), -0.01]) cylinder(d = cov_dowel_d, h = cov_dowel_deep + 0.01, $fn = 16);
}
module cover_ray_placed(i) multmatrix([[1, 0, 0, 0], [0, 0, 1, D], [0, -1, 0, cov_z0], [0, 0, 0, 1]]) cover_ray(i);
module cover_arm_lower() cover_arm(cov_L_lower, [for (z = cov_rows_lower) cov_z0 - cov_med / 2 - z]);
module cover_arm_upper() cover_arm(cov_L_upper, [for (z = cov_rows_upper) z - cov_z0 - cov_med / 2]);
module cover_arm_side() cover_arm(cov_L_side, [for (x = cov_rows_side) x - cov_med / 2]);
// On the back's outside face (y = D, thickness towards +y)
module cover_placed(k) {      // k: "lower", "upper", "right", "left", "med"
    if (k == "lower") multmatrix([[0, -1, 0, 0], [0, 0, 1, D], [-1, 0, 0, cov_z0 - cov_med / 2], [0, 0, 0, 1]]) cover_arm_lower();
    if (k == "upper") multmatrix([[0, 1, 0, 0], [0, 0, 1, D], [1, 0, 0, cov_z0 + cov_med / 2], [0, 0, 0, 1]]) cover_arm_upper();
    if (k == "right") multmatrix([[1, 0, 0, cov_med / 2], [0, 0, 1, D], [0, -1, 0, cov_z0], [0, 0, 0, 1]]) cover_arm_side();
    if (k == "left")  multmatrix([[-1, 0, 0, -cov_med / 2], [0, 0, 1, D], [0, 1, 0, cov_z0], [0, 0, 0, 1]]) cover_arm_side();
    if (k == "med")   multmatrix([[1, 0, 0, 0], [0, 0, 1, D], [0, -1, 0, cov_z0], [0, 0, 0, 1]]) cover_medallion();
}

// The proof of concept: the real crossing cut out of the four back pieces (the real holes) with short arms, to print and screw together
poc_h = 66;      // half the scrap's size, and the arms are 36 mm long
module poc_scrap(s, upper) rotate([-90, 0, 0]) translate([0, -D, 0]) intersection() {
    back_piece(s, upper);
    translate([-poc_h, y_back_in - 1, cov_z0 - poc_h + 2]) cube([2 * poc_h, back_t + 2, (upper ? 2 * poc_h + 56 : 2 * poc_h) - 2]);   // (the upper ones are taller: they carry the 45 and 75 degree rays)   // (from z 156: clear of the tie anchor's tip)
}
module poc_arm_lower() cover_arm(34, [cov_z0 - cov_med / 2 - 170]);
module poc_arm_upper() cover_arm(36, [262 - cov_z0 - cov_med / 2]);
module poc_arm_side()  cover_arm(36, [cov_rows_side[0] - cov_med / 2]);
module covers() { for (k = ["lower", "upper", "right", "left", "med"]) cover_placed(k); for (i = [0 : len(cov_rays) - 1]) cover_ray_placed(i); }


/* ---------- The back's seam lugs (inside) and the plain back's detail (outside) ---------- */
// The four back pieces are jointed by loose PINS across the seams, inside the panel's thickness (nothing stands proud, so the pod lid, 1 mm behind, is
// clear and the pod is unchanged): printed 3.0 mm pins, printed standing up (the method that "worked great" on the Nightingale fixing test), in 3.3 mm
// blind holes in the two seam edges. Dry-fit them, and glue them when you are 100 % happy. On the outside the seams are shadow lines (1.2 mm chamfers) and
// a plain disc covers the crossing.
pin_d = 3.15; pin_hole = 3.3;  pin_deep = 8;  pin_len = 15;                // pin_d 3.15 from the 2026-11-28 ladder (3.0 very loose on the A1); the hole was drawn 0.3 mm over a 3.0 pin; on the A1 the sideways holes came out larger, so the pin is now 0.15 under
seam_v_z = [40, 85, 130, 175, 275, 315, 355];                             // pins along the vertical seam (x = 0), clear of the crossing's disc
seam_h_x = [-125, -85, -45, 45, 85, 125];                                 // pins along the horizontal seam (z = spring)
pin_y = y_back_in + 2.4;                                                  // mid-way up the seam edge left by the 1.2 mm shadow-line chamfer
module seam_pin_holes() {
    for (z = seam_v_z) xcyl(-pin_deep, pin_deep, pin_y, z, pin_hole);
    for (x = seam_h_x) zcyl(x, pin_y, spring - pin_deep, spring + pin_deep, pin_hole);
}
module seam_pin(d = pin_d) hull() {       // a 0.4 mm chamfer at each end: it takes up the bed end's flare (a brim or elephant foot) and starts either end into a hole
    cylinder(d = d - 0.8, h = 0.01, $fn = 32);
    translate([0, 0, 0.4]) cylinder(d = d, h = pin_len - 0.8, $fn = 32);
    translate([0, 0, pin_len - 0.01]) cylinder(d = d - 0.8, h = 0.01, $fn = 32);
}
// The pin joint on a scrap of the REAL vertical seam (upper pieces, around the pin at z = 315): two 40 x 40 pieces outside face down with the shadow-line chamfers and
// the 3.3 mm pin holes, 10 mm apart so you close the seam by hand, and three printed pins standing beside them
module seam_pin_test() {
    for (s = [-1, 1]) translate([s * 5, -295, 0]) rotate([-90, 0, 0]) translate([0, -D, 0]) intersection() {
        back_piece(s, true);
        translate([s < 0 ? -40 : -0.01, y_back_in - 1, 295]) cube([40.01, back_t + 2, 40]);
    }
    for (i = [0 : 2]) translate([(i - 1) * 10, 50, 0]) seam_pin();
}                // print standing up, 14 or so at a time
module seam_grooves() {      // the shadow lines on the outside: a 1.2 mm chamfer each side of each seam
    translate([0, 0, -1]) linear_extrude(H + 4) polygon([[-1.2, D + 0.01], [1.2, D + 0.01], [0, D - 1.2]]);
    translate([0, 0, spring]) rotate([0, 90, 0]) translate([0, 0, -W]) linear_extrude(2 * W) polygon([[-1.2, D + 0.01], [1.2, D + 0.01], [0, D - 1.2]]);
}
// The disc over the crossing: 6 mm, a bevelled edge, on the OUTSIDE of the back, screwed from the OUTSIDE (2026-11-14: the old
// design's screws went in from inside, behind the pod, where no driver can reach once the back is on). Two sets of holes:
//  - disc_fix2: four M3 x 8 pan-head self-tappers, heads in 2.4 mm counterbores; the disc is the drill guide for 2.5 mm pilots
//    drilled about 5 mm into the panels (the screws the kit has);
//  - disc_fix: the four old positions, over the panels' 3.4 mm through holes, now 4.5 mm through with a countersink, in case
//    screws that thread into 3.4 mm turn up (an M4 countersunk self-tapper).
disc_d = 64;  disc_t = 6;  disc_off = 14;
disc2_x = 23;  disc2_z = 8;                                     // the new screws: one per panel, 3.4 mm clear of the old holes' countersinks
disc_cs_d = 8.4;  disc_cs_hole = 4.5;                          // the old holes: an M4 countersunk head (90 degrees)
function disc_fix() = [for (sx = [-1, 1]) for (sz = [-1, 1]) [sx * disc_off, spring + sz * disc_off]];
function disc_fix2() = [for (sx = [-1, 1]) for (sz = [-1, 1]) [sx * disc2_x, spring + sz * disc2_z]];
module back_disc() difference() {        // printed panel side down: the counterbores and countersinks open upwards (no overhangs)
    union() { cylinder(d = disc_d, h = disc_t - 1, $fn = 120); translate([0, 0, disc_t - 1 - 0.01]) cylinder(d1 = disc_d, d2 = disc_d - 4, h = 1.01, $fn = 120); }
    for (sx = [-1, 1]) for (sz = [-1, 1]) translate([sx * disc_off, sz * disc_off, 0]) {
        translate([0, 0, -0.01]) cylinder(d = disc_cs_hole, h = disc_t + 0.02, $fn = 24);
        translate([0, 0, disc_t - (disc_cs_d - disc_cs_hole) / 2]) cylinder(d1 = disc_cs_hole, d2 = disc_cs_d, h = (disc_cs_d - disc_cs_hole) / 2 + 0.01, $fn = 32);
    }
    for (sx = [-1, 1]) for (sz = [-1, 1]) translate([sx * disc2_x, sz * disc2_z, 0]) {
        translate([0, 0, -0.01]) cylinder(d = clear_d, h = disc_t + 0.02, $fn = 24);
        translate([0, 0, disc_t - cov_cb]) cylinder(d = cov_cb_d, h = cov_cb + 0.01, $fn = 32);
    }
}
// The pilots drilled through the disc into the panels (2.5 mm, 5 mm into the 6 mm back): for the clash check, not cut in the print
module disc2_pilots() for (p = disc_fix2()) ycyl(p[0], p[1], D - 5, D + 0.01, 2.5);
module disc_placed() multmatrix([[1, 0, 0, 0], [0, 0, 1, D], [0, -1, 0, spring], [0, 0, 0, 1]]) back_disc();

/* ---------- The pod ---------- */
// Heights of the bolts up the front wall's seam, below the speaker then above it (either run can be empty:
// the port and the speaker leave a gap of only ~26 mm below it, so today there is one, above).
function front_bolt_zs() = [];   // none: the one bolt up the front wall could not be reached (the arch wall crosses its line at a slant); the baffle plate (see base_plate) ties the front seam instead
// The FLOOR seam bolts (2026-10-29). Found: the old bolts at port_z0 + port_h + port_wall + seam_d / 2 passed through AIR (1% of a flange's material round the
// holes): the floor flange band stops at the port's slot, 4.5 mm below them. Now a real flange block stands above the port's roof, the right half has the nut traps,
// and the left half's side wall has an ACCESS HOLE in line with each bolt, closed by a plug (proven on the mini pod: 9.0 hole, 8.3 plug, a screwdriver
// reaches the bolt and turns it easily, 2026-10-29). The side wall is 15 mm thick here (the shell-ledge step).
fl_bolt_z = 203.5;                    // 1 mm under the first bolt height: the plug's counterbore (13 mm) then stays under the step-in at z 209
fl_top    = fl_bolt_z + seam_d / 2 + 1;   // the flange block's top
pacc_d = 9.0;  pacc_cb_d = 13.0;  pacc_cb_h = 1.5;   // access hole and plug seat (as the mini pod's)
pplug_shank = 8.3;  pplug_rib = 0.3;  pplug_len = 3.5;
module pod_plug(marks = 2, plen = pplug_len) difference() {            // stands on its head when printed; 3 crush ribs; a coin lifts it out; 2 rim notches = the 8.3 mm size
    union() {
        cylinder(d = pacc_cb_d - 0.4, h = pacc_cb_h);
        translate([0, 0, pacc_cb_h - 0.01]) cylinder(d = pplug_shank, h = plen + 0.01);
        for (z = [0.8, 1.8, 2.8]) translate([0, 0, pacc_cb_h + z - 0.4]) cylinder(d = pplug_shank + 2 * pplug_rib, h = 0.8);
    }
    translate([-0.6, -pacc_cb_d, pacc_cb_h - 0.8]) cube([1.2, 2 * pacc_cb_d, 1]);
    for (k = [0 : marks - 1]) rotate(k * 30) translate([pacc_cb_d / 2 - 0.9, -0.7, -1]) cube([2, 1.4, pacc_cb_h + 2]);
}
function fl_ys() = [for (y = [pod_y0 + 25 : 40 : pod_y1 - 10]) y];
// The TOP seam (the arch) is NOT bolted: a driver cannot reach a bolt along the arch, whose wall runs almost along the bolt's line (2026-10-29,
// DESIGN_RULES.md). Three BRIDGE PLATES lock it instead, screwed from the open back (a straight run along y) into a rib hanging from each half's
// arch. The plate LOCKS the gap, it does not pull the halves together: press them together on the foam by hand, then screw the plates on. Proven on
// the arch test piece (arch_poc.md, 2026-10-29: all five criteria passed). Each entry: [the rib's flat end y, the screw's x each side, the screw's z].
// The back-most plate is the narrowest, so every plate's screws have a clear run to the open back past the plates behind it.
top_plates = [[154, 16, 354], [112, 32, 352], [70, 48, 346]];     // (the outer plates sit lower: the arch is POINTED, so its wall drops faster than a round arch)
function tp_arch_in(x) = spring + sqrt(pow(R - t - pod_gap - pod_wall, 2) - pow(abs(x) + arch_off, 2));    // the arch's inside height at x

tp_gap = 1.5;  tp_rib_w = 10;  tp_len = 34;  tp_t = 4;  tp_h = 12;  tp_pilot = 11;
// guards: each plate's ends stay 2.5 mm under the arch wall and 0.5 mm under the seam flange's lower edge (found by the clash check 2026-10-29)
assert(min([for (p = top_plates) tp_arch_in(p[1] + tp_gap / 2 + 7) - (p[2] + tp_h / 2)]) >= 2.5, "a top bridge plate's end is too close to the arch wall");
assert(max([for (p = top_plates) p[2] + tp_h / 2]) <= pod_top - pod_wall - seam_d - 0.5, "a top bridge plate would hit the seam flange");
module top_rib(p, sx) intersection() {
    yext(p[0] - tp_len, p[0]) pod2d();                  // trimmed to the pod's own outline: the top of the rib melts into the arch wall
    translate([sx * p[1] - tp_rib_w / 2, 0, 0]) rotate([90, 0, 90]) linear_extrude(tp_rib_w)
        polygon([[p[0], p[2] - 10], [p[0], 400], [p[0] - tp_len, 400], [p[0] - tp_len, p[2] - 10 + tp_len - 7], [p[0] - 7, p[2] - 10]]);   // a 45-degree underside: no support
}
module top_plate(p) difference() {                      // flat: x along the bar, y its height, z its thickness
    translate([-(p[1] + tp_gap / 2 + 7), 0, 0]) cube([2 * (p[1] + tp_gap / 2 + 7), tp_h, tp_t]);
    for (sx = [-1, 1]) translate([sx * (p[1] + tp_gap / 2), tp_h / 2, -1]) cylinder(d = clear_d, h = tp_t + 2, $fn = 32);
}
// The FRONT seam above the speaker is tied by a fourth bridge plate, on two posts standing on the baffle's back face (2026-10-29): the old bolt along x
// at z 322 could not be reached. It sits above the speaker frame (its top edge z 314.5) and well under the top plates (z 340 and up), so its screws also have
// a clear run to the open back. [post top y, screw x each side, screw z]
base_plate = [46, 16, 324];
module base_post(sx) intersection() {
    yext(pod_y0 + pod_front_t - 0.01, base_plate[0]) pod2d();
    translate([sx * base_plate[1] - tp_rib_w / 2, 0, base_plate[2] - tp_h / 2]) cube([tp_rib_w, 400, tp_h]);
}
module top_plates_placed() color("orange") for (p = concat(top_plates, [base_plate])) translate([0, p[0], p[2]]) rotate([-90, 0, 0]) translate([0, -tp_h / 2, 0]) top_plate(p);
module pod() {
    difference() {
        union() {
            yext(pod_y0, pod_y1) difference() { pod2d(); pod2d(pod_wall); }                       // walls
            yext(pod_y0, pod_y0 + pod_front_t) pod2d();                                             // the front: the speaker's baffle
            // the port: a slot on the floor, from the front wall to port_in inside
            translate([-port_w / 2 - port_wall, pod_y0, port_z0 - 0.01]) cube([port_w + 2 * port_wall, pod_front_t + port_in, port_h + port_wall]);
            // bosses for the lid's screws, round the rim; each has a 45-degree ramp down into the wall (the pod prints on its front: a boss starts in mid air)
            for (i = [0 : len(rim_points()) - 1]) pod_boss(rim_points()[i], rim_dirs()[i]);
            // the centre seam's flange, both sides of x = 0: along the floor, the top and the front wall
            intersection() {
                translate([-seam_t, pod_y0, -1]) cube([2 * seam_t, pod_y1 - pod_y0, H + 2]);
                union() {
                    yext(pod_y0, pod_y1) difference() { pod2d(pod_wall - 0.01); pod2d(pod_wall + seam_d); }
                    yext(pod_y0 + pod_front_t - 0.01, pod_y0 + pod_front_t + seam_d) pod2d(pod_wall - 0.01);
                }
            }
            // the floor seam's flange block, from the floor up over the port's roof (the band above stopped 4.5 mm short of the bolts)
            translate([-seam_t, pod_y0 + pod_front_t - 0.01, port_z0 - 0.01]) cube([2 * seam_t, pod_y1 - pod_y0 - pod_front_t + 0.01, fl_top - port_z0 + 0.01]);
            // the top seam's ribs: a bridge plate screws to each pair (see top_plates)
            for (p = top_plates) for (sx = [-1, 1]) top_rib(p, sx);
            for (sx = [-1, 1]) base_post(sx);          // the baffle plate's posts
            // feet at the back: two screws into the shelf
            // each foot has a 45-degree wedge under its front end (the pod prints on its front: a flat 4 mm shelf hung in mid air at layer 142, found in the slicer 2026-10-30)
            for (sx = [-1, 1]) hull() {
                translate([sx * 90 - 8, pod_y1 - 20, pod_z0]) cube([16, 20, pod_wall + 4]);   // (clear of the port)
                translate([sx * 90 - 8, pod_y1 - 20 - 4, pod_z0]) cube([16, 0.01, pod_wall]);
            }
        }
        translate([-port_w / 2, pod_y0 - 1, port_z0]) cube([port_w, pod_front_t + port_in + 1, port_h]);
        ycyl(0, spk_z, pod_y0 - 1, pod_y0 + pod_front_t + 1, spk_cutout);
        // no seam flange behind the speaker: the bar would run through its cone and frame (it bolts above and below)
        ycyl(0, spk_z, pod_y0 + pod_front_t - 0.02, pod_y0 + pod_front_t + seam_d + 1, spk_clear);
        ycyl(0, spk_z, pod_y0 + pod_front_t - 3, pod_y0 + pod_front_t + 1, spk_cutout + 6);          // a chamfer-ish relief behind the cone
        for (a = [45 : 90 : 315]) ycyl(spk_slot_c / 2 * cos(a), spk_z + spk_slot_c / 2 * sin(a), pod_y0 - 1, pod_y0 + pod_front_t + 1, 4.2);
        // the LED strip's channel round the speaker, open at the bottom (the port's mouth is there)
        translate([0, pod_y0 + led_ch_d, spk_z]) rotate([90, 0, 0]) linear_extrude(led_ch_d + 1) difference() {
            circle(r = led_ch_r + led_ch_w / 2); circle(r = led_ch_r - led_ch_w / 2);
            rotate(-90) polygon([[0, 0], [200 * cos(40), 200 * sin(40)], [200 * cos(-40), 200 * sin(-40)]]);
        }
        for (p = rim_points()) ycyl(p[0], p[1], pod_y1 - 11, pod_y1 + 1, insert_d);
        // bolts across the seam (M3 x 16 + nut): along the floor, the top, and up the front wall
        for (y = fl_ys()) {
            xcyl(-seam_t - 1, seam_t + 1, y, fl_bolt_z, clear_d);
            translate([seam_t - nut_h, y, fl_bolt_z]) rotate([0, 90, 0]) cylinder(d = nut_d, h = nut_h + 0.01, $fn = 6);   // the nut's trap in the right half
            xcyl(-pod_w / 2 - 1, -pod_w / 2 + 16, y, fl_bolt_z, pacc_d);                                                 // the access hole through the left half's side wall
            xcyl(-pod_w / 2 - 1, -pod_w / 2 + pacc_cb_h, y, fl_bolt_z, pacc_cb_d);                                       // and the plug's seat
            // (no bolt along the top any more: see top_plates)
        }
        for (p = concat(top_plates, [base_plate])) for (sx = [-1, 1]) ycyl(sx * p[1], p[2], p[0] - tp_pilot, p[0] + 1, insert_d);   // the plates' M3 x 12 self-tappers
        for (zz = front_bolt_zs()) {
            xcyl(-seam_t - 1, seam_t + 1, pod_y0 + pod_front_t + seam_d / 2, zz, clear_d);
            // the nut's hex trap in the right half's seam face, so it can't spin while the bolt is tightened
            translate([seam_t - nut_h, pod_y0 + pod_front_t + seam_d / 2, zz]) rotate([0, 90, 0]) cylinder(d = nut_d, h = nut_h + 0.01, $fn = 6);
        }
        for (sx = [-1, 1]) zcyl(sx * 90, pod_y1 - 12, pod_z0 - 1, pod_z0 + pod_wall + 5, clear_d);
        // the speaker's cable leaves through the floor, into the bay below (seal round it with a grommet or hot glue)
        zcyl(cable_x, cable_y, pod_z0 - 1, pod_z0 + pod_wall + 1, cable_d);
    }
}
boss_ramp = 12;      // how far the ramp runs toward the wall (the longest boss-to-wall reach is about 8 mm; the pod's outline trims the rest)
module pod_boss(p, u) {
    y0 = pod_y1 - 12;
    translate([p[0], y0, p[1]]) rotate([-90, 0, 0]) cylinder(d = 9, h = 12);
    intersection() {
        yext(pod_y0, pod_y1) pod2d();
        hull() {   // the boss's front end, and the same circle 12 mm toward the wall and 12 mm lower: the underside slopes at 45 degrees from the wall
            translate([p[0], y0, p[1]]) rotate([-90, 0, 0]) cylinder(d = 9, h = 0.01);
            translate([p[0] + u[0] * boss_ramp, y0 - boss_ramp, p[1] + u[1] * boss_ramp]) rotate([-90, 0, 0]) cylinder(d = 9, h = 0.01);
        }
    }
}
// the way to the wall from each rim point (x, z): same order as rim_points()
function rim_dirs() = concat(
    [for (sx = [-1, 1]) for (z = [0, 1]) [sx, 0]],
    [for (a = [25, 55, 80]) for (sx = [-1, 1]) let (r = R - t - pod_gap - 8)
        (r * cos(a) - arch_off > pod_w / 2 - 6) ? [sx, 0] : [sx * cos(a), sin(a)]],
    [[0, -1]]);
function rim_points() = concat(
    [for (sx = [-1, 1]) for (z = [pod_z0 + 12, pod_z0 + 80]) [sx * (pod_w / 2 - 6), z]],
    [for (a = [25, 55, 80]) for (sx = [-1, 1]) let (r = R - t - pod_gap - 8)
        [sx * min(r * cos(a) - arch_off, pod_w / 2 - 6), spring + r * sin(a)]],
    [[0, pod_z0 + 6]]);
module pod_half(s) intersection() { pod(); side(s); }
// The two lid halves meet in a HALF-LAP along the centre line (2026-11-09; a plain butt joint leaked straight into the sealed pod): over a strip lid_lap_w wide
// each half keeps one layer only. The LEFT half keeps the pod-side layer, the RIGHT half the outside layer, a lid_lap_clr gap at each end and a
// (lid_t - 2 lid_tab) gap between the layers for a bead of sealant or a strip of foam. The centre screw goes through both layers.
// Printing: the right half outside face down (its tab is on the bed), the left half pod side down (its tab is on the bed): see print_lid.
lid_lap_w = 12;  lid_tab = 2.35;  lid_lap_clr = 0.2;
// A gasket groove in the left half's tab (its upper face, open to the right half): a 2 mm round foam or rubber cord lies in it, stands 0.8 mm proud and is
// squeezed 0.5 mm by the right half's tab, so the lap seals without tape or sealant. It runs the full height, beside (not through) the centre screw hole.
lid_groove_w = 2.4;  lid_groove_d = 1.2;  lid_groove_x = 3.4;
module lid_box(xa, xb, ya, yb) translate([xa, ya, -1000]) cube([xb - xa, yb - ya, 3000]);
module pod_lid_half(s) {
    y0 = pod_y1 + gasket;  y1 = y0 + lid_t;  h = lid_lap_w / 2;
    difference() {
        intersection() {
            pod_lid();
            union() {
                if (s < 0) { lid_box(-1000, -h, y0 - 1, y1 + 1); lid_box(-h, h - lid_lap_clr, y0 - 1, y0 + lid_tab); }
                else       { lid_box(h, 1000, y0 - 1, y1 + 1);   lid_box(-h + lid_lap_clr, h, y1 - lid_tab, y1 + 1); }
            }
        }
        if (s < 0) lid_box(lid_groove_x - lid_groove_w / 2, lid_groove_x + lid_groove_w / 2, y0 + lid_tab - lid_groove_d, y0 + lid_tab + 1);   // the cord's groove
    }
}
module pod_lid() difference() {
    yext(pod_y1 + gasket, pod_y1 + gasket + lid_t) pod2d();
    for (p = rim_points()) ycyl(p[0], p[1], pod_y1, pod_y1 + gasket + lid_t + 1, clear_d);
    // the shell's back lugs (12 x 12, the back screws to them) stand in from the walls at this depth: the lid steps round them
    // (the arch lugs are TURNED to run along the wall since 2026-10-28: the notch is turned the same way, or their corners poke 14 mm3 each into the lid; found by check_fit.py 2026-10-29)
    for (i = [0 : len(edge_lugs()) - 1]) let (l = edge_lugs()[i], d = edge_lug_dirs()[i])
        translate([l[0], pod_y1 + gasket - 1, l[1]]) rotate([0, atan2(-d[1], d[0]), 0]) translate([-6 - lug_clr, 0, -6 - lug_clr]) cube([12 + 2 * lug_clr, lid_t + 2, 12 + 2 * lug_clr]);
}

/* ---------- Fretwork, port sleeve, plinth ---------- */
module fret2d() {
    rib = 6; hub_r = 26;
    module ray(a, r0) rotate(90 + a) translate([r0, -rib / 2]) square([H, rib]);
    intersection() {
        grille2d();
        translate([0, grille_base]) union() {
            circle(r = hub_r);
            for (a = [-75 : 25 : 75]) ray(a, 0);
            for (a = [-62.5 : 25 : 62.5]) ray(a, 70);
            for (a = [-68.75 : 12.5 : 68.75]) ray(a, 125);
            for (r = [70, 125]) difference() { circle(r = r + rib / 2); circle(r = r - rib / 2); }
        }
    }
    difference() { offset(delta = 7) grille2d(); grille2d(); }        // the border: over the face, hiding its seam
}
module port_sleeve() difference() {      // from the face's back to the pod's front, round the port
    translate([-port_w / 2 - port_wall, face_t, port_z0 - port_wall]) cube([port_w + 2 * port_wall, led_gap - 0.5, port_h + 2 * port_wall]);
    translate([-port_w / 2, face_t - 1, port_z0]) cube([port_w, led_gap + 2, port_h]);
}
module plinth_whole() difference() {
    translate([-W / 2 - plinth_out, -plinth_out - 6, 0]) cube([W + 2 * plinth_out, D + 2 * plinth_out + 6, plinth_h]);
    for (x = plinth_xs) for (y = plinth_ys) zcyl(x, y, plinth_h - 10, plinth_h + 1, insert_d);
}
module plinth(s) intersection() { plinth_whole(); side(s); }

// Drill template for the shell floor's 4 plinth holes per half (2026-11-09): a thin frame that sits on the floor of shell_lower_L (as USED: lip down) with its
// flange-side rail against the centre flange and its lip hooked over the floor's front edge; the 3.5 mm holes guide a 3.4 mm drill from above. The
// holes are symmetrical, so one frame per half (mirror images; each 134 mm wide, so they print on two plates). Modelled here as used, for the LEFT half; drill_template(s) is the printed form (lip up).
dt_t = 3;  dt_lip = 9;  dt_gap = 0.3;  dt_hole = 3.5;
dt_x0 = -(W / 2 - t - 4);  dt_x1 = -flange_t - dt_gap;  dt_y0 = y_front_in - 3 - dt_gap;
module drill_template_use() {
    zt = bay_floor;
    difference() {
        union() {
            translate([dt_x0, dt_y0, zt]) cube([dt_x1 - dt_x0, 38 - dt_y0, dt_t]);                  // front end bar
            translate([dt_x0, 163, zt]) cube([dt_x1 - dt_x0, 14, dt_t]);                            // back end bar
            translate([dt_x1 - 10, dt_y0, zt]) cube([10, 177 - dt_y0, dt_t]);                       // the rail against the centre flange
            translate([dt_x0, dt_y0, zt - dt_lip]) cube([dt_x1 - dt_x0, 3, dt_lip + dt_t]);         // the lip over the floor's front edge
        }
        for (x = [-100, -40]) for (y = plinth_ys) zcyl(x, y, zt - 1, zt + dt_t + 1, dt_hole);
        for (l = front_lugs()) if (l[1] < zt + 15 && l[0] < 0) translate([l[0] - 6.5, y_front_in, zt - 1]) cube([13, 9.5, dt_t + 2]);   // clear of the floor-level front lug(s)
    }
}
module drill_template(s) translate([0, 0, bay_floor + dt_t]) rotate([0, 180, 0]) mirror([s > 0 ? 1 : 0, 0, 0]) drill_template_use();

/* ---------- What's inside, for the pictures ---------- */
module speaker() color("#222") translate([0, pod_y0 + pod_front_t, spk_z]) rotate([-90, 0, 0]) {
    linear_extrude(spk_flange) offset(r = 6) square(spk_frame - 12, center = true);
    cylinder(d1 = 96, d2 = 60, h = spk_depth - 14);
    translate([0, 0, spk_depth - 14]) cylinder(d = spk_magnet, h = 14);
}
module insides() {
    speaker();
    top_plates_placed();
    translate([0, 0, meter_z]) meter_model();
    color("#999") translate([knob_x, face_t, controls_z]) rotate([-90, 0, 0]) cylinder(d = 30, h = 32);
    color("#999") translate([-knob_x, face_t, controls_z]) rotate([-90, 0, 0]) cylinder(d = 14, h = 22);
    electronics_model();
    color("#fff6d8") translate([0, pod_y0 - 3, spk_z]) rotate([90, 0, 0]) difference() { cylinder(d = 140, h = 2); cylinder(d = 120, h = 3);
        rotate(-90) translate([0, 0, -1]) linear_extrude(4) polygon([[0, 0], [200 * cos(40), 200 * sin(40)], [200 * cos(-40), 200 * sin(-40)]]); }  // LED ring, open at the bottom
}
module electronics_model() {
    color("gold") for (h = pi3_holes()) translate([h[0], y_back_in, h[1]]) rotate([90, 30, 0]) cylinder(d = 5 / cos(30), h = standoff_h, $fn = 6);
    color("green") translate([pi3_x0, y_back_in - standoff_h - 1.6, pi3_z0]) cube([pi3_l, 1.6, pi3_w]);
    color("silver") translate([pi_xs(pi3_l - 21, pi3_l + 2), y_back_in - standoff_h - 1.6 - 16, pi3_z0 + 2]) cube([23, 16, 52]);   // USB + Ethernet
    color("black") translate([pi_xs(7, 58), y_back_in - standoff_h - 1.6 - 8.5, pi3_z0 + 1]) cube([51, 8.5, 5]);           // the header
    color("white", 0.6) translate([pi_xs(10.6 - 5.5, 10.6 + 5.5), y_back_in - standoff_h - 1.6 - 8, pi3_z0 + pi3_w]) cube([11, 8, 30]);  // power plug
    color("purple") translate([amp_x - amp_w / 2, y_back_in - amp_lift - amp_pcb, amp_z - amp_h / 2]) cube([amp_w, amp_pcb, amp_h]);
    color("#2a6") translate([amp_x - 5, y_back_in - amp_lift - amp_pcb - 8, amp_z - amp_h / 2]) cube([10, 8, 7]);             // its screw terminal
    color("black") translate([amp_x - amp_w / 2, y_back_in - amp_lift - amp_pcb - 8.5, amp_z + amp_h / 2 - 2.5]) cube([amp_w, 8.5, 2.5]);   // its header
    color("#226") translate([amp_x - amp_w / 2 - amp_side - cap_d / 2 - 3, y_back_in - 5, amp_z - 8]) cylinder(d = 10, h = 16);   // the capacitor
    color("#335") dimmer_model_direct();                                                                                             // the LED dimmer on its two posts
}


/* ---------- Trims and knobs: printed, screwed on from behind (M3 x 12, heads sunk 2 mm into the face's back) ---------- */
// Each trim is 6 mm thick at its screws: M3 x 12 (head sunk 2 mm) through the face goes 5 mm into a blind
// 2.5 mm pilot. Brass ones: gold silk PLA, or paint; the plaque's letters by a colour change.
font       = "Fira Sans Compressed:style=SemiBold";
trim_t     = 6;
pilot_d    = 2.5;
pilot_deep = 5.5;
module trim_pilots(pts) for (p = pts) ycyl(p[0], p[1], -pilot_deep, 0.01, pilot_d);

// The name plaque: rounded, the name raised 0.8 mm.
plaque_wh = [134, 24];
// The plaque's two parts, for a printer that changes colour itself (the A1's AMS lite):
// plaque_base (one colour) and plaque_name (the other), placed to load as one object.
module plaque_name() translate([0, -trim_t, plaque_z]) rotate([90, 0, 0]) linear_extrude(0.8)
    text("PHONOSPHERE", size = 12, font = font, halign = "center", valign = "center", spacing = 1.12);
module plaque_base() difference() {
    translate([0, 0, plaque_z]) yext(-trim_t, 0) offset(r = 3) square(plaque_wh - [6, 6], center = true);
    trim_pilots([for (p = trim_fix) if (abs(p[1] - plaque_z) < 1) p]);
}
module plaque_trim() { plaque_base(); plaque_name(); }

// The louvre: a stepped frame round the port's mouth (port_w x port_h), one rounded brass bar
// across the middle (one only: the port mustn't be choked; it still has ~75 % of its area).
module louvre_trim() difference() {
    union() {
        translate([0, 0, louvre_z]) {
            yext(-trim_t, 0) difference() { offset(r = 3) square([port_w + 14, port_h + 10], center = true); square([port_w, port_h], center = true); }
            yext(-trim_t - 2, -trim_t + 0.01) difference() { offset(r = 1.5) square([port_w + 6, port_h + 5], center = true); square([port_w, port_h], center = true); }
            translate([0, -trim_t + 1.4, 0]) rotate([0, 90, 0]) cylinder(d = 2.6, h = port_w + 1, center = true, $fn = 24);
        }
    }
    trim_pilots([for (p = trim_fix) if (abs(p[1] - louvre_z) < 1) p]);
}

// The escutcheon behind the selector: a ring open at the bottom, 1 to 6 raised round it.
module escutcheon_trim() difference() {
    union() {
        translate([knob_x, 0, controls_z]) {
            yext(-trim_t, 0) difference() { circle(r = 30); circle(r = 14); polygon([[0, 0], [-40, -30], [40, -30]]);
                                            translate([-40, -60]) square([80, 60 - (controls_z - plinth_h - 19)]); }   // clear of the moulding
            for (i = [0 : 5]) translate([22 * sin(sel_angles[i]), -trim_t, 22 * cos(sel_angles[i])]) rotate([90, 0, 0])
                linear_extrude(0.8) text(str(i + 1), size = 5.5, font = font, halign = "center", valign = "center");
        }
    }
    trim_pilots([for (p = trim_fix) if (abs(p[1] - (controls_z - 4)) < 1) p]);
}

// The grille cloth's stretcher: an arched frame the cloth wraps round (glued or taped at its back),
// screwed to the six bosses behind the face (M3 x 8 into the inserts), the cloth facing the
// fretwork. Its bottom bar stays above the port's mouth.
cloth_t = 3;
// The seams: each printed piece of the back, the face, the shell and the plinth in its own colour (look at the radio assembled).
PIECE_COLS = ["#d94f4f", "#4f8fd9", "#e0b030", "#4fb06a"];   // lower L, lower R, upper L, upper R
module seam_colours(which) {
    for (i = [0 : 3]) color(PIECE_COLS[i]) let (sx = i % 2 == 0 ? -1 : 1, up = i >= 2) {
        if (which == "back") back_piece(sx, up);
        if (which == "face") face_piece(sx, up);
        if (which == "shell") if (up) shell_upper(sx); else shell_lower(sx);
    }
}
// The cloth frame stands spacer_h off the face on these loose spacers (or buy M3 x 8 mm spacers): the M3 x 16 self-tapper goes through
// the frame (3), the spacer (8) and 5 mm into the face's pilot. Print them upright, six in a row.
module cloth_spacers() for (i = [0 : len(cloth_fix) - 1]) translate([i * (boss_d + 3), 0, 0]) difference() {
    cylinder(d = boss_d, h = spacer_h, $fn = 32);
    translate([0, 0, -1]) cylinder(d = clear_d, h = spacer_h + 2, $fn = 24);
}
module cloth_frame2d() difference() {
    intersection() { offset(delta = -(grille_inset - 14)) outline2d(); translate([-W, port_z0 + port_h + 3]) square([2 * W, H]); }
    intersection() { offset(delta = -(grille_inset - 2)) outline2d(); translate([-W, grille_base + 3]) square([2 * W, H]); }
}
module cloth_frame() difference() {
    yext(face_t + spacer_h, face_t + spacer_h + cloth_t) cloth_frame2d();
    for (p = cloth_fix) ycyl(p[0], p[1], face_t, face_t + spacer_h + cloth_t + 1, clear_d);
}

// The knobs. The bore: "D" (a 6 mm shaft with a flat, as most EC11s) or "round" (a tight 6 mm
// press fit, for a knurled shaft); check each part's shaft when it's here.
knob_bore_vol = "D";
sel_bore_d = 6.5;    // the selector knob's bore between its crush ribs (comfortably over the 6.0 mm shaft)
sel_rib_tip = 5.7;   // the circle the six crush ribs' tips make: the shaft's splines cut into them, so a hole that prints 0.2 mm out either way still grips (a plain bore went from tight in a ring to slack in the knob)
sel_ribs = 6;  sel_rib_w = 0.8;
sel_hub_d0 = 16;     // the hub's width at the bed (was 12: a top-heavy knob on a small tip wobbles while it prints)
knob_bore_sel = "splined";   // a plain round 6 mm shaft with splines: a bore a little under 6 mm, the splines bite
module bore(kind, deep) {
    if (kind == "D") linear_extrude(deep) intersection() { circle(d = 6.15, $fn = 40); translate([-4, -3.2]) square([8, 4.65 + 0.1]); }
    else if (kind == "splined") difference() {            // a round bore with crush ribs standing in it
        cylinder(d = sel_bore_d, h = deep, $fn = 48);
        for (i = [0 : sel_ribs - 1]) rotate(i * 360 / sel_ribs) translate([sel_rib_tip / 2, -sel_rib_w / 2, -1]) cube([sel_bore_d / 2 - sel_rib_tip / 2 + 0.4, sel_rib_w, deep + 2]);
    }
    else cylinder(d = 5.95, h = deep, $fn = 40);
}
// Volume: stepped and fluted, a pointer groove; its skirt covers the face's 16 mm hole.
module volume_knob() difference() {
    union() {
        cylinder(d = 42, h = 6);
        cylinder(d = 34, h = 18);
        translate([0, 0, 18]) cylinder(d1 = 34, d2 = 29, h = 5);
    }
    for (i = [0 : 23]) rotate(i * 15) translate([17.5, 0, 7]) cylinder(d = 3.2, h = 20, $fn = 16);
    translate([-1, 6, 21]) cube([2, 12, 5]);
    translate([0, 0, -0.01]) bore(knob_bore_vol, 13);
}
// Six short rings with bores 5.9 to 6.4 mm (one to six notches on the rim) to try on the splined shaft: the A1 at 0.28 mm printed even a 6.1 mm bore too small,
// so print this at the 0.20 mm profile the real knob will use
ring_ladder = [5.9, 6.0, 6.1, 6.2, 6.3, 6.4];
// The knob in two colours: the body (black) up to 12 mm, and the pointer's top (white) above it (print coordinates are the knob's own)
module selector_knob_body() intersection() { selector_knob(); translate([-50, -50, -sel_hub_h - 1]) cube([100, 100, sel_hub_h + 1 + 12]); }
module selector_knob_pointer() intersection() { selector_knob(); translate([-50, -50, 12]) cube([100, 100, 10]); }
module bore_ring_ladder() for (i = [0 : len(ring_ladder) - 1]) translate([i * 18, 0, 0]) difference() {
    cylinder(d = 14, h = 8, $fn = 64);
    translate([0, 0, -0.01]) cylinder(d = ring_ladder[i], h = 8.1, $fn = 48);
    translate([0, 0, -0.01]) cylinder(d1 = ring_ladder[i] + 2.4, d2 = ring_ladder[i], h = 1.2, $fn = 48);     // the same lead-in as the knob
    for (k = [0 : i]) rotate(90 + k * 25) translate([7, 0, 4]) cube([2.4, 1.2, 9], center = true);       // the notches
}
// Selector: a pointer, as a band switch's.
module selector_knob() difference() {
    union() {
        cylinder(d = 24, h = 7);
        translate([0, 0, 7]) cylinder(d1 = 24, d2 = 20, h = 5);
        hull() { cylinder(d = 10, h = 15); translate([0, 14, 0]) cylinder(d = 3.5, h = 15); }
        translate([0, 0, -sel_hub_h]) cylinder(d1 = sel_hub_d0, d2 = 24, h = sel_hub_h + 0.01);   // drops into the escutcheon's opening
    }
    translate([0, 0, -sel_hub_h - 0.01]) bore(knob_bore_sel, sel_hub_h + 5.5);   // the shaft's tip is 11 mm past the thread: it reaches ~10.5 mm into the bore
    translate([0, 0, -sel_hub_h - 0.01]) cylinder(d1 = sel_rib_tip + 3.0, d2 = sel_rib_tip, h = 1.5, $fn = 48);   // a lead-in chamfer at the entrance: the splined shaft's sharp tips start straight (the Prusa test knob was hard to push on)
}
xt = ["#c9a227", "#3a2416"];   // the trims' and the knobs' colours (-D xt=[...] re-colours them, as xc does the big parts)
module trims() {
    color(xt[0]) { plaque_trim(); louvre_trim(); escutcheon_trim(); }
    color("#c9a86a") cloth_frame();
    color(xt[1]) {
        translate([-knob_x, -4, controls_z]) rotate([90, 0, 0]) volume_knob();   // 4 mm off the face
        translate([knob_x, -trim_t - 0.5, controls_z]) rotate([90, 0, 0]) rotate(-sel_angles[1]) selector_knob();
    }
}

/* ---------- The meter's holder, clamp and bezel (z from the meter's centre) ---------- */
// The holder: a plug that fills the face's window (the lip in front), and behind the face a block
// with the meter's pocket, open at the back. Four M3 x 16 self-tappers go in from behind, heads
// sunk in it, through the face into the bezel's pilots; the clamp's two screws go into it.
module meter_holder() difference() {
    union() {
        yext(mtr_y_sq0 - mtr_lip, face_t + 0.01) offset(r = 3.7) square(meter_win - [7.4 + 0.6, 7.4 + 0.6], center = true);
        yext(face_t, mtr_y_back) offset(r = 4) square(mtr_flange - [8, 8], center = true);
    }
    yext(mtr_y_sq0, mtr_y_back + 1) square([mtr_sq + 2 * mtr_fit, mtr_sq + 2 * mtr_fit], center = true);   // the pocket
    ycyl(0, 0, -1, mtr_y_sq0 + 0.01, mtr_front_d + 0.6);                                                   // the round front, through the lip
    for (p = mtr_fix) {
        ycyl(p[0], p[1], face_t - 1, mtr_y_back + 1, clear_d);
        ycyl(p[0], p[1], mtr_y_back - 3.5, mtr_y_back + 1, 6.5);                                           // the heads, sunk
    }
    for (p = mtr_clamp_fix) ycyl(p[0], p[1], mtr_y_back - 10, mtr_y_back + 1, insert_d);
    // the LED: down through the top, its tip just over the case; a second hole underneath, if wanted
    for (sz = [-1, 1]) {
        zcyl(0, led_y, sz * (mtr_sq / 2 + mtr_fit - 1), sz * (mtr_flange[1] / 2 + 1), led_d);
        zcyl(0, led_y, sz * (mtr_flange[1] / 2 - 1), sz * (mtr_flange[1] / 2 + 1), 6.2);                   // its rim
    }
}
// The clamp: a plate on the holder's back, a slot for the block and its tabs (wherever the block
// sits up or down), pressing on the foam either side.
module meter_clamp() difference() {
    yext(mtr_y_back, mtr_y_back + mtr_plate_t) offset(r = 3) square([64 - 6, 52 - 6], center = true);
    yext(mtr_y_back - 1, mtr_y_back + mtr_plate_t + 1) square([mtr_slot_w, mtr_sq + 2], center = true);
    for (p = mtr_clamp_fix) ycyl(p[0], p[1], mtr_y_back - 1, mtr_y_back + mtr_plate_t + 1, clear_d);
}
// The bezel: a stepped frame over the window, a raised ring round the dial (its opening flared),
// and three deco lines each side. Brass, as the other trims.
module meter_bezel() difference() {
    union() {
        yext(-4, 0) offset(r = 6) square([98 - 12, 58 - 12], center = true);
        yext(-trim_t, -3.99) offset(r = 4) square([90 - 8, 50 - 8], center = true);
        ycyl(0, 0, -trim_t - 1.5, -trim_t + 0.01, 50);
    }
    translate([0, 0.01, 0]) rotate([90, 0, 0]) cylinder(d1 = mtr_front_d + 0.6, d2 = mtr_front_d + 5, h = trim_t + 1.5 + 0.03);
    for (sx = [-1, 1]) for (z = [-6, 0, 6]) translate([sx > 0 ? 28 : -41, -trim_t - 1, z - 0.6]) cube([13, 1.6, 1.2]);
    trim_pilots(mtr_fix);
}
// The meter, for the pictures.
module meter_model() {
    color("#e8e4d0", 0.8) translate([-mtr_sq / 2, mtr_y_sq0, -mtr_sq / 2]) cube([mtr_sq, mtr_sq_t, mtr_sq]);
    color("#f2e05a") ycyl(0, 0, 0, mtr_y_sq0 + 0.01, mtr_front_d);
    color("#e8e4d0") translate([0, mtr_y_sq1, -mtr_sq / 2 + 2]) yext(0, 14.5) hull() { translate([-8.5, 0]) square([17, 9]); translate([0, 9]) circle(d = 17); }
}
module meter_parts() {
    color("#5a3924") { meter_holder(); meter_clamp(); }
    color("#c9a227") meter_bezel();
}

/* ---------- Print orientations ---------- */
module print_shell(s, upper) rotate([90, 0, 0]) translate([0, -y_front_in, 0])
    intersection() { shell_body(); side(s); zslab(upper ? spring : 0, upper ? H + 1 : spring); }   // on its front edge
module print_face(s, upper) translate([0, 0, face_t]) rotate([-90, 0, 0]) face_piece(s, upper);   // back down, relief up
module print_backing(s, upper) rotate([90, 0, 0]) translate([0, -ctl_skin, 0]) face_piece(s, upper, true);   // the glued face down
module print_back(s, upper) rotate([-90, 0, 0]) translate([0, -D, 0]) back_piece(s, upper);       // outside down
module print_pod(s) rotate([90, 0, 0]) translate([0, -pod_y0, 0]) pod_half(s);                     // front down
module print_lid(s) {
    if (s > 0) rotate([-90, 0, 0]) translate([0, -(pod_y1 + gasket + lid_t), 0]) pod_lid_half(s);     // outside face down
    else rotate([90, 0, 0]) translate([0, -(pod_y1 + gasket), 0]) pod_lid_half(s);                    // pod side down (so the half-lap's tab is on the bed)
}
// The speaker's mount on a scrap of the pod's front wall: a 150 mm square round the speaker, both halves, with the
// centre seam's flange and the front-wall bolts that fall in it (~1 h, ~30 g in draft). Front down, like the pod.
module speaker_test_half(s) rotate([90, 0, 0]) translate([0, -pod_y0, 0]) intersection() {
    pod_half(s);
    translate([-75, pod_y0 - 1, spk_z - 75]) cube([150, pod_front_t + seam_d + 1.5, 150]);
}
// For looking at before printing: the scrap of front wall with the speaker in it, as it will sit (model position).
// cut = 1 removes the right half, so a side view shows the slice through the middle.
module speaker_fit(cut = 0) difference() {
    union() {
        color("#d9a441") intersection() { pod(); translate([-75, pod_y0 - 1, spk_z - 75]) cube([150, pod_front_t + seam_d + 1.5, 150]); }
        color("#555") speaker();
    }
    if (cut) translate([0, pod_y0 - 5, spk_z - 100]) cube([200, 100, 200]);
}
// The speaker against everything of the pod it must clear: the volume of overlap (empty = clear).
// Each front-wall seam bolt hole must be open along its length: a thin rod down the hole's axis; whatever is left of it is
// solid in the way (empty = good). It also echoes how many holes there are, so a loop that makes none is seen.
module seam_probe() {
    echo(front_seam_bolts = len(front_bolt_zs()), at_z = front_bolt_zs());
    intersection() { pod(); for (zz = front_bolt_zs()) translate([-seam_t, pod_y0 + pod_front_t + seam_d / 2, zz]) rotate([0, 90, 0]) cylinder(d = 2, h = 2 * seam_t, $fn = 8); }
}
// The radio pulled apart along its depth, in the order it goes together: the face (with its trims, knobs, meter and the
// port sleeve) at the front, the shell, then the speaker pod out of the back (with the speaker and the LED ring), its lid,
// and the back (with the Pi, the amp and the capacitor on it); the plinth drops away underneath. ex = the spacing.
ex = 60;
// the colours of the exploded view's big parts: face, shell, pod, lid, back, plinth (-D xc=[...] re-colours it)
xc = ["#7a5230", "#4e2f1c", "#d9a441", "#c98a00", "#4e2f1c", "#3a2416"];
x_only = 0;   // 0 = the whole exploded view; 1..11 = just that group (the callouts' anchors come from these)
module exploded_view(d = 60) {
    translate([0, -2.2 * d, 0]) {
        if (x_only == 0 || x_only == 1) color(xc[0]) front_whole();
        if (x_only == 0 || x_only == 2) trims();
        if (x_only == 0 || x_only == 3) { translate([0, 0, meter_z]) meter_parts(); translate([0, 0, meter_z]) meter_model(); }
        if (x_only == 0 || x_only == 4) color("#5a3924") port_sleeve();
        if (x_only == 0) {
            color("#999") translate([knob_x, face_t, controls_z]) rotate([-90, 0, 0]) cylinder(d = 30, h = 32);
            color("#999") translate([-knob_x, face_t, controls_z]) rotate([-90, 0, 0]) cylinder(d = 14, h = 22);
        }
    }
    if (x_only == 0 || x_only == 5) color(xc[1]) shell_body();
    translate([0, 3.2 * d, 0]) {
        if (x_only == 0 || x_only == 6) color(xc[2]) pod();
        if (x_only == 0 || x_only == 7) { speaker(); color("#fff6d8") hw_item(12); }
    }
    if (x_only == 0 || x_only == 8) translate([0, 4.2 * d, 0]) color(xc[3]) pod_lid();
    translate([0, 5.2 * d, 0]) {
        if (x_only == 0 || x_only == 9) color(xc[4]) back_whole();
        if (x_only == 0 || x_only == 10) electronics_model();
    }
    if (x_only == 0 || x_only == 11) translate([0, 0, -0.8 * d]) color(xc[5]) plinth_whole();
}
// Every piece of hardware against the whole cabinet, and the cabinet's parts against each other: check_fit.sh renders
// these with -D chk_i=N / chk_a=N -D chk_b=N and measures what is left (a touch is nothing; a few mm3 or more is a clash).
HW_NAMES = ["speaker", "meter", "volume control body", "selector body", "Pi board", "Pi USB/Ethernet", "Pi header", "Pi power plug",
            "amp board", "amp terminal", "amp header", "capacitor", "LED ring"];
ST_NAMES = ["shell", "face", "back", "pod", "pod lid", "port sleeve", "plinth", "meter holder", "trims"];
chk_i = 0; chk_a = 0; chk_b = 1;
module hw_item(i) {
    if (i == 0) speaker();
    if (i == 1) translate([0, 0, meter_z]) meter_model();
    if (i == 2) translate([knob_x, face_t, controls_z]) rotate([-90, 0, 0]) cylinder(d = 30, h = 32);
    if (i == 3) translate([-knob_x, face_t, controls_z]) rotate([-90, 0, 0]) cylinder(d = 14, h = 22);
    if (i == 4) translate([pi3_x0, y_back_in - standoff_h - 1.6, pi3_z0]) cube([pi3_l, 1.6, pi3_w]);
    if (i == 5) translate([pi_xs(pi3_l - 21, pi3_l + 2), y_back_in - standoff_h - 1.6 - 16, pi3_z0 + 2]) cube([23, 16, 52]);
    if (i == 6) translate([pi_xs(7, 58), y_back_in - standoff_h - 1.6 - 8.5, pi3_z0 + 1]) cube([51, 8.5, 5]);
    if (i == 7) translate([pi_xs(10.6 - 5.5, 10.6 + 5.5), y_back_in - standoff_h - 1.6 - 8, pi3_z0 + pi3_w]) cube([11, 8, 30]);
    if (i == 8) translate([amp_x - amp_w / 2, y_back_in - amp_lift - amp_pcb, amp_z - amp_h / 2]) cube([amp_w, amp_pcb, amp_h]);
    if (i == 9) translate([amp_x - 5, y_back_in - amp_lift - amp_pcb - 8, amp_z - amp_h / 2]) cube([10, 8, 7]);
    if (i == 10) translate([amp_x - amp_w / 2, y_back_in - amp_lift - amp_pcb - 8.5, amp_z + amp_h / 2 - 2.5]) cube([amp_w, 8.5, 2.5]);
    if (i == 11) translate([amp_x - amp_w / 2 - amp_side - cap_d / 2 - 3, y_back_in - 5, amp_z - 8]) cylinder(d = 10, h = 16);
    if (i == 12) translate([0, pod_y0 - 3, spk_z]) rotate([90, 0, 0]) difference() { cylinder(d = 140, h = 2); cylinder(d = 120, h = 3);
        rotate(-90) translate([0, 0, -1]) linear_extrude(4) polygon([[0, 0], [200 * cos(40), 200 * sin(40)], [200 * cos(-40), 200 * sin(-40)]]); }
}
module st_item(i) {
    if (i == 0) shell_body();
    if (i == 1) front_whole();
    if (i == 2) back_whole();
    if (i == 3) pod();
    if (i == 4) pod_lid();
    if (i == 5) port_sleeve();
    if (i == 6) plinth_whole();
    if (i == 7) translate([0, 0, meter_z]) meter_parts();
    if (i == 8) trims();
}
// The cable routes must be open: a thin rod down each route against everything it could meet (empty = open).
// The cloth frame's pilots need solid face round them (2 mm of wall each side): a disc round each pilot must miss the sunburst's openings.
module pilot_walls() intersection() {
    yext(-20, face_t + 1) difference() { grille2d(); fret2d(); }
    for (p = cloth_fix) ycyl(p[0], p[1], face_t - cloth_pilot - 1, face_t + 1, insert_d + 4);
}
module cable_probe() intersection() {
    union() { pod(); pod_lid(); shell_body(); front_whole(); back_whole(); }
    union() {
        translate([cable_x, cable_y, zs0 - 25]) cylinder(d = 3, h = (pod_z0 + 25) - (zs0 - 25), $fn = 12);          // speaker: pod floor, shelf, into the bay
        translate([-80, face_t + led_gap / 2, zs0 - 25]) cylinder(d = 3, h = 25 + 25, $fn = 12);                   // glow: the front shelf hole
    }
}
module cable_view() {   // the speaker's cable, drawn (red), through the cutaway
    module seg(a, b) hull() { translate(a) sphere(d = 4, $fn = 8); translate(b) sphere(d = 4, $fn = 8); }
    pts = [[0, pod_y0 + pod_front_t + 12, spk_z + 48], [cable_x, 120, pod_z0 + 40], [cable_x, cable_y, pod_z0 + 12], [cable_x, cable_y, zs0 - 30],
           [amp_x, y_back_in - 30, amp_z + 30], [amp_x, y_back_in - amp_lift - amp_pcb - 6, amp_z + 6]];
    color("red") for (i = [0 : len(pts) - 2]) seg(pts[i], pts[i + 1]);
}
module chk_hw() intersection() { hw_item(chk_i); cabinet(); }
module chk_pair() intersection() { st_item(chk_a); st_item(chk_b); }
module speaker_clash() intersection() { speaker_blocked(); pod(); }
module speaker_blocked() translate([0, pod_y0 + pod_front_t, spk_z]) rotate([-90, 0, 0]) {
    translate([0, 0, 0.05]) linear_extrude(spk_flange - 0.05) offset(r = 6) square(spk_frame - 12, center = true);   // (its frame lies ON the baffle: a touch is not a clash)
    cylinder(d1 = 96, d2 = 60, h = spk_depth - 14);
    translate([0, 0, spk_depth - 14]) cylinder(d = spk_magnet, h = 14);
}
module speaker_test() { translate([-6, 0, 0]) speaker_test_half(-1); translate([6, 0, 0]) speaker_test_half(1); }
// The amp's mount on a scrap of panel, to check the holes line up before the real back (~10 min)
module amp_test() rotate([-90, 0, 0]) union() {
    translate([-14, 0, -13]) cube([28, 2.4, 26]);
    amp_mount();
}
// Three pairs of posts, 12.4 / 12.7 / 13.0 mm apart (one, two, three notches on the plate's edge
// beside each pair): the pair the amp's holes drop straight over is the spacing (amp_hole_dx).
module amp_spacing_test() difference() {
    union() {
        translate([-14, -21, 0]) cube([28, 42, 2.4]);
        for (i = [0 : 2]) for (sx = [-1, 1]) translate([sx * (12.4 + 0.3 * i) / 2, -13 + 13 * i, 2.4])
            difference() { cylinder(d = amp_post_d, h = amp_lift, $fn = 32); translate([0, 0, -0.5]) cylinder(d = amp_pilot, h = amp_lift + 1, $fn = 16); }
    }
    for (i = [0 : 2]) for (k = [0 : i]) translate([-14 - 0.01, -13 + 13 * i - 2 + 2 * k, -1]) cube([1.2, 1, 5]);   // the notches
}
// A control's plate: sits in the face's D pocket, the part's bushing through it (printed flat).
module ctl_plate(bush_d) linear_extrude(ctl_plate_t) difference() { ctl_d2d(); circle(d = bush_d); }
module encoder_plate() ctl_plate(enc_bush_d);
// The selector's plate: keyed (not D-flat: the round 28.5 mm body would hit a flat), 4 mm thick, with a slot for the body's anti-turn pin
module selector_plate() linear_extrude(sel_plate_t) difference() {
    ctl_key2d();
    circle(d = sel_bush_d);
    hull() for (r = [sel_pin_r - 1.5, sel_pin_r + 1.5]) translate([0, -r]) circle(d = sel_pin_d + sel_slot_play, $fn = 24);   // toward the top once fitted
}
// The controls on scraps: a piece of face with a control's hole and D pocket (front down), the
// encoder's plate beside it, and a piece of back with the button's hole -- to check an EC11 /
// KY-040 and the 16 mm button fit before the big prints (~20 min)
module controls_test() {
    difference() {
        translate([-20, -20, 0]) cube([40, 40, face_t]);
        translate([0, 0, -1]) cylinder(d = ctl_hole, h = face_t + 2);
        translate([0, 0, ctl_skin]) linear_extrude(face_t) mirror([0, 1, 0]) ctl_d2d(0.15);
    }
    translate([0, 42, 0]) encoder_plate();
    translate([36, 0, 0]) difference() {
        translate([-12, -20, 0]) cube([24, 40, back_t]);
        translate([0, 0, -1]) cylinder(d = button_d, h = back_t + 2);
    }
}
// The meter's parts: the holder and the clamp back down, the bezel back down (its pilots blind).
module print_meter_holder() translate([0, 0, mtr_y_back]) rotate([-90, 0, 0]) meter_holder();
module print_meter_clamp() translate([0, 0, mtr_y_back + mtr_plate_t]) rotate([-90, 0, 0]) meter_clamp();
module print_meter_bezel() rotate([-90, 0, 0]) meter_bezel();
// A scrap of face with the meter's window and screw holes (front down), and the three parts:
// to check the meter's fit, the clamp and the LED before the big prints.
module meter_face_scrap() difference() {
    yext(0, face_t) offset(r = 3) square([94 - 6, 58 - 6], center = true);
    yext(-1, face_t + 1) offset(r = 4) square(meter_win - [8, 8], center = true);
    for (p = mtr_fix) ycyl(p[0], p[1], -1, face_t + 1, clear_d);
}
module meter_test() {
    translate([-58, 42, 0]) rotate([90, 0, 0]) meter_face_scrap();
    translate([56, 42, 0]) print_meter_holder();
    translate([-58, -42, 0]) print_meter_bezel();
    translate([56, -42, 0]) print_meter_clamp();
}
module print_plaque() rotate([-90, 0, 0]) translate([0, 0, -plaque_z]) plaque_trim();                          // back down, letters up
module print_plaque_base() rotate([-90, 0, 0]) translate([0, 0, -plaque_z]) plaque_base();
module print_plaque_name() rotate([-90, 0, 0]) translate([0, 0, -plaque_z]) plaque_name();
module print_louvre() rotate([90, 0, 0]) translate([0, trim_t + 2, -louvre_z]) louvre_trim();                     // front down
module print_escutcheon() rotate([-90, 0, 0]) translate([-knob_x, 0, -controls_z]) escutcheon_trim();           // back down, numbers up
module print_cloth_frame() rotate([90, 0, 0]) translate([0, -(face_t + spacer_h), 0]) cloth_frame();

PARTS = ["shell_lower_L", "shell_lower_R", "shell_upper_L", "shell_upper_R",
         "face_lower_L", "face_lower_R", "face_upper_L", "face_upper_R",
         "back_lower_L", "back_lower_R", "back_upper_L", "back_upper_R",
         "pod_L", "pod_R", "top_plates", "pod_plugs", "ledge_pins", "ledge_pin_ladder", "pod_lid_L", "pod_lid_R", "port_sleeve", "plinth_L", "plinth_R", "drill_template_L", "drill_template_R", "speaker_test", "speaker_test_L", "speaker_test_R", "speaker_fit", "speaker_fit_cut", "speaker_clash", "seam_probe", "chk_hw", "chk_pair", "exploded_view", "cable_probe", "pilot_walls", "seams_back", "seams_face", "seams_shell", "amp_test", "amp_spacing_test", "controls_test", "meter_test", "meter_holder", "meter_clamp", "meter_bezel", "encoder_plate", "selector_plate", "dimmer_plate", "back_disc", "seam_pin", "seam_pins", "seam_pin_ladder", "dimmer_spacing_test", "dimmer_mount_test", "seam_pin_test", "bore_ring_ladder", "selector_knob_body", "selector_knob_pointer", "cover_arm_lower", "cover_arm_upper", "cover_arm_side", "cover_medallion", "covers", "cover_ray_0", "cover_ray_1", "cover_ray_2", "cover_ray_3", "cover_ray_4", "cover_ray_5", "cover_ray_6", "cover_ray_7", "cover_ray_8", "cover_ray_9",  "poc_scrap_lower_L", "poc_scrap_lower_R", "poc_scrap_upper_L", "poc_scrap_upper_R", "poc_arm_lower", "poc_arm_upper", "poc_arm_side",
         "plaque", "plaque_base", "plaque_name", "louvre", "escutcheon", "cloth_frame", "cloth_spacers", "volume_knob", "selector_knob",
         "backing_lower_L", "backing_lower_R", "backing_upper_L", "backing_upper_R"];
module part_by_name(name) {
    if (name == "shell_lower_L") print_shell(-1, false);
    if (name == "shell_lower_R") print_shell(1, false);
    if (name == "shell_upper_L") print_shell(-1, true);
    if (name == "shell_upper_R") print_shell(1, true);
    if (name == "face_lower_L") print_face(-1, false);
    if (name == "face_lower_R") print_face(1, false);
    if (name == "face_upper_L") print_face(-1, true);
    if (name == "face_upper_R") print_face(1, true);
    if (name == "backing_lower_L") print_backing(-1, false);
    if (name == "backing_lower_R") print_backing(1, false);
    if (name == "backing_upper_L") print_backing(-1, true);
    if (name == "backing_upper_R") print_backing(1, true);
    if (name == "back_lower_L") print_back(-1, false);
    if (name == "back_lower_R") print_back(1, false);
    if (name == "back_upper_L") print_back(-1, true);
    if (name == "back_upper_R") print_back(1, true);
    if (name == "pod_L") print_pod(-1);
    if (name == "pod_R") print_pod(1);
    if (name == "ledge_pins") for (i = [0 : 7]) translate([i * 6, 0, 0]) ledge_pin();
    // press-fit test (2026-11-13): 3 rows of 3 pins, nearest row 3.0 mm, then 3.15, then 3.3 (the holes are 3.4); keep each row apart, they look alike
    if (name == "ledge_pin_ladder") for (r = [0 : 2]) for (i = [0 : 2]) translate([i * 6, r * 6, 0]) ledge_pin(3.0 + 0.15 * r);          // the lower/upper shell seam's 8 pins
    if (name == "pod_plugs") for (i = [0 : len(fl_ys()) - 1]) translate([i * 15, 0, 0]) pod_plug(2);
    if (name == "top_plates") {      // the four plates in a 2 x 2 layout (a tall stack of four made the slicer's arrangement differ from the design: the as-built check flagged every layer, 2026-10-29)
        pls = concat(top_plates, [base_plate]);
        offs = [[-30, 0], [30, 0], [-50, tp_h + 8], [60, tp_h + 8]];   // back + baffle plates (short), middle + front (long)
        order = [0, 3, 1, 2];
        for (i = [0 : 3]) translate([offs[i][0], offs[i][1], 0]) top_plate(pls[order[i]]);
    }
    if (name == "pod_lid_L") print_lid(-1);
    if (name == "pod_lid_R") print_lid(1);
    if (name == "port_sleeve") rotate([90, 0, 0]) translate([0, -face_t, 0]) port_sleeve();       // on end
    if (name == "drill_template_L") drill_template(-1);
    if (name == "drill_template_R") drill_template(1);
    if (name == "plinth_L") rotate([0, 0, 90]) plinth(-1);     // turned: 222 deep, the MK2.5's bed is 210
    if (name == "plinth_R") rotate([0, 0, 90]) plinth(1);
    if (name == "speaker_test") speaker_test();
    if (name == "speaker_fit") speaker_fit();
    if (name == "speaker_fit_cut") speaker_fit(1);
    if (name == "speaker_clash") speaker_clash();
    if (name == "seam_probe") seam_probe();
    if (name == "chk_hw") chk_hw();
    if (name == "cable_probe") cable_probe();
    if (name == "pilot_walls") pilot_walls();
    if (name == "seams_back") seam_colours("back");
    if (name == "seams_face") seam_colours("face");
    if (name == "seams_shell") seam_colours("shell");
    if (name == "chk_pair") chk_pair();
    if (name == "speaker_test_L") speaker_test_half(-1);
    if (name == "speaker_test_R") speaker_test_half(1);
    if (name == "amp_test") amp_test();
    if (name == "dimmer_plate") dimmer_plate();
    if (name == "back_disc") back_disc();
    if (name == "dimmer_spacing_test") dimmer_spacing_test();
    if (name == "dimmer_mount_test") dimmer_mount_test();
    if (name == "seam_pin_test") seam_pin_test();
    if (name == "bore_ring_ladder") bore_ring_ladder();
    if (name == "selector_knob_body") selector_knob_body();
    if (name == "selector_knob_pointer") selector_knob_pointer();
    if (name == "seam_pin") seam_pin();
    if (name == "seam_pins") for (r = [0 : 3]) for (i = [0 : 3]) translate([i * 6, r * 6, 0]) seam_pin();   // the back seams' 13 pins and 3 spare, standing (as ledge_pins)
    if (name == "seam_pin_ladder") for (r = [0 : 2]) for (i = [0 : 1]) translate([i * 6, r * 6, 0]) seam_pin(3.05 + 0.1 * r);   // 2026-11-28: 3.0 pins very loose in the back seams' 3.3 holes; rows 3.05 / 3.15 / 3.25 (row 0 = 3.05)
    if (name == "cover_arm_lower") cover_arm_lower();
    if (name == "cover_arm_upper") cover_arm_upper();
    if (name == "cover_arm_side") cover_arm_side();
    if (name == "cover_medallion") cover_medallion();
    if (name == "covers") covers();
    if (name == "cover_ray_0") cover_ray(0);
    if (name == "cover_ray_1") cover_ray(1);
    if (name == "cover_ray_2") cover_ray(2);
    if (name == "cover_ray_3") cover_ray(3);
    if (name == "cover_ray_4") cover_ray(4);
    if (name == "cover_ray_5") cover_ray(5);
    if (name == "cover_ray_6") cover_ray(6);
    if (name == "cover_ray_7") cover_ray(7);
    if (name == "cover_ray_8") cover_ray(8);
    if (name == "cover_ray_9") cover_ray(9);
    if (name == "poc_scrap_lower_L") poc_scrap(-1, false);
    if (name == "poc_scrap_lower_R") poc_scrap(1, false);
    if (name == "poc_scrap_upper_L") poc_scrap(-1, true);
    if (name == "poc_scrap_upper_R") poc_scrap(1, true);
    if (name == "poc_arm_lower") poc_arm_lower();
    if (name == "poc_arm_upper") poc_arm_upper();
    if (name == "poc_arm_side") poc_arm_side();
    if (name == "amp_spacing_test") amp_spacing_test();
    if (name == "controls_test") controls_test();
    if (name == "meter_test") meter_test();
    if (name == "meter_holder") print_meter_holder();
    if (name == "meter_clamp") print_meter_clamp();
    if (name == "meter_bezel") print_meter_bezel();
    if (name == "encoder_plate") encoder_plate();
    if (name == "selector_plate") selector_plate();
    if (name == "plaque") print_plaque();
    if (name == "plaque_base") print_plaque_base();
    if (name == "plaque_name") print_plaque_name();
    if (name == "louvre") print_louvre();
    if (name == "escutcheon") print_escutcheon();
    if (name == "cloth_frame") print_cloth_frame();
    if (name == "cloth_spacers") cloth_spacers();
    if (name == "volume_knob") volume_knob();
    if (name == "selector_knob") selector_knob();
}

module cabinet() {
    color(xc[1]) shell_body();
    color(xc[0]) front_whole();
    color("#4e2f1c") back_whole();
    color("#5a3924") pod();
    color("#5a3924") pod_lid();
    color("#5a3924") port_sleeve();
    color(xc[5]) plinth_whole();
    translate([0, 0, meter_z]) meter_parts();
    trims();
}

if (part == "assembly") { cabinet(); insides(); }
else if (part == "cutaway") difference() {
    union() { cabinet(); insides(); }
    translate([-1000, -100, -1]) cube([1000 - 0.01, D + 200, H + 10]);
}
else if (part == "exploded") {
    color("#4e2f1c") { translate([-40, 0, 0]) shell_lower(-1); translate([40, 0, 0]) shell_lower(1);
                       translate([-40, 0, 60]) shell_upper(-1); translate([40, 0, 60]) shell_upper(1); }
    translate([0, -150, 0]) { color("#7a5230") { translate([-30, 0, 0]) face_piece(-1, false); translate([30, 0, 0]) face_piece(1, false);
                                                 translate([-30, 0, 50]) face_piece(-1, true); translate([30, 0, 50]) face_piece(1, true); }
                              }
    translate([0, 170, 0]) color("#4e2f1c") { translate([-30, 0, 0]) back_piece(-1, false); translate([30, 0, 0]) back_piece(1, false);
                                              translate([-30, 0, 60]) back_piece(-1, true); translate([30, 0, 60]) back_piece(1, true); }
    translate([0, 0, 120]) color("#5a3924") { pod(); translate([0, 60, 0]) pod_lid(); }
    translate([0, 0, -50]) color("#3a2416") { translate([-20, 0, 0]) plinth(-1); translate([20, 0, 0]) plinth(1); }
}
else if (part == "exploded_view") exploded_view(ex);
else if (part == "cable_cutaway") difference() {
    union() { cabinet(); insides(); cable_view(); }
    translate([-1000, -100, -1]) cube([1000 - 0.01, D + 200, H + 10]);
}
else if (part == "bed_check") for (n = PARTS) echo(n);
else if (part != "none") part_by_name(part);
