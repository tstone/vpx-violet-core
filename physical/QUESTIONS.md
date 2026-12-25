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

- **Center crystal, ball lock:** replaces the scoop. Tried in the virtual table (`art/props/scripts/fork.py`): two pins with a point on top, 8 mm thick, 28 mm from middle to middle, that
  come up 29 mm out of the board, 23 mm without the point, and a target 31 x 25 mm whose face is 59 mm behind the line of the pins. The held ball rolls about 35 mm between the pins and the target.
  In the simulation 80 of 80 shots are caught when the pins are up 30 ms after the hit on the target.
  - To find out: which mech is the one in your photo, what does it measure, and how much room does it need below the board? There the upper loop's
    and the kicking target's parts are close.
  - A switch that sees the ball between the pins and the target: an opto across the lane, or a roll-under.
- **Hoist, catching the ball:** two holes. Tried in the virtual table (`art/props/scripts/mine_entry.py`) and fine there, so the mech is next.
  The player shouldn't see the hole: the shed's roof reaches 58 mm in front of the middle of the hole, and the boards that hang from it end 36 mm above
  the board. So the real shed is carried by its posts and hangs over freely by about 33 mm.
  A simulation of the side view (steel gives back 55% of the speed, that is a guess) says:
  - Stop and gate: a ball faster than about 2 m/s is back before a gate that falls by its own weight is shut, and the lower half of the stop throws it up.
  - Scoop that turns the ball down and back below the shaft: holds nearly everything, but reaches 50 to 70 mm behind the shaft. Only 28 mm is free there, up to the
    wall of the upper loop. The crystal begins at 52 mm. So the shaft would have to come 25 to 40 mm forward.
  - Two holes: the ball drops through a hole under the shed, against a stop that leans forward, and rolls below the board into the open back of the scoop we
    have (`PBL-100-0033-00`). Holds nearly everything, needs no room behind the shaft. In the virtual table the middle of the hole is
    50 mm in front of the shaft, the hole is 41 x 28 mm, and the hood behind it is one curved sheet. The virtual hole grabs every ball that reaches it,
    so how much a real ball bounces there still has to be tried with a printed one.
- **Hoist, onto the ramp:** the wireform begins to the left of the shaft, 38 mm above the board. A quarter-round hood over the shaft, open to the left, with side walls.
- **Kicking target:** Stern made one, `500-6414-00-68`, sold out. The target itself is the moving arm: the ball presses it onto a blade switch, and a coil in
  front of it, below the board, pulls a cam that throws it back. Plan: build it from parts.
  - Buy, same as in a Stern slingshot: coil retaining bracket `535-5203-03`, sleeve `545-5031-00`, spring `266-5020-00`, blade switch `180-5054-00`.
  - Buy, special: housing `535-8642-00` and target arm `535-8641-00`.
  - Buy instead of a part that is gone: a generic 23-700 coil (for `090-5022-00T`), plunger and link `A-8050`, 2-1/4 in (for `515-5338-03-68`), bracket with coil stop
    `A-17808` (for `515-6435-00`), bushing Heyco 2010, 3/16 in inside and for a 5/16 in hole (for `545-5948-00`).
  - Make: cam `515-7062-00`, shaft `530-5557-00` (3/16 in, two retaining rings) and switch plate `535-5045-00` (flat, two holes 9.16 mm apart).
  - In the diagram the coil bracket and the housing are screwed to the board separately. If the real parts confirm that, another bracket only needs its own holes.
  - What is in the cart or ordered: [BOM.md](BOM.md).
  - To measure when they are here: housing, arm, bracket, coil, and the plunger with its link.
- **Inserts:** printed in PCTG. Shape, thickness and how they are held come before stage 2.
