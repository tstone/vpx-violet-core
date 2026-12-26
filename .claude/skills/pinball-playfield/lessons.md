# Lessons

What went wrong or had to be changed, newest last. Add a line when it happens. Move it to `SKILL.md` or into a check in the script when
it turns out to be a rule.

| What happened | Do this instead |
|---|---|
| LotKO's flat inset in the shooter lane was copied. It was there for a metal strip that we don't use | Ask what a feature is for before copying it from another machine |
| The flipper mechs were turned to clear each other, and one ended up under Shoot Again | Inserts count as obstacles from the first day, also when they are not cut yet |
| The next search turned the upper flipper's mech 30 mm through the side of the cabinet | Give a search all its walls: cabinet sides, apron, back panel |
| The magnet's coil is where the brackets of the four targets around it go. In the table there was plenty of room | VPX knows nothing below the board. Check the underside in the first draft, first where many parts are close together |
| Standup targets were only looked for with the bracket in front | Look for other mounts of a part before moving a shot |
| A real drop target bank is wider than the one in the table, and its bracket hit the posts | Compare the outside size of the real part first, then place the posts |
| The auto launch has a locating post, and neither LotKO's board nor its drawing had a hole for it | Compare the 3D part with the cuts, not only the cutout with the drawing |
| Two screws of the auto launch come up in the carved groove. Their heads were sunk below the ball, but the recesses still cut into the edge it rolls on | Look at what the ball touches, not only at what is right below it. After a new pocket, check the wood left at every screw around it |
| Posts in the table overlap: a post in VPX has no base and no T-nut | Check posts and T-nuts against each other |
| Ramps in VPX have no thickness, so a ball that just fits under one there doesn't fit in reality | Add the floor of the ramp, then measure the room under it |
| The trough's ball exit in the catalog is a guess | Read `info.txt`. "Assumed" means test print first |
| A 3D assembly with linked models also holds full copies of them | Keep it out of git, and don't publish it |
| SolidCraft can't round the edges of a groove that ends in a point | Let the cone end at a radius of 0.05 mm |
| A web address was written down from memory, and was wrong | Only link pages that were opened |
| A rollover slot from LotKO ended up in our plunger lane, where the ball is on a ramp | Take only the parts of another board that you can name a use for |
| A ball could pass beside the wire in the center orbit. The table's trigger is as wide as the lane, so it never showed there | Measure the lane at every switch, and compare with how far the wire reaches |
| A switch slot ran through an insert in the left orbit | Reserve switches and inserts of a lane together |
| The script didn't notice triggers without a real switch | A check has to cover everything the rules use, not only what the ball touches |
| The virtual plunger ramp starts above the carved groove | Lay the table's ramps over every pocket |
| A bracket in front of a stand-up target ran into the magnet's coil | Use a target with its bracket behind it (rear mount) |
| The opening for the trough was drawn around the whole chute, and left almost no wood beside the shooter lane | A chute can go in at an angle. Copy the opening of a board that has the part |
| We looked for a switch for the ball waiting at the plunger | Ask whether the mech has one built in. CAD models often leave it out |
| "Posts 07 and 08 overlap" said nothing to the person who had to decide | Show where it is on the playfield, what the ball does there, and a proposal |
| A roll-under switch was planned to hang under a beam, from two numbers in its `info.txt` | Look at the whole model: its pivot is above its plate, and its screws are on one side |
| The trough's opening was copied from a reference board, and the 3D check said for days that the chute runs into the wood. It was explained away | Believe the 3D check. A collision is solved when it is gone |
| A plastic lane guide replaced the post above the inlane, and made the outlane 7 mm narrower than in the table. Nothing complained | After placing a guide, measure the openings beside it and compare with the table |
| The captive ball had a post on each side, as the table looked better with them | Ask whether each post does something for the ball |
| Our printed lane guide was one solid block of 25 mm. It would have worked, but it is not how guides are made, and there was no place for lamps | Look at how a real machine builds a part before drawing it, also when stage 1 only prints it |
| The bearings of the flippers rose 5 mm above the thin board, so the rubbers of the bats would have been too high for the ball. No check looks at heights above the board | Look at each mech from the side: what sticks up, and at what height does it touch the ball? |
| The flipper spacers were first 12 loose pads, as a straight strip was in the way of an insert | Make one part per mech and shape it around what is in the way. Think of the person who holds it upside down with a screwdriver |
| The 3D check was called clean for the flipper spacers, but the T-nuts were not in the 3D model, so it could not see them | Say what a check does not cover. What takes room below the board belongs in the assembly |
| The lane guides were traced from the points of the virtual table, and had corners at the bends and at the round end | Draw a simple extrude new, with lines and arcs, as its own part that a person can open and change |
| The studs of the flipped right guide landed on the left side of the board: a mirrored circle in a DXF has its center at -x | After mirroring a DXF, turn its circles back to the normal side. The 3D check showed it at once |
| The posts above the inlanes stood 1.6 and 3.6 mm beside their guides, copied from a virtual table that was never symmetrical | Compare left and right of everything that comes in pairs, and compare with a real board, before copying the table |
| Four holes in the trough's bracket were taken for wood screws. They are 8-32 nuts, and the test print had holes too small for the screws | A 3.45 mm hole in a model is an 8-32 thread, 2.7 mm a 6-32 one. Compare with a board that has the part before marking screws |
| The trough's opening got two notches, one from a reference board and one from a collision with the wrong model. On the real part, nothing goes through either | With two models of one part, measure which one matches the real one before drawing around it. A real part beats a model |
| A trial with other numbers left its result in `playfield.dxf`, as `make.draw` always writes the files | After a trial, run `model.py` again, or do the trial on a copy |
| The drawing had a new problem although nobody touched the board: the part's own folder had new measurements | After an update of `pinball-hardware`, run `make.py` and read the list again |
| Every corner of a band got a star post, also at the back where nobody looks, and two of them were in the way of a target | At the back of a band use the narrow plastic post `550-5059-XX`, 15.1 mm with its ring instead of 17.8. Not a bare metal post meant for a bumper sleeve. Put the back posts in line with the others |
| "Slim posts" was read as another part than the one meant | With several slim kinds, show a picture of the one you mean before changing the CAD |
| A shop part the user dislikes, the plastic mini-post `550-5052-02`, was still used at one place | Don't use it. The metal mini-post `530-5005-00` has the same width |
| On a thin test print, the opening for the trough's exit looked 4 to 5 mm too long | The chute leans 30 degrees, so it moves 7 mm sideways through a 12 mm board. Judge a slanted part in a test piece as thick as the board. The ball rides on the chute, so the metal sets the size of the opening, not the ball |
| Taking a guide out of a lane made it too wide for its rollover wire | After every change to a guide, run `make.py` and look at the room beside the wires. The switch can move along the lane to a narrow place |
| The end of the Mana Well's machine, below the upper flipper, sent the ball straight down the middle: a short face there was turned 19 degrees too far | Every short face or corner that the ball can hit aims somewhere. Fire a fan of balls at it, look where they come back at the flippers, and turn the face until they land on a flipper |
| A block of the virtual table went into the CAD with its own outline, and ran through the two targets in front of it | A target needs room behind it, to bend back when it is hit: about 3 mm. Cut the block around it, and keep the side that the ball comes back from |
| The switch behind the drop targets fitted on the drawing, but its lower end ran into their frame, 40 mm below the board | A drawing from above is only the first check. Look at the depth of each part too, and lean a blade switch back when something is below it |
| The kicking target stood with its back to the player. Every check was clean, as they only look at room, and the picture was called right | For every part with a front, compare its direction with the table's: where does the ball come from? Look at the picture with only that question |
| The hood of the mine was a bent sheet, because one curved shape had done badly in the simulation. That one had a short hole. An even arc holds better than any straight plate | Don't reject a whole kind of shape after one bad example. Change one size at a time |
| The rebound block was to be held by wood screws from below, but those marks are not drilled, so nothing could go through the board into it | For each part on top of the board, name the screw, the hole and the nut. The nut needs its room below too, beside the brackets there |
| The hood and the subway of the mine were checked for fit and for the path of the ball, but not for strength. The owner saw at once that the hood would snap at its base, and that the subway would split between its layers | Look at every part that a ball hits as someone who wants to break it: thin foot, sharp corner, layers. See "Printed parts that a ball hits" |
| After that, the parts of the mine were made much heavier than a test needs: solid blocks, 13 mm walls and twelve long screws, without asking how long they have to last | Ask for the lifetime first. For stage 1 it is about 50 games in a month. Stop when the calculation says that is safe, and count the plastic and screws too |
