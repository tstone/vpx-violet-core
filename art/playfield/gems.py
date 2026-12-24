"""The six gem inserts, one behind every large arrow. The print (comp.py) takes their outline from here.

    uv run --with numpy --with pillow art/playfield/gems.py      makes their parts, meshes and pictures in virtual/table/ again
"""
import json, math, struct
from pathlib import Path
import numpy as np

HERE = Path(__file__).resolve().parent
TABLE = HERE.parents[1] / "virtual" / "table"
BEHIND = 77                                                 # from the middle of the arrow to the middle of the gem
OUTLINE = [(-11, 15), (11, 15), (19, 5), (0, -19), (-19, 5)]    # x to the right, y towards the arrow
FACETS = [([(-11, 15), (11, 15), (8, 5), (-8, 5)], 1.0), ([(-19, 5), (-11, 15), (-8, 5)], .72), ([(19, 5), (11, 15), (8, 5)], .6),
          ([(-19, 5), (-8, 5), (0, -19)], .85), ([(-8, 5), (8, 5), (0, -19)], .7), ([(8, 5), (19, 5), (0, -19)], .5)]
METRES = 0.00053975                                         # one table unit in a mesh file
DIAMOND = [(0, 33), (33, 0), (0, -33), (-33, 0)]           # a cut diamond for small shots that are not gems: the shape and size of TOO DARK
DIAMOND_FACETS = [([(0, 13), (13, 0), (0, -13), (-13, 0)], 1.0), ([(0, 33), (33, 0), (13, 0), (0, 13)], .6), ([(33, 0), (0, -33), (0, -13), (13, 0)], .5),
                  ([(0, -33), (-33, 0), (-13, 0), (0, -13)], .85), ([(-33, 0), (0, 33), (0, 13), (-13, 0)], .72)]
HALF, SIZE, GROW = 50, 512, 1.04                            # the picture covers 100 x 100 units
SHOT = 1.0                                                 # every gem insert, against the size the pictures are drawn for: the shots, the carts, the small shots

def places():
    """Name -> middle, direction to the right, direction to the arrow."""
    out = {}
    for name, (size, _, x, y, heading) in json.loads((HERE / "data" / "shots43.json").read_text()).items():
        if size == "Large":
            a = math.radians(heading)
            up, right = np.array((math.sin(a), -math.cos(a))), np.array((math.cos(a), math.sin(a)))
            out["Gem" + name[4:]] = (np.array((x, y)) - up * BEHIND, right, up)
    return out

def outline(middle, right, up, grow=SHOT):
    return [middle + (right * x + up * y) * grow for x, y in OUTLINE]

def pictures(outline=OUTLINE, facets=FACETS, names=("Insert_Gem", "Insert_GemClear", "InsertLit_Gem")):
    """The plastic, warm and clear, and the lit glass of a gem insert, or of another shape with its facets."""
    from PIL import Image
    g = ((np.arange(SIZE) + .5) / SIZE * 2 - 1) * HALF
    X, Y = np.meshgrid(g, -g)
    def distance(points):                                   # below 0 inside
        d, inside = np.full(X.shape, 1e9), np.zeros(X.shape, bool)
        for a, b in zip(points, points[1:] + points[:1]):
            e = np.subtract(b, a)
            h = np.clip(((X - a[0]) * e[0] + (Y - a[1]) * e[1]) / e.dot(e), 0, 1)
            d = np.minimum(d, np.hypot(X - a[0] - e[0] * h, Y - a[1] - e[1] * h))
            if a[1] != b[1]:
                inside ^= ((a[1] > Y) != (b[1] > Y)) & (X < (b[0] - a[0]) * (Y - a[1]) / (b[1] - a[1]) + a[0])
        return np.where(inside, -d, d)
    dist = distance([(x * GROW, y * GROW) for x, y in outline])
    cut, ridge = np.full(X.shape, .7), np.full(X.shape, 1e9)
    for points, level in facets:
        d = distance(points)
        cut[d < 0] = level
        ridge = np.minimum(ridge, np.abs(d))
    ridge = np.clip(1 - ridge / .9, 0, 1)
    edge = np.clip((dist + 1.9) / 1.1, 0, 1)
    def plastic(tint):
        p = (.10 + .30 * cut + .16 * ridge)[..., None] * np.array(tint)
        return p * (1 - edge[..., None]) + np.array((.055, .05, .07)) * edge[..., None]
    body = np.clip(-(dist + 1.3) / 1.3, 0, 1) * np.clip(.56 + .46 * cut + .35 * ridge, 0, 1)
    outside = np.maximum(dist, 0)
    glow = np.exp(-outside / 8) * np.clip(1 - outside / 27, 0, 1) * .55 * (dist > -1.9)
    lit = np.repeat(np.clip(body + glow, 0, 1)[..., None], 3, -1)
    for name, im in zip(names, (plastic((1.0, .93, .82)), plastic((.97, .99, 1.03)), lit)):
        if name is None:
            continue
        Image.fromarray((np.clip(im, 0, 1) * 255 + .5).astype(np.uint8)).save(TABLE / "images" / f"{name}.png", optimize=True)
        (TABLE / "images" / f"{name}.json").write_bytes((TABLE / "images" / "InsertLit_Large.json").read_bytes())

def mesh(path, points, uv, z):
    """A flat polygon, lying face up at height z."""
    n = len(points)
    parts = [struct.pack(f"<{3 * n}f", *(v for x, y in points for v in (x * METRES, z * METRES, y * METRES))),
             struct.pack(f"<{3 * n}f", *([0, 1, 0] * n)), struct.pack(f"<{2 * n}f", *(v for p in uv for v in p)),
             struct.pack(f"<{3 * (n - 2)}H", *(v for i in range(1, n - 1) for v in (0, i, i + 1)))]
    views, at = [], 0
    for p in parts:
        views.append({"buffer": 0, "byteLength": len(p), "byteOffset": at})
        at += len(p)
    body = b"".join(parts)
    body += b"\0" * (-len(body) % 4)
    xs, ys = [p[0] * METRES for p in points], [p[1] * METRES for p in points]
    kinds = (("VEC3", 5126, n), ("VEC3", 5126, n), ("VEC2", 5126, n), ("SCALAR", 5123, 3 * (n - 2)))
    accessors = [{"bufferView": i, "componentType": c, "count": k, "type": t} for i, (t, c, k) in enumerate(kinds)]
    accessors[0].update(min=[min(xs), z * METRES, min(ys)], max=[max(xs), z * METRES, max(ys)])
    head = json.dumps({"accessors": accessors, "asset": {"version": "2.0"}, "bufferViews": views, "buffers": [{"byteLength": len(body)}],
                       "meshes": [{"name": "mesh", "primitives": [{"attributes": {"NORMAL": 1, "POSITION": 0, "TEXCOORD_0": 2}, "indices": 3, "mode": 4}]}],
                       "nodes": [{"mesh": 0}], "scene": 0, "scenes": [{"nodes": [0]}]}, separators=(",", ":")).encode()
    head += b" " * (-len(head) % 4)
    path.write_bytes(struct.pack("<4sII", b"glTF", 2, 28 + len(head) + len(body)) + struct.pack("<I4s", len(head), b"JSON") + head
                     + struct.pack("<I4s", len(body), b"BIN\0") + body)

def insert(name, middle, right, up, scale=1.0, plastic="Insert_Gem", outline=OUTLINE, lit="InsertLit_Gem"):
    """One gem insert of this size: its Light (like the D-I-G letters), the plastic and the lit glass. Returns its part names.
    plastic: Insert_Gem is warm like the gems at the shots, Insert_GemClear is clear, for inserts that show many colors."""
    read = lambda n: json.loads((TABLE / "parts" / f"{n}.json").read_text(encoding="utf-8"))
    write = lambda n, d: (TABLE / "parts" / f"{n}.json").write_text(json.dumps(d, indent=2), encoding="utf-8", newline="\n")
    light = read("DigG")
    dx, dy = (float(v) for v in middle - np.array((light["center"]["x"], light["center"]["y"])))
    for p in [light, *light["dragpoints"]]:
        p["center"]["x"] += dx
        p["center"]["y"] += dy
    write(name, light)
    uv = lambda q: ((q[0] / HALF + 1) / 2, (q[1] / HALF + 1) / 2)
    square = [(-HALF, -HALF), (HALF, -HALF), (HALF, HALF), (-HALF, HALF)]
    for kind, shape, z, image in (("Insert", [(x * GROW, y * GROW) for x, y in outline][::-1], .25, plastic), ("Lit", square, .55, lit)):
        part = read(f"DigG_{kind}")
        part.update(image=image, mesh=f"meshes/{name}_{kind}.glb")
        if kind == "Lit":
            part["lightmap"] = name
        write(f"{name}_{kind}", part)
        mesh(TABLE / "meshes" / f"{name}_{kind}.glb", [middle + (right * x + up * y) * scale for x, y in shape], [uv(q) for q in shape], z)
    return [f"{name}_Insert", name, f"{name}_Lit"]

def register(names):
    """Puts new parts in the table's list."""
    path = TABLE / "table.json"
    text = path.read_text(encoding="utf-8")
    if new := [n for n in names if f'"{n}"' not in text]:
        after = '    "ShotKicker",\n'
        assert text.count(after) == 1
        path.write_text(text.replace(after, after + "".join(f'    "{n}",\n' for n in new)), encoding="utf-8", newline="\n")

def parts():
    names = []
    for name, (middle, right, up) in places().items():
        names += insert(name, middle, right, up, SHOT)
    register(names)

if __name__ == "__main__":
    pictures()
    parts()
    print("made", ", ".join(places()))
