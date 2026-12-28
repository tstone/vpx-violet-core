# /// script
# requires-python = "==3.12.*"
# dependencies = ["build123d==0.15.0", "ezdxf==1.4.5", "shapely==2.1.2", "reportlab==4.4.4"]
# ///
"""Counts the real parts on the playfield, and writes the numbers into BOM.md.

  uv run physical/bom.py [--hardware PATH]

Only the tables "On the playfield" and "Hardware" are counted, and only their column Need is written: the bin, status, price, shop and notes
stay as they are. A part that is new gets a row at the end of the table, and one that is gone from the drawing gets a 0, so nothing that is ordered disappears.
Then it says what is on hand but not in the bin, and which rows contradict themselves.
"""
import re
import sys
import tomllib
from collections import Counter
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE / "playfield"))
import make  # noqa: E402

BOM = HERE / "BOM.md"
STATUS = ["needed", "in cart", "ordered", "on hand", "in bin"]
NUT_10_32 = {"posts/530-5005-00", "posts/530-5332-01", "posts/515-1935-00"}  # held by a nut and washer below the board
FLIPPER = "mechs/A-15205"


def count(items, space, spec):
    """How many of each part: ({part: n} on the playfield, {part: n} hardware)."""
    mechs, small = Counter(i.part for i in items if i.part), Counter()
    fasteners = make.hardware_on(items, space, spec)
    for name, part, *_ in fasteners:
        (mechs if part.startswith(("plastics/", "spacers/", "flippers/")) else small)[part] += 1
    for part in [p for p in mechs if (HERE / "parts" / p / "assembly.toml").exists()]:  # a mech of our own: what is in it
        inside, n = tomllib.loads((HERE / "parts" / part / "assembly.toml").read_text(encoding="utf-8")), mechs.pop(part)
        for p in inside["part"] if inside.get("count", True) else []:
            mechs[p.get("real") or p.get("part") or "mechs/" + Path(p["file"]).stem] += n
    for part in [p for p in mechs if "6-32x" in p or "m3x" in p]:  # the ore cart's screws: counted below
        del mechs[part]
    mechs.update(s["part"] for s in spec.get("from_lotko", []) if s["part"] not in mechs)
    for part in [p for p in mechs if p.startswith("posts/")]:
        small[part] += mechs.pop(part)
    screws = Counter(e.dxf.layer for e in space if e.dxftype() == "CIRCLE")
    long = sum(1 for i in items if i.part.startswith(FLIPPER) for layer, _ in i.curves if layer == "SCREWS_BELOW")
    small["10-32 nut and washer"] = sum(small[p] for p in NUT_10_32)
    small["6-32 nut"] = small["bolts/237-5957-00"] + sum(n for name, n in Counter(f[0] for f in fasteners).items() if name == "Lane guide stud")
    block = 2 * sum(1 for i in items if i.part in ("blocks/rebound-block", "mechs/ore-cart"))  # two screws each, with a nut and washer
    small["6-32 x 1-3/4 in screw"], small["6-32 nut"], small["#6 washer"] = block, small["6-32 nut"] + block, block
    mine = sum(1 for i in items if i.part == "mechs/mine-shaft")  # four long bolts through entry, board and subway, and the screws that hold the layers of the prints together
    small["6-32 x 2-1/2 in screw"], small["M3 x 35 screw"], small["M3 insert"] = 4 * mine, 6 * mine, 6 * mine
    small["6-32 nut"] += 4 * mine
    lock = sum(1 for i in items if i.part == "mechs/crystal-lock")  # three screws hold its up post, two press on the pins
    small["M3 x 10 screw"], small["M3 insert"], small["plunger screw"] = 5 * lock, small["M3 insert"] + 5 * lock, lock
    tub = 2 * sum(1 for i in items if i.part == "mechs/ore-cart")
    small["M3 x 10 screw"], small["M3 insert"] = small["M3 x 10 screw"] + tub, small["M3 insert"] + tub
    drafts = [tomllib.loads((HERE / "parts" / i.part / "draft.toml").read_text(encoding="utf-8")) for i in items if i.part.startswith(("ramps/", "guides/"))]
    each = lambda key, only=lambda q: True: sum(1 for d in drafts for q in d.get(key, []) if only(q))
    ears, sunk = each("ear", lambda e: not e.get("on_post")), each("boss", lambda b: not b.get("on_post"))
    seats = each("ear", lambda e: e.get("seat"))  # their spacer stands on the foot of a guide, so the screw from below is longer
    small["6-32 x 3/4 in screw, ramp"], small["6-32 x 1 in screw, ramp"] = ears + sunk - seats, seats
    small["6-32 x 1/2 in screw"], small["6-32 x 1/2 in countersunk screw"] = ears, sunk
    small["#6 washer"] += 2 * ears + sunk
    joints, up = sum(len(d["ledge"].get("inserts", [])) for d in drafts if "ledge" in d), sum(len(d.get("from_below", [])) for d in drafts)
    small["M3 x 10 countersunk screw"], small["M3 x 20 screw"], small["M3 insert"] = joints, up, small["M3 insert"] + joints + up
    small["#6 washer"] += each("foot") + each("slot")  # on the slots of the guides
    small["M3 x 20 screw"], small["M3 insert"] = up + each("block_foot"), small["M3 insert"] + each("block_foot")
    small["M3 wide washer"] = each("block_foot") + sum(len(d.get("from_below", [])) for d in drafts if d.get("loose"))
    small["M3 washer"] = small["M3 x 20 screw"] - small["M3 wide washer"] + 3 * lock  # and below the screws of the up post
    small["#6 x 5/8 in wood screw"] = long
    for part in [p for p in small if p.startswith(("bolts/m3x20", "bolts/6-32x"))]:  # only there to be seen in the assembly: counted above
        del small[part]
    small["wood screw, other mechs"] = screws["SCREWS_BELOW"] + screws["SCREWS_TOP"] - long
    short = lambda c: {k.split("/", 1)[1] if re.match(r"[a-z-]+/", k) else k: n for k, n in c.items()}
    return short(mechs), short(small)


def update(text, heading, counted):
    """Writes the counts into one table."""
    start = text.index(f"## {heading}\n")
    end = text.find("\n## ", start + 1)
    end = len(text) if end < 0 else end
    lines, seen, last = text[start:end].split("\n"), set(), 0
    for k, line in enumerate(lines):
        cells = line.split("|")
        if len(cells) < 10 or not (found := re.match(r"\s*`(.+?)`\s*$", cells[1])):
            continue
        last, part = k, found[1]
        seen.add(part)
        now = str(counted.get(part, 0))
        if cells[3].strip() != now:
            print(f"{part}: {cells[3].strip() or 'new'} -> {now}")
            cells[3] = f" {now} "
            lines[k] = "|".join(cells)
    if not last:
        sys.exit(f"no table below {heading} in {BOM.name}")
    for part in sorted(set(counted) - seen):
        print(f"{part}: new, {counted[part]}")
        last += 1
        lines.insert(last, f"| `{part}` | ? | {counted[part]} | 0 | needed | | | |")
    return text[:start] + "\n".join(lines) + text[end:]


def main():
    items, space, spec = make.draw(make.options(__doc__))
    mechs, small = count(items, space, spec)
    old = BOM.read_text(encoding="utf-8")
    print("\nBOM.md:")
    text = update(update(old, "On the playfield", mechs), "Hardware", small)
    if text != old:
        BOM.write_text(text, encoding="utf-8", newline="\n")
    check(text)


def check(text):
    """Says how far we are, what still has to go in the bin, and which rows contradict themselves."""
    tally, loose, wrong = Counter(), [], []
    for line in text.split("\n"):
        cells = [c.strip() for c in line.split("|")]
        if not re.match(r"\| `", line) or len(cells) == 4:  # 4: the table that explains the statuses
            continue
        if len(cells) != 10:
            wrong.append(f"{cells[1]}: has {len(cells) - 2} columns instead of 8")
            continue
        part, need, bin_, status, notes = cells[1].strip("`"), cells[3], cells[4], cells[5], cells[8]
        if not (need.isdigit() and bin_.isdigit()):
            wrong.append(f"{part}: Need and In bin have to be numbers")
        elif status not in STATUS:
            wrong.append(f"{part}: status '{status}' is none of: {', '.join(STATUS)}")
        elif need != "0":
            tally[status] += 1
            if status == "in bin" and int(bin_) < int(need):
                wrong.append(f"{part}: status in bin, but only {bin_} of {need} are")
            if status != "in bin" and int(bin_) >= int(need):
                wrong.append(f"{part}: all {need} are in the bin, but its status is {status}")
            if status == "on hand" and int(bin_) < int(need):
                loose.append(f"{int(need) - int(bin_)} x {part}" + (f" ({notes})" if notes else ""))
        if need == "0" and bin_ not in ("0", ""):
            wrong.append(f"{part}: {bin_} in the bin, but the drawing has none any more")
    print(f"{sum(tally.values())} lines: " + ", ".join(f"{tally[s]} {s}" for s in STATUS if tally[s]))
    if loose:
        print("On hand, not in the bin yet:", *loose, sep="\n  ")
    if wrong:
        print("Doesn't add up:", *wrong, sep="\n  ")


if __name__ == "__main__":
    main()
