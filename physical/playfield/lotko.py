# /// script
# requires-python = "==3.12.*"
# dependencies = ["build123d==0.15.0", "ezdxf==1.4.5"]
# ///
"""Takes the board outline, apron holes and auto launch holes out of LotKO's playfield, and writes them to lotko-board.dxf.

  uv run physical/playfield/lotko.py [path to playfield.sc]

Only needed again when those change in LotKO. The file is read, never written. Millimetres, 0,0 is the middle of the board, up is
away from the player. The trough, flippers, slings, lanes and the pocket of the shooter lane are not taken: Violet Core has its own.
"""
import json
import math
import sys
import zipfile
from pathlib import Path

import ezdxf
from build123d import Edge, Face, GeomType, Rectangle, Wire
from ezdxf import units

HERE = Path(__file__).resolve().parent
SOURCE = HERE.parents[2] / "lotko-homebrew/CAD/playfield.sc"
WIDTH, LENGTH = 514.096, 1143.0  # LotKO's W and L (45 in)

# sketch in LotKO -> layer here. None as list of curves means all of them
TAKE = [
    ("TP trough area holes", "THROUGH", None),
    # two T-screws and the stub of the auto launch, and its plunger slot. Not the rollover up the lane: there our ball is on a ramp
    ("TP plunge lane holes", "THROUGH", "c3 c4 c5 a5 l7 l8 l9".split()),
    # its other two screws are in the groove of our shooter lane. From above they cut into the edge that the ball rolls on
    ("TP plunge lane holes", "SCREWS_BELOW", "c1 c2".split()),
    ("TP T-screw cbores (top)", "CBORE_1.65", None),
]


def curves(sketch, only=None):
    """The curves of a sketch as (type, ...): circle center radius, line a b, arc center radius from to (degrees, counterclockwise)."""
    at = lambda i: sketch["points"][i]["pos"]
    for c in sketch["curves"]:
        if c["construction"] or (only and c["id"] not in only):
            continue
        if c["type"] == "circle":
            yield "circle", at(c["c"]), c["r"]
        elif c["type"] == "line":
            yield "line", at(c["a"]), at(c["b"])
        elif c["type"] == "arc":
            o, a, b = at(c["c"]), at(c["a"]), at(c["b"])
            turn = lambda p: math.degrees(math.atan2(p[1] - o[1], p[0] - o[0]))
            yield "arc", o, math.dist(o, a), turn(a), turn(b)
        else:
            sys.exit(f"cannot read a {c['type']}")


def edge(c):
    if c[0] == "line":
        return Edge.make_line(c[1], c[2])
    _, (x, y), r, a, b = c
    b += 360 if b <= a else 0
    mid = math.radians((a + b) / 2)
    on = lambda t: (x + r * math.cos(t), y + r * math.sin(t))
    return Edge.make_three_point_arc(on(math.radians(a)), on(mid), on(math.radians(b)))


def add(space, layer, c):
    kw = {"dxfattribs": {"layer": layer}}
    if c[0] == "circle":
        space.add_circle(c[1], c[2], **kw)
    elif c[0] == "line":
        space.add_line(c[1], c[2], **kw)
    else:
        space.add_arc(c[1], c[2], c[3], c[4], **kw)


def add_wire(space, layer, wire):
    for e in wire.edges():
        a, b = e.position_at(0), e.position_at(1)
        if e.geom_type == GeomType.LINE:
            add(space, layer, ("line", (a.X, a.Y), (b.X, b.Y)))
        else:
            o, m = e.arc_center, e.position_at(.5)
            turn = lambda p: math.degrees(math.atan2(p.Y - o.Y, p.X - o.X))
            a, b = turn(a), turn(b)
            if (turn(m) - a) % 360 > (b - a) % 360:
                a, b = b, a
            add(space, layer, ("arc", (o.X, o.Y), e.radius, a, b))


def main():
    source = Path(sys.argv[1]) if len(sys.argv) > 1 else SOURCE
    with zipfile.ZipFile(source) as z:
        features = {f["name"]: f for f in json.loads(z.read("document.json"))["features"]}
    sketch = lambda name: features[name]["sketch"]
    doc = ezdxf.new(units=units.MM)
    space = doc.modelspace()

    board = Rectangle(WIDTH, LENGTH).face()
    for wire in Wire.combine([edge(c) for c in curves(sketch("Board notches"))]):
        board = board - Face(wire)
    faces = board.faces()
    if len(faces) != 1 or faces[0].inner_wires():
        sys.exit("the board is not one piece")
    add_wire(space, "BOARD", faces[0].outer_wire())

    for name, layer, only in TAKE:
        for c in curves(sketch(name), only):
            add(space, layer, c)
    out = HERE / "lotko-board.dxf"
    doc.saveas(out)
    print(f"{out.name}: {len(space)} curves")


main()
