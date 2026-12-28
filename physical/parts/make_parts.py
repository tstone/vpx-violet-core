#!/usr/bin/env -S uv run --script
# /// script
# requires-python = "==3.12.*"
# dependencies = ["build123d==0.15.0", "ezdxf==1.4.5", "shapely==2.1.2", "reportlab==4.4.4", "numpy", "scipy"]
# ///
"""Parts and cutouts that pinball-hardware doesn't have yet, from measurements on real ones.

  uv run physical/parts/make_parts.py

make.py and model.py look here first, then in pinball-hardware. All in mm, the top of a 12 mm board at Z 0, like there."""
import json
import math
import shutil
import subprocess
import sys
from pathlib import Path

import ezdxf
from build123d import Align, Box, Compound, Cone, Cylinder, Polyline, Pos, RegularPolygon, export_step, export_stl, extrude, import_step, make_face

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


def test_print(part, layers, limits, thick, name=""):
    """A plate with the holes of a part, to try the real one in."""
    (x0, y0, x1, y1), plate = limits, block((limits[0], limits[2]), (limits[1], limits[3]), (0, thick))
    for _, kind, *what in layers:
        if kind == "hole":
            x, y, size = what
            if x0 < x < x1 and y0 < y < y1:
                plate -= Pos(x, y, thick / 2) * Cylinder(size / 2, thick + 2)
        elif all(x0 < x < x1 and y0 < y < y1 for x, y in what[0]):
            plate -= Pos(0, 0, -1) * extrude(make_face(Polyline(*what[0], close=True)), thick + 2)
    export_stl(plate, str(HERE / part / f"{Path(part).name}{name}-test.stl"))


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
    does, to see where they are.

    The chute leans over by 30 degrees. At the bottom of a 12 mm board it ends 7.5 mm before the edge of the opening, at the top 1.7, and its lip
    just above the board 0.3. So on the thin test print the opening looks too long there. Three photos of a real one on that print put its lip
    within 1 mm of the model (2026-12-25). The exit test print is as thick as the board, to see it fit.

    In the last pair they are oblong, as one model has it at 23.65 from the middle and the other at 25.4."""
    part, wide = "mechs/WPC-trough", 41.5
    layers = [("EXIT_OPENING", "shape", frame(-34.5, -wide / 2, 24.0, wide / 2)),
              ("DRAIN_OPENING", "shape", frame(-205.7, -15.88, -104.1, 15.88)),
              *(("BRACKET_SCREWS_BELOW", "hole", x, y, 4.7) for x in (-196.25, -145.45, -94.65) for y in (-23.65, 23.65))]
    dxf(part, layers)
    size = 4.8  # an M4 or 8-32 screw goes through
    nuts = [("NUTS", "hole", x, side * y, size) for x, y in ((-122.2, 23.65), (-45.9, 23.65), (-7.9, 23.65), (-7.9, 25.4)) for side in (-1, 1)]
    nuts += [("NUTS", "shape", frame(-7.9 - size / 2, min(side * 23.65, side * 25.4), -7.9 + size / 2, max(side * 23.65, side * 25.4))) for side in (-1, 1)]
    test_print(part, layers + nuts, (-209, -31, 30, 31), 2)
    test_print(part, layers + nuts, (-52, -31, 30, 31), 12, "-exit")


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


def small_hardware():
    """For the printed ramps and guides: loose spacers for an ear of a ball path on the stud of a post, the nut on top, and an M3 screw that comes up from below the board. The
    screws and the nut are common sizes, not measured. Zero point of the screws: the top of a 12 mm board."""
    def save(part, solid, stl=False):
        folder = HERE / part
        folder.mkdir(parents=True, exist_ok=True)
        export_step(solid, str(folder / f"{folder.name}.step"))
        if stl:
            export_stl(solid, str(folder / f"{folder.name}.stl"))
    tube = lambda wide, high, bore: Pos(0, 0, high / 2) * (Cylinder(wide / 2, high) - Cylinder(bore / 2, high + 2))
    for name, wide, high in (("post-spacer-star", 14.0, 38.0 - 29.90), ("post-spacer-narrow", 9.5, 38.0 - 29.46)):  # from the hex of the stud 530-5008-00 up to the ball path. As wide as its post, so they don't get mixed up
        save(f"spacers/{name}", tube(wide, high, 4.6), stl=True)
    save("bolts/nut-8-32", extrude(RegularPolygon(8.73 / 2, 6, major_radius=False), 3.18) - Cylinder(2.08, 20))
    for name, wide in (("m3x20", 7.0), ("m3x20-wide", 9.0)):  # socket head and washer. The wide washer is for a hole of 5.5 mm
        save(f"bolts/{name}", Pos(0, 0, -12.5 + 10) * Cylinder(1.5, 20) + Pos(0, 0, -12.25) * (Cylinder(wide / 2, .5)) + Pos(0, 0, -14) * Cylinder(2.75, 3))
    # 6-32 screws into the hex spacers of the ball paths. Shank drawn at 2.6 mm, thinner than the thread, so it doesn't run into the spacer. Below: washer and pan head under a 12 mm board. Above: zero is what the head lies on or in
    pan = lambda z, up: Pos(0, 0, z + up * .45) * Cylinder(4.75, .9) + Pos(0, 0, z + up * 2.1) * Cylinder(3.45, 2.4)
    for name, long in (("6-32x3-4-below", 19.05), ("6-32x1-below", 25.4)):
        save(f"bolts/{name}", pan(-12, -1) + Pos(0, 0, -12.9 + long / 2) * Cylinder(1.3, long))
    nut = extrude(RegularPolygon(7.94 / 2, 6, major_radius=False), -2.8)  # the ore cart's two screws, with washer and nut below a 12 mm board. Zero: what the head's washer lies on, 25.2 above the board
    save("bolts/6-32x1-3-4-base", pan(0, 1) + Pos(0, 0, .9 - 44.45 / 2) * Cylinder(1.3, 44.45) + Pos(0, 0, -37.65) * Cylinder(4.75, .9) + Pos(0, 0, -38.1) * nut)
    save("bolts/m3x10-tub", Pos(0, 0, 1.5) * Cylinder(2.75, 3) + Pos(0, 0, -5) * Cylinder(1.5, 10))
    save("bolts/6-32x1-2-above", pan(0, 1) + Pos(0, 0, .9 - 6.35) * Cylinder(1.3, 12.7))
    save("bolts/6-32x1-2-sunk", Pos(0, 0, -.3 - 1.0) * Cone(1.3, 3.2, 2.0) + Pos(0, 0, -.3 - 6.35) * Cylinder(1.3, 12.7))


def printed(file, step=False):
    """The STL of a part, to print, and its STEP if the assembly takes the part from there. The part is drawn by hand in SolidCraft, see mechs.py."""
    done = subprocess.run([shutil.which("solidcraft-cli") or sys.exit("solidcraft-cli not found: install SolidCraft"), "run", "-", "--in", f"{HERE / file}.sc",
                           "--out", f"{HERE / file}.stl", *(["--out", f"{HERE / file}.step"] if step else []), "--quiet"], input='{"commands": []}', capture_output=True, text=True, encoding="utf-8")
    if done.returncode:
        sys.exit(f"{file}: {done.stderr[-800:]}")


def rounded(x0, y0, x1, y1, r):
    """A box with round corners."""
    c = [(x1 - r, y1 - r, 0), (x0 + r, y1 - r, 90), (x0 + r, y0 + r, 180), (x1 - r, y0 + r, 270)]
    return [(x + r * math.cos(math.radians(a + k * 11.25)), y + r * math.sin(math.radians(a + k * 11.25))) for x, y, a in c for k in range(9)]


def up_post():
    """The up post for the lock at the center crystal: without the sleeve on its plunger, and as far down as it hangs there."""
    name = "PBL-100-0201-00"
    source, out = make.ROOT.parent / f"pinball-hardware/mechs/{name}/{name}.step", HERE / "mechs/crystal-lock/up-post.step"
    if not source.exists() or out.exists() and out.stat().st_mtime > source.stat().st_mtime:
        return
    solids = import_step(str(source)).solids()
    solids.remove(max(solids, key=lambda s: s.bounding_box().min.Z))  # the sleeve is the only one that is all at the top
    export_step(Compound(children=[Pos(0, 0, -43.4) * s for s in solids]), str(out))


def mechs():
    """The holes of our own mechs. The places of the screws are those in the parts, with their holes."""
    below, top = "BRACKET_SCREWS_BELOW", "SCREWS_TOP"
    turn = math.radians(-35.4)  # of the hood over the shaft, as in its assembly.toml
    dxf("mechs/mine-shaft", [
        ("SCOOP_OPENING", "shape", frame(-19.525, -19.525, 19.525, 19.525)),
        ("BALL_HOLE", "shape", rounded(-13.4, -73.1, 27.6, -34.6, 8.0)),  # 38 mm deep: in the simulation every ball stays in from 36 mm on
        *((below, "hole", x, y, 5.0) for x, y in ((-34.38, 0), (34.38, 0), (0, 26.55))),                       # the scoop
        *(("POST_HOLE", "hole", x, y, 3.9) for x, y in ((-21, -66), (-21, -32), (36.4, -60), (33, -32.5))),    # long 6-32 bolts: through the entry, the board and the subway
        *((top, "hole", x * math.cos(turn) - y * math.sin(turn), x * math.sin(turn) + y * math.cos(turn), 3.8) for x, y in ((-14, -28.5), (1, 29), (-33, -9), (-33, 4)))])  # the hood over the shaft
    dxf("mechs/kicking-target", [
        ("TARGET_SLOT", "shape", frame(-19.5, -13.8, 4.5, 13.8)),
        *((below, "hole", x, y, 3.8) for x, y in ((8.4, -17), (8.4, 17))),                    # the housing. Guess
        *((below, "hole", x, y, 4.4) for x, y in ((77.2, -12), (77.2, 12), (64.26, 0)))])     # the coil bracket. Guess
    dxf("mechs/rubber-switch", [
        ("SWITCH_POCKETS", "shape", frame(-9.0, -6.0, 3.8, 6.0)),  # only the blades go through, leaning
        *((below, "hole", -22.4, y, 3.8) for y in (-6, 6))])
    dxf("mechs/crystal-lock", [
        *(("POST_HOLE", "hole", x, 0, 13.4) for x in (-14.035, 14.035)),  # for the collars of the guide, which the pins slide in
        *((below, "hole", x, y, 4.0) for x, y in ((-25.5, 14), (25.5, 14), (-21, 33), (21, 33)))])

    dxf("mechs/ore-cart", [("POST_HOLE", "hole", x, y, 3.9) for x, y in ((-21, 25), (18, 40))])

    # two 6-32 screws from above go through it, with a nut and washer below: the brackets of the targets leave no room for T-nuts
    dxf("blocks/rebound-block", [("POST_HOLE", "hole", x, y, 3.9) for x, y in ((18.6, 21.6), (37.4, -4.0))])


rear_target()
newton_ball()
lane_spacer()
small_hardware()
t_nut()
trough()
# the lane guides: one stack for both sides, flipped over on the right. Zero point: the flipper shaft
drawn("lane-guides/lane-guide", nuts=4.902, flat=True)  # 0.074 in stainless, 6-32 T-nuts below
drawn("plastics/lane-plastic", flat=True)               # 0.118 in acrylic
drawn("spacers/flipper-spacer")
drawn("blocks/rebound-block")
drawn("boards/backboard")                                # cut from the same plywood as the playfield
mechs()
up_post()
printed("mechs/ore-cart/ore-cart-base")
printed("mechs/ore-cart/ore-cart-tub")
printed("mechs/crystal-lock/lock-guide")
printed("mechs/crystal-lock/lock-crossbar")
printed("mechs/mine-shaft/entry-hood")
printed("mechs/mine-shaft/entry-chute")
printed("mechs/mine-shaft/turn-hood")
# the ramps are drawn where they stand on the board. The places of the screws are those in the parts
sys.path.insert(0, str(HERE.parents[1] / ".claude/skills/pinball-printed-ramps"))
from ramp import Ramp  # noqa: E402
for r in map(Ramp, sorted(f.parent.name for f in (HERE / "ramps").glob("*/draft.toml"))):
    printed(f"ramps/{r.name}/{r.name}", step=True)
    if not r.spec.get("by_hand"):
        dxf(f"ramps/{r.name}", [(layer, "hole", *q) for layer, *q in r.holes()])
# the guides, the same way
sys.path.insert(0, str(HERE.parents[1] / ".claude/skills/pinball-playfield"))
from guide import Guide  # noqa: E402
for g in map(Guide, sorted(f.parent.name for f in (HERE / "guides").glob("*/draft.toml"))):
    printed(f"guides/{g.name}/{g.name}", step=True)
    if not g.spec.get("by_hand"):
        dxf(f"guides/{g.name}", [(layer, "hole", *q) for layer, *q in g.holes()])
