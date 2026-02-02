# OpenSCAD Headless CLI (macOS) — Agent Notes

## Why this matters
Agents need to run OpenSCAD headlessly to:
- compile files and capture ERROR/WARNING output
- export artifacts (STL/PNG/SVG) without a GUI
- verify geometry is non-empty using summary statistics

## macOS: correct binary path
Running OpenSCAD from a generic command often fails with Qt "cocoa" plugin
errors because the app bundle libraries are not found when launched outside the
normal macOS process.

Use the OpenSCAD binary inside the app bundle:

/Applications/OpenSCAD-2021.01.app/Contents/MacOS/OpenSCAD

(Adjust the version in the path to match what is installed. The default
installer may create `OpenSCAD.app` with no version in the name.)

## Headless trigger
OpenSCAD runs headless/CLI mode when you provide an output via -o:

-o output.stl

Without -o, it may attempt to launch a GUI.

## Where output goes
- echo() output is written to stderr
- WARNING and ERROR messages are written to stderr
- stdout may be empty even on success

Agents should capture stderr and check it.

## Success criteria
1) Exit code is 0
2) stderr does not contain "ERROR:"
3) Output file exists and is non-empty (size > 0), OR use --summary to confirm
   a physical model was generated (volume/triangles/etc.)

## Essential flags for automation
-o <file>
  Triggers headless export. Supports .stl, .png, .svg, etc.
  For STL, the CLI defaults to ASCII; for smaller/faster output in automation,
  use `--export-format binstl` when available.

--hardwarnings
  Treat warnings as errors (non-zero exit code).

-q
  Quiet mode: suppress output except errors.

--summary all
  Print render statistics to console.

--summary-file <file>
  Write render statistics (JSON) to file for parsing.

-D 'name=value'
  Inject a variable definition at runtime.

## Fast syntax/logic check (no heavy STL export)
To validate quickly without full geometry export, export to:
- .echo  (useful for echo-based debugging)
- .ast   (parse/compile check)

Example:
-o out.echo

Note: This checks compilation and evaluation but does not guarantee non-empty
3D geometry. Use --summary or an STL export to validate solids.

## Example commands

### Export STL (strict warnings, JSON stats)
"/Applications/OpenSCAD-2021.01.app/Contents/MacOS/OpenSCAD" \
  -o exports/part.stl \
  --hardwarnings \
  --summary all \
  --summary-file exports/stats.json \
  models/part.scad

### Parameter sweep via -D injections
"/Applications/OpenSCAD-2021.01.app/Contents/MacOS/OpenSCAD" \
  -o exports/part-clearance-0p4.stl \
  --hardwarnings \
  --summary-file exports/stats-clearance-0p4.json \
  -D 'clip_clearance=0.4' \
  models/gap_guard.scad

### Fast compile check
"/Applications/OpenSCAD-2021.01.app/Contents/MacOS/OpenSCAD" \
  -o exports/compile-check.echo \
  --hardwarnings \
  -q \
  models/gap_guard.scad

## Agent checklist (recommended)
- Always capture stderr.
- Check exit code.
- Scan stderr for "ERROR:" (and optionally "WARNING:" unless hardwarnings).
- If exporting STL/PNG/SVG: confirm output file exists and size > 0.
- If using --summary-file: parse JSON and confirm non-zero geometry metrics.