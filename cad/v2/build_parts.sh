#!/bin/bash
# Build every V2 part (assembled frame) into out/v2parts, then run the checks.
cd "$(dirname "$0")" && mkdir -p out/v2parts && rm -f out/v2parts/*.stl
PARTS="shell_lower_L shell_lower_R shell_upper_L shell_upper_R baffle_L baffle_R 
       wood_front mouldings pilasters rear rear_screws electronics speaker meter bezel_black bezel_white trims trims_lettering knobs cloth_frame plinth_L plinth_R
       cloth led_strip controls button hw_screws_front hw_screws_cloth hw_screws_trims hw_screws_baffle hw_bolts_shell hw_screws_plinth"
for p in $PARTS; do
  ( openscad -q --backend=manifold -D "v2part=\"$p\"" -o out/v2parts/$p.stl v2.scad 2>&1 | grep -iE "^ERROR|undefined" | sed "s/^/$p: /" ) &
  while [ "$(jobs -r | wc -l)" -ge 3 ]; do wait -n; done
done; wait
ls out/v2parts/*.stl | wc -l
