// printer_offsets.scad -- what the printer + filament + profile did to a known size; written by calibrate.py from the calibration card.
// hole_comp: add this to a hole's drawn diameter to get the size you want (a hole that prints 0.2 small has hole_comp = 0.2).
// outer_comp: add this to an outside dimension (a block that prints 0.1 big has outer_comp = -0.1).
// New features should use hole_d(nominal). Existing proven values (the selector 9.6, pin hole 3.3, ...) already include their allowance: leave them.
hole_comp = 0;
outer_comp = 0;
function hole_d(d) = d + hole_comp;
function outer_d(d) = d + outer_comp;
