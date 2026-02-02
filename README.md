# rimless-betta-gap-guard

A 3D-printable rear gap guard for rimless aquariums. The part covers the opening between the lid and the back glass so a betta (or other fish) cannot jump out. It clips onto the back glass and does not support the lid.

- **Units:** millimeters (mm)
- **Target:** OpenSCAD stable
- **Material:** PETG (clear preferred)

## Repo layout

| Path | Purpose |
|------|--------|
| `spec.md` | Project spec and requirements (authoritative “what”) |
| `plan.md` | Implementation plan and assumptions |
| `agents.md` | Workflow and conventions for AI-assisted development |
| `openscad-cli.md` | Headless OpenSCAD on macOS (export STL, run checks) |
| `lib/project/` | Reusable OpenSCAD modules (e.g. `util.scad`) |
| `lib/vendor/` | Third-party libraries (optional) |
| `models/` | Top-level model files (thin wrappers; main guard: `gap_guard.scad` when present) |
| `tests/` | Render/validation matrix (`render-matrix.md`) |
| `exports/` | Generated STL/3MF (gitignored) |

## Quick start

1. Open a model in OpenSCAD (e.g. `models/_template.scad` or `models/gap_guard.scad`).
2. Adjust parameters at the top of the file if needed.
3. Render (F6) and export STL, or use the CLI for headless export (see below).

## Headless export (macOS)

Use the OpenSCAD binary inside the app bundle so Qt finds its libraries. See **openscad-cli.md** for full details.

Example (adjust app path/version to match your install):

```bash
/Applications/OpenSCAD.app/Contents/MacOS/OpenSCAD \
  -o exports/gap_guard.stl \
  --hardwarnings \
  --export-format binstl \
  models/gap_guard.scad
```

## Conventions

- **Docs:** kebab-case (e.g. `render-matrix.md`, `style-guide.md`)
- **OpenSCAD:** snake_case (e.g. `gap_guard.scad`, `util.scad`)
- **Spec-driven:** Implement against `spec.md`; do not change `spec.md` unless the user explicitly asks. Record assumptions in `plan.md`.

## References

- `spec.md` — dimensions, parameters, acceptance criteria
- `plan.md` — profile strategy, modules, validation cases
- `openscad-api.md` — OpenSCAD quick reference (non-exhaustive)
- `style-guide.md` — Naming and style for this repo
- `deps.md` — Third-party dependencies (none yet)
