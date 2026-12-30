---
name: pinball-printed-ramps
description: How to draw a 3D printed ramp or ball path for stage 1 of a real pinball playfield - entrance and exit sketch, path, loft, screw tabs, room for the ball below, and the checks before printing. Use for any work in physical/parts/ramps, when a ramp of the virtual table has to become a printed part, when a printed ramp has to change, or when the virtual ramp has to follow it.
---

# Printed ramps, stage 1

A stage 1 ramp proves a shot. It is plain, survives a month of test games, and gets printed again when the shot moves. No theme, no timber, no
mine cart look: that comes in stage 3. The board itself is in the skill `pinball-playfield`. Read its `lessons.md` too.

## The method

The owner's method, and the only one:

1. **Entrance sketch,** upright, across the way of the ball. The lip that the ball enters on is at the height of the playfield.
2. **Exit sketch,** upright, at the height where the ball leaves.
3. **Path** on the playfield between them: lines and arcs that touch without a corner.
4. **Loft** from the first to the last sketch, along that path.

One solid that follows the ball. Never a block with a channel cut out of it, and never a cut in a wall to get past something. If a wall is in the way,
change the sketches: lower there, narrower there, or move the path.

**Sketches in between.** Two sketches alone give a straight climb with a kink at both ends, where a ball jumps. Three or four more along the path give a curve, a
straight climb, a curve. They also carry everything that changes along the way: width, height of the walls, how far they lean in. All sketches have the same corners in the same order, and no edge of length zero.

**Two parts.** What climbs is the *ramp*: solid down to the board, so it needs no support. What is level is the *ball path*: a 3 mm floor with low walls on spacers or posts, so
a ball fits below it. **Level is never solid, also when nothing has to pass below:** the back half of the plunger lane went from 205 to 75 cm3 on four 5/8 in spacers, with a floor of 5.5 mm that the screw heads fit in. Its underside is one flat plane. It is drawn the same way, with sketches along a path. See "Walls of a ball path". They meet in a ledge with two countersunk M3 screws.
**Insert and screw have to be one line:** when the ball path already bends over the ledge, give the inserts as `[along, beside]`. A wrong one shows up in the assembly as a screw that runs into a part. Two ball paths meet the same way, but their ledge is too thin for inserts: one 6-32 goes through both into the spacer below (`screws` in the ledge, a boss in the next part).

## It has to print flat

The owner's rule for everything that gets printed: **one flat side that lies on the printer, and nothing that hangs below it.** An arm, foot or boss under a ball path breaks that.

The owner's way, by hand: draw the part, make its bottom deeper than needed, then cut everything off with one plane. `ramp.py` does the same for a ball path: `thick` is the deeper bottom, `under` is the plane, and
the cut is the last step, through floor, arms, bosses and round end together.

- **Every ear is as low as the floor.** What is missing down to its post or spacer is a loose piece: a standard hex spacer, or a short printed tube.
- **The plane may lean a little** (`under_lean`), up to about 1°, to end at two standard lengths of spacer. More, and the spacers don't lie flat against it.
- The floor above it is at least 2.4 mm thick. It may get thicker where the ball side goes up.
- **The ball side does not have to be parallel to it.** So never lean a floor to one side to make it print flat: let it go up and down along the path (`along`), level from side to side.
- A climbing ramp and a guide stand on the board, so their underside is flat already. Feet and tabs start at the board too.
- `check` says how much lies on the bed and how much hangs over it.

## Order of work

1. **Read the table.** Which `Ramp…` parts are it, where does the ball come from, where does it have to land, what passes below, what hangs above.
2. **Set the height from below.** Ball 27 mm, and at least 1.5 mm of air above it, more where it hops. Plus the floor. Leave room for the sculpt that comes there later. That height is the exit, and the
   ramp gets longer or steeper to reach it.
3. **Write `draft.toml`** in `physical/parts/ramps/NAME`. Copy the one that looks most like it.
4. `plan`: slope, bends, walls. Change the draft until the numbers are right. Cheap, so do most of the work here.
5. `draw`, then `check` with all parts in the order that the ball passes them, then `look`. **Look at both ends and every top edge close up before you show it,** then at the whole assembly from above, from where the player stands, and from below.
6. **Table:** give the virtual ramp the same path, or show that the difference doesn't matter. See below.
7. **Assembly:** a `[[mech]]` in `parts.toml`, then `make_parts.py`, `model.py`, `bom.py`. Nothing may run into anything.

```
uv run .claude/skills/pinball-printed-ramps/ramp.py plan  left-ramp
uv run .claude/skills/pinball-printed-ramps/ramp.py same  left-ramp
uv run .claude/skills/pinball-printed-ramps/ramp.py draw  left-ramp
uv run .claude/skills/pinball-printed-ramps/ramp.py check left-ramp left-ball-path
uv run .claude/skills/pinball-printed-ramps/ramp.py look  left-ramp
```

**The draft makes the first drawing. After that the `.sc` file is the original,** and may be changed by hand in SolidCraft. `draw` refuses to write over it without
`--again`. **Run `same` before you change the draft:** it compares the file with what the draft draws, and names every step that differs. The same: `--again` loses nothing. Not the same: ask first. Put `by_hand = true` in the draft of a part that was changed by hand: `draw` never touches it then, and the draft is only
there for the checks and for the holes in the board.

## Numbers

| | | From |
|---|---|---|
| Lip at the entrance | 0.2 mm: one print layer, in place of the metal flap of a real ramp | owner |
| Inside width, level or in a bend | 32 to 33 mm | the table's ramps |
| Entrance | as wide as in the table, up to 65 mm | the shot |
| Steepest | 18° so far. 20° was too much for the helix. Steeper than the table's means more speed needed, so test it | tests in the table |
| Curve at the foot and at the top | radius 80 mm or more. The ball hops at the top, whatever you do | tests in the table |
| Tightest bend of the path | 45 mm to the middle | table |
| Walls of a ramp, above the floor | 26 to 30 mm at the entrance, 20 to 25 on the climb, and at the exit exactly as high as those of the ball path. Straight up | owner, tests in the table |
| Walls of a ball path | 16 mm: a bit over the middle of the ball. 4 mm on a side that the ball never touches. Higher only where it flies | owner, tests in the table |
| Hole that the ball drops through at the end | 28 mm: 1 mm more than the ball | owner |
| Around that hole, down to the board | 15 mm free from its middle | tests in the table |
| Post that carries a ball path | its stud ends 45 mm above the board. Any other post: 37 | real parts |
| Wall | 2.4 mm. 3.0 on the outside of a bend that the ball is shot into. 1.6 where there is no room | rule |
| Floor of a ball path | 3 mm | rule |
| Two parts that don't belong together | at least 0.5 mm, 1.5 where one of them gets hit | rule |
| Slope that always moves a ball | 0.5°, with the machine at 6.5° | rule |
| Side rail | nothing within 11.65 mm of the edge of the board, up to 29.2 high | real part |

**The ball always has to drain.** At every spot, in the middle and at both walls, it must roll forward or back with the machine at 6.5°. A level floor that runs towards the back of the machine
is uphill, one that runs sideways is flat: let the floor drop a little along the way (`along`). Never to the side. `check` rolls a real ball over the printed shape to find out.

## Nothing in the ball's way

**The whole width between the walls is the ball's.** An arm, foot or boss starts inside the wall and goes outwards, never into the floor of the path. `ramp.py` draws an ear from the wall on, and `check` looks down on every
spot of the floor: "IN THE BALL'S WAY" has to be fixed. A ball that still gets past is no excuse.

## Where a path ends and what it crosses

- **In line with the wall that takes over.** The ball leaves along a wall, so that wall and the next one are one line, in the same direction. The left ball path ends in line with the right orbit's wall, the helix path right
  above the wall of the right lane.
- **Over the round wall of another ramp** the end follows that wall (`[[round_end]]`): the floor reaches to the inside of it, so no ball falls behind it, and nothing hangs over a ball that climbs there.
- **A spinner needs a circle,** not only its frame: half the height of its plate around the wire, and 10 mm of air. The left ball path had 3.
- **Supports stand behind walls, not in front of them.** No spacer where a ball can come, and none where a mech is planned. If the path runs along a guide, put the arm over that guide: its spacer stands on a low foot of the guide
  (`[[seat]]` in the guide, 1/8 in, with a spacer that is 1/8 in shorter), and one screw from below holds both.
- **Ask of every post nearby whether it still does something.** One stood inside the helix path, which got a pocket for it. The post could go.

## Walls of a ball path

A wall only has to reach the middle of the ball (13.5 mm). More is plastic that hides the ball and keeps a screwdriver out. So find out where the ball is before choosing:

1. **Start with 16 mm on both sides,** straight up. No lean.
2. **Higher where the ball flies:** after a climb a fast ball leaves the floor. The wall there is as high as the ball flies, plus 13.5, plus about 4. Mostly only the outside of the first bend, for 5 to 15 cm.
   Then go down to 16.
3. **4 mm where the ball never comes:** the inside of a long bend and what follows it. An edge instead of nothing at all, as it keeps the floor stiff and stops a slow ball when somebody shakes the machine. For less than about
   5 cm it isn't worth it.
4. **Full height again before the ball changes sides,** and at a round end.

**The ramp before it follows.** Its walls go down to the same height at the exit, straight up as well, so there is no step. On the climb a ball stays within 5 mm of the floor.

## The end: a round hole

A ball path that ends in a round wall (`stop`) has a floor with a round hole of 28 mm, 1 mm more than the ball. With an open end, the ball leaves at an angle. Through the hole it drops straight down: a third of the sideways speed
in the inlanes. The hole reaches the round wall, so a ball that leans on that wall is above it.

It drops *straight*, so look at what is below: a guide 11 mm beside the middle of the hole caught the ball on its top, half in the hole, and it stayed there. Keep 15 mm free.

How high it flies and which wall it touches comes from the table, with the printed shapes in it: put the STL files in a copy of the table as collidable primitives, in place of its ramps, and log the ball at many speeds. Take out
what only the table has: lids, tall invisible walls, the diverter. Then shoot the same shots at the new shape: as many balls have to get to the end.

| | Highest that a ball flew | Where |
|---|---|---|
| left ball path | 16 mm | the left, 15 to 135 mm along |
| loop | 10 mm | the right, up to 130 |
| helix | 5 mm | the right, up to 60 |
| right return | 2 mm | up to 60 |
| mine | 0 | |

## How it is held

Choose from the top, the first one that has room:

| | In the draft | What |
|---|---|---|
| Screw tab | `[[tab]]` | #6 wood screw from above, 5 mm thick, 6 mm around the hole. `at` is the hole, `root` a point inside the wall |
| From below | `from_below` | M3 insert in the solid ramp, hole 4.0 wide and 8 deep, M3 x 20 through the board. For a side where a rail or a lane leaves no room |
| Through the floor | `[[down]]` | countersunk #6 wood screw, beside the line of the ball. Only when both others can't |
| Ear | `[[ear]]` | arm of a ball path, from its wall out to a 6-32 hex spacer. With `on_post = true` out to a post beside the path, see below. `wide` is half its width where it starts. `seat = true`: its spacer stands on the foot of a guide, so its screw is 1 in |
| Boss | `[[boss]]` | countersunk 6-32 from above through the floor into a spacer, where an ear has no room . Not on a post |

A short ramp needs two or three screws, a long one a hold every 75 mm or so, on both sides of a joint too. The first ones go as near to the entrance as the floor allows: that is where the ball hits. A head in
the floor needs about 3.7 mm of floor. Look where the spacers stand: not where a ball rolls, not over an insert, a
mech below the board, a rear slide or a support pin. Choose the standard length of spacer first, then set `under` to it.

**On a post** (star post or narrow post, 27 mm):

- **Every one needs its stud,** also below a ball path. `530-5012-02` ends 37.0 to 37.5 mm above the board. So a ball path over posts has its underside at 38 or higher. Don't hide a stud with a screw from above: put them all
  in the assembly and look.
- **The path can't be screwed to a post below it.** An arm goes out to a post beside it, with the taller stud `530-5008-00`: hex, loose printed spacer (`post-spacer-star` or `-narrow`), arm of 3 mm, 8-32 nut. The
  stud ends at 45.5 (45.1 on a narrow post), so the arm's top can be at 42 at most.
- A nut driver needs 6.4 mm from the middle of the nut to the wall of the path.

## The draft

mm on the board: 0,0 is its middle, up is away from the player. `at` in a sketch, ear, boss or `[[down]]` is the distance along the path. `off` is to the left of it.

```toml
name = "Left ramp"
color = "#5f8f8a"
table = ["Ramp006"]                 # the parts of the table that it replaces
from_below = [[226.6, 20.0]]

[path]
start = [-96.0, 362.1]
heading = 137.39                    # degrees, 0 is to the right, 90 is up
moves = [["line", 79.0], ["arc", 91.2, -50.39]]     # an arc to the left is positive

[walls]
half = 16.2                         # half the inside width
left = 3.0
right = 1.8
lean = 6.2                          # only for walls that lean in: they start to do that this far below their top
above_floor = true                  # left and right in the sketches are measured from the floor, not from the board

# --- a ramp: all of this
[climb]
from = 0.2
to = 40.5
foot = 100.0                        # radius of the curve at the foot, and at the top
crest = 80.0
end = 0.0                           # slope at the exit, degrees

[[section]]                         # optional, before the entrance: only a floor, like the metal flap of a real ramp. The entrance has an "at" then
name = "Flap"
flap = true
half = 22.6

[[section]]                         # the first is the entrance, the last is the exit. Those have no "at"
name = "Entrance"
half = 32.4
open = 32.4                         # half the opening between the wall tops
left = 34.0                         # tops of the walls above the BOARD, not above the floor
right = 7.0

[ledge]                             # what the ball path is screwed to
long = 12.0
top = 37.1                          # the floor's underside, and 0.4 less if it leans
inserts = [-6.5, 6.5]                   # beside the middle, or [along, beside] each, when the ball path already bends there

# --- or a ball path: this instead of climb, section and ledge
[flat]
floor = 40.5
lean = [-0.0194, 0.0]               # mm up per mm to the right, and per mm up. Only a little: more than 1 degree to the side can be seen
along = [[0, 40.45], [22, 39.0], [215, 41.1]]       # or, instead of floor and lean: how high the floor is along the path. Level from side to side
thick = 8.0                         # deeper than needed, the rest is cut off
under = 36.02                       # the flat underside that it is printed on, at the start of the path
under_lean = [-0.016, 0.0]          # optional, the same way as lean
wall = 16.0                         # both walls, above the floor
left = [[0, 34.0], [95, 34.0], [150, 16.0], [335.6, 16.0]]      # only where a wall changes: how far along the path, and how high. The same for right

[ledge]                             # for a second ball path. screws: along from the end, and beside the middle
long = 13.0
top = 38.0
screws = [[6.4, -7.0]]

[joint]
long = 12.0
screws = [-6.5, 6.5]

[stop]                              # a round end with a round hole in its floor: the ball drops. As high as wall, so both walls must have that height at the end
long = 34.0
```

For room around something below the part: `[[pocket]]` (corners, top) and `[[cup]]` (at, r, top). They cut from below only, never where the ball rolls. `[[block]]` adds a filled shape down
to the board, for a wedge that no ball may get behind. With `inserts` it gets M3 inserts from above, for a switch that is screwed on top of it.

## What `check` tells

- **watertight, 1 body.** Anything else: a sketch folds over itself. Usually a bend tighter than half the width of the ramp.
- **mm to climb, rolls back by, on by.** The climb is higher than the exit, because the machine leans. Compare it with the table's ramp: this is how hard the shot is.
- **steps.** Over 0.1 mm where the ball rolls up onto it: change the ledge. A step down is fine.
- **apart.** To other ramps, real parts and the walls of the table. "goes into" a guide that isn't drawn yet is a note for that guide: write it in `PLAN.md`.

**It is slow, one to two minutes.** Run `model.py` first and nothing beside it. The first check after that reads the whole assembly and keeps it, so start the others once that one is done. Then two at the same time is fine.

It does not know the strength. In stage 1 the solid ramp is no question. A ball path should not span more than about 200 mm between supports, and an ear not more than 30 mm.

## The virtual table

The table is where the shot is tested, so what the ball feels has to agree. But change the table only as much as needed: its ramps also carry art, a diverter, plastics.

1. Put the new path in a copy of the parts, and keep the old files.
2. Shoot both with the same shots: slow to fast into the entrance for a ramp that a rolling ball reaches, and flips over the whole time window for one from a flipper.
   **At least 100 flips.** With 48 the same ramp made 2, 4 and 6 of them. With 144 the old and the new one made 59 and 57.
3. If nothing changes that a player would notice, keep the table's old shape and write down the difference. If the ball feels it, the table gets the new shape.
4. Put the lines of the printed part in the table only when the height or the path really differ. A VPX ramp climbs evenly from end to end, `position_z` of a point adds to that.
5. The invisible lids over two ramps in the table (`CornerLid`, `LeftLid`) are from when the printed walls leaned in. The printed shapes work without them.
6. Run all tests, as the ball lands in other places.

## Printing

Nothing has been printed yet. These are plans: correct them after the first one.

- Entrance down on the bed, as it stands on the board. The lip is one layer, so level the bed well there. If it curls or tears, put a strip of thin steel or tape over it.
- 4 walls, 25% infill, PETG or ASA. A ball path lies on its flat underside. If that leans a bit, let the slicer lay it on that face.
- The climb gets steps of one layer. Use thin layers (0.12 to 0.16 mm) or sand it.
- Look at the longest side first: the ball path of the left ramp is 300 mm, the plunge ramp 297.
- Inserts go in from above into ledges, from below into the solid ramp. Let them cool before you put a screw in.

## Lessons

| What went wrong | Do this |
|---|---|
| The first ramp was cut out of a block and patched where something was in the way | The method above. A wall in the way is changed in a sketch |
| Rails, slides and posts were not in the assembly yet, so tabs stood on them | `check` measures against the assembly: run `model.py` first, so that it is up to date |
| Two parts of the check only knew the table, not the real targets. Their switches stand 14 mm high behind the plate and were inside the ramp | The same: real parts first, table second |
| The blunt end of a wall stood in the way of a ball from the plunger | Where a ball can arrive off the middle, both walls rise from 1 mm at the entrance |
| Making room at the back, the entrance also moved by 1.4 mm. Two of the good shots clipped its edge and died | The entrance belongs to the shot. Leave it exactly where the table has it, and bend the rest |
| A rubber ring and its post touched the wall at the entrance | A low start on that side is better than a narrower entrance |
| The plunge ramp, 297 mm long, had only two screws that could be seen, 95 mm behind its lip | Now four through the floor and two from below. When you show a ramp, say which screws come from below, as they can't be seen from above |
| Eight screws in the floors of four ball paths were below the lean of the walls, so no driver could reach them | `check` looks straight up from every screw now. The walls of a ball path go straight up now, so it only matters in a ramp: there at most 6.5 mm beside the middle. The ball rolls within 2 mm of the middle, so the heads are out of its way |
| The way out of the mine went uphill, with no room for a longer drop | Lean the whole plane of the floor (`lean`), across the path too. It still prints flat. **Wrong, see the next one** |
| That lean was 3.3 degrees to the side over the whole length. It looked broken from the front, and the joint of the two halves got a wedge and a step | `along`: the floor only drops where it has to, and is level from side to side everywhere. Then two parts meet without a gap |
| Arms started 4 mm inside the wall and were thicker than the floor, so they stuck up into four ball paths | "Nothing in the ball's way", above |
| The test copy of the table took its settings from a part that had been stretched, and stretched all printed shapes. Every ball rode 7 mm above the floor | When parts that you did not change behave differently, look for the mistake in the test first |
| The round end stood upright and the channel beside it leaned with its floor, so their walls missed each other by 2 mm, and their tops too | Everything of a ball path is drawn on the plane of its floor and square to it: path, sketches and round end |
| One loft through all sketches of a ball path had waves of up to 17 mm in the tops of its walls, as the sketches stood at uneven distances | A loft for each stretch between two sketches. The next one starts on the same sketch. Measure the tops all along afterwards |
| The walls of the ball paths were 38 to 41 mm high everywhere, because the ramps before them needed that | "Walls of a ball path", above |
| Arms and feet hung below the floor of five ball paths, so none of them could lie flat on the printer | "It has to print flat", above |
| Studs that were too tall below a ball path had been swapped for screws in the assembly, so nobody saw that the path was too low | The real stud in every post. Then change the path |
| The ball paths were low, but the ramps before them kept walls of 40 mm, so there was a step at the joint | The exit of a ramp has the walls of its ball path |
| The walls of the return ramp began at the front of its flap, and stuck out 16 mm into the shot beside it | A flap has no walls. They start in line with what stands beside the ramp |
| A curved flap was almost level at first, and in this machine a ball could stop there | A straight flap, 5 degrees or more |
| A fast ball flew over a wall at the top of the ramp | Higher walls there, on the side where it flies |
| The ball path leaned, so its underside ran into the ledge by 0.4 mm | `top` of the ledge is the lowest spot of the underside |
| 2 of 48 flips went in, then 6 of 48 with the same shape | Too few shots to tell anything. See above |
