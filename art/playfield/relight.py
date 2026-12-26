"""Puts a changed playfield print into the baked light on the floor, so lamps do not show the old print.

The light on the floor is baked into pictures (virtual/table/images/*_Floor.png) that hold print times light. Where the print changed, this
takes the light from around the old print and lays it over the new one. Models that moved still need a real bake.
"""
import json, struct
import numpy as np
from PIL import Image
from scipy.ndimage import binary_dilation, gaussian_filter, map_coordinates

WIDTH, METRES = 952, 0.00053975             # table width in units; one unit in a mesh file
PLAIN = ("MagnetLED_Floor", "ScoopLED_Floor")       # light only, without the print. ScoopLED: see geode_light.py

def floor_area(path):
    """Where a picture lies on the table: x, y = (u, v, 1) times this."""
    b = path.read_bytes()
    n = struct.unpack("<I", b[12:16])[0]
    j, data = json.loads(b[20:20 + n]), b[28 + n:]
    def read(key, k):
        a = j["accessors"][j["meshes"][0]["primitives"][0]["attributes"][key]]
        v = j["bufferViews"][a["bufferView"]]
        return np.frombuffer(data, "<f4", a["count"] * k, v.get("byteOffset", 0) + a.get("byteOffset", 0)).reshape(-1, k)
    uv, at = read("TEXCOORD_0", 2), read("POSITION", 3)[:, [0, 2]] / METRES
    return np.linalg.lstsq(np.c_[uv, np.ones(len(uv))], at, rcond=None)[0]

def relight(table, old, new):
    """old and new: the print before and after, as PIL pictures of the same size."""
    old, new = (np.asarray(im.convert("RGB"), np.float32) / 255 for im in (old, new))
    blur = lambda a, s: gaussian_filter(a, (s, s, 0))
    changed = binary_dilation(np.abs(blur(old, 2) - blur(new, 2)).max(-1) > .05, iterations=4).astype(np.float32)
    scale, count = old.shape[1] / WIDTH, 0
    if not changed.any():
        return 0
    for path in sorted((table / "images").glob("*_Floor.png")):
        mesh = table / "meshes" / f"{path.stem}.glb"
        if path.stem in PLAIN or not mesh.exists():
            continue
        was = Image.open(path)                  # they are named .png, but most hold a JPEG, which is far smaller
        kind = was.format
        baked = np.asarray(was.convert("RGB"), np.float32) / 255
        h, w = baked.shape[:2]
        u, v = np.meshgrid((np.arange(w) + .5) / w, 1 - (np.arange(h) + .5) / h)
        x, y = np.moveaxis(np.stack([u, v, np.ones_like(u)], -1) @ floor_area(mesh), -1, 0)
        look = lambda im: map_coordinates(im, [y * scale - .5, x * scale - .5], order=1)
        lit = (baked.sum(-1) > .02).astype(np.float32)
        mask = np.clip(gaussian_filter(look(changed), 1.5), 0, 1) * lit
        if mask.max() < .05:
            continue
        before, after = (np.stack([look(p[..., k]) for k in range(3)], -1) for p in (old, new))
        light = blur(baked * lit[..., None], 6 * w / 1024) / (blur(before * lit[..., None], 6 * w / 1024) + .015)
        out = baked * (1 - mask[..., None]) + np.clip(light * after, 0, 1) * mask[..., None]
        Image.fromarray((np.clip(out, 0, 1) * 255 + .5).astype(np.uint8)).save(path, kind, optimize=True, **({"quality": 93} if kind == "JPEG" else {}))
        count += 1
    return count
