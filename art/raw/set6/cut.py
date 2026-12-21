# /// script
# dependencies = ["numpy", "pillow", "scipy"]
# ///
"""Cuts the three mine carts out of carts.png: the white around them, the grey shadows under them and between the rails, the
pick axe and the black bar at the bottom go. The helmet goes to a picture of its own, so the print can make it smaller.
cut/carts.png keeps the size of carts.png, so places measured on it stay true.

    uv run art/raw/set6/cut.py
"""
from pathlib import Path
from PIL import Image, ImageFilter
import numpy as np
from scipy import ndimage

HERE = Path(__file__).resolve().parent
a = np.asarray(Image.open(HERE / "carts.png").convert("RGB")).astype(int)
a[917:] = 255                                                   # the black bar
lo, hi = a.min(2), a.max(2)
back = (hi - lo < 38) & (lo > 70)                               # white paper and its grey shadows: no color in them
parts, n = ndimage.label(back)
edge = set(np.r_[parts[0], parts[-1], parts[:, 0], parts[:, -1]]) - {0}
out = np.isin(parts, list(edge))
size = ndimage.sum(np.ones_like(parts), parts, range(n + 1))
for i in range(1, n + 1):                                       # pockets the outlines close in: between the rails, under the carts
    if i not in edge and size[i] >= 500 and (size[i] > 1500 or a[parts == i].min(1).mean() > 150):
        out |= parts == i
gaps = (hi - lo < 40) & (lo > 60) & (a[..., 2] >= a[..., 1]) & ~out  # the dim paper seen between the rails: grey with a hint of violet
gaps[:450] = False                                              # above the rails the purple gems look the same
holes, k = ndimage.label(gaps)
size = ndimage.sum(np.ones_like(holes), holes, range(k + 1))
out |= np.isin(holes, [i for i in range(1, k + 1) if size[i] >= 300])
keep = ~out
pieces, m = ndimage.label(keep)
keep = ndimage.sum(keep, pieces, range(m + 1))[pieces] > 2000   # specks
pieces, m = ndimage.label(keep)
axe, helmet = pieces[640, 150], pieces[650, 1000]               # a point on the handle, one on the helmet
assert axe and helmet and len({axe, helmet, pieces[500, 616]}) == 3, "the axe or the helmet touches a cart"
im = Image.fromarray(a.astype("uint8")).convert("RGBA")
soft = lambda m: Image.fromarray((m * 255).astype("uint8")).filter(ImageFilter.MinFilter(3)).filter(ImageFilter.GaussianBlur(.8))
(HERE / "cut").mkdir(exist_ok=True)
for name, mask in (("carts", keep & (pieces != axe) & (pieces != helmet)), ("helmet", pieces == helmet)):
    one = im.copy()
    one.putalpha(soft(mask))
    if name == "helmet":
        ys, xs = np.where(mask)
        one = one.crop((xs.min() - 4, ys.min() - 4, xs.max() + 5, ys.max() + 5))
    one.save(HERE / "cut" / f"{name}.png", optimize=True)
    print("made", HERE / "cut" / f"{name}.png", one.size)
