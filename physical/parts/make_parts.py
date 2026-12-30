# /// script
# requires-python = "==3.12.*"
# dependencies = ["build123d==0.15.0", "ezdxf==1.4.5", "shapely==2.1.2", "reportlab==4.4.4", "numpy", "scipy"]
# ///
"""The parts and cutouts that only this table has: exports what is drawn by hand, and draws the screws that depend on its board.

  uv run physical/parts/make_parts.py

What any table can use is in the pinball-hardware repo, next to this one, and is made there with tools/playfield/parts.py. All in mm, the top of a 12 mm board at Z 0, like there:
what goes below the board is drawn for 12 mm, and model.py moves it when parts.toml has another thickness. Only what goes through the board, or depends on it in another way, uses BOARD."""
import math
import os
import sys
from pathlib import Path

from build123d import Cylinder, Pos

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
TOOLS = ROOT.parent / "pinball-hardware/tools/playfield"
if not TOOLS.is_dir():
    sys.exit(f"{TOOLS} not found: get the newest version of the pinball-hardware repo, next to this one")
os.environ["PINBALL_PROJECT"] = str(ROOT)
sys.path.insert(0, str(TOOLS))
import mechs as own  # noqa: E402  as mechs() is a function here
import parts  # noqa: E402
import project  # noqa: E402
from parts import frame, hexagon, pan, socket  # noqa: E402

BOARD = own.thickness()
shop = parts.Shop(HERE)


def screws():
    """Those that go through the board and more, so the nut's place depends on its thickness. 6-32 and 8-32, common sizes, not measured."""
    washer = lambda z: Pos(0, 0, z) * Cylinder(4.75, .9)
    bare = lambda z: Pos(0, 0, z + 1.2) * Cylinder(3.45, 2.4)  # a pan head without a washer, in a recess
    nut = hexagon(7.94, -2.8)
    # the ore cart's two screws, with washer and nut below. Zero: what the head's washer lies on, 25.2 above the board
    shop.save("bolts/6-32x1-3-4-base", pan(0, 1) + Pos(0, 0, .9 - 44.45 / 2) * Cylinder(1.3, 44.45) + washer(-25.2 - BOARD - .45) + Pos(0, 0, -25.2 - BOARD - .9) * nut)
    # the rebound block's two screws, with washer and nut below. Zero: the recess for the head, 23.99 above the board
    shop.save("bolts/6-32x1-3-4-block", bare(0) + Pos(0, 0, -44.45 / 2) * Cylinder(1.3, 44.45) + washer(-23.99 - BOARD - .45) + Pos(0, 0, -23.99 - BOARD - .9) * nut)
    # the mine's four long bolts, with their nut in a lug of the chute, 6 below the board. Zero: the recess for the head, 42 above the board
    shop.save("bolts/6-32x2-1-2-mine", bare(0) + Pos(0, 0, -63.5 / 2) * Cylinder(1.3, 63.5) + Pos(0, 0, -42 - BOARD - 6.2) * nut)
    # the hangers' screws, 8-32 x 1 in, with washer and nut below. Zero: the top of the plate, 6.17 above the board
    shop.save("bolts/8-32x1-hanger", Pos(0, 0, 1.45) * Cylinder(4.1, 2.9) + Pos(0, 0, -12.7) * Cylinder(1.95, 25.4) + washer(-6.17 - BOARD - .45) + Pos(0, 0, -6.17 - BOARD - .9) * hexagon(8.73, -3.18))
    # the two that hold the tub of the ore cart. Zero: where the head seats
    shop.save("bolts/m3x10-tub", socket(1.5) + Pos(0, 0, -5) * Cylinder(1.5, 10))


def rounded(x0, y0, x1, y1, r):
    """A box with round corners."""
    c = [(x1 - r, y1 - r, 0), (x0 + r, y1 - r, 90), (x0 + r, y0 + r, 180), (x1 - r, y0 + r, 270)]
    return [(x + r * math.cos(math.radians(a + k * 11.25)), y + r * math.sin(math.radians(a + k * 11.25))) for x, y, a in c for k in range(9)]


def mechs():
    """The holes of the mechs that only this table has. The places of the screws are those in the parts, with their holes."""
    below, top = "BRACKET_SCREWS_BELOW", "SCREWS_TOP"
    turn = math.radians(-35.4)  # of the hood over the shaft, as in its assembly.toml
    shop.dxf("mechs/mine-shaft", [
        ("SCOOP_OPENING", "shape", frame(-19.525, -19.525, 19.525, 19.525)),
        ("BALL_HOLE", "shape", rounded(-13.4, -73.1, 27.6, -34.6, 8.0)),  # 38 mm deep: in the simulation every ball stays in from 36 mm on
        *((below, "hole", x, y, 5.0) for x, y in ((-34.38, 0), (34.38, 0), (0, 26.55))),                       # the scoop
        *(("POST_HOLE", "hole", x, y, 3.9) for x, y in ((-21, -66), (-21, -32), (36.4, -60), (33, -32.5))),    # long 6-32 bolts: through the entry, the board and the subway
        *((top, "hole", x * math.cos(turn) - y * math.sin(turn), x * math.sin(turn) + y * math.cos(turn), 3.8) for x, y in ((-14, -28.5), (1, 29), (-33, -9), (-33, 4)))])  # the hood over the shaft
    shop.dxf("mechs/kicking-target", [
        ("TARGET_SLOT", "shape", frame(-19.5, -13.8, 4.5, 13.8)),
        *((below, "hole", x, y, 3.8) for x, y in ((8.4, -17), (8.4, 17))),                    # the housing. Guess
        *((below, "hole", x, y, 4.4) for x, y in ((77.2, -12), (77.2, 12), (64.26, 0)))])     # the coil bracket. Guess
    shop.dxf("mechs/ore-cart", [("POST_HOLE", "hole", x, y, 3.9) for x, y in ((-21, 25), (18, 40))])

    # two 6-32 screws from above go through it, with a nut and washer below: the brackets of the targets leave no room for T-nuts
    shop.dxf("blocks/rebound-block", [("POST_HOLE", "hole", x, y, 3.9) for x, y in ((18.6, 21.6), (37.4, -4.0))])


for part in own.follow():  # the few parts that depend on the thickness of the board. Those of pinball-hardware have a copy here then
    parts.PARTS[part](shop, part)
screws()
shop.drawn("blocks/rebound-block")
shop.drawn("boards/backboard")  # cut from the same plywood as the playfield
mechs()
for file in ("ore-cart/ore-cart-base", "ore-cart/ore-cart-tub", "mine-shaft/entry-hood", "mine-shaft/entry-chute", "mine-shaft/turn-hood"):
    shop.printed(f"mechs/{file}")
# the ramps and guides are drawn where they stand on the board. The places of the screws are those in the parts
project.skill("pinball-printed-ramps")
from ramp import Ramp  # noqa: E402
project.skill("pinball-playfield")
from guide import Guide  # noqa: E402
for kind, draw in (("ramps", Ramp), ("guides", Guide)):
    for p in map(draw, sorted(f.parent.name for f in (HERE / kind).glob("*/draft.toml"))):
        shop.printed(f"{kind}/{p.name}/{p.name}", step=True)
        if not p.spec.get("by_hand"):
            shop.dxf(f"{kind}/{p.name}", [(layer, "hole", *q) for layer, *q in p.holes()])
