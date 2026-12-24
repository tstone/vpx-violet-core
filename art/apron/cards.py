# /// script
# requires-python = ">=3.11"
# dependencies = ["pillow", "font-fredoka-one"]
# ///
"""Makes stand-in pictures for the two apron cards from the score panel's backgrounds: uv run art/apron/cards.py

To use a card of your own, save it over virtual/table/images/ApronCard_Title.png (right) or ApronCard_Rules.png (left).
A card is 270 wide and 147 high on the table, so 1620x882 or any other picture of that shape fits.
"""
from pathlib import Path
from font_fredoka_one import FredokaOne
from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parents[2]
W, H = 1620, 882

def background(name):
    im = Image.open(ROOT / "virtual" / "dmd" / name).convert("RGB")
    im = im.resize((W, im.height * W // im.width), Image.LANCZOS)
    top = (im.height - H) // 2
    return im.crop((0, top, W, top + H))

title = background("attract.png")
face = ImageFont.truetype(FredokaOne, 112)
letters = Image.new("L", title.size)
ImageDraw.Draw(title).text((W // 2, 660), "FREE PLAY", font=face, fill=(12, 6, 22), anchor="mm", stroke_width=11, stroke_fill=(12, 6, 22))
ImageDraw.Draw(letters).text((W // 2, 660), "FREE PLAY", font=face, fill=255, anchor="mm")
ramp = Image.linear_gradient("L").resize((W, 120))
gold = Image.new("RGB", title.size, (240, 140, 40))
gold.paste(Image.composite(Image.new("RGB", ramp.size, (240, 140, 40)), Image.new("RGB", ramp.size, (255, 226, 150)), ramp), (0, 600))
title.paste(gold, (0, 0), letters)
title.save(ROOT / "virtual" / "table" / "images" / "ApronCard_Title.png", optimize=True)
background("game.png").save(ROOT / "virtual" / "table" / "images" / "ApronCard_Rules.png", optimize=True)
