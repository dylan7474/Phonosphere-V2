// Phonosphere V2: every printed part laid as it prints, by name (part = "v2_..."), for Fit2Print's export.
// (The v2_ prefix keeps clear of V1's own part names, which V1's file still answers to: they draw nothing here.)
include <v2.scad>
v2part = "none";
module v2_print(n) {
    if (n == "v2_shell_lower_L") print_shell(-1, false);        // standing on the front edge (V1's routine, V2's shell)
    if (n == "v2_shell_lower_R") print_shell(1, false);
    if (n == "v2_shell_upper_L") print_shell(-1, true);
    if (n == "v2_shell_upper_R") print_shell(1, true);
    if (n == "v2_baffle_L") rotate([-90, 0, 0]) translate([0, -(baf_y + baf_t), 0]) baffle_half(-1);   // its back down, the flange up
    if (n == "v2_baffle_R") rotate([-90, 0, 0]) translate([0, -(baf_y + baf_t), 0]) baffle_half(1);
    if (n == "v2_plinth_L") plinth(-1);
    if (n == "v2_plinth_R") plinth(1);
    // joint coupons (pieces of the real shell)
    for (c = ["front_lug", "rear_lug", "ledge_lower", "ledge_upper", "floor_L", "floor_R"]) if (n == str("v2_coupon_", c)) coupon(c);
    // V1's components (unchanged designs)
    if (n == "v2_meter_holder") print_meter_holder();
    if (n == "v2_meter_clamp") print_meter_clamp();
    if (n == "v2_meter_bezel") print_meter_bezel();
    if (n == "v2_plaque") print_plaque();
    if (n == "v2_escutcheon") print_escutcheon();
    if (n == "v2_volume_knob") volume_knob();
    if (n == "v2_selector_knob_body") selector_knob_body();
    if (n == "v2_selector_knob_pointer") selector_knob_pointer();
    // Two-colour trims (one plate, group "trims_2c"): the raised lettering/numbers (the top 0.8 mm, above the 6 mm trim) in the second colour.
    // Laid out apart on the plate here, because a group keeps its pieces where they are drawn.
    if (n == "v2_2c_plaque_base")       translate(TRIM_LAY[0]) print_plaque_base();
    if (n == "v2_2c_plaque_name")       translate(TRIM_LAY[0]) print_plaque_name();
    if (n == "v2_2c_escutcheon_base")   translate(TRIM_LAY[1]) below_z(trim_t + 0.01) print_escutcheon();
    if (n == "v2_2c_escutcheon_numbers") translate(TRIM_LAY[1]) above_z(trim_t + 0.01) print_escutcheon();   // cut 0.01 above the face: a cut ON the face leaves a zero-thick sheet
    if (n == "v2_2c_meter_bezel")       translate(TRIM_LAY[2]) print_meter_bezel();
    if (n == "v2_2c_meter_clamp")       translate(TRIM_LAY[3]) print_meter_clamp();
}
TRIM_LAY = [[0, 75, 0], [-55, 0, 0], [45, 0, 0], [0, -65, 0]];   // plaque, escutcheon, bezel, clamp
v2_print(part);
// The whole selector knob as one piece (body + pointer), hub down: only to check the two-colour print's shape (the pointer alone is never printed)
if (part == "v2_selector_knob_whole") selector_knob();

// FLUSH two-colour trims: the modules live in v2.scad (the model's trims use them too)
module v2_flush(n) {
    if (n == "v2_flush_plaque_base")        flush_plaque_base();
    if (n == "v2_flush_plaque_name")        flush_plaque_name();
    if (n == "v2_flush_escutcheon_base")    flush_esc_base();
    if (n == "v2_flush_escutcheon_numbers") flush_esc_numbers();
    if (n == "v2_bezel_black")              rotate([-90, 0, 0]) bezel_black();     // print_meter_bezel's way up: face up
    if (n == "v2_bezel_white")              rotate([-90, 0, 0]) bezel_white();
}
v2_flush(part);

// BODGE for the FIRST front only (cut with V1's 16 mm control holes): the ENCODER (volume) only - its body (~12 mm) is smaller than
// the hole, so a flange in front alone would let it pull out (user, 2026-12-11). The selector is fine with a metal washer.
// A top hat pushed in from BEHIND (its 1 mm flange, 22 mm across, bears on the back of the wood; the plug fills the hole to 0.1 mm
// under the face) + a thin printed washer under the nut on the front (hidden by the knob). Nut clamps washer + wood + flange.
// Thread used: 2.7 wood + 1.0 flange + 0.8 washer + ~2 nut = 6.5 of the encoder's ~7 mm.
ins_flange_t = 1.0;  ins_flange_d = 22;  ins_plug_d = 15.7;  ins_plug_h = 2.6;  ins_washer_t = 0.8;  ins_washer_d = 20;
module enc_tophat() difference() {
    union() { cylinder(d = ins_flange_d, h = ins_flange_t, $fn = 96); cylinder(d = ins_plug_d, h = ins_flange_t + ins_plug_h, $fn = 96); }
    translate([0, 0, -1]) cylinder(d = enc_bush_d, h = 10, $fn = 64);
}
module enc_washer() difference() { cylinder(d = ins_washer_d, h = ins_washer_t, $fn = 96); translate([0, 0, -1]) cylinder(d = enc_bush_d, h = 3, $fn = 64); }
if (part == "v2_enc_tophat") enc_tophat();       // flange down on the bed
if (part == "v2_enc_washer") translate([30, 0, 0]) enc_washer();
// where they sit in the radio (for the clash check): flange behind the front, washer on the front face
module enc_insert_in_place() translate([-knob_x, 0, controls_z]) {
    translate([0, ctl_skin + ins_flange_t, 0]) rotate([90, 0, 0]) enc_tophat();
    translate([0, 0, 0]) rotate([90, 0, 0]) enc_washer();
}
if (part == "enc_insert_in_place") enc_insert_in_place();
