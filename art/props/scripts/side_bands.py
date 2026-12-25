# /// script
# requires-python = ">=3.11,<3.14"
# dependencies = ["trimesh==4.6.8", "numpy", "scipy", "networkx", "shapely==2.1.2", "mapbox-earcut==1.0.3"]
# ///
# Lays out the rubbers above the outlanes: the four posts on each side, the ring around them, what the ball hits, and the plastics on top.
# Change a post in BANDS and run it from anywhere:   uv run art/props/scripts/side_bands.py
# Then draw the plastics' picture again, which also follows from art/playfield/data/plastics.json:   uv run art/playfield/plastics.py
# The bare wood under them in the playfield print follows from the same file:   uv run virtual/scripts/vc.py render-art --apply
# In table units (0.54 mm). Star posts where the player looks at them; at the back, below the ramps, narrow plastic posts (550-5059-XX).
import json, math, struct
import numpy as np
from scipy.sparse import coo_matrix
from scipy.sparse.csgraph import connected_components
from shapely.geometry import Polygon
from shapely import constrained_delaunay_triangles
from tablepart import METRES, TABLE, part, write_mesh, write_turned

STAR, THIN = 16.5, 14.0         # radius with the ring around it: 17.8 and 15.1 mm
RING, HALF, WALL = 8, 4, 8      # thickness of the ring, and of the walls that the ball hits
# going around: back outer, back inner, the corner towards the middle of the table, above the outlane. The two outer ones are in line, and so are the two at the back
BANDS = {
    "A": dict(posts=[("01", "007", 41, 1206, THIN), ("02", "008", 76, 1206, THIN), ("03", "009", 116, 1304, STAR), ("04", "010", 41, 1364, STAR)],
              ring="Rubber001", walls=[None, "005", "006", None], high=48, top=44.5),
    "B": dict(posts=[("05", "011", 831, 1208, THIN), ("06", "012", 801, 1208, THIN), ("07", "013", 755, 1316, STAR), ("08", "014", 831, 1379, STAR)],
              ring="Rubber002", walls=["007", "008", "009", "010"], high=43, top=43.2),       # lower: the clear ramp lies on it
}
path = lambda name: TABLE / "parts" / f"{name}.json"
load = lambda name: json.loads(path(name).read_text(encoding="utf-8"))
def save(name, j): path(name).write_text(json.dumps(j, indent=2), encoding="utf-8", newline="\n")
def shape(name, points, smooth=None):
    j = load(name); old = j["dragpoints"][0]
    j["dragpoints"] = [{**old, "center": {"x": round(float(x), 3), "y": round(float(y), 3)}, **({} if smooth is None else {"smooth": smooth})} for x, y in points]; save(name, j)

def sides(posts, off=0.0):      # the straight pieces of a ring around the posts: where each one leaves a post and meets the next, and which way it looks
    out, mid = [], np.mean([p[2:4] for p in posts], 0)
    for a, b in zip(posts, posts[1:] + posts[:1]):
        p, q = np.array(a[2:4], float), np.array(b[2:4], float); along = (q - p) / np.linalg.norm(q - p); n = np.array([along[1], -along[0]])
        if n @ (p - mid) < 0: n = -n
        s = (a[4] - b[4]) / np.linalg.norm(q - p); n = n * math.sqrt(1 - s * s) + along * s
        out.append((p + n * (a[4] + off), q + n * (b[4] + off), n))
    return out

art = TABLE.parents[1] / "art" / "playfield" / "data" / "plastics.json"
plastics = json.loads(art.read_text(encoding="utf-8"))
for k, b in BANDS.items():
    for look, hit, x, y, r in b["posts"]:
        j = load(f"BandPost{look}"); j["position"].update(x=float(x), y=float(y)); save(f"BandPost{look}", j)
        if r == THIN:                                   # 9.5 mm thick, with a groove for the ring
            write_turned(f"BandPost{look}", [(8.8, 0), (8.8, 19), (6.8, 21.5), (6.2, 25), (6.8, 28.5), (8.8, 31), (8.8, b["top"] - 2)])
            part(f"BandPost{look}", f"BandPost{look}", size={"x": 1.0, "y": 1.0, "z": 1.0, "w": 0.0}, prim_rot1_x=0.0)
        j = load(f"zCol_Rubber_Post{hit}"); j["position"].update(x=float(x), y=float(y)); j["size"].update(x=2.0 * r, y=2.0 * r); save(f"zCol_Rubber_Post{hit}", j)
    line, S = [], sides(b["posts"], -HALF)
    for i, (p, q, n) in enumerate(S):                   # the ring you see: along the straight pieces, and a point halfway around each post
        line += [p + (q - p) * t for t in (0, .12, .5, .88, 1)]
        m = n + S[(i + 1) % 4][2]; post = b["posts"][(i + 1) % 4]; line.append(np.array(post[2:4]) + m / np.linalg.norm(m) * (post[4] - HALF))
    shape(b["ring"], line, True)
    for wall, (p, q, n) in zip(b["walls"], sides(b["posts"])):
        if wall: shape(f"zCol_Rubber_Band{wall}", [p - n * WALL, q - n * WALL, q, p], False)
    ps = [(x, y, r) for _, _, x, y, r in b["posts"]]
    edge = Polygon([p[:2] for p in ps]).buffer(13.5, quad_segs=2)
    plastics[k].update(pts=[[round(x, 1), round(y, 1)] for x, y in edge.exterior.coords[:-1]], posts=[[x, y] for x, y, _ in ps])
art.write_text(json.dumps(plastics), encoding="utf-8", newline="\n")

# what keeps a ball out of the left band from above
shape("BandCore_Low", [(79, 1203), (44, 1203), (38, 1286), (39, 1360), (42, 1367), (90, 1334), (118, 1306), (100, 1250)])

# ---- the plastics: 1 mm plates, and on top of them the picture that lights up. The picture is laid out as in art/playfield/plastics.py
V, F, UV, V2, F2, UV2 = [], [], [], [], [], []
for k, d in plastics.items():
    left, top_y, scale, at = (25, 980, 5, 0) if d["side"] == "L" else (740, 695, 3, 560)
    uv = lambda x, y: ((at + (x - left) * scale) / 952, 1 - (y - top_y) * scale / 2162)
    high = BANDS.get(k, {}).get("top", 44.5); P = Polygon(d["pts"]); ring = list(P.exterior.coords)[:-1]
    flat = [list(t.exterior.coords)[:3] for t in constrained_delaunay_triangles(P).geoms]
    for tri in flat:
        for V_, F_, UV_, z in ((V, F, UV, high), (V, F, UV, high - 2), (V2, F2, UV2, high + .4)):
            F_.append([len(V_), len(V_) + 1, len(V_) + 2]); V_.extend((x, y, z) for x, y in tri); UV_.extend(uv(x, y) for x, y in tri)
    for (x, y), (x2, y2) in zip(ring, ring[1:] + ring[:1]):
        n = len(V); V.extend([(x, y, high), (x2, y2, high), (x2, y2, high - 2), (x, y, high - 2)]); F.extend([[n, n + 1, n + 2], [n, n + 2, n + 3]])
        UV.extend([(931 / 952, 1 - 30 / 2162)] * 4)      # the sides: the light patch in the corner of the picture
write_mesh("Plastics", V, F, UV); write_mesh("Plastics_Glow", V2, F2, UV2)

# ---- the screws in them, and the ear that carries the clear ramp: moved inside their own mesh files
def move(name, spots):          # spots: (old x, old y, reach, new x, new y, how much higher, how tall).
    f = TABLE / "meshes" / f"{name}.glb"; data = bytearray(f.read_bytes()); n = struct.unpack("<I", data[12:16])[0]; h = json.loads(data[20:20 + n]); start = 28 + n
    a = h["accessors"][h["meshes"][0]["primitives"][0]["attributes"]["POSITION"]]; v = h["bufferViews"][a["bufferView"]]; o = start + v.get("byteOffset", 0) + a.get("byteOffset", 0)
    step = v.get("byteStride", 12)
    P = np.array([struct.unpack("<3f", data[o + i * step:o + i * step + 12]) for i in range(a["count"])]) / METRES
    for x, y, reach, x2, y2, up, tall in spots:
        near = np.hypot(P[:, 0] - x, P[:, 2] - y) < reach
        if not near.any(): continue                     # moved before
        low = P[near, 1].min(); P[near, 0] += (x2 - x); P[near, 2] += (y2 - y); P[near, 1] = low + up + (P[near, 1] - low) * tall
    for i, p in enumerate(P * METRES): data[o + i * step:o + i * step + 12] = struct.pack("<3f", *p)
    f.write_bytes(data)
move("Plastics_Screws", [(50, 1206, 9, 41, 1206, 0, 1), (112, 1288, 9, 116, 1304, 0, 1), (826, 1247, 9, 831, 1208, -.9, .3), (786, 1251, 9, 801, 1208, -.9, .3), (755, 1346, 9, 755, 1316, -1, .5), (831, 1379, 9, 831, 1379.01, -1, 1)])
move("ClearRamp_Ears", [(782, 1250, 20, 757, 1315, 1, 1)]); move("ClearRamp_Screws", [(780, 1251, 9, 755, 1316, 1, 1)])

# ---- the trestle of the left return ramp: two of its legs stood where the ball and the ring are. The deck above rests on the other legs and on the
# plastic. And the baked light of all posts, which lay flat on the board. A triangle is taken out by making it a point, so all the rest of the file stays
def clear(name, gone):
    f = TABLE / "meshes" / f"{name}.glb"; data = bytearray(f.read_bytes()); n = struct.unpack("<I", data[12:16])[0]; h = json.loads(data[20:20 + n]); prim = h["meshes"][0]["primitives"][0]
    def view(i, wide):
        a = h["accessors"][i]; v = h["bufferViews"][a["bufferView"]]
        return np.frombuffer(data, {5126: "<f4", 5125: "<u4", 5123: "<u2"}[a["componentType"]], a["count"] * wide, 28 + n + v.get("byteOffset", 0) + a.get("byteOffset", 0))
    P = view(prim["attributes"]["POSITION"], 3).reshape(-1, 3)[:, [0, 2, 1]] / METRES; F = view(prim["indices"], 1).reshape(-1, 3)
    at = np.unique(P.round(1), axis=0, return_inverse=True)[1].ravel(); fi = at[F.astype(int)]; e = np.r_[fi[:, :2], fi[:, 1:]]
    piece = connected_components(coo_matrix((np.ones(len(e)), (e[:, 0], e[:, 1])), (at.max() + 1,) * 2), directed=False)[1][at]; out = 0
    for i in np.unique(piece[F]):
        q = P[piece == i]
        if gone(q.min(0), q.max(0)): F[piece[F[:, 0]] == i] = 0; out += 1
    f.write_bytes(data); print("TAKEN OUT OF", name, out, "pieces")
def leg(lo, hi):
    inside = lambda x, y, x2, y2: lo[0] > x and lo[1] > y and hi[0] < x2 and hi[1] < y2 and hi[2] < 42
    return inside(99, 1240, 128, 1268) or inside(71, 1290, 157, 1348) and hi[0] > 100
lying = lambda lo, hi: lo[2] < -1 and hi[2] < 8 and 1190 < lo[1] < 1420 and (hi[0] < 135 or 740 < lo[0] < 845)
for name in ("TrestleLow_Wood", "TrestleLow_Iron"): clear(name, leg)
for name in ("GIWarm_Fixed", "Lanterns_Fixed", "Spot3_Fixed", "Spot4_Fixed", "Spot8_Fixed", "Spot9_Fixed"): clear(name, lambda lo, hi: leg(lo, hi) or lying(lo, hi))

# ---- one star post less on the right
order = TABLE / "table.json"; text = order.read_text(encoding="utf-8")
for name in ("AnvilRubber", "AnvilPost1", "zCol_Rubber_Post020"):
    path(name).unlink(missing_ok=True); (TABLE / "meshes" / f"{name}.glb").unlink(missing_ok=True); text = text.replace(f'    "{name}",\n', "")
order.write_bytes(text.encode())
for c in ("dPosts", "Rubbers"):
    f = TABLE / "collections" / f"{c}.json"; f.write_bytes(f.read_bytes().replace(b'    "zCol_Rubber_Post020",\r\n', b"").replace(b'    "zCol_Rubber_Post020",\n', b""))
