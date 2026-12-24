"""The three mine carts in the lower third and the six gem inserts in each (clear, so the script can light them in any color), in a pyramid of 3, 2 and 1: teal on the left,
purple on the right, cobalt in front. The print (comp.py) places the cart picture (art/raw/set6), the helmet beside it and the gem seats from here.

    uv run --with numpy --with pillow art/playfield/carts.py      makes their parts and meshes in virtual/table/ again
"""
import numpy as np
import gems

PICTURE = (1232, 928)                       # art/raw/set6/cut/carts.png, in pixels
X, TOP, WIDE = 437, 1177, 546               # the middle of the picture, its top and its width, in table units
STEP, SIZE = 45, gems.SHOT                  # from gem to gem; the same size as every other gem insert
PYRAMID = [(-1, .45), (0, .45), (1, .45), (-.5, -.4), (.5, -.4), (0, -1.25)]     # in the order they fill, in steps
LOADS = {"Teal": (308, 189, 3, 6), "Purple": (905, 189, 4, 6), "Cobalt": (606, 527, 2, 4)}  # middle of the load in pixels, nudge in units

def box():
    """Where the picture goes: left, top, width, height."""
    k = WIDE / PICTURE[0]
    return X - WIDE / 2, TOP, WIDE, PICTURE[1] * k

def places():
    """Name -> middle. CartTeal1 to 6, CartPurple1 to 6, CartCobalt1 to 6."""
    k = WIDE / PICTURE[0]
    out = {}
    for color, (px, py, nx, ny) in LOADS.items():
        mx, my = X + (px - PICTURE[0] / 2) * k + nx, TOP + py * k + ny
        for i, (a, b) in enumerate(PYRAMID):
            out[f"Cart{color}{i + 1}"] = np.array((mx + a * STEP, my + b * STEP))
    return out

RIGHT, UP = np.array((1.0, 0.0)), np.array((0.0, -1.0))

def outline(middle):
    return gems.outline(middle, RIGHT, UP, SIZE)

def parts():
    names = []
    for name, middle in places().items():
        names += gems.insert(name, middle, RIGHT, UP, SIZE, "Insert_GemClear")
    gems.register(names)

if __name__ == "__main__":
    parts()
    print("made", ", ".join(places()))
