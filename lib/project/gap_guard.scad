// lib/project/gap_guard.scad
// Gap guard profile and 3D module for rimless aquarium rear gap.
// Origin (0,0): top edge of tank glass at inner back corner; +X into tank, -Y down.
// Profile is X-Y; extrusion is along +Z.

// ---------- Module: 2D profile (no guard_len) ----------
module gap_guard_profile_2d(
  gap_depth,
  tongue_margin,
  wall_t,
  glass_t,
  clip_clearance,
  clip_h,
  lid_t,
  lid_top_below_rim,
  lid_clearance,
  inner_drop,
  chamfer = 0
) {
  // Derived
  channel_width = glass_t + clip_clearance;
  tongue_depth_val = gap_depth - tongue_margin;
  lid_bottom_below_rim = lid_top_below_rim + lid_t;
  tongue_top = -(lid_bottom_below_rim + lid_clearance);
  tongue_bottom = tongue_top - wall_t;

  union() {
    // C-clip: back wall (glass side)
    translate([-(channel_width + wall_t), -clip_h])
      square([wall_t, clip_h]);

    // C-clip: front wall (tank side)
    translate([0, -clip_h])
      square([wall_t, clip_h]);

    // C-clip: top bar closing the C
    translate([-(channel_width + wall_t), -wall_t])
      square([channel_width + 2 * wall_t, wall_t]);

    // Under-lid tongue
    translate([wall_t, tongue_top - wall_t])
      square([tongue_depth_val, wall_t]);

    // Inner curtain (vertical sheet dropping into tank)
    translate([wall_t + tongue_depth_val - wall_t, tongue_bottom - inner_drop])
      square([wall_t, inner_drop]);
  }
}

// ---------- Module: 3D guard (linear_extrude along Z) ----------
module gap_guard(
  guard_len,
  gap_depth,
  tongue_margin,
  wall_t,
  glass_t,
  clip_clearance,
  clip_h,
  lid_t,
  lid_top_below_rim,
  lid_clearance,
  inner_drop,
  chamfer = 0,
  debug = false
) {
  // Derived (used for debug reference planes and highlights)
  channel_width = glass_t + clip_clearance;
  tongue_depth_val = gap_depth - tongue_margin;
  lid_bottom_below_rim = lid_top_below_rim + lid_t;
  tongue_top = -(lid_bottom_below_rim + lid_clearance);
  tongue_bottom = tongue_top - wall_t;

  linear_extrude(height = guard_len)
    gap_guard_profile_2d(
      gap_depth = gap_depth,
      tongue_margin = tongue_margin,
      wall_t = wall_t,
      glass_t = glass_t,
      clip_clearance = clip_clearance,
      clip_h = clip_h,
      lid_t = lid_t,
      lid_top_below_rim = lid_top_below_rim,
      lid_clearance = lid_clearance,
      inner_drop = inner_drop,
      chamfer = chamfer
    );

  if (debug) {
    x_min = -(channel_width + wall_t);
    x_span = (wall_t + tongue_depth_val) - x_min;
    // Reference plane: y = 0 (rim top)
    translate([x_min, -0.1, 0]) cube([x_span, 0.2, guard_len]);
    // Reference plane: y = -lid_bottom_below_rim (lid bottom nominal)
    translate([x_min, -lid_bottom_below_rim - 0.1, 0]) cube([x_span, 0.2, guard_len]);
    // Reference plane: x = wall_t + tongue_depth_val (nominal coverage)
    y_plane_min = tongue_bottom - inner_drop;
    y_plane_span = 0 - y_plane_min;
    translate([wall_t + tongue_depth_val - 0.1, y_plane_min, 0])
      cube([0.2, y_plane_span, guard_len]);

    // Highlight clip channel (back wall, top bar, front wall)
    # linear_extrude(height = guard_len) union() {
      translate([-(channel_width + wall_t), -clip_h]) square([wall_t, clip_h]);
      translate([0, -clip_h]) square([wall_t, clip_h]);
      translate([-(channel_width + wall_t), -wall_t])
        square([channel_width + 2 * wall_t, wall_t]);
    }
    // Highlight tongue
    # linear_extrude(height = guard_len)
      translate([wall_t, tongue_top - wall_t]) square([tongue_depth_val, wall_t]);
  }
}
