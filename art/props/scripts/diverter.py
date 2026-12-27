# /// script
# requires-python = ">=3.11,<3.14"
# dependencies = ["trimesh==4.6.8", "numpy", "scipy", "networkx", "shapely==2.1.2", "mapbox-earcut==1.0.3", "pillow"]
# ///
# Makes the diverter in the clear ramp that ends in the right inlane, and its target. Run it from anywhere:   uv run art/props/scripts/diverter.py
# The left wall of the ramp has an opening. A flag on a shaft swings in the ramp: down, along the right wall, the ball goes on to the right inlane; up,
# across the ramp, it leaves through the opening and crosses to the left flipper. The target stands on the end of the machine beside the ramp's mouth.
# In table units (0.54 mm). It changes ClearRamp (cuts the opening) and Ramp008 (the ball's ramp, now in three pieces), once: running it again leaves those alone.
import copy, json, math, struct
import numpy as np, trimesh
from PIL import Image
from shapely.geometry import box
from tablepart import TABLE, METRES, part, write_mesh

ROOT = TABLE.parents[1]
OPEN = (1170.0, 1300.0)                                 # the opening, from y to y. The ball needs 51 across, and leaves at an angle
PIVOT = (846.0, 1229.0)                                 # the shaft, in the right wall
UP, DOWN = 141.0, 102.0                                 # angle of the flag, clockwise from the right. The script turns it: keep GATE_UP and GATE_DOWN the same
LONG, LOW, HIGH, THICK = 88.0, 48.0, 94.0, 3.0          # the flag: 47 x 25 x 1.6 mm. It ends at the line of the left wall
HIT = {"GateUp": ((852, 1225), (770, 1292)), "GateDown": ((856, 1225), (828, 1330))}      # what the ball hits: the ball's ramp is a bit wider than the clear one
FACE = ((691.0, 996.0), (716.0, 938.0))                 # the flat end of the machine (AnvilBlock)
WIDE, TALL, OUT = 47.0, 46.0, 5.0                       # the target: 1 in wide, and it stands out 2.7 mm. The right helix shot has 8 mm there
load = lambda name: json.loads((TABLE / "parts" / f"{name}.json").read_text(encoding="utf-8"))
like = {**load("AnvilBlock")["dragpoints"][0], "smooth": False}
points = lambda ps: [{**like, "center": {"x": float(x), "y": float(y)}} for x, y in ps]

# ---- the ball's ramp, with no left wall at the opening
R = load("Ramp008")
if R["dragpoints"][-1]["center"]["y"] < OPEN[0]:
    P = [(p["center"]["x"], p["center"]["y"]) for p in R["dragpoints"]]; L = np.r_[0, np.cumsum([math.dist(a, b) for a, b in zip(P, P[1:])])]; L /= L[-1]
    def at(y):
        for i, (a, b) in enumerate(zip(P, P[1:])):
            if b[1] <= y <= a[1]: t = (a[1] - y) / (a[1] - b[1]); return (a[0] + (b[0] - a[0]) * t, y), L[i] + (L[i + 1] - L[i]) * t
    mix = lambda key, s: R[f"{key}_bottom"] + (R[f"{key}_top"] - R[f"{key}_bottom"]) * s
    (a, sa), (b, sb) = at(OPEN[1]), at(OPEN[0])
    for name, p0, s0, p1, s1, wall in (("Ramp008_Gate", a, sa, b, sb, 0.0), ("Ramp008_Top", b, sb, P[-1], 1.0, 62.0), ("Ramp008", P[0], 0.0, a, sa, 62.0)):
        way = [p0] + [p for p, s in zip(P, L) if s0 < s < s1] + [p1]
        part(name, "Ramp008", dragpoints=[{**R["dragpoints"][0], "center": {"x": x, "y": y}} for x, y in way], type=0, left_wall_height=wall, right_wall_height=62.0,
             height_bottom=mix("height", s0), height_top=mix("height", s1), width_bottom=mix("width", s0), width_top=mix("width", s1))

# ---- the same opening in the clear one: all of its left wall, down to the rounded corner of the floor
def read(name):
    b = (TABLE / "meshes" / f"{name}.glb").read_bytes(); h = struct.unpack_from("<I", b, 12)[0]; g = json.loads(b[20:20 + h]); q = g["meshes"][0]["primitives"][0]
    def rd(i, n, t, w): a = g["accessors"][i]; v = g["bufferViews"][a["bufferView"]]; return np.ndarray((a["count"], n), t, b, 28 + h + v.get("byteOffset", 0) + a.get("byteOffset", 0), (v.get("byteStride") or n * w, w)).copy()
    w = {5123: 2, 5125: 4}[g["accessors"][q["indices"]]["componentType"]]; A = q["attributes"]
    return np.c_[rd(A["POSITION"], 3, "<f4", 4)[:, [0, 2, 1]] / METRES, rd(A["NORMAL"], 3, "<f4", 4)[:, [0, 2, 1]], rd(A["TEXCOORD_0"], 2, "<f4", 4)], rd(q["indices"], 1, f"<u{w}", w).reshape(-1, 3).astype(int)
def middle(y): return float(np.interp(y, (1070, 1233, 1275, 1437, 1495), (819, 818, 811, 747, 742)))
V, F = read("ClearRamp"); T = V[F]                     # every triangle with its own corners: x y z, normal, picture
wall = lambda C: (C[:, 1] > OPEN[0]) & (C[:, 1] < OPEN[1]) & (C[:, 0] < [middle(y) - 20 for y in C[:, 1]]) & (C[:, 2] > 50.5)
if wall(T[:, :, :3].mean(1)).any():
    def split(T, axis, value):                          # cuts the triangles that cross a plane
        out = []
        for t in T:
            d = t[:, axis] - value
            if d.min() > -1e-3 or d.max() < 1e-3: out.append(t); continue
            i = next(i for i in range(3) if (d[i] > 0) != (d[i - 1] > 0) and (d[i] > 0) != (d[(i + 1) % 3] > 0)); a, b, c = t[i], t[(i + 1) % 3], t[(i + 2) % 3]; da, db, dc = d[i], d[(i + 1) % 3], d[(i + 2) % 3]
            p, q = a + (b - a) * da / (da - db), a + (c - a) * da / (da - dc); out += [np.array((a, p, q)), np.array((p, b, c)), np.array((p, c, q))]
        return np.array(out)
    near = (T[:, :, 1].max(1) > OPEN[0] - 1) & (T[:, :, 1].min(1) < OPEN[1] + 1) & (T[:, :, 0].min(1) < 815)
    N = split(split(split(T[near], 1, OPEN[0]), 1, OPEN[1]), 2, 50.5); T = np.concatenate((T[~near], N[~wall(N[:, :, :3].mean(1))]))
    data, views, access = b"", [], []; U = T.reshape(-1, 8).astype("<f4")
    for a, kind in ((U[:, [0, 2, 1]] * np.float32(METRES), "VEC3"), (U[:, [3, 5, 4]], "VEC3"), (U[:, 6:], "VEC2"), (np.arange(len(U), dtype="<u4"), "SCALAR")):
        views.append({"buffer": 0, "byteOffset": len(data), "byteLength": a.nbytes}); access.append({"bufferView": len(access), "componentType": 5125 if kind == "SCALAR" else 5126, "count": len(a), "type": kind}); data += a.tobytes()
        if len(access) == 1: access[0].update(min=a.min(0).tolist(), max=a.max(0).tolist())
    head = json.dumps({"asset": {"version": "2.0"}, "scene": 0, "scenes": [{"nodes": [0]}], "nodes": [{"mesh": 0}], "buffers": [{"byteLength": len(data)}], "meshes": [{"primitives": [{"attributes": {"POSITION": 0, "NORMAL": 1, "TEXCOORD_0": 2}, "indices": 3}]}], "bufferViews": views, "accessors": access}).encode()
    head += b" " * (-len(head) % 4)
    (TABLE / "meshes" / "ClearRamp.glb").write_bytes(struct.pack("<4s2I", b"glTF", 2, 28 + len(head) + len(data)) + struct.pack("<I4s", len(head), b"JSON") + head + struct.pack("<I4s", len(data), b"BIN\0") + data)
    print("cut the opening:", near.sum(), "->", len(N[~wall(N[:, :, :3].mean(1))]), "triangles")

# ---- the flag: a steel plate on its shaft, and a sticker of boards on both sides. Its middle is the shaft, and it points to the right: the script turns it
solid = trimesh.util.concatenate([trimesh.creation.box((LONG, THICK, HIGH - LOW), trimesh.transformations.translation_matrix((LONG / 2, 0, (LOW + HIGH) / 2))),
                                  trimesh.creation.cylinder(5, HIGH + 3, sections=20, transform=trimesh.transformations.translation_matrix((0, 0, (HIGH + 3) / 2)))])
V = solid.vertices[solid.faces].reshape(-1, 3); write_mesh("GateFlag_Iron", V, np.arange(len(V)).reshape(-1, 3), [(.5, .5)] * len(V), look=np.repeat(solid.face_normals, 3, 0))
V, F, UV, N = [], [], [], []
for side, v0 in ((1, 0), (-1, .5)):                     # the picture holds both stickers, one above the other
    k = len(V); y = side * (THICK / 2 + .35)
    V += [(6, y, LOW + 1), (LONG - 1, y, LOW + 1), (LONG - 1, y, HIGH - 1), (6, y, HIGH - 1)]; UV += [(0, v0 + .5), (1, v0 + .5), (1, v0), (0, v0)]; N += [(0, side, 0)] * 4
    F += [(k, k + 1, k + 2), (k, k + 2, k + 3)] if side < 0 else [(k, k + 2, k + 1), (k, k + 3, k + 2)]
write_mesh("GateFlag_Boards", V, F, UV, look=N)
for name, look in (("GateFlag_Iron", dict(image="", material="Metal")), ("GateFlag_Boards", dict(image="GateFlag_Boards", material="Plastic with opaque image", disable_lighting_top=.25))):
    part(name, "HoistScoop", mesh=f"meshes/{name}.glb", collidable=False, toy=True, prim_rot1_z=0.0, position={"x": PIVOT[0], "y": PIVOT[1], "z": 0.0, "w": 0.0}, static_rendering=False, visible=True,
         lightmap="", disable_lighting_below=0.0, backfaces_enabled=True, **look)
for name, (a, b) in HIT.items():
    a, b = np.array(a, float), np.array(b, float); n = (b - a) / np.hypot(*(b - a)); n = np.array((-n[1], n[0])) * 4
    part(name, "AnvilBlock", dragpoints=points((a + n, b + n, b - n, a - n)), height_bottom=44.0, height_top=112.0, hitEvent=False)

# the stickers: three boards each, from the Midjourney pieces
CUT = ROOT / "art" / "raw" / "set1" / "cut"; W, H = 1024, 512
sheet = Image.new("RGB", (W, 2 * H), (24, 16, 12))
for row, boards in enumerate(((("props3_0", 0), ("props2_2", 180), ("props3_1", 0)), (("props3_1", 180), ("props3_0", 180), ("props0_9", 0)))):
    for i, (name, turn) in enumerate(boards):
        p = Image.open(CUT / f"{name}.png").convert("RGBA").rotate(90 + turn, expand=True); w, h = p.size; tall = H // 3 + 10
        p = p.crop((int(w * .03), int(h * .06), int(w * .97), int(h * .94))); p = p.resize((W + 20, tall), Image.LANCZOS); sheet.paste(p, (-10, row * H + i * H // 3 - 5), p)
sheet = sheet.point(lambda v: min(255, int(v * 1.35)))
sheet.save(TABLE / "images" / "GateFlag_Boards.png", optimize=True); info = json.loads((TABLE / "images" / "InsertLit_Large.json").read_text(encoding="utf-8")); info.update(width=W, height=2 * H)
(TABLE / "images" / "GateFlag_Boards.json").write_text(json.dumps(info, indent=2), encoding="utf-8", newline="\n")

# ---- the target: what the ball hits bounces like the machine behind it, so no shot changes. And what it looks like
a, b = map(np.array, FACE); along = (b - a) / np.hypot(*(b - a)); out = np.array((along[1], -along[0])); m = (a + b) / 2
if out[0] > 0: out = -out
q = lambda t, d: m + along * t + out * d
part("GateTarget", "AnvilBlock", dragpoints=points((q(-WIDE / 2, OUT), q(WIDE / 2, OUT), q(WIDE / 2, -6), q(-WIDE / 2, -6))), height_top=TALL, hitEvent=True, threshold=1.0)
def plate(name, shape, front, back, **look):
    V, F, N = [], [], []; ring = [shape.exterior.interpolate(i / 64, normalized=True) for i in range(64)]; c = (0, TALL / 2 + 1)
    p3 = lambda t, z, d: (*(out * d + along * t), z)
    def tri(ps, n): k = len(V); V.extend(ps); N.extend([n] * 3); F.append((k, k + 1, k + 2))
    for i in range(64):
        s, e = ring[i], ring[(i + 1) % 64]; g = np.array((e.y - s.y, s.x - e.x)); g /= np.hypot(*g)
        if g @ (s.x - c[0], s.y - c[1]) < 0: g = -g
        side = (*(along * g[0]), g[1]); tri([p3(s.x, s.y, back), p3(e.x, e.y, back), p3(e.x, e.y, front)], side); tri([p3(s.x, s.y, back), p3(e.x, e.y, front), p3(s.x, s.y, front)], side)
        tri([p3(s.x, s.y, front), p3(e.x, e.y, front), p3(*c, front)], (*out, 0))
    write_mesh(name, V, F, [(.5, .5)] * len(V), look=N)
    part(name, "HoistScoop", mesh=f"meshes/{name}.glb", collidable=False, toy=True, prim_rot1_z=0.0, position={"x": float(m[0]), "y": float(m[1]), "z": 0.0, "w": 0.0}, static_rendering=True, visible=True,
         lightmap="", disable_lighting_below=0.0, backfaces_enabled=True, image="", **look)
soft = lambda x0, z0, x1, z1, r: box(x0 + r, z0 + r, x1 - r, z1 - r).buffer(r, quad_segs=6)
plate("GateTarget_Plate", soft(-WIDE / 2, 2, WIDE / 2, TALL, 5), OUT - 1.6, 0, material="Dark Iron")
plate("GateTarget_Face", soft(-WIDE / 2 + 3, 5, WIDE / 2 - 3, TALL - 3, 4), OUT, OUT - 1.6, material="Rubber Violet")
