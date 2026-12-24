"""The faces of the D-I-G drop targets: a mining tool from the Midjourney pieces on a dark plate, with the white and black keyline of the
inserts, so it reads from far away. The playfield in front of them already says DIG. D: the pickaxe, I: the shovel, G: a coil of rope.

    uv run --with numpy --with pillow --with scipy art/playfield/targets.py      makes DropTarget_D, _I, _G and their spot light in virtual/table/images again

Spot4 (the mine lamp on the targets) has its light baked on the faces in Spot4_DropD, _I, _G, seen at an angle. They are made again from
the new faces: each row of a spot picture is a row of the face, found from where the old faces had their stripes (the rows in ROWS), and
mirrored across the face's width. How much light falls where stays as it was.
"""
import json
from pathlib import Path
import numpy as np

HERE = Path(__file__).resolve().parent
TABLE = HERE.parents[1] / "virtual" / "table"
CUT = HERE.parent / "raw" / "set1" / "cut"
TOOLS = {"D": ("props0_2", 0), "I": ("new9_3", 0), "G": ("props3_9", 0)}       # piece, turn in degrees
FACE = (0, 234, 425, 1024)              # where the face is in the target's picture: x0, y0, x1, y1. The rest are its sides
SEEN = (313, 905)                       # the rows of the face that look at the player; above and below it bends away
UNIT = (10.6, 20.9)                     # picture pixels per table unit, across and down: the face is 40 x 32 units
PLATE = (35, 23, 51)
# Rows in each spot picture -> rows of the face: the top and bottom of both old stripes. And the face's right edge in the spot picture.
ROWS = {"D": ([179, 212, 361, 393], 325), "I": ([148, 186, 357, 392], 383), "G": ([179, 212, 361, 393], 325)}
FACE_ROWS = [235, 313, 825, 904]

def keyline(rgba, white=5, black=4):
    """The outline of the inserts around a cut-out piece: white, then black."""
    from scipy.ndimage import binary_dilation, gaussian_filter
    a = rgba[..., 3] > .5
    w = binary_dilation(a, iterations=white)
    b = binary_dilation(w, iterations=black)
    out = np.zeros_like(rgba)
    out[b] = (PLATE[0] / 255 * .2, PLATE[1] / 255 * .2, PLATE[2] / 255 * .2, 1)
    out[w] = (1, 1, 1, 1)
    out[..., 3] = gaussian_filter(out[..., 3], .7)
    k = rgba[..., 3:]
    out[..., :3] = out[..., :3] * (1 - k) + rgba[..., :3] * k
    out[..., 3] = np.maximum(out[..., 3], rgba[..., 3])
    return out

def piece(name, turn, width, height):
    """A cut-out piece, turned, brighter and with more contrast, fitted into width x height pixels with its keyline."""
    from PIL import Image
    im = Image.open(CUT / f"{name}.png").convert("RGBA")
    if turn:
        im = im.rotate(turn, Image.BICUBIC, expand=True)
    im = im.crop(im.getbbox())
    pad = 14
    scale = min((width - 2 * pad) / im.width, (height - 2 * pad) / im.height)
    im = im.resize((max(1, round(im.width * scale)), max(1, round(im.height * scale))), Image.LANCZOS)
    rgba = np.asarray(im, np.float32) / 255
    rgb = rgba[..., :3]
    rgb = np.clip((rgb - .5) * 1.25 + .5 + .08, 0, 1)            # more contrast, a little brighter: the targets sit in the dark
    rgba = np.dstack([rgb, rgba[..., 3]])
    out = np.zeros((height, width, 4), np.float32)
    y, x = (height - rgba.shape[0]) // 2, (width - rgba.shape[1]) // 2
    out[y:y + rgba.shape[0], x:x + rgba.shape[1]] = rgba
    return keyline(out)

def face(letter):
    """The whole face, as the target's picture holds it: stretched, since its pixels are not square on the target."""
    from PIL import Image
    x0, y0, x1, y1 = FACE
    w, h = x1 - x0, y1 - y0
    plate = np.full((h, w, 3), np.array(PLATE) / 255, np.float32)
    Y, X = np.mgrid[:h, :w]
    plate *= (1 - .35 * (((X - w / 2) / (w / 2)) ** 2 + ((Y - (sum(SEEN) / 2 - y0)) / (h / 2)) ** 2) / 2)[..., None]
    size = 30                                                         # the tool fills a square this many units wide, on the 40 x 32 face
    sq = round(size * UNIT[0])
    icon = piece(*TOOLS[letter], sq, sq)
    icon = np.asarray(Image.fromarray((icon * 255).astype(np.uint8)).resize((sq, round(size * UNIT[1])), Image.LANCZOS), np.float32) / 255
    top, left = round(sum(SEEN) / 2 - y0 - icon.shape[0] / 2), (w - sq) // 2
    part = plate[top:top + icon.shape[0], left:left + sq]
    plate[top:top + icon.shape[0], left:left + sq] = part * (1 - icon[..., 3:]) + icon[..., :3] * icon[..., 3:]
    return plate

def spot_rows(letter):
    """For every row of a spot picture, the row of the face it shows (or -1); and the face's right edge in the spot picture."""
    rows, right = ROWS[letter]
    v = np.arange(512, dtype=np.float32)
    y = np.interp(v, rows, FACE_ROWS, left=-1, right=-1)
    return y, right

def make():
    from PIL import Image
    from scipy.ndimage import gaussian_filter, map_coordinates
    for letter in "DIG":
        path = TABLE / "images" / f"DropTarget_{letter}.png"
        old = np.asarray(Image.open(path).convert("RGB"), np.float32) / 255
        new = old.copy()
        x0, y0, x1, y1 = FACE
        new[y0:y1, x0:x1] = face(letter)
        spot_path = TABLE / "images" / f"Spot4_Drop{letter}.png"
        spot = np.asarray(Image.open(spot_path).convert("RGB"), np.float32) / 255
        fy, right = spot_rows(letter)
        V, U = np.mgrid[:512, :512].astype(np.float32)
        X = (1 - U / right) * (x1 - x0)
        Y = fy[V.astype(int)]
        on = (Y >= 0) & (U <= right)
        look = lambda img: np.stack([map_coordinates(img[..., k], [Y, X], order=1, mode="nearest") for k in range(3)], -1)
        was, now = look(old), look(new)
        lum = lambda a: a.mean(-1)
        light = gaussian_filter(lum(spot) * on, 16) / np.maximum(gaussian_filter(lum(was) * on, 16), .03)       # smooth: only how much light, not the old art
        light = np.clip(light, 0, 4)[..., None]
        out = np.where(on[..., None], np.clip(now * light, 0, 1), spot)
        for name, img in ((path, new), (spot_path, out)):
            Image.fromarray((np.clip(img, 0, 1) * 255 + .5).astype(np.uint8)).save(name, optimize=True)
        print("made", path.name, spot_path.name)

if __name__ == "__main__":
    make()
