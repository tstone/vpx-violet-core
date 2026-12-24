# Makes the ore chute at the end of the left wireform: the bottom of a chute built from boards, sawn off at the top so the ball can be
# seen dropping through it into the left inlane. The spout and its gate at the front are only for looks: the ball goes out below them.
# Its shapes, wood and iron are the apron's (art/apron/apron.py). Run it with Blender (5.3 or newer), from the root of the repo:
#
#   blender -b --factory-startup -P art/props/scripts/chute.py       writes virtual/table/meshes/OreChute_*.glb and virtual/table/images/OreChute_*.png
#
# 1 Blender unit = 1 VPX unit. All positions are table positions (x, y, height), turned into Blender's by W().
import bpy, math, os, random
from mathutils import Matrix, Vector

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))))
METRES = .00053975
UP = Vector((0, 0, 1))
bpy.ops.wm.read_factory_settings(use_empty=True)
sc = bpy.context.scene
parts, joined = {"Wood": [], "Iron": []}, {}
apron = open(os.path.join(ROOT, "art", "apron", "apron.py"), encoding="utf-8").read()
def W(x, y, z): return Vector((x, -y, z))
for a, b in (("def mesh_obj", "def hull"), ("def mat(", "def crystal_color"), ("def worn", "colors = {")):
    exec(apron[apron.index(a):apron.index(b)])

# ---- where it has to stay
# The ball is stopped by BallDropL_Stop, a ring that reaches from x 104 to 166 and to y 1600. It drops between two plastics whose tops
# are at 53, and rolls out below the front with its top at 50.
FLOOR = 53.5
LEFT, RIGHT, BACK, FRONT = 95, 176, 1545, 1609          # the middles of the four posts
TOP_BACK, TOP_FRONT = 122, 110
R = random.Random(8)
LEAN = 2                                                # the posts lean out this much at the top
def lean(x, z): return x + (LEAN if x > 133 else -LEAN) * (z - FLOOR) / 60

# ---- four posts, sawn off at an angle
for x in (LEFT, RIGHT):
    for y, top in ((BACK, TOP_BACK + 9), (FRONT, TOP_FRONT + 9)):
        z = top + R.uniform(-2, 2)
        p = bar(W(x, y, FLOOR), W(lean(x, z), y, z), (1, 0, 0), 12, 12, bv=1.4)
        for v in p.data.vertices:                       # the saw did not go through level
            if v.co.z > z - 3: v.co.z += (v.co.x - lean(x, z)) * (.25 if x < 133 else -.2) + R.uniform(-.8, .8)
    # ---- the sides: boards between the posts, the top one slanted
    for z in (61, 75.5, 90):
        q = lean(x, z) + (3 if x < 133 else -3)
        bar(W(q, BACK - 4 + R.uniform(-2, 1), z), W(q, FRONT + 3, z + R.uniform(-.5, .5)), UP, 13.8, 5, bv=1.1)
    q = lean(x, 104) + (3.4 if x < 133 else -3.4)
    bar(W(q, BACK - 5, 112), W(q, FRONT + 4, 101), UP, 15, 5, bv=1.1)
# ---- the back: one low board, under the wireform
bar(W(LEFT, BACK - 1, 60), W(RIGHT, BACK - 1, 60), UP, 12, 5, bv=1.1)
# ---- the front: two whole boards over the opening, and short ones beside it
OPEN = (113, 154)
for z in (91, 105):
    e = R.uniform(2, 5); bar(W(lean(LEFT, z) - e, FRONT, z), W(lean(RIGHT, z) + e, FRONT, z + R.uniform(-.6, .6)), UP, 13.4, 5.5, bv=1.2)
for z in (61.5, 76.5):
    bar(W(lean(LEFT, z) - 3, FRONT, z), W(OPEN[0], FRONT, z), UP, 14, 5.5, bv=1.2)
    bar(W(OPEN[1], FRONT, z), W(lean(RIGHT, z) + 3, FRONT, z), UP, 14, 5.5, bv=1.2)
# ---- the spout: a floor of three boards that slopes down to the player, with a cheek on each side
LIP = 1650
for k in range(3):
    x = OPEN[0] + 7 + k * 13.5; bar(W(x, FRONT - 6, 68), W(x, LIP + R.uniform(-3, 2), 56.5), (1, 0, 0), 13, 3.6, bv=.9)
for x in OPEN: bar(W(x, FRONT - 1, 76), W(x + (1.5 if x > 133 else -1.5), LIP - 5, 63.5), UP, 19, 5, bv=1.2)
# ---- the gate, pulled up, between two rails
for x in (OPEN[0] - 6, OPEN[1] + 6): bar(W(x, FRONT + 5.5, 57), W(x, FRONT + 5.5, 123), (1, 0, 0), 8, 6, bv=1.1)
for x in (OPEN[0] + 5, 133.5, OPEN[1] - 5): bar(W(x, FRONT + 6, 84), W(x, FRONT + 6, 121 + R.uniform(-1.5, 1.5)), (1, 0, 0), 13.6, 4, bv=1)
for z in (91, 111): bar(W(OPEN[0] - 1, FRONT + 9, z), W(OPEN[1] + 1, FRONT + 9, z), UP, 5, 1.8, "Iron", .5)
for z in (91, 111):
    for x in (OPEN[0] + 5, 133.5, OPEN[1] - 5): bolt(W(x, FRONT + 10, z), (0, -1, 0), 1.7)
# its handle
for x in (126, 141): bar(W(x, FRONT + 10, 97), W(x, FRONT + 15, 97), UP, 3, 3, "Iron", .8)
bar(W(123.5, FRONT + 15, 97), W(143.5, FRONT + 15, 97), UP, 3.4, 3.4, "Iron", 1.2)
# ---- iron: a shoe on every post, a strap over the front corners, the lip of the spout, bolts
for x in (LEFT, RIGHT):
    s = 1 if x > 133 else -1
    for y in (BACK, FRONT):
        for a in (-1, 1): bar(W(x + a * 6.6, y, FLOOR), W(x + a * 6.6, y, FLOOR + 9), (0, 1, 0), 13.6, 1.4, "Iron", .4)
        for a in (-1, 1): bar(W(x, y + a * 6.6, FLOOR), W(x, y + a * 6.6, FLOOR + 9), (1, 0, 0), 13.6, 1.4, "Iron", .4)
        bolt(W(x, y + 7, FLOOR + 4.6), (0, -1, 0), 1.9)
    for z in (76.5, 105):
        o = lean(x, z); bar(W(o - s * 17, FRONT + 3.6, z), W(o + s * 7.6, FRONT + 3.6, z), UP, 6, 1.6, "Iron", .5) if z < 100 else None
        bar(W(o + s * 6.9, FRONT + 6, z), W(o + s * 6.9, FRONT - 26, z), UP, 6, 1.6, "Iron", .5)
        bolt(W(o + s * 7.4, FRONT - 20, z), (s, 0, 0), 1.9)
        bolt(W(o, FRONT + 7, z), (0, -1, 0), 2.1)
    for z in (91, 105): bolt(W(lean(x, z), FRONT + 6.4, z + 1), (0, -1, 0), 2)
bar(W(OPEN[0] - 2, LIP - 2, 58.6), W(OPEN[1] + 2, LIP - 2, 58.6), (0, 1, 0), 6, 1.4, "Iron", .4)
for k in range(3): bolt(W(OPEN[0] + 7 + k * 13.5, LIP - 2, 59.4), (0, 0, 1), 1.5)
for x in OPEN:
    s = 1 if x > 133 else -1
    for y, z in ((FRONT + 12, 73), (LIP - 11, 66)): bolt(W(x + s * 3.6, y, z), (s, 0, 0), 1.7)

# ---- one mesh per material
for g, obs in parts.items():
    bpy.ops.object.select_all(action="DESELECT")
    for o in obs: o.select_set(True); bpy.context.view_layer.objects.active = o
    bpy.ops.object.convert(target="MESH"); bpy.ops.object.join(); ob = joined[g] = bpy.context.view_layer.objects.active
    bpy.ops.object.mode_set(mode="EDIT"); bpy.ops.mesh.select_all(action="SELECT")
    bpy.ops.mesh.normals_make_consistent(inside=False); bpy.ops.mesh.quads_convert_to_tris(); bpy.ops.object.mode_set(mode="OBJECT")
    c = [v.co for v in ob.data.vertices]
    print(f"CHUTE {g}: {len(ob.data.polygons)} triangles, x {min(v.x for v in c):.0f} to {max(v.x for v in c):.0f}, y {-max(v.y for v in c):.0f} to {-min(v.y for v in c):.0f}, height {min(v.z for v in c):.1f} to {max(v.z for v in c):.0f}")
colors = {"Wood": mat("Wood", worn((.085, .062, .048), (.235, .170, .125), (.07, .048, .038), (.36, .28, .21), .25, True)),
          "Iron": mat("Iron", worn((.115, .14, .18), (.225, .265, .325), (.27, .145, .075), (.48, .54, .61), .16))}

# ---- bake colour and shadow into one picture per material, and write the models, as the apron does
bake = apron[apron.index("sc.render.engine ="):apron.index("for ob in cards")]
sizes = '(("Rock", 2048), ("Wood", 2048), ("Iron", 1024), ("Crystal", 512), ("Dark", 128))'
assert sizes in bake
DRAFT = False
exec(bake.replace(sizes, '(("Wood", 1024), ("Iron", 512))').replace("Apron_", "OreChute_"))
print("CHUTE done")
