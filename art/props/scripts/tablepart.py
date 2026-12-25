"""Writes meshes and parts straight into virtual/table/, for the scripts here that make a mech."""
import json, math, struct
from pathlib import Path
import numpy as np, trimesh

TABLE = Path(__file__).resolve().parents[3] / "virtual" / "table"
METRES = .00053975                                      # one table unit

def write_mesh(name, V, F, uv, look=None):              # V in table units around the part's position, z up. look: for each corner the direction it faces, instead of that of its own face
    P = np.array(V, float) * METRES
    m = trimesh.Trimesh(np.c_[P[:, 0], P[:, 2], P[:, 1]], F, process=False)
    whole = m.copy(); whole.merge_vertices(merge_tex=True, merge_norm=True)
    if whole.is_watertight:                             # which way the faces look can only be told from the joined body
        whole.fix_normals(); m.faces = [f if list(w) in ([a, b, c], [b, c, a], [c, a, b]) else f[::-1] for f, w, (a, b, c) in zip(m.faces, whole.faces, joined(m, whole))]
    else:
        m.faces = [f if n[1] > 0 else f[::-1] for f, n in zip(m.faces, m.face_normals)]        # a flat plate looks up
    N = m.vertex_normals if look is None else np.array(look, float)[:, [0, 2, 1]]
    # written by hand: the files of trimesh carry a small picture, and VPX refuses a mesh file with a picture in it
    data, views, access = b"", [], []
    for a, kind in ((m.vertices.astype("<f4"), "VEC3"), (N.astype("<f4"), "VEC3"), (np.array(uv, "<f4"), "VEC2"), (m.faces.astype("<u4").ravel(), "SCALAR")):
        views.append({"buffer": 0, "byteOffset": len(data), "byteLength": a.nbytes})
        access.append({"bufferView": len(access), "componentType": 5125 if kind == "SCALAR" else 5126, "count": len(a), "type": kind})
        data += a.tobytes()
    access[0].update(min=m.vertices.astype("<f4").min(0).tolist(), max=m.vertices.astype("<f4").max(0).tolist())
    head = json.dumps({"asset": {"version": "2.0"}, "scene": 0, "scenes": [{"nodes": [0]}], "nodes": [{"mesh": 0, "name": name}], "buffers": [{"byteLength": len(data)}],
                       "meshes": [{"primitives": [{"attributes": {"POSITION": 0, "NORMAL": 1, "TEXCOORD_0": 2}, "indices": 3}]}], "bufferViews": views, "accessors": access}).encode()
    head += b" " * (-len(head) % 4)
    (TABLE / "meshes" / f"{name}.glb").write_bytes(struct.pack("<4s2I", b"glTF", 2, 28 + len(head) + len(data)) + struct.pack("<I4s", len(head), b"JSON") + head
                                                    + struct.pack("<I4s", len(data), b"BIN\0") + data)
    print("MADE", name, len(m.vertices), len(m.faces), "closed" if whole.is_watertight else "flat")

def joined(m, whole):                                   # the faces of m, with the corners of the joined body
    at = {tuple(v): i for i, v in enumerate(whole.vertices.round(7))}
    return [[at[tuple(v)] for v in m.vertices[f].round(7)] for f in m.faces]

def write_turned(name, line, n=24):                     # a round part. line: from the bottom up, how thick (radius) and how high
    V, F, N = [], [], []
    for (r, z), (r2, z2) in zip(line, line[1:]):
        for a in range(n):
            k = len(V); s, t = 2 * math.pi * a / n, 2 * math.pi * (a + 1) / n; flat = math.hypot(z2 - z, r2 - r); out, up = (z2 - z) / flat, (r - r2) / flat
            V.extend([(r * math.cos(s), r * math.sin(s), z), (r * math.cos(t), r * math.sin(t), z), (r2 * math.cos(t), r2 * math.sin(t), z2), (r2 * math.cos(s), r2 * math.sin(s), z2)])
            N.extend((out * math.cos(q), out * math.sin(q), up) for q in (s, t, t, s)); F.extend([[k, k + 1, k + 2], [k, k + 2, k + 3]] if r2 else [[k, k + 1, k + 2]])
    F = [f if np.cross(np.subtract(V[f[1]], V[f[0]]), np.subtract(V[f[2]], V[f[0]])) @ np.array(N[f[0]]) > 0 else f[::-1] for f in F]
    write_mesh(name, V, F, [(.5, .5)] * len(V), look=N)

def part(name, like, **new):
    j = json.loads((TABLE / "parts" / f"{like}.json").read_text(encoding="utf-8")); j.update(new)
    (TABLE / "parts" / f"{name}.json").write_text(json.dumps(j, indent=2), encoding="utf-8", newline="\n")
    order = TABLE / "table.json"; text = order.read_text(encoding="utf-8")
    if f'"{name}"' not in text: order.write_bytes(text.replace('    "LiftKicker",', f'    "LiftKicker",\n    "{name}",').encode())
