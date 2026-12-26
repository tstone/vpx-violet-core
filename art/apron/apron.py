# Makes the apron: a timber retaining wall on the left, a rock fall with crystals on the right, a board for each card
# and the wooden cover over the plunger. Run it with Blender (5.3 or newer), from the root of the repo:
#
#   blender -b --factory-startup -P art/apron/apron.py            writes virtual/table/meshes/Apron_*.glb and virtual/table/images/Apron_*.png
#   blender -b --factory-startup -P art/apron/apron.py -- draft   the same with small, quick pictures
#
# 1 Blender unit = 1 VPX unit. All positions below are table positions (x, y, height), turned into Blender's by W().
import bpy, bmesh, math, os, random, sys
from mathutils import Matrix, Vector, noise as mnoise

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
DRAFT = "draft" in sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else False
METRES = .00053975          # one VPX unit
UP = Vector((0, 0, 1))
bpy.ops.wm.read_factory_settings(use_empty=True)
sc = bpy.context.scene
parts = {"Wood": [], "Iron": [], "Rock": [], "Crystal": [], "Dark": []}

# ---- where things have to stay
# The ball rolls against the two slanted edges, and three balls wait under the right one: nothing hangs lower than ROOF there.
LA, LB = Vector((22, 1739)), Vector((309, 1953))        # the left edge
RA, RB = Vector((598, 1931)), Vector((855, 1744))       # the right edge
ROOF = 55
CARD_W, CARD_H = 270, 147
CARD_X = (170, 725)                                     # the middle of each card
CARD_Y, CARD_Z, CARD_TILT = 2056, 82, math.radians(11)
LAMPS = ((148, 1874), (726, 1874))                      # the feet of the two flipper spotlights, at height 64
def lid(y): return (45 + .16 * (2140.6 - y) * .53975) / .53975      # the highest anything may stand: 5 mm below the glass of the lowest real cabinet

def W(x, y, z): return Vector((x, -y, z))
def left_edge(y): return LA.x + (y - LA.y) * (LB.x - LA.x) / (LB.y - LA.y)
def right_edge(x): return RA.y + (x - RA.x) * (RB.y - RA.y) / (RB.x - RA.x)

# ---- shapes
def mesh_obj(verts, faces, group):
    me = bpy.data.meshes.new(group); me.from_pydata([tuple(v) for v in verts], [], faces); me.validate(); me.update()
    ob = bpy.data.objects.new(group, me); sc.collection.objects.link(ob); parts[group].append(ob); return ob

def bevel(ob, width, angle=35):
    b = ob.modifiers.new("b", "BEVEL"); b.width = width; b.segments = 2; b.limit_method = "ANGLE"; b.angle_limit = math.radians(angle); return ob

def bar(p0, p1, side, w, d, group="Wood", bv=2.4):
    """a beam from p0 to p1, w wide along side and d thick; the wood grain follows it"""
    side = Vector(side); t = (p1 - p0).normalized(); side = (side - t * side.dot(t)).normalized(); n = t.cross(side)
    v = [p + side * a * w / 2 + n * b * d / 2 for p in (p0, p1) for a, b in ((-1, -1), (1, -1), (1, 1), (-1, 1))]
    ob = mesh_obj(v, [(3, 2, 1, 0), (4, 5, 6, 7), (0, 1, 5, 4), (1, 2, 6, 5), (2, 3, 7, 6), (3, 0, 4, 7)], group)
    h = p0.x * 3.1 + p0.y * 1.7 + p1.z * 2.3; at = ob.data.attributes.new("gv", "FLOAT_VECTOR", "POINT")
    for i, q in enumerate(v): e = q - p0; at.data[i].vector = (e.dot(t) * .07 + h, e.dot(side) + h * .7, e.dot(n))
    return bevel(ob, bv)

def bolt(c, n, r):
    q = Vector(n).normalized().to_track_quat("Z", "Y"); v, f = [], []
    rows = ((r * 1.35, -1), (r * 1.35, .5), (r, .5), (r, r * .9), (r * .7, r * .9 + .5))
    for rr, z in rows: v += [c + q @ Vector((rr * math.cos(math.pi * i / 3), rr * math.sin(math.pi * i / 3), z)) for i in range(6)]
    for k in range(len(rows) - 1): f += [(k * 6 + i, k * 6 + (i + 1) % 6, k * 6 + 6 + (i + 1) % 6, k * 6 + 6 + i) for i in range(6)]
    f.append(tuple(range(24, 30))); mesh_obj(v, f, "Iron")

def hull(points, group, bv, flat):
    bm = bmesh.new(); vs = [bm.verts.new(p) for p in points]; g = bmesh.ops.convex_hull(bm, input=vs)
    bmesh.ops.delete(bm, geom=list({e for e in g["geom_interior"] + g["geom_unused"] if isinstance(e, bmesh.types.BMVert)}), context="VERTS")
    bmesh.ops.dissolve_limit(bm, angle_limit=math.radians(flat), verts=bm.verts, edges=bm.edges)
    me = bpy.data.meshes.new(group); bm.to_mesh(me); bm.free()
    ob = bpy.data.objects.new(group, me); sc.collection.objects.link(ob); parts[group].append(ob); return bevel(ob, bv)

def inside(x, y, gap=2):
    """moves a point of a rock off the ball's side of the right edge, and off the plunger lane"""
    n = Vector((-(RB.y - RA.y), RB.x - RA.x)).normalized(); d = (Vector((x, y)) - RA).dot(n) - gap
    if d < 0: x, y = x - n.x * d, y - n.y * d
    return min(870, x), min(2148, y)

def boulder(x, y, top, w, d, seed, low=ROOF, clip=True):
    """a chipped block of rock, w by d on the ground, from low up to top"""
    r = random.Random(seed); top = min(top, lid(y) - 14); h = top - low; lx, ly = r.uniform(-.17, .17) * w, r.uniform(-.2, .12) * d; pts = []
    for level, size, k in ((0, .92, 6), (.45, 1.06, 6), (.8, .74, 5), (1, .34, 4)):
        o = r.uniform(0, 6.28)
        for i in range(k):
            a = o + 2 * math.pi * (i + r.uniform(-.27, .27)) / k; e = size * r.uniform(.84, 1.14)
            u, v = math.cos(a) * w / 2 * e, math.sin(a) * d / 2 * e
            px, py = x + u + lx * level, y + v + ly * level
            if clip: px, py = inside(px, py)
            pts.append(W(px, py, max(low, low + h * (level + (r.uniform(-.12, .08) if level else 0)))))
    return hull(pts, "Rock", 1.9, 13)

def crystal(base, az, tilt, length, r, seed, sides=6):
    rnd = random.Random(seed); az, tilt = math.radians(az), math.radians(tilt)
    d = Vector((math.sin(tilt) * math.cos(az), math.sin(tilt) * math.sin(az), math.cos(tilt))); q = d.to_track_quat("Z", "Y")
    ring = [(2 * math.pi * (i + rnd.uniform(0, .3)) / sides, rnd.uniform(.86, 1.12)) for i in range(sides)]; shoulder = length * rnd.uniform(.70, .80); v = []
    for h, k in ((0, .82), (shoulder * .55, 1.0)): v += [Vector((math.cos(a) * r * m * k, math.sin(a) * r * m * k, h)) for a, m in ring]
    v += [Vector((math.cos(a) * r * m * .97, math.sin(a) * r * m * .97, shoulder + rnd.uniform(-.28, .28) * r)) for a, m in ring]
    v += [Vector((r * .18, 0, length)), Vector((-r * .10, r * .08, length * .985))]
    ob = hull([base + q @ p for p in v], "Crystal", max(.8, r * .09), 6); ob.modifiers[0].angle_limit = math.radians(12); return ob

def rock_top(x, y):
    """how high the rock is at a spot"""
    bpy.context.view_layer.update(); hit, at, *_ = sc.ray_cast(bpy.context.evaluated_depsgraph_get(), W(x, y, 400), -UP); return at.z

def cluster(x, y, items, seed, crust=7):
    """crystals (direction, lean, how far out, radius) that begin to break through the rock: only their tips show, between pushed-up splinters of stone"""
    r = random.Random(seed); z = rock_top(x, y); R = max(q for *_, q in items) * 1.5; deep = min(45, z - ROOF - 6)
    for k, (az, tl, out, q) in enumerate(items):
        a, t = math.radians(az), math.radians(tl); d = Vector((math.sin(t) * math.cos(a), math.sin(t) * math.sin(a), math.cos(t)))
        out = min(out, lid(y) - z); at = W(x, y, z) + Vector((math.cos(a), math.sin(a), 0)) * q * 1.25 * (k > 0)
        crystal(at - d * deep / d.z, az, tl, (deep + out) / d.z, q, seed + k)
    for i in range(crust):
        a = 2 * math.pi * (i + r.uniform(-.25, .25)) / crust; px, py = inside(x + math.cos(a) * R * 1.5, y + math.sin(a) * R * 1.5, 8)
        boulder(px, py, z + r.uniform(2, 9), R * r.uniform(.7, 1.1), R * r.uniform(.7, 1.1), seed * 10 + i, max(ROOF, z - 18))
    GLOW.append((W(x, y, z + 4), R * 3.4))
GLOW = []

# ---- left: the retaining wall, built like the one in the back corner: posts, rough boards between them, each panel its own height
rw = random.Random(31)
T = (LB - LA).normalized(); N = Vector((-T.y, T.x)); LENGTH = (LB - LA).length      # along the edge, and away from the ball
def L(s, off, z): p = LA + T * s + N * off; return W(p.x, p.y, z)
across, along = Vector((N.x, -N.y, 0)), Vector((T.x, -T.y, 0))
FLOOR = 40
POSTS, TOPS, CAPS = (12, 122, 238, LENGTH - 9), (90, 68, 80), (106, 94, 90, 96)     # the middle one is low: a spotlight shines over it
for (a, b), top in zip(zip(POSTS, POSTS[1:]), TOPS):
    z = 0
    while z < top - 8:
        h = min(rw.uniform(21, 27), top - z); e, d = rw.uniform(-1.3, 1.3), rw.uniform(-1, 1.2); m = a + (b - a) * rw.uniform(.36, .64)
        ends = ((a - 5, m - 1), (m + 1, b + 5)) if rw.random() < .35 else ((a - 5, b + 5),)
        for i, (s0, s1) in enumerate(ends):
            bar(L(s0, 5.5 + d / 2, z + h / 2 + e), L(s1, 5.5 + d / 2, z + h / 2 - e), UP, h - 1.6, 8 + d, "Wood", 2)
            for s in (s0 + 17, s1 - 17):
                if z > FLOOR - 12: bolt(L(s, 10 + d, z + h / 2), across, 2.3)
        z += h
for k, (s, top) in enumerate(zip(POSTS, CAPS)):
    w = 23 + k % 2 * 3
    bar(L(s + rw.uniform(-1.5, 1.5), 19, 0), L(s, 18, top), along, w, 18, "Wood", 3)
    bar(L(s, 19, top - 25), L(s, 19, top - 14), along, w + 5, 21, "Iron", 1.6); bolt(L(s, 30, top - 19.5), across, 4.2)
bar(L(26, 14, 46), L(64, 14, 84), UP, 15, 5, "Wood", 1.8); bar(L(330, 14, 48), L(268, 14, 72), UP, 14, 5, "Wood", 1.8)      # patched with knee boards
for s, z in ((30, 51), (60, 79), (324, 51), (274, 70)): bolt(L(s, 17, z), across, 2.6)
# the floor behind the wall
y = 1764
while y < 2150:
    d = min(rw.uniform(23, 30), 2150 - y); x1 = min(left_edge(y) - 14, 314); xs = [24, x1]
    if x1 > 150: xs.insert(1, rw.uniform(.3, .7) * x1)
    for x0, x2 in zip(xs, xs[1:]): bar(W(x0 + .8, y + d / 2, FLOOR - 4 + rw.uniform(-1, 1)), W(x2 - .8, y + d / 2 + rw.uniform(-1, 1), FLOOR - 4 + rw.uniform(-1, 1)), (0, 1, 0), d - 1.8, 8, "Wood", 2)
    y += d
# the lamp's block
x, y = LAMPS[0]
for k, z in enumerate((FLOOR + 6, FLOOR + 18)):
    for q in (-12, 12): bar(*((W(x - 27, y + q, z), W(x + 27, y + q, z)) if k else (W(x + q, y - 24, z), W(x + q, y + 26, z))), UP, 12, 20, "Wood", 2.2)
# a pickaxe left leaning on the wall
g0, g1 = W(250, 1972, FLOOR + 5), L(246, 24, 100)
bar(g0, g1, along, 7.5, 9, "Wood", 2.6); d = (g1 - g0).normalized(); head = g1 - d * 9
arm = [(-46, -13), (-30, -4), (-13, 0), (13, 0), (30, -4), (46, -13)]
for (a, da), (b, db) in zip(arm, arm[1:]):
    thick = 13 if abs(a + b) < 1 else 10.5 if abs(a + b) < 50 else 7
    bar(head + along * a + d * da, head + along * b + d * db, d, thick, thick * .8, "Iron", 1.8)

# ---- middle: a sill along the drain, a plank deck, and rubble from the rock fall on top
SILL = ((304, 1966), (366, 1999), (440, 2008), (514, 1998), (572, 1967))
for (a, b), z in zip(zip(SILL, SILL[1:]), (60.5, 60, 61, 60)):
    a, b = Vector(a), Vector(b); t = (b - a).normalized() * 5
    bar(W(*(a - t), z), W(*(b + t), z), UP, 11, 19, "Wood", 2.4)
for x, y in SILL[1:4]: bar(W(x - 8, y + 1, 61), W(x + 8, y + 1, 61), UP, 13.5, 22, "Iron", 1.4); bolt(W(x, y + 1, 67.5), UP, 3.6)
y = 2010
while y < 2150:
    d = min(rw.uniform(24, 31), 2150 - y); m = rw.uniform(390, 500)
    for x0, x1 in ((312, m), (m, 592)): bar(W(x0 + .8, y + d / 2, 59 + rw.uniform(-1, 1)), W(x1 - .8, y + d / 2 + rw.uniform(-1, 1), 59 + rw.uniform(-1, 1)), (0, 1, 0), d - 1.8, 8, "Wood", 2)
    y += d
bar(W(312, 1996, 58), W(350, 1996, 58), (0, 1, 0), 27, 8, "Wood", 2); bar(W(312, 1977, 58), W(320, 1977, 58), (0, 1, 0), 12, 8, "Wood", 2)      # the corner behind the sill
bar(W(313, 1972, 52), W(313, 2150, 52), UP, 26, 9, "Wood", 2.2)                       # the step down to the left floor
mesh_obj([W(300, 2002, ROOF - .5), W(872, 1990, ROOF - .5), W(872, 2150, ROOF - .5), W(300, 2150, ROOF - .5)], [(3, 2, 1, 0)], "Dark")
mesh_obj([W(560, 1964, ROOF - .5), W(600, 1933, ROOF - .5), W(855, 1748, ROOF - .5), W(871, 1748, ROOF - .5), W(871, 1992, ROOF - .5), W(560, 1992, ROOF - .5)], [(5, 4, 3, 2, 1, 0)], "Dark")

# ---- right: the rock fall, highest in the corner by the plunger lane
def height(x, y):
    """how high the rock may stand: high in the corner, low by the drain, and clear of the spotlight"""
    corner = max(0, 1 - math.hypot((x - 846) / 230, (y - 1812) / 190)); z = 74 + 40 * corner
    lx, ly = LAMPS[1]; near = math.hypot(x - lx + 6, y - ly + 8)
    return min(z, 63.5 + max(0, near - 38) * .8)
rr = random.Random(77)
for k in range(9):                                       # the face towards the ball; thin, there are balls behind it
    q = RA.lerp(RB, (k + .5) / 9); n = Vector((-(RB.y - RA.y), RB.x - RA.x)).normalized() * 13
    boulder(q.x + n.x, q.y + n.y, 62, 46, 22, 400 + k, 0)
boulder(860, 1782, 62, 20, 66, 420, 0, False)
spots = []
for size, gap, sink, tries in ((84, 47, 4, 900), (58, 33, 9, 700), (36, 21, 9, 2500)):      # big blocks first, then smaller ones in the gaps
    for _ in range(tries):
        x, y = rr.uniform(572, 868), rr.uniform(1762, 1976)
        if y < right_edge(min(x, 855)) + 7 or x < 598 and y < 1956 or any(math.hypot(x - a, y - b) < (gap + g) / 2 for a, b, g in spots): continue
        spots.append((x, y, gap)); lamp = math.hypot(x - LAMPS[1][0], y - LAMPS[1][1]) < 52
        boulder(x, y, height(x, y) - sink + (0 if lamp else rr.uniform(-9, 15)), size * rr.uniform(.8, 1.12), size * rr.uniform(.72, .98), 1000 + len(spots))
boulder(LAMPS[1][0], LAMPS[1][1] + 1, 65, 56, 50, 431)   # a flat stone for the lamp to stand on
hx, hy = LAMPS[1]; hull([W(hx + a, hy + b, z) for a in (-19, 19) for b in (-17, 17) for z in (56, 64.4)], "Rock", 2.5, 13)
for x, y, top, w, d in ((846, 1786, 150, 60, 70), (858, 1838, 138, 52, 66), (808, 1800, 118, 54, 48), (856, 1900, 112, 46, 64), (818, 1862, 104, 56, 54), (862, 1958, 96, 40, 56), (640, 1934, 84, 50, 40)):
    boulder(x, y, top, w, d, int(x + y))
# rocks lapping over the corners of the card's board, and the tail of the slide running out over the deck
for x, y, top, w, d in ((580, 1990, 92, 46, 44), (574, 2030, 82, 40, 42), (577, 2084, 78, 38, 46), (572, 2130, 80, 44, 40), (866, 2012, 100, 26, 52), (640, 1978, 98, 48, 30), (712, 1976, 96, 40, 26), (790, 1976, 104, 56, 32), (848, 1982, 108, 48, 38),
                        (540, 2010, 80, 46, 38), (538, 2052, 78, 42, 40), (544, 2098, 76, 38, 36), (505, 2028, 74, 34, 30), (512, 2076, 77, 40, 34), (508, 2124, 72, 30, 28), (478, 2052, 72, 26, 24), (474, 2098, 71, 24, 26), (440, 2030, 69, 18, 16), (446, 2078, 70, 20, 18), (418, 2110, 69, 16, 15), (392, 2040, 68, 13, 12), (462, 2132, 69, 18, 16), (366, 2092, 67, 10, 11)):
    boulder(x, y, top, w, d, int(3 * x + y), 58)
for x, y, top, w, d in ((276, 2000, 56, 24, 20), (296, 1990, 58, 22, 22), (44, 1900, 52, 20, 18), (60, 1918, 49, 13, 12)): boulder(x, y, top, w, d, int(3 * x + y), FLOOR - 1, False)
cluster(842, 1824, ((100, 8, 19, 15), (190, 26, 13, 11.5), (-60, 24, 12, 11), (30, 28, 9, 8.5)), 51)
cluster(812, 1926, ((110, 8, 17, 13), (185, 24, 12, 10.5), (15, 26, 11, 9.5), (-90, 26, 9, 8)), 57)
cluster(620, 1954, ((70, 8, 14, 11), (170, 26, 10, 8.5), (-10, 26, 9, 8)), 63)
cluster(526, 2064, ((110, 10, 15, 12), (-70, 26, 11, 9), (190, 28, 10, 9), (20, 26, 9, 8)), 69)
for k, (x, y, q) in enumerate(((838, 1862, 7), (829, 1880, 5.5), (824, 1899, 6.5), (786, 1916, 6), (767, 1908, 5), (802, 1836, 6))):      # and small ones along the cracks between them
    cluster(x, y, ((40 + 70 * k, 12, 9, q), (220 + 70 * k, 22, 6, q * .75)), 80 + k, 3)

# ---- the two card boards: planks on a frame, tilted towards the player. Cards are parts of their own, so their pictures are easy to change
def B(cx, u, v, h): return W(cx + u, CARD_Y - v * math.cos(CARD_TILT) + h * math.sin(CARD_TILT), CARD_Z + v * math.sin(CARD_TILT) + h * math.cos(CARD_TILT))
face = B(0, 0, 0, 1) - B(0, 0, 0, 0); slope = B(0, 0, 1, 0) - B(0, 0, 0, 0)
cards = []
for name, cx in zip(("Rules", "Title"), CARD_X):
    for k in range(5):
        v = -62 + k * 31; e = rw.uniform(-3, 3)
        bar(B(cx, -143 + e, v, -6 + rw.uniform(-.6, .4)), B(cx, 143 + e * .6, v, -6), slope, 29.6, 8, "Wood", 2)
    for s in (-1, 1):
        for q in (-1, 1):                                # an iron clip over each corner of the card
            a, b = B(cx, s * 137, q * 58, 1), B(cx, s * 119, q * 75.5, 1)
            bar(a, b, face, 3.4, 11, "Iron", 1); bolt(B(cx, s * 129.5, q * 68, 2.6), face, 2.5)
    if cx < 400:                                         # the left one stands on legs, the right one lies on the rock
        for u in (-118, 118):
            for v in (-50, 50): p = B(cx, u, v, -9); bar(W(p.x, -p.y, FLOOR - 2), p, (1, 0, 0), 16, 16, "Wood", 2.4)
        bar(B(cx, -138, -71, -14), B(cx, 138, -71, -14), slope, 12, 12, "Wood", 2.2)
    x0, x1, y0, y1 = -CARD_W / 2, CARD_W / 2, -CARD_H / 2, CARD_H / 2
    me = bpy.data.meshes.new(name); me.from_pydata([tuple(B(cx, u, v, -.6)) for u, v in ((x0, y0), (x1, y0), (x1, y1), (x0, y1))], [], [(0, 1, 2, 3)])
    uv = me.uv_layers.new(name="UVMap")
    for l, c in zip(uv.data, ((0, 1), (1, 1), (1, 0), (0, 0))): l.uv = c
    ob = bpy.data.objects.new("ApronCard_" + name, me); sc.collection.objects.link(ob); ob.hide_render = True; cards.append(ob)

# ---- the cover over the plunger: boards with a slot to see the plunger through
for x, w in ((879, 11), (921, 19), (940.5, 19)): bar(W(x, 1992, 59), W(x + rw.uniform(-.4, .4), 2146, 59), (1, 0, 0), w - .8, 8, "Wood", 1.8)
for y in (1998, 2138):
    bar(W(873, y, 65), W(950, y + rw.uniform(-1, 1), 65), (0, 1, 0), 17, 7, "Wood", 2)
    for x in (880, 921, 942): bolt(W(x, y, 68.5), UP, 2.6)

# ---- one mesh per material
bpy.context.evaluated_depsgraph_get(); joined = {}
for g, obs in parts.items():
    bpy.ops.object.select_all(action="DESELECT")
    for o in obs: o.select_set(True); bpy.context.view_layer.objects.active = o
    bpy.ops.object.convert(target="MESH"); bpy.ops.object.join(); ob = joined[g] = bpy.context.view_layer.objects.active
    bpy.ops.object.mode_set(mode="EDIT"); bpy.ops.mesh.select_all(action="SELECT")
    if g != "Dark": bpy.ops.mesh.normals_make_consistent(inside=False)
    bpy.ops.mesh.quads_convert_to_tris(); bpy.ops.object.mode_set(mode="OBJECT")
    c = [v.co for v in ob.data.vertices]
    print(f"APRON {g}: {len(ob.data.polygons)} triangles, x {min(v.x for v in c):.0f} to {max(v.x for v in c):.0f}, y {-max(v.y for v in c):.0f} to {-min(v.y for v in c):.0f}, height {min(v.z for v in c):.0f} to {max(v.z for v in c):.0f}")
def worst(ob, low):          # how far anything reaches over the two edges the ball rolls along
    n = Vector((-(RB.y - RA.y), RB.x - RA.x)).normalized(); out = 0
    for v in ob.data.vertices:
        if v.co.z >= low: continue
        p = Vector((v.co.x, -v.co.y))
        if p.x < 309: out = max(out, -(p - LA).dot(N))
        elif p.x > 598 and p.x < 855: out = max(out, -(p - RA).dot(n))
    return out
for g, ob in joined.items(): print(f"APRON {g}: over the edge by {worst(ob, 999):.1f}")
under = [v.co for g in ("Wood", "Iron", "Rock", "Dark") for v in joined[g].data.vertices if v.co.z < 54 and 330 < v.co.x < 870 and 1960 < -v.co.y < 2062]
top = max((v.co.z - lid(-v.co.y), g) for g, ob in joined.items() for v in ob.data.vertices)
print(f"APRON closest to the lid: {-top[0]:.1f} below it ({top[1]})")
print("APRON lowest over the drain and trough:", round(min((v.z for v in under), default=54), 1))

# ---- colours, the same as on the back wall
cm = joined["Crystal"].data; col = cm.color_attributes.new("facet", "FLOAT_COLOR", "CORNER")       # every facet its own brightness
for p in cm.polygons:
    vs = [cm.vertices[i].co for i in p.vertices]; longest = max((vs[i] - vs[i - 1]).length for i in range(len(vs))); thin = 2 * p.area / max(longest, .001)
    n = p.normal; k = 2.3 if thin < 2.4 else .62 + .75 * (abs(math.sin(n.x * 31.7 + n.y * 17.3 + n.z * 53.1) * 4375.5) % 1)
    for li in p.loop_indices: col.data[li].color = (k, k, k, 1)

def mat(name, build):
    m = bpy.data.materials.new(name); m.use_nodes = True; joined[name].data.materials.clear(); joined[name].data.materials.append(m)
    return build(m.node_tree)
def crystal_color(nt):
    L = nt.links.new; geo = nt.nodes.new("ShaderNodeNewGeometry"); sep = nt.nodes.new("ShaderNodeSeparateXYZ"); L(geo.outputs["Position"], sep.inputs[0])
    mr = nt.nodes.new("ShaderNodeMapRange"); mr.inputs[1].default_value = 62; mr.inputs[2].default_value = 138; L(sep.outputs["Z"], mr.inputs[0])
    n = nt.nodes.new("ShaderNodeTexNoise"); n.inputs["Scale"].default_value = .035; n.inputs["Detail"].default_value = 6; L(geo.outputs["Position"], n.inputs["Vector"])
    a = nt.nodes.new("ShaderNodeMath"); a.operation = "MULTIPLY_ADD"; a.inputs[1].default_value = .55; a.inputs[2].default_value = -.27; L(n.outputs[0], a.inputs[0])
    s = nt.nodes.new("ShaderNodeMath"); L(mr.outputs[0], s.inputs[0]); L(a.outputs[0], s.inputs[1])
    r = nt.nodes.new("ShaderNodeValToRGB"); e = r.color_ramp.elements; stops = ((0, (.35, 1, .95)), (.25, (.02, .5, .72)), (.5, (.02, .12, .6)), (.78, (.2, .04, .58)), (1, (.6, .25, .95)))
    while len(e) < len(stops): e.new(.5)
    for k, (p, c) in enumerate(stops): e[k].position = p; e[k].color = (*c, 1)
    L(s.outputs[0], r.inputs[0]); at = nt.nodes.new("ShaderNodeAttribute"); at.attribute_name = "facet"
    mx = nt.nodes.new("ShaderNodeVectorMath"); mx.operation = "MULTIPLY"; L(r.outputs[0], mx.inputs[0]); L(at.outputs["Color"], mx.inputs[1]); return mx.outputs[0]
def worn(dark, light, rust, edge, amount, wood=False):
    # Several sizes of variation at once, and the contrast itself drifts from place to place, so it never reads as a repeating spot.
    def f(nt):
        L = nt.links.new; geo = nt.nodes.new("ShaderNodeNewGeometry")
        def val(x, sock):
            if isinstance(x, (int, float)): sock.default_value = x
            else: L(x, sock)
        def m2(op, a, c): m = nt.nodes.new("ShaderNodeMath"); m.operation = op; val(a, m.inputs[0]); val(c, m.inputs[1]); return m.outputs[0]
        def noise(scale, lo, hi, detail=4, dist=0, vec=None, ofs=0):
            n = nt.nodes.new("ShaderNodeTexNoise"); n.inputs["Scale"].default_value = scale; n.inputs["Detail"].default_value = detail; n.inputs["Roughness"].default_value = .62; n.inputs["Distortion"].default_value = dist
            va = nt.nodes.new("ShaderNodeVectorMath"); va.operation = "ADD"; L(vec or geo.outputs["Position"], va.inputs[0]); va.inputs[1].default_value = (ofs, ofs * 1.7, ofs * .6); L(va.outputs[0], n.inputs["Vector"])
            m = nt.nodes.new("ShaderNodeMapRange"); m.interpolation_type = "SMOOTHSTEP"; m.inputs[1].default_value = .3; m.inputs[2].default_value = .7; m.inputs[3].default_value = lo; m.inputs[4].default_value = hi; L(n.outputs[0], m.inputs[0]); return m.outputs[0]
        def mix(fac, a, c):
            m = nt.nodes.new("ShaderNodeMix"); m.data_type = "RGBA"; val(fac, m.inputs[0])
            for s, x in ((m.inputs[6], a), (m.inputs[7], c)):
                if isinstance(x, tuple): s.default_value = (*x, 1)
                else: L(x, s)
            return m.outputs[2]
        if wood:
            at = nt.nodes.new("ShaderNodeAttribute"); at.attribute_name = "gv"; gv = at.outputs["Vector"]
            t = m2("ADD", m2("ADD", noise(.30, -.26, .26, 5, .4, gv), noise(.85, -.13, .13, 3, 0, gv, 31)), noise(.011, -.16, .16, 3, 0, None, 70))
        else: t = m2("ADD", m2("ADD", noise(.010, -.24, .24, 3), noise(.037, -.15, .15, 6, .6, None, 40)), noise(.19, -.10, .10, 6, 0, None, 90))
        c = mix(m2("ADD", .5, m2("MULTIPLY", t, noise(.008, .35, 1.15, 2, 0, None, 200))), dark, light)
        patch = m2("MAXIMUM", m2("MULTIPLY", noise(.026, -.9 + amount * 2, 1.0, 8, 1.2, None, 300), noise(.009, 0, 1, 2, 0, None, 400)), 0)
        speck = m2("MULTIPLY", m2("MAXIMUM", noise(.13, -1.5, 1.0, 5, .5, None, 500), 0), noise(.014, 0, .6, 2, 0, None, 600))
        c = mix(m2("MINIMUM", m2("ADD", m2("MULTIPLY", patch, .6), m2("MULTIPLY", speck, .4)), .7), c, rust)
        isl = nt.nodes.new("ShaderNodeMapRange"); isl.inputs[3].default_value = .74 if wood else .88; isl.inputs[4].default_value = 1.2 if wood else 1.1; L(geo.outputs["Random Per Island"], isl.inputs[0])
        k = nt.nodes.new("ShaderNodeVectorMath"); k.operation = "SCALE"; L(c, k.inputs[0]); L(isl.outputs[0], k.inputs["Scale"]); c = k.outputs[0]
        bv = nt.nodes.new("ShaderNodeBevel"); bv.samples = 8; bv.inputs[0].default_value = 2.6; dt = nt.nodes.new("ShaderNodeVectorMath"); dt.operation = "DOT_PRODUCT"; L(bv.outputs[0], dt.inputs[0]); L(geo.outputs["True Normal"], dt.inputs[1])
        ed = nt.nodes.new("ShaderNodeMapRange"); ed.inputs[1].default_value = .999; ed.inputs[2].default_value = .8; L(dt.outputs["Value"], ed.inputs[0])
        return mix(m2("MULTIPLY", ed.outputs[0], noise(.03, .15, .75, 5, 0, None, 700)), c, edge)
    return f
colors = {"Wood": mat("Wood", worn((.060, .046, .040), (.165, .125, .100), (.05, .035, .03), (.30, .235, .185), .25, True)),
          "Rock": mat("Rock", worn((.075, .038, .016), (.22, .12, .044), (.62, .36, .07), (.50, .34, .16), .07)),
          "Iron": mat("Iron", worn((.115, .14, .18), (.225, .265, .325), (.27, .145, .075), (.48, .54, .61), .16)),
          "Dark": mat("Dark", worn((.006, .004, .008), (.022, .013, .014), (.03, .012, .05), (.05, .03, .05), .1)),
          "Crystal": mat("Crystal", crystal_color)}
nt = joined["Rock"].data.materials[0].node_tree; geo = nt.nodes.new("ShaderNodeNewGeometry")           # the crystals tint the rock around them
for c, rad in GLOW:
    ds = nt.nodes.new("ShaderNodeVectorMath"); ds.operation = "DISTANCE"; nt.links.new(geo.outputs["Position"], ds.inputs[0]); ds.inputs[1].default_value = c
    mr = nt.nodes.new("ShaderNodeMapRange"); mr.interpolation_type = "SMOOTHSTEP"; mr.inputs[1].default_value = rad * .25; mr.inputs[2].default_value = rad; mr.inputs[3].default_value = .44; mr.inputs[4].default_value = 0; nt.links.new(ds.outputs["Value"], mr.inputs[0])
    mx = nt.nodes.new("ShaderNodeMix"); mx.data_type = "RGBA"; nt.links.new(mr.outputs[0], mx.inputs[0]); nt.links.new(colors["Rock"], mx.inputs[6]); mx.inputs[7].default_value = (.02, .24, .50, 1); colors["Rock"] = mx.outputs[2]

# ---- bake colour and shadow into one picture per material, and write the models
sc.render.engine = "CYCLES"; sc.cycles.samples = 4 if DRAFT else 24; sc.cycles.use_denoising = False; sc.view_settings.view_transform = "Standard"
def export(ob, name):
    ob.data.transform(Matrix.Scale(METRES, 4)); ob.name = name
    bpy.ops.object.select_all(action="DESELECT"); ob.hide_set(False); ob.select_set(True)
    bpy.ops.export_scene.gltf(filepath=os.path.join(ROOT, "virtual", "table", "meshes", name + ".glb"), export_format="GLB", use_selection=True, export_yup=True, export_materials="NONE", export_animations=False, export_normals=True, export_texcoords=True)
for g, size in (("Rock", 2048), ("Wood", 2048), ("Iron", 1024), ("Crystal", 512), ("Dark", 128)):
    if DRAFT: size //= 2
    ob = joined[g]; bpy.ops.object.select_all(action="DESELECT"); ob.select_set(True); bpy.context.view_layer.objects.active = ob
    ob.data.uv_layers.new(name="UVMap"); bpy.ops.object.mode_set(mode="EDIT"); bpy.ops.mesh.select_all(action="SELECT"); bpy.ops.uv.smart_project(angle_limit=math.radians(60), island_margin=.002); bpy.ops.object.mode_set(mode="OBJECT")
    nt = ob.data.materials[0].node_tree; L = nt.links.new; src = colors[g]
    img = bpy.data.images.new("Apron_" + g, size, size); tn = nt.nodes.new("ShaderNodeTexImage"); tn.image = img; nt.nodes.active = tn
    em = nt.nodes.new("ShaderNodeEmission"); mo = next(n for n in nt.nodes if n.type == "OUTPUT_MATERIAL")
    if g == "Crystal": L(src, em.inputs[0])
    else:
        ao = nt.nodes.new("ShaderNodeAmbientOcclusion"); ao.inputs["Distance"].default_value = 18; ao.samples = 12; gm = nt.nodes.new("ShaderNodeMapRange"); gm.inputs[3].default_value = .4; gm.inputs[4].default_value = 1.1; L(ao.outputs["AO"], gm.inputs[0])
        g2 = nt.nodes.new("ShaderNodeNewGeometry"); dp = nt.nodes.new("ShaderNodeVectorMath"); dp.operation = "DOT_PRODUCT"; L(g2.outputs["Normal"], dp.inputs[0]); dp.inputs[1].default_value = (-.3, -.35, .88)
        pl = nt.nodes.new("ShaderNodeMapRange"); pl.inputs[1].default_value = -1; pl.inputs[2].default_value = 1; pl.inputs[3].default_value = .45; pl.inputs[4].default_value = 1.3; L(dp.outputs["Value"], pl.inputs[0])
        pm = nt.nodes.new("ShaderNodeMath"); pm.operation = "MULTIPLY"; L(gm.outputs[0], pm.inputs[0]); L(pl.outputs[0], pm.inputs[1])
        vm = nt.nodes.new("ShaderNodeVectorMath"); vm.operation = "SCALE"; L(src, vm.inputs[0]); L(pm.outputs[0], vm.inputs["Scale"]); L(vm.outputs[0], em.inputs[0])
    L(em.outputs[0], mo.inputs[0]); bpy.ops.object.bake(type="EMIT", margin=16, margin_type="EXTEND")
    img.filepath_raw = os.path.join(ROOT, "virtual", "table", "images", f"Apron_{g}.png"); img.file_format = "PNG"; img.save()
for g, ob in joined.items():
    for a in list(ob.data.color_attributes): ob.data.color_attributes.remove(a)
    ob.data.materials.clear()
    for l in ob.data.uv_layers[0].data: l.uv = (l.uv[0], 1 - l.uv[1])
    export(ob, "Apron_" + g)
for ob in cards: export(ob, ob.name)
print("APRON done")
