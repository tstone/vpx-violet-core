# /// script
# requires-python = "==3.12.*"
# dependencies = ["build123d==0.15.0", "ezdxf==1.4.5", "shapely==2.1.2", "reportlab==4.4.4"]
# ///
"""Puts the parts of a mech together, as a SolidCraft file of its own and a STEP file. make.py and model.py do this by themselves when a
part has changed.

  uv run physical/playfield/mechs.py [MECH...] [--hardware PATH] [--check]

A mech is a folder in physical/parts/mechs with an assembly.toml, which says what is in it. Its parts are drawn right where they sit in the mech, each
in its own .sc file: change them there. The assembly is made again from them, so don't change that one.

--check also lists the parts that run into each other, at rest and in the other positions that assembly.toml names.
"""
import argparse
import json
import math
import os
import shutil
import subprocess
import sys
import tomllib
import zipfile
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
PARTS = HERE.parent / "parts"
HARDWARE = ROOT.parent / "pinball-hardware"  # the repo with the real parts, and with the skills that ramp.py and guide.py are in
DRAWN = 12.0  # every model of a part below the board, here and in pinball-hardware, is drawn for a board this thick. For another one it moves up or down


def skill(name):
    """The scripts of a skill in pinball-hardware can be imported after this, and work on this project."""
    folder = HARDWARE / ".claude/skills" / name
    if not folder.is_dir():
        sys.exit(f"{folder} not found: get the newest version of the pinball-hardware repo")
    os.environ["PINBALL_PROJECT"] = str(ROOT)
    sys.path.insert(0, str(folder))


def thickness():
    """Of the board, from parts.toml: the only place where it is written down."""
    return tomllib.loads((HERE.parent / "parts.toml").read_text(encoding="utf-8"))["board"]["thickness"]


def following():
    """The parts whose own shape depends on the thickness of the board: [(file, parameter, what it has to be)]"""
    board = tomllib.loads((HERE.parent / "parts.toml").read_text(encoding="utf-8"))["board"]
    return [("mechs/crystal-lock/lock-guide.sc", "board", board["thickness"]), ("mechs/crystal-lock/lock-crossbar.sc", "board", board["thickness"]), ("mechs/lock-pins/pin-holder.sc", "board", board["thickness"]),
            ("boards/backboard/backboard.sc", "Thick", board["thickness"]), ("spacers/flipper-spacer/flipper-spacer.sc", "thickness", board["bearing"] - board["thickness"])]


def parameter(sc, name):
    """A parameter of a .sc file, in mm. None if it has no such one."""
    with zipfile.ZipFile(sc) as z:
        found = [p["expr"] for p in json.loads(z.read("document.json"))["params"] if p["name"] == name]
    return float(found[0].removesuffix("mm")) if found else None


def not_following():
    return [(f, name, want) for f, name, want in following() if abs(parameter(PARTS / f, name) - want) > 1e-6]


def follow():
    """Sets that one parameter in each of those files. Nothing else in them changes."""
    for f, name, want in not_following():
        cli(write([("parameters.change", {"name": name, "expression": f"{want:g} mm"})], "follow"), "--in", PARTS / f, "--save", PARTS / f)
        print(f"{f}: {name} is {want:g} mm now, for a board of {thickness():g} mm")


def cli(*args):
    done = subprocess.run([shutil.which("solidcraft-cli") or sys.exit("solidcraft-cli not found: install SolidCraft"), "run", *map(str, args)],
                          capture_output=True, text=True, encoding="utf-8")
    if done.returncode:
        sys.exit(f"solidcraft-cli: {done.stderr[-1500:]}")
    if done.stderr.strip():
        print(done.stderr.strip()[-1500:])
    return json.loads(done.stdout)


def write(steps, name):
    script = ROOT / ".work/playfield" / f"{name}.json"
    script.parent.mkdir(parents=True, exist_ok=True)
    script.write_text(json.dumps({"commands": [{"command": c, "params": p} for c, p in steps]}), encoding="utf-8")
    return script


class Mech:
    def __init__(self, part, hardware):
        self.part, self.folder = part, PARTS / part
        self.spec = tomllib.loads((self.folder / "assembly.toml").read_text(encoding="utf-8"))
        self.sc, self.step = (self.folder / f"{self.folder.name}{e}" for e in (".sc", ".step"))
        self.files = [self.folder / p["file"] if "file" in p else hardware / p["part"] / f"{Path(p['part']).name}.step" for p in self.spec["part"]]

    def old(self):
        """Whether a part is newer than the assembly."""
        return not (self.sc.exists() and self.step.exists()) or parameter(self.sc, "board") != thickness() or min(self.sc.stat().st_mtime, self.step.stat().st_mtime) < max(
            f.stat().st_mtime for f in [*self.files, self.folder / "assembly.toml"])

    def steps(self):
        out, up = [("parameters.add", {"name": "board", "expression": f"{thickness():g} mm", "comment": "thickness of the board that it was put together for"})], DRAWN - thickness()
        for p, file in zip(self.spec["part"], self.files):
            t, (x, y, z) = math.radians(p.get("turn", 0)), p.get("at", (0, 0, 0))
            matrix = p.get("matrix") or [math.cos(t), -math.sin(t), 0, x, math.sin(t), math.cos(t), 0, y, 0, 0, 1, z]
            if p.get("below"):  # touches the under side of the board
                matrix = [*matrix[:11], matrix[11] + up]
            out.append(("component.insert_design", {"path": str(file), "name": p["name"], "matrix": matrix}) if file.suffix == ".sc" else
                       ("file.insert_step", {"path": str(file), "name": p["name"], "flatten": True, "matrix": matrix, "link": True}))
        return out + [("occurrence.ground", {"occurrence": f"{self.spec['part'][0]['name']}:1", "grounded": True})]

    def build(self):
        made = cli(write(self.steps(), self.folder.name), "--save", self.sc, "--out", self.step, "--param-check", "strict")
        print(f"{self.part}: {len(self.files)} parts, {made['body_count']} bodies")

    def check(self):
        """What runs into what: {position: [(one, other, mm3, where)]}"""
        out = {}
        for pose in [{"name": "at rest", "moves": []}, *self.spec.get("pose", [])]:
            steps = self.steps()[:-1] + [("occurrence.move", {"occurrence": f"{m['part']}:1", **{k: v for k, v in m.items() if k != "part"}}) for m in pose["moves"]]
            found = cli(write(steps + [("inspect.interference", {"budget_s": 60})], f"{self.folder.name}-check"), "--results")[-1]
            found = found.get("result", found)
            if found["unchecked"]:
                print(f"{len(found['unchecked'])} pairs not checked")
            meant = [set(m[:2]) for m in self.spec.get("touch", [])]
            name = lambda p: p["path"][0].split(":")[0]
            out[pose["name"]] = [(name(p["a_part"]), name(p["b_part"]), p["volume_mm3"], p["center"]) for p in found["interferences"]
                                 if p["volume_mm3"] > .5 and {name(p["a_part"]), name(p["b_part"])} not in meant]
        return out


def fresh(part, hardware):
    """The mech with this name, put together again if a part has changed. None for a part that is not a mech of ours."""
    if not (PARTS / part / "assembly.toml").exists():
        return None
    mech = Mech(part, hardware)
    if mech.old():
        mech.build()
    return mech


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("mech", nargs="*", help="names of folders in physical/parts/mechs. All of them if none is given")
    ap.add_argument("--hardware", type=Path, default=HARDWARE, help="the pinball-hardware repo")
    ap.add_argument("--check", action="store_true", help="also look for parts that run into each other")
    a = ap.parse_args()
    for name in a.mech or sorted(f.parent.name for f in PARTS.glob("mechs/*/assembly.toml")):
        mech = Mech(f"mechs/{name}", a.hardware.resolve())
        mech.build()
        for pose, hits in (mech.check() if a.check else {}).items():
            print(f"  {pose}: " + ("nothing runs into anything" if not hits else ""))
            for one, other, size, (x, y, z) in hits:
                print(f"    {one} / {other}: {size:.1f} mm3, at {x:.0f}, {y:.0f}, {z:.0f}")


if __name__ == "__main__":
    main()
