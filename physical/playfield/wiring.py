# /// script
# requires-python = "==3.12.*"
# dependencies = ["build123d==0.15.0", "ezdxf==1.4.5", "shapely==2.1.2", "reportlab==4.4.4", "numpy", "scipy"]
# ///
"""Finds a way below the playfield for every cable of ../wiring.toml, along each other where they can.

  uv run physical/playfield/wiring.py

Writes wiring.pdf and wiring-stage-1.pdf, the board at full size as you see it from below, boards.pdf, with where each circuit board is screwed on and
what goes in which plug, on normal paper, and ../WIRING.md, with the length of each cable. Makes the drawing again first, see make.py.

How: a grid of 4 mm over the board. A step costs more near a mech or below an insert, and less where a cable of the same sort already lies, so
they end up in bundles. A corner costs extra. Then each cable is laid again, a few times, now that the others are there.
"""
import contextlib
import io
import math
import tomllib
from collections import Counter, defaultdict

import make
import numpy as np
import shapely
from reportlab.lib.colors import HexColor
from reportlab.pdfgen import canvas
from scipy.sparse import csr_matrix
from scipy.sparse.csgraph import dijkstra
from shapely.geometry import Point, Polygon, box
from shapely.ops import unary_union

STEP = 4.0
CORNER = 30.0  # a corner is as bad as this many mm more
SHARED = .45  # what a step costs in a bundle that is there already
APART = 20.0  # mm between coils and switches, where they run side by side
CLAMP = 100.0  # mm from one cable clamp to the next
THICK = {"22": 1.7, "18": 2.3, "ne": 5.8}  # mm over the insulation: a guess, look at the real wire
COLORS = {False: "#2060c0", True: "#d02020", "network": "#189040"}


class Board:
    """What is in the way below the board, as a grid."""

    def __init__(self, items, space, spec, cables):
        self.items = {i.name: i for i in items}
        self.spec = spec
        areas = defaultdict(list)
        for e in space:
            if e.dxftype() == "LWPOLYLINE" and e.dxf.layer in ("MARK_LIGHTS", "MARK_INSERTS"):
                areas[e.dxf.layer].append(Polygon([p[:2] for p in e.get_points()]))
        self.outline = Polygon(next(iter(make.joined([e for e in space if e.dxf.layer == "BOARD"]))))
        self.inserts, self.lights = areas["MARK_INSERTS"], areas["MARK_LIGHTS"]
        self.cuts = [g for g in (Polygon(p) for p in make.joined([e for e in space if e.dxf.layer == "THROUGH"])) if g.is_valid]
        l, b, r, t = self.outline.bounds
        self.x, self.y = np.arange(l + 2, r, STEP), np.arange(b + 2, t, STEP)
        self.nx, self.ny = len(self.x), len(self.y)
        gx, gy = np.meshgrid(self.x, self.y)
        self.points = shapely.points(gx.ravel(), gy.ravel())
        # the slides at the back take 21 mm of each side, the side rails' screws and the cabinet a bit less further down
        free = self.outline.buffer(-16).difference(unary_union([box(l, 281, l + 23, t), box(r - 23, 281, r, t)]))
        self.cost = np.where(self.inside(free), 1.0, 1e4)
        self.cost[self.inside(unary_union(self.inserts).buffer(1))] *= 5
        self.cost[self.inside(unary_union(self.lights).buffer(2))] *= 5
        rooms = [i.below for i in items if not i.below.is_empty]
        self.near(unary_union(rooms), 5, 2.5)
        self.cost[self.inside(unary_union(rooms))] = 120
        self.cost[self.inside(unary_union([i.nuts for i in items if not i.nuts.is_empty]).buffer(2))] *= 4
        self.cost[self.inside(unary_union([g for g in self.cuts if g.area > 200]).buffer(2))] = 200
        for f in cables["free"]:
            self.cost[self.inside(box(*f["box"]))] *= 12

    def inside(self, area):
        return shapely.contains(area, self.points) if not area.is_empty else np.zeros(len(self.points), bool)

    def near(self, area, room, worse):
        self.cost[self.inside(area.buffer(room))] *= worse

    def end(self, name, ends):
        """Where a cable ends: the point, and the part that it may cross to get there."""
        e = ends.get(name, {})
        item = self.items.get(e.get("part", name))
        if "local" in e:
            p = item.at.transform((*e["local"], 0))
            return (p.x, p.y), item
        if "at" in e:
            return e["at"], item
        if item is None:
            raise SystemExit(f"wiring.toml: there is no {name} on the board, and no [end] says where it is")
        p = item.below.centroid if not item.below.is_empty else item
        return (p.x, p.y), item

    def cell(self, p):
        return int(np.argmin(np.abs(self.y - p[1]))) * self.nx + int(np.argmin(np.abs(self.x - p[0])))


class Ways:
    """The grid twice: once for steps to the side and once for steps up and down. From one to the other costs a corner."""

    def __init__(self, board):
        self.b, n, nx = board, board.nx * board.ny, board.nx
        k = np.arange(n)
        side, up = k[k % nx < nx - 1], k[k < n - nx]
        self.n, self.a, self.z = n, np.r_[side, up + n, k], np.r_[side + 1, up + nx + n, k + n]
        self.steps = len(side) + len(up)

    def find(self, start, end, cost):
        w = np.empty(len(self.a))
        s = self.steps
        w[:s] = STEP * (cost[self.a[:s] % self.n] + cost[self.z[:s] % self.n]) / 2
        w[s:] = CORNER
        graph = csr_matrix((w, (self.a, self.z)), shape=(2 * self.n, 2 * self.n))
        far, before, _ = dijkstra(graph, directed=False, indices=[start, start + self.n], return_predecessors=True, min_only=True)
        q = end if far[end] < far[end + self.n] else end + self.n
        way = []
        while q >= 0:
            if not way or way[-1] != q % self.n:
                way.append(int(q % self.n))
            q = before[q]
        return way[::-1]


def cables(plan):
    out = []
    for order, c in enumerate(plan["cable"]):
        kind = plan["kind"][c["kind"]]
        for k, to in enumerate(c["to"]):
            out.append(dict(order=(order, k), a=c["from"], z=to, kind=c["kind"], wires=c.get("wires", kind["wires"]), spare=kind["spare"], plug=kind.get("plug"), strong=kind.get("strong", False), stage=c.get("stage", "1")))
    return out


def lay(board, todo, ends, rounds=3):
    ways = Ways(board)
    for c in todo:
        (p, one), (q, other) = board.end(c["a"], ends), board.end(c["z"], ends)
        c["ends"], c["own"] = (p, q), [i.below for i in (one, other) if i is not None and not i.below.is_empty]
        c["start"], c["stop"] = board.cell(p), board.cell(q)
        c["clear"] = board.inside(unary_union(c["own"]).buffer(5)) if c["own"] else np.zeros(ways.n, bool)
        c["way"] = []
    todo.sort(key=lambda c: -math.dist(*c["ends"]))
    grid = np.stack(np.unravel_index(np.arange(ways.n), (board.ny, board.nx)))
    reach = int(APART // STEP)
    for _ in range(rounds):
        for c in todo:
            used = {s: np.zeros((board.ny, board.nx)) for s in (True, False)}
            for o in todo:
                if o is not c and o["way"]:
                    used[o["strong"]][tuple(grid[:, o["way"]])] += 1
            cost = board.cost.copy()
            cost[c["clear"]] = np.minimum(cost[c["clear"]], 2.0)
            away = used[not c["strong"]] > 0
            wide = away.copy()
            for k in range(1, reach + 1):
                wide[k:] |= away[:-k]
                wide[:-k] |= away[k:]
                wide[:, k:] |= away[:, :-k]
                wide[:, :-k] |= away[:, k:]
            cost[wide.ravel()] *= 1.8
            cost[away.ravel()] *= 1.5
            cost[used[c["strong"]].ravel() > 0] *= SHARED
            c["way"] = ways.find(c["start"], c["stop"], cost)
    for c in todo:
        c["way_mm"] = STEP * (len(c["way"]) - 1)
        c["mm"] = math.ceil((c["way_mm"] + c["spare"]) / 10) * 10
        c["bad"] = sum(board.cost[k] >= 100 and not c["clear"][k] for k in c["way"]) * STEP
    return todo


def size(wires):
    """Diameter of a round bundle of these wires, in mm."""
    return 1.2 * math.sqrt(sum(n * THICK[w[:2]] ** 2 for w, n in wires.items()))


def bundles(todo):
    """Steps of the grid with what runs there: {(cell, next cell): [cables]}, and those joined to straight pieces."""
    steps = defaultdict(list)
    for k, c in enumerate(todo):
        for p, q in zip(c["way"], c["way"][1:]):
            steps[min(p, q), max(p, q), c["strong"]].append(k)
    pieces = []
    left = {s: tuple(v) for s, v in steps.items()}
    while left:
        (p, q, strong), who = left.popitem()
        d = q - p
        while left.get((p - d, p, strong)) == who:
            del left[p - d, p, strong]
            p -= d
        while left.get((q, q + d, strong)) == who:
            del left[q, q + d, strong]
            q += d
        pieces.append((p, q, strong, who))
    return pieces


def paper(board, todo, pieces, out, now):
    """The board from below, so left and right are swapped: this is how it lies in front of you when the playfield is up."""
    mm = 72 / 25.4
    l, b, r, t = board.outline.bounds
    w, h = r - l + 40, t - b + 70
    c = canvas.Canvas(str(out), pagesize=(w * mm, h * mm), invariant=1)
    c.setTitle("Violet Core, wiring below the playfield")
    c.scale(mm, mm)
    c.translate(w / 2, 15 - b)
    flip = lambda p: (-p[0], p[1])

    def area(g, fill, line, width=.25):
        for q in getattr(g, "geoms", [g]):
            if q.geom_type != "Polygon" or q.is_empty:
                continue
            path = c.beginPath()
            path.moveTo(*flip(q.exterior.coords[0]))
            for v in q.exterior.coords[1:]:
                path.lineTo(*flip(v))
            path.close()
            c.setLineWidth(width), c.setStrokeColor(HexColor(line))
            if fill:
                c.setFillColor(HexColor(fill))
            c.drawPath(path, fill=1 if fill else 0)

    area(board.outline, "#fbf8f1", "#000000", .5)
    for g in board.inserts:
        area(g, "#fff2b8", "#e0c860", .2)
    for g in board.lights:
        area(g, None, "#c8b850", .2)
    ours = OURS
    for i in board.items.values():
        area(i.below, "#cfe6cf" if i.name.startswith(ours) else "#dedede", "#888888", .2)
        area(i.nuts, "#c4c4c4", "#888888", .15)
    for g in board.cuts:
        area(g, "#ffffff", "#999999", .2)
    c.setLineWidth(.25), c.setStrokeColor(HexColor("#000000"))
    for i in board.items.values():  # where the screws of the circuit boards go
        for x, y in screws(i) if i.name.startswith(ours) else ():
            c.line(-x - 3, y, -x + 3, y), c.line(-x, y - 3, -x, y + 3), c.circle(-x, y, 1.5)
    at = lambda k: (-board.x[k % board.nx], board.y[k // board.nx])
    c.setLineCap(1), c.setLineJoin(1)
    for strong in (False, True):
        for p, q, s, who in pieces:
            own = [todo[k] for k in who if todo[k]["stage"] in ("1", "now" if now else "later")]
            if s != strong or not own:
                continue
            wires = Counter()
            for o in own:
                wires.update(o["wires"])
            later = all(o["stage"] == "later" for o in own)
            net = all("network" in o["wires"] for o in own)
            c.setDash([2.5, 2.5] if later else [])
            c.setStrokeColor(HexColor(COLORS["network" if net else strong]))
            c.setLineWidth(max(.7, .75 * size(wires)))
            c.line(*at(p), *at(q))
    c.setDash([])
    c.setFont("Helvetica-Bold", 3.6)
    for p, q, s, who in pieces:  # how many wires, on the long pieces
        many = sum(sum(todo[k]["wires"].values()) for k in who if todo[k]["stage"] in ("1", "now" if now else "later"))
        (x, y), (u, v) = at(p), at(q)
        if many > 3 and math.dist((x, y), (u, v)) >= 48:
            c.setFillColor(HexColor("#ffffff")), c.circle((x + u) / 2, (y + v) / 2, 3, stroke=0, fill=1)
            c.setFillColor(HexColor("#000000")), c.drawCentredString((x + u) / 2, (y + v) / 2 - 1.3, str(many))
    for o in todo:
        if o["stage"] in ("1", "now" if now else "later"):
            for p in o["ends"]:
                c.setFillColor(HexColor(COLORS[o["strong"]])), c.circle(-p[0], p[1], 1.3, stroke=0, fill=1)
    short = {"Switch breakout ": "SW ", "Driver breakout ": "DR ", "I/O board ": "I/O ", " board": "", "Slingshot LeftSlingShot": "Left sling", "Slingshot RightSlingShot": "Right sling", "Rollover Sw": "", "Rollover ": "", "Standup target ": "", "Ore cart wheel OreWheel": "Cart ", "_Target": "",
             "Wires ": "hole "}
    c.setFillColor(HexColor("#000000"))
    done = []
    shown = [o for o in todo if o["stage"] in ("1", "now" if now else "later")]
    for name in dict.fromkeys(n for o in shown for n in (o["a"], o["z"])):
        i = board.items.get(name)
        spot = next(p for o in shown for n, p in zip((o["a"], o["z"]), o["ends"]) if n == name)
        if name.startswith(("bottom ", "left ", "top ", "interchange ")) and name.split(" ")[1] in ("switches", "drivers", "network", "48", "12"):
            continue
        for a, z in short.items():
            name = name.replace(a, z)
        big = i is not None and i.name.startswith(ours)
        x, y = (-i.below.centroid.x, i.below.centroid.y - 1) if big else (-spot[0], spot[1] + 2.2)
        while any(abs(y - v) < 3.4 and abs(x - u) < 22 for u, v in done):
            y += 3.5
        done.append((x, y))
        c.setFont("Helvetica-Bold" if big else "Helvetica", 3.6 if big else 3.1)
        c.setFillColor(HexColor("#ffffff"))
        long = c.stringWidth(name, "Helvetica-Bold" if big else "Helvetica", 3.6 if big else 3.1)
        c.setFillAlpha(.75), c.rect(x - long / 2 - .5, y - .8, long + 1, 3.8, stroke=0, fill=1), c.setFillAlpha(1)
        c.setFillColor(HexColor("#000000")), c.drawCentredString(x, y, name)
    for n in ("I/O board bottom", "I/O board left", "I/O board top", "Interchange board"):
        p = board.items[n].below.centroid
        c.setFont("Helvetica-Bold", 4.5), c.drawCentredString(-p.x, p.y - 1.5, NAMES.get(n, "Interchange"))
    c.setFont("Helvetica-Bold", 7), c.drawString(-w / 2 + 20, t + 36, "Wiring from below, " + ("stage 1" if now else "whole game: dashed comes later"))
    c.setFont("Helvetica", 4.2)
    for k, (color, what) in enumerate(((COLORS[True], "coils, 48 V and their ground, 18 AWG"), (COLORS[False], "switches, optos and 12 V, 22 AWG"), (COLORS["network"], "network"))):
        c.setStrokeColor(HexColor(color)), c.setLineWidth(2), c.line(-w / 2 + 20 + 100 * k, t + 27, -w / 2 + 32 + 100 * k, t + 27), c.drawString(-w / 2 + 35 + 100 * k, t + 25.5, what)
    c.drawString(-w / 2 + 20, t + 17, "Left and right are swapped, as you look at the board from below. A line is about three quarters as wide as the real bundle. The number is how many wires (a network cable is one). The player stands at the bottom.")
    c.save()


NAMES = {"I/O board bottom": "Bottom 3208", "I/O board left": "0804", "I/O board top": "Top 3208"}


def screws(item):
    """The screws of a circuit board, the ones that are left first when you look from below."""
    return sorted(((g.centroid.x, g.centroid.y) for g in item.screws), key=lambda p: (-round(p[0]), p[1]))


def plugs(todo, board):
    """{board: [what goes in plug 1, 2, ..]}, each as the cable and what it is there: a flipper has two."""
    out = defaultdict(list)
    for c in sorted(todo, key=lambda c: c["order"]):
        if c["a"].startswith(("Switch breakout", "Driver breakout")) and not c["z"].startswith("Driver breakout"):
            many = {"flipper coil": ("power", "hold"), "two coils": ("up", "release"), "four switches": ("up", "down")}.get(c["kind"], ("",))
            out[c["a"]] += [(c, m) for m in many]
    return out


def easy(name):
    for a, z in {"Slingshot LeftSlingShot": "left sling", "Slingshot RightSlingShot": "right sling", "Rollover SwUpperLoop": "upper loop", "Rollover SwCenterOrbit": "center orbit", "Rollover SwLeftOrbit": "left orbit",
                 "Rollover SwRightLane": "right lane", "Rollover LeftInlane": "left inlane", "Rollover RightInlane": "right inlane", "Rollover SwLeftOutlane": "left outlane", "Rollover SwRightOutlane": "right outlane",
                 "ore cart up and down": "ore cart", "Standup target AnvilTarget": "Mana Well target ", "Standup target Target001": "Mana Well target 3", "Standup target Target002": "Mana Well target 4",
                 "Ore cart wheel OreWheelL_Target": "cart, left target", "Ore cart wheel OreWheelR_Target": "cart, right target", "Wires ": "", "interchange 48 V": "interchange, 48 V"}.items():
        name = name.replace(a, z)
    if name in (f"{side} {what}" for side in ("bottom", "left", "top") for what in ("drivers", "switches")):
        return NAMES["I/O board " + name.split()[0]]
    return name[0].lower() + name[1:] if not name.startswith(("D-", "D ", "G ", "I ", "Mana", "I/O")) else name


def sheet(board, todo, plan, out):
    """boards.pdf, on letter paper: where each circuit board is screwed on, and what goes in which plug. All as seen from below."""
    mm = 72 / 25.4
    c = canvas.Canvas(str(out), pagesize=(215.9 * mm, 279.4 * mm), invariant=1)
    c.setTitle("Violet Core, circuit boards below the playfield")
    l, b, r, t = board.outline.bounds
    own = [i for i in board.items.values() if i.name.startswith(OURS)]
    own.sort(key=lambda i: (not i.name.startswith(("I/O", "Inter", "Snub", "Opto")), i.name))
    black, gray, red, blue = (HexColor(v) for v in ("#000000", "#777777", "#d02020", "#2060c0"))
    later = {"Driver breakout top"}
    title = lambda i: NAMES.get(i.name, i.name)

    def text(x, y, what, size=3, bold=False, color=black, middle=False):
        c.setFillColor(color), c.setFont("Helvetica-Bold" if bold else "Helvetica", size)
        (c.drawCentredString if middle else c.drawString)(x, y, what)

    # --- page 1: where they are ---
    c.scale(mm, mm)
    text(12, 266, "Circuit boards, seen from below", 6, True)
    text(12, 260.5, "Left and right are swapped, as you look at the board from below. The player stands at the bottom.", 3)
    k = 238 / (t - b)
    at = lambda p: (12 + (r - p[0]) * k, 14 + (p[1] - b) * k)

    def area(g, fill, line, width):
        for q in getattr(g, "geoms", [g]):
            if q.geom_type != "Polygon" or q.is_empty:
                continue
            path = c.beginPath()
            path.moveTo(*at(q.exterior.coords[0]))
            for v in q.exterior.coords[1:]:
                path.lineTo(*at(v))
            path.close()
            c.setLineWidth(width), c.setStrokeColor(HexColor(line)), c.setFillColor(HexColor(fill)), c.drawPath(path, fill=1)

    area(board.outline, "#fbf8f1", "#000000", .3)
    for i in board.items.values():
        if i not in own:
            area(i.below, "#e4e4e4", "#aaaaaa", .1)
    for g in board.cuts:
        area(g, "#ffffff", "#aaaaaa", .1)
    for n, i in enumerate(own, 1):
        area(i.below, "#cfe6cf", "#207020", .25)
    for n, i in enumerate(own, 1):
        for p in screws(i):
            c.setFillColor(black), c.circle(*at(p), .55, stroke=0, fill=1)
        x, y = at((i.below.centroid.x, i.below.centroid.y))
        text(x, y - 1.3, str(n), 3.8, True, red, True)
    x0, y = 126, 250
    text(x0, y, "Screws, in mm", 4, True), text(x0, y - 5, "from the left edge / from the front edge", 3, color=gray)
    y -= 12
    for n, i in enumerate(own, 1):
        text(x0, y, f"{n}", 3.4, True, red), text(x0 + 7, y, title(i) + (" (later)" if i.name in later else ""), 3.2, True)
        spots = [f"{r - p[0]:.1f} / {p[1] - b:.1f}" for p in screws(i)]
        for a in range(0, len(spots), 3):
            y -= 4
            text(x0 + 7, y, "     ".join(spots[a:a + 3]), 2.8)
        y -= 6
    text(x0, y - 1, "Full size, to use as a template: wiring-stage-1.pdf", 2.8, color=gray)
    c.showPage()

    # --- the other pages: what goes in which plug ---
    said = plugs(todo, board)
    ins = defaultdict(list)
    for o in todo:
        if o["z"].startswith(("Switch breakout", "Driver breakout")) or o["a"].startswith("Driver breakout") and o["z"].startswith("Driver breakout"):
            ins[o["z"]].append(o)
            if o["a"].startswith("Driver breakout"):
                ins[o["a"]].append(o)
    cards = [(n, i) for n, i in enumerate(own, 1) if i.part in plan["plugs"]]
    note = lambda o, i: "" if i.name in later else {"later": ", later", "now": ", stage 1", "1": ""}[o["stage"]]
    for a, (n, i) in enumerate(cards):
        if a % 6 == 0:
            if a:
                c.showPage()
            c.scale(mm, mm)
            text(12, 266, "What goes in which plug", 6, True)
            text(12, 260.5, "Each board as it hangs, enlarged, seen from below, the back of the machine at the top. The square is pin 1. Lengths in mm.", 3)
        x0, y0 = 12 + a % 2 * 98, 176 - a % 6 // 2 * 82
        c.setStrokeColor(HexColor("#bbbbbb")), c.setLineWidth(.2), c.rect(x0, y0, 94, 79)
        text(x0 + 3, y0 + 73, f"{n}", 4.4, True, red), text(x0 + 11, y0 + 73, i.name + (" (later)" if i.name in later else ""), 4, True)
        p = plan["plugs"][i.part]
        o, ex = i.at.transform((0, 0, 0)), i.at.transform((1, 0, 0))
        turn = -math.degrees(math.atan2(ex.y - o.y, ex.x - o.x))  # seen from the other side it turns the other way
        l1, b1, r1, t1 = p["box"]
        zoom = 2 if r1 - l1 < 40 else 1.2 if turn % 180 else 1.45
        c.saveState()
        mx, my = (l1 + r1) / 2, (b1 + t1) / 2
        c.translate(x0 + (24 if turn % 180 else 47), y0 + (36 if turn % 180 else 49))
        c.rotate(turn), c.scale(zoom, zoom), c.translate(-mx, -my)
        c.setFillColor(HexColor("#dce8f8")), c.setStrokeColor(HexColor("#1050b0")), c.setLineWidth(.2), c.roundRect(l1, b1, r1 - l1, t1 - b1, 1.5, fill=1)
        for s in screws(i):
            q = Point(s[0] - o.x, s[1] - o.y)
            u = math.radians(-turn)
            sx, sy = -q.x, q.y
            c.setFillColor(HexColor("#ffffff")), c.circle(sx * math.cos(u) - sy * math.sin(u), sx * math.sin(u) + sy * math.cos(u), 2.1, fill=1)

        def plug(first, pins, name, color):
            wide, deep = p["pitch"] * (pins - 1) + p["size"][0] * 2 - p["size"][0], p["size"][1]
            left = first[0] - p["size"][0] / 2
            c.setFillColor(HexColor("#ffffff")), c.setStrokeColor(color), c.setLineWidth(.25), c.rect(left, first[1] - deep / 2, wide, deep, fill=1)
            c.setFillColor(color), c.rect(first[0] - .5, first[1] - .5, 1, 1, stroke=0, fill=1)
            for m in range(1, pins):
                c.circle(first[0] + m * p["pitch"], first[1], .5, stroke=0, fill=1)
            c.saveState()
            c.translate(left + wide / 2, first[1] + (deep / 2 + (1.7 if len(name) < 3 or turn % 180 == 0 else 2.6)) * (-1 if first[1] > my else 1))
            c.rotate(-turn), text(0, -.8, name, 2.6 if len(name) < 2 else 2.0, True, color, True)
            c.restoreState()
        strong = "power" in p
        plug(p["in"]["first"], p["in"]["pins"], p["in"]["name"], blue)
        for q in p.get("power", ()):
            plug(q, 3, "48V", red)
        for m, q in enumerate(p["out"], 1):
            plug(q, 2, str(m), black)
        c.restoreState()
        side = turn % 180 != 0
        x, y = (x0 + 47, y0 + 65) if side else (x0 + 4, y0 + 24)
        step = 4 if not side else 5.2
        rows = [(f"{'48V' if '48 V' in o_['kind'] else 'IN' if not strong else 'DR'}", (easy(o_["a"]) if o_["z"] == i.name else "to " + easy(o_["z"])) + note(o_, i), o_["mm"], red if "48 V" in o_["kind"] else blue) for o_ in ins[i.name]]
        rows += [(str(m), easy(o_["z"]) + (f", {what}" if what else "") + note(o_, i), o_["mm"], black) for m, (o_, what) in enumerate(said[i.name], 1)]
        for m in range(len(said[i.name]) + 1, 5):
            rows.append((str(m), "free", None, gray))
        if len(rows) > 6:
            step = min(step, 3.5 if not side else 5.2)
        for tag, what, long, color in rows:
            text(x, y, tag, 2.9, True, color), text(x + 7, y, what, 2.7)
            if long:
                c.setFont("Helvetica-Bold", 2.7), c.drawRightString(x0 + 91, y, str(long))
            y -= step
    c.save()


def ready(todo, plan):
    """Which bought cables give the ends at the switch breakouts: {shop: ({(pins, length): how many}, [what is too long])}."""
    out = {}
    for shop in plan["ready"]:
        many, over = Counter(), []
        for c in (c for c in todo if c["plug"] and c["stage"] in ("1", "now") and (c["a"] + c["z"]).count("Switch breakout")):
            sizes = sorted(int(v) for v in shop[str(c["plug"])])
            fits = [v for v in sizes if v >= c["mm"]]
            if not fits:
                over.append(c)
            elif shop.get("half") and c["mm"] <= sizes[-1] / 2:
                many[c["plug"], "half"] += 1
            else:
                many[c["plug"], fits[0]] += 1
        for pins in {p for p, v in many if v == "half"}:
            many[pins, sizes[-1]] += math.ceil(many.pop((pins, "half")) / 2)
        out[shop["shop"]] = shop, many, over
    return out


OURS = ("I/O", "Switch breakout", "Driver breakout", "Snubber", "Interchange", "Opto driver")


def report(board, todo, pieces, plan, out):
    own = lambda c, now: c["stage"] in ("1", "now" if now else "later")
    say = ["# Wiring below the playfield", "", "Written by `uv run physical/playfield/wiring.py` from [wiring.toml](wiring.toml) and the drawing: don't change it by hand. Pictures, seen from below:",
           "[stage 1](playfield/wiring-stage-1.pdf) and [the whole game](playfield/wiring.pdf), both at full size. Where each circuit board is screwed on and what goes in which plug, on normal paper: [boards.pdf](playfield/boards.pdf). Which switch and coil goes where, and why: [BOARDS.md](BOARDS.md).", "",
           "A cable is as long as its way plus the spare at both ends. That spare is a guess, in `wiring.toml`: measure the first ones on the real board before cutting or ordering the rest.", ""]
    for shop, many, over in ready(todo, plan).values():
        say += [f"## Cables with their plug on, for stage 1: {shop['shop']}", "", "For the ends at our switch breakouts. " + shop["about"], "", "| Pins | Length | Number | How many |", "|---|---|---|---|"]
        say += [f"| {pins} | {long} | {shop[str(pins)][str(long)]} | {n} |" for (pins, long), n in sorted(many.items())]
        say += ["", *(["Longer than any of them, so made by hand: " + ", ".join(f"{c['z']} ({c['mm']})" for c in over) + "."] if over else []), ""]
    say += ["## Meters of wire", "", "Without waste. Buy about 20% more.", "", "| Wire | Stage 1 | Whole game |", "|---|---|---|"]
    total = {now: Counter() for now in (True, False)}
    for now in total:
        for c in (c for c in todo if own(c, now)):
            for w, n in c["wires"].items():
                total[now][w] += n * c["mm"] / 1000
    for w in sorted(total[False], reverse=True):
        if w != "network":
            say.append(f"| {w[:2]} AWG {w[3:]} | {total[True][w]:.1f} m, {total[True][w] * 3.281:.0f} ft | {total[False][w]:.1f} m, {total[False][w] * 3.281:.0f} ft |")
    for stage, title in (("1", "Cables of stage 1"), ("now", "Only in stage 1"), ("later", "Later")):
        if not any(c["stage"] == stage for c in todo):
            continue
        say += ["", f"## {title}", "", "| From | To | Wires | Way | Cable |", "|---|---|---|---|---|"]
        for c in sorted((c for c in todo if c["stage"] == stage), key=lambda c: (c["strong"], c["kind"], c["a"], c["z"])):
            wires = "network cable" if "network" in c["wires"] else f"{next(iter(c['wires']))[:2]} AWG: " + ", ".join(f"{n} {w[3:]}" for w, n in c["wires"].items())
            say.append(f"| {c['a']} | {c['z']} | {wires} | {c['way_mm']:.0f} | **{c['mm']}** |")
    say += ["", "## The thickest bundles", "", "Whole game. Diameter with guessed wire, to choose the clamps.", "", "| Where (x, y) | Cables | Wires | About |", "|---|---|---|---|"]
    rows, seen = [], set()
    for p, q, strong, who in pieces:
        c = [todo[k] for k in who if own(todo[k], False)]
        wires = sum((Counter(o["wires"]) for o in c), Counter())
        length = STEP * max(abs(q - p) // board.nx, (q - p) % board.nx if (q - p) < board.nx else 0)
        if len(c) > 2 and length >= 60:
            rows.append((size(wires), (board.x[p % board.nx], board.y[p // board.nx]), (board.x[q % board.nx], board.y[q // board.nx]), len(c), sum(wires.values()), strong))
    for d, p, q, n, many, strong in sorted(rows, reverse=True)[:12]:
        say.append(f"| {p[0]:.0f}, {p[1]:.0f} to {q[0]:.0f}, {q[1]:.0f} | {n} {'coils' if strong else 'switches and network'} | {many} | {d:.0f} mm |")
    cells = {strong: len({s for c in todo if c["strong"] == strong for s in c["way"]}) * STEP for strong in (True, False)}
    say += ["", f"Together the bundles are {sum(cells.values()) / 1000:.1f} m long. With a clamp every {CLAMP:.0f} mm that is about {sum(cells.values()) / CLAMP:.0f} clamps.", ""]
    out.write_text("\n".join(say), encoding="utf-8", newline="\n")
    return total, cells


def main():
    a = make.options(__doc__)
    with contextlib.redirect_stdout(io.StringIO()):
        items, space, spec = make.draw(a)
    plan = tomllib.loads((make.HERE.parent / "wiring.toml").read_text(encoding="utf-8"))
    board = Board(items, space, spec, plan)
    todo = lay(board, cables(plan), plan["end"])
    pieces = bundles(todo)
    sheet(board, todo, plan, make.HERE / "boards.pdf")
    paper(board, todo, pieces, make.HERE / "wiring-stage-1.pdf", True)
    paper(board, todo, pieces, make.HERE / "wiring.pdf", False)
    total, cells = report(board, todo, pieces, plan, make.HERE.parent / "WIRING.md")
    print(f"{len(todo)} cables. Stage 1: " + ", ".join(f"{w} {m:.1f} m" for w, m in total[True].items()))
    print(f"bundles: {cells[True] / 1000:.1f} m for coils, {cells[False] / 1000:.1f} m for the rest")
    for c in todo:
        if c["bad"]:
            print(f"  crosses a mech or an opening for {c['bad']:.0f} mm: {c['a']} to {c['z']}")


if __name__ == "__main__":
    main()
