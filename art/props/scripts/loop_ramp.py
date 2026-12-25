# Makes the clear ramp around the right crystal spire: one vacuum formed piece, from the flap in the right lane, up and around the spire,
# to a round end with a hole in its floor. There the ball drops in front of the upper flipper. It is the twin of the clear ramp on the right
# (parts ClearRamp*) and uses that one's picture, plastic and cross section. Run it with Blender (5.3 or newer), from the root of the repo:
#
#   blender -b --factory-startup -P art/props/scripts/loop_ramp.py
#
# It writes virtual/table/meshes/LoopRamp.glb, LoopRamp_Flange.glb, LoopRamp_Ears.glb and LoopRamp_Screws.glb, and puts the invisible ramps that carry the ball, Ramp009
# (uphill) and Ramp010 (level), on the same line. BallDropU_Stop, the ring that stops the ball over the hole, fits the round end as it is.
# Its inside is only .7 wider than the ball (radius 25), which gives every ball the same short stop before it drops: change both together.
import bpy, json, math, os
import numpy as np
from mathutils import Vector

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))))
METRES = .00053975
bpy.ops.wm.read_factory_settings(use_empty=True)

# the middle of the ramp, in table units. The first 12 points are the climb, the others are level
PATH = [(772.0, 188.0), (746.8, 192.8), (723.9, 203.9), (706.0, 222.1), (693.2, 244.2), (685.4, 268.6), (682.1, 293.8), (680.1, 319.1),
        (684.4, 344.1), (697.3, 366.0), (716.2, 383.4), (737.9, 397.0), (760.3, 408.6), (782.1, 421.3), (800.8, 438.1), (814.0, 459.5),
        (821.7, 483.5), (824.6, 508.6), (822.3, 533.7), (815.3, 557.9), (806.3, 581.5), (797.0, 605.0)]
CLIMB, TOP = 12, 55
END = 29                                                # radius of the round end: hardly wider than the ball, so it drops straight down
# along the ramp (distance from the flap): half its width, and for each side how high the wall is and how far its lip sticks out.
# Side -1 is the spire's. The walls are lower and the lips narrower where a beam or the iron of the spire is close
WIDTH = ((0, 32), (60, 30), (130, 30), (145, 27.5), (168, 27.5), (185, 30), (500, 30), (528, 28), (999, 28))
WALL = {-1: ((0, 42), (225, 42), (240, 35), (258, 33), (272, 29), (282, 33), (298, 42), (999, 42)),
        1: ((0, 42), (70, 42), (88, 35), (103, 27), (108, 27), (120, 40), (130, 42), (999, 42))}
LIP = {-1: ((0, 11), (125, 11), (137, 6.5), (168, 7), (180, 10), (190, 9), (212, 8), (225, 9), (240, 11), (278, 9), (287, 6), (300, 10), (999, 11)),
       1: ((0, 11), (88, 11), (103, 9), (120, 10), (138, 10), (146, 4.5), (166, 4.5), (178, 11), (999, 11))}
EARS = ((674, 191, 0), (763, 361, 0), (856, 581, 0))    # where a post holds the ramp, and what it stands on

def smooth(P, n=8):                                     # a curve through the points, the same kind VPX makes
    P = [np.array(p, float) for p in P]; P = [2 * P[0] - P[1]] + P + [2 * P[-1] - P[-2]]; q = []
    for i in range(1, len(P) - 2):
        a, b, c, d = P[i - 1:i + 3]
        t1 = np.linalg.norm(b - a) ** .5; t2 = t1 + np.linalg.norm(c - b) ** .5; t3 = t2 + np.linalg.norm(d - c) ** .5
        for k in range(n):
            t = t1 + (t2 - t1) * k / n
            A = (t1 - t) / t1 * a + t / t1 * b; B = (t2 - t) / (t2 - t1) * b + (t - t1) / (t2 - t1) * c; C = (t3 - t) / (t3 - t2) * c + (t - t2) / (t3 - t2) * d
            D = (t2 - t) / t2 * A + t / t2 * B; E = (t3 - t) / (t3 - t1) * B + (t - t1) / (t3 - t1) * C
            q.append((t2 - t) / (t2 - t1) * D + (t - t1) / (t2 - t1) * E)
    return np.array(q + [P[-2]])

c = smooth(PATH)
L = np.r_[0, np.cumsum(np.hypot(*np.diff(c, axis=0).T))]
t = np.gradient(c, axis=0); t /= np.hypot(*t.T)[:, None]
n = np.stack((-t[:, 1], t[:, 0]), 1)                    # to side +1
z = np.minimum(TOP, TOP * L / L[(CLIMB - 1) * 8])
def along(table, x): return float(np.interp(x, *zip(*table)))

def out(name, V, F, UV=None):
    me = bpy.data.meshes.new(name)
    me.from_pydata([(x * METRES, -y * METRES, h * METRES) for x, y, h in V], [], F)
    uv = me.uv_layers.new(name="UVMap")
    for l, loop in zip(uv.data, me.loops): l.uv = UV[loop.vertex_index] if UV else (.5, .5)
    for p in me.polygons: p.use_smooth = name != "LoopRamp_Ears"
    o = bpy.data.objects.new(name, me); bpy.context.scene.collection.objects.link(o)
    bpy.ops.object.select_all(action="DESELECT"); o.select_set(True); bpy.context.view_layer.objects.active = o
    bpy.ops.export_scene.gltf(filepath=os.path.join(ROOT, "virtual", "table", "meshes", name + ".glb"), export_format="GLB", use_selection=True, export_yup=True,
                              export_materials="NONE", export_animations=False, export_normals=True, export_texcoords=True)
    print("MADE", name, len(V), len(F))

# ---- the ramp: an inner and an outer skin. The cross section goes from the middle of the floor, over the rounded corner and the wall, to the lip:
# distance from the wall line, height, position in the picture
HALF = [(0, 0, 0), (0, 0, .12), (-9, 0, .24), (-5.5, .9, .28), (-2.4, 3.4, .33), (-.7, 7.5, .38), (.6, 22, .54), (1.8, 38, .74), (2.4, 40.6, .80),
        (4, 42, .86), (9.5, 42.3, .95), (11, 41, 1)]
K, THICK = len(HALF), 1.9
def section(k, x, s, skin):                             # one point: distance from the middle, height over the floor
    d, h, _ = HALF[k]; w = along(WIDTH, x)
    if h > 8: h *= along(WALL[s], x) / 42 * (.35 + .65 * min(1, x / 46))        # the walls start low at the flap
    if d > 2.4: d = 2.4 + (d - 2.4) * (along(LIP[s], x) - 2.4) / 8.6
    v = 0 if k == 0 else w * .45 if k == 1 else w + d
    return v + (skin if k >= 4 else 0), h - (skin if k <= 4 or k >= 9 else 0)
V, F, UV = [], [], []
long_ = L[-1] + math.pi * END
floor_end = max(i for i in range(len(c)) if L[i] < L[-1] - END)                 # the hole starts here
def quad(p, flip): F.append(tuple(reversed(p)) if flip else tuple(p))
for skin in (0, THICK):
    base = len(V)
    for i in range(len(c)):
        for s in (-1, 1):
            for k in range(K):
                v, h = section(k, L[i], s, skin); p = c[i] + n[i] * v * s
                V.append((p[0], p[1], z[i] - .6 + h)); UV.append((.5 + s * .5 * HALF[k][2], min(1, L[i] / long_)))
    at = lambda i, s, k: base + i * 2 * K + (K if s > 0 else 0) + k
    for i in range(len(c) - 1):
        for s in (-1, 1):
            for k in range(K - 1):
                if i >= floor_end and k < 3: continue
                quad((at(i, s, k), at(i + 1, s, k), at(i + 1, s, k + 1), at(i, s, k + 1)), (s < 0) != (skin > 0))
    m, start, q = 18, len(V), K - 3
    for j in range(m + 1):
        a = math.pi * j / m; way = n[-1] * math.cos(a) + t[-1] * math.sin(a)
        for k in range(3, K):
            v, h = section(k, L[-1], 1, skin); p = c[-1] + way * v
            V.append((p[0], p[1], z[-1] - .6 + h)); UV.append((.5 + .5 * HALF[k][2], min(1, (L[-1] + END * a) / long_)))
    for j in range(m):
        for k in range(q - 1): quad((start + j * q + k, start + (j + 1) * q + k, start + (j + 1) * q + k + 1, start + j * q + k + 1), skin > 0)
out("LoopRamp", V, F, UV)

# ---- clear ears on posts, and the screws
SV, SF = [], []
def disc(x, y, z0, z1, r, seg=14):
    b = len(SV)
    for h in (z0, z1): SV.extend((x + r * math.cos(2 * math.pi * k / seg), y + r * math.sin(2 * math.pi * k / seg), h) for k in range(seg))
    SF.extend((b + k, b + seg + k, b + seg + (k + 1) % seg, b + (k + 1) % seg) for k in range(seg))
    SF.append(tuple(b + k for k in range(seg))); SF.append(tuple(b + seg + k for k in reversed(range(seg))))
V, F, UV = [], [], []
for x, y, foot in EARS:
    i = int(np.argmin(np.hypot(*(c - (x, y)).T))); h = z[i] - 1.8
    d = np.array((x, y)) - c[i]; d /= np.hypot(*d); m = np.array((-d[1], d[0])); st = c[i] + d * (along(WIDTH, L[i]) - 4)
    ring = [st + m * 13] + [np.array((x, y)) + 9.5 * (d * math.cos(a) + m * math.sin(a)) for a in np.linspace(math.pi / 2, -math.pi / 2, 9)] + [st - m * 13]
    b, k = len(V), len(ring)
    for level in (h + 2.2, h): V += [(p[0], p[1], level) for p in ring]; UV += [(.93, .5)] * k
    F += [tuple(range(b, b + k)), tuple(reversed(range(b + k, b + 2 * k)))] + [(b + j, b + (j + 1) % k, b + k + (j + 1) % k, b + k + j) for j in range(k)]
    disc(x, y, h + 2.4, h + 4.6, 6.2); disc(x, y, h + 4.6, h + 6.4, 3.6, 6); disc(x, y, foot, h, 4.2)
for s in (-1, 1):                                       # two flat ones hold the flap
    i = 4; p = c[i] + n[i] * s * (along(WIDTH, L[i]) - 13); disc(p[0], p[1], z[i] - .2, z[i] + .9, 4.2)
out("LoopRamp_Ears", V, F, UV); out("LoopRamp_Screws", SV, SF)

# ---- the clear flange that closes the hole between the ramp, the cave wall and the orbit guide, where balls fell in and stayed. Balls hit
# this mesh itself (part LoopRamp_Flange). It starts at the ramp's wall and rises away from it, so a ball on it rolls into the ramp.
# It stays under the two beams of the track (54 and up)
def guide(y): return float(np.interp(y, (128, 191, 395), (576, 619, 644))) + 2
V, F, UV = [], [], []
rays, STEPS = [i for i in range(len(c)) if 24 <= L[i] <= 172], 5
for skin in (0, -THICK):
    for i in rays:
        w = along(WIDTH, L[i]) + 2.4; far = w
        while far < w + 90:
            q = c[i] + n[i] * (far + 1)
            if q[1] < 138 or q[0] < max(612, guide(q[1])): break
            far += 1
        h0 = min(z[i] + along(WALL[1], L[i]) * (.35 + .65 * min(1, L[i] / 46)) - 1.5, 48)
        for k in range(STEPS + 1):
            d = w + (far - w) * k / STEPS; q = c[i] + n[i] * d
            V.append((q[0], q[1], min(h0 + .1 * (d - w), 52.5) + skin)); UV.append((.5, .5))
m, k1 = len(rays), STEPS + 1
for skin in (0, 1):
    for i in range(m - 1):
        for k in range(STEPS):
            a = skin * m * k1 + i * k1 + k; f = (a, a + 1, a + k1 + 1, a + k1); F.append(f if skin else tuple(reversed(f)))
out("LoopRamp_Flange", V, F, UV)

# ---- the ramps that carry the ball. The walls of the climb stay low: the wireform behind the crystals (Ramp013) ends at height 65, right
# above the start of this ramp, and its ball has to roll over the wall into it. With walls of 62 it stops there. The outer wall (right) is low
# enough that a ball on the flange rolls over it too
for name, points, new, left, right in (("Ramp009", PATH[:CLIMB], dict(width_bottom=75.0, width_top=60.0), 40.0, 36.0), ("Ramp010", PATH[CLIMB - 1:-1], dict(type=0, width_bottom=60.0, width_top=60.0), 62.0, 62.0)):
    path = os.path.join(ROOT, "virtual", "table", "parts", name + ".json")
    j = json.load(open(path, encoding="utf-8")); first = j["dragpoints"][0]
    if name == "Ramp010": points = [(808.6, 575.7)] + points[::-1][1:]        # this one starts at the drop
    j["dragpoints"] = [dict(first, center={"x": float(x), "y": float(y)}) for x, y in points]
    j.update(visible=False, left_wall_height=left, right_wall_height=right, **new)
    json.dump(j, open(path, "w", encoding="utf-8", newline="\n"), indent=2)
