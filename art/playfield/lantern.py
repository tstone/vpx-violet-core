"""The lantern in the middle of the playfield: its print, and its inserts (glass, flame, TOO DARK beside it). The spinners charge it, so
both spinner blades show a lantern, lit (Spinner_Lantern), and a round flame insert lies under each spinner and flashes as it turns.

    uv run --with numpy --with pillow --with scipy art/playfield/lantern.py      makes art/props/lantern.png and its parts, meshes and pictures in virtual/table/ again

The lettering uses the font Impact, like the other inserts. The print (comp.py) takes the places from here.
"""
import json, math
from pathlib import Path
import numpy as np
import gems

HERE = Path(__file__).resolve().parent
TABLE = HERE.parents[1] / "virtual" / "table"
RAW, CUT = HERE.parent / "raw" / "set5" / "lantern.png", HERE.parent / "props" / "lantern.png"
LEAN = 0                                            # degrees clockwise: it stands straight above the carts
MIDDLE, TOP, HEIGHT = 437, 922, 310                 # where the lantern stands, in table units: the middle of its glass, its top, its height
# TOO DARK, to the right of the lantern: x, y, radius, corners, text or number of flames, color
# LampSpinL and LampSpinR: a flame under each spinner, the size of the multiplier inserts. The left one lies just past its spinner (the
# left orbit's arrow ends right under it), the right one just before it.
SIGNS = {"LampDark": (544, 1096, 24, 4, "TOO\nDARK", (255, 40, 30)),
         "LampSpinL": (137.5, 872, 18, 40, 1, (255, 140, 20)), "LampSpinR": (582.5, 318, 18, 40, 1, (255, 140, 20))}
SPINNERS = ("Spinner001", "Spinner002")
FLAME = (0, 8)                                      # from the middle of the glass to the middle of the flame

def sign(name, grow=0):
    x, y, r, n, *_ = SIGNS[name]
    r, turn = (r + grow) / math.cos(math.pi / n), 0                  # a diamond for four corners, a circle for many
    return [(x + r * math.cos(turn + 2 * math.pi * i / n), y + r * math.sin(turn + 2 * math.pi * i / n)) for i in range(n)]

def cut_out():
    """Takes the lantern off its white background. Returns the glass as a mask, and where the cut picture sits in table units."""
    from PIL import Image
    from scipy.ndimage import binary_dilation, binary_erosion, gaussian_filter, label
    from scipy.spatial import ConvexHull
    raw = Image.open(RAW).convert("RGB").rotate(-LEAN, Image.BICUBIC, expand=True, fillcolor=(255, 255, 255))
    im = np.asarray(raw, np.float32) / 255
    h, w = im.shape[:2]
    areas, _ = label(im.min(-1) > .50)                  # the glass is shaded towards its rim
    glass = areas == areas[int(h * .62), w // 2]
    spots = np.argwhere(binary_dilation(binary_erosion(glass, iterations=6), iterations=6))
    ys, xs = np.mgrid[:h, :w]
    glass = np.all([a * ys + b * xs + c <= 0 for a, b, c in ConvexHull(spots).equations], axis=0)
    pale = im.min(-1) > .60
    areas, _ = label(pale)
    solid = ~pale
    for i, size in enumerate(np.bincount(areas.ravel())):       # small pale spots are highlights, not gaps
        if i and size < 150:
            solid |= areas == i
    solid |= binary_dilation(glass, iterations=3)
    parts, _ = label(solid)
    solid = parts == np.bincount(parts.ravel())[1:].argmax() + 1
    ys, xs = np.where(solid)
    box = (xs.min() - 2, ys.min() - 2, xs.max() + 3, ys.max() + 3)
    alpha = np.clip(gaussian_filter(binary_erosion(solid, iterations=2).astype(np.float32), .8), 0, 1)
    scale = HEIGHT / (box[3] - box[1])
    left = MIDDLE - (np.where(glass)[1].mean() - box[0]) * scale
    return im, alpha, glass, box, scale, left

def glass_outline(glass, box, scale, left, n=40):
    ys, xs = np.where(glass)
    cy, cx = ys.mean(), xs.mean()
    out = []
    for i in range(n):
        a = 2 * math.pi * i / n
        r = 0
        while glass[int(cy + math.sin(a) * r), int(cx + math.cos(a) * r)]:
            r += .5
        out.append((left + (cx + math.cos(a) * r - box[0]) * scale, TOP + (cy + math.sin(a) * r - box[1]) * scale))
    return (left + (cx - box[0]) * scale, TOP + (cy - box[1]) * scale), out

def save(name, rgb):
    from PIL import Image
    Image.fromarray((np.clip(rgb, 0, 1) * 255 + .5).astype(np.uint8)).save(TABLE / "images" / f"{name}.png", optimize=True)
    (TABLE / "images" / f"{name}.json").write_bytes((TABLE / "images" / "InsertLit_Large.json").read_bytes())

def distance(points, X, Y):                         # below 0 inside
    d, inside = np.full(X.shape, 1e9), np.zeros(X.shape, bool)
    for a, b in zip(points, points[1:] + points[:1]):
        e = np.subtract(b, a)
        t = np.clip(((X - a[0]) * e[0] + (Y - a[1]) * e[1]) / e.dot(e), 0, 1)
        d = np.minimum(d, np.hypot(X - a[0] - e[0] * t, Y - a[1] - e[1] * t))
        if a[1] != b[1]:
            inside ^= ((a[1] > Y) != (b[1] > Y)) & (X < (b[0] - a[0]) * (Y - a[1]) / (b[1] - a[1]) + a[0])
    return np.where(inside, -d, d)

def drop(X, Y, wide, up, down, at=0):               # the shape of a flame, 0 to 1
    t = np.clip((Y - at + up) / (up + down), 1e-4, 1)
    edge = wide * 1.9 * t ** 1.15 * np.sqrt(1 - t) + 2.2 * np.sin(t * 5) * (1 - t)
    return np.where((Y > at - up) & (Y < at + down), np.clip((edge - np.abs(X + 1.6 * np.sin(t * 4))) / 1.6, 0, 1), 0)

# the flame on the bonus inserts: half its width is 1, and y goes down. A corner is a point that is given twice.
FIRE = [(.12, -1.5), (.12, -1.5), (.30, -.95), (.72, -.45), (.95, .10), (.85, .62), (.48, .95), (0, 1.05), (-.48, .95), (-.86, .62), (-.95, .12),
        (-.78, -.32), (-.62, -.72), (-.62, -.72), (-.42, -.28), (-.26, -.22), (-.26, -.22), (-.20, -.70), (-.06, -1.12)]
HEART = [(.02, -.22), (.02, -.22), (.22, .10), (.42, .40), (.36, .74), (0, .90), (-.36, .74), (-.42, .40), (-.20, .10)]

def curve(points, n=12):                            # a smooth closed line through the points
    p, out = np.array(points, float), []
    for i in range(len(p)):
        a, b, c, d = (p[(i + k) % len(p)] for k in (-1, 0, 1, 2))
        if np.allclose(b, c):
            continue
        for t in np.arange(n) / n:
            out.append(.5 * (2 * b + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t * t + (3 * b - a - 3 * c + d) * t ** 3))
    return out

def fire(flames, size=512, half=50):                # dark flames with a bright heart: 0 dark, 1 clear
    from PIL import Image, ImageDraw
    big = Image.new("L", (size * 4, size * 4), 255)
    for at, wide in flames:
        for shape, ink in ((FIRE, 0), (HEART, 255)):
            ImageDraw.Draw(big).polygon([((at + x * wide) / half * size * 2 + size * 2, (1.8 + y * wide) / half * size * 2 + size * 2) for x, y in curve(shape)], fill=ink)
    return np.asarray(big.resize((size, size), Image.LANCZOS), np.float32) / 255

def grid(middle, half, size=512):
    g = ((np.arange(size) + .5) / size * 2 - 1) * half
    X, Y = np.meshgrid(g + middle[0], g + middle[1])
    return X, Y

def add(name, middle, shape, half, color, insert, lit, z=0.0):
    """One light with its plastic and its lit picture. shape None: light only, on top of another insert."""
    read = lambda n: json.loads((TABLE / "parts" / f"{n}.json").read_text(encoding="utf-8"))
    write = lambda n, d: (TABLE / "parts" / f"{n}.json").write_text(json.dumps(d, indent=2), encoding="utf-8", newline="\n")
    number = color[0] | color[1] << 8 | color[2] << 16
    light = read("DigG")
    dx, dy = middle[0] - light["center"]["x"], middle[1] - light["center"]["y"]
    for p in [light, *light["dragpoints"]]:
        p["center"]["x"] += dx
        p["center"]["y"] += dy
    light.update(color=number, color2=number, state=0.0, state_legacy=0)
    write(name, light)
    uv = lambda p: ((p[0] - middle[0]) / half / 2 + .5, .5 - (p[1] - middle[1]) / half / 2)      # the top row of a picture is v = 1
    square = [(middle[0] + x * half, middle[1] + y * half) for x, y in ((-1, 1), (1, 1), (1, -1), (-1, -1))][::-1]
    names = []
    if shape:
        save(f"Insert_{name}", insert)
        fan = [middle, *shape[::-1], shape[-1]]     # this way round it faces up
        part = read("DigG_Insert")
        part.update(image=f"Insert_{name}", mesh=f"meshes/{name}_Insert.glb")
        write(f"{name}_Insert", part)
        gems.mesh(TABLE / "meshes" / f"{name}_Insert.glb", fan, [uv(p) for p in fan], .25)
        names.append(f"{name}_Insert")
    save(f"InsertLit_{name}", lit)
    part = read("DigG_Lit")
    part.update(image=f"InsertLit_{name}", mesh=f"meshes/{name}_Lit.glb", lightmap=name, color=0xFFFFFF if name in ("LampGlass", "LampFlame") else number)
    write(f"{name}_Lit", part)
    gems.mesh(TABLE / "meshes" / f"{name}_Lit.glb", square, [uv(p) for p in square], .55 + z)
    return names + [name, f"{name}_Lit"]

def blade():
    """Both faces of a spinner blade, one above the other in the picture: a Midjourney lantern (art/raw/set1/cut/props2_5), its pale
    glass lit warm, with the keyline of the inserts, in a warm glow on dark. Bright and outlined, so it reads at a distance."""
    import targets
    face = np.full((512, 1024, 3), np.array(targets.PLATE) / 255, np.float32)
    Y, X = np.mgrid[:512, :1024]
    face += np.exp(-np.hypot((X - 512) / 1.9, Y - 270) / 120)[..., None] * .8 * np.array((1.0, .52, .14))
    pic = targets.piece("props2_5", 0, 360, 500)
    rgb, a = pic[..., :3], pic[..., 3:]
    pale = np.clip((rgb.min(-1) - .55) / .25, 0, 1) * np.clip(1 - (rgb.max(-1) - rgb.min(-1)) / .25, 0, 1)
    pale[:120] = 0                                                  # not the ring on top
    warm = np.array((1.0, .80, .42)) + (rgb.mean(-1, keepdims=True) - .75) * .6
    pic[..., :3] = rgb * (1 - pale[..., None]) + np.clip(warm, 0, 1) * pale[..., None]
    left = 512 - 180
    part = face[6:506, left:left + 360]
    face[6:506, left:left + 360] = part * (1 - a) + pic[..., :3] * a
    out = np.concatenate([face, face])
    save("Spinner_Lantern", out)
    read = lambda n: json.loads((TABLE / "parts" / f"{n}.json").read_text(encoding="utf-8"))
    for n in SPINNERS:
        part = read(n)
        part["image"] = "Spinner_Lantern"
        (TABLE / "parts" / f"{n}.json").write_text(json.dumps(part, indent=2), encoding="utf-8", newline="\n")
    (TABLE / "images" / "Spinner_Lantern.json").write_text(json.dumps({"$type": "image", "import_path": "", "width": 1024, "height": 1024,
                                                                         "alpha_test": 1.0, "opaque": True}, indent=2), encoding="utf-8", newline="\n")

def make():
    from PIL import Image, ImageDraw, ImageFont
    from scipy.ndimage import gaussian_filter, map_coordinates
    im, alpha, glass, box, scale, left = cut_out()
    middle, outline = glass_outline(glass, box, scale, left)
    cut = np.dstack([np.where(glass[..., None], .09, im), alpha])[box[1]:box[3], box[0]:box[2]]
    Image.fromarray((np.clip(cut, 0, 1) * 255 + .5).astype(np.uint8)).save(CUT, optimize=True)
    blade()
    names = []

    X, Y = grid(middle, 95)                         # the glass: the painted one, in the dark and lit from inside
    look = lambda a: map_coordinates(a, [(Y - TOP) / scale + box[1], (X - left) / scale + box[0]], order=1, mode="nearest")
    paint = np.stack([look(im[..., k]) for k in range(3)], -1)
    dist = distance(outline, X, Y)
    inside = np.clip(.5 - dist, 0, 1)[..., None]
    shade = np.clip((paint.mean(-1, keepdims=True) - .78) / .22, 0, 1)
    plastic = (.10 + .26 * shade) * np.array((1.0, .95, .86))
    fx, fy = middle[0] + FLAME[0], middle[1] + FLAME[1]
    near = np.exp(-np.hypot(X - fx, (Y - fy) * .85) / 27.5)[..., None]
    warm = np.array((1.0, .60, .20)) * (1 - near) + np.array((1.0, .84, .50)) * near
    out = np.maximum(dist, 0)[..., None]
    lit = inside * (.42 + .58 * near) * (.75 + .25 * shade) * warm + (1 - inside) * np.exp(-out / 17) * np.clip(1 - out / 50, 0, 1) * .42 * np.array((1.0, .55, .18))
    names += add("LampGlass", middle, outline, 95, (255, 170, 70), plastic, lit)

    half = 40 * 275 / 345
    X, Y = grid((0, 0), 40)                         # the flame: a drop with a pale heart
    a = math.radians(LEAN)
    U, V = X * math.cos(a) + Y * math.sin(a), Y * math.cos(a) - X * math.sin(a)
    body, heart = drop(U, V, 12.5, 27, 15, 2)[..., None], drop(U, V, 7, 13, 11, 4)[..., None]
    glow = gaussian_filter(body[..., 0], 30)[..., None]
    flame = np.maximum(body * np.array((1.0, .58, .16)), heart * np.array((1.0, .93, .70))) + glow * .5 * np.array((1.0, .5, .15))
    names += add("LampFlame", (fx, fy), None, half, (255, 170, 70), None, flame * np.clip((40 - np.maximum(abs(X), abs(Y))) / 8, 0, 1)[..., None], .1)

    for name, (x, y, r, n, text, color) in SIGNS.items():
        X, Y = grid((x, y), 50)
        points = sign(name)
        dist = distance(points, X, Y)
        rays = .84 + .16 * np.cos(32 * np.arctan2(Y - y, X - x)) * np.clip(np.hypot(X - x, Y - y) / 8, 0, 1)
        if isinstance(text, int):
            clear = fire([(0, 12)] if text == 1 else [(-8.6, 8.2), (8.6, 8.2)])
        else:
            word = Image.new("L", (512, 512))
            lines = text.split("\n")
            font = ImageFont.truetype("impact.ttf", 76)
            for k, line in enumerate(lines):
                ImageDraw.Draw(word).text((256, 256 + (k - (len(lines) - 1) / 2) * 80), line, font=font, fill=255, anchor="mm")
            clear = 1 - np.asarray(word, np.float32) / 255
        face = np.clip(.5 - dist, 0, 1) * clear
        tint = np.array(color) / 255
        plastic = (.06 + .66 * rays * face)[..., None] * (tint * .9 + .1) * np.clip(face + .25, 0, 1)[..., None]
        out = np.maximum(dist, 0)
        lit = np.clip(-(dist + .6), 0, 1) * rays * clear + np.exp(-out / 8) * np.clip(1 - out / 24, 0, 1) * .5 * (dist > 0)
        names += add(name, (x, y), sign(name, .6), 50, color, plastic, np.repeat(lit[..., None], 3, -1))

    path = TABLE / "table.json"
    text = path.read_text(encoding="utf-8")
    if new := [n for n in names if f'"{n}"' not in text]:
        after = '    "ShotKicker",\n'
        assert text.count(after) == 1
        path.write_text(text.replace(after, after + "".join(f'    "{n}",\n' for n in new)), encoding="utf-8", newline="\n")
    print("glass", [round(v) for v in middle], "lantern from", round(left), "to", round(left + (box[2] - box[0]) * scale))
    (HERE / "data" / "lantern.json").write_text(json.dumps({"x": round(left, 1), "y": TOP, "w": round((box[2] - box[0]) * scale, 1), "h": HEIGHT}) + "\n", newline="\n")

if __name__ == "__main__":
    make()
