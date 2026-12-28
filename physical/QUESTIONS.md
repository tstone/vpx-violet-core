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
- **JJP opto spinner:** where do its wires go down, and how big must the hole be for the plug? Its model has no wires.
- **Mini-post `530-5005-00`:** how wide is it with its rubber ring? 10.8 mm is used now.

### When they have arrived

- Side rail `535-1362-00`: is the first hole 47.6 mm from the end, and then one every 190.5 mm?

## To talk about

- **Center crystal, ball lock:** a first version is drawn, `parts/mechs/crystal-lock`, and is on the board with its target (`PBL-100-0215-00-71`). An up post (`PBL-100-0201-00`) pushes a printed crossbar with
  two steel pins, 28 mm from middle to middle as in the virtual table. A printed guide holds it all below the board.
  - **Decided: two pins,** not just the up post. One post holds the ball as well, but it also keeps the ball in play away from it. In the virtual table 0 of 40 shots got through to the held ball, with a post on either side of the lane, and
    40 of 40 with two pins. Resonance pays for those hits, so with one post the mode would have to change.
  - The pins come up 23 mm, not 29 as in the table: 17 straight and a point. The ball touches them at 13.5. So the up post has 6 mm less to go. Its stop has to be set 4.3 mm lower than in its model: can it go that far?
  - Its top screw then holds the crossbar instead of the sleeve. Which thread is it? The hole in the model is 3.3 mm, which fits 8-32.
  - It has one coil. Resonance can hold a ball for minutes, so the coil needs a weak holding current that it can take without getting hot. To try on the bench. Stern's own (Foo Fighters, `500-2616-00`) has a latch instead: one coil (26-1200)
    pushes the posts up, and a second small one (`515-1936-00`) lets them down.
  - It has to be up 30 ms after the hit on the target, as in the virtual table, with two pins and a crossbar to lift. Also to try on the bench.
  - It reaches 182 mm below the top of the board, a few mm more than the scoop. Is there room for that in the cabinet?
  - A switch that sees the ball between the pins and the target: an opto across the lane, or a roll-under.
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
  - Which coil comes with the scoop, how big is it, and how does the scoop see that a ball is in it? The model has neither. Is there room for it below the board?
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
  - What is in the cart or ordered: [BOM.md](BOM.md).
  - The model comes from the side view in the maker's diagram, good to about 2%. To measure when the parts are here, and to put in the parameters of the part files:
    - Housing and arm: how wide (25.4 mm is a guess), how thick, and where the holes for the shaft and for the screws are.
    - Coil bracket: its screw holes, and how high the coil stop is. That sets the stroke: 8 mm is a guess, and makes the target move about 5 mm where it touches the ball.
    - Plunger with its link, and how far apart the holes in the link are.
- **Switch behind the D-I-G rubber (idea of a play tester):** drawn, `parts/mechs/rubber-switch`: one blade switch in the middle, on a bracket that points away from the bank. It leans back
  9.5 degrees, as the frame of the bank is in the way from 40 mm below the board. LotKO has two switches with this bank, behind the gaps between the targets.
  - One is enough only if it also closes on a hit near a post. There the middle of the rubber moves a bit more than half as far, so the blade has to stand close to it. In the
    virtual table every hit counts. Try it on the real board with a light hit at both ends. If it misses, add the second one.
  - The ball stands above the targets when it touches the rubber, so the bank may only come up once it is gone.
- **Rebound block:** it needs a gap behind the first two targets of the Mana Well, so its straight side begins 5.5 mm further back than in the virtual table. The edge of the target fills that corner, and
  a ball can hit it from the side. See whether it bends. Two 6-32 screws from above hold the block, with nuts and washers below.
- **Rubbers:** in their grooves they are about 4 mm higher and half a millimeter further out than in the virtual table. Which sizes fit: see [BOM.md](BOM.md), these are estimates.
- **Inserts:** printed in PCTG. Shape, thickness and how they are held come before stage 2.
