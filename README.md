# Phonosphere V2

![Phonosphere V2 from the front: an art deco cathedral radio with a laser-cut wooden front, sunburst grille, fluted pilasters, a name plaque, a VU meter and two knobs](cad/v2/out/v2_model.png)

A **1930s-style cathedral radio, very art deco**, made on a hobby laser and a 3D printer. The front and rear are
laser-cut plywood; the shell, baffle, plinth and trims are printed. Inside is a Raspberry Pi running
[SleepRadioPi-OS](https://github.com/dylan7474/SleepRadioPi-OS) (internet radio, albums, audiobooks, podcasts, a
radio DJ and a web page). This repository is the **cabinet**: the model, the files to cut and print, and how it goes
together.

> **Status:** the design is checked by machine (no part overlaps another, every screw can be reached with a
> driver, every printed part slices without unsupported overhangs) and the joints were proven on test coupons.
> The first one is being built now, so expect small changes.

**Pull-apart 3D model:** [cad/v2/view/V2_model_3d.html](cad/v2/view/V2_model_3d.html). GitHub can't show it in the
page: download it (*Download raw file*), open it in a browser, drag to turn, use the slider to pull the parts apart,
or tick *Cut away the right half*.

## The design

- **Size:** 288 W x 355 H x 192 D mm.
- **One laser-cut wooden front:** a single sheet of 2.7 mm basswood ply with the sunburst cut through it. The
  mouldings and pilasters (the same ply) are glued on. It is screwed on from **inside**, so no screws show.
- **One wooden rear:** a ply sheet with vent slots and the power hole, screwed on from outside with washers.
- **Shell:** 4 printed pieces bolted together (floor seam, crown and side ledges); every bolt is reached with a
  hex key from the open front or back.
- **Sound and light:** a Visaton FR 10 (4") on a printed two-piece baffle behind the grille, with a warm COB LED
  ring on the baffle lighting the grille cloth from behind.
- **Controls:** a volume encoder (EC11, push to pause) and a 6-way rotary selector, mounted straight through the
  front; a needle VU meter as the dial, lit by its own warm 5 mm LED.
- **Two-colour trims:** the name plaque, the 1-6 dial ring and the meter bezel print in two colours with the
  lettering **flush** (an inlay, not raised).
- **Electronics on the base:** Pi 3 + MAX98357A amplifier, so the rear lifts off with nothing attached.

## What you need

**Laser** (a bed of at least 420 x 297 mm, e.g. an xTool M2; the A3 files are laid out landscape):

| File (cad/v2/cut/) | Sheet |
|---|---|
| `V2_1_front_A3.svg` | front |
| `V2_2_rear_A3_outside_up.svg` | rear (cut with its outside face up) |
| `V2_3_mouldings_pilasters_A3.svg` | the two moulding rings and the pilaster layers |
| `V2_4_cloth_frame_A4.svg` | the grille cloth's frame |
| `V2_5_coupon_scraps_120x50.svg` | small scraps for the joint test coupons |

The files allow for a **0.10 mm kerf** in 2.7 mm basswood ply: cut a 50 mm square first and check it measures
49.9 mm.

**3D printer** (bed 256 x 256 mm, e.g. Bambu A1; PLA): STLs in `cad/v2/stl/`, each laid flat as it prints:
4 shell pieces, 2 baffle halves, 2 plinth halves, meter holder and clamp, volume knob, selector knob, and the joint
test coupons. The two-colour parts are ready-made Bambu Studio projects in `cad/v2/print/` (black + white, 0.20 mm
layers): plaque, dial ring, meter bezel and knobs; their STL halves are in `cad/v2/stl/` too (`*_base` / `*_name`,
`bezel_black` / `bezel_white`).

**Fixings** (kept to as few types as possible):

| Fixing | Where |
|---|---|
| 3 x 12 wood screw | front (10, from inside through the shell's lugs), cloth frame (4) |
| M3 x 8 | rear panel (with M3 washers), trims, speaker, baffle |
| M3 x 12 | shell bolts with M3 nuts, plinth, meter clamp |
| M2.5 standoffs, M2 self-tappers | the Pi and the amplifier |

## Build order (short)

1. **Test first:** cut the coupon scraps and print the joint coupons; check each joint (front lug, rear lug,
   ledge pair, floor pair) goes together tight before the big prints.
2. Cut the front, mouldings and cloth frame; print the small parts; test-fit the meter, trims and controls.
3. **Glue the mouldings to the front before** screwing the front to the shell (the front screws bite into the
   moulding).
4. Print the baffle and check the LED glow behind the cloth; then print the shells (lower first) and the plinth.
5. Assemble the shell, fit the front from inside, the electronics on the base, then the rear.

## The model

Everything is [OpenSCAD](https://openscad.org/) (a recent build with the Manifold backend is much faster):

- `cad/v2/v2.scad`: the radio (`-D v2part="..."` draws one part in place, or `assembly`).
- `cad/v2/v2_print.scad`: every printed part laid as it prints (`-D part="v2_..."`).
- `cad/v2/make_cut.py`: writes the laser sheets to `cad/v2/cut/`.
- `cad/v2/build_parts.sh` + `check_v2.py` + `check_reach.py`: build every part and check overlaps, bed fit and
  driver reach (Python with trimesh, numpy, manifold3d).
- `cad/v2/make_view_v2.py`: rebuilds the pull-apart viewer.
- `cad/phonosphere.scad` and `cad/wood_face.scad`: the shared library (the first, larger Phonosphere, whose look
  and bought parts V2 keeps at 96%).

## Licence

[CC BY-NC-SA 4.0](https://creativecommons.org/licenses/by-nc-sa/4.0/): build it, share it and adapt it with credit, not for sale; share changes under the same licence. Full text in [LICENSE](LICENSE).
