"""The small shots that are not arrows: a gem insert at the captive ball and at each wheel of the ore cart, where gems can wait like
at the large arrows. Clear, with an RGB light below; the script gives them their colors. They keep the names of the arrows they
replace (ShotCaptive, ShotWheelL, ShotWheelR). The scoop, the start of the center crystal, has a clear diamond instead of an arrow:
only the main shots have arrows. The outlanes have the same small diamond, lit while their ball save is; the inlanes have no inserts. The kicker target has no insert: its light ShotKicker stays, hidden, for the script, and the print
leaves it out (NONE). The print (comp.py) takes their places and shapes from here.

    uv run --with numpy --with pillow art/playfield/spots.py      makes their parts, meshes and pictures in virtual/table/ again
"""
import json, math
from pathlib import Path
import numpy as np
import gems

HERE = Path(__file__).resolve().parent
GEMS = ["ShotCaptive", "ShotWheelL", "ShotWheelR"]
DIAMONDS = ["ShotScoop", "LaneLeftOut", "LaneRightOut"]
SMALL = 21 / 33                              # the small diamond, against TOO DARK's size, which its pictures are drawn for
LANES = {"LaneLeftOut": (51, 1550), "LaneRightOut": (823, 1550)}       # upright, where the old round lane inserts were
CIRCLES = []
NONE = ["ShotKicker"]
SHAPES = GEMS + DIAMONDS + CIRCLES
SIZE = gems.SHOT                             # the same size as every other gem insert

def _shots():
    return json.loads((HERE / "data" / "shots43.json").read_text())

def gem(name):
    """Middle, direction to the right, direction the arrow pointed: the gem's flat top faces that way."""
    if name in LANES:
        return np.array(LANES[name], dtype=float), np.array((1.0, 0.0)), np.array((0.0, -1.0))
    _, _, x, y, heading = _shots()[name]
    a = math.radians(heading)
    return np.array((x, y)), np.array((math.cos(a), math.sin(a))), np.array((math.sin(a), -math.cos(a)))

def outline(name):
    """The outline of a gem or a diamond, for the print."""
    middle, right, up = gem(name)
    if name in DIAMONDS:
        return [middle + (right * x + up * y) * SMALL for x, y in gems.DIAMOND]
    return [middle + (right * x + up * y) * SIZE for x, y in gems.OUTLINE]

def parts():
    names = []
    for name in GEMS:
        names += gems.insert(name, *gem(name), SIZE, "Insert_GemClear")
    gems.pictures(gems.DIAMOND, gems.DIAMOND_FACETS, (None, "Insert_DiamondClear", "InsertLit_Diamond"))
    for name in DIAMONDS:
        names += gems.insert(name, *gem(name), SMALL, "Insert_DiamondClear", gems.DIAMOND, "InsertLit_Diamond")
    gems.register(names)

if __name__ == "__main__":
    parts()
    print("made", ", ".join(GEMS))
