# /// script
# requires-python = "==3.12.*"
# dependencies = ["build123d==0.15.0", "ezdxf==1.4.5", "shapely==2.1.2", "reportlab==4.4.4", "numpy", "scipy"]
# ///
"""Makes the playfield in 3D, as SolidCraft files: playfield.sc, the board with all its cuts, and assembly.sc, the board with the real
parts on it, in the groups that parts.toml names. Makes the drawing again first, see make.py. Don't change either file by hand: the next run makes both again.

  uv run physical/playfield/model.py [--hardware PATH] [--up]

It needs SolidCraft, for its solidcraft-cli. The top of the board is at Z 0, X and Y are those of the drawing.

assembly.sc links the models in pinball-hardware, but SolidCraft also keeps a copy of a linked model in the file. Most of those models
are not ours to share, so assembly.sc is in .gitignore: don't publish it. At the end it lists the parts that run into the board or
into each other.

--up makes the assembly with the flippers up, to see what they run into. It goes in .work, and assembly.sc stays as it is.
"""
import io
import math
from collections import defaultdict
from pathlib import Path

import ezdxf
from build123d import Plane, export_step, import_step, mirror
from ezdxf import units

import make
from mechs import DRAWN, cli, write

# sketch: (layer in the drawing, only circles or only the rest, from Z, depth, cut from below)
CUTS = {
    "Openings": ("THROUGH", False, 0, None, False),
    "Holes": ("THROUGH", True, 0, None, False),
    "Screw heads": ("CBORE_1.65", None, 0, 1.65, False),
    "Screw heads where the ball rolls": ("CBORE_1.3", None, 0, 1.3, False),
    "Coil pocket": ("POCKET_BELOW_7.5", None, 0, 7.5, True),
}
# sketches that are only to look at: (layer, from below)
MARKS = {"Screws from below": ("SCREWS_BELOW", True), "Screws from the top": ("SCREWS_TOP", False),
         "Edge of the shooter lane": ("CARVE_SHOOTER_LANE", False),
         "Inserts for stage 2": ("MARK_INSERTS", False), "Light boards for stage 2": ("MARK_LIGHTS", True), "Ball guides": ("MARK_GUIDES", False)}


def sketch(space, name, layer, z, round_=None):
    """The steps that make a sketch of one layer of the drawing. None when there is nothing on it."""
    doc = ezdxf.new(units=units.MM)
    for e in space:
        if e.dxf.layer == layer and (round_ is None or round_ == (e.dxftype() == "CIRCLE")):
            e = e.copy()
            e.dxf.layer = "0"
            doc.modelspace().add_foreign_entity(e)
    if not len(doc.modelspace()):
        return None
    text = io.StringIO()
    doc.write(text)
    return [("sketch.create", {"plane": "XY", "offset": z, "name": name}),
            ("sketch.insert_dxf", {"text": text.getvalue(), "tolerance": .02, "fixed": True}),
            ("sketch.finish", {})]


def board(space, thickness, lane):
    steps = [("parameters.add", {"name": "thickness", "expression": f"{thickness} mm", "comment": "of the board"})]
    steps += sketch(space, "Board edge", "BOARD", 0)
    steps.append(("solid.extrude", {"sketch": "Board edge", "distance": "thickness", "direction": "negative", "operation": "new",
                                    "name": "Board", "body_name": "Playfield"}))
    # the groove goes on past the front edge, so the cut is clean there. The rounding goes first, before holes cut into its edges
    front = min(v.y for e in space if e.dxf.layer == "CARVE_SHOOTER_LANE" for v in e.vertices_in_wcs())
    # and the cone ends just before its point, as the rounding can't be made there
    half, length, past, tip = lane["width"] / 2, lane["length"], 10, .05
    steps.append(("solid.cone", {"base": [lane["middle"], front - past, 0], "axis": [0, 1, 0], "radius": half * (length + past) / length,
                                 "height": length * (1 - tip / half) + past, "top_radius": tip, "operation": "cut", "targets": ["Playfield"], "name": "Shooter lane"}))
    edge = lambda side, part: [lane["middle"] + side * half * (1 - part), front + length * part, 0]
    steps.append(("solid.fillet", {"edges": [edge(-1, .3), edge(1, .3)], "radius": lane["rounding"], "name": "Shooter lane edges"}))
    for name, (layer, round_, z, depth, below) in CUTS.items():
        if made := sketch(space, name, layer, "-thickness" if below else z, round_):
            steps += made
            steps.append(("solid.extrude", {"sketch": name, "operation": "cut", "targets": ["Playfield"], "name": f"Cut {name.lower()}",
                                            "direction": "positive" if below else "negative", "distance": depth or "thickness"}))
    for name, (layer, below) in MARKS.items():
        steps += sketch(space, name, layer, "-thickness" if below else 0) or []
    return steps + [("appearance.assign", {"bodies": ["Playfield"], "color": "#d8b98a"})]


def assembly(items, hardware, fasteners, rubbers, thickness, spec):
    """The steps that put everything together. Each group of parts.toml is a component of its own, with its parts and all that holds them."""
    hw, group = make.Hardware(hardware), make.groups(items, spec)
    order = [g["name"] for g in spec["group"]]
    # (group, component, its file, the design of our own mech or None, matrix, whether the model stays linked)
    todo = [(order[0], "Playfield", make.HERE / "playfield.sc", False, None, True)]
    for i in [i for i in items if i.part]:
        step, design = hw.file(i.part, ".step"), None
        if i.mirror:
            flat = make.ROOT / ".work/playfield" / f"{step.stem}-mirrored.step"
            if not flat.exists() or flat.stat().st_mtime < step.stat().st_mtime:
                export_step(mirror(import_step(str(step)), about=Plane.YZ), str(flat))
            step = flat
        # a mirrored part comes from a mirrored model, so here it is only turned and moved
        o, x = (i.at.transform(p) for p in ((0, 0, 0), (1, 0, 0)))
        c, s = (x.x - o.x) * (-1 if i.mirror else 1), (x.y - o.y) * (-1 if i.mirror else 1)
        size = math.hypot(c, s)
        c, s = c / size, s / size
        matrix = [c, -s, 0, o.x, s, c, 0, o.y, 0, 0, 1, i.lift - (i.under["height"] if i.under else 0)]
        if i.turned_over:  # around its long side, and back up against the board
            matrix = [-c, -s, 0, o.x, -s, c, 0, o.y, 0, 0, -1, -thickness - DRAWN - i.turned_over]
        own = hw.made.get(i.part)  # one of our own mechs: its file, with its parts as they are
        todo.append((group[i.name], f"{i.kind} {step.stem}", own.sc if own else step, bool(own), matrix, not i.mirror))
    count = defaultdict(int)
    for name, part, x, y, z, turn, flip, owner in fasteners:
        step = hw.file(part, ".step")
        count[f"{name} {step.stem}"] += 1
        c, s, f = math.cos(turn), math.sin(turn), -1 if flip else 1
        todo.append((group.get(owner, order[0]), f"{name} {step.stem}", step, False, [c, -s * f, 0, x, s, c * f, 0, y, 0, 0, f, z], True))
    todo += [(name, f"Rubbers {name.lower()}", file, False, None, True) for name, file in rubbers.items()]

    steps, made, folders = [], defaultdict(int), []
    for g in order:
        steps.append(("component.create", {"name": g, "parent": 0, "activate": True, "grounded": g == order[0]}))
        inside, features = [], []
        for _, name, file, structure, matrix, link in [t for t in todo if t[0] == g]:
            made[name] += 1
            at = {"matrix": matrix} if matrix else {}
            if made[name] > 1:  # the same component again, also when the first one is in another group
                steps += [("occurrence.copy", {"component": name, "parent": g}), ("occurrence.move", {"occurrence": f"{name}:{made[name]}", "to_matrix": matrix})]
            elif file.suffix == ".sc":
                steps.append(("component.insert_design", {"path": str(file), "name": name, **at, **({"structure": True} if structure else {})}))
            else:
                steps.append(("file.insert_step", {"path": str(file), "name": name, "flatten": True, "link": link, **at}))
                features.append(name)
            inside.append(f"{name}:{made[name]}")
        steps.append(("joint.rigid_group", {"occurrences": inside}))
        folders.append((g, features))
    steps += [("component.activate", {"component": 0}), ("joint.rigid_group", {"occurrences": [f"{g}:1" for g in order]})]
    return steps, len(todo), dict(count), folders


def collisions(design):
    """Parts that share room: (one, other, mm3). A bit in the board is a screw thread or two faces that touch."""
    script = write([("inspect.interference", {"skip_within": "occurrence", "budget_s": 80})], "check")
    found = cli(script, "--in", design, "--results")[0]
    found = found.get("result", found)
    if found["unchecked"]:
        print(f"{len(found['unchecked'])} pairs not checked")
    part = lambda p: " in ".join(p["path"][::-1])
    # mistakes in the model of the flipper mech: the hole of its bearing is closed for 4 mm (119 mm3), and the bolt of its clamp goes through the shaft (16 mm3)
    model = lambda a, b, size: "A-15205" in a + b and "Bat " in a + b and round(size) in (16, 119)
    return [(part(p["a_part"]), part(p["b_part"]), p["volume_mm3"], p["center"]) for p in found["interferences"]
            if not ("Rubbers" in part(p["a_part"]) + part(p["b_part"]) and "Post" in part(p["a_part"]) + part(p["b_part"]))  # they are pressed on
            and not model(part(p["a_part"]), part(p["b_part"]), p["volume_mm3"])
            and not ("T-nut" in part(p["a_part"]) + part(p["b_part"]) and " stud " in part(p["a_part"]) + part(p["b_part"]) and p["volume_mm3"] < 5)  # the thread
            and p["volume_mm3"] > (25 if "Playfield" in (p["a"], p["b"]) else 1)]


def main():
    a = make.options(__doc__, [("--up", "with the flippers up, in a file in .work")])
    items, space, spec = make.draw(a)
    made = cli(write(board(space, spec["board"]["thickness"], spec["shooter_lane"]), "playfield"), "--save", make.HERE / "playfield.sc", "--param-check", "strict")
    print(f"\nplayfield.sc: {made['body_count']} body, {made['total']['volume_mm3'] / 1000:.1f} cm3")
    bands, long = make.rubbers(make.Table(spec["board"]["top_wall"]), spec, make.ROOT / ".work/playfield", make.groups(items, spec))
    steps, many, count, _ = assembly(items, a.hardware.resolve(), make.hardware_on(items, space, spec, a.up), bands, spec["board"]["thickness"], spec)
    design = make.ROOT / ".work/playfield/assembly-up.sc" if a.up else make.HERE / "assembly.sc"
    made = cli(write(steps, "assembly"), "--save", design, "--param-check", "strict")
    print(f"{design.name}: {many} parts in {len(spec['group'])} groups, {made['body_count']} bodies")
    print("  hardware: " + ", ".join(f"{n} x {name}" for name, n in count.items()))
    print("  around the grooves, in mm: " + ", ".join(f"{n} {v:.0f}" for n, v in long.items()))
    print("\nRun into each other, in mm3:")
    for one, other, size, (x, y, _) in collisions(design):
        print(f"  {one} / {other}: {size:.0f}, at {x:.0f}, {y:.0f}")


if __name__ == "__main__":
    main()
