"""The small shots that are not arrows: a gem insert at the captive ball and at each piston of the stamp mill, where gems can wait like
at the large arrows. Clear, with an RGB light below; the script gives them their colors. They keep the names of the arrows they
replace (ShotCaptive, ShotPistonL, ShotPistonR). The kicker target has no insert: its light ShotKicker stays, hidden, for the
script. The print (comp.py) takes their places and shapes from here.

    uv run --with numpy --with pillow art/playfield/spots.py      makes their parts, meshes and pictures in table/ again
"""
import json, math
from pathlib import Path
import numpy as np
import gems

HERE = Path(__file__).resolve().parent
GEMS = ["ShotCaptive", "ShotPistonL", "ShotPistonR"]
CIRCLES = []
SIZE = gems.SHOT                             # the same size as every other gem insert

def _shots():
    return json.loads((HERE / "data" / "shots43.json").read_text())

def gem(name):
    """Middle, direction to the right, direction the arrow pointed: the gem's flat top faces that way."""
    _, _, x, y, heading = _shots()[name]
    a = math.radians(heading)
    return np.array((x, y)), np.array((math.cos(a), math.sin(a))), np.array((math.sin(a), -math.cos(a)))

def outline(name):
    """The outline of a gem, for the print."""
    return gems.outline(*gem(name), SIZE)

def parts():
    names = []
    for name in GEMS:
        names += gems.insert(name, *gem(name), SIZE, "Insert_GemClear")
    gems.register(names)

if __name__ == "__main__":
    parts()
    print("made", ", ".join(GEMS))
