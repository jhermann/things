// Chess board printed as 2x2 quadrants, joined by round fluted dowels.
//
// Each quadrant carries 4x4 fields. The quadrants meet along the two centre
// lines of the board; fluted round dowels (see parts/joining/dowel.scad) bridge
// the seams, sitting in horizontal holes in the seam faces. The quadrants are
// printed flat, so the holes are teardrop shaped to print without supports.
// A small V-groove runs along every field edge, so the seams end up hidden
// in the groove along the centre lines.
//
// The light fields and border are raised by `field_relief` above the dark base.
// With AMS, the dark fields are raised too; otherwise change filament at the
// top of the dark base for two colours.

include <BOSL2/std.scad>

/* [Board] */
// Edge length of a single field
field_size = 45; // [20:1:50]
// Thickness of the board at its border and light fields
board_thickness = 12; // [10:0.5:25]
// Width of the plain frame around the 8x8 fields
border_width = 10; // [0:1:30]
// Height of the field layer above the dark base (0 for no raised layer)
field_relief = 0.4; // [0:0.2:2]
// Raise dark fields too for a level, multicolour surface
with_ams = true;
// Width of the 45° chamfer on the outer top and bottom edges (0 to disable)
outer_chamfer = 1; // [0:0.5:5]

/* [Seam Grooves] */
// Width of the triangular groove (its depth is half of that, a 90° "V")
groove_width = 2; // [1:0.5:5]

/* [Dowels] */
// Diameter across the ribs of the fluted dowel
dowel_diameter = 6; // [4:0.5:10]
// Total length of a dowel; half of it goes into each quadrant
dowel_length = 24; // [16:2:40]
// Number of flutes around the dowel
dowel_flutes = 6; // [4:1:12]
// Depth of the flutes
dowel_flute_depth = 0.5; // [0.2:0.1:1]
// Width of the flutes
dowel_flute_width = 1; // [0.5:0.1:2]
// Dowels along each half of a seam (between board edge and centre)
dowels_per_half_seam = 2; // [1:1:4]
// Radial clearance of the dowel in its hole
dowel_tolerance = 0.15; // [0:0.05:0.5]

/* [Hidden] */
//$preview = true;
$fa = $preview ? 8 : 1;
$fs = $preview ? 1 : 0.1;

fields_per_half = 4;
half_board = fields_per_half * field_size;
quadrant_size = half_board + border_width;
groove_depth = groove_width / 2;
base_thickness = board_thickness - field_relief;
// Overshoot for cutters, so they fully cross their target
edge_pad = 0.5;
dowel_chamfer = 0.5;
// Air left at the bottom of each hole, so the dowel never bottoms out
dowel_end_gap = 0.5;
hole_radius = dowel_diameter / 2 + dowel_tolerance;
hole_length = dowel_length / 2 + dowel_end_gap;
// Hole axis height: the same wall remains below the hole and between the
// teardrop's tip and the groove apex above the seam
hole_height = (board_thickness - groove_depth + hole_radius * (1 - sqrt(2))) / 2;
dowel_spacing = dowel_diameter + 5;

dark_color = "saddlebrown";
light_color = "wheat";

// Distances of the dowels from the board centre along a half seam
function dowel_offsets() = [for (k = [0 : dowels_per_half_seam - 1])
                                (k + 0.5) * half_board / dowels_per_half_seam];
function side(q) = q == 0 ? -1 : 1;

// 2D outline of a dowel with evenly spaced flutes (from parts/joining/dowel.scad)
function make_dowel_poly(d, flute_count, flute_depth, flute_width, tolerance = 0) =
    let(
        r = (d / 2) + tolerance,
        base_circle = circle(r = r, $fn = 120)
    )
    [for (p = base_circle)
        let(
            angle = atan2(p.y, p.x),
            flute_spacing = 360 / flute_count,
            rel_angle = (angle + 180) % flute_spacing,
            half_fw_angle = (flute_width / (2 * PI * r)) * 360,
            in_flute = (rel_angle < half_fw_angle) || (rel_angle > flute_spacing - half_fw_angle),
            curr_r = in_flute ? r - flute_depth : r
        )
        [curr_r * cos(angle), curr_r * sin(angle)]
    ];


// Fluted round dowel, standing on the Z=0 plane
module dowel() {
    offset_sweep(
        make_dowel_poly(dowel_diameter, dowel_flutes, dowel_flute_depth, dowel_flute_width),
        height = dowel_length,
        bottom = os_chamfer(width = dowel_chamfer),
        top = os_chamfer(width = dowel_chamfer)
    );
}

// Teardrop hole along Y, centred on the seam, the tip pointing up
module dowel_hole() {
    teardrop(r = hole_radius, l = 2 * hole_length, anchor = CENTER);
}

// V-groove along X, centred on Y=0, with its apex `groove_depth` below the top face
module groove(length) {
    // 45° flanks, continued upwards by edge_pad
    half_top = groove_depth + edge_pad;
    up(board_thickness)
        rotate([90, 0, 90])
            linear_extrude(length, center = true)
                polygon([[-half_top, edge_pad], [half_top, edge_pad], [0, -groove_depth]]);
}

// All grooves belonging to one quadrant, along every field edge incl. the board outline
module quadrant_grooves(qx, qy) {
    for (i = [(qx == 0 ? -fields_per_half : 0) : (qx == 0 ? 0 : fields_per_half)])
        translate([i * field_size, 0, 0])
            zrot(90) groove(2 * half_board);
    for (j = [(qy == 0 ? -fields_per_half : 0) : (qy == 0 ? 0 : fields_per_half)])
        translate([0, j * field_size, 0])
            groove(2 * half_board);
}

// Dowel holes on the two seams touching this quadrant. The holes span both
// sides of the seam; the neighbouring quadrant is simply not part of the cut.
module quadrant_dowel_holes(qx, qy) {
    for (d = dowel_offsets()) {
        // Seam along Y (at X=0): hole axis along X
        translate([0, side(qy) * d, hole_height])
            zrot(90) dowel_hole();
        // Seam along X (at Y=0): hole axis along Y
        translate([side(qx) * d, 0, hole_height])
            dowel_hole();
    }
}

module outer_edge_chamfers(qx, qy) {
    if (outer_chamfer > 0) {
        top_profile = [
            [-edge_pad, board_thickness + edge_pad],
            [outer_chamfer, board_thickness + edge_pad],
            [outer_chamfer, board_thickness],
            [0, board_thickness - outer_chamfer],
            [-edge_pad, board_thickness - outer_chamfer]
        ];
        bottom_profile = [
            [-edge_pad, -edge_pad],
            [outer_chamfer, -edge_pad],
            [outer_chamfer, 0],
            [0, outer_chamfer],
            [-edge_pad, outer_chamfer]
        ];

        for (profile = [top_profile, bottom_profile]) {
            translate([side(qx) * quadrant_size, side(qy) * quadrant_size / 2, 0])
                rotate([90, 0, 0])
                    linear_extrude(quadrant_size + 2 * edge_pad, center = true)
                        polygon([for (p = profile) [-side(qx) * p.x, p.y]]);

            translate([side(qx) * quadrant_size / 2, side(qy) * quadrant_size, 0])
                rotate([90, 0, 90])
                    linear_extrude(quadrant_size + 2 * edge_pad, center = true)
                        polygon([for (p = profile) [-side(qy) * p.x, p.y]]);
        }
    }
}

module quadrant_box(qx, qy, height) {
    translate([side(qx) * quadrant_size / 2, side(qy) * quadrant_size / 2, 0])
        cuboid([quadrant_size, quadrant_size, height], anchor = BOTTOM);
}

// Fields of one colour, standing on the dark base layer
module raised_fields(qx, qy, parity) {
    overlap = 0.01;
    raise = field_relief + overlap;

    for (a = [0 : fields_per_half - 1], b = [0 : fields_per_half - 1]) {
        i = qx * fields_per_half + a;
        j = qy * fields_per_half + b;
        if ((i + j) % 2 == parity)
            translate([(i + 0.5) * field_size - half_board, (j + 0.5) * field_size - half_board,
                       base_thickness - overlap])
                cuboid([field_size, field_size, raise], anchor = BOTTOM);
    }
}

// Light fields and the border frame
module raised_surface(qx, qy) {
    overlap = 0.01;
    raise = field_relief + overlap;

    raised_fields(qx, qy, 1);

    translate([0, 0, base_thickness - overlap])
        difference() {
            quadrant_box(qx, qy, raise);
            cuboid([2 * half_board, 2 * half_board, raise + 2 * edge_pad], anchor = BOTTOM);
        }
}

// One quarter of the board, in board coordinates (centre of the board at the origin)
module quadrant(qx, qy) {
    difference() {
        union() {
            color(dark_color) quadrant_box(qx, qy, base_thickness);
            if (with_ams)
                color(dark_color) raised_fields(qx, qy, 0);
            color(light_color) raised_surface(qx, qy);
        }
        quadrant_grooves(qx, qy);
        quadrant_dowel_holes(qx, qy);
        outer_edge_chamfers(qx, qy);
    }
}

// Quadrant moved so that its centre is at the origin, flat on the print plate
module print_quadrant(qx, qy) {
    translate([-side(qx) * quadrant_size / 2, -side(qy) * quadrant_size / 2, 0])
        quadrant(qx, qy);
}

// Every dowel the board needs, standing upright in rows of four
module print_dowels() {
    count = 4 * dowels_per_half_seam;
    for (n = [0 : count - 1])
        translate([(n % 4) * dowel_spacing, floor(n / 4) * dowel_spacing, 0])
            dowel();
}


// --- MakerWorld multi-plate modules: each part flat on the print plane ---

module mw_plate_1() { print_quadrant(0, 0); }
module mw_plate_2() { print_quadrant(1, 0); }
module mw_plate_3() { print_quadrant(0, 1); }
module mw_plate_4() { print_quadrant(1, 1); }
module mw_plate_5() { print_dowels(); }


// --- Assembly (preview of the finished board) ---

module main_assembly() {
    for (qx = [0, 1], qy = [0, 1])
        right((2*qx-1)*20) back((2*qy-1)*20)
        quadrant(qx, qy);
    left(15) fwd(7)
        print_dowels();
}

if ($preview) main_assembly();
