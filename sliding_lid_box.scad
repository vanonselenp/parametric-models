// Customizable Sliding Lid Box
//
// Slide-over style: the lid is a flat plate with a U-shaped lip on its
// underside that wraps around the top of the box and drops into a rabbet
// cut around the outside of the box's top edge. Lid and box outer faces
// are flush when assembled. The lid slides in from the back along Y.

/* [Internal Cavity] */
internal_width  = 80;   // X — inside width (across slide)
internal_length = 120;  // Y — inside length (along slide direction)
internal_height = 36;   // Z — usable depth (floor top to lid underside)

/* [Walls and Lid] */
wall_thickness   = 3.4;  // main wall thickness (lower portion of box)
floor_thickness  = 2.0;
lid_thickness    = 2.0;  // top plate of the lid
lid_lip_height   = 6.0;  // how far the lid's lip drops into the box rabbet
lid_lip_thick    = 2.4;  // lip thickness = rabbet depth on box
clearance        = 0.2;  // sliding fit clearance (applied to lid)
outer_fillet     = 3.0;  // outer corner radius

/* [Optional Finger Pull] */
back_overhang    = 0;    // lid plate extends past lip at back by this much (mm)

/* [Output] */
part = "both"; // [box, lid, both]
gap  = 10;     // spacing between box and lid in preview

$fn = 64;

// ---------- Derived ----------
outer_w  = internal_width  + 2 * wall_thickness;
outer_l  = internal_length + 2 * wall_thickness;
box_h    = floor_thickness + internal_height;   // box outer height (lid plate rests on top)
rabbet_z = box_h - lid_lip_height;              // z at which the outer step begins

// Upper-rim wall thickness (what remains of the wall after the rabbet cut)
rim_thick = wall_thickness - lid_lip_thick;
echo(str("rim wall thickness above rabbet = ", rim_thick, " mm"));

// ---------- Helpers ----------
module rprism(w, l, h, r) {
    if (r > 0.001)
        hull() for (x = [r, w - r], y = [r, l - r])
            translate([x, y, 0]) cylinder(h = h, r = r);
    else
        cube([w, l, h]);
}

// Cavity with a quarter-round fillet at the floor edge.
// Built taller than needed so the top dome rounds outside the visible volume.
module cavity(w, l, h_visible, r) {
    if (r > 0)
        minkowski() {
            translate([r, r, r]) cube([w - 2 * r, l - 2 * r, h_visible]);
            sphere(r = r);
        }
    else
        cube([w, l, h_visible + 1]);
}

// ---------- Box ----------
module box() {
    difference() {
        union() {
            // Lower body — full outer footprint
            rprism(outer_w, outer_l, rabbet_z, outer_fillet);
            // Upper rim — outer face stepped in by lid_lip_thick on all four sides
            translate([lid_lip_thick, lid_lip_thick, rabbet_z])
                rprism(outer_w - 2 * lid_lip_thick,
                       outer_l - 2 * lid_lip_thick,
                       lid_lip_height,
                       max(0.1, outer_fillet - lid_lip_thick));
        }
        // Interior cavity (extends through the top so the rim is hollow inside)
        translate([wall_thickness, wall_thickness, floor_thickness])
            cavity(internal_width, internal_length, box_h, 2);
        // Back slot — remove the upper rim on the back side so the lid can slide in
        translate([-1, outer_l - lid_lip_thick - 0.01, rabbet_z - 0.01])
            cube([outer_w + 2, lid_lip_thick + 1, lid_lip_height + 1]);
    }
}

// ---------- Lid ----------
// Built right-side-up (plate on top, lip pointing down). For printing flat,
// rotate 180° about X in your slicer.
module lid() {
    lid_w = outer_w - 2 * clearance;   // narrower than box on both long sides
    lid_l = outer_l - clearance;       // shorter on the front; back is open
    cap_l = lid_l + back_overhang;
    plate_offset_x = clearance;
    plate_offset_y = 0;                // overhang and plate share the back edge

    union() {
        // Top plate
        translate([plate_offset_x, plate_offset_y, lid_lip_height])
            rprism(lid_w, cap_l, lid_thickness, outer_fillet);
        // U-shaped lip (3 walls — front, left, right; back is open)
        translate([plate_offset_x, clearance, 0])
            difference() {
                rprism(lid_w, lid_l, lid_lip_height, outer_fillet);
                // Hollow interior, kept open on the back (+y) side
                translate([lid_lip_thick, lid_lip_thick, -0.01])
                    rprism(lid_w  - 2 * lid_lip_thick,
                           lid_l  - lid_lip_thick + 1,
                           lid_lip_height + 1,
                           max(0.1, outer_fillet - lid_lip_thick));
            }
    }
}

// ---------- Output ----------
if (part == "box" || part == "both") box();
if (part == "lid" || part == "both") translate([outer_w + gap, 0, 0]) lid();
