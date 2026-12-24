"""The crack in the rock from the headframe down to the Mana Well, which lights up from below: a slot in the playfield in the shape of the
crack, filled with clear resin, with the print over it. While it is dark there is nothing to see but the print.

It is lit by Vein1 (at the headframe) to Vein12 (at the well), one RGB light each. Their pictures fade into each other, so the light can
run along the crack without steps. The shape follows the dark line of the crack in the print itself.

    uv run --with numpy --with pillow --with scipy art/playfield/vein.py      makes their parts, meshes and pictures in virtual/table/ again
"""
import json
from pathlib import Path
import numpy as np
from PIL import Image
from scipy.ndimage import gaussian_filter, gaussian_filter1d, map_coordinates
import gems

TABLE = Path(__file__).resolve().parents[2] / "virtual" / "table"
COUNT, FINE = 12, 3                                 # lights; picture dots per table unit
# (points along the crack, how wide the slot is at each end). The first one is the crack, the others are cracks that branch off it and end
CRACKS = [
    ([(340, 733), (368, 763), (382, 788), (398, 800), (422, 820), (430, 837), (432, 863), (434, 892), (458, 898), (475, 910), (492, 937), (512, 960), (527, 987), (540, 1010), (578, 1020), (622, 1034)], (8, 10)),
    ([(430, 837), (431, 815), (438, 797), (455, 765), (452, 747), (434, 712)], (6, 2.5)),
    ([(434, 892), (412, 912), (388, 935), (370, 952)], (6, 2.5)),
    ([(540, 1010), (524, 1036), (508, 1062)], (5, 2.5)),
]

def follow(points, light, loose=5):
    """Every unit along these points, moved to the darkest line of the print close by."""
    p = np.array(points, float)
    far = np.r_[0, np.cumsum(np.hypot(*np.diff(p, axis=0).T))]
    s = np.arange(0, far[-1], 1.)
    q = np.stack([np.interp(s, far, p[:, i]) for i in (0, 1)], 1)
    t = np.gradient(gaussian_filter1d(q, 4, axis=0), axis=0)
    t /= np.hypot(*t.T)[:, None]
    n = np.stack((-t[:, 1], t[:, 0]), 1)
    off = np.linspace(-loose, loose, 21)
    at = q[:, None] + n[:, None] * off[None, :, None]
    dark = -map_coordinates(light, [at[..., 1], at[..., 0]], order=1) * 60 - .02 * off ** 2
    dark = np.exp(dark - dark.max(1, keepdims=True))
    move = gaussian_filter1d((dark * off).sum(1) / dark.sum(1), 2.5)
    return q + n * move[:, None]

def picture():
    """The lit slot (0 to 1), how far along the crack every dot is (0 to 1), and the corner of the picture on the table."""
    art = Image.open(TABLE / "images" / "Playfield_Art.jpg").convert("L").resize((952, 2162), Image.LANCZOS)
    light = gaussian_filter(np.asarray(art, float) / 255, 1.2)
    lines = [follow(p, light) for p, _ in CRACKS]
    every = np.concatenate(lines)
    x0, y0 = np.floor(every.min(0)) - 30
    x1, y1 = np.ceil(every.max(0)) + 30
    X, Y = np.meshgrid(np.arange(x0, x1, 1 / FINE) + .5 / FINE, np.arange(y0, y1, 1 / FINE) + .5 / FINE)
    rng = np.random.default_rng(4)
    slot, near, along = np.zeros_like(X), np.full_like(X, 1e9), np.zeros_like(X)
    noise = lambda size: (lambda n: n / n.std())(gaussian_filter(rng.normal(size=X.shape), size * FINE))
    rough = .9 * noise(2) + .2 * noise(.7)                # chipped edges
    core = np.zeros_like(X)
    for k, (line, (_, ends)) in enumerate(zip(lines, CRACKS)):
        wide = np.linspace(*ends, len(line)) * (1 + .5 * np.clip(gaussian_filter1d(rng.normal(size=len(line)), 5) * 3, -.6, .6))        # it is a crack, not a tube
        strength = np.linspace(1, 1 if k == 0 else .35, len(line))
        start = 0 if k == 0 else np.hypot(*(lines[0] - line[0]).T).argmin()
        for i, (x, y) in enumerate(line):
            d = np.hypot(X - x, Y - y)
            near_ = d < wide[i] + 4
            inside = wide[i] / 2 - d[near_] + rough[near_] * min(1, wide[i] / 6)
            slot[near_] = np.maximum(slot[near_], np.clip(inside * 1.6 + .5, 0, 1) * strength[i])
            core[near_] = np.maximum(core[near_], np.exp(-(d[near_] / (wide[i] * .27)) ** 2) * strength[i])
            closer = d < near
            near[closer] = d[closer]
            along[closer] = (i if k == 0 else start) / len(lines[0])
    print_ = map_coordinates(np.asarray(art, float) / 255, [Y, X], order=1)
    ink = np.clip(1 + 5 * (gaussian_filter(print_, .4 * FINE) - gaussian_filter(print_, 4 * FINE)) + .09 * noise(.9), .35, 1.3)       # the print over the resin still shows: its darker lines stay darker
    bleed = gaussian_filter(slot, 2.5 * FINE) * .22 + gaussian_filter(slot, 9 * FINE) * .3         # and the light spreads a little in the print around it
    lit = 1 - (1 - np.clip(slot * (.42 + .58 * core) * ink, 0, 1)) * (1 - bleed * (.35 + 1.3 * print_))
    edge = np.minimum.reduce([X - x0, x1 - X, Y - y0, y1 - Y]) / 12
    return np.clip(lit * np.clip(edge, 0, 1), 0, 1), gaussian_filter(along, 3 * FINE), (x0, y0)

def parts():
    lit, along, (x0, y0) = picture()
    places = along * COUNT - .5
    names = []
    for i in range(COUNT):
        share = np.clip(1 - np.abs(np.clip(places, 0, COUNT - 1) - i), 0, 1)       # all of them together are the whole crack
        mine = lit * share
        ys, xs = np.nonzero(mine > .004)
        a, b, c, d = xs.min(), xs.max() + 1, ys.min(), ys.max() + 1
        name = f"Vein{i + 1}"
        image = TABLE / "images" / f"InsertLit_{name}.png"
        Image.fromarray((np.repeat(mine[c:d, a:b, None], 3, -1) * 255 + .5).astype(np.uint8)).save(image, optimize=True)
        info = json.loads((TABLE / "images" / "InsertLit_Large.json").read_text(encoding="utf-8"))
        info.update(width=int(b - a), height=int(d - c))
        image.with_suffix(".json").write_text(json.dumps(info, indent=2), encoding="utf-8", newline="\n")
        read = lambda n: json.loads((TABLE / "parts" / f"{n}.json").read_text(encoding="utf-8"))
        write = lambda n, v: (TABLE / "parts" / f"{n}.json").write_text(json.dumps(v, indent=2), encoding="utf-8", newline="\n")
        w = mine[c:d, a:b]
        gy, gx = np.mgrid[c:d, a:b]
        x, y = x0 + (gx * w).sum() / w.sum() / FINE, y0 + (gy * w).sum() / w.sum() / FINE
        light = read("DigG")
        dx, dy = x - light["center"]["x"], y - light["center"]["y"]
        for p in [light, *light["dragpoints"]]:
            p["center"]["x"] += dx
            p["center"]["y"] += dy
        violet = 170 | 85 << 8 | 255 << 16
        light.update(color=violet, color2=violet, state=0.0, state_legacy=0)
        write(name, light)
        part = read("DigG_Lit")
        part.update(image=image.stem, mesh=f"meshes/{name}_Lit.glb", lightmap=name, color=violet, alpha=220.0)        # brighter than an insert: it has to be seen while it moves
        write(f"{name}_Lit", part)
        left, right, top, bottom = (float(v) for v in (x0 + a / FINE, x0 + b / FINE, y0 + c / FINE, y0 + d / FINE))
        gems.mesh(TABLE / "meshes" / f"{name}_Lit.glb", [(left, bottom), (right, bottom), (right, top), (left, top)], [(0, 0), (1, 0), (1, 1), (0, 1)], .55)     # 1 is the top of a picture
        names += [name, f"{name}_Lit"]
        print(f"{name} at {x:.0f}, {y:.0f}")
    gems.register(names)
    return lit, along, (x0, y0)

if __name__ == "__main__":
    parts()
