"""The playfield multiplier, 2X to 4X on the plank above the flippers. A crystal is printed behind each (comp.py): every activated
crystal lights the next one. Their plastic is clear with the black text, and the script gives them their colors. This takes the
amber out of their pictures, makes their lights white and moves them to their places in data/ins42.json; running it again
changes nothing.

    uv run --with numpy --with pillow art/playfield/bonus.py
"""
import json, struct
from pathlib import Path
import numpy as np
from PIL import Image

TABLE = Path(__file__).resolve().parents[2] / "virtual" / "table"
NAMES = ["Bonus2X", "Bonus3X", "Bonus4X"]
METRES = 0.00053975                                         # one table unit in a mesh file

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

def move(path, dx, dy):
    """Shifts a mesh on the table."""
    b = path.read_bytes()
    n = struct.unpack("<I", b[12:16])[0]
    head, body = json.loads(b[20:20 + n]), bytearray(b[28 + n:])
    acc = head["accessors"][head["meshes"][0]["primitives"][0]["attributes"]["POSITION"]]
    at = head["bufferViews"][acc["bufferView"]].get("byteOffset", 0)
    p = np.frombuffer(bytes(body[at:at + acc["count"] * 12]), "<f4").reshape(-1, 3) + np.array((dx, 0, dy), "<f4") * METRES
    p = p.astype("<f4")
    body[at:at + acc["count"] * 12] = p.tobytes()
    acc.update(min=[float(v) for v in p.min(0)], max=[float(v) for v in p.max(0)])
    head = json.dumps(head, separators=(",", ":")).encode()
    head += b" " * (-len(head) % 4)
    path.write_bytes(struct.pack("<4sII", b"glTF", 2, 28 + len(head) + len(body)) + struct.pack("<I4s", len(head), b"JSON") + head
                     + struct.pack("<I4s", len(body), b"BIN\0") + bytes(body))

def places():
    spots = json.loads((Path(__file__).resolve().parent / "data" / "ins42.json").read_text())
    for name in NAMES:
        path = TABLE / "parts" / f"{name}.json"
        d = json.loads(path.read_text(encoding="utf-8"))
        dx, dy = spots[name]["x"] - d["center"]["x"], spots[name]["y"] - d["center"]["y"]
        if dx == dy == 0:
            continue
        for p in [d, *d["dragpoints"]]:
            p["center"]["x"] += dx
            p["center"]["y"] += dy
        path.write_text(json.dumps(d, indent=2), encoding="utf-8", newline="\n")
        for kind in ("Insert", "Lit"):
            move(TABLE / "meshes" / f"{name}_{kind}.glb", dx, dy)

if __name__ == "__main__":
    for name in NAMES:
        clear(TABLE / "images" / f"Insert_{name}.png")
    white()
    places()
    print("made", ", ".join(NAMES), "clear")
