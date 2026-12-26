"""The light under the center crystal, on the floor of the geode (virtual/table/images/ScoopLED_Floor.png).

This light is not baked: it is worked out from the print, so it is right again after every change of the print. The picture is nearly
grey, as the script gives the light its color.
"""
import numpy as np
from PIL import Image, ImageDraw
from scipy.ndimage import gaussian_filter, map_coordinates

WIDTH = 952
LAMPS = [(391, 232), (391, 280), (391, 328)]        # three small LEDs under the foot of the crystal
HEIGHT = 48
AREA = [(346, 400), (346, 352), (348, 300), (351, 245), (366, 211), (391, 200), (416, 211), (432, 245), (436, 290), (444, 326), (462, 400)]
END, FADE = 382, 40                                 # where the light ends in front, and how long it takes to fade

def shine(x, y, z=0, normal=(0, 0, 1)):
    """How much light arrives at a point, about 1 right below a lamp."""
    total = 0
    for lx, ly in LAMPS:
        d = np.stack([lx - x, ly - y, HEIGHT - z + 0 * x], -1)
        r = np.linalg.norm(d, axis=-1)
        total = total + np.clip((d * normal).sum(-1) / r, 0, 1) / (.35 + (r / 62) ** 2)
    return total * .62

def floor_light(table, art, area):
    """art: the print. area: relight.floor_area of the light's mesh."""
    art = np.asarray(art.convert("RGB"), np.float32) / 255
    path, k, size = table / "images" / "ScoopLED_Floor.png", art.shape[1] / WIDTH, 1024
    u, v = np.meshgrid((np.arange(size) + .5) / size, 1 - (np.arange(size) + .5) / size)
    x, y = np.moveaxis(np.stack([u, v, np.ones_like(u)], -1) @ area, -1, 0)
    paint = np.stack([map_coordinates(art[..., c], [y * k - .5, x * k - .5], order=1, mode="nearest") for c in range(3)], -1)
    grey = (paint @ np.array([.35, .4, .25]))[..., None]
    mask = Image.new("L", (WIDTH * 4, 500 * 4))
    ImageDraw.Draw(mask).polygon([(a * 4, b * 4) for a, b in AREA], fill=255)
    mask = map_coordinates(gaussian_filter(np.asarray(mask, np.float32) / 255, 6), [y * 4 - .5, x * 4 - .5], order=1, mode="constant")
    mask = mask * np.clip((END - y) / FADE, 0, 1)
    light = (.05 + 1.25 * (.6 * grey + .4 * paint)) * (shine(x, y) * mask)[..., None]
    Image.fromarray((np.clip(light, 0, 1) * 255 + .5).astype(np.uint8)).save(path, "JPEG", quality=93)
