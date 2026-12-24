# Plan: from virtual table to real machine

Violet Core is going to be a real pinball machine as well as a virtual one, with everything public, hardware included. Anyone may build it for themselves, nobody may sell it.
This file says what comes next, in order, and who does what. Problems with the virtual table are in [PROBLEMS.md](PROBLEMS.md).

## Needed from you

| For step | What | Status |
|---|---|---|
| 1 | The tester feedback, rough notes are fine | **needed now** |
| 2 | Where `art/playfield/wood.jpg` comes from | soon |
| 4 | The folder with your STEP files | before step 4 |
| 4 | For each file: did you draw it, did it come from the maker, or did you download it? | during step 4 |
| 4 | Part numbers, where you know them | during step 4 |
| 5 | Plywood thickness (LotKO uses 12 mm) | before the first cut |
| 5 | Which posts, screws, T-nuts and rubbers you have or prefer | while checking the parts list |
| 5 | SolidCraft: add the project folder with `--allow-path` in its MCP settings | before step 5 |
| 5 | Does stage 1 go in the LotKO cabinet, on its boards and power supply? | before wiring |

## Decided

- Three stages: **1** prove the shots, **2** inserts, lights and rules, **3** art and sculpts.
- Stage 1 parts only have to be good enough to test the geometry: printed guides, printed ramps, plywood playfield, no inserts.
- Once a guide is proven it becomes stainless steel, cut and possibly bent by SendCutSend.
- The cabinet is open, but the machine stays within Stern Spike 2 size. [LotKO](https://github.com/tstone/lotko-homebrew)'s
  playfield, 514.1 x 1143 mm (45 in), is the limit.
- Work areas: printers 300 x 300 x 250 mm and 330 x 330 x 325 mm, router 48 x 48 in.
- Router bits: 3 mm, 1/8 in and 1/4 in flat, 1/8 in and 1/4 in ball. So no slot in the playfield is narrower than 3 mm, and inside
  corners are round. Smaller holes get a mark, and are drilled by hand.

## Order of work

### 1. Problems found by players

Write them into `PROBLEMS.md`, fix them, and make a release. That gives a good last version before files start moving.

### 2. License

Chosen: free for personal use, not for sale. Violet Core, virtual and real, is CC BY-NC-SA 4.0, and the tools are MIT.
[LICENSE.md](LICENSE.md) says what covers what, and lists the files that are not ours.

The parts repo is meant for everybody's machines, so the suggestion there is CERN-OHL-P 2.0, which does allow commercial use.

Still open:

- the Pixabay effects are loose files in this repo, and their license does not allow passing sounds on by themselves. Decide:
  keep them only inside the released table, or replace them
- the callouts come from ElevenLabs' free plan: no commercial use, and its help says to put "elevenlabs.io" in the title of what is
  published. A paid plan later does not change callouts that already exist, so make them again on one if Violet Core is ever sold
- `sounds/cave.flac`: check whether ValhallaShimmer's license allows sharing it, or record another echo
- `art/playfield/wood.jpg`: where is it from?

### 3. Virtual and physical (done)

| Folder | What goes in it |
|---|---|
| `virtual/` | `table`, `backglass`, `dmd`, `web`, `scripts`, and the git-ignored `table.ini` |
| `physical/` | `playfield`, `guides`, `ramps`, `mechs`, and `parts.toml`, the list that links table parts to real hardware. They come in step 5 |
| top level | what both use: `art`, `sounds`, `music`, `docs`, `RULES.md`, and the project files |

STL files will go with releases, not in git: they can be made again, and the repo is already big.

### 4. The parts repo

A second repo with real pinball parts, for this machine, LotKO and anybody else. Name to be chosen, for example `pinball-parts`.

One folder per part:

```
flippers/bat-3in/
  part.toml       what it is
  part.step       the model
  cutout.dxf      the holes it needs in a playfield, if any
  preview.png     made by a script
```

`part.toml` holds: name, category, maker, part numbers (also of other makers), where the model came from, its license, whether it was
measured on a real part, coil and switch, where its zero point is, and how much room it needs above and below the playfield.

Rules for a cutout, so they can be placed by a script:

- drawn in mm, seen from above, up is away from the player
- 0,0 is the point that matters: the flipper shaft, the center of the scoop or VUK hole
- layers `THROUGH`, `POCKET_<depth>`, `DRILL_<size>`, and `BELOW` for the outline of what hangs under the playfield

Models downloaded or received from a maker only go in if their license allows it. Otherwise the folder has `part.toml` and
`cutout.dxf`, and says where to get the model.

A script checks every folder, and makes the previews and an index. We start with one flipper to try out the format, then do the rest.

### 5. Parts list and CAD, stage 1

| | Step | Who |
|---|---|---|
| a | Make the table fit a 45 in board. It is 45.94 in now, so about 24 mm has to go at the top. The switch of the left ramp and the edge of the ramp's turn (`Ramp013`) are in that strip, so they move down a little | Claude, you try the shots |
| b | Parts list `parts.toml`: every post, guide, target and mech in the table with its real part, and which walls only exist in the simulation | Claude drafts, you correct |
| c | Script that reads the table and the list, and makes the playfield DXF and a full-size PDF. The lower third comes from LotKO's CAD | Claude |
| d | Cutouts for mechs that have none, and a check that nothing collides, above or below | both |
| e | One guide and one ramp, to try out how they are made and fixed to the playfield | Claude draws, you print |
| f | The other 12 guides, and the ramps, split to fit the printers | Claude draws, you print |
| g | Paper print on plywood with the printed parts and mechs laid on it, as with LotKO | you |
| h | Cut the playfield and put it together | you |
| i | Small control program for the coils and switches: flippers, slings, trough, VUK, scoop, magnet | Claude writes, you wire and test |
| j | Shoot every shot, note what is off, and change the table to match | both |

Steps e and f don't have to wait for the whole playfield.

What to watch:

- **Room under the ramps.** Ramps in VPX have no thickness. With a 3 mm floor, `Ramp003`, `Ramp008`, `Ramp015`, `Ramp017` and
  `Ramp010` leave 19 to 27 mm below their lowest point, and a ball is 27 mm. Where a ball goes under them they must go up.
- **Room under the playfield.** VPX does not know about it. The upper flipper is 78 mm from the right edge, beside the shooter
  lane, and the hoist's VUK is close to the captive ball.
- **Mechs nobody sells:** the kicking target, the tipping ore cart, the Mana Well's magnet. In stage 1 the cart is a fixed block.
- **Flippers:** LotKO's are 75.9 mm and go up 25°. The table's are 70 mm and go up 20°, and may be measured differently. This
  changes every shot, so it comes first in step b.

### 6. Later

**Stage 2:** inserts, lights, and the rules on the real machine. Then guides and ramps in real materials: flat DXF files with bends
for SendCutSend, printed or CNC cut forms to bend around, and a way to make the clear ramps. LotKO's `WHITEWOOD.md` has lessons
about inserts to read first.

**Stage 3:** printed playfield art, plastics, and the sculpts: crystal spires, mine shed, ore cart, apron.
