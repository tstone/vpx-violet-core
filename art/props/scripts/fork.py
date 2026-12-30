# /// script
# requires-python = ">=3.11,<3.14"
# dependencies = ["trimesh==4.6.8", "numpy", "scipy", "networkx", "shapely==2.1.2", "mapbox-earcut==1.0.3"]
# ///
# Makes the ball lock of the center crystal: a target at the back of its lane, and the fork in front of it, two pins on one coil that come up through
# the board and hold a ball between them and the target. Run it from anywhere:   uv run art/props/scripts/fork.py
# In table units (0.54 mm). The gap between the pins has to be smaller than a ball, so they hold it, and big enough that a ball in front of them
# still touches the held one.
import json, math
import numpy as np, trimesh
from shapely.geometry import Point, box
from tablepart import TABLE, part, write_mesh, write_turned

MIDDLE = 391.0                  # of the target, from left to right
FORK_X = 398.0                  # of the pins: halfway between the left post and the right guide, so a ball has the same room on both sides
FORK_Y, GAP, PIN = 345.0, 52.0, 7.4                     # the pins: how far down the table, from middle to middle (28 mm), and their radius (8 mm thick)
PIN_UP, TIP = 42.0, 12.0                                # how far they stand out of the board (23 mm), and the point on top (6 mm)
FACE_Y, WIDE, HIGH, THICK = 236.0, 58.0, 46.0, 5.0      # the target: its face, 31 x 25 mm. Farther back the timber over the lane would hide it
like = lambda name: json.loads((TABLE / "parts" / f"{name}.json").read_text(encoding="utf-8"))

# ---- the target: what the ball hits, and what it looks like: a steel plate with a colored face
old = like("OreWheelL_Target")["dragpoints"][0]
corners = [(-WIDE / 2, 0), (WIDE / 2, 0), (WIDE / 2, -30), (-WIDE / 2, -30)]          # as deep as the room behind it, so nothing gets in there
part("CrystalTarget", "OreWheelL_Target", height_top=HIGH, overwrite_physics=True, elasticity=.3, elasticity_falloff=.1, friction=.1,      # softer than the other targets, with foam behind it: the fork needs the time
     dragpoints=[{**old, "center": {"x": MIDDLE + x, "y": FACE_Y + y}} for x, y in corners])

def plate(name, shape, front, back, bevel, **look):     # a flat shape that stands up and looks at the player, its front edge rounded off
    V, F, UV = [], [], []
    def ring(s, y, n=64): return [(p.x, y, p.y) for p in (s.exterior.interpolate(i / n, normalized=True) for i in range(n))]
    def add(points, faces):
        k = len(V); V.extend(points); F.extend([[k + i for i in f] for f in faces]); UV.extend((.5 + x / 80, .5 + (z - HIGH / 2) / 80) for x, y, z in points)
    inner = shape.buffer(-bevel)
    rows = [ring(shape, back), ring(shape, front - bevel), ring(inner, front)]; n = len(rows[0])
    for a, b in zip(rows, rows[1:]):
        for i in range(n): j = (i + 1) % n; add([a[i], a[j], b[j], b[i]], [(0, 1, 2), (0, 2, 3)])
    for r in (rows[0], rows[-1]):
        c = (0.0, r[0][1], HIGH / 2 + 1); add([p for p in r] + [c], [(i, (i + 1) % n, n) for i in range(n)])
    write_mesh(name, V, F, UV)
    part(name, "HoistScoop", mesh=f"meshes/{name}.glb", collidable=False, toy=True, prim_rot1_z=0.0, position={"x": MIDDLE, "y": FACE_Y, "z": 0.0, "w": 0.0},
         static_rendering=True, visible=True, lightmap="", disable_lighting_below=0.0, backfaces_enabled=True, **look)

soft = lambda x0, z0, x1, z1, r: box(x0 + r, z0 + r, x1 - r, z1 - r).buffer(r, quad_segs=6)
plate("CrystalTarget_Plate", soft(-WIDE / 2, 2, WIDE / 2, HIGH, 5), -1.6, -THICK, 1.0, image="", material="Dark Iron")
plate("CrystalTarget_Face", soft(-WIDE / 2 + 4, 6, WIDE / 2 - 4, HIGH - 4, 4), 0, -1.6, .8, image="", material="Rubber Violet")

# ---- the fork: two pins, and their holes with a steel ring. VPX only knows the pins as an obstacle where they stand when the table loads, so here
# they are up; the script takes them down at once
for i, side in ((1, -1), (2, 1)):
    write_turned(f"Fork{i}", [(PIN, -10), (PIN, PIN_UP), (PIN * .15, PIN_UP + TIP), (0, PIN_UP + TIP + .5)])
    part(f"Fork{i}", "zCol_Rubber_Post028", position={"x": FORK_X + side * GAP / 2, "y": FORK_Y, "z": 0.0, "w": 0.0}, size={"x": 1.0, "y": 1.0, "z": 1.0, "w": 0.0}, use_mesh=True, mesh=f"meshes/Fork{i}.glb",
         material="Metal", physics_material="zCol_Metal", visible=True, collidable=True, prim_rot1_z=0.0, disable_lighting_below=0.0, scatter=0.0, hitEvent=True, ui_locked=False)
for name, shape, z, material in (("ForkHoles", lambda c: c.buffer(PIN + 1.2), 1.1, "Switch Slot"), ("ForkRings", lambda c: c.buffer(PIN + 3.6).difference(c.buffer(PIN + 1.2)), 1.4, "Metal")):
    V, F = [], []
    for side in (-1, 1):
        v, f = trimesh.creation.triangulate_polygon(shape(Point(side * GAP / 2, 0)), engine="earcut")
        F.extend((f + len(V)).tolist()); V.extend((x, y, z) for x, y in v)
    write_mesh(name, V, F, [(.5 + x / 80, .5 + y / 80) for x, y, z in V])
    part(name, "HoistScoop", mesh=f"meshes/{name}.glb", collidable=False, toy=True, prim_rot1_z=0.0, position={"x": FORK_X, "y": FORK_Y, "z": 0.0, "w": 0.0},
         static_rendering=True, visible=True, lightmap="", disable_lighting_below=0.0, backfaces_enabled=True, image="", material=material)
reach = math.sqrt((PIN + 25) ** 2 - (GAP / 2) ** 2)     # from the line of the pins to the middle of a ball that touches both
print(f"a held ball rests at y {FORK_Y - reach:.1f}, a ball in front of the pins stops at y {FORK_Y + reach:.1f}: {2 * reach:.1f} apart, they touch below 50")
