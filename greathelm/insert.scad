// Storage insert for the A6 travel box (base half, interior 150 x 107).
// Layout, left to right:
//   two columns of model cells (one per player)
//   two dice wells (one per player) with a small bin under them
//   one big bin for tokens and scatter terrain
// Print upright, no supports.

/* [Box interior] */
box_x = 150;
box_y = 107;
clear = 0.5;      // per side
insert_h = 15;    // keep below the lip step in the base
corner_r = 3.5;   // box has 4mm internal corners

/* [Walls] */
wall = 1.6;       // outer wall
div = 1.2;        // dividers
floor_t = 1.2;

/* [Models] */
players = 2;
models_per_player = 6;
cell_w = 13;      // inner width of a model cell

/* [Dice] */
die = 12;
die_clear = 0.6;
dice_cols = 2;    // per player well
dice_rows = 5;    // 2 x 5 = 10 dice per player

/* [Scoops] */
scoop_r = 8;      // curved floor edge for dice and token bins

$fn = 64;

// ---------- derived ----------
ox = box_x - 2*clear;
oy = box_y - 2*clear;
iy = oy - 2*wall;
cell_h = (iy - (models_per_player - 1)*div) / models_per_player;

models_w = players*cell_w + (players - 1)*div;
pitch = die + die_clear;
well_w = dice_cols*pitch;
well_h = dice_rows*pitch;
dice_w = players*well_w + (players - 1)*div;
under_h = iy - well_h - div;
token_w = ox - 2*wall - models_w - div - dice_w - div;

x_models = wall;
x_dice = x_models + models_w + div;
x_tokens = x_dice + dice_w + div;

echo(str("Insert: ", ox, " x ", oy, " x ", insert_h));
echo(str("Model cells: ", cell_w, " x ", round(cell_h*10)/10));
echo(str("Dice wells: ", well_w, " x ", well_h, " (", dice_cols*dice_rows, " dice each)"));
echo(str("Bin under dice: ", dice_w, " x ", round(under_h*10)/10));
echo(str("Token bin: ", round(token_w*10)/10, " x ", iy));
assert(token_w > 20, "Not enough room left for the token bin");
assert(under_h > 0, "Dice wells too tall for the box");

// ---------- helpers ----------
module rbox(x, y, h, r) {
    linear_extrude(h) offset(r) translate([r, r]) square([x - 2*r, y - 2*r]);
}

// pocket cut from the top, floor at floor_t
module pocket(x, y, w, d) {
    translate([x, y, floor_t]) cube([w, d, insert_h]);
}

// concave fillet along the near (low y) wall of a bin
module scoop(x, y, w) {
    r = min(scoop_r, insert_h - floor_t);
    translate([x, y - 0.01, floor_t - 0.01]) difference() {
        cube([w, r, r]);
        translate([-1, r, r]) rotate([0, 90, 0]) cylinder(r = r, h = w + 2);
    }
}

// ---------- insert ----------
difference() {
    rbox(ox, oy, insert_h, corner_r);

    // model cells
    for (p = [0 : players - 1], m = [0 : models_per_player - 1])
        pocket(x_models + p*(cell_w + div), wall + m*(cell_h + div), cell_w, cell_h);

    // dice wells, top of the box
    for (p = [0 : players - 1])
        pocket(x_dice + p*(well_w + div), wall + under_h + div, well_w, well_h);

    // bin under the dice wells
    pocket(x_dice, wall, dice_w, under_h);

    // token and terrain bin
    pocket(x_tokens, wall, token_w, iy);
}

// scoops
for (p = [0 : players - 1])
    scoop(x_dice + p*(well_w + div), wall + under_h + div, well_w);
scoop(x_dice, wall, dice_w);
scoop(x_tokens, wall, token_w);
