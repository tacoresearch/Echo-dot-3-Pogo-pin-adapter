// ==========================================
// 2x3 Pogo Pin Adapter - Flared Over-Bridge + Pin Pocket
// Units: millimeters
// ==========================================

// --- Housing / Cutout Measurements ---
cutout_w         = 7.22;   // Rectangular opening width (X)
cutout_h         = 5.15;   // Rectangular opening height (Y)
cutout_r         = 0.80;   // Corner radius
fit_clearance    = 0.25;   // Slip/press-fit allowance on block

// --- Heights (Flush Bottoms at Z = 0) ---
collar_height    = 9.00;   // Collar height (keeps counterbore floor intact)
collar_z0        = 0.00;   // Flush with bed
block_height     = 7.80;   // Pogo block height (set to collar_height to match tops)
block_z0         = 0.00;   // Flush with bed so block & collar share bottom Z
top_z            = max(collar_height, block_height);

bridge_base_z    = 8.40;   // Desired web bottom (automatically clamped to block_top_z)
bridge_top_z     = 10.60;  // Peak arch height (set <= top_z for a flat crown)
bridge_flare_pad = 0.00;   // Extra XY margin on the 2D hull web (0 = tangent to edges)
bridge_span_trim = 0.00;   // Pulls the arch slightly inward from outer pin/bore rims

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

// --- Top Pocket for Soldered Pin Tails / Travel ---
use_pin_pocket     = true;
pin_pocket_depth   = 2.20;   // Kept for reference / toggle guard
pocket_into_block  = 1.20;   // Extra recess below block_top_z (0 = flush with block top)
pin_pocket_pad_x   = 0.35;   // Extra margin around 2x3 grid in X
pin_pocket_pad_y   = 0.35;   // Extra margin around 2x3 grid in Y
pin_pocket_r       = 0.60;   // Corner radius of pocket
pin_pocket_per_pin = false;  // true = 6 separate counterbores; false = 1 shared pocket
pin_counterbore_d  = 1.55;   // Used only if pin_pocket_per_pin = true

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
head_bore_depth  = 7.5;    // Measured from collar top

$fn = 64;

module rounded_rect_2d(w, h, r) {
    rr = min(r, min(w, h) / 2 - 0.01);
    offset(r = rr)
        square([max(0.1, w - 2*rr), max(0.1, h - 2*rr)], center = true);
}

module pogo_adapter_complete() {
    body_w       = cutout_w - fit_clearance;
    body_h       = cutout_h - fit_clearance;
    collar_r     = collar_od / 2;

    base_dist    = norm([base_collar_x, base_collar_y]);
    dir_x        = (base_dist > 0) ? base_collar_x / base_dist : -1;
    dir_y        = (base_dist > 0) ? base_collar_y / base_dist : 0;
    collar_x     = base_collar_x + dir_x * collar_push_out + collar_x_trim;
    collar_y     = base_collar_y + dir_y * collar_push_out + collar_y_trim;

    block_top_z  = block_z0 + block_height;
    collar_top_z = collar_z0 + collar_height;
    crown_top_z  = max(top_z, bridge_top_z);

    // Keep web seated on the shorter block so there is no floating gap
    web_z0       = min(bridge_base_z, block_top_z);
    web_h        = max(0.05, top_z - web_z0);

    // Single pocket cutting cleanly from crown_top_z down into the pogo block
    pocket_floor_z = block_top_z - pocket_into_block;
    pocket_cut_h   = max(0.1, (crown_top_z + 1.0) - pocket_floor_z);

    difference() {
        union() {
            // Main rectangular pogo block (extrudes upward from block_z0)
            translate([0, 0, block_z0])
                linear_extrude(height = block_height)
                    rounded_rect_2d(body_w, body_h, cutout_r);

            // Screw collar aligned in Z (extrudes upward from collar_z0)
            translate([collar_x, collar_y, collar_z0])
                cylinder(h = collar_height, r = collar_r);

            // Flared web spanning between outer edges
            translate([0, 0, web_z0])
                linear_extrude(height = web_h)
                    hull() {
                        offset(r = bridge_flare_pad)
                            rounded_rect_2d(body_w, body_h, cutout_r);
                        translate([collar_x, collar_y])
                            circle(r = collar_r + bridge_flare_pad);
                    }

            // Optional arched cap rising above top_z
            if (bridge_top_z > top_z) {
                hull() {
                    translate([0, 0, top_z - 0.05])
                        linear_extrude(height = 0.05)
                            hull() {
                                rounded_rect_2d(body_w, body_h, cutout_r);
                                translate([collar_x, collar_y])
                                    circle(r = collar_r);
                            }
                    translate([0, 0, bridge_top_z - 0.05])
                        linear_extrude(height = 0.05)
                            hull() {
                                offset(r = -bridge_span_trim)
                                    rounded_rect_2d(body_w, body_h, cutout_r);
                                translate([collar_x, collar_y])
                                    circle(r = max(0.5, collar_r - bridge_span_trim));
                            }
                }
            }
        }

        // 2x3 through-bores for pogo pins
        for (ix = [0 : cols - 1]) {
            for (iy = [0 : rows - 1]) {
                x = (ix - (cols - 1) / 2) * pitch_x + array_offset_x;
                y = (iy - (rows - 1) / 2) * pitch_y + array_offset_y;
                translate([x, y, block_z0 - 1])
                    cylinder(h = crown_top_z - block_z0 + 2, d = pin_hole_d + pin_hole_trim);
            }
        }

        // Recessed pocket over the 2x3 pin array
        if (use_pin_pocket && pin_pocket_depth > 0) {
            if (pin_pocket_per_pin) {
                for (ix = [0 : cols - 1]) {
                    for (iy = [0 : rows - 1]) {
                        x = (ix - (cols - 1) / 2) * pitch_x + array_offset_x;
                        y = (iy - (rows - 1) / 2) * pitch_y + array_offset_y;
                        translate([x, y, pocket_floor_z])
                            cylinder(h = pocket_cut_h, d = pin_counterbore_d);
                    }
                }
            } else {
                pocket_w = (cols - 1) * pitch_x + pin_hole_d + pin_pocket_pad_x * 2;
                pocket_h = (rows - 1) * pitch_y + pin_hole_d + pin_pocket_pad_y * 2;
                translate([array_offset_x, array_offset_y, pocket_floor_z])
                    linear_extrude(height = pocket_cut_h)
                        rounded_rect_2d(pocket_w, pocket_h, pin_pocket_r);
            }
        }

        // Full pass-through hole so screw exits the bottom of the collar
        translate([collar_x, collar_y, collar_z0 - 2])
            cylinder(h = collar_height + 4, d = screw_bore_final);

        // Recessed pocket for the 3.57 mm screw head
        if (use_counterbore && head_bore_depth > 0) {
            translate([collar_x, collar_y, collar_top_z - head_bore_depth])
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
