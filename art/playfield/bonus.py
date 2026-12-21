"""The playfield multiplier, 2X to 5X on the plank above the flippers. A crystal is printed behind 2X, 3X and 4X and the Flux
Well behind 5X (comp.py): each finished crystal lights the next one. Their plastic is clear with the black text, and the script
gives them their colors. This takes the amber out of their pictures and makes their lights white; running it again changes
nothing.

    uv run --with numpy --with pillow art/playfield/bonus.py
"""
import json
from pathlib import Path
import numpy as np
from PIL import Image

TABLE = Path(__file__).resolve().parents[2] / "table"
NAMES = ["Bonus2X", "Bonus3X", "Bonus4X", "Bonus5X"]

def clear(path):
    """Amber plastic becomes clear plastic: the same light and shade, without the color."""
    a = np.asarray(Image.open(path).convert("RGB")).astype(float) / 255
    warm = a[..., 0] - a[..., 2]
    color = np.clip(warm / np.maximum(a[..., 0], 1e-3) * 2.5, 0, 1)[..., None]     # 1 on the amber, 0 on the text and the dark around
    grey = np.clip(a.mean(2, keepdims=True) * 2.6, 0, .78) * np.array((.97, .99, 1.03))
    out = a * (1 - color) + grey * color
    Image.fromarray((np.clip(out, 0, 1) * 255 + .5).astype(np.uint8)).save(path, optimize=True)

def white():
    for name in NAMES:
        for part, keys in ((name, ("color", "color2")), (f"{name}_Lit", ("color",))):
            path = TABLE / "parts" / f"{part}.json"
            d = json.loads(path.read_text(encoding="utf-8"))
            d.update({k: 0xFFFFFF for k in keys})
            path.write_text(json.dumps(d, indent=2), encoding="utf-8", newline="\n")

if __name__ == "__main__":
    for name in NAMES:
        clear(TABLE / "images" / f"Insert_{name}.png")
    white()
    print("made", ", ".join(NAMES), "clear")
