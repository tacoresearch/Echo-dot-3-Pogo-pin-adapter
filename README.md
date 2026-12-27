# Echo-dot-3-Pogo-pin-adapter
3d printable pogo pin holder for 3rd gen Echo Dot (2019)
# 2x3 Pogo Pin Adapter

![Adapter render](render.jpg)

Parametric OpenSCAD model for a 2x3 pogo pin test/programming adapter with a side-mounted screw collar and top bridge to hold 0.66 mm pogo pins over the PCB `TM` pads and anchor into the adjacent screw hole.

## How We Built It

- Started from micrometer/caliper measurements of the rectangular cutout (~7.22 × 5.15 mm), 2×3 pad grid (1×1 mm pads, ~0.75 mm gaps), and adjacent ~5.15 mm screw hole.
- Aligned the rectangular block and screw collar with a top-mounted bridge, then shifted the collar diagonally using caliper span checks and straight-on photos.
- Added `block_z_offset` so the block sits low enough for the pins to reach the PCB, plus a through-shaft bore (2.11 mm + trim) and deep counterbore (7.5 mm) to sink the 3.57 mm screw head.
- Tuned the 2×3 pin bores for FDM printing (1.05 mm) and hand-reamed tight holes with a pin vise during dry-fit testing.
