# Makes the mine shed over the lane into the hoist: a gable roof of boards that the ball rolls under on its way to the shaft. It stands on
# what is there already, the tube of the captive ball on the left and the board wall on the right, so nothing new is in the ball's way.
# Its shapes, wood and iron are the apron's (art/apron/apron.py). Run it with Blender (5.3 or newer), from the root of the repo:
#
#   blender -b --factory-startup -P art/props/scripts/shed.py       writes virtual/table/meshes/HoistShed_*.glb and virtual/table/images/HoistShed_*.png
#
# 1 Blender unit = 1 VPX unit. L() takes positions along the lane: right of its middle, back from the front posts, height.
import bpy, math, os, random
from mathutils import Matrix, Vector

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))))
METRES = .00053975
UP = Vector((0, 0, 1))
bpy.ops.wm.read_factory_settings(use_empty=True)
sc = bpy.context.scene
parts, joined = {"Wood": [], "Iron": []}, {}
apron = open(os.path.join(ROOT, "art", "apron", "apron.py"), encoding="utf-8").read()
for a, b in (("def mesh_obj", "def hull"), ("def mat(", "def crystal_color"), ("def worn", "colors = {")):
    exec(apron[apron.index(a):apron.index(b)])

FRONT = (319, 822)                                      # the middle between the front posts
TURN = math.radians(14.5)                               # the lane runs up and to the left
def L(v, u, z):
    c, s = math.cos(TURN), math.sin(TURN)
    return Vector((FRONT[0] + v * c - u * s, -(FRONT[1] - v * s - u * c), z))
def D(v, u, z=0): return (L(v, u, z) - L(0, 0, 0)).normalized()
ACROSS, BACK = D(1, 0), D(0, 1)
R = random.Random(21)
r = R.uniform

EAVE, RIDGE, HALF = 83, 135, 65                        # heights, and how far the roof reaches to each side
SLOPE = math.atan2(RIDGE - EAVE, HALF)
def roof(v): return RIDGE - abs(v) * math.tan(SLOPE)    # the under side of the boards
LEN0, LEN1 = -61, 76                                    # the roof, from the front to the back
TRUSS = LEN0 + 15                                       # the front truss; it hangs in front of the hole, so that the player doesn't see the ball drop
HANG = 66                                               # the boards under it end this high; a ball is 50 high, and some hop a little (test hoist counts them)
POSTS = ((-56, TRUSS + 1, 62), (-52, 3, 63), (52, 1, 78), (-52, 66, 60), (46, 66, 71))        # where they stand and on what

# ---- posts with iron shoes, and the plates on top of them
for v, u, z in POSTS:
    top = roof(v) - 9
    bar(L(v, u, z), L(v, u, top), ACROSS, 11, 11, bv=1.4)
    if top < z + 14: continue                           # on the right the beams lie almost on the board wall
    for a in (-1, 1):
        bar(L(v + a * 6.1, u, z - 1), L(v + a * 6.1, u, z + 8), BACK, 12.4, 1.4, "Iron", .4)
        bar(L(v, u + a * 6.1, z - 1), L(v, u + a * 6.1, z + 8), ACROSS, 12.4, 1.4, "Iron", .4)
    bolt(L(v, u - 7, z + 4), -BACK, 1.9)
for v in (-52, 49): bar(L(v, LEN0 + 5, roof(v) - 8), L(v, LEN1 - 3, roof(v) - 8), UP, 9, 10, bv=1.3)
bar(L(0, LEN0 + 3, RIDGE - 6), L(0, LEN1 - 3, RIDGE - 6), UP, 9, 7, bv=1.2)
# ---- the front truss: a beam across, rafters, a post in the middle
for u, w in ((TRUSS, 11), (66, 9)):
    bar(L(-61, u, EAVE - 1), L(61, u, EAVE - 1 + r(-.6, .6)), UP, w, 8, bv=1.4)
    for s in (-1, 1): bar(L(s * 60, u, roof(60) - 4.5), L(0, u, RIDGE - 4.5), D(0, 1), 7, 8, bv=1.2)
bar(L(0, TRUSS - 1, EAVE), L(0, TRUSS - 1, RIDGE - 6), ACROSS, 8.5, 7.5, bv=1.2)
# ---- the gable: upright boards behind the truss, sawn along the roof
for k in range(10):
    v = -49.5 + k * 11
    z = roof(abs(v) + 5.4) - 3.5
    if z - EAVE < 5: continue
    bar(L(v, TRUSS + 6.5, EAVE + r(-3, 0)), L(v + r(-.4, .4), TRUSS + 6.5, z), ACROSS, 10.4, 3, bv=.8)
# ---- the curtain: short boards that hang from the front beam down to just over a ball
for k in range(10):
    v = -43.5 + k * 11
    bar(L(v, TRUSS + 6.5, EAVE - 1), L(v + r(-.5, .5), TRUSS + 6.5, HANG + r(0, 3.5)), ACROSS, 10.3, 3, bv=.8)
    bolt(L(v, TRUSS + 4.6, EAVE - 9), -BACK, 1.1)
# ---- the roof: boards from the ridge to the eaves, one is short and one is gone, with narrow ones over the joints
N = round((LEN1 - LEN0) / 11.1)
W = (LEN1 - LEN0) / N
for s in (-1, 1):
    n = Vector((0, 0, 1)) * math.cos(SLOPE) + ACROSS * s * math.sin(SLOPE)
    for k in range(N):
        u = LEN0 + W * (k + .5)
        far = HALF + r(-1, 4)
        if s == 1 and k == N - 4: far = 41                  # broken off
        lift = n * (2.2 + (k % 2) * .7)
        near = 0
        if s == -1 and k == N - 3: near = 27                # slipped down
        a, b = L(s * near, u + r(-.3, .3), roof(near)) + lift, L(s * far, u + r(-.8, .8), roof(far)) + lift
        bar(a, b, BACK, W - .7, 3.4, bv=.9)
        for d in (.12, .86):
            q = a.lerp(b, d) + n * 1.6
            for e in (-.27, .27): bolt(q + BACK * W * e, n, .9)
    for k in range(1, N):
        if s == 1 and k in (N - 4, N - 3): continue
        far = HALF - 3 + r(-3, 3)
        lift = n * 5.2
        bar(L(0, LEN0 + W * k, RIDGE) + lift, L(s * far, LEN0 + W * k, roof(far)) + lift, BACK, 3.6, 2, bv=.6)
    # the iron cap on the ridge, in sheets of about 30
    sheets = round((LEN1 - LEN0) / 30); long = (LEN1 - LEN0 + 1.9) / sheets
    for k in range(sheets):
        u0 = LEN0 - 1.5 + k * long; o = n * (7 + (k % 2) * .5)
        bar(L(s * 5.2, u0, roof(5.2)) + o, L(s * 5.2, u0 + long + 1.2, roof(5.2)) + o, ACROSS * s * math.cos(SLOPE) - UP * math.sin(SLOPE), 13, 1.2, "Iron", .4)
        for q in (4, long - 3.3): bolt(L(s * 8.6, u0 + q, roof(8.6)) + o, n, 1.3)
# ---- iron on the front: plates where the beams meet, and a hook in the middle
for s in (-1, 1):
    bar(L(s * 45, TRUSS - 5.2, EAVE - 1), L(s * 60, TRUSS - 5.2, EAVE - 1), UP, 8, 1.5, "Iron", .5)
    for v in (48, 57): bolt(L(s * v, TRUSS - 6, EAVE - 1), -BACK, 1.8)
bar(L(-10, TRUSS - 5.4, EAVE), L(10, TRUSS - 5.4, EAVE), UP, 7, 1.5, "Iron", .5)
bar(L(0, TRUSS - 5.6, EAVE - 3), L(0, TRUSS - 5.6, EAVE + 14), ACROSS, 6.5, 1.5, "Iron", .5)
for v, z in ((-7, EAVE), (7, EAVE), (0, EAVE + 10)): bolt(L(v, TRUSS - 6.4, z), -BACK, 1.7)

# ---- one mesh per material
for g, obs in parts.items():
    bpy.ops.object.select_all(action="DESELECT")
    for o in obs: o.select_set(True); bpy.context.view_layer.objects.active = o
    bpy.ops.object.convert(target="MESH"); bpy.ops.object.join(); ob = joined[g] = bpy.context.view_layer.objects.active
    bpy.ops.object.mode_set(mode="EDIT"); bpy.ops.mesh.select_all(action="SELECT")
    bpy.ops.mesh.normals_make_consistent(inside=False); bpy.ops.mesh.quads_convert_to_tris(); bpy.ops.object.mode_set(mode="OBJECT")
    c = [v.co for v in ob.data.vertices]
    print(f"SHED {g}: {len(ob.data.polygons)} triangles, x {min(v.x for v in c):.0f} to {max(v.x for v in c):.0f}, y {-max(v.y for v in c):.0f} to {-min(v.y for v in c):.0f}, height {min(v.z for v in c):.1f} to {max(v.z for v in c):.0f}")
colors = {"Wood": mat("Wood", worn((.085, .062, .048), (.235, .170, .125), (.07, .048, .038), (.36, .28, .21), .25, True)),
          "Iron": mat("Iron", worn((.115, .14, .18), (.225, .265, .325), (.27, .145, .075), (.48, .54, .61), .16))}

# ---- bake colour and shadow into one picture per material, and write the models, as the apron does
bake = apron[apron.index("sc.render.engine ="):apron.index("for ob in cards")]
sizes = '(("Rock", 2048), ("Wood", 2048), ("Iron", 1024), ("Crystal", 512), ("Dark", 128))'
assert sizes in bake
DRAFT = False
exec(bake.replace(sizes, '(("Wood", 2048), ("Iron", 512))').replace("Apron_", "HoistShed_"))
print("SHED done")
