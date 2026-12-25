#!/usr/bin/env -S uv run --script
# /// script
# requires-python = "==3.12.*"
# dependencies = ["build123d==0.15.0", "ezdxf==1.4.5", "shapely==2.1.2", "reportlab==4.4.4"]
# ///
"""Parts and cutouts that pinball-hardware doesn't have yet, from measurements on real ones.

  uv run physical/parts/make_parts.py

make.py and model.py look here first, then in pinball-hardware. All in mm, the top of a 12 mm board at Z 0, like there."""
import json
import shutil
import subprocess
import sys
from pathlib import Path

import ezdxf
from build123d import Align, Box, Compound, Cylinder, Polyline, Pos, export_step, export_stl, extrude, make_face

HERE = Path(__file__).resolve().parent
METAL = 1.88                     # the metal of the lane guides, 0.074 in stainless
UNDER = (26.99 - METAL) / 2      # the spacers: with the metal they are as high as a 1-1/16 in post, for the same stud. Also puts the metal in the middle of the ball
SPACER, BORE = 9.5, 3.94         # the bore is that of a star post
sys.path.insert(0, str(HERE.parent / "playfield"))
import make  # noqa: E402  reads the virtual table


def dxf(part, layers):
    """layers: (layer, "hole", x, y, diameter) or (layer, "shape", points)"""
    doc = ezdxf.new("R2010", units=ezdxf.units.MM)
    for layer, kind, *what in layers:
        if layer not in doc.layers:
            doc.layers.add(layer)
        if kind == "hole":
            x, y, size = what
            doc.modelspace().add_circle((x, y), size / 2, dxfattribs={"layer": layer})
        else:
            doc.modelspace().add_lwpolyline(what[0], close=True, dxfattribs={"layer": layer})
    folder = HERE / part
    folder.mkdir(parents=True, exist_ok=True)
    doc.saveas(folder / f"{folder.name}-cutout.dxf")


def block(x, y, z):
    """A box between these limits."""
    return Pos(x[0], y[0], z[0]) * Box(x[1] - x[0], y[1] - y[0], z[1] - z[0], align=(Align.MIN,) * 3)


def frame(x0, y0, x1, y1):
    return [(x0, y0), (x1, y0), (x1, y1), (x0, y1)]


def test_print(part, layers, limits, thick):
    """A plate with the holes of a part, to try the real one in."""
    (x0, y0, x1, y1), plate = limits, block((limits[0], limits[2]), (limits[1], limits[3]), (0, thick))
    for _, kind, *what in layers:
        if kind == "hole":
            x, y, size = what
            if x0 < x < x1 and y0 < y < y1:
                plate -= Pos(x, y, thick / 2) * Cylinder(size / 2, thick + 2)
        elif all(x0 < x < x1 and y0 < y < y1 for x, y in what[0]):
            plate -= Pos(0, 0, -1) * extrude(make_face(Polyline(*what[0], close=True)), thick + 2)
    export_stl(plate, str(HERE / part / f"{Path(part).name}-test.stl"))


def rear_target():
    """A 1 in stand-up target with its bracket behind it. Zero point: the middle of the face, which points to +Y.
    The test print fits two real ones (2026-12-25)."""
    part = "switches/rear-target-1in"
    face, back, holes, top, apart = 25.4, 9.82, 18.45, 41.0 - 12.0, 9.4  # back: of the switch blades. top: 41 above the bracket
    wide, end = 19.2, holes + 4.8  # end is not measured: as far behind the holes as on A-18530
    stack = 9.6
    solids = [
        block((-face / 2, face / 2), (-2.5, 0), (top - face, top)),
        block((-stack / 2, stack / 2), (-back, -2.5), (-24, 14)),       # the blades
        block((-stack / 2, stack / 2), (-back, 0), (-43, -24)),         # where they are clamped
        block((-wide / 2, wide / 2), (-back - 1.2, -back), (-43, -12)),
        block((-wide / 2, wide / 2), (-end, -back), (-13.2, -12))
        - Pos(-apart / 2, -holes, -12.6) * Cylinder(1.85, 5) - Pos(apart / 2, -holes, -12.6) * Cylinder(1.85, 5),
    ]
    layers = [("TARGET_SLOT", "shape", frame(-13.2, -13.0, 13.2, 1.0)),  # 3 mm behind the blades, as they bend back
               *(("BRACKET_SCREWS_BELOW", "hole", x, -holes, 3.7) for x in (-apart / 2, apart / 2))]
    dxf(part, layers)
    test_print(part, layers, (-19, -27, 19, 7), 3)
    export_step(Compound(children=solids), str(HERE / part / "rear-target-1in.step"))


def newton_ball():
    """10-32 thread, so the 4.76 mm rod of the model is its widest. A washer and a nut hold it from below."""
    dxf("posts/515-1935-00", [("CUTOUT", "hole", 0, 0, 5.3)])


def trough():
    """The Williams trough A-19963-1. WPC-trough is the model that matches the real one: A-19963-1 in pinball-hardware has a longer chute.

    The opening for the ball exit is a plain rectangle, 41.5 mm wide. The first test print, on a real trough, was 2 mm too narrow and had two
    notches that nothing goes through. Six wood screws hold the trough, as on the reference playfield (Stern's board with this trough).
    Beside them are three pairs of nuts, pressed into the trough with their openings up. The board has no holes for them. The test print
    does, to see where they are. In the last pair they are oblong, as one model has it at 23.65 from the middle and the other at 25.4."""
    part, wide = "mechs/WPC-trough", 41.5
    layers = [("EXIT_OPENING", "shape", frame(-34.5, -wide / 2, 24.0, wide / 2)),
              ("DRAIN_OPENING", "shape", frame(-205.7, -15.88, -104.1, 15.88)),
              *(("BRACKET_SCREWS_BELOW", "hole", x, y, 4.7) for x in (-196.25, -145.45, -94.65) for y in (-23.65, 23.65))]
    dxf(part, layers)
    size = 4.8  # an M4 or 8-32 screw goes through
    nuts = [("NUTS", "hole", x, side * y, size) for x, y in ((-122.2, 23.65), (-45.9, 23.65), (-7.9, 23.65), (-7.9, 25.4)) for side in (-1, 1)]
    nuts += [("NUTS", "shape", frame(-7.9 - size / 2, min(side * 23.65, side * 25.4), -7.9 + size / 2, max(side * 23.65, side * 25.4))) for side in (-1, 1)]
    test_print(part, layers + nuts, (-209, -31, 30, 31), 2)


def drawn(part, nuts=0.0, flat=False):
    """A part that is drawn by hand in SolidCraft: a sketch named Outline, and an extrude. Change it there. This writes its STEP and STL,
    with flat also the DXF to have it cut from sheet, and with nuts the holes of that size in the board below its own round holes."""
    folder = HERE / part
    name, sketch = folder.name, HERE.parent.parent / ".work/outline.dxf"
    sketch.parent.mkdir(exist_ok=True)
    steps = {"commands": [{"command": "sketch.export_dxf", "params": {"sketch": "Outline", "path": str(sketch)}}]}
    done = subprocess.run([shutil.which("solidcraft-cli") or sys.exit("solidcraft-cli not found: install SolidCraft"), "run", "-", "--in", f"{folder / name}.sc",
                           "--out", f"{folder / name}.step", "--out", f"{folder / name}.stl", "--quiet"], input=json.dumps(steps), capture_output=True, text=True, encoding="utf-8")
    if done.returncode:
        sys.exit(f"{part}: {done.stderr[-800:]}")
    if flat:
        shutil.copy(sketch, folder / f"{name}-flat.dxf")
    if nuts:
        dxf(part, [("CUTOUT", "hole", e.dxf.center.x, e.dxf.center.y, nuts) for e in ezdxf.readfile(sketch).modelspace() if e.dxftype() == "CIRCLE"])


def lane_spacer():
    """Printed, the same one below and above the metal of a lane guide."""
    folder = HERE / "spacers/lane-guide-spacer"
    folder.mkdir(parents=True, exist_ok=True)
    spacer = Pos(0, 0, UNDER / 2) * (Cylinder(SPACER / 2, UNDER) - Cylinder(BORE / 2, UNDER + 2))
    export_step(spacer, str(folder / "lane-guide-spacer.step"))
    export_stl(spacer, str(folder / "lane-guide-spacer.stl"))


def t_nut():
    """6-32, from Marco's listing: 19/32 in flange and 1/4 in high. The barrel is a common size, 3/16 in. Without its prongs. Zero point: the
    top of a 12 mm board, as it goes in from below."""
    folder = HERE / "tnuts/t-nut-6-32"
    folder.mkdir(parents=True, exist_ok=True)
    nut = Pos(0, 0, -12.5) * Cylinder(15.08 / 2, 1.0) + Pos(0, 0, -13 + 6.35 / 2) * Cylinder(4.76 / 2, 6.35) - Pos(0, 0, -10) * Cylinder(1.75, 12)
    export_step(nut, str(folder / "t-nut-6-32.step"))


def machine_screw(name, thread, length, head, high, top, up=False):
    """A pan head screw, the thread as a plain rod. Zero point: under its head. With up: from below the board, its head at top."""
    step = 1 if up else -1
    screw = Pos(0, 0, top + step * length / 2) * Cylinder(thread / 2, length) + Pos(0, 0, top - step * high / 2) * Cylinder(head / 2, high)
    (HERE / "bolts" / name).mkdir(parents=True, exist_ok=True)
    export_step(screw, str(HERE / "bolts" / name / f"{name}.step"))


rear_target()
newton_ball()
lane_spacer()
t_nut()
machine_screw("6-32x0.75in-from-below", 3.0, 19.05, 6.9, 2.1, -12.0, up=True)  # 7 mm into a plastic mini-post; drawn without the thread it cuts there
trough()
# the lane guides: one stack for both sides, flipped over on the right. Zero point: the flipper shaft
drawn("lane-guides/lane-guide", nuts=4.902, flat=True)  # 0.074 in stainless, 6-32 T-nuts below
drawn("plastics/lane-plastic", flat=True)               # 0.118 in acrylic
drawn("spacers/flipper-spacer")
