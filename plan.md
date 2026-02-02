# Plan

## 1) Extract key constraints from spec
- Rimless back glass thickness = 4.0 mm.
- Lid bottom is ~4.0 mm below rim top edge.
- Rear opening depth to cover ~29.0 mm, but varies with lid placement.
- Part must clip on and block gap; no lid support needed.
- Printer: 0.6 mm nozzle, 0.32 mm layer height, PETG, min wall 1.2 mm, clearance 0.2–0.6 mm.
- Modeling: 2D profile in X–Y, extrude along +Z; origin (0,0) at rim inner back corner; +X into tank, -Y down.
- Functional: clip + block only; lid compatible; support-free preferred; no minkowski by default.
- Acceptance reminder: no straight-through opening > 6 mm (except end gaps); clip channel fits 4 mm glass with clip_clearance; lid fits without binding; renders without errors; no zero-thickness walls.

## 2) Decide modeling approach
- Create a reusable 2D cross-section in the X-Y plane.
- Extrude along Z by guard_len.
- Keep the "models/" file as a thin wrapper; put the profile and main module in
  lib/project/.

Approach confirmed:
- Approach: Single 2D profile in X–Y (per spec coordinate system);
  `linear_extrude(height = guard_len)` along +Z.
- Module location: lib/project/gap_guard.scad with gap_guard_profile_2d(...)
  and gap_guard(...).
- Wrapper: models/gap_guard.scad — parameters at top, use <../lib/project/...>,
  call to library module only.
- Origin: Profile origin (0,0) = rim inner back corner (top of glass at tank
  interior); +X into tank, -Y down.

## 3) Define profile strategy (2D)
Profile features:
- A C-clip / channel that captures the 4 mm glass:
  - channel width = glass_t + clip_clearance
  - walls thickness = wall_t
  - vertical engagement = clip_h
- An under-lid tongue extending into +X to cover the rear opening:
  - tongue_depth = gap_depth - tongue_margin
  - tongue placed below lid bottom:
    - lid_bottom_below_rim = lid_top_below_rim + lid_t
    - tongue top at y <= -(lid_bottom_below_rim + lid_clearance)
- An inner vertical curtain (blocking sheet) dropping into the tank:
  - thickness wall_t, drop inner_drop

Corner handling:
- Add simple chamfers/reliefs (chamfer parameter) to reduce stress and sharp
  corners, but avoid expensive operations.

## 4) Implement positive geometry
- Implement `module gap_guard_profile_2d(...)` returning a 2D polygon or
  composing rectangles with union().
- Implement `module gap_guard(...)` as:
  - linear_extrude(height = guard_len) gap_guard_profile_2d(...);

## 5) Add debug helpers
When debug=true:
- Show reference lines/markers for:
  - y = 0 (rim top)
  - y = -lid_bottom_below_rim (lid bottom nominal)
  - x = tongue_depth (nominal coverage)
- Highlight the clip channel region and tongue.

## 6) Validate with tests/render-matrix.md
Add cases:
- Default parameters.
- clip_clearance sweep: 0.2 / 0.4 / 0.6
- wall_t = 1.2 / 1.6 / 2.4
- gap_depth = 25 / 29 / 33 with tongue_margin fixed
- inner_drop = 15 / 25 / 40

## Assumptions
- The lid position is consistent enough that a tongue placed below the lid
  bottom (with lid_clearance) will not interfere.
- Shortening guard_len near heater cords/airline is acceptable instead of
  modeling specific notch cutouts.
- PETG provides sufficient flex for the clip with wall_t in the 1.6–2.0 mm
  range; clip_clearance may need tuning per printer.