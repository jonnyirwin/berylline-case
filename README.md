# Berylline Tray Case

> ⚠️ **NOTE** I have had this case printed in resin at [JLC3DP](https://jlc3dp.com).
> It is not truly friction fit and I have secured case to PCB using double sided tape.
> It would be trivial to update it to be friction fit, but as I am happy with it as is, I am unlikely to try to make this adjustment.

A minimal 3D-printable tray case for the [Berylline](https://github.com/jcmkk3/trochilidae)
keyboard (ergogen, `choc_spaced` preset). The PCB drops into the tray from above;
switch legs, MCU pins, and the power-header pins protrude through cutouts in the
bottom plate. Silicone bumper feet stick to the PCB underside and poke through
foot holes to keep the overall height to a minimum.

![OpenSCAD preview of the left tray case, looking into the bottom plate](berylline_case.png)

*OpenSCAD preview (left hand): the bottom plate showing the switch, MCU, power-header,
and bumper-foot cutouts.*

## Printed Case

![Resin printed case - front view](IMG_4723.jpg)
![Resin printed case - alternate view](IMG_4724.jpg)

*Berylline case printed in resin at [JLC3DP](https://jlc3dp.com).*

## Files

| File | Description |
|------|-------------|
| `berylline_tray.scad` | Parametric source (OpenSCAD). |
| `STL/berylline_left.stl` | Left hand (current/unmirrored layout). |
| `STL/berylline_right.stl` | Right hand (X-mirror of the left). |

## Key dimensions

All values verified against `berylline.kicad_pcb` (Edge.Cuts outline + footprint anchors).

- **PCB:** 97.643 × 80.750 mm, 3 mm corner fillet, 1.6 mm thick (assumed).
- **Wall thickness:** 2 mm.
- **Bottom plate:** 2 mm.
- **Total case height:** 4.6 mm (2.0 bottom + 1.6 PCB + 1.0 rim).
- **Fit tolerance:** 0.15 mm per side (snug press-fit — see notes).

### What's cut into the bottom plate

- **15 switches** — Kailh Choc V1, reversible footprint (centre stem, 2 stabilisers,
  3 electrical pins each).
- **MCU** — Pro Micro, two pin-row slots (12 pins/row @ 2.54 mm pitch).
- **Power header J1** — two-pin slot.
- **4 bumper feet** — ø8.3 mm through-holes (4 mm radius + 0.15 mm tolerance),
  positioned to maximise the support base while clearing every footprint by ≥1 mm.

## Requirements

- [OpenSCAD](https://openscad.org/) (developed against 2021.01).

## Generating the STLs

The source uses a `mirror_x` flag (default `false` = left hand). Override it per
export on the command line:

```sh
openscad -o STL/berylline_left.stl  -D mirror_x=false berylline_tray.scad
openscad -o STL/berylline_right.stl -D mirror_x=true  berylline_tray.scad
```

Resolution is driven by `$preview`: F5 previews render fast (`$fn=32`); F6 / CLI
export uses `$fn=128`. The right case is repositioned into the same XY footprint as
the left, so both sit at the same origin in the slicer.

## Design assumptions

- **Everything is mounted on top of the PCB** — only pin tails / solder joints sit
  below it, so the tray needs holes, not cavities. (No battery pocket: the board's
  battery pads are unpopulated.)
- **No diodes** — direct-pin wiring (no diode footprints exist on the board), so the
  underside is clean apart from pin tails.
- **PCB retention** is by friction + gravity only. There are no mounting screws and
  the walls do not overhang the PCB top edge.

## Before you print

This is untested — verify these by dry-fitting a test print first:

1. **USB clearance.** The Pro Micro's USB port faces the left wall. Top-mounting
   should raise it above the 4.6 mm wall, but the margin is only ~0.5 mm. If a plug
   fouls the wall, cut a relief notch in the left wall at the USB position.
2. **PCB seating.** The 0.15 mm/side fit is tight for FDM. If the board won't seat,
   increase `pcb_tol` to 0.2–0.25 mm and re-export.
3. **Pin length.** Bottom holes are through-holes, so untrimmed switch/MCU pins can
   poke past the bottom face. Trim them, or make sure the bumper feet stand taller
   than any protrusion.
4. **Mirror sanity.** Left and right are mirror images, so their bottom faces are
   opposite. Confirm your slicer doesn't auto-flip one of them.

## License

[MIT](LICENSE) © 2026 Jonny Irwin.

This covers the case design in this repository only. The Berylline PCB design
belongs to its [upstream authors](https://github.com/jcmkk3/trochilidae).
