# /// script
# requires-python = ">=3.11,<3.14"
# dependencies = ["trimesh==4.6.8", "numpy", "scipy", "networkx", "shapely==2.1.2", "mapbox-earcut==1.0.3"]
# ///
# Makes the entrance of the mine hoist, under the shed: the hole in the floor with its steel rim, and the hood behind it, one bent sheet that turns
# the ball down into the hole. Run it from anywhere:   uv run art/props/scripts/mine_entry.py
# It writes the meshes MineHood, MineRim and MineHole, and the parts that go with them: also MineKicker, which catches the ball, and MineBlock, the
# invisible block between the hood and the shaft, where a ball would stay.
# Everything is measured from the middle of the shaft (part LiftKicker), in table units: a is how far into the lane's direction (minus is toward the
# player), b how far to the player's left.
import json, math
import numpy as np, trimesh
from scipy.interpolate import CubicSpline
from shapely.geometry import LineString, box
from shapely.affinity import translate
from tablepart import TABLE, part, write_mesh

SHAFT = np.array([257.0, 694.0])
IN = np.array([-.29, -.957]) / math.hypot(.29, .957); LEFT = np.array([IN[1], -IN[0]])
HOLE = -93.0                                           # middle of the hole
DEPTH, SHEET = 52.0, 3.4                                # the hole from front to back (28 mm), and the thickness of the steel (1.8 mm)
GUIDE_L = 31.0                                          # the steel guides on both sides: HoistGuide is straight, HoistGuideR opens toward the player
GUIDE_R = ((-140, -67), (-117, -63), (-88, -55), (-55, -45), (-25, -34))
right = lambda a: float(np.interp(a, *zip(*GUIDE_R)))
MIDDLE = (GUIDE_L + right(HOLE)) / 2
# the hood from the side, from below the floor up and over the ball: how far in, and how high
HOOD = [(-66, -14), (-65, 0), (-64.5, 14), (-65.5, 28), (-69.5, 41), (-77, 52), (-87.5, 59.5), (-99, 63.5), (-110, 65)]

def world(a, b): return SHAFT + IN * a + LEFT * b
CENTER = world(HOLE, MIDDLE)
def save(name, V, F, uv, look=None):                    # look: for each corner the direction it faces, instead of that of its own face
    turn = lambda P: np.array([(*(IN * a + LEFT * b), z) for a, b, z in P])
    write_mesh(name, turn(V) - np.array([*(CENTER - SHAFT), 0]), F, uv, None if look is None else turn(look))

# ---- the hood: the line from the side made thick, as wide as the lane. Every face has its own corners, so the edges stay sharp
line = np.array(HOOD, float); at = np.r_[0, np.cumsum(np.hypot(*np.diff(line, axis=0).T))]
line = CubicSpline(at, line)(np.linspace(0, at[-1], 25)); t = np.gradient(line, axis=0); t /= np.hypot(*t.T)[:, None]; n = np.stack((t[:, 1], -t[:, 0]), 1)
n *= np.sign(n[6, 0])                                   # away from the ball
skins = (line, line + n * SHEET); V, F, UV, LOOK = [], [], [], []
def quad(p, look):
    k = len(V); V.extend(p); UV.extend(((q[1] + 70) / 110, (q[2] + 20) / 100) for q in p); F.extend(((k, k + 1, k + 2), (k, k + 2, k + 3))); LOOK.extend((*q,) for q in look)
sides = lambda a: (right(a) + 2.6, GUIDE_L - 2.6)
for i in range(len(line) - 1):
    for s, way in zip(skins, (-1, 1)): quad([(s[i][0], sides(s[i][0])[0], s[i][1]), (s[i][0], sides(s[i][0])[1], s[i][1]), (s[i+1][0], sides(s[i+1][0])[1], s[i+1][1]), (s[i+1][0], sides(s[i+1][0])[0], s[i+1][1])],
                                            [(way * n[k][0], 0, way * n[k][1]) for k in (i, i, i + 1, i + 1)])
    for e in (0, 1): quad([(p[0], sides(p[0])[e], p[1]) for p in (skins[0][i], skins[0][i+1], skins[1][i+1], skins[1][i])], [(0, e * 2 - 1, 0)] * 4)
for i in (0, -1): quad([(skins[0][i][0], sides(skins[0][i][0])[0], skins[0][i][1]), (skins[0][i][0], sides(skins[0][i][0])[1], skins[0][i][1]), (skins[1][i][0], sides(skins[1][i][0])[1], skins[1][i][1]), (skins[1][i][0], sides(skins[1][i][0])[0], skins[1][i][1])], [(-t[0][0], 0, -t[0][1]) if i == 0 else (t[-1][0], 0, t[-1][1])] * 4)
save("MineHood", V, F, UV, LOOK)

# ---- the hole: a dark plate just over the wood and the layers of light on it, and the rim of the scoop around it
width = GUIDE_L - right(HOLE) - 12
hole = translate(LineString([(0, -(width - DEPTH) / 2), (0, (width - DEPTH) / 2)]).buffer(DEPTH / 2, quad_segs=10), HOLE, MIDDLE)
rim = hole.buffer(4.5).intersection(box(-160, -90, -65, GUIDE_L - 2)).difference(hole)
for name, shape, z in (("MineHole", hole, 1.1), ("MineRim", rim, 1.4)):
    v, f = trimesh.creation.triangulate_polygon(shape, engine="earcut")
    save(name, [(a, b, z) for a, b in v], f, [(.5 + (b - MIDDLE) / 120, .5 + (a - HOLE) / 120) for a, b in v])

at = {"x": float(CENTER[0]), "y": float(CENTER[1]), "z": 0.0, "w": 0.0}
plain = dict(prim_rot1_z=0.0, position=at, static_rendering=True, visible=True, lightmap="", disable_lighting_below=0.0, backfaces_enabled=True)
part("MineHood", "HoistScoop", **plain, mesh="meshes/MineHood.glb", image="", material="Metal", elasticity=.3, elasticity_falloff=0.0, friction=.1)
part("MineRim", "HoistScoop", **plain, mesh="meshes/MineRim.glb", image="", material="Metal", collidable=False, toy=True)
part("MineHole", "HoistScoop", **plain, mesh="meshes/MineHole.glb", image="", material="Switch Slot", collidable=False, toy=True)
part("MineKicker", "LiftKicker", center={"x": float(CENTER[0]), "y": float(CENTER[1])}, radius=31.0)
old = json.loads((TABLE / "parts" / "HoistBase.json").read_text(encoding="utf-8"))["dragpoints"][0]
block = [(-63, GUIDE_L), (-63, right(-63)), (-36, right(-36)), (-36, GUIDE_L)]
part("MineBlock", "HoistBase", height_top=64.0, dragpoints=[{**old, "smooth": False, "center": dict(zip("xy", map(float, world(*p))))} for p in block])
print("hole at", CENTER.round(1), "width", round(width, 1), "ball's middle can be", round(right(HOLE) + 26.5, 1), "to", GUIDE_L - 26.5, "around", MIDDLE)
