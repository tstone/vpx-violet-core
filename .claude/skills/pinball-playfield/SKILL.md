---
name: pinball-playfield
description: How to turn a virtual pinball table into a real wooden playfield - board, cutouts, mechs, posts, shooter lane, insert places, 3D check and CNC drawing. Use for any work in physical/ on the board, parts.toml, make.py or model.py, for choosing or placing real pinball parts, for planning inserts, and before a paper print or a cut. Not for printed ramps, those have the skill pinball-printed-ramps.
---

# Real pinball playfield

The virtual table says where things are. The parts list says which real part that is. Scripts make the drawing. Nobody edits the
drawing by hand, so a change in the table is one command away from a new drawing.

- [inserts.md](inserts.md): the strategy for inserts and their lights. Read it before moving a mech or placing an insert.
- [guides.md](guides.md): the walls that a ball rolls along, printed with slotted feet, and the script that draws them.
- [lessons.md](lessons.md): mistakes that were made, and what to do instead. Read it before you start, and add to it when something
  has to be corrected.

## Stages

Do only what the stage needs, but don't block the next one.

| Stage | Goal | Playfield | Everything else |
|---|---|---|---|
| 1 | Prove that the shots work | Paper print on plywood first, then a cut board without inserts. Insert places are marked and kept free | Printed guides and ramps, real mechs, a small program for the coils |
| 2 | Play the real game | New board with inserts, lights and the rules | Guides in stainless steel, real ramps |
| 3 | Finish | Printed art | Plastics and sculpts |

Expect shots to move in stage 1. That is why inserts are not cut yet: an arrow belongs to its shot, and moves with it.
Every change found on the real board goes back into the virtual table, not into the drawing.

## Order of work

What can't move goes first. Each step only moves things from the steps after it.

1. **Board.** Outline, cabinet width, side rails, apron, shooter lane. The rails take 11.65 mm on both sides, 29.2 mm high: no screws, tabs or posts there. Slots of 13 mm along the rail for their screws, not holes: on LotKO holes were off near both ends.
   Below the board, the rear slides and the support pins take the same edges: 18 and 21 mm wide, over the last 290 mm at the back. No nuts or screw heads there. The backboard stands behind the back edge.
2. **Flippers.** Length, rest and up angle. They decide every shot.
3. **What a shot ends in or passes:** switches in the lanes, scoops, targets, drop targets, magnets, spinners, trough and drain.
4. **Inserts,** as reserved places with their light boards. See [inserts.md](inserts.md).
5. **What can turn:** flipper mechs, magnet brackets, brackets of rollovers. Turn them away from 3 and 4.
6. **Posts and guides,** with their T-nuts below.
7. **Screws, wiring, general lighting.**

### Is anything forgotten?

The scripts only know what the table has. Three questions find the rest:

1. **Follow one ball all the way around:** trough, plunger, every shot, both outlanes, drain, trough. What touches it or leads it at each spot, and is that on the board? Ask it for everything under `[not_on_playfield]` too: what does its work in reality?
   The drain had no walls for weeks, as the table's were filed under "apron".
2. **Follow the board itself:** what does it hang on at the front (hangers `535-8385-00`), in the middle (support pins) and at the back (slides), and how does it lift out?
3. **Every hole has an owner.** Holes taken over from another board are there for a part. Compare their spacing with the parts in `pinball-hardware`. The hangers' holes were called "apron holes" here until the owner asked for the hangers.

## In this repo

| | |
|---|---|
| `physical/parts.toml` | Which real part belongs to which table part. The only file to change by hand |
| `uv run physical/playfield/make.py` | Drawing (DXF and full-size PDF), and a list of what doesn't fit |
| `uv run physical/playfield/model.py` | The same, plus the board and assembly in SolidCraft, and what collides in 3D |
| `uv run physical/bom.py` | Counts the parts into `physical/BOM.md`, and says which numbers changed. That is the master list: no status, price, stock or cart in it. Those are in the owner's spreadsheet: put the changed numbers in its column Need, and update a status when they say what they ordered, have on hand or put in the bin. On hand is not in the bin |
| `uv run physical/prints.py` | Collects the STL of every part that BOM.md says we print in `dist/prints`. Run it after a printed part has changed, and say which files are new |
| `physical/QUESTIONS.md` | What has to be measured or decided by a person |
| `pinball-hardware` repo, next to this one | A folder for each real part: `info.txt`, STEP, cutout DXF. Only read it from here |

Both scripts end with their complaints. They also list what is in the table but not on the board yet, and the table parts that have changed since we drew their real part by hand: compare those, change the
part if needed, and run `make.py --seen`. Never put a new mech of the table under `[not_on_playfield]` or `[[missing]]` and leave it there without telling the owner. Zero new complaints is the test for every change. Explain the ones that stay in `PLAN.md`.

Coordinates: mm, 0,0 is the middle of the board, seen from above, up is away from the player, Z 0 is the top of the board. One VPX
unit is 0.53975 mm.

## What must match the virtual table

The table is where shots are tested, so everything the ball can feel has to be the same: flippers, targets, guides, ramps, posts. Places of
switches, brackets, light boards, and small moves of inserts may differ, as they don't change a shot. Don't move them in the table just to match.

## Posts close together

The flange of a T-nut is 15 mm wide, so two T-nuts need 15 mm between their posts. Closer than that: a T-nut for the post that the ball hits
head-on, and a plain nut for the other one. Two plain nuts are fine where a ball only touches indirectly, like the top of a slingshot or an
inlane. First see what the ball does there, then choose. Often one star post with a rubber ring can replace two thin posts with a
short band around them.

### Line up the rubber, not the holes

Posts of different widths with one rubber around them: line up the edge of the rubber, not the holes of the posts. The rubber is what you see and what the ball rolls along. A star post
holds it 9.9 mm from its middle, the slim `550-5059-XX` 8.2 mm, so on the side where they have to line up, the star post's hole goes 1.7 mm further in. Beside a side rail, leave about 6 mm between
rubber and rail: enough to put the rubber on, and far too narrow for a ball. Move the post and its band in the table too.

## Inlanes and outlanes

Almost always wanted, on both sides. Distances are from LotKO's board, holes 4.9 mm for the 10-32 stud.

- **Metal mini-posts `530-5005-00`** with a rubber ring (about 10.8 mm wide, estimated): one above the lane guide between inlane and outlane, one that
  guards the outlane.
- **The outlane post gets three holes,** 6.35 mm apart in the direction of the lane, to set the difficulty: down is easier, up is harder.
- **Its middle hole** is 27.94 mm further out than the inlane post and 36.31 mm further up. That leaves about 35 mm into the outlane, 30 and
  40 in the other two holes.
- **The lane guide ends below the inlane post:** its last screw is 15 to 17 mm below it. Standard plastic guides (`550-5037-XX`) can be too long for
  that and take the place of the post. Make our own shape then, as below.
- **The inlane post stands exactly in line with the straight part of the guide,** on Stern's reference board and on LotKO. Both sides mirror each other
  about the middle of the flippers, also when the virtual table doesn't.
- **Room for the ball (27 mm):** sideways from the inlane post to the sling's posts is 47.6 mm on Stern's board and 43.2 on LotKO, center to center. We have
  48.3 and 47.4. Between the rubbers that is 33 to 34 mm. Keep at least 32 mm along the whole inlane, also at the bend.
- **When a post is off, look at all three:** post, guide and outlane post. Moving only the inlane post takes from the inlane and opens the outlane. Move the guide part of
  the way, and the outlane post along with the inlane post, so the outlane stays as wide as it was. Then run `vc.py test inlanes` on the old and the new shape.
- A plain nut with a washer holds these posts. Three T-nuts don't fit 6.35 mm apart.

### The guide between inlane and outlane

A stack on long studs `530-5012-02`, in 6-32 T-nuts below the board. From below:

1. A printed spacer, 12.6 mm high and 9.5 mm wide.
2. **The metal,** a flat piece of 0.074 in stainless. Its middle is as high as the middle of the ball (13.5 mm), and it is the only thing that the ball touches. SendCutSend
   cuts it from a DXF. In stage 1 it is printed.
3. The same spacer again.
4. The hex of the stud, which clamps all of this down.
5. A plastic of 0.118 in acrylic, bolted on top with a nut.

Metal and spacers together are 27 mm, as high as a star post, so all plastics lie at one height. The spacers must stay inside the edge of the metal. The open space is
for the GI: lamps stand between the studs, so the metal needs holes for them. That comes in stage 2.

One drawing serves both sides: the right guide is the same stack flipped over (`mirror = true` in `parts.toml`). Metal and plastic are SolidCraft parts, see below.

## Captive ball

With a Newton ball in front: no posts or rubbers beside it, unless something really needs them. The walls or wire guides go right up to the sides
of the ball and end there, so its front is free and the shots beside it get wider. Only check that no ball fits between wall and ball.

## Hardware

The assembly also has the studs, sleeves and machine screws, to keep count of them. `[[hardware]]` in `parts.toml` says what goes with which part (`with`), in the
holes of a part (`holes`) or in the circles of a layer (`layer`). When you use a kind of post for the first time, ask what holds it and add a rule.

- Plastic posts and star posts have a bore of about 3.9 mm: a 6-32 stud `530-5012-02` goes through, its hex on top of the post. It ends only 1.5 mm below a 12 mm board: right for a T-nut, too short
  for a plain nut. Where a T-nut has no room, choose a longer stud.
- The taller stud `530-5008-00` (8-32 on top) goes in a post that carries something, like the arm of a ball path: spacer, arm, nut. It ends 45 mm above the board, `530-5012-02` at 37. **Put the stud in every post of the assembly,**
  also below a ramp or ball path: a post without one hides that there is no room.
- `530-5332-01` has its own 10-32 stud and takes the sleeve `23-6556`. Metal mini-posts `530-5005-00` need only a nut.
- **Groups:** every new part goes in one `[[group]]` of `parts.toml`. What holds it follows by itself. Never fix or round something in `assembly.sc`: the next run makes that file again. Do it in the part.
- **Thickness of the board:** only in `parts.toml`. Every model is drawn for 12 mm. What hangs on the under side is moved by the scripts: by its layer `BRACKET_SCREWS_BELOW`, or by `below = true` in `[[hardware]]` or in the `assembly.toml` of a mech. A part of our own whose shape depends on it has a parameter for it, and a line in `following()` in `mechs.py`.
- **A screw in the assembly is also a test:** it only fits when the holes of both parts are in line. So every joint gets its real screw, with its length and nut, before a part is called finished. The first time that was done, two ramps had their inserts up to 1.7 mm off.
- **Which way does the load pull?** Wood screws are for what is pushed against the board or slides along it. What gets pulled off it (hangers, anything a ball lifts) takes a machine screw through the board, with a nut.
- **A size that everything should follow is only true after a trial.** Build once with another value in a copy of the project (`physical`, `virtual/table/parts` and `meshes`, `.claude/skills`) and read the collisions. With 12.7 mm for the board, two nuts were still inside the wood.
- The screws of a mech of our own are in its `assembly.toml`, and those between a ramp and its ball path come from their drafts (`joints = true`).
- T-nuts and plain nuts are in the assembly, as they take room below the board: a 10-32 nut with its washer is 12.7 mm wide, and a socket wrench needs about 14 mm around it. `make.py` keeps 7.5 mm around every hole of a post. Each twist screw has a 6-32 nut. Exceptions are the posts that are too close together for two T-nuts, see above.

## Flippers on a thin board

Whitewoods use cheap 15/32 in plywood, thinner than a real playfield. The bearing of a WPC flipper then rises 5 mm above it. The bat rests just above the
bearing, so its rubber would start at the middle of the ball. Flush, the middle of the rubber is within about 1 mm of it.

- One printed spacer of 5 mm per flipper goes between bracket and board (`under` in `parts.toml`, drawn in `flipper-spacer.sc`). A ring around
  the bearing centers it. A right mech uses the same part flipped over: with the spacer on the board, the word
  that you can read (LEFT or RIGHT) is the kind of mech it is for. Not four loose pads: they are fiddly to print and to install.
  Its height is `bearing` minus `thickness` in `parts.toml`.
- Between the feet it needs room too. Its arms go around the T-nuts and inserts above all three flippers: check that again when one of them moves.
- The wood screws get 5 mm longer: #6 x 5/8 in, which leaves about 3 mm of wood.
- The shaft of a 3 in bat is long enough: it still goes all the way through the clamp.
- The bat is in the assembly too (`bat` in `parts.toml`), 0.8 mm above the board, at the table's angle. After moving anything near a flipper, also run `model.py --up`: that checks them in the up position.

## Flat parts from SendCutSend

- **Acrylic:** 0.063, 0.118, 0.177, 0.214, 0.375 or 0.5 in. Plastics on top of guides are 0.118 in.
- **304 stainless:** usually 0.048, 0.060 or 0.074 in (1.22, 1.52, 1.88 mm).
- **A printed stand-in has the thickness of the final part.** So everything around it keeps its height when the real one comes.
- Before bending anything, look up their rules for bends first.

## Parts from measurements

What `pinball-hardware` doesn't have goes in `physical/parts/make_parts.py`, with the measured sizes. The scripts look there first. Say in the code which
sizes are not measured. Wires of rollovers and mech switches get bent to tune them, so don't design to a tenth of a millimeter there.

## Parts we draw ourselves

A part that is a simple extrude (a guide, a plastic, a spacer) is drawn new, as its own SolidCraft file in `physical/parts`. Don't trace the outline of the
virtual table: that is a string of points, and gives corners where a real part has a smooth bend.

- One sketch named `Outline`, of straight lines and arcs that touch without a corner. The sizes are parameters with a comment, and the sketch is fully fixed (dof 0).
- Take the sizes from the table by measuring its straight edges. Then compare the outlines: about 1 mm off is fine, except where a ball fits tightly.
- See whether one part can serve both sides, flipped over.
- The `.sc` file is the original, and can be changed by hand. `drawn()` in `make_parts.py` only exports it: STEP, STL, for sheet the `-flat.dxf` with true arcs for
  SendCutSend, and the holes for the board. No script may write the `.sc` again.
- Check that the file holds no names or paths before it goes in the repo. It is a zip.

## Mechs of our own

A mech that we design or build from loose parts is a folder in `physical/parts/mechs`, with its own assembly that the main assembly links.

- `assembly.toml` lists the parts. Each is a `.sc` file drawn where it sits in the mech, or a part from `pinball-hardware`. The zero point is what matters to the ball: the front of a face, the middle of a shaft.
- `mechs.py` puts them together again when a part has changed. Never change the assembly by hand. `mechs.py NAME --check` looks for collisions, also in the moving positions that `assembly.toml` names (`[[pose]]`).
- The holes in the board come from `mechs()` in `make_parts.py`. They must follow when a hole in a part moves.
- No real part to measure, only a diagram? Scale it with something in it whose size is known, check that with a second and a third thing, and mark every size that isn't in the diagram as a guess, in the comment of the parameter.
- An assembly with other people's models in it goes in `.gitignore`.
- A ball that has to drop in a hole at the end of a lane needs a curved hood: one even arc over the hole, 75 degrees steep at the hole and 15 at its top, 44 mm high, and a hole at least 36 mm deep. That holds every ball in the simulation. A straight leaning plate is worse, and a hole of 32 mm too short.

## Rubbers

`[rubbers]` in `parts.toml` says which posts get one rubber around them. Their real grooves are at 17.3 mm above the board, about 4 mm higher than the virtual rubbers. A ring should be stretched by 10 to 16% there.

## Printed parts that a ball hits

**First ask how long it has to last, and build for that.** In stage 1 that is about 50 test games over a month, then steel or a better print takes its place. The sizes below
are what to start from for a part that is hit head-on. A part that is hit rarely or at an angle can be thinner.

A ball weighs 80 g and arrives with 3 to 5 m/s, again and again. Plastic breaks at a thin foot, in a sharp inside corner, or between two layers. Fit and ball path say nothing about that, so check strength as well.

- **Nothing sticks out from a thin foot.** Hold a hood at both sides, or back it up with a solid block down to the board. Screws go on both sides of the place that is hit, not all behind it.
- **Know how the layers run.** They come apart easily, at about half of the plastic's strength or less. Choose how it is printed first, and draw for that.
- **Spine bolts** (from LotKO's subways): a column on the outside wall, 8.4 mm wide, with a long M3 screw through all layers and a heat-set insert at the other end. Two to four around the place that is hit are enough for stage 1.
  The screw must go through the layers that are hit, down to below the floor. It doesn't have to go all the way up: 30 or 35 mm is enough for a full subway. Keep the column 4 mm away from the wall, or no soldering iron or screwdriver fits.
- **Long bolts through everything:** a part above the board and one below it can share their bolts. They clamp both prints and the board. The nut slides into a slot in the lower part, so one person can put it together from above.
- **Walls** of 3 to 4 mm, about 8 where the ball lands, a flat floor, and inside corners rounded by 4 mm or more. Feet of 10 mm with the screw's head sunk in.
- **Thicker is also stiffer,** and a stiff part gets a harder knock, so a bit thicker helps less than expected. Support helps more.
- **No flat back that faces up the table:** a ball comes to rest on it. Slope it, so the ball rolls off.
- Compare old and new with a rough calculation of the stress. For a stage 1 part of PETG up to 30 MPa within the layers and 20 between them is fine. Far less than that is overbuilt. Then print one and let a ball hit it.

## Placing a real part

1. Read its `info.txt`: the zero point, what is assumed and what was measured, what is open in `to_confirm/`.
2. Find the point that matters to the ball: the face of a target, the shaft of a flipper, the middle of a scoop. Put that point where
   the table has it (`move`). It is rarely the zero point of the part.
3. Check which way the bracket goes, on or below the board, and compare that with the photo in the shop. When `info.txt` says "assumed" or "CHECK", find the same part in a finished machine's model (search it for a solid of the same outside size) and
   take over how it sits there. A part that runs through the wood is mounted the wrong way around. One that stands on the board although its model hangs below it: `on_top` in `parts.toml`.
4. Can the mech point other ways without changing the shot? Then let the script choose (`free`).
5. If the real part is wider than the virtual one, use `shift` and write down that the table has to follow.
6. No such part in the catalog? Mark it as missing and ask for sizes. Don't cut from a guess.

## Numbers

Rules of thumb used here. "Rule" is our own choice, the others were measured on real parts or drawings.

| | mm | From |
|---|---|---|
| Ball | 27.0 (1-1/16 in) | standard |
| Board | 12 thick, 514.1 x 1143 | LotKO. Stern's reference is 12.7 thick |
| Wood between two cuts | at least 3 | rule |
| Room between two mechs below the board | at least 2 | rule |
| T-nut below the board | 7.5 radius, 4 deep with its screw | rule |
| Narrowest slot, smallest inside corner radius | 3, 1.5 | 3 mm router bit |
| Hole smaller than 3 | mark it, drill by hand | the same |
| Insert pocket | 6.35 deep, ledge 1.57 wide all around | LotKO's board |
| Light board for one insert | 31.8 x 10.2, LED near one end | FAST FP-LED-0001-3 |
| Ramp floor, printed | 3 | rule. VPX ramps have no thickness |

## Switches

A trigger in VPX covers the whole lane, a real switch doesn't. For every switch ask: can a ball get past without touching it?

- **Every trigger of the table needs a real switch,** or a line that says it only exists in the simulation. `make.py` stops otherwise.
- **Rollover wire.** It sticks out 9.3 mm, and the ball has to push it down. With 4 mm of push, the middle of the ball may pass at most
  10.7 mm beside the wire, so the lane may be at most 48 mm wide with the wire exactly in the middle. `make.py` lists the room on
  both sides of each wire. The 4 mm is an estimate until a real switch has been measured.
- **Lane too wide?** Move the switch along the lane to a narrower place, or bring the guides closer. A ball in a bend mostly follows the
  outer guide, but a slow one doesn't, so don't count on that.
- **Moving it changes the rules a bit.** Further up a lane, a weak shot that rolls back no longer counts. Check the direction that the
  script tests, as the lane may run another way there.
- **The bracket** needs about 30 mm past one end of the slot, and goes to one side. Both ends are possible, so let the script choose.
- **Spinner.** First choice is Jersey Jack's opto spinner `18-7002-0X`, where there is room. It is 48.1 mm wide inside and has one upright, with the
  optos, which stands outside the lane and needs 27 mm there. The other side hangs above the ball. Check what hangs over it: it is 57 mm tall. Its plate swings all the way around, so keep 10 mm free of that whole circle, also from a ramp above it. Bring
  the guide in to the upright, so the ball can't hit its edge.
- **None at all.** First ask what the rules use it for, and whether the next switch on the ball's way already tells the same.
- **Roll-under switch** (a wire gate with a switch) for ramps, or where the board has no room. It hangs over the ball, so it needs a
  mount beside the lane, and no hole in the board. The wire has to reach to about the middle of the ball. `515-6556-03`: 1.6 mm wire, 21 mm
  wide at the bottom, 18.8 mm below its plate. The screws are 26.4 mm beside the middle of the lane, and it needs 25 mm of room above the plate.
- **Ball at rest** (shooter lane, scoop, trough): the switch must be closed where the ball really stops, not where it passes.

## Control boards and wiring (FAST)

Every playfield for this cabinet gets these. The plan of this game, with places and plugs, is `physical/BOARDS.md`.

- **Interchange board `FP-PWR-0030`** at the back edge. All power and the network come in there, so playfields swap in one cabinet by moving a few plugs. It has four outputs of 48 V: three on H1 for most things, flippers too, and one on H2 for what makes noise. **The magnet goes on H2, alone.**
- **Williams trough:** the opto boards `FP-AUX-0001` and `FP-AUX-0002`, a pair.
- **A diode on every coil and magnet,** stripe to the 48 V lug (1N4001, 1N4004 or 1N4007). FAST makes no exceptions. Check the coils that come with a mech too.
- **Snubber board `FP-PWR-0881` (4 coils) or `FP-PWR-0882` (8):** needed for a magnet as far as we know, and handy for every other coil. It hands out the shared 48 V wire and gives each coil a plug. The lower third is wired directly, the middle and the back through these.
- **Count drivers as well as switches** before choosing I/O boards, and look at both now and later. A flipper takes two drivers. An 0804 ($59) near its mechs is often better than one more large board ($159).
- **Draw the boards** (`CONTROL` in `make_parts.py`): they are as large as a mech, and take 35 to 50 mm below the wood. Seen from above they are mirrored, as their parts face down. Place them after the mechs and inserts, on printed spacers, near what they control. Never below inserts, and least below a tight group:
  its LEDs need a board of their own later, and somebody has to reach it. No flat room? Stand the board on its edge (`upright`): it takes a strip of about 45 mm, and hangs 119 mm deep, network plugs included.
- **Wire colors** are FAST's: 48 V blue, driver white, its ground black (18 AWG); switch orange, its ground purple, 12 V yellow, its ground black (22 AWG).
- **Lengths of wire** come from the places on the drawing. Do it after the boards are placed.

## Shooter lane

A carved groove, not a flat pocket. A flat pocket belongs to a design with a metal strip in it.

- It is a cone lying in the surface of the board: a half circle at the front edge, a point where the ball comes up to the surface.
  On Stern's boards: 19 mm wide and 9.5 mm deep at the front, 272.7 mm long, edges rounded with 3.2 mm.
- The ball is wider than the groove and rolls on the rounded edges. At the front its middle is about 8 mm above the board.
- 2.5 mm of wood is left at the front edge of a 12 mm board, and the slot of the plunger goes through that.
- **No holes from above in the groove.** Two of the auto launch's four screws are below it, and a recess for their heads cuts into the edge that the
  ball rolls on. Those two are short wood screws from below (#6 x 1/4 in: 6 to 7 mm of wood is left). The other two go through the board, and the
  locating post and stub take the push.
- A ramp in this lane starts after the end of the groove, not above it.
- Carve it from the 3D file: a 1/4 in ball bit for the deep part, a 1/8 in ball bit for the last 90 mm or so.

## Screws through the board

A twist screw `237-5957-00` goes in from above, its head in a recess of 7.62 mm, with a nut below. The CNC drills the holes, so the mech sits right
at once, and it can come off without wearing out the wood. It fits brackets with holes of 4.3 mm: auto launch, pop bumpers, slings. In `parts.toml`:
`screws = "top"`. For the drop targets only the outer two of the front row: `screws_top`. That is enough to line them up.

How deep the recess is: the thickness of the head plus 0.3 mm. A head that sticks up kicks the ball, so stay below the surface, but the ball dips up to 0.55 mm into a
hole this wide, so not much deeper either. That is 1.3 mm for the slings (`CBORE_1.3`). LotKO's 1.65 mm is fine for the auto launch, where no ball comes. Don't fill
the holes, so the mech can still come off.

## Before a print or a cut

- [ ] Both scripts run, and every complaint left is known and written down.
- [ ] DXF: no open outlines in the cut layers, every layer says how deep. Volume of the 3D board equals the drawing's.
- [ ] Look at the 3D assembly from above **and below**.
- [ ] Before a paper print: 100% scale, measure the 200 mm line.
- [ ] Before a cut: every cutout marked "assumed" was tested with its small test print or a real part.
- [ ] Before a cut: board thickness measured. Pocket depths follow the real sheet.
- [ ] Nothing in the published files comes from a drawing we may not share, and no assembly file with copies of other people's models.
