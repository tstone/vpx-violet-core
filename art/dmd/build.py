# /// script
# requires-python = ">=3.11"
# dependencies = ["pillow", "font-fredoka-one"]
# ///
"""Makes the pictures and fonts of the full DMD panel in dmd/: uv run art/dmd/build.py [--mockup folder]

The panel is 1280x720. The script of the table writes the score and the messages on top of these pictures.
The letters are Fredoka One (SIL Open Font License), with a bevel and a dark rim like the title.
"""
import sys
from pathlib import Path
from font_fredoka_one import FredokaOne
from PIL import Image, ImageChops, ImageDraw, ImageFilter, ImageFont

ROOT = Path(__file__).resolve().parents[2]
RAW, OUT = ROOT / "art" / "raw", ROOT / "dmd"
W, H = 1280, 720
TEXT = "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789 .,:;!?'\"()+-/&%"

def vertical(size, top, bottom):
    ramp = Image.linear_gradient("L").resize(size)
    return Image.composite(Image.new("RGB", size, bottom), Image.new("RGB", size, top), ramp)

def backdrop():
    wall = Image.open(RAW / "set3" / "p1.png").convert("RGB")
    wall = wall.resize((wall.width * H // wall.height, H), Image.LANCZOS).crop((300, 0, 300 + W, H))
    shade = Image.new("L", (W, H), 0)           # dark in the middle, where the text goes
    ImageDraw.Draw(shade).ellipse((60, 40, W - 60, H - 70), fill=150)
    return Image.composite(Image.new("RGB", (W, H), (9, 5, 18)), wall, shade.filter(ImageFilter.GaussianBlur(110)))

def put(im, name, centre, width, dim=1.0):
    piece = Image.open(RAW / "set1" / "cut" / name).convert("RGBA")
    piece = piece.resize((width, piece.height * width // piece.width), Image.LANCZOS)
    alpha = piece.getchannel("A")
    at = (centre[0] - piece.width // 2, centre[1] - piece.height // 2)
    im.paste(piece.convert("RGB").point(lambda v: int(v * dim)), at, alpha)

def panel(title):
    im = backdrop()
    for name, x in (("crystal1_teal.png", 70), ("crystal2_violet.png", W - 70)):
        put(im, name, (x, H - 60), 330, .55)
    if title:
        put(im, "title.png", (W // 2, 235), 760)
    return im

def font(name, size, chars, top, bottom, rim):
    """A BMFont sheet: one row of letters, shaded from top to bottom, with a light upper edge and a dark rim."""
    face, pad = ImageFont.truetype(FredokaOne, size), rim + 2
    up, down = face.getmetrics()
    line = up + down + 2 * pad
    widths = {c: round(face.getlength(c)) for c in chars}
    if "0" in widths:                           # all figures equally wide, so a running score does not jitter
        for c in "0123456789":
            widths[c] = max(widths[d] for d in "0123456789")
    sheet = Image.new("RGBA", (sum(w + 2 * pad for w in widths.values()), line))
    rows, x = [], 0
    for c, w in widths.items():
        mask = Image.new("L", (w + 2 * pad, line))
        ImageDraw.Draw(mask).text((pad + w / 2, pad + up), c, font=face, fill=255, anchor="ms")
        wide = mask.filter(ImageFilter.MaxFilter(2 * rim + 1)).filter(ImageFilter.GaussianBlur(1))
        face_colour = vertical(mask.size, top, bottom)
        lit = ImageChops.subtract(mask, ImageChops.offset(mask, 0, max(2, size // 32)))
        face_colour = Image.composite(Image.new("RGB", mask.size, (255, 250, 255)), face_colour, lit.point(lambda v: v * 2 // 3))
        cell = Image.composite(face_colour, Image.new("RGB", mask.size, (16, 8, 28)), mask).convert("RGBA")
        cell.putalpha(wide)
        sheet.paste(cell, (x, 0))
        rows.append(f"char id={ord(c)} x={x} y=0 width={mask.width} height={line} xoffset={-pad} yoffset=0 xadvance={w} page=0 chnl=15")
        x += mask.width
    sheet.save(OUT / f"{name}.png", optimize=True)
    (OUT / f"{name}.fnt").write_text("\n".join([
        f'info face="{name}" size={size} bold=0 italic=0 charset="" unicode=1 stretchH=100 smooth=1 aa=1 padding=0,0,0,0 spacing=0,0 outline=0',
        f"common lineHeight={line} base={pad + up} scaleW={sheet.width} scaleH={line} pages=1 packed=0 alphaChnl=0 redChnl=4 greenChnl=4 blueChnl=4",
        f'page id=0 file="{name}.png"', f"chars count={len(rows)}", *rows]) + "\n", encoding="ascii", newline="\n")
    print(f"{name}: sheet {sheet.size}, line {line}, figure {widths.get('0')}")

def gem(name, colour, dim=1.0):
    """A cut gem, the shape of the inserts on the playfield."""
    k, shape = 8, [(-11, 15), (11, 15), (19, 5), (0, -19), (-19, 5)]
    facets = (([(-11, 15), (11, 15), (8, 5), (-8, 5)], 1.25), ([(-19, 5), (-11, 15), (-8, 5)], .95), ([(19, 5), (11, 15), (8, 5)], .75),
              ([(-19, 5), (-8, 5), (0, -19)], 1.05), ([(-8, 5), (8, 5), (0, -19)], .85), ([(8, 5), (19, 5), (0, -19)], .6))
    at = lambda points, grow=1: [((26 + x * grow) * k, (24 - (y + 1) * grow) * k) for x, y in points]
    im = Image.new("RGBA", (52 * k, 48 * k), (16, 8, 28, 0))
    draw = ImageDraw.Draw(im)
    draw.polygon(at(shape, 1.22), fill=(16, 8, 28, 255))
    for points, light in facets:
        draw.polygon(at(points), fill=tuple(min(255, int((c + max(0, light - 1) * 200) * min(light, 1) * dim)) for c in colour))
    im.resize((68, 63), Image.LANCZOS).save(OUT / f"gem_{name}.png", optimize=True)

OUT.mkdir(exist_ok=True)
gem("gold", (255, 180, 40)); gem("green", (60, 235, 85)); gem("blue", (60, 150, 255)); gem("off", (120, 105, 140), .45)
panel(True).save(OUT / "attract.png", optimize=True)
panel(False).save(OUT / "game.png", optimize=True)
VIOLET, AMBER, PALE = ((226, 190, 255), (150, 88, 226)), ((255, 226, 150), (240, 140, 40)), ((240, 232, 250), (186, 170, 214))
font("score", 190, "0123456789,", *VIOLET, 7)
font("score_small", 124, "0123456789,", *VIOLET, 5)
font("message", 84, TEXT, *AMBER, 5)
font("label", 50, TEXT, *PALE, 3)
font("label_small", 36, "0123456789,", *PALE, 3)

if "--mockup" in sys.argv:
    to = Path(sys.argv[sys.argv.index("--mockup") + 1])
    def write(im, name, text, x, y, align):
        chars = {}
        for l in (OUT / f"{name}.fnt").read_text().splitlines():
            if l.startswith("char "):
                v = dict(p.split("=") for p in l.split()[1:])
                chars[chr(int(v["id"]))] = {k: int(n) for k, n in v.items()}
        sheet, w = Image.open(OUT / f"{name}.png"), sum(chars[c]["xadvance"] for c in text)
        x -= {"l": 0, "m": w // 2, "r": w}[align]
        y -= sheet.height // 2
        for c in text:
            g = chars[c]
            cell = sheet.crop((g["x"], 0, g["x"] + g["width"], g["height"]))
            im.paste(cell, (x + g["xoffset"], y), cell)
            x += g["xadvance"]
    a, b, c = (Image.open(OUT / f"{n}.png").convert("RGB") for n in ("attract", "game", "game"))
    write(a, "message", "PRESS START", 640, 515, "m")
    for im, score, name, players in ((b, "1,234,560", "score", 1), (c, "1,234,567,890", "score_small", 4)):
        write(im, "label", "PLAYER 1", 50, 60, "l"); write(im, "label", "BALL 2", W - 50, 60, "r")
        write(im, name, score, 640, 280, "m")
        write(im, "message", "BALL SAVED", 640, 460, "m")
        for i in range(players if players > 1 else 0):
            write(im, "label", f"P{i + 1}", 272 + i * 245, 608, "m"); write(im, "label_small", "12,345,600", 272 + i * 245, 658, "m")
    sheet = Image.new("RGB", (W, H * 3 + 40))
    for i, im in enumerate((a, b, c)):
        sheet.paste(im, (0, i * (H + 20)))
    sheet.save(to / "mockup.png")
