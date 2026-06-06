// Berylline keyboard tray case
//
// PCB and component positions verified against berylline.kicad_pcb
// (Edge.Cuts outline + footprint anchors).
//
// Overview:
//   - PCB: 97.643 x 80.750 mm, 3 mm corner fillet, Kailh Choc V1 (reverse footprint)
//   - MCU: Pro Micro (33 x 18 mm) near the bottom-left corner
//
// Assembly:
//   - PCB drops into the tray from above
//   - Switch legs and MCU/header through-hole pins protrude through bottom cutouts
//   - USB cable exits from the top (port clears the low case walls)
//   - Silicone bumper feet seat in through-holes in the bottom plate
//     (through, not recessed, to keep overall height to a minimum)
//
// All XY coordinates use the PCB bottom-left corner as the origin (Y up).
// Conversion from the KiCad file: local_x = kicad_x − 170.0555,
//                                 local_y = 204.875 − kicad_y.

// ===========================================================================
// Parameters
// ===========================================================================

// -- Build resolution --------------------------------------------------------
// Low facet count for fast F5 previews, high for the final F6 render/export.
$fn = $preview ? 32 : 128;
cut = 1;                  // over-cut past each surface for clean booleans (mm)

// -- Case shell --------------------------------------------------------------
wall_t        = 2;        // wall thickness
bottom_t      = 2;        // bottom plate thickness
pcb_tol       = 0.15;     // clearance per side between PCB edge and case wall
top_lip       = 1.0;      // wall height above the PCB top face

// -- PCB (verified from Edge.Cuts) -------------------------------------------
pcb_w         = 97.643;   // width  (X) — Edge.Cuts span 170.0555..267.6985
pcb_h         = 80.750;   // height (Y) — Edge.Cuts span 124.125..204.875
pcb_fillet    = 3;        // outline corner fillet radius
pcb_thickness = 1.6;      // standard PCB thickness

case_h = bottom_t + pcb_thickness + top_lip;   // total case height (4.6 mm)

// -- Choc V1 switch hole pattern (per switch, ergogen Y-up frame) -------------
// Radii are the modelled clearance holes; diameters noted for reference.
sw_stem_r  = 2.0;         // ø4.0  centre stem
sw_stab_r  = 1.0;         // ø2.0  stabiliser pegs, at (±sw_stab_dx, 0)
sw_stab_dx = 5.5;
sw_pin_r   = 1.75;        // ø3.5  electrical pins (3 holes, reverse footprint)
sw_back_dy = 5.9;         //       back pin at (0, +sw_back_dy)
sw_side_dx = 5.0;         //       side pins at (±sw_side_dx, +sw_side_dy)
sw_side_dy = 3.8;

// -- MCU (Pro Micro) pin field (verified from KiCad pads) ---------------------
// Two pin rows, symmetric about the footprint anchor; 12 pins/row @ 2.54 pitch.
mcu_cx         = 17.825;   // anchor X (centre of pin field)
mcu_cy         = 11.875;   // anchor Y
mcu_pin_half_x = 13.97;    // half-span to the outermost pin centre
mcu_pin_row_y  = 7.62;     // row offset from the anchor in Y
mcu_pin_r      = 1.5;      // ø3.0 clearance radius

// -- Power switch header J1 (HeaderJumperSimple, silk "Power") ----------------
// Two thru-hole pins, 2.54 mm pitch along Y (footprint rotated 90°).
pwr_cx         = 36.264;   // header centre X (KiCad 206.31962 − 170.0555)
pwr_cy         = 6.125;    // header centre Y (pins at local y 4.855 / 7.395)
pwr_pin_half_y = 1.27;     // half-pitch to each pin centre
pwr_pin_r      = 1.5;      // ø3.0 clearance radius

// -- Silicone bumper feet (through-holes in the bottom plate) -----------------
foot_r = 4 + pcb_tol;      // 4 mm radius + tolerance; cut through to minimise height

// ===========================================================================
// Geometry data
// ===========================================================================

// Switch centres [x, y, rotation°], verified from PG1350Reversible anchors.
// Rotations 188/183 ≡ KiCad −172/−177; matrix columns at 180, thumbs at 0.
sw_data = [
    //  x        y       rot
    [11.141,  36.115, 188],   // pinky_home
    [ 8.705,  53.444, 188],   // pinky_top
    [30.272,  32.913, 183],   // ring_bottom
    [29.356,  50.389, 183],   // ring_home
    [28.441,  67.865, 183],   // ring_top
    [48.518,  38.250, 180],   // middle_bottom
    [48.518,  55.750, 180],   // middle_home
    [48.518,  73.250, 180],   // middle_top
    [67.018,  33.875, 180],   // index_bottom
    [67.018,  51.375, 180],   // index_home
    [67.018,  68.875, 180],   // index_top
    [85.518,  42.625, 180],   // inner_home
    [85.518,  60.125, 180],   // inner_top
    [71.643,  11.875,   0],   // thumb_tucky
    [90.143,   7.500,   0],   // thumb_reachy
];

// Bumper foot centres [x, y].
// Positions chosen to maximise the support-polygon area (≈+14% vs centred)
// while clearing every switch/MCU/header footprint by ≥1 mm and keeping the
// hole ≥1 mm off the walls. The thumb foot is at its limit (front edge + reachy
// stabiliser); the bottom-left foot is at the board edge, between the MCU rows.
foot_pos = [
    //  x        y
    [  5.500, 75.500],   // top-left corner
    [ 92.000, 75.500],   // top-right corner
    [ 78.500,  5.250],   // bottom, between the thumbs (≥1.25 mm to wall & footprints)
    [  5.500, 11.875],   // bottom-left, board edge, equidistant between the Pro Micro rows (y = mcu_cy)
];

// ===========================================================================
// Modules
// ===========================================================================

// Rounded rectangle in the XY plane, lower-left corner at the origin.
module rounded_rect(w, h, r) {
    hull()
        for (x = [r, w - r], y = [r, h - r])
            translate([x, y]) circle(r = r);
}

// Stadium-shaped clearance slot between two 2D points p1 and p2,
// cut cleanly through a plate of thickness `h` (origin at the plate bottom).
module pin_slot(p1, p2, r, h) {
    translate([0, 0, -cut])
        linear_extrude(h + 2 * cut)
            hull() {
                translate(p1) circle(r = r);
                translate(p2) circle(r = r);
            }
}

// Choc V1 clearance holes for one switch, centred at the origin,
// cut cleanly through a plate of thickness `h`.
module choc_v1_holes(h) {
    d = h + 2 * cut;
    translate([0, 0, -cut]) {
        cylinder(r = sw_stem_r, h = d);                            // centre stem
        for (x = [-sw_stab_dx, sw_stab_dx])                        // stabiliser pegs
            translate([x, 0]) cylinder(r = sw_stab_r, h = d);
        translate([0, sw_back_dy]) cylinder(r = sw_pin_r, h = d);  // back pin
        for (x = [-sw_side_dx, sw_side_dx])                        // side pins
            translate([x, sw_side_dy]) cylinder(r = sw_pin_r, h = d);
    }
}

// ===========================================================================
// Tray case
// ===========================================================================

module tray_case() {
    difference() {
        // Outer solid.
        linear_extrude(case_h)
            translate([-wall_t, -wall_t])
                rounded_rect(pcb_w + 2 * wall_t,
                             pcb_h + 2 * wall_t,
                             pcb_fillet + wall_t);

        // Inner PCB pocket, above the bottom plate.
        translate([0, 0, bottom_t])
            linear_extrude(case_h)
                translate([-pcb_tol, -pcb_tol])
                    rounded_rect(pcb_w + 2 * pcb_tol,
                                 pcb_h + 2 * pcb_tol,
                                 pcb_fillet);

        // Per-switch Choc V1 holes through the bottom plate.
        for (s = sw_data)
            translate([s[0], s[1], 0])
                rotate([0, 0, s[2]])
                    choc_v1_holes(bottom_t);

        // MCU (Pro Micro) pin slots — one per row.
        for (row_y = [mcu_cy - mcu_pin_row_y, mcu_cy + mcu_pin_row_y])
            translate([mcu_cx, row_y, 0])
                pin_slot([-mcu_pin_half_x, 0], [mcu_pin_half_x, 0],
                         mcu_pin_r, bottom_t);

        // Power switch header J1 pin slot.
        translate([pwr_cx, pwr_cy, 0])
            pin_slot([0, -pwr_pin_half_y], [0, pwr_pin_half_y],
                     pwr_pin_r, bottom_t);

        // Silicone bumper feet — through-holes in the bottom plate.
        for (f = foot_pos)
            translate([f[0], f[1], -cut])
                cylinder(r = foot_r, h = bottom_t + 2 * cut);
    }
}

// Set true to produce the mirror-image (other hand), kept in the same footprint.
// Override per export on the CLI, e.g.  openscad -D mirror_x=true ...
mirror_x = false;

if (mirror_x)
    translate([pcb_w, 0, 0]) mirror([1, 0, 0]) tray_case();
else
    tray_case();
