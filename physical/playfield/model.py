# /// script
# requires-python = "==3.12.*"
# dependencies = ["build123d==0.15.0", "ezdxf==1.4.5", "shapely==2.1.2", "reportlab==4.4.4"]
# ///
"""Makes the playfield in 3D, as SolidCraft files: playfield.sc, the board with all its cuts, and assembly.sc, the board with the real
parts on it. Makes the drawing again first, see make.py.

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
from mechs import cli, write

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


def assembly(items, hardware, fasteners, rubbers, thickness):
    hw = make.Hardware(hardware)
    steps = [("component.insert_design", {"path": str(make.HERE / "playfield.sc"), "name": "Playfield"})]
    groups = defaultdict(list)
    for i in items:
        groups[i.part, i.mirror].append(i)
    names = ["Playfield:1"]
    for (part, mirrored), group in groups.items():
        step = hw.file(part, ".step")
        if mirrored:
            flat = make.ROOT / ".work/playfield" / f"{step.stem}-mirrored.step"
            export_step(mirror(import_step(str(step)), about=Plane.YZ), str(flat))
            step = flat
        name = group[0].name if len(group) == 1 else {"Rollover": "Rollover", "Standup": "Standup target"}.get(
            group[0].name.split()[0], group[0].name.split()[0])
        name = f"{name} {step.stem}"
        for k, i in enumerate(group):
            # a mirrored part comes from a mirrored model, so here it is only turned and moved
            o, x = (i.at.transform(p) for p in ((0, 0, 0), (1, 0, 0)))
            c, s = (x.x - o.x) * (-1 if i.mirror else 1), (x.y - o.y) * (-1 if i.mirror else 1)
            size = math.hypot(c, s)
            c, s = c / size, s / size
            matrix = [c, -s, 0, o.x, s, c, 0, o.y, 0, 0, 1, -i.under["height"] if i.under else 0]
            if i.turned_over:  # around its long side, and back up against the board
                matrix = [-c, -s, 0, o.x, -s, c, 0, o.y, 0, 0, -1, -2 * thickness - i.turned_over]
            if k == 0 and hw.made.get(part):  # one of our own mechs: its file, with its parts as they are
                steps.append(("component.insert_design", {"path": str(hw.made[part].sc), "name": name, "matrix": matrix, "structure": True}))
            elif k == 0:
                steps.append(("file.insert_step", {"path": str(step), "name": name, "flatten": True, "matrix": matrix, "link": not mirrored}))
            else:
                steps += [("occurrence.copy", {"component": name}),
                          ("occurrence.move", {"occurrence": f"{name}:{k + 1}", "to_matrix": matrix})]
            names.append(f"{name}:{k + 1}")
    count = defaultdict(int)
    for name, part, x, y, z, turn, flip in fasteners:
        step = hw.file(part, ".step")
        name = f"{name} {step.stem}"
        count[name] += 1
        c, s = math.cos(turn), math.sin(turn)
        f = -1 if flip else 1
        matrix = [c, -s * f, 0, x, s, c * f, 0, y, 0, 0, f, z]
        if count[name] == 1:
            steps.append(("file.insert_step", {"path": str(step), "name": name, "flatten": True, "matrix": matrix, "link": True}))
        else:
            steps += [("occurrence.copy", {"component": name}),
                      ("occurrence.move", {"occurrence": f"{name}:{count[name]}", "to_matrix": matrix})]
        names.append(f"{name}:{count[name]}")
    steps.append(("file.insert_step", {"path": str(rubbers), "name": "Rubbers", "flatten": True, "link": True}))
    names.append("Rubbers:1")
    return steps + [("joint.rigid_group", {"occurrences": names})], names, dict(count)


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
    bands = make.ROOT / ".work/playfield/rubbers.step"
    _, long = make.rubbers(make.Table(spec["board"]["top_wall"]), spec, bands)
    steps, names, count = assembly(items, a.hardware.resolve(), make.hardware_on(items, space, spec, a.up), bands, spec["board"]["thickness"])
    design = make.ROOT / ".work/playfield/assembly-up.sc" if a.up else make.HERE / "assembly.sc"
    made = cli(write(steps, "assembly"), "--save", design, "--param-check", "strict")
    print(f"{design.name}: {len(names)} parts, {made['body_count']} bodies")
    print("  hardware: " + ", ".join(f"{n} x {name}" for name, n in count.items()))
    print("  around the grooves, in mm: " + ", ".join(f"{n} {v:.0f}" for n, v in long.items()))
    print("\nRun into each other, in mm3:")
    for one, other, size, (x, y, _) in collisions(design):
        print(f"  {one} / {other}: {size:.0f}, at {x:.0f}, {y:.0f}")


if __name__ == "__main__":
    main()
