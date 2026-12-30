# /// script
# requires-python = "==3.12.*"
# dependencies = ["build123d==0.15.0", "ezdxf==1.4.5", "shapely==2.1.2", "reportlab==4.4.4"]
# ///
"""Makes the real playfield from the virtual table: playfield.dxf to cut, playfield.pdf to print at full size, and a list of
what doesn't fit yet.

  uv run physical/playfield/make.py [--hardware PATH]

It reads virtual/table/parts, physical/parts.toml, lotko-board.dxf and the pinball-hardware repo, which it looks for next to this
one. Run it again whenever the table or the parts list changes. Everything it draws is in mm, seen from above, 0,0 is the middle
of the board, up is away from the player.
"""
import argparse
import fnmatch
import hashlib
import json
import math
import struct
import sys
import tomllib
from collections import defaultdict
from pathlib import Path

import ezdxf
from build123d import Compound, Edge, Plane, Solid, Wire, export_step, import_step
from ezdxf import path as ezpath
from ezdxf import units
from ezdxf.entities import Circle, LWPolyline
from ezdxf.math import Matrix44
from reportlab.lib.colors import HexColor
from reportlab.pdfgen import canvas
from shapely import from_wkt, unary_union
from shapely.affinity import affine_transform, rotate, scale, translate
from shapely.geometry import LineString, MultiPoint, Point, Polygon, box

import mechs

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
UNIT = .53975        # mm in one table unit
WIDTH = 952.0        # of the table, in table units
LENGTH = 1143.0      # of the board, in mm
WALL = 3.0           # least wood between two cuts
ROOM = 2.0           # least room between two mechs
NUT = 7.5            # radius of the flange of a T-nut below the board
HEIGHTS = (3.0, 5.0, 7.0, 9.0, 12.0, 20.0)  # to say how far below an insert a mech is
LIGHT = box(-27.9, -5.1, 3.9, 5.1)  # a FAST light board for one insert (FP-LED-0001-3), its LED at 0,0
BALL = 13.494        # radius
PUSH = 4.0           # how far the ball has to push the wire of a rollover down, out of the 9.3 that it sticks out
WIRE = 9.3
TWIST = 5.05, 7.62   # hole and recess of a twist screw 237-5957-00, as LotKO has for its auto launch
RAMP_FLOOR = 3.0  # of a printed ramp, below what the ball rolls on
NUT_DEPTH = 4.0      # how far a T-nut and the end of its screw reach below the board

# layer in a part's cutout -> layer here
LAYERS = {
    "CUTOUT": "THROUGH", "SHAFT_HOLE": "THROUGH", "KICKER_SLOT": "THROUGH", "SWITCH_POCKETS": "THROUGH", "SCOOP_OPENING": "THROUGH",
    "TARGET_OPENING": "THROUGH", "TARGET_SLOT": "THROUGH", "WIRE_SLOT": "THROUGH", "CORE_HOLE": "THROUGH",
    "POST_HOLE": "THROUGH", "POST_HOLE_STOCK": "THROUGH", "POST_HOLE_5_16": "THROUGH", "BALL_HOLE": "THROUGH", "EXIT_OPENING": "THROUGH", "DRAIN_OPENING": "THROUGH",
    "COIL_POCKET_BELOW": "POCKET_BELOW_7.5", "BRACKET_SCREWS_BELOW": "SCREWS_BELOW", "SCREWS_TOP": "SCREWS_TOP",
}
# layer: (color in the DXF, color on paper, line width on paper in mm, what it is)
STYLE = {
    "BOARD": (7, "#000000", .5, "edge of the board"),
    "THROUGH": (1, "#d02020", .4, "cut all the way through"),
    "CARVE_SHOOTER_LANE": (6, "#a000c0", .4, "shooter lane: carve, see README.md"),
    "CBORE_1.65": (6, "#a000c0", .3, "1.65 mm deep, for screw heads"),
    "CBORE_1.3": (6, "#a000c0", .3, "1.3 mm deep, for screw heads where the ball rolls"),
    "POCKET_BELOW_7.5": (4, "#008a8a", .3, "7.5 mm deep, from below"),
    "SCREWS_BELOW": (4, "#008a8a", .2, "screws from below: do not cut"),
    "SCREWS_TOP": (4, "#008a8a", .2, "screws from the top: do not cut"),
    "MARK_GUIDES": (5, "#2050d0", .8, "ball guides: do not cut"),
    "MARK_BLOCKS": (8, "#707070", .3, "blocks and sculpts: do not cut"),
    "MARK_RAMPS": (3, "#30a060", .3, "ramps: do not cut"),
    "MARK_RAILS": (9, "#909090", .4, "side rails on the board: do not cut"),
    "MARK_MECHS": (30, "#e0a030", .2, "room taken by mechs below: do not cut"),
    "MARK_INSERTS": (2, "#c0a000", .3, "inserts, for stage 2: do not cut"),
    "MARK_LIGHTS": (52, "#a0b040", .2, "light boards below the inserts: do not cut"),
    "MARK_MISSING": (2, "#c08000", .5, "part without a cutout yet: do not cut"),
    "TEXT": (7, "#202020", .1, ""),
}


def turned(degrees, x=0.0, y=0.0):
    return Matrix44.z_rotate(math.radians(degrees)) @ Matrix44.translate(x, y, 0)


def shape(entity):
    """A closed DXF curve as a shapely polygon."""
    return Polygon([(v.x, v.y) for v in ezpath.make_path(entity).flattening(.05)])


class Table:
    def __init__(self, top_wall):
        self.parts = {f.stem: json.loads(f.read_text(encoding="utf-8")) for f in (ROOT / "virtual/table/parts").glob("*.json")}
        self.top_wall = top_wall

    def board(self, x, y):
        return (x - WIDTH / 2) * UNIT, LENGTH / 2 - (y - self.top_wall) * UNIT

    def corners(self, name):
        return [self.board(p["center"]["x"], p["center"]["y"]) for p in self.parts[name]["dragpoints"]]

    def spot(self, name):
        """Where a part is on the board, and its angle."""
        j = self.parts[name]
        if j["$type"] == "surface":
            points = j["dragpoints"]
            for i, p in enumerate(points):
                if p["slingshot"]:  # the middle of the side that kicks, and the way it kicks
                    a, b = (self.board(q["center"]["x"], q["center"]["y"]) for q in (p, points[(i + 1) % len(points)]))
                    mid = (a[0] + b[0]) / 2, (a[1] + b[1]) / 2
                    out, c = (b[1] - a[1], a[0] - b[0]), Polygon(self.corners(name)).centroid
                    side = 1 if out[0] * (mid[0] - c.x) + out[1] * (mid[1] - c.y) > 0 else -1  # away from the wall itself
                    return *mid, math.degrees(math.atan2(side * out[1], side * out[0]))
            c = Polygon(self.corners(name)).centroid
            return c.x, c.y, 0.0
        p = j.get("center") or j["position"]
        return *self.board(p["x"], p["y"]), -(j.get("rotation") or j.get("rot_z") or 0.0)

    def inserts(self):
        """The outline of every insert, from its model."""
        for name in sorted(self.parts):
            if name.endswith("_Insert"):
                data = (ROOT / "virtual/table/meshes" / f"{name}.glb").read_bytes()
                size = struct.unpack_from("<I", data, 12)[0]
                info = json.loads(data[20:20 + size])
                points = set()
                for p in (p for m in info["meshes"] for p in m["primitives"]):
                    a = info["accessors"][p["attributes"]["POSITION"]]
                    v = info["bufferViews"][a["bufferView"]]
                    start, step = 28 + size + v.get("byteOffset", 0) + a.get("byteOffset", 0), v.get("byteStride", 12)
                    for k in range(a["count"]):  # meters, y is up
                        x, _, y = struct.unpack_from("<3f", data, start + k * step)
                        points.add(self.board(x * 1000 / UNIT, y * 1000 / UNIT))
                yield name.removesuffix("_Insert"), MultiPoint(list(points)).convex_hull

    def line(self, name, closed):
        """The outline of a wall or the middle line of a ramp, with VPX's rounding at the smooth points."""
        points, smooth = self.corners(name), [p["smooth"] for p in self.parts[name]["dragpoints"]]
        n, out = len(points), []
        for i in range(n if closed else n - 1):
            a, b = points[i], points[(i + 1) % n]
            before = points[i - 1] if smooth[i] and (closed or i) else a
            after = points[(i + 2) % n] if smooth[(i + 1) % n] and (closed or i + 2 < n) else b
            out += catmull(before, a, b, after)
        return out if closed else out + [points[-1]]


def catmull(p0, p1, p2, p3, steps=12):
    d = [max(math.dist(a, b) ** .5, 1e-4) for a, b in ((p0, p1), (p1, p2), (p2, p3))]
    if d[0] < .01 and d[2] < .01:
        return [p1]
    d[0], d[2] = (d[1] if d[0] < .01 else d[0]), (d[1] if d[2] < .01 else d[2])
    out = []
    for k in range(steps):
        t, q = k / steps, []
        for a in (0, 1):
            m1 = ((p1[a] - p0[a]) / d[0] - (p2[a] - p0[a]) / (d[0] + d[1]) + (p2[a] - p1[a]) / d[1]) * d[1]
            m2 = ((p2[a] - p1[a]) / d[1] - (p3[a] - p1[a]) / (d[1] + d[2]) + (p3[a] - p2[a]) / d[2]) * d[1]
            q.append((2 * p1[a] - 2 * p2[a] + m1 + m2) * t ** 3 + (3 * p2[a] - 3 * p1[a] - 2 * m1 - m2) * t * t + m1 * t + p1[a])
        out.append(tuple(q))
    return out


class Hardware:
    def __init__(self, root):
        self.root, self.cache, self.made, self.hang = root, {}, {}, {}

    def file(self, part, ending):
        """A file of a part. What is in physical/parts goes first: our own parts and mechs, and measured parts that pinball-hardware doesn't have yet."""
        if part not in self.made:
            self.made[part] = mechs.fresh(part, self.root.resolve())
        name = f"{Path(part).name}{ending}"
        ours = HERE.parent / "parts" / part / name
        return ours if ours.exists() else self.root / part / name

    def cutout(self, part):
        return list(ezdxf.readfile(self.file(part, "-cutout.dxf")).modelspace())

    def hangs(self, part):
        """Whether all of a part is held against the under side of the board. A mech of our own that has parts above and below says so itself, in its assembly.toml."""
        if part not in self.hang:
            own = HERE.parent / "parts" / part / "assembly.toml"
            mixed = own.exists() and any("below" in p for p in tomllib.loads(own.read_text(encoding="utf-8"))["part"])
            self.hang[part] = not mixed and any(e.dxf.layer in ("BRACKET_SCREWS_BELOW", "SCREW_HOLES") for e in self.cutout(part))
        return self.hang[part]

    def lift(self, part, thickness):
        return mechs.DRAWN - thickness if self.hangs(part) else 0.0

    def below(self, part, thickness, depth=1000.0):
        """The room a part takes below the board, seen from above. With a depth: only what is that close to the board."""
        thickness += self.lift(part, thickness)  # where the under side of the board is in the model
        step = self.file(part, ".step")
        # reading a STEP file is slow, so the result is kept until the file changes
        kept = ROOT / ".work/playfield" / f"{step.stem}-{int(step.stat().st_mtime)}-{thickness}-{depth}.wkt"
        key = part, depth
        if key not in self.cache and kept.exists():
            self.cache[key] = from_wkt(kept.read_text())
        if key not in self.cache:
            flat = []
            for solid in import_step(str(step)).solids():
                points, triangles = solid.tessellate(.3, .3)
                for t in triangles:
                    three = [points[i] for i in t]
                    if -thickness - depth < max(p.Z for p in three) < -thickness - .3:
                        flat.append(Polygon([(p.X, p.Y) for p in three]).buffer(.01))
            self.cache[key] = unary_union(flat).simplify(.2) if flat else Polygon()
            kept.parent.mkdir(parents=True, exist_ok=True)
            kept.write_text(self.cache[key].wkt)
        return self.cache[key]


    def above(self, part, low=5.0, high=22.0):
        """What a part has above the board at the height of a ball, seen from above."""
        flat = []
        for solid in import_step(str(self.file(part, ".step"))).solids():
            points, triangles = solid.tessellate(.3, .3)
            for t in triangles:
                three = [points[i] for i in t]
                if max(p.Z for p in three) > low and min(p.Z for p in three) < high:
                    flat.append(Polygon([(p.X, p.Y) for p in three]).buffer(.01))
        return unary_union(flat)


class Item:
    """One real part on the board."""

    def __init__(self, name, x, y, curves=(), below=Polygon(), near=Polygon(), nuts=Polygon(), note=""):
        self.name, self.x, self.y, self.note = name, x, y, note
        self.curves = list(curves)  # (layer, entity), already in place
        self.below, self.near, self.nuts = below, near, nuts  # all of it, only what is right under the board, and its T-nuts
        self.cuts = unary_union([shape(e) for layer, e in self.curves if layer in ("THROUGH", "POCKET_BELOW_7.5")])
        self.slab = lambda depth: near  # what is that close to the board, see place()
        self.passes = ()  # mechs that go over or under it
        self.part, self.at, self.mirror = "", Matrix44(), False  # the real part, and how its model is placed
        self.seats = []  # holes of a part that stands on the board, which the board has to have already
        self.under = None  # the spacer between it and the board
        self.kind = name.split()[0] if name.startswith("Post") else name  # what the 3D assembly calls it, see parts.toml
        self.lift = 0.0  # how much higher it hangs than its model says, as the board is thinner than the one it was drawn for
        self.turned_over, self.sticks_out = 0.0, False  # see parts.toml
        self.screws = [shape(e) for layer, e in self.curves if layer.startswith("SCREWS")]

    def __str__(self):
        return self.name


def place(hardware, thickness, name, part, x, y, turn, move=(0, 0), mirror=False, note="", screws="", under=None, leave=(), screws_top=(), on_top=0.0):
    m = Matrix44.translate(*move, 0) @ (Matrix44.scale(-1, 1, 1) if mirror else Matrix44()) @ turned(turn, x, y)
    if on_top:  # its model hangs below the board, but it stands on it, screwed through holes of the board
        item = Item(name, x, y, note=note)
        item.part, item.at, item.mirror, item.lift = part, m, mirror, on_top
        if hardware.file(part, "-cutout.dxf").exists():  # without one, it is screwed to something else than the board
            item.seats = [m.transform(e.dxf.center) for e in hardware.cutout(part) if e.dxf.layer == "BRACKET_SCREWS_BELOW"]
        return item
    curves = []
    for e in hardware.cutout(part):
        if e.dxf.layer in leave:
            continue
        if e.dxf.layer not in LAYERS:
            sys.exit(f"{part}: don't know what to do with layer {e.dxf.layer}")
        above = screws == "top" or e.dxftype() == "CIRCLE" and any(math.dist((e.dxf.center.x, e.dxf.center.y), p) < .3 for p in screws_top)
        e = e.copy()
        e.transform(m)
        if mirror and e.dxftype() == "CIRCLE":  # a mirrored circle is seen from below, with its center at -x
            e.dxf.center = e.ocs().to_wcs(e.dxf.center)
            e.dxf.discard("extrusion")
        if above and LAYERS[e.dxf.layer] == "SCREWS_BELOW":  # twist screws through the board, their heads in a recess
            for layer, size in zip(("THROUGH", "CBORE_1.3"), TWIST):
                hole = e.copy()
                hole.dxf.radius = size / 2
                curves.append((layer, hole))
            continue
        curves.append((LAYERS[e.dxf.layer], e))
    on_board = lambda flat: affine_transform(flat, rows(m))
    nuts = on_board(unary_union([Point(e.dxf.center.x, e.dxf.center.y).buffer(NUT) for e in hardware.cutout(part) if e.dxf.layer == "CUTOUT"]))
    if part.startswith("posts/"):  # what counts below a post is its nut, not the end of its screw
        item = Item(name, x, y, curves, nuts=nuts, note=note)
    else:
        item = Item(name, x, y, curves, *(on_board(hardware.below(part, thickness, d)) for d in (1000.0, NUT_DEPTH)), nuts, note)
        item.slab = lambda depth: on_board(hardware.below(part, thickness, depth))
    if under:  # a spacer between the board and the mech, which hangs that much lower
        flat = hardware.above(under["part"], -100, 100)
        flat = on_board(scale(flat, 1, -1, origin=(0, 0)) if under.get("flip") else flat)
        item.slab = lambda depth: on_board(hardware.below(part, thickness, max(depth - under["height"], .01))).union(flat)
        item.below, item.near, item.under = item.below.union(flat), item.slab(NUT_DEPTH), under
    item.part, item.at, item.mirror, item.lift = part, m, mirror, hardware.lift(part, thickness)
    return item


def fit(holes, spots):
    """Turn and shift that put the holes on the spots as well as possible."""
    n = len(holes)
    hx, hy, sx, sy = (sum(p[k] for p in ps) / n for ps in (holes, spots) for k in (0, 1))
    dot = sum((a - hx) * (c - sx) + (b - hy) * (d - sy) for (a, b), (c, d) in zip(holes, spots))
    cross = sum((a - hx) * (d - sy) - (b - hy) * (c - sx) for (a, b), (c, d) in zip(holes, spots))
    t = math.atan2(cross, dot)
    return math.degrees(t), sx - hx * math.cos(t) + hy * math.sin(t), sy - hx * math.sin(t) - hy * math.cos(t)


def build(table, hardware, spec, inserts, fixed):
    thickness = spec["board"]["thickness"]
    items, free, kinds = [], [], {}
    for s in spec["from_lotko"]:
        dx, dy = 0.0, 0.0
        if "hole" in s:
            h = next(e for e in hardware.cutout(s["part"]) if e.dxf.layer == s["hole"]).dxf.center
            dx, dy = -h.x, -h.y
        at = Matrix44.translate(dx, dy, 0) @ turned(s["turn"], *s["spot"])
        curves = [(LAYERS[e.dxf.layer], e.copy()) for e in hardware.cutout(s["part"]) if e.dxf.layer in s.get("add", ())]
        for _, e in curves:
            e.transform(at)
        items.append(Item(s["name"], *s["spot"], curves, *(affine_transform(hardware.below(s["part"], thickness, d), rows(at)) for d in (1000.0, NUT_DEPTH))))
        items[-1].part, items[-1].at, items[-1].lift = s["part"], at, hardware.lift(s["part"], thickness)
    for s in spec["mech"]:
        for names in s.get("fit", ()):
            holes = sorted(((e.dxf.center.x, e.dxf.center.y) for e in hardware.cutout(s["part"])), key=lambda p: math.hypot(*p))[:3]
            spots = [table.spot(n)[:2] for n in names]
            mirror = spots[0][0] > 0
            turn, x, y = fit([(-a, b) if mirror else (a, b) for a, b in holes], spots)
            items.append(place(hardware, thickness, f"{s['name']} {'right' if mirror else 'left'}", s["part"], x, y, turn, mirror=mirror))
        for at in s.get("at", [None] if "spot" in s else []):
            x, y, turn = table.spot(at) if at else (*s["spot"], 0)
            name = s["name"] if at is None or len(s["at"]) == 1 else f"{s['name']} {at}"
            x, y = (a + b for a, b in zip((x, y), s.get("shift", (0, 0))))
            args = dict(name=name, part=s["part"], x=x, y=y, move=s.get("move", (0, 0)), note=s.get("note", ""), screws=s.get("screws", ""), mirror=s.get("mirror", False), under=s.get("under"), leave=s.get("leave", ()), screws_top=s.get("screws_top", ()), on_top=s.get("on_top", 0.0))
            if s.get("free"):
                free.append((args, turn + s.get("turn", 0), s["free"]))
                kinds[name] = s.get("kind", s["name"])
            else:
                items.append(place(hardware, thickness, turn=turn + s.get("turn", 0), **args))
                items[-1].passes = s.get("passes", ())
                items[-1].kind = s.get("kind", s["name"])
                items[-1].turned_over, items[-1].sticks_out = s.get("turned_over", 0.0), s.get("sticks_out", False)
    for s in spec.get("wire_hole", ()):  # for the wires of what stands above the board
        items.append(Item(s["name"], *s["at"], [("THROUGH", Circle.new(dxfattribs={"center": s["at"], "radius": s.get("size", 12.7) / 2}))]))
    rail = spec["side_rails"]
    wide, long = rail["slot"]
    for side, at in ((-1, rail["slots_left"]), (1, rail["slots_right"])):  # the screws of the side rails
        for y in at:
            x, r, h = side * rail["slot_x"], wide / 2, (long - wide) / 2
            points = [(x + r * math.cos(t), y + z + r * math.sin(t)) for z, turn in ((h, 0), (-h, math.pi)) for t in (turn + math.pi * k / 16 for k in range(17))]
            slot = LWPolyline.new(dxfattribs={"flags": 1})
            slot.set_points(points, format="xy")
            items.append(Item(f"Side rail slot {'left' if side < 0 else 'right'} {round(y)}", x, y, [("THROUGH", slot)]))
            items[-1].passes = rail["slots_below"]
    gone = {n for s in spec["mech"] for n in s.get("replaces", ())}
    posts = {p["size"]: p["part"] for p in spec["post"] if "size" in p}
    named = {n: p for p in spec["post"] for n in p.get("at", ())}
    for n in sorted(set(named) - set(table.parts)):
        sys.exit(f"parts.toml names {n}, which is not in the table")
    for name in sorted(table.parts):
        if name.startswith("zCol_Rubber_Post") and name not in gone:
            size = round(table.parts[name]["size"]["x"])
            if size not in posts and name not in named:
                sys.exit(f"{name}: no post of size {size} in parts.toml")
            x, y, _ = table.spot(name)
            part = named[name]["part"] if name in named else posts[size]
            item = place(hardware, thickness, f"Post {name[-2:]}", part, x, y, 0)
            for dx, dy in named.get(name, {}).get("more_holes", ()):  # to move the post by hand
                more = place(hardware, thickness, item.name, part, x + dx, y + dy, 0)
                item.curves += more.curves
                item.cuts, item.nuts = item.cuts.union(more.cuts), item.nuts.union(more.nuts)
            items.append(item)
    # mechs that may point any way: the way that overlaps least, then the way with the most room. Twice, as they also see each other
    chosen, lights = {}, unary_union(list(inserts.values()))
    for _ in range(2):
        for args, first, step in free:
            others = [i for i in items if i.name != args["name"]]
            # a plate that hangs a bit below the board can pass a hole with a T-nut, so those holes don't count
            wall = unary_union([i.below if i.nuts.area else i.below.union(i.cuts) for i in others] + fixed)
            nuts = unary_union([i.nuts for i in others])
            flat = place(hardware, thickness, turn=0, **args)
            def score(turn):
                mine, near = (rotate(f, turn, origin=(args["x"], args["y"])) for f in (flat.below.union(flat.cuts), flat.near))
                overlap = mine.buffer(ROOM).intersection(wall).area + near.buffer(ROOM).intersection(nuts).area
                return round(overlap, 1), round(mine.buffer(ROOM).intersection(lights).area, 1), -round(min(mine.distance(wall), near.distance(nuts), mine.distance(lights), 15.0), 1), turn
            chosen[args["name"]] = best = min((first % step + k for k in range(0, 360, step)), key=score)
            items = others + [place(hardware, thickness, turn=best, **args)]
            items[-1].kind = kinds[args["name"]]
    return items, chosen


def groups(items, spec):
    """The group of each part in the 3D assembly: {name of the part: name of the group}"""
    out = {}
    for i in items:
        if not i.part:  # only a hole
            continue
        found = [g["name"] for g in spec["group"] if any(fnmatch.fnmatchcase(i.name, p) for p in g["parts"])]
        if len(found) != 1:
            sys.exit(f"{i.name} has to be in one [[group]] of parts.toml, and is in {len(found)}")
        out[i.name] = found[0]
    return out


def hardware_on(items, space, spec, up=False):
    """Flipper bats, at rest or up, the side rails, the backboard, and studs, sleeves and screws, see [[hardware]] in parts.toml: [(name, part, x, y, height, turn, flipped over, the item that it belongs to or None)]"""
    out, used = [], set()
    owner = {(round(e.dxf.center.x, 2), round(e.dxf.center.y, 2)): i.name for i in items for _, e in i.curves if e.dxftype() == "CIRCLE"}
    for i in items:
        if i.under:
            o, x = i.at.transform((0, 0, 0)), i.at.transform((1, 0, 0))
            out.append(("Spacer", i.under["part"], o.x, o.y, -spec["board"]["thickness"] - i.under["height"] / 2, math.atan2(x.y - o.y, x.x - o.x), i.under.get("flip", False), i.name))
    table = Table(spec["board"]["top_wall"])
    for s in spec["mech"]:
        for n in s["at"] if "bat" in s else ():  # the table's angles start at the back and go around to the right
            out.append(("Bat", s["bat"]["part"], *table.spot(n)[:2], s["bat"]["height"], math.radians(90 - table.parts[n]["end_angle" if up else "start_angle"]), False, s["name"]))
    x, y = spec["side_rails"]["middle"]
    out += [("Side rail", spec["side_rails"]["part"], x, y, 0.0, 0.0, False, None), ("Side rail", spec["side_rails"]["part"], -x, y, 0.0, math.pi, False, None)]
    out.append(("Backboard", spec["backboard"]["part"], 0.0, LENGTH / 2, -spec["board"]["thickness"], 0.0, False, None))
    for s in spec["hardware"]:
        lift = mechs.DRAWN - spec["board"]["thickness"] if s.get("below") else 0.0
        for i in items:
            if i.part in s.get("with", {}) and i.name not in s.get("but_not", ()) and i.name in s.get("only", [i.name]):
                o = i.at.transform((0, 0, 0))
                out.append((s["name"], s["part"], o.x, o.y, s["with"][i.part] + lift, math.pi if i.mirror else 0.0, i.mirror, i.name))  # a mirrored flat part is one flipped over
                used.add(i.part)
            if i.part in s.get("holes", ()) or i.part.startswith(tuple(s.get("holes_in_all", ["-"]))):
                heights = s["height"] if isinstance(s["height"], list) else [s["height"]]
                out += [(s["name"], s["part"], e.dxf.center.x, e.dxf.center.y, z + lift, 0.0, False, i.name) for layer, e in i.curves if layer == "THROUGH" and e.dxftype() == "CIRCLE" for z in heights
                        if ("size" not in s or abs(2 * e.dxf.radius - s["size"]) < .05) and ("near" not in s or math.dist((e.dxf.center.x, e.dxf.center.y), s["near"]) < 3)]
                out += [(s["name"], s["part"], p.x, p.y, z + lift, 0.0, False, i.name) for p in i.seats for z in heights]
                used.add(i.part)
            for p in s.get("points", {}).get(i.part, ()):  # where the part itself has its screws, for one that no hole of the board belongs to
                p = i.at.transform((*p, 0))
                out.append((s["name"], s["part"], p.x, p.y, i.lift + s["height"], 0.0, s.get("flip", False), i.name))
                used.add(i.part)
            if s.get("joints") and i.part.startswith("ramps/"):
                out += [(s["name"], s["part"], x, y, z + s["height"], 0.0, False, i.name) for x, y, z in joints(i.part)]
        out += [(s["name"], s["part"], e.dxf.center.x, e.dxf.center.y, s["height"], 0.0, False, owner.get((round(e.dxf.center.x, 2), round(e.dxf.center.y, 2)), s.get("of")))
                for e in space if e.dxf.layer == s.get("layer")]
    for n in sorted({n for s in spec["hardware"] for k in ("with", "holes", "points") for n in s.get(k, ())} - used):
        print(f"[[hardware]] names {n}, which is not on the board")
    return out


def joints(part):
    """Where screws hold a ball path to the ramp before it, on its floor."""
    sys.path.insert(0, str(ROOT / ".claude/skills/pinball-printed-ramps"))
    from ramp import Ramp
    r = Ramp(Path(part).name)
    j = r.spec.get("joint", {})
    spots = [r.beside(j["long"] / 2, off) for off in j.get("screws", [])]
    return [(float(x), float(y), r.level((x, y), j["long"] / 2)) for x, y in spots]


def rubbers(table, spec, where, group):
    """Writes a STEP file with the rubbers of each group of parts, in a folder. Gives the files as {group: file}, and the length around the bottom of the grooves for each of the big ones."""
    r, parts, solids, long = spec["rubbers"], {}, defaultdict(list), {}
    for p in spec["post"]:
        parts.update({n: p["part"] for n in p.get("at", ())})
    sizes = {p["size"]: p["part"] for p in spec["post"] if "size" in p}
    posts = {int(n[-3:]): (parts.get(n) or sizes[round(j["size"]["x"])], *table.spot(n)[:2]) for n, j in table.parts.items() if n.startswith("zCol_Rubber_Post")}
    for around in r["around"]:
        discs = [(posts[n][1], posts[n][2], r["groove"][posts[n][0]]) for n in around]
        mx, my = (sum(d[k] for d in discs) / len(discs) for k in (0, 1))
        discs.sort(key=lambda d: math.atan2(d[1] - my, d[0] - mx))
        for extra in (0.0, r["thick"] / 2):  # along the grooves, and through the middle of the rubber
            touch = []  # for each side: the way it faces, and where it touches both posts
            for (ax, ay, ar), (bx, by, br) in zip(discs, discs[1:] + discs[:1]):
                d = math.hypot(bx - ax, by - ay)
                ux, uy, s = (bx - ax) / d, (by - ay) / d, (ar - br) / d
                c = math.sqrt(1 - s * s)
                n = ux * s + uy * c, uy * s - ux * c
                touch.append((n, *((x + n[0] * (q + extra), y + n[1] * (q + extra)) for x, y, q in ((ax, ay, ar), (bx, by, br)))))
            edges = []
            for k, (n, a, b) in enumerate(touch):
                m, start, _ = touch[(k + 1) % len(touch)]
                x, y, q = discs[(k + 1) % len(discs)]
                turn = (math.atan2(m[1], m[0]) - math.atan2(n[1], n[0])) % math.tau / 2 + math.atan2(n[1], n[0])
                edges += [Edge.make_line((*a, r["height"]), (*b, r["height"])), Edge.make_three_point_arc(
                    (*b, r["height"]), (x + math.cos(turn) * (q + extra), y + math.sin(turn) * (q + extra), r["height"]), (*start, r["height"]))]
            wire = Wire(edges)
            name = "Rubber " + " ".join(f"{n:02}" for n in around)
            if not extra:
                long[name] = wire.length
        solid = Solid.sweep(Wire.make_circle(r["thick"] / 2, Plane(wire @ 0, z_dir=wire % 0)), path=wire)
        solid.label = name
        solids[group[f"Post {around[0]:02}"]].append(solid)
    ring = r["ring"]
    for n, (part, x, y) in sorted(posts.items()):
        if part == ring["part"]:
            torus = Solid.make_torus((ring["inside"] + ring["thick"]) / 2, ring["thick"] / 2, Plane((x, y, ring["height"])))
            torus.label = f"Ring {n:02}"
            solids[group[f"Post {n:02}"]].append(torus)
    where.mkdir(parents=True, exist_ok=True)
    files = {}
    for name, own in solids.items():
        files[name] = where / f"rubbers-{name.lower().replace(' ', '-')}.step"
        export_step(Compound(children=own), str(files[name]))
    return files, long


def rows(m):
    o, i, j = (m.transform((*p, 0)) for p in ((0, 0), (1, 0), (0, 1)))
    return [i.x - o.x, j.x - o.x, i.y - o.y, j.y - o.y, o.x, o.y]


def rails(spec):
    """The side rails, seen from above."""
    (x, y), (wide, long, _) = spec["side_rails"]["middle"], spec["side_rails"]["size"]
    return [box(m - wide / 2, y - long / 2, m + wide / 2, y + long / 2) for m in (-x, x)]


def under_rails(table, spec):
    """Guides, blocks and ramps of the table that go more than 1 mm into a side rail, or that pass less than a ramp's floor above it:
    [(name, mm, from y, to y, height above the rail or None)]"""
    out, gone, high = [], {n for s in spec["mech"] for n in s.get("replaces", ())}, spec["side_rails"]["size"][2]
    for n in [n for k in ("guides", "blocks", "ramps") for n in spec[k]["parts"] if n not in gone]:
        j, ramp = table.parts[n], table.parts[n]["$type"] == "ramp"
        line = table.line(n, not ramp)
        if len(line) < 2:
            continue
        wide = [max(j.get(k, 1), 1) * UNIT / 2 for k in ("width_bottom", "width_top")]
        area = Polygon(tapered(line, *wide) if ramp else line).buffer(0)
        for rail in rails(spec):
            part = area.intersection(rail)
            if part.area < 1 or (deep := part.bounds[2] - part.bounds[0]) < 1:
                continue
            room = None
            if ramp:  # its floor climbs evenly along its middle
                way = LineString(line)
                along = [way.project(Point(p), normalized=True) for g in getattr(part, "geoms", [part]) for p in g.exterior.coords]
                room = min(j["height_bottom"] + (j["height_top"] - j["height_bottom"]) * t for t in along) * UNIT - high
            elif j["height_bottom"] * UNIT > high:
                continue
            if room is None or room < RAMP_FLOOR:
                out.append((n, deep, part.bounds[1], part.bounds[3], room))
    return out


def forgotten(table, spec):
    """Parts of the table that the ball can touch, or that do something, and that parts.toml doesn't mention."""
    known = {n for s in spec["mech"] for k in ("at", "replaces") for n in s.get(k, ())} | {n for s in spec["mech"] for f in s.get("fit", ()) for n in f}
    known |= {n for k in ("guides", "ramps", "blocks") for n in spec[k]["parts"]} | {n for v in spec["not_on_playfield"].values() for n in v}
    for n in sorted(known - set(table.parts)):
        sys.exit(f"parts.toml names {n}, which is not in the table")
    acts = {"flipper", "kicker", "spinner", "bumper", "gate", "plunger", "trigger"}
    return [n for n, j in sorted(table.parts.items()) if n not in known and not n.startswith("zCol_Rubber_")
            and n not in {m["at"] for m in spec.get("missing", [])} and (j.get("collidable") or j["$type"] in acts)]


def changed(table, spec, seen):
    """Parts of the table that we have drawn a real part for by hand, and that have changed since: the drawing doesn't follow by itself. Also what
    is new or gone. With seen: the table is right as it is now, from here on."""
    names = sorted({n for s in spec["mech"] for n in s.get("replaces", ())} | set(spec["ramps"]["parts"]))
    keys = ("center", "position", "dragpoints", "height_bottom", "height_top", "width_bottom", "width_top", "size")
    digest = lambda j: hashlib.sha1(json.dumps({k: [(p["center"], p["position_z"], p["smooth"]) for p in j[k]] if k == "dragpoints" else j[k] for k in keys if k in j}, sort_keys=True).encode()).hexdigest()[:10]
    now, file = {n: digest(table.parts[n]) for n in names}, HERE / "table-seen.json"
    if seen or not file.exists():
        file.write_text(json.dumps(now, indent=1) + "\n", encoding="utf-8", newline="\n")
    was = json.loads(file.read_text(encoding="utf-8"))
    return [n for n in sorted(set(now) | set(was)) if now.get(n) != was.get(n)]


def groove(lane, board):
    """The outer edge of the shooter lane's groove, rounding included, from the front edge of the board and back."""
    r, x = lane["rounding"], lane["middle"]
    at_lane = board.intersection(LineString([(x, -LENGTH), (x, LENGTH)]))
    front = at_lane.bounds[1]
    side = []
    for k in range(41):
        half = lane["width"] / 2 * (1 - k / 40)
        side.append((math.sqrt((half + r) ** 2 - r * r), front + lane["length"] * k / 40))
    return [(x + a, y) for a, y in side] + [(x - a, y) for a, y in side[-2::-1]]


def missed(items, table, spec, hardware):
    """Rollovers that a ball can pass without pushing the wire down far enough: (name, room left and right for the middle of the ball)."""
    replaced = {n for s in spec["mech"] for n in s.get("replaces", ())}
    walls = [LineString(table.line(n, False)).buffer(max(table.parts[n].get("width_bottom", 0) * UNIT / 2, .1)) for n in spec["guides"]["parts"] if n not in replaced] + rails(spec)
    for name, j in table.parts.items():
        if name.startswith("zCol_Rubber_Post"):
            walls.append(Point(table.spot(name)[:2]).buffer(j["size"]["x"] * UNIT / 2))
        elif j["$type"] == "surface" and j.get("collidable") and j["height_bottom"] < 25 and j["height_top"] > 10:
            walls.append(Polygon(table.line(name, True)).buffer(0))
    walls += [affine_transform(hardware.above(i.part), rows(i.at)) for i in items if i.part.startswith(("lane-guides/", "guides/"))]
    walls = unary_union(walls)
    reach = math.sqrt(BALL ** 2 - (BALL - WIRE + PUSH) ** 2)  # how far beside the wire the middle of the ball may be
    out = []
    for i in items:
        if i.part == "switches/SP-SW-002":
            here = i.at.transform((0, 0, 0))
            room = []
            for side in (-100, 100):
                there = i.at.transform((side, 0, 0))
                hit = LineString([(here.x, here.y), (there.x, there.y)]).intersection(walls)
                room.append((100 if hit.is_empty else Point(here.x, here.y).distance(hit)) - BALL)
            out.append((i.name, *room, reach))
    return out


def problems(items, board, fixed, ours_not, inserts):
    """What doesn't fit: (kind, a, b, mm of wood or room, negative is how deep they overlap)."""
    out = []
    names = list(inserts)
    for k, name in enumerate(names):
        for other in names[k + 1:]:
            if inserts[name].distance(inserts[other]) < WALL - .05:
                out.append(("two inserts", name, other, inserts[name].distance(inserts[other])))
    for name, shape_ in inserts.items():  # an insert may have a mech below it, if that leaves enough height for its light
        for i in items:
            for kind, other, room in (("insert and cut", i.cuts, WALL), ("insert and T-nut", i.nuts, 0.0), ("insert and mech", i.below, ROOM)):
                if not other.is_empty and (shape_.distance(other) < room or shape_.intersection(other).area > 1):
                    if kind == "insert and mech":
                        height = next((d for d in HEIGHTS if shape_.intersection(i.slab(d)).area > 1), None)
                        if not height:  # far enough below it
                            continue
                        kind += f", with less than {height} mm of height for the light"
                    out.append((kind, name, i, shape_.distance(other) or -min_width(shape_.intersection(other))))
    for k, a in enumerate(items):
        if not a.cuts.is_empty:
            if not board.contains(a.cuts):
                out.append(("off the board", a, None, 0))
            elif board.exterior.distance(a.cuts) < WALL and not a.name.startswith("Side rail slot"):  # 2.7 mm of wood, as on LotKO's board. The rail itself holds it
                out.append(("near the edge", a, None, board.exterior.distance(a.cuts)))
            for f in fixed:
                if a.cuts.distance(f) < WALL:
                    out.append(("cuts", a, "LotKO's cuts or the shooter lane", a.cuts.distance(f)))
        if a.name not in ours_not:
            left, _, right, _ = a.below.bounds if not a.below.is_empty else (0, 0, 0, 0)
            if max(-left, right) > board.bounds[2] and not a.sticks_out:
                out.append(("mechs", a, "the side of the cabinet", board.bounds[2] - max(-left, right)))
            for f in fixed:
                if not a.below.is_empty and a.below.distance(f) < ROOM:
                    out.append(("mechs", a, "LotKO's cuts", a.below.distance(f) or -min_width(a.below.intersection(f))))
        for b in items[k + 1:]:
            if not a.cuts.is_empty and not b.cuts.is_empty and a.cuts.distance(b.cuts) < WALL:
                out.append(("cuts", a, b, a.cuts.distance(b.cuts)))
            if a.name in b.passes or b.name in a.passes:
                continue
            for kind, p, q, room in (("mechs", a.below, b.below, ROOM), ("T-nut and mech", a.nuts, b.near, ROOM),
                                     ("T-nut and mech", a.near, b.nuts, ROOM), ("two T-nuts", a.nuts, b.nuts, 0.0)):
                if not p.is_empty and not q.is_empty and (p.distance(q) < room or p.intersection(q).area > 1):
                    out.append((kind, a, b, p.distance(q) or -min_width(p.intersection(q))))
            for p, q in ((a, b), (b, a)):
                if q.cuts.intersection(p.below).area > 1 and (q.below.is_empty or a.below.distance(b.below) >= ROOM) and q.nuts.is_empty:
                    out.append(("mechs", p, f"the cut of {q}", -min_width(q.cuts.intersection(p.below))))
                if any(s.distance(q.cuts) < 1 for s in p.screws if not q.cuts.is_empty):
                    out.append(("screw in a cut", p, q, 0))
    return out


def lights(items, inserts):
    """Every insert gets a light board that touches nothing: {name: board}, and those that can't: [(name, why)]."""
    busy = unary_union([g for i in items for g in (i.slab(HEIGHTS[-1]), i.cuts, i.nuts) if not g.is_empty])
    free = {}
    for name, area in inserts.items():
        c = area.centroid
        boards = (translate(rotate(LIGHT, turn, origin=(0, 0)), c.x, c.y) for turn in range(0, 360, 10))
        free[name] = [b for b in boards if b.distance(busy) >= 1]
    out = [(name, "a mech is in the way") for name in free if not free[name]]
    left, boards = [name for name in free if free[name]], {}
    while left:  # the one with the least choice first, and each takes what bothers the others least
        name = min(left, key=lambda n: len(free[n]))
        left.remove(name)
        if not free[name]:
            out.append((name, "the boards of other inserts are in the way"))
            continue
        near = [n for n in left if inserts[n].distance(inserts[name]) < 60]
        boards[name] = board = min(free[name], key=lambda b: sum(o.intersects(b) for n in near for o in free[n]))
        for n in near:
            free[n] = [o for o in free[n] if o.distance(board) >= .5]
    return boards, out


def tapered(line, first, last):
    """The outline of a ramp around its middle line, with half its width at both ends."""
    whole, done, left, right = LineString(line).length, 0.0, [], []
    for k, (x, y) in enumerate(line):
        a, b = line[max(k - 1, 0)], line[min(k + 1, len(line) - 1)]
        done += math.dist(line[k - 1], (x, y)) if k else 0
        half, d = first + (last - first) * done / whole, math.dist(a, b)
        nx, ny = (a[1] - b[1]) / d * half, (b[0] - a[0]) / d * half
        left.append((x + nx, y + ny)), right.append((x - nx, y - ny))
    return left + right[::-1]


def min_width(area):
    box = area.minimum_rotated_rectangle
    if box.geom_type != "Polygon":
        return 0.0
    c = list(box.exterior.coords)
    return min(math.dist(c[0], c[1]), math.dist(c[1], c[2]))


def options(doc, more=()):
    ap = argparse.ArgumentParser(description=doc, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--hardware", type=Path, default=ROOT.parent / "pinball-hardware", help="the pinball-hardware repo")
    ap.add_argument("--seen", action="store_true", help="the parts drawn by hand match the table as it is now: remember that")
    for name, text in more:
        ap.add_argument(name, action="store_true", help=text)
    a = ap.parse_args()
    if not a.hardware.is_dir():
        sys.exit(f"{a.hardware} not found: get the pinball-hardware repo, or say where it is with --hardware")
    return a


def draw(a):
    """Makes the drawing. Gives the parts on the board, the drawing and the parts list."""
    spec = tomllib.loads((HERE.parent / "parts.toml").read_text(encoding="utf-8"))
    if old := mechs.not_following():
        sys.exit("made for a board of another thickness, run physical/parts/make_parts.py first: " + ", ".join(f for f, *_ in old))
    for s in spec["mech"]:
        if "under" in s:  # the spacer that brings the bearing of a flipper level with the top of the board
            s["under"]["height"] = spec["board"]["bearing"] - spec["board"]["thickness"]
    table = Table(spec["board"]["top_wall"])
    if left := forgotten(table, spec):
        sys.exit("not in parts.toml: " + ", ".join(left))

    doc = ezdxf.readfile(HERE / "lotko-board.dxf")
    space = doc.modelspace()
    for name, (color, *_) in STYLE.items():
        (doc.layers.get(name) if name in doc.layers else doc.layers.add(name)).color = color
    outline = Polygon(next(iter(joined([e for e in space if e.dxf.layer == "BOARD"]))))
    fixed = [Polygon(p) for p in joined([e for e in space if e.dxf.layer == "THROUGH"])]
    lane = groove(spec["shooter_lane"], outline)
    fixed.append(Polygon(lane))

    moved = spec["inserts"]["shift"]
    inserts = {n: translate(area, *moved.get(n, (0, 0))) for n, area in table.inserts()}
    left, bottom, right, top = outline.bounds
    sides = [box(left - 300, bottom, left, top), box(right, bottom, right + 300, top)]  # of the cabinet
    hardware = Hardware(a.hardware)
    items, chosen = build(table, hardware, spec, inserts, fixed + sides)
    mark = lambda layer, points, close: space.add_lwpolyline(points, close=close, dxfattribs={"layer": layer})
    mark("CARVE_SHOOTER_LANE", lane, True)
    mark("CARVE_SHOOTER_LANE", [(spec["shooter_lane"]["middle"], y) for y in (lane[0][1], lane[40][1])], False)
    gone = {n for m in spec["mech"] for n in m.get("replaces", [])}  # a real part is there now
    for n in [n for n in spec["guides"]["parts"] if n not in gone]:
        mark("MARK_GUIDES", table.line(n, False), False)
    for n in [n for n in spec["blocks"]["parts"] if n not in gone]:
        area = Polygon(table.line(n, True)).buffer(0).intersection(box(*outline.bounds))
        for g in getattr(area, "geoms", [area]):
            mark("MARK_BLOCKS", list(g.exterior.coords), True)
    for n in spec["ramps"]["parts"]:
        j = table.parts[n]
        if len(line := table.line(n, False)) > 1:
            mark("MARK_RAMPS", tapered(line, *(max(j[k], 1) * UNIT / 2 for k in ("width_bottom", "width_top"))), True)
            over = max(y for x, y in tapered(line, j["width_bottom"] * UNIT / 2, j["width_top"] * UNIT / 2)) - LENGTH / 2
            if over > 0:
                print(f"{n} sticks {over:.1f} mm over the top of the board")
    for rail in rails(spec):
        mark("MARK_RAILS", list(rail.exterior.coords), True)
    text = lambda s, x, y, h=2.5: space.add_text(s, height=h, dxfattribs={"layer": "TEXT"}).set_placement((x + 4, y + 2))
    for i in items:
        for layer, e in i.curves:
            e.dxf.layer = layer
            space.add_foreign_entity(e) if e.doc is not doc else space.add_entity(e)
        for g in getattr(i.below, "geoms", [i.below]):
            if not g.is_empty and not i.name.startswith("Post"):
                mark("MARK_MECHS", list(g.exterior.coords), True)
        text(i.name, i.x, i.y, 1.8 if i.name.startswith("Post") else 2.5)
    for name, area in inserts.items():
        mark("MARK_INSERTS", list(area.exterior.coords), True)
        text(name, area.centroid.x - 10, area.centroid.y - 3, 1.8)
    boards, dark = lights(items, inserts)
    for board in boards.values():
        mark("MARK_LIGHTS", list(board.exterior.coords), True)
    for m in spec.get("missing", []):
        x, y, _ = table.spot(m["at"])
        for d in ((8, 0), (0, 8)):
            mark("MARK_MISSING", [(x - d[0], y - d[1]), (x + d[0], y + d[1])], False)
        text(m["name"], x, y)
    doc.saveas(HERE / "playfield.dxf")
    paper(space, HERE / "playfield.pdf")

    print("Turned to where they have the most room: " + ", ".join(f"{k} {v:.0f}" for k, v in chosen.items()))
    for i in items:
        if i.note:
            print(f"{i.name}: {i.note}")
    groups = defaultdict(list)
    for kind, p, q, size in problems(items, outline, fixed, {s["name"] for s in spec["from_lotko"]}, inserts):
        groups[kind].append(f"  {p} / {q}: {size:.1f}" if q else f"  {p}: {size:.1f}")
    print("\nDoesn't fit yet, in mm. Negative: that much overlap")
    for kind, lines in groups.items():
        print(f"{kind}:", *lines, sep="\n")
    holes = [e.dxf.center for e in space if e.dxftype() == "CIRCLE" and e.dxf.layer == "THROUGH"]
    if missing := [(i, p) for i in items for p in i.seats if min(math.dist((p.x, p.y), (h.x, h.y)) for h in holes) > .4]:
        print("no hole in the board for a screw:", *(f"  {i}: at {p.x:.1f}, {p.y:.1f}" for i, p in missing), sep="\n")
    if low := under_rails(table, spec):
        print("in the way of a side rail:", *(f"  {n}: {deep:.1f}, from y {a:.0f} to {b:.0f}" + (f", {room:.1f} above it" if room and room > 0 else "") for n, deep, a, b, room in low), sep="\n")
    waiting = [m["name"] for m in spec.get("missing", [])] + [f"{', '.join(names)}: {why}" for why, names in spec["not_on_playfield"].items() if "no mech yet" in why]
    if waiting:
        print("\nIN THE TABLE, BUT NOT ON THE REAL BOARD YET:", *(f"  {w}" for w in waiting), sep="\n")
    if moved_since := changed(table, spec, a.seen):
        print("\nCHANGED IN THE TABLE since its real part was drawn by hand. Compare them, then run make.py --seen:", *(f"  {n}" for n in moved_since), sep="\n")
    if dark:
        print("no room for a light board:", *(f"  {name}: {why}" for name, why in dark), sep="\n")
    print("\nRoom beside the wire of a rollover, for the middle of the ball, in mm:")
    for name, one, other, reach in missed(items, table, spec, hardware):
        print(f"  {name}: {one:.1f} and {other:.1f}" + (f"  A BALL CAN MISS IT, more than {reach:.1f}" if max(one, other) > reach else ""))
    return items, space, spec


def joined(entities):
    """Loose curves, joined to closed ones."""
    ends = []
    for e in entities:
        points = [(v.x, v.y) for v in ezpath.make_path(e).flattening(.05)]
        if math.dist(points[0], points[-1]) < .01 and len(points) > 2:
            yield points
        else:
            ends.append(points)
    while ends:
        run = ends.pop()
        while math.dist(run[0], run[-1]) > .02:
            for k, p in enumerate(ends):
                if math.dist(run[-1], p[0]) < .02 or math.dist(run[-1], p[-1]) < .02:
                    run += (p if math.dist(run[-1], p[0]) < .02 else p[::-1])[1:]
                    ends.pop(k)
                    break
            else:
                sys.exit("a curve of lotko-board.dxf is not closed")
        yield run


def paper(space, out):
    """The whole drawing on one page, at full size."""
    mm = 72 / 25.4
    margin, w, h = 20, 514.35 + 40, LENGTH + 75
    c = canvas.Canvas(str(out), pagesize=(w * mm, h * mm), invariant=1)
    c.setTitle("Violet Core playfield, full size")
    c.scale(mm, mm)
    c.translate(w / 2, margin + LENGTH / 2)
    order = list(STYLE)[::-1]
    for e in sorted(space, key=lambda e: order.index(e.dxf.layer)):
        _, color, width, _ = STYLE[e.dxf.layer]
        c.setStrokeColor(HexColor(color)), c.setFillColor(HexColor(color)), c.setLineWidth(width)
        if e.dxftype() == "TEXT":
            c.setFont("Helvetica", e.dxf.height)
            c.drawString(e.dxf.insert.x, e.dxf.insert.y, e.dxf.text)
            continue
        points = [(v.x, v.y) for v in ezpath.make_path(e).flattening(.05)]
        p = c.beginPath()
        p.moveTo(*points[0])
        for q in points[1:]:
            p.lineTo(*q)
        c.drawPath(p)
    # ruler and key, above the board
    y = LENGTH / 2 + 12
    c.setStrokeColor(HexColor("#000000")), c.setFillColor(HexColor("#000000")), c.setLineWidth(.3), c.setFont("Helvetica", 4)
    c.line(-250, y, -50, y)
    for k in range(21):
        c.line(-250 + 10 * k, y, -250 + 10 * k, y + (4 if k % 5 == 0 else 2))
    c.drawString(-250, y + 7, "This line is 200 mm. Print at 100%, without fitting to the page, and measure it first.")
    c.setFont("Helvetica", 3.5)
    for k, (color, width, what) in enumerate((s[1:] for s in STYLE.values() if s[3])):
        x, z = -30 + 145 * (k // 7), y + 30 - 5 * (k % 7)
        c.setStrokeColor(HexColor(color)), c.setLineWidth(max(width, .4))
        c.line(x, z + 1, x + 10, z + 1)
        c.drawString(x + 13, z, what)
    c.save()


if __name__ == "__main__":
    draw(options(__doc__))
