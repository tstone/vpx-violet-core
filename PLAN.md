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
| 5 | Real thickness of the plywood sheet. The drawing says 12 mm, cheap sheets are often 11.9 (15/32 in). It goes in one place, `thickness` in `physical/parts.toml` | before the first cut |
| 5 | Which posts, screws, T-nuts and rubbers you have or prefer | while checking the parts list |
| 5 | SolidCraft: add the project folder with `--allow-path` in its MCP settings | before step 5 |

## Decided

- Three stages: **1** prove the shots, **2** inserts, lights and rules, **3** art and sculpts.
- Stage 1 parts only have to be good enough to test the geometry: printed guides, printed ramps, plywood playfield, no inserts.
- Stage 1 goes in the LotKO cabinet, on its power supply, controller and cabinet I/O board. The two playfields swap at the interchange board.
  So nothing for a cabinet of its own is on the parts list: no slide brackets, no ball shooter.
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
| b | Parts list `physical/parts.toml`: every post, guide, target and mech in the table with its real part, and which walls only exist in the simulation. **Draft is there, needs your corrections**. The master list of everything the machine needs is `physical/BOM.md` | Claude drafts, you correct |
| c | Script that reads the table and the list, and makes the playfield DXF and a full-size PDF. **First draft is there**, also in 3D with the real parts, see [physical/README.md](physical/README.md). Board edge and auto launch holes come from LotKO's CAD | Claude |
| d | Cutouts for mechs that have none, and a check that nothing collides, above or below | both |
| e | The ramps. **All drawn**, not printed yet. Print the corner ramp first, to see whether the way they are made works | Claude draws, you print |
| f | The guides and the blocks, see [what is left](#what-is-left-before-stage-1-can-be-built) | Claude draws, you print |
| g | Paper print on plywood with the printed parts and mechs laid on it, as with LotKO | you |
| h | Cut the playfield and put it together | you |
| i | Small control program for the coils and switches: flippers, slings, trough, VUK, scoop, magnet | Claude writes, you wire and test |
| j | Shoot every shot, note what is off, and change the table to match | both |

A shopping list with all parts, counts and part numbers can be made from `parts.toml` when you want to order. Studs, sleeves and machine screws are
already in the 3D assembly. Nuts and wood screws follow from the holes.

Steps e and f don't have to wait for the whole playfield.

What to watch:

- **Drain.** Two printed guides, `drain-left` and `drain-right`, lead a drained ball into the trough. In the table the walls below the apron do that. The right one goes around the end of the trough's opening, so a ball can't
  roll on to the ball exit. The two holes of LotKO's apron stay free for a later one, which goes over both guides.
- **Hangers.** Two `535-8385-00` hook the front of the board over the cabinet, as on LotKO: the plate on top of the board, hook up. LotKO's board already had their four holes. Each has two 8-32 x 1 in screws with a washer and nut below, as the hook pulls the plate up.
- **After the cuts,** the CNC draws the marks of the drawing on the board with a pen (screws, guides, mechs), as with earlier games. So no screw place needs a spot mark in the drawing.
  Most screws (`SCREWS_BELOW`) are on the under side: those need a pass of their own with the board turned over, and the drawing mirrored.
- **Lower third.** Only LotKO's board edge, hanger and apron holes, and auto launch holes are used. Its slings and lanes are in other places than
  ours, so those come from the table. The shooter lane is a carved groove as on Stern's boards, not LotKO's flat inset, which is for a
  metal strip. Two of the auto launch's four screws are below the groove. They are short wood screws from below, so nothing cuts into the edge that
  the ball rolls on. The lane is 3 mm further right than in the table, and the printed ramp follows it.
- **Trough.** Decided: the Williams type (`A-19963-1`, 6 balls), as FAST has an opto board for it. It is as far from the shooter lane as
  on a Stern board with this trough, and its drain opening is where the table's drain is. The opening for the ball exit is
  a plain rectangle, 58.5 x 41.5 mm, after a first test print on a real trough. `WPC-trough` is the model that matches the real one. Still
  try the second test print before cutting.
- **Inserts** come in stage 2, but their places are kept free now, with room for a light board below each. The strategy is in
  `inserts.md` of the skill `pinball-playfield`, in the `pinball-hardware` repo. `make.py` turns the mechs away from them. The gems, 2X to 4X and
  Shoot Again are clear, and so are all others now that `GemRightLane` and `ShotRightLane` moved 14 and 8 mm. They will be printed in PCTG.
- **Switches that a ball can't miss.** A wire reaches about 10.7 mm to both sides, and in the center orbit a ball could pass 17 mm beside it.
  The switches of both orbits and the right lane are now where their lane is narrower. The one of the right lane
  is beside the right crystal, 10 cm further up than in the table, as the lane next to the ore cart is 56 mm wide. A weak shot that rolls back before
  it doesn't count on the real machine. `make.py` checks the room.
- **Spinners.** Jersey Jack's opto spinners (`18-7002-0X`, two on hand). They stand where the table has them. The center one stands square to its lane, turned 13° from before. The left return ramp hangs over the optos of the left one: the ramp has to pass 3 mm further to
  the left there. Decide that with the design of the ramp.
- **Lanes.** The posts are LotKO's, with three holes for the ones that guard the outlanes. The lane guides are our own, as the
  standard plastic one is too long to leave room for the post above the inlane: metal between two printed spacers, with a plastic on top
  (`physical/parts/lane-guides`, `spacers` and `plastics`). The same guide serves both sides, flipped over. Stage 1 prints all of it, later the metal comes from SendCutSend. The lamps between
  the studs come in stage 2. The end of the left return ramp hangs over the top 16 mm of the left guide, where a stud and its nut reach 37 mm:
  it passes 1 mm above them.
- **Flippers** hang on 5 mm printed spacers, so that their bearings are flush with the thin plywood (`spacers/flipper-spacer` in `pinball-hardware`, one
  per flipper). They need wood screws of #6 x 5/8 in. Not needed any more, or thinner, when the final board is thicker.
- **Slings** are held by twist screws from above, two of the three heads in front of the rubber. Their
  recess is 1.3 mm deep: the thickness of the head (1 mm, measure it) and 0.3 mm.
- **The left orbit** is 32 mm wide at its narrowest, behind the spire, for a ball of 27 mm. Measured between the two printed guides.
- **Clear ramp.** No switch: it ends in the right inlane, which has one. The ball drops about 41 mm there, 44 on the left. On the real board both inlane switches are 34 mm nearer the player than in the table, and both ball paths
  end 5 mm sooner, so the ball lands about 16 mm before the wire.
  Check with the first printed ramp that it doesn't bounce over the wire or bend it. If the rules ever need this ramp, use optos beside it, low
  enough to clear the plunger lane.
- **Diverter in the clear ramp: first version, on trial in the virtual table.** A target in the face of the rebound block swings a flag in the ramp for 15 s, and the ball goes to the left flipper instead.
  To revise after playing it: down, the flag is a straight board across the bend of the ramp, which no real game would do. It should follow the curve of the right wall from where the bend begins, so the ramp
  looks and rolls the same as without it. For the real one: a coil that swings strongly and holds weakly for 15 s, and room for it below the shaft (a star post is about 19 mm away, the plunger lane is next to it).
- **Plunger lane.** The ball is on a ramp there, so no switch in the board. A roll-under switch (`515-6556-03`) goes over the
  track, inside the timber gantry, and does what `SwServed` does in the table. Its model was made from a real one. Its two screws are 26.4 mm
  beside the middle of the lane, so it sits on a post that is printed with the ramp, on its left side, 52 mm above the board and 27 mm nearer the player than in the table.
  Then the wire ends 2 mm below the middle of the ball. The switch is 25 mm tall above the shelf, so the gantry is 17 mm taller
  now, in the virtual table too, with its spotlight. The printed ramp starts at the end of the carved groove, 162 mm later than in the table, and is
  5.8° at its steepest instead of 2.7°.
- **The Mana Well's magnet and the four targets around it.** Solved with 1 in targets that have their bracket behind them. They are 6.5 mm
  further back than in the table, for enough wood between their slots and to the coil. The table has to follow, see
  [PROBLEMS.md](PROBLEMS.md). The part is in `physical/parts`, from measurements.
- **Left ramp.** The same switch, on a post of `left-ball-path`, 60 mm further along it than `SwLeftRamp` in the table: past the highest point and past where a ball flies, so it only counts a ball that will not roll back.
- **The waiting ball** in the plunger lane needs no switch of its own. The auto launch has one: its wire comes up through the plunger slot,
  right under the ball. The groove is deeper than LotKO's lane, so the wire may need a bend.
- **Two kinds of auto launch.** Some have two mounting tabs on the side, with other holes. The board is for the kind without, as on LotKO.
- **D-I-G.** A real bank (`PBL-100-0078-00`) is wider than the table's, so on the drawing it is 5 mm further up. Its targets stand 1 mm behind the line of the left
  orbit's wall. For that, posts 15 and 16 and the rubber behind it moved 8 mm to the left, here and in the table. Two twist screws hold the ends of its front row, so it sits right at once. Its inserts are about 42 mm more to the middle, just past its bracket, and `GemLeftOrbit` is beside
  its arrow. Tested in a copy of the table with the bank at this place: the left orbit is as wide as before. The table still has to follow, see [PROBLEMS.md](PROBLEMS.md).
- **Posts.** All clear of each other now. 07 went 4 mm to the left and 15 went 2 mm down. Below the Mana Well, one star post with a rubber
  ring replaces two posts with a band around them. The virtual table has the same.
- **Skills.** What we learn goes into a skill for Claude Code, so it isn't lost. The playfield has one, and so
  do the printed ramps. The one for ramps gets corrected when the first one has been printed and shot at.
- **Reference drawings** in `pinball-hardware` have no known license. Use them to measure and compare. What gets cut and published here
  comes from LotKO's CAD or is drawn new.
- **The ramps** are all drawn, in `physical/parts/ramps`. Not printed yet. Plain shapes for the test: each is a solid ramp and a ball path that goes on from it. The return of the mine is a ball path only.
  How they are made is in the skill `pinball-printed-ramps`, in the `pinball-hardware` repo. They are in the drawing, the parts list and the assembly with their screws, and nothing runs into anything.

  | | Parts | Steepest | Ball path above the board | In the virtual table |
  |---|---|---|---|---|
  | Corner, over the upper loop | `corner-ramp`, `loop-ball-path` | 16° | floor from 37.7 to 34.8 mm | has the same shape |
  | Left, along the back | `left-ramp`, `left-ball-path` | 18° | floor from 40.5 to 34 mm | the same shape, but the real one ends 15 mm further back |
  | Helix, behind the right spire | `helix-ramp`, `helix-ball-path` | 18° | 34.8 mm, so 31.75 is free below it | as high, its path keeps its old shape |
  | Clear ramp, around the Mana Well | `return-ramp`, `return-ball-path` | 15° | 41.0 mm, 15 higher, for the studs of two posts below | keeps its old shape |
  | Plunger lane | `plunge-ramp`, `plunge-top` | 6° | 21.6 mm. The second one is a floor of 5.5 mm on 5/8 in spacers | keeps its old shape |
  | Return of the mine (`Ramp017`) | `mine-ball-path-top`, `mine-ball-path` | only down, with the machine's slope | floor from 40.5 to 41.0 mm, 3 higher at the mine and 13 at the inlane | keeps its old shape |

  - **Why three keep their old shape.** Both shapes were tried in the table with 14 speeds each. The clear ramp needs a bit more speed now (20 instead of 13, a flipper gives 40 and more), the plunge as well (50 instead
    of 47). The balls land in the same places. A change in the table would also mean new clear plastics and a new diverter, for nothing that a player feels.
  - **The walls of the ball paths** are 16 mm high, a bit over the middle of the ball, and 4 mm on a side that it never touches. They are higher (20 to 34 mm) only for the first 5 to 14 cm after a ramp, where a fast ball
    flies. The ramps go down to the same heights at their exit, and have 20 to 25 mm on the climb. The printed shapes were put in a copy of the table: 216 shots at all speeds, and none left a path.
  - **They print flat.** Each ball path has one flat underside, arms included. Loose spacers fill the room down to the posts.
  - **They end in a round hole of 28 mm,** at both inlanes and at the upper flipper, so the ball drops straight down. The one at the upper flipper stands 15.7 mm from the right orbit's guide, or a ball stays on top of it.
  - **`CornerLid` and `LeftLid`** are invisible lids in the table, from when the walls of the printed ramps leaned in at the top. The printed ramps work without them.
  - **The return of the mine** needed a drop right at the start, as the way out of the mine goes a little uphill there. After that its floor is level from side to side, and almost along the way: the machine's slope does the rest. The halves meet on a ledge, with one screw through both.
    The hood of the mine is 5.5 mm higher for it. With these heights in the table, the test of the mine gave the same result. The upper half comes off before the hood does.
  - **The left ball path** ends in line with the right orbit's wall, over the mouth of the helix ramp. That leaves 17 mm beside the plate of the center spinner, which had 3. In the table it still ends 15 mm nearer the player:
    moving it there means a new cave wall and new supports. The table's cave block isn't needed on the board: guides stand in front of it everywhere. A sculpt there in stage 3 has to leave room for this path and its ear.
  - **The helix path** runs right above the wall of the right lane, and is held there by a spacer on a foot of that wall. So the room for a tipping ore cart is free. The rubber post at the left end of the right crystal's guide
    is gone, here and in the table.
  - **Guides that have to make room** when they are drawn: the ends of `ShooterGuard` and `SpireGuardR`, a corner of the ore cart block, the ends of `Ramp012` and `Ramp020` at the corner ramp, and `Ramp002` beside the plunger lane.
  - **Studs.** Every star post and narrow post has its stud `530-5012-02`, which ends 37 mm above the board. That is why the clear ramp and the return of the mine have their underside at 38 mm. Posts 01, 04, 10 and 14 carry them,
    with an arm that comes out beside the path, on the taller stud `530-5008-00` with an 8-32 nut.
  - **The clear ramp's walls** start 16 mm behind the front of its flap, in line with the front of the rebound block, so they don't stick out into the shot at the helix.
  - **The diverter is not in the printed clear ramp.** That waits until its place is final, see below.
  - **The lane at the foot of the corner ramp** (`Ramp012`, `Ramp020`) is almost level: 0.3° over 7 cm. A ball that dies right there could stay. Turn it to 1° or more when those guides get drawn.
  - **Sculpts have to make room.** The left crystal, one leg of the big trestle and a few of its timbers go through the walls of the corner ramp. In the table that is only visible, the ball doesn't feel it.
- **Room under the playfield.** VPX does not know about it, `make.py` checks it. The three flippers, the scoop, the slings and the
  trough fit beside each other, and so do the kicking target and the mine head shaft, without the coil of the scoop. A mech for the ore cart is
  not in that check. One complaint stays: the holder of the ball lock's pins is under the tip of the insert in front of it (`ShotScoop`), where the insert's lamp needs its room in stage 2.
  A light needs about 3.
- **Side rails.** They lie on the board, flush with its sides and back, 11.65 mm wide and 29.2 high, as on LotKO. No lane gets narrower by them, but `make.py` says that three parts of the table are in
  the way of the left one: `LeftLedge_High` and `LeftOrbit_Corner` get cut short when they are drawn, as the rail is the wall there. The return of the mine
  passes 2.5 mm above the rail. Five #6 screws from below hold each rail, through slots of 13 mm in the board. The places are LotKO's, whose slots were 7 mm and just long enough. Its sixth one is left out, as a screw of
  the support pin is in the way. Three slots are below a mech (auto launch and both rear slides): countersunk screws there, and the rails go on before those mechs.
- **The ore cart stays where it is.** Its left corner stands up to 10 mm inside the line of the center spinner's wall, but shots from both flippers pass to the left of it: with the full cart the spinner can be hit over 24.5 mm, without it over 25. Further to the
  right it takes room from the right lane instead: from 26 mm down to 19 when it moves 8 mm. The mech has to stay inside the table's block (`OreCartBlock`) up to 28 mm high, and make room at the back for the helix ramp.
  A stand-in of that size is in the assembly (`physical/parts/mechs/ore-cart`): a base with a tapered tub on top, behind two real stand-up targets. It leaves both shots as wide as the table does.
- **The real tub can tip the way the table's does.** It is a hopper: 60 mm wide at the bottom, 80 at the rim. The stand-in has that shape. Tipped 16°, 32° and 48° around the table's axis it stays 1.2 mm above the real
  targets, which are 2 mm taller than the table's wheels. That is little: raise it a bit in the real mech. The bottom must not get wider or longer to the front: a straight box of 80 mm went into the targets, and took half of the center
  spinner's shot from a ball that hops. Checked without the load in the tub. Its motor or coil still has no place: below the board the brackets of both targets take the front, behind them is room.
- **Rear slides, support pins and backboard.** Placed as on LotKO. The slides (18 mm wide) take the under side of the board at both edges, from 222 mm before the back edge on, and the
  pins stick out 2.7 mm on both sides, 263 mm before the back edge. No nut or screw head can go there: the left spacer of the ball path had to move for it. The backboard is 12 mm plywood without holes, 179 mm
  higher than the top of the playfield. How it is fixed to the board is still open.
- **Guides** are printed walls with slotted feet behind them, as on LotKO: see `guides.md` in the skill `pinball-playfield`.
- **Mechs nobody sells:** the kicking target, the mine head shaft, the ball lock of the center crystal and the tipping ore cart. The first three have a first version in `physical/parts/mechs`, each as an assembly
  of its own. In stage 1 plain stand-up targets stand in for the kicking target and, in front of the stand-in, for each wheel of the cart. The kicking target has to feel a hit and
  throw the ball back at once, 6° toward the right flipper, somewhat like a slingshot.
- **Flippers:** the length is right: 81.1 mm in the table and 80.4 mm for the real bat `515-5133-06-06`, both end to end with the rubber.
  In the assembly the two tips are 50.6 mm apart at rest, 1.6 more than in the table. The upper flipper rests 1.7 mm from the rubber behind it.
  LotKO's go up to 25° and the table's to 20°. That changes every shot, so it comes first in step b.

#### Where the board and the table differ

The board is drawn from the table, so what moves in the table moves on the board too. `make.py` ends with what doesn't: what is in the table but not on the board yet, and which parts of the table have
changed since we drew their real part by hand. On purpose different, until the table follows ([PROBLEMS.md](PROBLEMS.md)): the D-I-G bank and its inserts, three rollovers, the entry of the mine, how high the pins of the ball lock come, and three ramps.

Only in the table: the **diverter with its target**, on trial. The target would be a 1 in stand-up in the face of the rebound block, which needs a pocket for it then.

#### The week of 28 December 2026

1. **Parts, by Tuesday.** Count what is there, fill in the spreadsheet with the parts, order the rest. The list of what is needed is [BOM.md](physical/BOM.md). After that the parts of stage 1 are fixed. Which control boards: [BOARDS.md](physical/BOARDS.md).
2. **Prints, from Wednesday morning.** 1.64 kg of PETG and about 93 machine hours, sliced one by one for the Voron with 4 walls, 25% infill and no supports. The files are in `dist/prints`, after `uv run ../pinball-hardware/tools/playfield/prints.py`. Two printers side by side halve that to about two days each, and small guides together on one plate save changing plates.
   Of 2 kg, 0.36 kg is left for failed prints. In this order:
   1. the trough's exit test, one flipper spacer and `rebound-block`: they show whether the holes, the inserts and the settings are right
   2. `corner-ramp`, `entry-chute` and `entry-hood`: roll balls through them before more of their kind are printed
   3. the guides and the other ramps
   4. last `left-ball-path` and `plunge-top`, as a post for a roll-under switch is part of both: try the switch by hand first, see QUESTIONS.md. And `return-ramp` and `return-ball-path`, which change if the diverter stays
   5. `pin-holder`, for the ball lock, can go on any plate
3. **Board.** What is missing is under "To decide or confirm" below. None of it changes a part or a print.

**Ball lock, decided:** the board gets the two holes of Stern's `511-6770-00` now, and the mech itself comes later. Until then two loose steel pins, put in by hand from above, show whether a ball in play reaches the held one. A printed holder below the board
(`mechs/lock-pins` in `pinball-hardware`) keeps them upright. The pins stand halfway between the metal post and the right guide, 3.8 mm further right than the target behind them. For stage 2: there the flange of Stern's mech needs about 3 mm of the kicking target's room (sizes good to 10%), so cut a corner of the flange or give the kicking target another bracket.

- **Measured on a real one:** the rods are 7.125 mm thick and 28.5 mm apart. The holes are 8.5 mm. The loose pins are 9/32 in steel rod (7.14 mm).
- The virtual table has its pins 28.1 mm apart and 8 mm thick. That is close enough to stay as it is.
- With the real mech in the drawing, 1.6 mm is left beside the kicking target. The insert in front of the lock has no room for its lamp then: something for stage 2.

#### What is left before stage 1 can be built

**To draw**

1. **Guides.** All drawn, in `physical/parts/guides`, not printed yet. The outside of the mine's entry hood is the wall in place of `HoistGuideR`, so that needs no part. The hood stands 5 to 15 mm further out: no direct shot is blocked, but balls come back a bit differently there. `loop-entry` is new: the table has a block there. `UpperGuide` moved 2.4 mm in the table, to clear the hood of the mine.
   The ramps are now the wall in some places, so a few get shorter.
2. **Blocks that a ball hits:** done. The center crystal, the frame around the captive ball and the ledge at the left side are part of the printed guides now.

**To decide or confirm**

1. How the backboard is fixed.
2. The sizes of the wood screws, and which ones come with the mechs.
3. The other sizes of Stern's ball lock, once it is here: its bracket, its screws and how deep it hangs.
4. The measurements that are still open in [QUESTIONS.md](physical/QUESTIONS.md).
5. A first print of the corner ramp, with a real ball: does the lip hold, does the ball roll freely, are the inserts right?

### 6. Later

**Stage 2:** inserts, lights, and the rules on the real machine. Then guides and ramps in real materials: flat DXF files with bends
for SendCutSend, printed or CNC cut forms to bend around, and a way to make the clear ramps. LotKO's `WHITEWOOD.md` has lessons
about inserts to read first.

**Stage 3:** printed playfield art, plastics, and the sculpts: crystal spires, mine shed, ore cart, apron.
