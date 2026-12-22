# /// script
# dependencies = ["numpy", "pillow", "scipy"]
# ///
"""Cuts the signs out of sign.png (FILL MINE CARTS), crystals.png (ACTIVATE CRYSTALS) and keepout.png (KEEP OUT): the white around
them, its pale stains and the specks go. Each picture is cropped to what is left.

    uv run art/raw/set8/cut.py
"""
from pathlib import Path
from PIL import Image, ImageFilter
import numpy as np
from scipy import ndimage

HERE = Path(__file__).resolve().parent
for name in ("sign", "crystals", "keepout"):
    a = np.asarray(Image.open(HERE / f"{name}.png").convert("RGB")).astype(int)
    lo, hi = a.min(2), a.max(2)
    back = (hi - lo < 45) & (lo > 150)                              # white paper, its grey shadows and cream stains: hardly any color
    parts, n = ndimage.label(back)
    edge = set(np.r_[parts[0], parts[-1], parts[:, 0], parts[:, -1]]) - {0}
    out = np.isin(parts, list(edge))
    size = ndimage.sum(np.ones_like(parts), parts, range(n + 1))
    for i in range(1, n + 1):                                       # gaps between boards and posts: pure white, not the cream letters
        if i not in edge and size[i] >= 80 and a[parts == i].min(1).mean() > 238:
            out |= parts == i
    keep = ~out
    pieces, m = ndimage.label(keep)
    keep = pieces == 1 + np.argmax(ndimage.sum(keep, pieces, range(1, m + 1)))      # the board: no specks
    alpha = Image.fromarray((keep * 255).astype("uint8")).filter(ImageFilter.MinFilter(3)).filter(ImageFilter.GaussianBlur(.8))
    im = Image.fromarray(a.astype("uint8")).convert("RGBA")
    im.putalpha(alpha)
    ys, xs = np.where(keep)
    im = im.crop((xs.min() - 4, ys.min() - 4, xs.max() + 5, ys.max() + 5))
    (HERE / "cut").mkdir(exist_ok=True)
    im.save(HERE / "cut" / f"{name}.png", optimize=True)
    print("made", HERE / "cut" / f"{name}.png", im.size)
