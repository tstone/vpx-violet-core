# Questions

What the design of the real playfield still needs from a person. A rough answer is fine: say "about" and it is used as an estimate. Answered
questions go into `parts.toml`, `physical/parts/` or `pinball-hardware`, and then out of this list. Test prints have
[their own list](TEST_PRINTS.md).

## Decide

### When you have played it

- Is the upper flipper feed in the virtual table good now?
- Are the outlanes right with the new posts above them? Left the corner post is 9 mm lower, right 16 mm higher. In a test with 70 balls aimed at each mouth the right one
  took 28 instead of 21, and the left one 26, as before. The small post in each outlane still has a hole 6 mm higher and lower.
- Is the ball lock at the center crystal (target and fork) good to play? When nothing is lit there the ball comes straight back from the target, where the old scoop
  used to feed the right flipper.

## Measure

- **Space under the glass, on your Stern Godzilla or Jurassic Park:** glass off, a straight edge across the two side rails, and from its under side straight down to
  the playfield: just behind the apron, in the middle, and as far back as you can reach. How far each spot is from the lockdown bar, too. Worked out from the LotKO cabinet, the
  space is about 65 mm at the player's end, 90 mm at the back of the apron, 185 mm at the left crystal and 205 mm at the center crystal.
- **Flipper bearing:** how far is it from the top of the bracket's feet, where they lie against the wood, to the top of the bearing? The model says 17 mm,
  and the 5 mm spacers are made for that. Best with your own mech, before printing all three.
- **Twist screw `237-5957-00`:** how thick is its head? The model says 1.0 mm, but that is from a photo. The recesses at the slings are that plus 0.3 mm.
- **Shooter lane of your Stern Godzilla or Jurassic Park:** a photo of the first 15 cm, where the ball waits. Do the two screws of the auto launch that are
  below the lane come through the wood, and is there something over them? The reference boards don't have these holes at all.
- **Trough:** which thread do the six inserts have? An M4 screw goes in 3 turns and then binds, an 8-32 feels loose. That fits 8-32: its pitch is 0.79 mm, that of M4
  0.7 mm. And what are they for? The board has no holes there, as on the Stern board with this trough.
- **JJP opto spinner:** how big is the plug on its wires, if it has one? The board has a hole of 12.7 mm beside each spinner for them. Its model has no wires.
- **Roll-under switch `515-6556-03`:** try it by hand before `left-ball-path` and `plunge-top` are printed. Does the switch click when the wire is pushed 10 mm, and which way: the lever may work in one direction only. The ball goes
  through the two switches in opposite directions: toward the microswitch in the plunger lane, away from it on the left ramp. If one way doesn't work, the left one goes on the other side of its path, 35 mm further along or more, where there is room too. And do two M3 screws go through its slots?
- **Wire:** how thick is the 18 and the 22 AWG we have, over the insulation? 2.3 and 1.7 mm are used for the bundles.
- **Mini-post `530-5005-00`:** how wide is it with its rubber ring? 10.8 mm is used now. The ring for it is sold as 7/16 in wide, which is 11.1.

- **Control boards:** how high is one with its plugs in, and does a network plug stick out over the edge? 25 mm is used now, 40 at the interchange board.

### When they have arrived

- **Mana Well target** `515-5162-XX` with bracket `535-6896-00`: does it fit the small test print? How thick is its face (2.5 mm in the drawing), and where are the screw holes of the bracket?
- Side rail `535-1362-00`: is the first hole 47.6 mm from the end, and then one every 190.5 mm? The slots in the board take 4 mm more or less at each screw, both ways. More than that: tell it before the board is cut.

## To talk about

- **Center crystal, ball lock:** Stern's `511-6770-00`, bought later. Its two holes are in the board now, see [PLAN.md](../PLAN.md). Stage 1 has two loose pins.
  - **Measured on a real one:** rods of 7.125 mm, 28.5 mm apart. That is what the drawing has now.
  - **Two pins, not one:** a single post holds the ball too, but also keeps the ball in play away from it. In the virtual table 0 of 40 shots got through to the held ball with one post, and 40 of 40 with two.
  - **When the real one is here:** its other sizes are only known within 10%. By those, 1.6 mm is left beside the kicking target, it takes the room for the lamp of the insert in front of it, and it hangs about 190 mm below the board: is there room in the cabinet? On a 12 mm board it
    needs spacers of about 5 mm, or its rods stick up a bit.
  - Does it come up within 30 ms of the hit, as in the virtual table? It has a latch, so its coil doesn't have to hold.
  - A switch that sees the ball between the pins and the target: an opto across the lane, or a roll-under.
  - Our own version, `mechs/crystal-lock` in `pinball-hardware`, is off the board. It is only there in case Stern's never comes back.
- **Center crystal, light (stage 2):** no lamp above the lane any more. Three small RGB LEDs under the foot of the crystal, about 26 mm above the board, light the lane and the target.
- **Mine head shaft:** first version drawn, `parts/mechs/mine-shaft`. The ball hits a hood under the shed, drops through a hole, rolls down a chute into the open back
  of the scoop we have (`PBL-100-0033-00`), and is shot up. A second hood above the shaft turns it to the left, onto the wireform.
  - The hood is one printed block: a curved canopy (75 degrees steep at the hole, 15 at its front, 44 mm high) with both side walls of the lane. In a simulation of the side view every ball stays in, up to
    6 m/s, also when the plastic gives back more speed than expected (70% instead of 55%). The hole is 38 mm deep. Below 36 mm balls start to come back out. Try it: print block and chute, and roll balls in.
  - Its left wall is also the wall of the captive ball's lane, and both walls take the place of the last 5 cm of the guides beside the mine. Draw those guides up to it, not through it.
  - Print settings and the size of your heat-set inserts: the holes are 4.0 mm wide and 6 mm deep. Check them with yours before printing.
  - The player shouldn't see the hole: the roof of the shed covers it, and hangs over freely by about 33 mm.
  - The three prints are sized for about 50 test games over a month. By calculation the worst hit gives 26 MPa, and PETG breaks at very roughly 45. Print them with 4 walls and 20% infill: about 155 g together.
  - The hood above the shaft has not been simulated. Try whether the ball lands on the wireform, 38 mm above the board, and with how much coil power.
  - The scoop comes with a 23-800 coil and optos that see the ball. The model has neither: is there room for them below the board?
  - The insert in front of the mine moved 1.7 mm away from the hole, on the real board only.
- **Kicking target (after stage 1):** stage 1 has a plain 1 in stand-up target there, `PBL-100-0215-00-71`, as it only tests the shots. A first version of the real one is drawn, `parts/mechs/kicking-target`. Stern made one, `500-6414-00-68`, sold out. The target itself is the moving arm: the ball presses it onto a blade switch, and a coil in
  front of it, below the board, pulls a cam that throws it back. Plan: build it from parts.
  - **Decided: the older one, from parts,** as it is cheaper. The newer `500-1198-01` from Stern Foo Fighters works the same way, but costs about $210 (its bracket alone $110 to $120). It stays the way out if the
    parts can't be had. One bracket (`515-1080-00`) holds arm, coil and switch, so there is no cam, shaft or switch plate
    to make. It has a micro-switch. Its face is 1.5 in wide instead of 1 in (`515-1082-01`). Five parts are the same as in our list: `266-5020-00`, `535-5203-03`, `545-5031-00`, `270-5002-00` and `232-5300-00`.
    Its sizes can't be taken from the exploded view: measure one, or find a side view.
  - Buy, same as in a Stern slingshot: coil retaining bracket `535-5203-03`, sleeve `545-5031-00`, spring `266-5020-00`, blade switch `180-5054-00`.
  - Buy, special: housing `535-8642-00` and target arm `535-8641-00`.
  - Buy instead of a part that is gone: a generic 23-700 coil (for `090-5022-00T`), plunger and link `A-8050`, 2-1/4 in (for `515-5338-03-68`), bracket with coil stop
    `A-17808` (for `515-6435-00`), bushing Heyco 2010, 3/16 in inside and for a 5/16 in hole (for `545-5948-00`).
  - Make: cam `515-7062-00`, shaft `530-5557-00` (3/16 in, two retaining rings) and switch plate `535-5045-00` (flat, two holes 9.16 mm apart).
  - In the diagram the coil bracket and the housing are screwed to the board separately. If the real parts confirm that, another bracket only needs its own holes.
  - What it takes: [BOM.md](BOM.md).
  - The model comes from the side view in the maker's diagram, good to about 2%. To measure when the parts are here, and to put in the parameters of the part files:
    - Housing and arm: how wide (25.4 mm is a guess), how thick, and where the holes for the shaft and for the screws are.
    - Coil bracket: its screw holes, and how high the coil stop is. That sets the stroke: 8 mm is a guess, and makes the target move about 5 mm where it touches the ball.
    - Plunger with its link, and how far apart the holes in the link are.
- **Switch behind the D-I-G rubber (idea of a play tester):** drawn, `mechs/rubber-switch` in `pinball-hardware`: one blade switch in the middle, on a bracket that points away from the bank. It leans back
  9.5 degrees, as the frame of the bank is in the way from 40 mm below the board. LotKO has two switches with this bank, behind the gaps between the targets.
  - One is enough only if it also closes on a hit near a post. There the middle of the rubber moves a bit more than half as far, so the blade has to stand close to it. In the
    virtual table every hit counts. Try it on the real board with a light hit at both ends. If it misses, add the second one.
  - The ball stands above the targets when it touches the rubber, so the bank may only come up once it is gone.
  - **Support behind the blades:** none in the drawing. The bracket holds the switch only at the bottom, and the short blade stands free for about 32 mm above that. By a rough calculation it doesn't bend for good. If the gap changes with time, or one hit
    counts twice, clamp a stiff strip behind the short blade, with the same two screws.
- **Mana Well targets, a face of our own (idea):** printed in clear PCTG, 2.5 mm thick, and riveted with 1/8 in on a switch without a face. In the virtual table the light comes from below, but the magnet is in the way there.
  - A lamp would have to light the face from behind. Between 2 and 40 mm above the board there is hardly room for it: about 5 to 20 mm behind `AnvilTarget2`, at most 6 behind the others, and none behind `Target002`, by a rough measurement. The slot in the board, right behind the face, may be the
    better place: a small LED that shines up from there.
  - The blade and the rivet are behind the middle of the face and throw a shadow. Print one and hold a lamp behind it before anything is drawn for it. The size of the hole in the switch isn't on the shop's page.
- **Rebound block:** it needs a gap behind the first two targets of the Mana Well, so its straight side begins 5.5 mm further back than in the virtual table. The edge of the target fills that corner, and
  a ball can hit it from the side. See whether it bends. Two 6-32 screws from above hold the block, with nuts and washers below.
- **Rubbers:** in their grooves they are about 4 mm higher and half a millimeter further out than in the virtual table. Which sizes fit: see [BOM.md](BOM.md), these are estimates.
- **Inserts:** printed in PCTG. Shape, thickness and how they are held come before stage 2.
