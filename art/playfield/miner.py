"""The three small round inserts, clear with an RGB light below, behind the captive ball's arrow, which count towards the miner's multiball. The print (comp.py) takes their places from here.

    uv run --with numpy --with pillow art/playfield/miner.py      makes their parts, meshes and pictures in table/ again
"""
import json, math
from pathlib import Path
import numpy as np
import gems

HERE = Path(__file__).resolve().parent
TABLE = HERE.parents[1] / "table"
BEHIND, STEP = 57, 27                               # from the middle of the arrow to the nearest one, and from there to the next
RADIUS, HALF, SIZE = 9, 30, 512                     # the picture covers 60 x 60 units

def places():
    """Name -> middle. MinerDot1 lights up first; it is the farthest from the arrow."""
    _, _, x, y, heading = json.loads((HERE / "data" / "shots43.json").read_text())["ShotCaptive"]
    a = math.radians(heading)
    return {f"MinerDot{3 - i}": (x - math.sin(a) * (BEHIND + STEP * i), y + math.cos(a) * (BEHIND + STEP * i)) for i in range(3)}

def pictures():
    from PIL import Image
    g = ((np.arange(SIZE) + .5) / SIZE * 2 - 1) * HALF
    X, Y = np.meshgrid(g, g)
    r = np.hypot(X, Y)
    dist = r - RADIUS
    rays = .84 + .16 * np.cos(16 * np.arctan2(Y, X)) * np.clip(r / 5, 0, 1)
    face = np.clip(.5 - dist, 0, 1)
    plastic = (.06 + .68 * rays * face)[..., None] * np.array((.97, .99, 1.03))         # as clear as the arrows
    out = np.maximum(dist, 0)
    lit = np.clip(-(dist + .4), 0, 1) * rays + np.exp(-out / 5) * np.clip(1 - out / 18, 0, 1) * .5 * (dist > 0)
    for name, im in (("Insert_MinerDot", plastic), ("InsertLit_MinerDot", np.repeat(lit[..., None], 3, -1))):
        Image.fromarray((np.clip(im, 0, 1) * 255 + .5).astype(np.uint8)).save(TABLE / "images" / f"{name}.png", optimize=True)
        (TABLE / "images" / f"{name}.json").write_bytes((TABLE / "images" / "InsertLit_Large.json").read_bytes())

def parts():
    read = lambda n: json.loads((TABLE / "parts" / f"{n}.json").read_text(encoding="utf-8"))
    write = lambda n, d: (TABLE / "parts" / f"{n}.json").write_text(json.dumps(d, indent=2), encoding="utf-8", newline="\n")
    violet = 170 | 85 << 8 | 255 << 16              # like the arrow between games; the script gives them their colors
    circle = [(RADIUS * 1.06 * math.cos(2 * math.pi * i / 32), RADIUS * 1.06 * math.sin(2 * math.pi * i / 32)) for i in range(32)]
    fan = [(0, 0), *circle[::-1], circle[-1]]       # this way round it faces up
    square = [(x * HALF, y * HALF) for x, y in ((-1, 1), (1, 1), (1, -1), (-1, -1))][::-1]
    names = []
    for name, (x, y) in places().items():
        light = read("DigG")
        dx, dy = x - light["center"]["x"], y - light["center"]["y"]
        for p in [light, *light["dragpoints"]]:
            p["center"]["x"] += dx
            p["center"]["y"] += dy
        light.update(color=violet, color2=violet, state=0.0, state_legacy=0)
        write(name, light)
        for kind, shape, z, image in (("Insert", fan, .25, "Insert_MinerDot"), ("Lit", square, .55, "InsertLit_MinerDot")):
            part = read(f"DigG_{kind}")
            part.update(image=image, mesh=f"meshes/{name}_{kind}.glb")
            if kind == "Lit":
                part.update(lightmap=name, color=violet)
            write(f"{name}_{kind}", part)
            gems.mesh(TABLE / "meshes" / f"{name}_{kind}.glb", [(x + a, y + b) for a, b in shape],
                      [(a / HALF / 2 + .5, .5 - b / HALF / 2) for a, b in shape], z)
        names += [f"{name}_Insert", name, f"{name}_Lit"]
    path = TABLE / "table.json"
    text = path.read_text(encoding="utf-8")
    if new := [n for n in names if f'"{n}"' not in text]:
        after = '    "ShotKicker_Lit",\n'
        assert text.count(after) == 1
        path.write_text(text.replace(after, after + "".join(f'    "{n}",\n' for n in new)), encoding="utf-8", newline="\n")

if __name__ == "__main__":
    pictures()
    parts()
    print("made", ", ".join(f"{n} at {x:.0f}, {y:.0f}" for n, (x, y) in places().items()))
