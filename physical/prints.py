# /// script
# requires-python = "==3.12.*"
# dependencies = ["trimesh==4.12.2", "numpy", "scipy", "networkx"]
# ///
"""Collects every part to print in one folder: dist/prints, or the folder that you name.

  uv run physical/prints.py [FOLDER]

A part belongs there when BOM.md says "we print it". Each file is turned the way it has to lie on the bed, and its name says how many you need: "lane-guide-spacer x16.stl".
The small test prints are in "tests". The folder is made anew each time, so change nothing in it: the originals are the STL files next to the parts in physical/parts.
"""
import re
import sys
from pathlib import Path

import numpy as np
import trimesh

HERE = Path(__file__).resolve().parent
UPSIDE_DOWN = {"entry-hood", "pin-holder"}  # these lie on the bed with their top
TESTS = ["mechs/WPC-trough/WPC-trough-exit-test", "mechs/WPC-trough/WPC-trough-test", "switches/rear-target-1in/rear-target-1in-test"]


def main():
    out = Path(sys.argv[1]) if len(sys.argv) > 1 else HERE.parent / "dist" / "prints"
    known = {f.stem: f for f in sorted((HERE / "parts").rglob("*.stl"))}
    todo, missing = [], []
    for line in (HERE / "BOM.md").read_text(encoding="utf-8").split("\n"):
        cells = [c.strip() for c in line.split("|")]
        if len(cells) == 7 and cells[1].startswith("`") and cells[4] == "we print it" and cells[3] != "0":
            name = cells[1].strip("`")
            (todo if name in known else missing).append((name, int(cells[3])))
    (out / "tests").mkdir(parents=True, exist_ok=True)
    for old in [*out.glob("* x*.stl"), *(out / "tests").glob("*-test.stl")]:  # only what this script made
        if old.parent != out or re.search(r" x\d+\.stl$", old.name):
            old.unlink()
    for name, n in sorted(todo):
        flat(known[name], out / f"{name} x{n}.stl", name in UPSIDE_DOWN)
    for test in TESTS:
        flat(HERE / "parts" / f"{test}.stl", out / "tests" / f"{Path(test).name}.stl", False)
    print(f"{len(todo)} parts, {sum(n for _, n in todo)} pieces, and {len(TESTS)} tests in {out}")
    if missing:
        sys.exit("No STL for: " + ", ".join(n for n, _ in missing))


def flat(source, target, over):
    """Copies a part, turned over if it has to be, with its lowest point on the bed and its middle at zero."""
    part = trimesh.load(source)
    if over:
        part.apply_transform(np.diag([1, -1, -1, 1]))
    part.merge_vertices()
    floors = [(area, normal) for area, normal in zip(part.facets_area, part.facets_normal) if normal[2] < -.99]
    if floors:  # the floor of a ball path can lean a little on the board: here it lies flat
        part.apply_transform(trimesh.geometry.align_vectors(max(floors, key=lambda f: f[0])[1], [0, 0, -1]))
    low, high = part.bounds
    part.apply_translation([-(low[0] + high[0]) / 2, -(low[1] + high[1]) / 2, -low[2]])
    contact = part.area_faces[(part.triangles_center[:, 2] < .05) & (part.face_normals[:, 2] < -.99)].sum()
    size = high - low
    if contact < 50:
        sys.exit(f"{target.name} hardly touches the bed")
    print(f"{target.name:34s} {size[0]:4.0f} x {size[1]:3.0f} x {size[2]:3.0f} mm, {contact / 100:5.1f} cm2 on the bed")
    part.export(target)


if __name__ == "__main__":
    main()
