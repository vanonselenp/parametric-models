// Customizable Sliding Lid Box
// Set internal cavity dimensions; the rest is derived.

/* [Internal Cavity] */
internal_width  = 82;   // X — inside width (across the slide)
internal_length = 122;  // Y — inside length (lid slides along Y)
internal_height = 34;   // Z — usable depth from inside floor to underside of lid

/* [Construction] */
wall_thickness   = 2.4;
floor_thickness  = 2.0;
lid_thickness    = 2.0;
top_lip          = 4.0;   // wall remaining above the groove (cosmetic rim)
groove_depth     = 1.2;   // how far the groove cuts into the inner walls
clearance        = 0.2;   // sliding fit clearance
outer_fillet     = 2.0;   // outside corner radius (0 to disable)
inner_floor_fillet = 2.0; // inside bottom edge fillet (0 to disable)

/* [Lid Pull] */
pull_height = 6.0;        // height of finger pull above lid plate
pull_width  = 2.4;        // thickness (along Y) of finger pull

/* [Output] */
part = "both"; // [box, lid, both]
lid_gap = 8;   // spacing between box and lid in "both" view

$fn = 64;

// ---------- Derived ----------
outer_w = internal_width  + 2 * wall_thickness;
outer_l = internal_length + 2 * wall_thickness;
outer_h = floor_thickness + internal_height + lid_thickness + clearance + top_lip;

groove_z0 = floor_thickness + internal_height;            // bottom of groove
groove_z1 = groove_z0 + lid_thickness + clearance;        // top of groove (top of lid travel)

lid_w = internal_width  + 2 * (groove_depth - clearance); // spans groove-to-groove
lid_l = internal_length + wall_thickness - clearance;     // front-inside to back-outside

// ---------- Modules ----------
module rounded_box(size, r) {
    if (r > 0) {
        hull() for (x = [r, size[0] - r], y = [r, size[1] - r])
            translate([x, y, 0]) cylinder(h = size[2], r = r);
    } else {
        cube(size);
    }
}

// Interior cavity with optionally rounded floor edges.
// Built taller than h_visible so the minkowski sphere rounding at the top
// is cut away outside the box, leaving a clean open top.
module cavity(w, l, h_visible, r) {
    if (r > 0) {
        minkowski() {
            translate([r, r, r])
                cube([w - 2 * r, l - 2 * r, h_visible]);
            sphere(r = r);
        }
    } else {
        cube([w, l, h_visible + r + 0.01]);
    }
}

module box() {
    difference() {
        rounded_box([outer_w, outer_l, outer_h], outer_fillet);

        // Main interior cavity (extends above the top of the box so the groove
        // and the open lid slot sit inside it cleanly).
        translate([wall_thickness, wall_thickness, floor_thickness])
            cavity(internal_width, internal_length, outer_h, inner_floor_fillet);

        // Side grooves (left + right inner walls)
        translate([wall_thickness - groove_depth, wall_thickness, groove_z0])
            cube([groove_depth + 0.01, internal_length, lid_thickness + clearance]);
        translate([wall_thickness + internal_width - 0.01, wall_thickness, groove_z0])
            cube([groove_depth + 0.01, internal_length, lid_thickness + clearance]);

        // Front groove (closed end of the slide)
        translate([wall_thickness - groove_depth, wall_thickness - groove_depth, groove_z0])
            cube([internal_width + 2 * groove_depth, groove_depth + 0.01,
                  lid_thickness + clearance]);

        // Back slot — open above the groove ledge so the lid can slide in
        translate([wall_thickness - groove_depth,
                   wall_thickness + internal_length - 0.01,
                   groove_z0])
            cube([internal_width + 2 * groove_depth,
                  wall_thickness + groove_depth + 0.02,
                  outer_h]);
    }
}

module lid() {
    // Center the lid in X so the pull lines up at one short end
    translate([(internal_width - lid_w) / 2 + wall_thickness, 0, 0]) {
        // Plate
        cube([lid_w, lid_l, lid_thickness]);
        // Pull tab on the open (back) end
        translate([0, lid_l - pull_width, 0])
            cube([lid_w, pull_width, lid_thickness + pull_height]);
    }
}

// ---------- Output ----------
if (part == "box"  || part == "both") box();
if (part == "lid"  || part == "both")
    translate([outer_w + lid_gap, 0, 0]) lid();
