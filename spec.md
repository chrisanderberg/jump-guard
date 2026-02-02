# Spec (OpenSCAD)

## Project
- Name: rimless-betta-gap-guard
- Owner: TBD
- Date: 2026-02-01

## Goal
Design a 3D-printable rear gap guard for a rimless aquarium. The part covers the
open gap between the lid and the back side of the tank so a betta fish cannot
jump out.

The part does NOT need to support the lid. It only needs to:
- block the opening (no large straight-through gap), and
- stay retained on the back glass during normal use.

The core of the design is a 2D cross-section (in the X-Y plane) that is
extruded along Z to a chosen length.

## Units
- All dimensions are in millimeters (mm).

## Known measured dimensions (from user)
- Back glass thickness: 4.0 mm
- Lid thickness: 3.0 mm
- Lid top surface sits ~1.0 mm below the top edge of the tank glass.
  - Therefore lid bottom surface sits ~4.0 mm below the top edge of the tank.
- Rear gap depth (front-to-back opening): ~29.0 mm (varies with lid placement)

## Printer assumptions
- Nozzle: 0.6 mm
- Layer height: 0.32 mm
- Material: PETG (clear preferred)
- Min wall thickness: 1.2 mm
- Typical clearance (slip fit): 0.20–0.60 mm (tune to printer/material)

## Coordinate system (for modeling)
This is a modeling convention for this project (print orientation may differ):
- The 2D profile is defined in the X-Y plane and extruded along +Z.
- X: into-tank direction (front-to-back depth to cover)
- Y: vertical direction relative to tank rim
- Z: length along the tank back edge (extrusion length)

Origin convention (profile):
- (0, 0) corresponds to the top edge of the tank glass at the inner back corner.
- The tank interior is +X.
- Downward from the rim is negative Y.

## Functional requirements
1. Cover / block the rear opening:
   - The guard must block the opening across the chosen extrusion length.
2. Retention:
   - The guard must capture on the rimless back glass (4.0 mm thick) via a
     clip/hook profile and must not fall into the tank.
3. Lid compatibility:
   - The guard must not prevent the lid from sitting in its normal position.
   - The profile may include an under-lid tongue that sits below the lid bottom
     surface (approximately 4.0 mm below rim top).
4. Printability:
   - Default parameters must be support-free (preferred).
   - Avoid zero-thickness geometry and self-intersections.
5. Modularity:
   - The 2D profile must be reusable; the extrusion length can be changed to
     create variants (e.g., shorter to allow cords/airline).

## Constraints
- Support-free: preferred (yes).
- Max overhang target: 45° (if support-free).
- Avoid minkowski() by default.

## Public parameters (model API)
Core geometry:
- guard_len = 480.0 (>= 50)
  - Extrusion length along Z. Intentionally not fixed to tank length; user may
    print different lengths for cord clearance.
- gap_depth = 29.0 (>= 10)
  - Nominal front-to-back opening depth to cover.
- tongue_margin = 2.0 (>= 0)
  - Safety margin subtracted from gap_depth to avoid interference when lid is
    slightly repositioned.
- wall_t = 1.6 (>= 1.2)
  - Nominal wall thickness for the guard.
- glass_t = 4.0 (fixed default; measured)
- clip_clearance = 0.4 (>= 0.2)
  - Clearance between the clip channel and the glass thickness.
- clip_h = 15.0 (>= 8)
  - Vertical engagement height of the clip on the glass.
- lid_t = 3.0 (fixed default; measured)
- lid_top_below_rim = 1.0 (>= 0; measured approx)
- lid_clearance = 0.5 (>= 0.2)
  - Vertical clearance between the under-lid tongue and the lid bottom.
- inner_drop = 20.0 (>= 10)
  - How far the inner blocking curtain extends downward into the tank.
- chamfer = 0.6 (>= 0)
  - Simple corner relief/chamfer size applied where helpful (0 disables).
  - Chosen as a whole multiple of nozzle diameter: chamfer = k × nozzle_diameter;
    with nozzle 0.6 mm (Printer assumptions), default k = 1.
- $fn = 64
- debug = false

Derived values (for implementation)
- lid_bottom_below_rim = lid_top_below_rim + lid_t  (≈ 4.0)
- tongue_depth = gap_depth - tongue_margin

## Acceptance criteria
- Coverage:
  - With default parameters, the guard blocks the rear opening along the full
    guard_len, leaving no straight-through opening larger than 6 mm (excluding
    intentional end gaps created by shorter guard_len).
- Fit (adjustable via parameters):
  - The clip channel fits a 4.0 mm glass thickness with clip_clearance.
  - The lid can be installed/removed normally without binding.
- Printability:
  - No zero-thickness walls or intentional self-intersections.
  - Renders in OpenSCAD stable without errors.
- Performance:
  - Default render should be fast (no heavy minkowski/hull usage by default).