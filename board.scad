/* ============================================================
   Parametric Board Game Board
   ------------------------------------------------------------
   Total footprint is fixed. Cell size is DERIVED from
   (board size - margins) / (cols, rows).
   ============================================================ */

/* [Board footprint] ---------------------------------------- */
board_x      = 160;    // total X (mm)
board_y      = 160;    // total Y (mm)
board_z      = 4;      // total Z, incl. ridges if used (mm)

/* [Grid] --------------------------------------------------- */
cols         = 5;      // cells along X
rows         = 5;      // cells along Y

/* [Margins] ------------------------------------------------ */
margin_x     = 8;      // border left/right (mm)
margin_y     = 8;      // border front/back (mm)

/* [Grid rendering] ----------------------------------------- */
// "groove" = engraved lines, "ridge" = raised lines,
// "pocket" = recessed cells, "none" = flat blank
grid_style   = "groove";
line_w       = 1.2;    // line width (mm)
line_h       = 0.6;    // groove/pocket depth, or ridge height (mm)
outline      = true;   // include the outer boundary of the play area

/* [Edges] -------------------------------------------------- */
top_chamfer    = 0.8;  // chamfer on top edge (mm, 0 = off)
bottom_chamfer = 0.0;  // keep 0 for best bed adhesion
corner_r       = 0.0;  // vertical corner radius (mm): 0 = pointy, up = rounded

/* [Quality] ------------------------------------------------ */
$fn = 48;
eps = 0.01;

/* ============================================================
   DERIVED
   ============================================================ */
play_x = board_x - 2 * margin_x;
play_y = board_y - 2 * margin_y;
cell_x = play_x / cols;
cell_y = play_y / rows;
x0     = margin_x;
y0     = margin_y;

// ridges sit on top of the slab, so the slab shrinks to keep total Z honest
slab_z = (grid_style == "ridge") ? board_z - line_h : board_z;

assert(play_x > 0 && play_y > 0, "Margins are larger than the board.");
assert(slab_z > 0, "board_z is too small for the ridge height.");
assert(corner_r >= 0 && corner_r <= min(board_x, board_y) / 2,
       "corner_r must be between 0 and half the shorter board side.");
echo(str("cell = ", cell_x, " x ", cell_y, " mm   play area = ",
         play_x, " x ", play_y, " mm   slab = ", slab_z, " mm"));

/* ============================================================
   MODULES
   ============================================================ */

// 2D rounded rectangle, outer dims sx x sy, corner radius r (r <= 0 => sharp).
module rrect(sx, sy, r) {
    if (r > 0)
        translate([r, r]) offset(r = r) square([sx - 2*r, sy - 2*r]);
    else
        square([sx, sy]);
}

// One thin horizontal cross-section, inset on all sides, with corner radius
// tracking the inset so the vertical rounded face stays consistent.
module slab_layer(sx, sy, inset, r, zpos, h) {
    translate([inset, inset, zpos])
        linear_extrude(h)
            rrect(sx - 2*inset, sy - 2*inset, max(r - inset, 0));
}

module chamfered_slab(sx, sy, sz, ct, cb, r = corner_r) {
    hull() {
        slab_layer(sx, sy, cb, r, 0, eps);                                   // bottom
        slab_layer(sx, sy, 0,  r, max(cb, eps),                              // waist
                   max(sz - ct - max(cb, eps), eps));
        slab_layer(sx, sy, ct, r, sz - eps, eps);                            // top
    }
}

// Solid representation of the grid lines, height h, sitting at z=0.
module grid_lines(h) {
    over = outline ? line_w / 2 : 0;   // overshoot so junctions stay square
    // lines running along Y (dividing X)
    for (i = [0 : cols])
        if (outline || (i > 0 && i < cols))
            translate([x0 + i*cell_x - line_w/2, y0 - over, 0])
                cube([line_w, play_y + 2*over, h]);
    // lines running along X (dividing Y)
    for (j = [0 : rows])
        if (outline || (j > 0 && j < rows))
            translate([x0 - over, y0 + j*cell_y - line_w/2, 0])
                cube([play_x + 2*over, line_w, h]);
}

// Recessed cell pockets: the grid "lines" are the leftover original surface.
module cell_pockets(h) {
    for (i = [0 : cols - 1], j = [0 : rows - 1])
        translate([x0 + i*cell_x + line_w/2,
                   y0 + j*cell_y + line_w/2, 0])
            cube([cell_x - line_w, cell_y - line_w, h]);
}

/* ============================================================
   ASSEMBLY
   ============================================================ */

module board() {
    if (grid_style == "ridge") {
        union() {
            chamfered_slab(board_x, board_y, slab_z, top_chamfer, bottom_chamfer);
            translate([0, 0, slab_z - eps]) grid_lines(line_h + eps);
        }
    } else if (grid_style == "groove") {
        difference() {
            chamfered_slab(board_x, board_y, slab_z, top_chamfer, bottom_chamfer);
            translate([0, 0, slab_z - line_h]) grid_lines(line_h + eps);
        }
    } else if (grid_style == "pocket") {
        difference() {
            chamfered_slab(board_x, board_y, slab_z, top_chamfer, bottom_chamfer);
            translate([0, 0, slab_z - line_h]) cell_pockets(line_h + eps);
        }
    } else {
        chamfered_slab(board_x, board_y, slab_z, top_chamfer, bottom_chamfer);
    }
}

board();
