# /// script
# requires-python = "==3.12.*"
# dependencies = ["build123d==0.15.0", "ezdxf==1.4.5", "shapely==2.1.2", "reportlab==4.4.4", "numpy", "scipy", "trimesh", "rtree", "embreex", "manifold3d", "networkx"]
# ///
"""Draws and checks a ramp for stage 1, from its draft.toml. See SKILL.md beside this file for the method and the format.

  uv run .claude/skills/pinball-printed-ramps/ramp.py plan  RAMP...           the numbers, before anything is drawn
  uv run .claude/skills/pinball-printed-ramps/ramp.py same  RAMP...           whether the .sc file is still what the draft draws: before you change the draft of a ramp that is drawn already
  uv run .claude/skills/pinball-printed-ramps/ramp.py draw  RAMP [--again]    the .sc file, its STL and its STEP
  uv run .claude/skills/pinball-printed-ramps/ramp.py check RAMP...           the printed shape: more than one ramp is a way the ball goes, in that order
  uv run .claude/skills/pinball-printed-ramps/ramp.py look  RAMP              pictures of both ends and from above, in .work/ramps

RAMP is a folder in physical/parts/ramps. Everything is in mm, on the board: 0,0 is its middle, up is away from the player.
"""
import argparse
import json
import math
import shutil
import subprocess
import sys
import tempfile
import tomllib
import zipfile
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

import numpy as np
from scipy.interpolate import CubicSpline
from scipy.optimize import minimize

ROOT = Path(__file__).resolve().parents[3]
RAMPS = ROOT / "physical/parts/ramps"
BALL = 13.495
HOLE = 28.0  # that a ball drops through at the end of a ball path: 1 mm wider than the ball
DEEPER = 6.0  # what hangs on a ball path is drawn this much below its underside first, and then cut off with the rest
TILT = math.radians(6.5)  # of the machine


class Ramp:
    def __init__(self, name):
        self.name, self.folder = name, RAMPS / name
        self.spec = tomllib.loads((self.folder / "draft.toml").read_text(encoding="utf-8"))
        self.sc, self.stl, self.step = (self.folder / f"{name}{e}" for e in (".sc", ".stl", ".step"))
        p = self.spec["path"]
        self.start, self.heading, self.moves = p["start"], math.radians(p["heading"]), p["moves"]
        self.runs, (x, y), h, s = [], self.start, self.heading, 0.0
        for kind, *v in self.moves:  # ["line", length] or ["arc", radius, degrees], to the left is positive
            long = v[0] if kind == "line" else v[0] * abs(math.radians(v[1]))
            self.runs.append((s, long, x, y, h, 0.0 if kind == "line" else math.copysign(1 / v[0], v[1])))
            (x, y), h = self.on(self.runs[-1], long)
            s += long
        self.long = s
        w = self.spec["walls"]
        self.half, self.left, self.right, self.lean = w["half"], w["left"], w["right"], w.get("lean", 6.2)
        self.flat = self.spec.get("flat")  # a ball path: a sweep on a plane that leans, instead of a loft
        if not self.flat:
            self.climb()
        else:
            self.rims = {}  # tops of the walls above the floor, as [[along, height], ...] for each side
            for side, name in ((1, "left"), (-1, "right")):
                v = self.flat.get(name, self.flat["wall"])
                self.rims[side] = [[0.0, float(v)], [self.long, float(v)]] if isinstance(v, (int, float)) else [[min(a, self.long), float(h)] for a, h in v]

    def rim(self, side, s):
        """Top of a wall above the floor of a ball path."""
        return float(np.interp(s, *np.array(self.rims[side]).T))

    def stations(self):
        """Where a ball path gets a sketch: at both ends, and wherever the top of a wall starts or stops to go up or down."""
        out = sorted({0.0, self.long} | {a for q in self.rims.values() for a, _ in q[1:-1]} | {float(a) for a, _ in self.flat.get("along", [])[1:-1]})
        return [a for k, a in enumerate(out) if not k or a - out[k - 1] > .5]

    @staticmethod
    def on(run, d):
        _, _, x, y, h, k = run
        if not k:
            return (x + d * math.cos(h), y + d * math.sin(h)), h
        return (x + (math.sin(h + k * d) - math.sin(h)) / k, y - (math.cos(h + k * d) - math.cos(h)) / k), h + k * d

    def at(self, s):
        """Place and direction, this far along the path."""
        run = next(r for r in reversed(self.runs) if s >= r[0] - 1e-9 or r is self.runs[0])
        (x, y), h = self.on(run, s - run[0])
        return (x, y), (math.cos(h), math.sin(h))

    def beside(self, s, off):
        (x, y), (ux, uy) = self.at(s)
        return x - off * uy, y + off * ux

    def climb(self):
        """The floor at each sketch, so that the loft comes as close as it can to: a curve, a straight climb, a curve."""
        c, self.secs = self.spec["climb"], [dict(q) for q in self.spec["section"]]
        self.secs[0]["at"], self.secs[-1]["at"] = 0.0, self.long
        a, b, foot, crest, end = c["from"], c["to"], c["foot"], c["crest"], math.tan(math.radians(c.get("end", 0.0)))
        n = self.long + crest * end
        m = (n - math.sqrt(n * n - 2 * (foot + crest) * (b - a + crest * end * end / 2))) / (foot + crest)
        s1, s2 = foot * m, self.long - crest * (m - end)
        self.want = lambda s: a + (s * s - max(s - s1, 0) ** 2) / (2 * foot) - max(s - s2, 0) ** 2 / (2 * crest)
        self.steep = m
        k, fine = np.array([q["at"] for q in self.secs]), np.linspace(0, self.long, 700)
        want = np.array([self.want(s) for s in fine])

        def cost(x):
            f = CubicSpline(k, [a, *x, b])
            d = f(fine, 1)
            return (4 * ((f(fine) - want) ** 2).mean() + abs(f(fine) - want).max() + 300 * d[0] ** 2 + 300 * (d[-1] - end) ** 2 + 100 * max(0, -d[fine < s2].min()) + 30 * max(0, d.max() - 1.04 * m))
        best = minimize(cost, [self.want(s) for s in k[1:-1]], method="Nelder-Mead", options=dict(maxiter=8000, maxfev=8000, xatol=1e-4, fatol=1e-6)).x if len(k) > 2 else []
        for q, z in zip(self.secs, [a, *best, b]):
            q.setdefault("floor", round(float(z), 2))
            if self.spec["walls"].get("above_floor"):  # in the draft, the walls are measured from the floor and not from the board
                q.update({side: round(q["floor"] + q.get(side, 0), 2) for side in ("left", "right")})
        up = 1 if self.secs[0].get("flap") else 0  # a flap has no walls: they start at the second sketch
        line = lambda key, fall: CubicSpline(k[up:], [q.get(key, fall) for q in self.secs[up:]])  # how the loft goes through the sketches
        self.floor, self.top = CubicSpline(k, [q["floor"] for q in self.secs]), {1: line("left", 0), -1: line("right", 0)}
        self.wide, self.open = line("half", self.half), line("open", self.half)

    def bed(self, x, y):
        """Height of the flat underside of a ball path, that it is printed on. It may lean a little, to end at two standard lengths of spacer."""
        gx, gy = self.flat.get("under_lean", (0, 0))
        return self.flat["under"] + gx * (x - self.start[0]) + gy * (y - self.start[1])

    def drop(self):
        """Middle of the hole at the end. It reaches the round wall, and a bit into it, so a ball that leans on that wall is right above it."""
        (x, y), (ux, uy) = self.at(self.long)
        d = self.spec["stop"]["long"] - HOLE / 2 + .25
        return x + d * ux, y + d * uy

    def z(self, s):
        """Height of the floor."""
        if not self.flat:
            if self.secs[0].get("flap") and s < (end := self.secs[1]["at"]):  # a flap is straight
                return float(self.floor(0) + (self.floor(end) - self.floor(0)) * s / end)
            return float(self.floor(s))
        return self.level(self.at(s)[0], s)

    def level(self, p, s):
        """Height of the floor at a place beside the path. A ball path that leans to one side isn't as high there as in the middle."""
        if not self.flat:
            return self.z(s)
        if q := self.flat.get("along"):  # goes up and down along the path, and is level from side to side
            return float(np.interp(s, *np.array(q).T))
        x, y = p
        gx, gy = self.flat.get("lean", (0.0, 0.0))
        return self.flat["floor"] + gx * (x - self.start[0]) + gy * (y - self.start[1])

    # ---------------------------------------------------------------- the numbers

    def plan(self):
        end = self.at(self.long)[0]
        print(f"\n{self.name}: {self.long:.1f} mm long, from {self.start[0]:.1f}, {self.start[1]:.1f} to {end[0]:.1f}, {end[1]:.1f}. Tightest bend {min([1 / abs(r[5]) for r in self.runs if r[5]] or [0]):.0f} mm")
        fine = np.linspace(0, self.long, 500)
        d = np.degrees(np.arctan(np.gradient([self.z(s) for s in fine], fine)))
        print(f"  floor from {self.z(0):.2f} to {self.z(self.long):.2f}, slope {d[0]:.1f} at the start, {d.max():.1f} at most, {d[-1]:.1f} at the end")
        if not self.flat:
            print(f"  off the planned climb by at most {max(abs(self.z(s) - self.want(s)) for s in fine):.2f}")
            print("     at  floor   left  right   (walls above the floor)")
            for s in np.linspace(0, self.long, 13):
                print(f"  {s:5.0f} {self.z(s):6.1f} {self.top[1](s) - self.z(s):6.1f} {self.top[-1](s) - self.z(s):6.1f}")
            for side, name in ((1, "left"), (-1, "right")):
                if (t := np.gradient(self.top[side](fine), fine)).min() < -.02:
                    print(f"  the {name} wall goes down again near {fine[t.argmin()]:.0f}: a wave in its edge")
        else:
            deep = [self.level(p, s) - self.bed(*p) for s in fine for p in (self.beside(s, o) for o in (-self.half, 0, self.half))]
            print(f"  floor between {min(deep):.1f} and {max(deep):.1f} mm thick above its flat underside, at {self.bed(*self.at(0)[0]):.2f} to {self.bed(*end):.2f}" + ("  TOO THIN" if min(deep) < 2.4 else "") + ("  thick IS TOO SMALL to reach the underside" if max(deep) > self.flat["thick"] - .3 else ""))
            for e in self.spec.get("ear", []) + self.spec.get("boss", []):
                x, y = self.beside(e["at"], e["side"] * e["reach"] if "side" in e else e["off"])
                print(f"  {e['name']} at {x:.1f}, {y:.1f}: its underside is {self.bed(x, y):.2f} above the board")
            for side, name in ((1, "left"), (-1, "right")):
                print(f"  {name} wall above the floor: " + ", ".join(f"{h:g} at {a:.0f}" for a, h in self.rims[side]))

    def holes(self):
        """What the board needs for it: [(layer, x, y, diameter)]. Legs that stand on a post use the hole of that post."""
        s = self.spec
        out = [("SCREWS_TOP", *t["at"], 3.8) for t in s.get("tab", [])] + [("SCREWS_TOP", *self.beside(w["at"], w["off"]), 3.8) for w in s.get("down", [])]
        out += [("POST_HOLE", *p, 3.4) for p in s.get("from_below", [])]
        legs = [self.beside(e["at"], e["side"] * e["reach"]) for e in s.get("ear", []) if not e.get("on_post")] + [self.beside(b["at"], b["off"]) for b in s.get("boss", []) if not b.get("on_post")]
        return [(layer, float(x), float(y), d) for layer, x, y, d in out + [("POST_HOLE", *p, 3.9) for p in legs]]

    # ---------------------------------------------------------------- the drawing

    def commands(self):
        out, s = [], self.spec
        do = lambda c, **p: out.append({"command": c, "params": p})
        mm = lambda v: f"{v:.4f} mm" if isinstance(v, (int, float)) else v
        par = lambda name, v, text: do("parameters.add", name=name, expression=mm(v), comment=text)
        body = s["name"]
        par("Half", self.half, "half the width inside")
        par("WallLeft", self.left, "wall on the left, as the ball goes"), par("WallRight", self.right, "wall on the right")
        if not self.flat:
            par("LeanH", self.lean, "height of the part at the top of the walls that leans in")

        def path_sketch(plane, to):
            do("sketch.create", plane=plane, name="Path")
            for r in self.runs:
                a, m, b = (list(map(float, to(self.on(r, r[1] * t)[0]))) for t in (0, .5, 1))
                do("sketch.arc.three_point", start=a, through=m, end=b) if r[5] else do("sketch.line", points=[a, b])
            do("sketch.finish")
        ids, n = [], {"l": 0, "a": 0}
        for r in self.runs:
            kind = "a" if r[5] else "l"
            n[kind] += 1
            ids.append(f"{kind}{n[kind]}")

        def profile(name, plane, left, right, floor, half, opening, under="0 mm"):
            side = lambda h, wall, sign: [(f"{sign}({u})", v) for u, v in ((f"{half} + {wall}", under), (f"{half} + {wall}", h), (opening, h), (half, f"{h} - LeanH"), (half, floor))]
            do("sketch.create", plane=plane, name=name)
            do("sketch.line", points=[list(q) for q in side(right, "WallRight", "0 mm - ") + side(left, "WallLeft", "0 mm + ")[::-1]], closed=True)
            do("sketch.finish")
        upright = lambda at: dict(origin=[*map(float, self.at(at)[0]), 0], x_dir=[-self.at(at)[1][1], self.at(at)[1][0], 0], y_dir=[0, 0, 1])
        if self.flat:
            gx, gy = self.flat.get("lean", (0.0, 0.0))
            par("Floor", self.flat["thick"], "thickness of the floor"), par("WallH", self.flat["wall"], "height of the walls above the floor, where nothing else is said: a bit more than the middle of the ball")
            ex, ey = np.array([1, 0, gx]) / math.hypot(1, gx), np.array([0, 1, gy])
            ey = ey - ex * (ey @ ex)
            ey /= np.linalg.norm(ey)
            o = np.array([*self.start, self.z(0)])
            up = np.cross(ex, ey)
            on_floor = lambda x, y: o + (x - o[0]) * ex + (y - o[1]) * ey  # the path is drawn on the leaning floor itself: seen from above its arcs would not be round. That moves it by 0.15 mm at most
            path_sketch(dict(origin=o.tolist(), x_dir=ex.tolist(), y_dir=ey.tolist()), lambda p: (p[0] - o[0], p[1] - o[1]))

            def across(at):  # a plane square to the path and to the floor
                p, (ux, uy) = self.at(at)
                return dict(origin=[*p, self.z(at)] if "along" in self.flat else on_floor(*p).tolist(), x_dir=(ux * ey - uy * ex).tolist(), y_dir=up.tolist())

            def channel(name, at):  # a floor with straight walls
                do("sketch.create", plane=across(at), name=name)
                h = {k: "WallH" if abs((v := self.rim(k, at)) - self.flat["wall"]) < .01 else mm(v) for k in (1, -1)}
                do("sketch.line", points=[["0 mm - Half - WallRight", "0 mm - Floor"], ["0 mm - Half - WallRight", h[-1]], ["0 mm - Half", h[-1]], ["0 mm - Half", "0 mm"],
                                          ["Half", "0 mm"], ["Half", h[1]], ["Half + WallLeft", h[1]], ["Half + WallLeft", "0 mm - Floor"]], closed=True)
                do("sketch.finish")
            if "along" not in self.flat and all(h == self.flat["wall"] for q in self.rims.values() for _, h in q):
                channel("Profile", 0)
                do("solid.sweep", sketch="Profile", path_sketch="Path", path=ids, operation="new", body_name=body, name="Ball path")
            else:  # the walls change their height: a loft along the path for each stretch, and the next one starts on the same sketch. One loft through all of them gets waves in its edges
                names = [f"At {at:.0f}" for at in self.stations()]
                for n, at in zip(names, self.stations()):
                    channel(n, at)
                for k, (n, m) in enumerate(zip(names, names[1:])):
                    do("solid.loft", sections=[{"sketch": n}, {"sketch": m}], centerline={"sketch": "Path", "curves": ids}, name=f"Ball path {k + 1}",
                       **(dict(operation="join", targets=[body]) if k else dict(operation="new", body_name=body)))
        else:
            path_sketch("XY", lambda p: p)
            for q in self.secs:
                n = q["name"]
                key = n.replace(" ", "")
                par(key + "Floor", q["floor"], f"{n}, {q['at']:.0f} mm along the path: height of the floor above the board")
                par(key + "Left", q["left"], f"{n}: top of the left wall"), par(key + "Right", q["right"], f"{n}: top of the right wall")
                half = f"{q['half']} mm" if "half" in q else "Half"
                if q.get("flap"):  # only a floor: the walls start at the next sketch. Drawn from the side, and as wide as the ramp is there
                    end, w = self.secs[1]["at"], q.get("half", self.half)
                    (x, y), (ux, uy) = self.beside(0, -w - self.right), self.at(0)[1]
                    do("sketch.create", plane=dict(origin=[x, y, 0], x_dir=[ux, uy, 0], y_dir=[0, 0, 1]), name=n)
                    do("sketch.line", points=[[0.0, self.z(0)], [end, self.z(end)], [end, 0.0], [0.0, 0.0]], closed=True), do("sketch.finish")
                    continue
                profile(n, upright(q["at"]), key + "Left", key + "Right", key + "Floor", half, f"{q['open']} mm" if "open" in q else half)
            do("solid.loft", sections=[{"sketch": q["name"]} for q in self.secs if not q.get("flap")], centerline={"sketch": "Path", "curves": ids}, operation="new", body_name=body, name="Ramp")
            if (q := self.secs[0]).get("flap"):
                do("solid.extrude", sketch=q["name"], distance=mm(2 * q.get("half", self.half) + self.left + self.right), direction="negative", name="Flap", operation="join", targets=[body])

        def block(name, corners, bottom, high):
            do("sketch.create", plane="XY", offset=mm(bottom), name=name)
            do("sketch.line", points=[list(map(float, c)) for c in corners], closed=True)
            do("sketch.finish")
            do("solid.extrude", distance=mm(high), name=name, operation="join", targets=[body])

        def hole(name, x, y, bottom, high, r):
            do("solid.cylinder", base=[float(x), float(y), float(bottom)], radius=mm(r), height=mm(high), axis="Z", operation="cut", targets=[body], name=name)
        if g := s.get("ledge"):  # carries the end of the next part, which is screwed down into it
            e = self.long
            a, b = g.get("left", self.half + self.left), g.get("right", -self.half - self.right)
            on = lambda d, off: tuple(p + d * u for p, u in zip(self.beside(e, off), self.at(e)[1]))
            low = self.bed(*self.at(e)[0]) - DEEPER if self.flat else 0
            block("Ledge", [on(-.5 if self.flat else 0, a), on(g["long"], a), on(g["long"], b), on(-.5 if self.flat else 0, b)], low, g["top"] - low)
            for k, (d, off) in enumerate(g.get("screws", [])):  # below a ball path there is no room for an insert: one screw goes through both parts, into a spacer
                hole(f"Ledge screw {k + 1}", *on(d, off), low - 1, g["top"] - low + 3, 2.0)
            for k, spot in enumerate(g.get("inserts", [])):  # how far beside the middle, or [along, beside] where the ball path on it already bends
                hole(f"Insert {k + 1}", *(on(*spot) if isinstance(spot, list) else on(g["long"] / 2, spot)), g["top"] - 8, 8.1, 2.0)
        for t in s.get("tab", []):  # a wood screw from above. root is a place inside the wall
            (x, y), (rx, ry), r = t["at"], t["root"], 6.2
            d = math.hypot(x - rx, y - ry)
            vx, vy = (x - rx) / d, (y - ry) / d
            c = [(rx - r * vy, ry + r * vx), (x - r * vy, y + r * vx), (x + r * vx, y + r * vy), (x + r * vy, y - r * vx), (rx + r * vy, ry - r * vx)]
            do("sketch.create", plane="XY", offset="0 mm", name=t["name"])
            do("sketch.line", points=[list(c[0]), list(c[1])]), do("sketch.arc.three_point", start=list(c[1]), through=list(c[2]), end=list(c[3]))
            do("sketch.line", points=[list(c[3]), list(c[4])]), do("sketch.line", points=[list(c[4]), list(c[0])]), do("sketch.finish")
            do("solid.extrude", distance="5 mm", name=t["name"], operation="join", targets=[body])
            hole(t["name"] + " screw", x, y, -1, 8, 2.0)
        for b in s.get("block", []):  # solid, for what a loft can't be
            block(b["name"], b["corners"], b.get("bottom", 0), b["top"] - b.get("bottom", 0))
            for k, (x, y) in enumerate(b.get("inserts", [])):  # M3, from above: for what is screwed on top of it
                hole(f"{b['name']} insert {k + 1}", x, y, b["top"] - 10, 10.1, 2.0)
        for w in s.get("down", []):  # countersunk #6 wood screw through the floor, beside where the ball rolls
            (x, y), z = self.beside(w["at"], w["off"]), self.z(w["at"])
            hole(w["name"], x, y, -1, z + 6, 2.0)
            do("solid.cone", base=[float(x), float(y), z - 2.6], axis=[0, 0, 1], radius=1.4, height=2.9, top_radius=4.0, operation="cut", targets=[body], name=w["name"] + " head")
        if e := s.get("stop"):  # the ball runs into a round wall at the end, and drops through a round hole. Drawn on the plane of the floor and square to it, as the channel is: upright, its walls would miss the channel's
            p, (ux, uy) = self.at(self.long)
            u, v, foot = ux * ex + uy * ey, ux * ey - uy * ex, on_floor(*p) - up * self.flat["thick"]
            a, b, d = self.half + self.left, self.half, e["long"] - self.half
            c, w = self.half + self.right, (self.left - self.right) / 2
            par("HoleD", HOLE, "the hole that the ball drops through: 1 mm wider than the ball, so it falls straight down")
            plane = dict(origin=foot.tolist(), x_dir=u.tolist(), y_dir=v.tolist())
            do("sketch.create", plane=plane, name="Stop floor")
            do("sketch.line", points=[[-.5, a], [d, a]]), do("sketch.arc.three_point", start=[d, a], through=[d + a - w, w], end=[d, -c])
            do("sketch.line", points=[[d, -c], [-.5, -c], [-.5, a]]), do("sketch.finish")
            do("solid.extrude", distance="Floor", name="Stop floor", operation="join", targets=[body])
            do("sketch.create", plane=plane, name="Stop")
            do("sketch.line", points=[[-.5, a], [d, a]]), do("sketch.arc.three_point", start=[d, a], through=[d + a - w, w], end=[d, -c])
            do("sketch.line", points=[[d, -c], [-.5, -c], [-.5, -b], [d, -b]]), do("sketch.arc.three_point", start=[d, -b], through=[d + b, 0], end=[d, b])
            do("sketch.line", points=[[d, b], [-.5, b], [-.5, a]]), do("sketch.finish")
            do("solid.extrude", distance="Floor + WallH", name="Stop", operation="join", targets=[body])
            x, y = self.drop()
            do("solid.cylinder", base=[float(x), float(y), self.level((x, y), 0) - self.flat["thick"] - 5], radius="HoleD / 2", height=mm(self.flat["thick"] + 9), axis="Z", operation="cut", targets=[body], name="Drop hole")
        for q in s.get("pocket", []):  # the same with corners
            do("sketch.create", plane="XY", offset="-1 mm", name=q["name"])
            do("sketch.line", points=[list(map(float, c)) for c in q["corners"]], closed=True), do("sketch.finish")
            do("solid.extrude", distance=mm(q["top"] + 1), name=q["name"], operation="cut", targets=[body])
        for c in s.get("cup", []):  # room below the floor for the top of a post
            hole(c["name"], *c["at"], c.get("bottom", 20), c["top"] - c.get("bottom", 20), c["r"])
        for c in s.get("round_end", []):  # the end follows the round wall of the ramp that it goes over
            hole(c["name"], *c["at"], c.get("bottom", 20), c.get("top", 90) - c.get("bottom", 20), c["r"])
        for k, (x, y) in enumerate(s.get("from_below", [])):  # an M3 insert, for a screw through the board
            hole(f"Insert from below {k + 1}", x, y, -.1, 8.1, 2.0)
        for e in s.get("ear", []):  # an arm out to a hex spacer, or to the stud of a star post beside the path. Wide at the path, round at its end
            to, r, w = e["side"] * e["reach"], e.get("r", 6.5), e.get("wide", 13.0)  # wide: half its width where it starts
            near = lambda d, off: [float(p + d * u) for p, u in zip(self.beside(e["at"], off), self.at(e["at"])[1])]
            root = [[float(v) for v in self.beside(e["at"] + d, e["side"] * (self.half + .5))] for d in (w, 0, -w)]  # it starts inside the wall and follows it: nothing of it may stand where the ball rolls
            middle = np.array(near(0, to))

            def tip(k):  # where the slanted side touches the round end: of the two places, the one further out
                v = np.array(root[k]) - middle
                d, a = np.hypot(*v), math.atan2(v[1], v[0])
                both = [middle + r * np.array([math.cos(a + s * math.acos(r / d)), math.sin(a + s * math.acos(r / d))]) for s in (1, -1)]
                return [float(q) for q in max(both, key=lambda q: math.dist(q, root[2 - k]))]
            low = self.bed(*near(0, to))
            do("sketch.create", plane="XY", offset=mm(low - DEEPER), name=e["name"])
            do("sketch.line", points=[tip(0), root[0]])
            bent = abs(np.cross(*(np.array([*np.subtract(root[k], root[0]), 0.0]) for k in (1, 2)))[2]) > .05
            do("sketch.arc.three_point", start=root[0], through=root[1], end=root[2]) if bent else do("sketch.line", points=[root[0], root[2]])
            do("sketch.line", points=[root[2], tip(2)])
            do("sketch.arc.three_point", start=tip(2), through=near(0, to + e["side"] * r), end=tip(0)), do("sketch.finish")
            do("solid.extrude", distance=mm(e.get("thick", 6) + DEEPER), name=e["name"], operation="join", targets=[body])
            hole(e["name"] + " screw", *near(0, to), low - DEEPER - 1, e.get("thick", 6) + DEEPER + 3, e.get("hole", 4.0) / 2)
        for b in s.get("boss", []):  # rests on a hex spacer below the floor, with a countersunk 6-32 screw from above, beside where the ball rolls
            (x, y) = self.beside(b["at"], b["off"])
            z, low = self.level((x, y), b["at"]), self.bed(x, y) - DEEPER
            do("solid.cylinder", base=[float(x), float(y), low], radius="6 mm", height=mm(z - 1 - low), axis="Z", operation="join", targets=[body], name=b["name"])
            hole(b["name"] + " screw", x, y, low - 1, z - low + 6, 2.0)
            do("solid.cone", base=[float(x), float(y), z - 2.6], axis=[0, 0, 1], radius=1.4, height=2.9, top_radius=4.0, operation="cut", targets=[body], name=b["name"] + " head")
        for k, off in enumerate(s.get("joint", {}).get("screws", [])):  # countersunk M3 down into the ledge of the part before
            d = s["joint"]["long"] / 2
            x, y = self.beside(d, off)
            z = self.level((x, y), d)
            hole(f"Joint screw {k + 1}", x, y, z - 12, 20, 1.7)
            do("solid.cone", base=[float(x), float(y), z - 2.2], axis=[0, 0, 1], radius=1.2, height=2.5, top_radius=3.7, operation="cut", targets=[body], name=f"Head {k + 1}")
        if self.flat:  # everything above was drawn deeper than it has to be. This one cut makes the flat underside that it is printed on, arms and all
            (gx, gy), q = self.flat.get("under_lean", (0, 0)), np.array([self.at(d)[0] for d in np.linspace(0, self.long, 40)])
            (x0, y0), (x1, y1) = q.min(0) - 60, q.max(0) + 60
            a, b = np.array([1, 0, gx]) / math.hypot(1, gx), np.array([0, 1, gy])
            b = (b - a * (a @ b)) / np.linalg.norm(b - a * (a @ b))
            do("sketch.create", plane=dict(origin=[x0, y0, self.bed(x0, y0)], x_dir=a.tolist(), y_dir=b.tolist()), name="Flat underside")
            do("sketch.line", points=[[0.0, 0.0], [float(x1 - x0), 0.0], [float(x1 - x0), float(y1 - y0)], [0.0, float(y1 - y0)]], closed=True), do("sketch.finish")
            do("solid.extrude", distance="30 mm", direction="negative", name="Flat underside", operation="cut", targets=[body])
        do("appearance.assign", bodies=[body], color=s.get("color", "#7a6bb0"))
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
            sys.exit(done.stderr[-900:])
        made = json.loads(done.stdout)
        print(f"{self.sc.name}: {made['body_count']} body, {made['total']['volume_mm3'] / 1000:.0f} cm3")

    # ---------------------------------------------------------------- pictures

    def look(self):
        def one(name, eye, target):
            out = ROOT / ".work/ramps" / f"{self.name}-{name}.png"
            out.parent.mkdir(parents=True, exist_ok=True)
            subprocess.run([shutil.which("solidcraft-cli"), "snapshot", "--in", str(self.sc), "--out", str(out), "--width", "1200", "--height", "900", "--no-grid", "--no-axes",
                            "--camera", json.dumps({"eye": eye, "target": target, "fov": .6})], capture_output=True, check=True)
            return out
        views = []
        for name, s, sign in (("entrance", 0, -1), ("exit", self.long, 1)):
            (x, y), (ux, uy) = self.at(s)
            z = self.z(s) + 12
            views.append((name, [x + sign * 170 * ux - 70 * uy, y + sign * 170 * uy + 70 * ux, z + 100], [x - sign * 25 * ux, y - sign * 25 * uy, z]))
        mid = np.mean([self.at(s)[0] for s in np.linspace(0, self.long, 20)], 0)
        size = max(np.ptp([self.at(s)[0] for s in np.linspace(0, self.long, 40)], axis=0)) + 60
        views.append(("above", [mid[0] - .5 * size, mid[1] - 1.1 * size, 1.5 * size], [*mid, 20]))
        views.append(("below", [mid[0] + .4 * size, mid[1] - .9 * size, -1.3 * size], [*mid, 20]))
        with ThreadPoolExecutor(4) as e:
            for f in e.map(lambda v: one(*v), views):
                print(f.relative_to(ROOT).as_posix())


# ---------------------------------------------------------------- the printed shape

def apart(mesh, points):
    """Distance of each point to the mesh. In pieces, as trimesh runs out of memory on long triangles."""
    import trimesh
    return np.concatenate([trimesh.proximity.closest_point(mesh, p)[1] for p in np.array_split(points, len(points) // 500 + 1)])


def real_parts():
    """Everything in the assembly that rises above the board, as separate meshes. Kept in .work, as the assembly is slow to read."""
    import pickle

    import trimesh
    sc, keep = ROOT / "physical/playfield/assembly.sc", ROOT / ".work/ramps/assembly.pkl"
    if not sc.exists():
        print("  no assembly.sc: run physical/playfield/model.py first, to compare with the real parts")
        return []
    if not keep.exists() or keep.stat().st_mtime < sc.stat().st_mtime:
        keep.parent.mkdir(parents=True, exist_ok=True)
        import os
        stl, new = keep.with_name(f"assembly-{os.getpid()}.stl"), keep.with_name(f"assembly-{os.getpid()}.pkl")  # more than one check may run at the same time
        subprocess.run([shutil.which("solidcraft-cli"), "run", "-", "--in", str(sc), "--out", str(stl), "--quiet"], input='{"commands":[]}', capture_output=True, text=True, check=True)
        parts = [p for p in trimesh.load(stl).split(only_watertight=False) if p.bounds[1][2] > .5 and p.bounds[1][2] - p.bounds[0][2] > .5 and np.prod(np.ptp(p.bounds, axis=0)[:2]) < 3e5]
        new.write_bytes(pickle.dumps([(p.vertices, p.faces) for p in parts]))
        new.replace(keep)
        stl.unlink()
    return pickle.loads(keep.read_bytes())


def check(ramps):
    import shapely
    import trimesh
    sys.path.insert(0, str(ROOT / "physical/playfield"))
    import make
    spec = tomllib.loads((ROOT / "physical/parts.toml").read_text(encoding="utf-8"))
    table = make.Table(spec["board"]["top_wall"])
    mesh = {r.name: trimesh.load(r.stl) for r in ramps}
    for r in ramps:
        m = mesh[r.name]
        print(f"\n{r.name}: {'watertight' if m.is_watertight else 'NOT WATERTIGHT'}, {m.body_count} body, {m.volume / 1000:.0f} cm3, x {m.bounds[0][0]:.1f} to {m.bounds[1][0]:.1f}, y {m.bounds[0][1]:.1f} to {m.bounds[1][1]:.1f}, z {m.bounds[0][2]:.1f} to {m.bounds[1][2]:.1f}")
        if min(m.bounds[0][0] + 245.4, 245.4 - m.bounds[1][0], 571.5 - m.bounds[1][1]) < 1:
            print("  LESS THAN 1 mm TO A SIDE RAIL OR TO THE BACKBOARD")
        down = np.array([0.0, 0.0, -1.0])  # it has to lie flat on the printer: one flat side, and nothing below or beside that hangs in the air
        if r.flat:
            down = np.array([*r.flat.get("under_lean", (0, 0)), -1.0])
            down /= np.linalg.norm(down)
        low, facing = (m.vertices @ down).max(), m.face_normals @ down
        bed = (facing > .999) & (m.triangles_center @ down > low - .1)
        over = m.area_faces[(facing > .72) & ~bed].sum() / 100
        print(f"  printed on a flat side of {m.area_faces[bed].sum() / 100:.0f} cm2, {over:.1f} cm2 hangs over the bed" + ("  DOES NOT PRINT FLAT" if over > 2 else ""))
        # nothing may stand on the floor, over its whole width: no arm, no boss
        q = np.array([(*r.beside(s, o), r.level(r.beside(s, o), s), s, o) for s in np.arange(2, r.long - 1, 1.5) for o in np.linspace(-r.half + .6, r.half - .6, 25)])
        loc, ray, _ = m.ray.intersects_location(np.c_[q[:, :2], q[:, 2] + 14], np.tile([0, 0, -1.0], (len(q), 1)), multiple_hits=False)
        up = loc[:, 2] - q[ray, 2]
        if (up > .4).any():
            k = up.argmax()
            print(f"  IN THE BALL'S WAY: something stands {up[k]:.1f} mm above the floor at {q[ray[k], 3]:.0f} along, {q[ray[k], 4]:+.0f} beside the middle ({(up > .4).sum()} of {len(q)} places)")
        for e in r.spec.get("ear", []):  # an 8-32 nut on the stud of a post: its driver is 12.7 mm wide
            if e.get("on_post") and (room := e["reach"] - r.half - (r.left if e["side"] > 0 else r.right)) < 6.4:
                print(f"  {e['name']}: only {room:.1f} mm from the middle of the nut to the wall, a nut driver needs 6.4")
        # a driver straight up from every screw in the floor. Below the lean of a wall there may be no room for it
        way = [(b["name"], b["at"], b["off"], 3.7) for b in r.spec.get("boss", [])]
        way += [(f"Joint screw {k + 1}", r.spec["joint"]["long"] / 2, off, 2.9) for k, off in enumerate(r.spec.get("joint", {}).get("screws", []))]
        turn = np.linspace(0, 2 * np.pi, 36, endpoint=False)
        for name, at, off, head in way:
            (x, y) = r.beside(at, off)
            z, room = r.level((x, y), at) + 4, 0.0
            for wide in np.arange(1, 5.1, .25):
                if m.ray.intersects_any(np.c_[x + wide * np.cos(turn), y + wide * np.sin(turn), np.full(36, z)], np.tile([0, 0, 1.0], (36, 1))).any():
                    break
                room = wide
            if room < head:
                print(f"  {name}: room for a driver of {2 * room:.1f} mm straight above it" + ("  NO DRIVER GETS THERE" if room < 1.5 else ""))
    # a ball that is laid on the real surface, everywhere along the way
    both = trimesh.util.concatenate(list(mesh.values()))
    q = np.linspace(-13.2, 13.2, 41)
    patch = np.array([(a, b) for a in q for b in q if a * a + b * b < 13.2 ** 2])
    way = [(r, s) for r in ramps for s in np.arange(1, r.long - (13 if r is ramps[-1] else 0), 2.0)]
    print("\nA ball on the way, with the machine at 6.5 degrees:")
    play = round(min(2, min(r.half for r in ramps) - 13.6), 1)  # just off the wall: in it, the ball would lie on its top
    for off in (-play, 0, play):
        high, bottom, where = [], [], []
        for r, s in way:
            x, y = r.beside(s, off)
            if r.flat:  # on a floor that leans to a side, the ball's middle isn't right above the place where it touches
                x, y = r.beside(s, off - BALL * (r.level(r.beside(s, 1), s) - r.z(s)))
            z = r.z(s) + 16
            loc, ray, _ = both.ray.intersects_location(np.c_[x + patch[:, 0], y + patch[:, 1], np.full(len(patch), z)], np.tile([0, 0, -1.0], (len(patch), 1)), multiple_hits=False)
            c = (loc[:, 2] + np.sqrt(BALL ** 2 - (patch[ray] ** 2).sum(1))).max() if len(loc) else np.nan
            bottom.append(c - BALL)
            high.append(c * math.cos(TILT) + y * math.sin(TILT))
            where.append(f"{r.name} {s:.0f}")
        high = np.array(high)
        k = int(np.nanargmax(high))
        back, ahead = (d[~np.isnan(d)] for d in (np.diff(high[:max(k - 2, 0)]), -np.diff(high[k + 3:])))  # the top itself is level, but no ball stays on it
        deg = lambda v: math.degrees(math.atan(v / 2))
        say = [f"  {off:+.1f} mm beside the middle: highest at {where[k]}, {high[k] - high[0]:.1f} mm to climb"]
        if len(back):
            say.append(f"rolls back by at least {deg(back.min()):.1f} deg ({where[int(back.argmin())]})")
        if len(ahead):
            say.append(f"on by at least {deg(ahead.min()):.1f} deg ({where[k + 3 + int(ahead.argmin())]})")
        print(", ".join(say) + ("  A BALL CAN STOP" if (len(back) and back.min() < 0) or (len(ahead) and ahead.min() < 0) else ""))
        if off == 0 and (jump := np.abs(np.diff(bottom))).max() > 1.2:
            print(f"  A STEP of {jump.max():.1f} mm at {where[int(jump.argmax())]}")
    # what is over, under and beside it
    print("\nRoom:")
    others = {f.parent.name: trimesh.load(f) for f in RAMPS.glob("*/*.stl") if f.stem == f.parent.name and f.stem not in mesh}
    real = [trimesh.Trimesh(*p, process=False) for p in real_parts()]
    for r in ramps:
        m = mesh[r.name]
        points = trimesh.sample.sample_surface(m, 60000, seed=1)[0]
        for name, o in [*others.items(), *((n, v) for n, v in mesh.items() if n > r.name)]:
            if (np.maximum(m.bounds[0], o.bounds[0]) - np.minimum(m.bounds[1], o.bounds[1]) > 25).any():
                continue
            near = np.random.default_rng(1).permutation(len(points))[:15000]
            d = apart(o, points[near])
            hit = trimesh.boolean.intersection([m, o])
            k = d.argmin()
            print(f"  {r.name} / {name}: {d.min():.1f} mm apart at {points[near][k].round().tolist()}" + (f", INTO EACH OTHER by {hit.volume:.0f} mm3" if len(hit.faces) and hit.volume > .5 else ""))
        for part in real:
            a, b = part.bounds
            if (np.maximum(m.bounds[0], a) - np.minimum(m.bounds[1], b) > 1).any() or any(np.abs(part.bounds - o.bounds).max() < 1.5 for o in [*mesh.values(), *others.values()]):
                continue
            near = points[((points > a - 3) & (points < b + 3)).all(1)]
            if not len(near):
                continue
            d = apart(part, near).min()
            if not part.is_watertight and len(part.vertices) < 9:
                continue  # a scrap of a surface
            into = trimesh.boolean.intersection([m, part.convex_hull if not part.is_watertight else part])
            if d < 1 or len(into.faces):
                print(f"  {r.name} / a real part at x {a[0]:.0f} to {b[0]:.0f}, y {a[1]:.0f} to {b[1]:.0f}, z {a[2]:.0f} to {b[2]:.0f}: {d:.1f} mm" + (f", INTO EACH OTHER by {into.volume:.0f} mm3" if len(into.faces) and into.volume > .5 else ""))
        gone = {n for s in spec["mech"] for n in s.get("replaces", ())} | set(r.spec.get("table", []))
        for n in [n for k in ("guides", "blocks") for n in spec[k]["parts"] if n not in gone]:
            j, solid = table.parts[n], table.parts[n]["$type"] == "surface"
            line = table.line(n, solid)
            if len(line) < 2:
                continue
            area = shapely.Polygon(line).buffer(0) if solid else shapely.LineString(line).buffer(1)
            top = (j["height_top"] if solid else j["height_top"] + max(j["left_wall_height"], j["right_wall_height"])) * make.UNIT
            inside = shapely.contains_xy(area, points[:, 0], points[:, 1])
            if inside.sum() > 20 and (low := points[inside][:, 2].min()) < top:
                print(f"  {r.name} goes into {n}: that is {top:.0f} mm high, and the ramp starts {low:.0f} above the board, near {points[inside].mean(0)[:2].round().tolist()}")
        for n in spec["ramps"]["parts"]:  # ramps of the table that are not drawn yet
            if n in {t for f in RAMPS.glob("*/draft.toml") for t in tomllib.loads(f.read_text(encoding="utf-8")).get("table", [])}:
                continue
            j, line = table.parts[n], table.line(n, False)
            if len(line) < 2:
                continue
            area = shapely.Polygon(make.tapered(line, *(max(j[k], 1) * make.UNIT / 2 for k in ("width_bottom", "width_top")))).buffer(0)
            inside = shapely.contains_xy(area, points[:, 0], points[:, 1])
            if inside.sum() > 20:
                t = shapely.line_locate_point(shapely.LineString(line), shapely.points(points[inside][:, :2]), normalized=True)
                floor = (j["height_bottom"] + (j["height_top"] - j["height_bottom"]) * t) * make.UNIT
                z = points[inside][:, 2]
                print(f"  {r.name} crosses {n}, not drawn yet: its floor is at {floor.min():.0f} to {floor.max():.0f}, the ramp there from {z.min():.0f} to {z.max():.0f} mm")
        if r.flat:
            print(f"  below {r.name}: {points[:, 2].min():.1f} mm, a ball needs 27 and some air")


def same(part):
    """Says whether the .sc file of a ramp or guide is still what its draft draws. If not, somebody changed it by hand, or the draft changed after it was drawn."""
    read = lambda f: json.loads(zipfile.ZipFile(f).read("document.json"))
    with tempfile.TemporaryDirectory() as d:
        new = Path(d) / "new.sc"
        subprocess.run([shutil.which("solidcraft-cli"), "run", "-", "--save", str(new), "--quiet"], input=json.dumps({"commands": part.commands()}), capture_output=True, text=True, encoding="utf-8", check=True)
        old, new = read(part.sc), read(new)
    names = [{f["name"]: f for f in x["features"]} for x in (old, new)]
    other = [n for n in {**names[0], **names[1]} if names[0].get(n) != names[1].get(n)] + (["parameters"] if old["params"] != new["params"] else [])
    print(f"{part.name}: " + ("the same as its draft" if not other else "NOT WHAT ITS DRAFT DRAWS: " + ", ".join(other)))


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("what", choices=["plan", "same", "draw", "check", "look"])
    ap.add_argument("ramp", nargs="+")
    ap.add_argument("--again", action="store_true", help="draw over a .sc file that is there")
    a = ap.parse_args()
    ramps = [Ramp(n) for n in a.ramp]
    if a.what == "check":
        check(ramps)
    for r in ramps if a.what != "check" else []:
        r.plan() if a.what == "plan" else same(r) if a.what == "same" else r.draw(a.again) if a.what == "draw" else r.look()


if __name__ == "__main__":
    main()
