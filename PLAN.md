# Plan: from virtual table to real machine

Violet Core is going to be a real pinball machine as well as a virtual one, with everything public, hardware included. Anyone may build it for themselves, nobody may sell it.
This file says what comes next, in order, and who does what. Problems with the virtual table are in [PROBLEMS.md](PROBLEMS.md).

## Needed from you

What to measure and decide for the playfield is in [physical/QUESTIONS.md](physical/QUESTIONS.md). The rest:

| For step | What | Status |
|---|---|---|
| 1 | The tester feedback, rough notes are fine | **needed now** |
| 2 | Where `art/playfield/wood.jpg` comes from | soon |
| 4 | The folder with your STEP files | done, `pinball-hardware` |
| 4 | For each file: did you draw it, did it come from the maker, or did you download it? | before that repo goes public |
| 4 | The sizes and part numbers still open in its `to_confirm/README.md` | before the first cut |
| 5 | Real thickness of the plywood sheet. The drawing says 12 mm, cheap sheets are often 11.9 (15/32 in) | before the first cut |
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

### 4. The parts repo (started)

A second repo with real pinball parts, for this machine, LotKO and anybody else. It exists as `pinball-hardware`, next to this repo and
not public yet. Each part has a folder with `info.txt`, the STEP file, a cutout DXF in mm and a preview. What follows was the idea
before it existed: where they differ, `pinball-hardware` is right.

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
| a | Fit on a 45 in board. Done: everything the ball touches fits, with the flippers 8 mm nearer the player than LotKO's. The top of the left ramp ends 2 mm from the edge, so check that against the back panel | Claude |
| b | Parts list `physical/parts.toml`: every post, guide, target and mech in the table with its real part, and which walls only exist in the simulation. **Draft is there, needs your corrections**. What to buy, and the status of each part, is in `physical/BOM.md` | Claude drafts, you correct |
| c | Script that reads the table and the list, and makes the playfield DXF and a full-size PDF. **First draft is there**, also in 3D with the real parts, see [physical/README.md](physical/README.md). Board edge and auto launch holes come from LotKO's CAD | Claude |
| d | Cutouts for mechs that have none, and a check that nothing collides, above or below | both |
| e | One guide and one ramp, to try out how they are made and fixed to the playfield | Claude draws, you print |
| f | The other 12 guides, and the ramps, split to fit the printers | Claude draws, you print |
| g | Paper print on plywood with the printed parts and mechs laid on it, as with LotKO | you |
| h | Cut the playfield and put it together | you |
| i | Small control program for the coils and switches: flippers, slings, trough, VUK, scoop, magnet | Claude writes, you wire and test |
| j | Shoot every shot, note what is off, and change the table to match | both |

A shopping list with all parts, counts and part numbers can be made from `parts.toml` when you want to order. Studs, sleeves and machine screws are
already in the 3D assembly. Nuts and wood screws follow from the holes.

Steps e and f don't have to wait for the whole playfield.

What to watch:

- **Lower third.** Only LotKO's board edge, apron holes and auto launch holes are used. Its slings and lanes are in other places than
  ours, so those come from the table. The shooter lane is a carved groove as on Stern's boards, not LotKO's flat inset, which is for a
  metal strip. Two of the auto launch's four screws are below the groove. They are short wood screws from below, so nothing cuts into the edge that
  the ball rolls on. The lane is 3 mm further right than in the table, so the ramp of the plunged ball has to follow.
- **Trough.** Decided: the Williams type (`A-19963-1`, 6 balls), as FAST has an opto board for it. It is as far from the shooter lane as
  on a Stern board with this trough, and its drain opening is where the table's drain is. The opening for the ball exit is
  a plain rectangle, 58.5 x 41.5 mm, after a first test print on a real trough. `WPC-trough` is the model that matches the real one. Still
  try the second test print before cutting.
- **Inserts** come in stage 2, but their places are kept free now, with room for a light board below each. The strategy is in
  [the playfield skill](.claude/skills/pinball-playfield/inserts.md). `make.py` turns the mechs away from them. The gems, 2X to 4X and
  Shoot Again are clear, and so are all others now that `GemRightLane` and `ShotRightLane` moved 14 and 8 mm. They will be printed in PCTG.
- **Switches that a ball can't miss.** A wire reaches about 10.7 mm to both sides, and in the center orbit a ball could pass 17 mm beside it.
  The switches of both orbits and the right lane are now where their lane is narrower. The one of the right lane
  is beside the right crystal, 10 cm further up than in the table, as the lane next to the ore cart is 56 mm wide. A weak shot that rolls back before
  it doesn't count on the real machine. `make.py` checks the room.
- **Spinners.** Jersey Jack's opto spinners (`18-7002-0X`, two on hand). The left one is 9 mm lower than in the table and the center one 7 mm
  further up, see [PROBLEMS.md](PROBLEMS.md). The left return ramp hangs over the optos of the left one: the ramp has to pass 3 mm further to
  the left there. Decide that with the design of the ramp.
- **Lanes.** The posts are LotKO's, with three holes for the ones that guard the outlanes. The lane guides are our own, as the
  standard plastic one is too long to leave room for the post above the inlane: metal between two printed spacers, with a plastic on top
  (`physical/parts/lane-guides`, `spacers` and `plastics`). The same guide serves both sides, flipped over. Stage 1 prints all of it, later the metal comes from SendCutSend. The lamps between
  the studs come in stage 2. The end of the left return ramp hangs over the top 16 mm of the left guide, where a stud and its nut reach 37 mm:
  the real ramp has to end about 4.5 mm further right there, or higher.
- **Flippers** hang on 5 mm printed spacers, so that their bearings are flush with the thin plywood (`physical/parts/spacers/flipper-spacer`, one
  per flipper). They need wood screws of #6 x 5/8 in. Not needed any more, or thinner, when the final board is thicker.
- **Slings** are held by twist screws from above, two of the three heads in front of the rubber. Their
  recess is 1.3 mm deep: the thickness of the head (1 mm, measure it) and 0.3 mm.
- **The left orbit gets very narrow** behind the spire: 28.5 mm for a ball of 27 mm. Fine in the table, too tight for printed guides.
- **Clear ramp.** No switch: it ends in the right inlane, which has one. The ball drops about 28 mm there, close to the wire of that switch.
  Check with the first printed ramp that it doesn't bounce over the wire or bend it. If the rules ever need this ramp, use optos beside it, low
  enough to clear the plunger lane.
- **Diverter in the clear ramp: first version, on trial in the virtual table.** A target in the face of the rebound block swings a flag in the ramp for 15 s, and the ball goes to the left flipper instead.
  To revise after playing it: down, the flag is a straight board across the bend of the ramp, which no real game would do. It should follow the curve of the right wall from where the bend begins, so the ramp
  looks and rolls the same as without it. For the real one: a coil that swings strongly and holds weakly for 15 s, and room for it below the shaft (a star post is about 19 mm away, the plunger lane is next to it).
- **Plunger lane.** The ball is on a ramp there, so no switch in the board. A roll-under switch (`515-6556-03`) goes over the
  track, inside the timber gantry, and does what `SwServed` does in the table. Its model was made from a real one. Its two screws are 26.4 mm
  beside the middle of the lane, right where the left posts of the gantry are, so it sits on a shelf between them, 52 mm above the board.
  Then the wire ends 2 mm below the middle of the ball. The switch is 25 mm tall above the shelf, so the gantry is 17 mm taller
  now, in the virtual table too, with its spotlight. The ramp has to start at the end of the carved groove, 162 mm later than now, and gets
  steeper: about 4.2° instead of 2.7°.
- **The Mana Well's magnet and the four targets around it.** Solved with 1 in targets that have their bracket behind them. They are 6.5 mm
  further back than in the table, for enough wood between their slots and to the coil. The table has to follow, see
  [PROBLEMS.md](PROBLEMS.md). The part is in `physical/parts`, from measurements.
- **The waiting ball** in the plunger lane needs no switch of its own. The auto launch has one: its wire comes up through the plunger slot,
  right under the ball. The groove is deeper than LotKO's lane, so the wire may need a bend.
- **Two kinds of auto launch.** Some have two mounting tabs on the side, with other holes. The board is for the kind without, as on LotKO.
- **D-I-G.** A real bank (`PBL-100-0078-00`) is wider than the table's, so on the drawing it is 8 mm more to the middle and 4 mm further
  up, clear of the posts around it. Its inserts are about 50 mm more to the middle, just past its bracket, and `GemLeftOrbit` is beside
  its arrow. The table still has to follow, see [PROBLEMS.md](PROBLEMS.md).
- **Posts.** All clear of each other now. 07 went 4 mm to the left and 15 went 2 mm down. Below the Mana Well, one star post with a rubber
  ring replaces two posts with a band around them. The virtual table has the same.
- **Skills.** What we learn goes into a skill for Claude Code, so it isn't lost. The playfield has one. Printed ramps get their own, once
  the first ramp (step e) has been printed and shot at.
- **Reference drawings** in `pinball-hardware` have no known license. Use them to measure and compare. What gets cut and published here
  comes from LotKO's CAD or is drawn new.
- **Room under the ramps.** Ramps in VPX have no thickness. With a 3 mm floor, `Ramp003`, `Ramp008`, `Ramp015`, `Ramp017` and
  `Ramp010` leave 19 to 27 mm below their lowest point, and a ball is 27 mm. Where a ball goes under them they must go up.
- **Room under the playfield.** VPX does not know about it, `make.py` checks it. The three flippers, the scoop, the slings and the
  trough fit beside each other, and so do the kicking target and the mine head shaft, without the coil of the scoop. A mech for the ore cart is
  not in that check. One complaint stays: the thick front of the mine's subway is below the insert in front of it (`ShotHoist`), but 25 mm below the board,
  and a light needs about 3.
- **Not on the drawing yet:** screw holes for the side rails (first compare the model with a real rail), and how the guides and ramps are fixed.
- **Mechs nobody sells:** the kicking target, the mine head shaft and the tipping ore cart. The first two have a first version in `physical/parts/mechs`, each as an assembly
  of its own. In stage 1 plain stand-up targets stand in for the kicking target and, with a printed block, for each wheel of the cart. The kicking target has to feel a hit and
  throw the ball back at once, 6° toward the right flipper, somewhat like a slingshot.
- **Flippers:** the length is right: 81.1 mm in the table and 80.4 mm for the real bat `515-5133-06-06`, both end to end with the rubber.
  In the assembly the two tips are 50.6 mm apart at rest, 1.6 more than in the table. The upper flipper rests 1.7 mm from the rubber behind it.
  LotKO's go up to 25° and the table's to 20°. That changes every shot, so it comes first in step b.

### 6. Later

**Stage 2:** inserts, lights, and the rules on the real machine. Then guides and ramps in real materials: flat DXF files with bends
for SendCutSend, printed or CNC cut forms to bend around, and a way to make the clear ramps. LotKO's `WHITEWOOD.md` has lessons
about inserts to read first.

**Stage 3:** printed playfield art, plastics, and the sculpts: crystal spires, mine shed, ore cart, apron.
