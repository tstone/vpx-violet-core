"""Paints the light of the three crystal spires from blue at the foot to a pinkish purple at the tips.

Every spire has three lightmaps (Spire<n>_B_Lit, _M_Lit, _T_Lit in virtual/table/images), one for each of its lights. They were grey: the
script colored each band evenly, and the top band lights most of the crystal, so a spire looked one color. This finds the height of
every texel on the spire's mesh and colors the lightmaps by that height. The script then lights the bands white (SpireColor).
Running it again gives the same pictures: the brightness is read from the blue channel, which every color here has at full.

    uv run --with numpy --with pillow art/spires/gradient.py
"""
from pathlib import Path
import numpy as np
from PIL import Image
import glb

TABLE = Path(__file__).resolve().parents[2] / "virtual" / "table"
STOPS = [(0.0, (20, 80, 255)), (0.5, (95, 70, 255)), (1.0, (205, 60, 255))]      # foot, middle, tips: blue to pinkish purple
FOOT, TIPS = 30, 90                                 # percentiles of the heights the middle band and the top band light: blue there, and pink

def heights(mesh, size):
    """The height of the mesh at every texel of a size x size picture; NaN where no triangle is."""
    p, uv, faces = glb.read(mesh)
    out = np.full((size, size), np.nan)
    x, y = uv[:, 0] * size - .5, (1 - uv[:, 1]) * size - .5    # v = 0 is the bottom row of these pictures
    z = p[:, 1]
    for a, b, c in faces:
        x0, x1 = int(max(np.floor(min(x[a], x[b], x[c])), 0)), int(min(np.ceil(max(x[a], x[b], x[c])), size - 1))
        y0, y1 = int(max(np.floor(min(y[a], y[b], y[c])), 0)), int(min(np.ceil(max(y[a], y[b], y[c])), size - 1))
        if x1 < x0 or y1 < y0:
            continue
        X, Y = np.meshgrid(np.arange(x0, x1 + 1), np.arange(y0, y1 + 1))
        d = (y[b] - y[c]) * (x[a] - x[c]) + (x[c] - x[b]) * (y[a] - y[c])
        if abs(d) < 1e-12:
            continue
        u = ((y[b] - y[c]) * (X - x[c]) + (x[c] - x[b]) * (Y - y[c])) / d
        v = ((y[c] - y[a]) * (X - x[c]) + (x[a] - x[c]) * (Y - y[c])) / d
        w = 1 - u - v
        inside = (u >= -.02) & (v >= -.02) & (w >= -.02)
        out[Y[inside], X[inside]] = (u * z[a] + v * z[b] + w * z[c])[inside]
    return out

def color(t):
    t = np.clip(t, 0, 1)[..., None]
    out = np.zeros(t.shape[:-1] + (3,))
    for (t0, c0), (t1, c1) in zip(STOPS, STOPS[1:]):
        k = np.clip((t - t0) / (t1 - t0), 0, 1)
        part = (t >= t0) & (t <= t1)
        out = np.where(part, np.array(c0) + (np.array(c1) - np.array(c0)) * k, out)
    return out / 255

def spire(n):
    bands = {}
    for band in ("B", "M", "T"):
        path = TABLE / "images" / f"Spire{n}_{band}_Lit.png"
        im = Image.open(path)
        a = np.asarray(im.convert("RGBA")).astype(float) / 255
        bands[band] = (path, im.mode, a, heights(TABLE / "meshes" / f"Spire{n}_{band}_Lit.glb", im.size[0]))
    lit = lambda band: (lambda a, h: h[(a[..., 2] > .08) & ~np.isnan(h)])(*bands[band][2:])
    foot, tips = np.percentile(lit("M"), FOOT), np.percentile(lit("T"), TIPS)     # below the foot it is the base: blue
    for band, (path, mode, a, h) in bands.items():
        t = np.where(np.isnan(h), .5, (h - foot) / (tips - foot))
        rgb = a[..., 2:3] * color(t)                 # the brightness, in the color of its height
        out = np.dstack([rgb, a[..., 3:]])
        Image.fromarray((np.clip(out, 0, 1) * 255 + .5).astype(np.uint8), "RGBA").convert(mode).save(path, optimize=True)
    print(f"Spire{n}: foot {foot:.4f}, tips {tips:.4f}")

if __name__ == "__main__":
    for n in ("L", "C", "R"):
        spire(n)
