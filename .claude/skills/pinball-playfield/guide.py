# /// script
# requires-python = "==3.12.*"
# dependencies = ["build123d==0.15.0", "ezdxf==1.4.5", "shapely==2.1.2", "reportlab==4.4.4", "numpy", "scipy", "trimesh", "rtree", "embreex", "manifold3d", "networkx"]
# ///
"""Draws and checks a printed ball guide for stage 1, from its draft.toml. See guides.md beside this file.

  uv run .claude/skills/pinball-playfield/guide.py plan  GUIDE...           length, box, how far its ball side is from the table's, and how far apart its screws are
  uv run .claude/skills/pinball-playfield/guide.py same  GUIDE...           whether the .sc file is still what the draft draws: before you change the draft of a guide that is drawn already
  uv run .claude/skills/pinball-playfield/guide.py draw  GUIDE [--again]    the .sc file, its STL and its STEP
  uv run .claude/skills/pinball-playfield/guide.py check GUIDE...           the printed shape, and what it comes close to
  uv run .claude/skills/pinball-playfield/guide.py look  GUIDE...           pictures from both sides, in .work/guides

GUIDE is a folder in physical/parts/guides. Everything is in mm, on the board: 0,0 is its middle, up is away from the player."""
import argparse
import json
import math
import shutil
import subprocess
import sys
import tomllib
from pathlib import Path

import numpy as np

ROOT = Path(__file__).resolve().parents[3]
sys.path[:0] = [str(ROOT / ".claude/skills/pinball-printed-ramps"), str(ROOT / "physical/playfield")]
import ramp  # noqa: E402  the path of lines and arcs is the same as for a ramp

GUIDES = ROOT / "physical/parts/guides"
HIGH, THICK = 27.9, 3.0              # as high as LotKO's steel guides, thicker as it is plastic
FOOT, SLOT, TRAVEL = 5.0, 4.2, 3.0   # thickness of a foot, width of its slot for a #6 screw, and how far the guide can move each way
OUT, INSIDE, RIB = 8.6, 5.3, 2.6     # from the back of the wall to the middle of the slot, from there to a rib (a 9.5 mm washer fits), thickness of a rib
REACH = OUT + TRAVEL + SLOT / 2 + 3.5  # how far a foot goes behind the wall
STRIP = 8.0                          # how far the strip along the bottom goes behind the wall
SEAT = 3.175                         # height of a foot below a hex spacer: 1/8 in, so foot and a standard spacer make a standard height again
OVERSIZE = 5.5                       # hole in the board for an M3 from below that lets the guide move about 1 mm


class Guide:
    def __init__(self, name):
        self.name, self.folder = name, GUIDES / name
        self.spec = tomllib.loads((self.folder / "draft.toml").read_text(encoding="utf-8"))
        self.sc, self.stl, self.step = (self.folder / f"{name}{e}" for e in (".sc", ".stl", ".step"))
        p = self.spec["path"]
        self.start, self.heading, self.moves = p["start"], math.radians(p["heading"]), p["moves"]
        self.back = 1 if p["ball"] == "right" else -1  # the side of the path that the plastic is on, 1 is left
        self.runs, (x, y), h, s = [], self.start, self.heading, 0.0
        for kind, *v in self.moves:
            long = v[0] if kind == "line" else v[0] * abs(math.radians(v[1]))
            self.runs.append((s, long, x, y, h, 0.0 if kind == "line" else math.copysign(1 / v[0], v[1])))
            (x, y), h = ramp.Ramp.on(self.runs[-1], long)
            s += long
        self.long = s

    at, on = ramp.Ramp.at, staticmethod(ramp.Ramp.on)

    def behind(self, s, d, along=0.0):
        """A place this far behind the ball side."""
        (x, y), (ux, uy) = self.at(s)
        return x - self.back * d * uy + along * ux, y + self.back * d * ux + along * uy

    def holes(self):
        s = self.spec
        out = [("SCREWS_TOP", *self.behind(f["at"], THICK + OUT), 3.8) for f in s.get("foot", [])]
        out += [("SCREWS_TOP", *f["at"], 3.8) for f in s.get("slot", [])]
        out += [("POST_HOLE", *self.behind(f["at"], THICK + 5.5), OVERSIZE) for f in s.get("block_foot", [])]
        return [(k, float(x), float(y), d) for k, x, y, d in out + [("POST_HOLE", *p, OVERSIZE if s.get("loose") else 3.4) for p in s.get("from_below", [])]]

    def plan(self):
        import make
        from shapely.geometry import LineString, Point
        spec = tomllib.loads((ROOT / "physical/parts.toml").read_text(encoding="utf-8"))
        table = make.Table(spec["board"]["top_wall"])
        line = LineString([p for n in self.spec["table"] for p in table.line(n, False)])
        way = [self.at(s)[0] for s in np.arange(0, self.long, 1.0)]
        off = [Point(p).distance(line) for p in way]
        half = table.parts[self.spec["table"][0]].get("width_bottom", 0) * make.UNIT / 2  # a wall of the table has none: its outline is the ball side
        k = int(np.argmax(np.abs(np.array(off) - half)))
        print(f"\n{self.name}: {self.long:.0f} mm long, from {way[0][0]:.1f}, {way[0][1]:.1f} to {way[-1][0]:.1f}, {way[-1][1]:.1f}. Ball side within {abs(off[k] - half):.1f} mm of the table's, worst at {way[k][0]:.0f}, {way[k][1]:.0f}")
        holds = sorted([f["at"] for key in ("foot", "block_foot", "seat") for f in self.spec.get(key, [])] + [min(np.arange(0, self.long, 1.0), key=lambda s: math.dist(self.at(s)[0], p)) for p in self.spec.get("from_below", [])])
        print("  held at", [round(float(h)) for h in holds], "gaps", [round(float(b - a)) for a, b in zip([0, *holds], [*holds, self.long])])

    def commands(self):
        out, s, body = [], self.spec, self.spec["name"]
        do = lambda c, **p: out.append({"command": c, "params": p})
        par = lambda n, v, text: do("parameters.add", name=n, expression=f"{v} mm", comment=text)
        P = lambda q: [round(float(v), 5) for v in q]
        par("High", s.get("high", HIGH), "top of the guide above the board" + ("" if "high" in s else ", the same as a steel one")), par("Foot", FOOT, "thickness of the feet")
        par("SlotR", SLOT / 2, "half the width of a slot, for a #6 wood screw")

        def along(d, a, b):
            """Lines and arcs this far behind the ball side, from a to b along the path."""
            for r in self.runs:
                lo, hi = max(a, r[0]), min(b, r[0] + r[1])
                if hi - lo > .01:
                    p, m, q = (P(self.behind(lo + (hi - lo) * t, d)) for t in (1e-9, .5, 1 - 1e-9))
                    do("sketch.arc.three_point", start=p, through=m, end=q) if r[5] else do("sketch.line", points=[p, q])
        do("sketch.create", plane="XY", name="Outline")
        along(0.0, 0.0, self.long), along(THICK, 0.0, self.long)
        for end, out_ in ((0.0, -1), (self.long, 1)):  # round ends, as a ball may hit them
            do("sketch.arc.three_point", start=P(self.behind(end, 0)), through=P(self.behind(end, THICK / 2, out_ * THICK / 2)), end=P(self.behind(end, THICK)))
        do("sketch.finish")
        do("solid.extrude", sketch="Outline", distance="High", name="Wall", operation="new", body_name=body)

        def block(name, corners, high, bottom=0.0, op="join"):
            do("sketch.create", plane="XY", offset=f"{bottom} mm", name=name)
            do("sketch.line", points=[P(c) for c in corners], closed=True), do("sketch.finish")
            do("solid.extrude", distance=high if isinstance(high, str) else f"{high} mm", name=name, operation=op, targets=[body])
        for b in s.get("solid", []):
            block(b["name"], b["corners"], b.get("high", "High"))

        for t in s.get("strip", []):  # along the bottom of its back: makes the wall much stiffer between the feet
            a, b = t["from"], t["to"]
            do("sketch.create", plane="XY", name=t["name"])
            along(THICK - 1, a, b), along(THICK + STRIP, a, b)
            for e in (a, b):
                do("sketch.line", points=[P(self.behind(e, THICK - 1)), P(self.behind(e, THICK + STRIP))])
            do("sketch.finish")
            do("solid.extrude", sketch=t["name"], distance="Foot", name=t["name"], operation="join", targets=[body])

        def ribs(name, a, reach, foot, half, top=24.0):
            for k, side in enumerate((-1, 1)):
                ux, uy = self.at(a)[1]
                nx, ny = -self.back * uy, self.back * ux
                t = np.array([ny, -nx])  # the way it gets extruded
                o = np.array(self.behind(a, 0)) + np.array([ux, uy]) * side * (half + RIB / 2) - t * RIB / 2
                do("sketch.create", plane=dict(origin=[*P(o), 0], x_dir=[*P((nx, ny)), 0], y_dir=[0, 0, 1]), name=f"{name} rib {k + 1}")
                do("sketch.line", points=[[THICK - 1.3, foot - 1.2], [THICK + reach - .4, foot - 1.2], [THICK + reach - .4, foot + .4], [THICK, top], [THICK - 1.3, top]], closed=True), do("sketch.finish")
                do("solid.extrude", distance=f"{RIB} mm", name=f"{name} rib {k + 1}", operation="join", targets=[body])
        def slot(name, q):
            do("sketch.create", plane="XY", offset="-1 mm", name=name)
            do("sketch.line", points=[P(q[0]), P(q[1])]), do("sketch.arc.three_point", start=P(q[1]), through=P(q[2]), end=P(q[3]))
            do("sketch.line", points=[P(q[3]), P(q[4])]), do("sketch.arc.three_point", start=P(q[4]), through=P(q[5]), end=P(q[0])), do("sketch.finish")
            do("solid.extrude", distance="Foot + 2 mm", name=name, operation="cut", targets=[body])

        for f in s.get("foot", []):  # a wood screw with a washer from above, in a slot across the guide
            a, w = f["at"], INSIDE + RIB + .5  # a little wider than its ribs: faces in one plane are hard on the boolean
            block(f["name"], [self.behind(a, THICK - 1.5, -w), self.behind(a, THICK - 1.5, w), self.behind(a, THICK + REACH, w), self.behind(a, THICK + REACH, -w)], "Foot")
            ribs(f["name"], a, REACH, FOOT, INSIDE, f.get("rib", 24.0))
            c, r = THICK + OUT, SLOT / 2
            slot(f["name"] + " slot", [self.behind(a, c - TRAVEL, -r), self.behind(a, c + TRAVEL, -r), self.behind(a, c + TRAVEL + r), self.behind(a, c + TRAVEL, r), self.behind(a, c - TRAVEL, r), self.behind(a, c - TRAVEL - r)])
        for f in s.get("slot", []):  # the same, in the floor of a hollow guide. turn is the way it can move, 0 is left and right
            x, y, t, r = *f["at"], math.radians(f.get("turn", 0)), SLOT / 2
            slot(f["name"], [(x + u * math.cos(t) - v * math.sin(t), y + u * math.sin(t) + v * math.cos(t)) for u, v in ((-TRAVEL, -r), (TRAVEL, -r), (TRAVEL + r, 0), (TRAVEL, r), (-TRAVEL, r), (-TRAVEL - r, 0))])

        def insert(name, x, y):  # an M3 insert, for a screw through the board
            do("solid.cylinder", base=[float(x), float(y), -.1], radius="2 mm", height="8.1 mm", axis="Z", operation="cut", targets=[body], name=name)
        for f in s.get("block_foot", []):  # where no screwdriver gets to it from above
            a, w = f["at"], 6.0
            block(f["name"], [self.behind(a, THICK - 1.5, -w), self.behind(a, THICK - 1.5, w), self.behind(a, THICK + 11, w), self.behind(a, THICK + 11, -w)], "11 mm")
            ribs(f["name"], a, 10.0, 11.0, w - RIB - .5)
            insert(f["name"] + " insert", *self.behind(a, THICK + 5.5))
        for f in s.get("seat", []):  # a low foot that the hex spacer of a ball path stands on: the screw of that spacer holds the guide too
            a, d, high = f["at"], f["out"], f.get("high", SEAT)
            block(f["name"] + " room", [self.behind(a, THICK + .1, -6.5), self.behind(a, THICK + .1, 6.5), self.behind(a, d + 7, 6.5), self.behind(a, d + 7, -6.5)], 6.0, high, "cut")
            block(f["name"], [self.behind(a, THICK - 1, -6.0), self.behind(a, THICK - 1, 6.0), self.behind(a, d + 5.0, 6.0), self.behind(a, d + 5.0, -6.0)], high)
            do("solid.cylinder", base=[*P(self.behind(a, d)), -1.0], radius=f"{OVERSIZE / 2} mm", height=f"{high + 2} mm", axis="Z", operation="cut", targets=[body], name=f["name"] + " hole")
        for k, (x, y) in enumerate(s.get("from_below", [])):
            insert(f"Insert from below {k + 1}", x, y)
        for c in s.get("cut", []):  # room for something else
            block(c["name"], c["corners"], c["top"] - c["bottom"], c["bottom"], "cut")
        do("appearance.assign", bodies=[body], color=s.get("color", "#8a96a3"))
        return out

    def draw(self, again):
        if self.spec.get("by_hand"):
            sys.exit(f"{self.sc.name} was drawn by hand: change it in SolidCraft")
        if self.sc.exists() and not again:
            sys.exit(f"{self.sc.name} is there already, and may have been changed by hand. --again draws it new")
        cli = shutil.which("solidcraft-cli") or sys.exit("solidcraft-cli not found: install SolidCraft")
        done = subprocess.run([cli, "run", "-", "--save", str(self.sc), "--out", str(self.stl), "--out", str(self.step), "--param-check", "strict"],
                              input=json.dumps({"commands": self.commands()}), capture_output=True, text=True, encoding="utf-8")
        if done.returncode:
            sys.exit(done.stderr[-1500:])
        made = json.loads(done.stdout)
        print(f"{self.sc.name}: {made['body_count']} body, {made['total']['volume_mm3'] / 1000:.0f} cm3")

    def look(self):
        mid = np.mean([self.at(s)[0] for s in np.linspace(0, self.long, 30)], 0)
        size = max(np.ptp([self.at(s)[0] for s in np.linspace(0, self.long, 60)], axis=0)) + 50
        for name, dx, dy in (("front", 1, -1), ("back", -1, -.6), ("top", .01, -.05)):
            out = ROOT / ".work/guides" / f"{self.name}-{name}.png"
            out.parent.mkdir(parents=True, exist_ok=True)
            subprocess.run([shutil.which("solidcraft-cli"), "snapshot", "--in", str(self.sc), "--out", str(out), "--width", "1200", "--height", "1000", "--no-grid", "--no-axes", "--camera",
                            json.dumps({"eye": [mid[0] + dx * size, mid[1] + dy * size, size * (1.6 if name == "top" else .9)], "target": [*mid, 10], "fov": .75})], capture_output=True, check=True)
            print(out.relative_to(ROOT).as_posix())


def check(guides):
    import trimesh
    parts = ROOT / "physical/parts"
    mesh = {g.name: trimesh.load(g.stl) for g in guides}
    others = {f.parent.name: trimesh.load(f) for k in ("ramps", "guides") for f in (parts / k).glob("*/*.stl") if f.stem == f.parent.name}
    real = [trimesh.Trimesh(*p, process=False) for p in ramp.real_parts()]
    real = [p for p in real if not any(np.abs(p.bounds - o.bounds).max() < 1.5 for o in others.values())]
    def round_(o, x, y, low, high):
        """How far this part is from a place, counting only what is between two heights."""
        t = o.triangles
        t = t[(t[:, :, 2].max(1) > low) & (t[:, :, 2].min(1) < high)]
        if not len(t) or not (o.bounds[0][:2] - 9 < (x, y)).all() or not (o.bounds[1][:2] + 9 > (x, y)).all():
            return 99.0
        from shapely.geometry import Point, Polygon
        return min(Polygon(q[:, :2]).distance(Point(x, y)) for q in t)
    for g in guides:
        m = mesh[g.name]
        size = np.ptp(m.bounds, axis=0)
        print(f"\n{g.name}: {'watertight' if m.is_watertight else 'NOT WATERTIGHT'}, {m.body_count} body, {m.volume / 1000:.0f} cm3, {size[0]:.0f} x {size[1]:.0f} x {size[2]:.1f} mm")
        points = trimesh.sample.sample_surface(m, 40000, seed=1)[0]
        for name, o in [*((n, o) for n, o in others.items() if n != g.name), *(("a real part", o) for o in real)]:
            a, b = o.bounds
            near = points[((points > a - 4) & (points < b + 4)).all(1)]
            if not len(near):
                continue
            d = ramp.apart(o, near)
            into = trimesh.boolean.intersection([m, o if o.is_watertight else o.convex_hull])
            bad = into.volume if len(into.faces) else 0
            if d.min() < 2 or bad > .5:
                print(f"  {name}, x {a[0]:.0f} to {b[0]:.0f}, y {a[1]:.0f} to {b[1]:.0f}, z {a[2]:.0f} to {b[2]:.0f}: {d.min():.1f} mm at {near[d.argmin()].round().tolist()}" + (f", INTO EACH OTHER by {bad:.0f} mm3" if bad > .5 else ""))
        for layer, x, y, d in g.holes():
            top, need = layer == "SCREWS_TOP", 4.5 if d == OVERSIZE or layer == "SCREWS_TOP" else 3.5
            for name, o in [*((n, o) for n, o in others.items() if n != g.name), *(("a real part", o) for o in real)]:
                if np.ptp(o.bounds, axis=0)[:2].min() > 400:
                    continue  # the board
                gap = round_(o, x, y, *((29.0, 400.0) if top else (-60.0, -12.5)))
                if gap < need:
                    print(f"  screw at {x:.0f}, {y:.0f} from {'above' if top else 'below'}: {name} is in the way, {gap:.1f} mm beside its middle" + (". Put the guide on first" if top else ""))


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("what", choices=["plan", "same", "draw", "check", "look"])
    ap.add_argument("guide", nargs="+")
    ap.add_argument("--again", action="store_true", help="draw over a .sc file that is there")
    a = ap.parse_args()
    guides = [Guide(n) for n in a.guide]
    if a.what == "check":
        return check(guides)
    for g in guides:
        g.draw(a.again) if a.what == "draw" else ramp.same(g) if a.what == "same" else getattr(g, a.what)()


if __name__ == "__main__":
    main()
