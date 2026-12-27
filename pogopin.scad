// ==========================================
// 2x3 Pogo Pin Adapter - Complete Combined Script
// Units: millimeters
// ==========================================

// --- Housing / Cutout Measurements ---
cutout_w         = 7.22;   // Rectangular opening width (X)
cutout_h         = 5.15;   // Rectangular opening height (Y)
cutout_r         = 0.80;   // Corner radius
fit_clearance    = 0.25;   // Slip/press-fit allowance on block

// --- Shared Vertical Height & Top Bridge ---
part_height      = 9.00;   // Height of block & collar
bridge_w         = 3.00;   // Bridge width along Y
bridge_h         = 2.00;   // Bridge thickness at top (Z)
bridge_overlap   = 1.20;   // Overlap into block & collar

// --- Pogo Pin Array (2 rows x 3 cols) ---
cols             = 3;
rows             = 2;
pad_size         = 1.00;   // Reference only
pad_gap          = 0.75;   // Edge-to-edge gap
pitch_x          = pad_size + pad_gap; // 1.75 mm
pitch_y          = pad_size + pad_gap; // 1.75 mm
pin_hole_d       = 1.05;   // ~0.66 mm pin + FDM bore allowance
pin_hole_trim    = 0.00;   // Step by +/- 0.05 mm after a test fit
array_offset_x   = 0.00;   // Shift 6-pin array inside block if needed
array_offset_y   = 0.00;

// --- Pin Preview (set false before STL export) ---
show_pins        = false;
pin_od           = 0.66;
pin_len_vis      = 16.0;
pin_z_offset     = -3.5;

// --- Screw Collar (hard-capped to ~5.15 mm hole + inward tune) ---
max_collar_od    = 5.15;   // Hard ceiling so it fits the screw hole
collar_clear     = 0.25;   // Fit clearance inside the hole
collar_od        = max_collar_od - collar_clear;

base_collar_x    = -4.60;
base_collar_y    = -5.70;
collar_push_out  = 1.10;   // Pulled in from 1.80; step by ~0.25 mm if needed
collar_x_trim    = 0.00;   // Fine X nudge (+ closer/right, - further/left)
collar_y_trim    = 0.00;   // Fine Y nudge (+ up, - down)

// --- Screw Fit (measured: 2.11 mm shaft, 3.57 mm head) ---
screw_shaft_d    = 2.11;
screw_shaft_trim = 0.20;   // + if threads bind, - if too loose
screw_bore_final = screw_shaft_d + screw_shaft_trim;

screw_head_d     = 3.57;
head_clear       = 0.38;   // ~3.95 mm recess for slip fit
use_counterbore  = true;   // Set false if slicer breaks thin walls at 0.20 mm
head_bore_d      = screw_head_d + head_clear;
head_bore_depth  = 7.5;   // Increase to sink the screw head lower

$fn = 64;

module rounded_rect_2d(w, h, r) {
    rr = min(r, min(w, h) / 2 - 0.01);
    offset(r = rr)
        square([max(0.1, w - 2*rr), max(0.1, h - 2*rr)], center = true);
}

module pogo_adapter_complete() {
    body_w     = cutout_w - fit_clearance;
    body_h     = cutout_h - fit_clearance;
    collar_r   = collar_od / 2;

    base_dist  = norm([base_collar_x, base_collar_y]);
    dir_x      = (base_dist > 0) ? base_collar_x / base_dist : -1;
    dir_y      = (base_dist > 0) ? base_collar_y / base_dist : 0;
    collar_x   = base_collar_x + dir_x * collar_push_out + collar_x_trim;
    collar_y   = base_collar_y + dir_y * collar_push_out + collar_y_trim;

    bridge_z   = part_height - bridge_h;
    bridge_len = norm([collar_x, collar_y]) + bridge_overlap * 2;
    bridge_ang = atan2(collar_y, collar_x);

    difference() {
        union() {
            // Main rectangular pogo block
            linear_extrude(height = part_height)
                rounded_rect_2d(body_w, body_h, cutout_r);

            // Capped screw collar aligned in Z
            translate([collar_x, collar_y, 0])
                cylinder(h = part_height, r = collar_r);

            // Top-mounted connecting tab
            rotate([0, 0, bridge_ang])
                translate([-bridge_overlap, -bridge_w / 2, bridge_z])
                    cube([bridge_len, bridge_w, bridge_h], center = false);
        }

        // 2x3 through-bores for pogo pins
        for (ix = [0 : cols - 1]) {
            for (iy = [0 : rows - 1]) {
                x = (ix - (cols - 1) / 2) * pitch_x + array_offset_x;
                y = (iy - (rows - 1) / 2) * pitch_y + array_offset_y;
                translate([x, y, -1])
                    cylinder(h = part_height + 2, d = pin_hole_d + pin_hole_trim);
            }
        }

        // Full pass-through hole so screw exits the bottom
        translate([collar_x, collar_y, -2])
            cylinder(h = part_height + 4, d = screw_bore_final);

        // Recessed pocket for the 3.57 mm screw head
        if (use_counterbore && head_bore_depth > 0) {
            translate([collar_x, collar_y, part_height - head_bore_depth])
                cylinder(h = head_bore_depth + 2, d = head_bore_d);
        }
    }

    if (show_pins) {
        %for (ix = [0 : cols - 1]) {
            for (iy = [0 : rows - 1]) {
                x = (ix - (cols - 1) / 2) * pitch_x + array_offset_x;
                y = (iy - (rows - 1) / 2) * pitch_y + array_offset_y;
                color("gold")
                    translate([x, y, pin_z_offset])
                        cylinder(h = pin_len_vis, d = pin_od);
            }
        }
    }
}

pogo_adapter_complete();
