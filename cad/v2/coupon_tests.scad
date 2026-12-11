// Pictures of the 4 coupon tests: each coupon in place, with its wood and fasteners pulled apart along the fastener.
include <v2.scad>
v2part = "none";
test = 1;  ex = 14;   // explode distance
fl = front_lugs()[3];  rl = edge_lugs()[3];
module bolt(len) { color("#bbbbbb") { cylinder(d = 5.5, h = 2.4); translate([0, 0, 2.4]) cylinder(d = 2.9, h = len); } }
module nut() color("#888888") difference() { cylinder(d = 6.2, h = 2.4, $fn = 6); translate([0, 0, -1]) cylinder(d = 3, h = 5); }
module wood(c) color(c) children();
if (test == 1) {   // front lug: (from the front) moulding square, front square, the lug, the screw from behind
    color("#d9a441") intersection() { shell_lower(1); translate([fl[0] - 18, y_front_in, fl[1] - 14]) cube([30, 22, 28]); }
    translate([fl[0], -ex, fl[1]]) wood("#c08850") translate([-15, 0, -15]) cube([30, ply_t, 30]);            // front square
    translate([fl[0], -2 * ex - ply_t, fl[1]]) wood("#8a5a30") translate([-15, 0, -15]) cube([30, ply_t, 30]); // moulding square
    translate([fl[0], y_front_in + fl_t + ex, fl[1]]) rotate([90, 0, 0]) bolt(9.6);                         // 3 x 12 wood screw
}
if (test == 2) {   // rear lug: the lug, the rear square, a washer, the screw from outside
    color("#d9a441") intersection() { shell_lower(1); translate([rl[0] - 18, y_back_in - 24, rl[1] - 14]) cube([30, 24, 28]); }
    translate([rl[0], y_back_in + ex, rl[1]]) wood("#c08850") translate([-15, 0, -15]) cube([30, ply_t, 30]);
    translate([rl[0], y_back_in + ply_t + 2 * ex, rl[1]]) rotate([-90, 0, 0]) color("#dddddd") difference() { cylinder(d = 7, h = 0.6); cylinder(d = 3.2, h = 3, center = true); }
    translate([rl[0], y_back_in + ply_t + 3 * ex + 2.4, rl[1]]) rotate([90, 0, 0]) bolt(5.6);
}
if (test == 3) {   // ledge: lower piece, upper piece (lifted), bolt up from below, nut on top
    x = W / 2 - t - flange / 2;  y = ledge_ys[1];
    color("#d9a441") intersection() { shell_lower(1); translate([W / 2 - 30, y - 12, spring - 22]) cube([30, 24, 22]); }
    translate([0, 0, ex]) color("#e8c070") intersection() { shell_upper(1); translate([W / 2 - 30, y - 12, spring]) cube([30, 24, 22]); }
    translate([x, y, spring - flange_t - 2 * ex]) bolt(9.6);   // M3 x 12
    translate([x, y, spring + flange_t + ex + 4]) nut();     // just above its pocket, on the upper piece's ledge
}
if (test == 4) {   // floor: left piece, right piece (pulled apart), bolt from the left, nut in the right
    y = seam_ys[1];  z = bay_floor + flange / 2;
    translate([-ex, 0, 0]) color("#d9a441") intersection() { shell_lower(-1); translate([-30, y - 12, plinth_h]) cube([30, 24, 22]); }
    translate([ex, 0, 0]) color("#e8c070") intersection() { shell_lower(1); translate([0, y - 12, plinth_h]) cube([30, 24, 22]); }
    translate([-flange_t - 3 * ex, y, z]) rotate([0, 90, 0]) bolt(9.6);
    translate([flange_t + 3 * ex, y, z]) rotate([0, 90, 0]) nut();
}
