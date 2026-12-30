# Parts of the machine

The master list: every part that a real Violet Core needs, how many, and where it comes from. It says nothing about what somebody already has or has ordered.

    uv run ../pinball-hardware/tools/playfield/bom.py

This counts the parts in the drawing again, writes the column Need of the first two tables, and says what changed. A new part gets a row, and a part that is no longer in the drawing loses its row. Need is exactly what the drawing has, without spares.

The parts that say "we print it" come together in one folder, `dist/prints`, turned the way they lie on the printer:

    uv run ../pinball-hardware/tools/playfield/prints.py

## On the playfield

| Part | What | Need | Shop | Notes |
|---|---|---|---|---|
| `A-15205-L-2` | [Flipper assembly, left](https://www.pinballlife.com/full-left-flipper-assembly-for-williamsbally-machines-from-021992-to-101998.html) | 1 | Pinball Life | Coil: `FL-11629` (blue), closest to how the table plays. It has a normally open end of stroke switch, `SW-1A-194` |
| `A-15205-R-2` | [Flipper assembly, right](https://www.pinballlife.com/full-right-flipper-assembly-for-williamsbally-machines-from-021992-to-101998-copy.html) | 2 | Pinball Life | One is the upper flipper. The same coil and switch as the left one |
| `515-5133-06-06` | [Flipper bat, 3 in](https://www.pinballlife.com/flipper-bat-and-shaft-assemblies-no-logo.html) | 3 | Pinball Life | Yellow; `-08-06` is white. The page doesn't mention a rubber, so that is a part of its own, `flipper rubber` |
| `PBL-5849-01` | [Slingshot assembly](https://www.pinballlife.com/slingshot-assembly.html) | 2 | Pinball Life | |
| `WPC-trough` | [Ball trough `A-19963-1`, 6 balls](https://www.pinballlife.com/williamsbally-ball-trough-assembly-unpopulated.html) | 1 | Pinball Life | Sold without coil and opto boards. The page does not say what is missing. With coil, plunger and Williams optos it is $119.95 ([A-19963-1](https://www.pinballlife.com/williamsbally-ball-trough-assembly-populated-21860.html)). FAST's own opto boards replace those optos |
| `500-9818-02` | [Auto launch](https://www.pinballlife.com/mm5/merchant.mvc?Screen=PROD&Product_Code=500-9818-02) | 1 | Pinball Life | **Not `-01`:** the shop says that one lacks the two mounting tabs, and the drawing is for `-02` |
| `PBL-100-0033-00` | [Hoist: scoop with open back](https://www.pinballlife.com/scoop-weldment-assembly-with-open-back.html) | 1 | Pinball Life | Comes with a 23-800 coil and optos, without the wiring harness |
| `PBL-100-0078-00` | [D-I-G: 3-bank drop targets](https://www.pinballlife.com/3-bank-drop-target-assembly-with-frosted-drop-targets.html) | 1 | Pinball Life | |
| `PBL-100-0007-00` | [Mana Well magnet](https://www.pinballlife.com/complete-under-playfield-magnet-assembly.html) | 1 | Pinball Life | |
| `rear-target-1in` | [Mana Well targets, 1 in square, flat](https://www.pinballlife.com/data-eastsegastern-1-blue-square-target-switch.html) | 4 | Pinball Life | `515-5162-XX`, here in blue. Needs the bracket `535-6896-00` behind it. **Buy one set first,** and check it in the small test print. Not the "3D/deep" ones like `A-21576-11`: those are thicker than the drawing. Or a face of our own on the [switch without a face](https://www.pinballlife.com/target-switch-no-target-face.html), see [QUESTIONS.md](QUESTIONS.md) |
| `A-18530` | [Stand-up target, thin oblong](https://www.pinballlife.com/williamsbally-oblong-stand-up-targets.html) | 3 | Pinball Life | One behind the captive ball, two in place of the ore cart wheels |
| `PBL-100-0215-00-71` | [Stand-up target, 1 in square](https://www.pinballlife.com/anti-sway-1-frosted-3-ddeep-square-stand-up-target-assembly-with-diode.html) | 2 | Pinball Life | One below the center crystal. One stands in for the kicking target in stage 1 |
| `18-7002-0X` | [Opto spinner, Jersey Jack](https://www.pinballlife.com/jersey-jack-pinball-opto-spinner-assembly.html) | 2 | Pinball Life | |
| `SP-SW-002` | [Rollover switch with bracket](https://www.pinballlife.com/rollover-switch-with-mounting-bracket.html) | 8 | Pinball Life | |
| `lane-guide` | Lane guide | 2 | we print it | Printed first, later 0.074 in stainless |
| `lane-plastic` | Plastic over the lane guide | 2 | we make it | 0.118 in acrylic |
| `lane-guide-spacer` | Spacer below and above the lane guide | 16 | we print it | |
| `flipper-spacer` | Spacer below the board, one per flipper | 3 | we print it | |
| `180-5054-00` | [Blade switch behind the rubber of D-I-G](https://www.marcospecialties.com/pinball-parts/180-5054-00) | 1 | Marco | The same switch as in the kicking target. Pinball Life has it too |
| `rubber-switch-bracket` | Bracket of that switch | 1 | we make it | Bent sheet, 1.5 mm. Or printed first. A ready-made one to compare it with: [01-12345](https://www.pinballlife.com/switch-bracket-for-sling-shot-and-target-switches.html) |
| `entry-chute` | Mine shaft: subway below the hole | 1 | we print it | Open side up, no supports. Try it with a ball first |
| `entry-hood` | Mine shaft: block with canopy and side walls | 1 | we print it | Upside down, no supports |
| `rebound-block` | Rebound block beside the clear ramp | 1 | we print it | Two 6-32 screws from above |
| `turn-hood` | Mine shaft: hood that turns the ball onto the wireform | 1 | we print it | |
| `corner-ramp` | Ramp in the back left corner | 1 | we print it | Two wood screws from above and an M3 from below. Three M3 inserts |
| `hex-6-32-ff-1.25in` | [Hex spacer 1-1/4 in, 6-32, female on both ends](https://www.pinballlife.com/metal-hex-spacers-1-1-78-6-32-thread-femalefemale.html) | 3 | Pinball Life | Choose 1-1/4 in on the page. Two below the loop ball path, one below the left one |
| `loop-ball-path` | Ball path from the corner ramp, over the upper loop | 1 | we print it | On two hex spacers |
| `500-5329-03` | [Playfield support pin](https://www.pinballlife.com/stern-playfield-pivot-bracket-500-5329-03.html) | 2 | Pinball Life | Below the board, left and right. The pins rest in `535-5989-00` and `535-5990-00` on the sides of the cabinet |
| `535-5988-01` | [Rear slide](https://www.pinballlife.com/stern-edge-slide-bracket.html) | 2 | Pinball Life | Below the back corners of the board, with the rolled end up around the edge |
| `helix-ball-path` | Ball path from the helix ramp to the upper flipper | 1 | we print it | Two screws into the ramp, and a hex spacer of 1-1/8 in that stands on the right orbit's guide |
| `helix-ramp` | Ramp behind the right crystal spire | 1 | we print it | Two wood screws from above and an M3 from below. Three M3 inserts |
| `hex-6-32-ff-1.125in` | [Hex spacer 1-1/8 in, 6-32, female on both ends](https://www.pinballlife.com/metal-hex-spacers-1-1-78-6-32-thread-femalefemale.html) | 1 | Pinball Life | Choose 1-1/8 in on the page. Below the ball path of the helix ramp, on a foot of the right orbit's guide |
| `left-ball-path` | Ball path from the left ramp, along the back to the right helix ramp | 1 | we print it | 358 mm long: fits both printers when turned about 45 degrees. On two hex spacers, 1-3/8 in at the back and 1-1/4 in |
| `left-ramp` | Ramp from the upper flipper, behind the corner ramp | 1 | we print it | Three wood screws from above. Two M3 inserts |
| `plunge-ramp` | Ramp in the plunger lane, front half | 1 | we print it | 297 mm long. Four #6 countersunk wood screws through its floor (the front two 1/2 in, the other two 3/4 in) and two M3 from below. Two M3 inserts |
| `plunge-top` | Ramp in the plunger lane, back half | 1 | we print it | On four 5/8 in spacers, countersunk screws through its floor |
| `return-ball-path` | Ball path from the return ramp to the right inlane | 1 | we print it | On star posts 04 and 14 |
| `return-ramp` | Ramp around the Mana Well, from the right flipper | 1 | we print it | Two wood screws from above and an M3 from below. Three M3 inserts |
| `left-orbit-inside` | Guide on the inside of the left orbit, with a wall of the captive ball | 1 | we print it | Three wood screws with washers in slots, two M3 from below. Two M3 inserts |
| `left-orbit-outside` | Guide on the outside of the left orbit | 1 | we print it | 297 mm long. Three wood screws with washers in slots, one M3 with a wide washer from below. One M3 insert |
| `center-crystal-left` | Left wall of the ball lock's lane, and the back of the center crystal | 1 | we print it | Two wood screws with washers in slots |
| `center-crystal-right` | Right wall of the ball lock's lane, up to the kicking target | 1 | we print it | Two wood screws with washers in slots |
| `loop-entry` | Guide from the kicking target to the upright of the center spinner | 1 | we print it | Two wood screws with washers in slots |
| `mine-back` | Guide behind the mine | 1 | we print it | A wood screw with a washer in a slot, and an M3 from below. An M3 insert |
| `mine-left` | Left wall of the mine's lane and right wall of the captive ball's | 1 | we print it | Two M3 from below. Two M3 inserts |
| `plunger-lane-divider` | Wall between the plunger lane and the right outlane | 1 | we print it | Four M3 with wide washers from below. Four M3 inserts |
| `right-crystal` | Guide around the right crystal, inside of the right orbit | 1 | we print it | Three wood screws with washers in slots |
| `drain-left` | Guide from the left rail to the trough, below the apron | 1 | we print it | 258 mm long. Four wood screws with washers in slots |
| `drain-right` | Guide around the right end of the trough's opening, to the plunger lane divider | 1 | we print it | Five wood screws with washers in slots |
| `right-orbit-outside` | Guide on the outside of the right orbit | 1 | we print it | 307 mm long and 50 high: fits both printers when turned about 45 degrees. Three wood screws with washers in slots, and the screw below the helix ball path's spacer |
| `top-lane-inside` | Guide on the inside of the top lane | 1 | we print it | Four wood screws with washers in slots |
| `top-lane-outside` | Guide on the outside of the top lane | 1 | we print it | 260 x 222 mm. Three wood screws with washers in slots, two M3 with wide washers from below. Two M3 inserts |
| `mine-ball-path` | Ball path from the mine to the left inlane, lower half | 1 | we print it | On posts 01 and 10, on a 1-1/2 in spacer, and on the end of the upper half. 320 mm long: fits both printers when turned about 45 degrees |
| `mine-ball-path-top` | Ball path from the mine to the left inlane, upper half | 1 | we print it | Three 1-3/8 in spacers, countersunk screws through the floor. The third goes through the lower half too |
| `hex-6-32-ff-1.375in` | [Hex spacer 1-3/8 in, 6-32, female on both ends](https://www.pinballlife.com/metal-hex-spacers-1-1-78-6-32-thread-femalefemale.html) | 4 | Pinball Life | Choose 1-3/8 in on the page. One below the left ball path, at the back. Three below the return of the mine |
| `post-spacer-star` | Loose spacer between the stud of a star post and a ball path, 8.1 mm | 4 | we print it | As wide as the star post, 14 mm. For posts 01, 04, 10 and 14 |
| `hex-6-32-ff-1.5in` | [Hex spacer 1-1/2 in, 6-32, female on both ends](https://www.pinballlife.com/metal-hex-spacers-1-1-78-6-32-thread-femalefemale.html) | 1 | Pinball Life | Choose 1-1/2 in on the page. Below the lower half of the mine's ball path, behind the left targets |
| `ore-cart-base` | Stand-in for the ore cart: base, all that a ball can hit | 1 | we print it | Two 6-32 screws from above. Two M3 inserts in its top |
| `ore-cart-tub` | Stand-in for the ore cart: tub | 1 | we print it | Two M3 x 10 screws through its floor |
| `hex-6-32-ff-0.625in` | [Hex spacer 5/8 in, 6-32, female on both ends](https://www.pinballlife.com/metal-hex-spacers-14-78-6-32-thread-femalefemale.html) | 4 | Pinball Life | Choose 5/8 in on the page. Below the back half of the plunger lane's ramp |
| `535-8385-00` | [Playfield hanger bracket](https://www.pinballlife.com/stern-playfield-hanger-bracket.html) | 2 | Pinball Life | On top of the board at the front, hook up. Hooks over the cabinet below the lockdown bar |
| `loose-pin` | Ball lock in stage 1: steel rod, 9/32 in, 45 mm long, with a point | 2 | we make it | Put in by hand from above, in holes of 7.5 mm in the holder |
| `pin-holder` | Ball lock in stage 1: holder for the two loose pins, below the board | 1 | we print it | Three wood screws from below. Comes off when Stern's lock goes in |
| `board-spacer-10` | Spacer between a control board and the playfield, 10 mm | 45 | we print it | One on each screw. Stage 1 needs two less: the top driver breakout comes later |
| `board-bracket` | Bracket for a control board on its edge | 2 | we print it | For the bottom 3208. Two wood screws and two M3 in heat-set inserts each. Prints on its side |
| `515-6556-03` | [Roll-under switch, plunger lane and left ramp](https://www.pinballlife.com/stern-ball-gate-switch-assembly.html) | 2 | Pinball Life | On posts that are printed with their ball paths. Two M3 x 10 with washers each |

## Hardware

| Part | What | Need | Shop | Notes |
|---|---|---|---|---|
| `03-8319-13` | [Star post, 1-1/16 in](https://www.pinballlife.com/plastic-translucent-star-posts-1-116-tall.html) | 10 | Pinball Life | Clear. Teal is `03-8319-25` |
| `550-5059-XX` | [Narrow plastic post, 1-1/16 in](https://www.pinballlife.com/data-eastsegastern-narrow-plastic-post-1-116-tall.html) | 9 | Pinball Life | XX is the color |
| `530-5005-00` | [Metal mini-post, 10-32](https://www.pinballlife.com/1-78-tall-metal-post-with-10-32-threaded-base-15430.html) | 6 | Pinball Life | 1-7/8 in long with its thread |
| `530-5332-01` | [Metal post for a bumper sleeve](https://www.pinballlife.com/2-14-tall-metal-post-with-threaded-base-and-female-threaded-top.html) | 2 | Pinball Life | |
| `515-1935-00` | [Newton ball](https://www.pinballlife.com/stern-newton-ball.html) | 1 | Pinball Life | |
| `23-6556` | [Post sleeve, 1-1/16 in, PerfectPlay](https://www.pinballlife.com/perfectplay-1-116-willamsbally-compatible-rubber-post-sleeve.html) | 2 | Pinball Life | `PBL-700-0025-00-XX`, XX is the color. Not the tapered one for Stern |
| `530-5012-02` | [Post stud, 6-32 both ends](https://www.pinballlife.com/machine-poststud-530-5012-02.html) | 23 | Pinball Life | For all other plastic posts, and for the lane guides |
| `t-nut-6-32` | T-nut, 6-32 | 27 | | Check its size against the drawing before ordering |
| `237-5957-00` | [Twist screw, 6-32 x 1-1/4 in](https://www.pinballlife.com/237-5957-00) | 10 | Pinball Life | Auto launch, slings, and two for the drop targets |
| `6-32 nut` | Nut, 6-32 | 26 | | On the twist screws, and on top of the lane guide plastic |
| `10-32 nut and washer` | Nut and washer, 10-32 | 9 | | Below the metal posts and the Newton ball |
| `#6 x 5/8 in wood screw` | Wood screw for the flippers | 24 | | Longer than usual, for the 5 mm spacer |
| `wood screw, other mechs` | Wood screws for the other mechs | 130 | | Sizes still to be chosen, see which come with the mechs |
| `#6 washer` | Washer for the rebound block, the ore cart, the spacers of the ball paths and the slots of the guides, 9.5 mm wide | 63 | | |
| `6-32 x 1-3/4 in screw` | Machine screw, pan head, for the rebound block and the ore cart | 4 | hardware store | |
| `6-32 x 2-1/2 in screw` | Machine screw, pan head, for the mine: through entry, board and subway | 4 | hardware store | |
| `M3 insert` | Heat-set insert, M3, for the mine, the ramps, the guides, the ore cart and the 3208's brackets | 41 | | Hole in the prints: 4.0 mm wide, 6 deep in the mine, 8 in the ramps and the guides. At most 6 mm long. |
| `M3 x 35 screw` | Socket head, 4 in the subway and 2 in the hood over the shaft. They hold the layers together | 6 | | |
| `6-32 x 1/2 in screw` | Machine screw, pan head, from above into the spacers of the ball paths | 4 | | |
| `6-32 x 3/4 in screw, ramp` | Machine screw, pan head, from below the board into the spacers of the ramps and ball paths | 12 | | |
| `M3 x 10 countersunk screw` | Hold the ball paths to their ramps | 8 | | |
| `M3 x 20 screw` | Socket head, with a washer: from below the board into the ramps and guides | 17 | | 2.5 mm hex key. For a 12 mm board, up to 12.7 |
| `535-1362-00` | [Side rail](https://www.marcospecialties.com/pinball-parts/535-1362-00) | 2 | Marco | On the board, flush with its sides and back. Five screws each, from below through slots |
| `backboard` | Backboard, 475.4 x 191.2 mm | 1 | we make it | From the same plywood as the playfield. How it is screwed on is still open |
| `6-32 x 1/2 in countersunk screw` | From above into the back spacer of the left ball path, and the three of the mine's | 9 | | From above into the back spacer of the left ball path, the mine's four, and the four of the plunger lane |
| `M3 x 10 screw` | Socket head: two hold the tub of the ore cart, four the 3208 in its brackets | 10 | | |
| `M3 wide washer` | 9 mm wide, below the 5.5 mm hole of a guide that can move | 7 | | |
| `530-5008-00` | [Post stud, 6-32 below and 8-32 x 5/8 in on top](https://www.pinballlife.com/machine-poststud-530-5008-00.html) | 4 | Pinball Life | For the four posts that carry a ball path: 01, 04, 10 and 14 |
| `nut-8-32` | Nut, 8-32, 3.2 mm high | 8 | hardware store | Four on top of those studs, where a lock nut is too high. Four below the hangers |
| `M3 washer` | Plain washer, 7 mm wide | 18 | | Below the M3 x 20 screws, where the hole is 3.4 mm, and on the 3208 |
| `6-32 x 1 in screw, ramp` | Machine screw, pan head, from below the board, through the foot of the right orbit's guide into the spacer of the helix ball path | 1 | | |
| `#8 washer` | Washer below the board, on the screws of the hangers, 9.5 mm wide | 4 | hardware store | |
| `8-32 x 1 in screw` | Machine screw, pan head, from above through the hangers and the board | 4 | hardware store | For a 12 mm board. The plate of a hanger is 6.2 mm thick |
| `#6 x 1/2 in wood screw` | Pan head, in the feet of the 3208's brackets | 4 | hardware store | 8 mm goes in the wood |
| `#6 x 3/4 in wood screw` | Pan head, holds a control board on its 10 mm spacers | 45 | hardware store | 7 mm goes in the wood |
| `#6 x 1 in countersunk wood screw` | For the side rails, where a mech goes over the screw | 3 | hardware store | Marco has a #6 for the rails too, `232-5011-00`. Sink the head by hand, and put these in before the auto launch and the rear slides |
| `#6 x 1 in wood screw` | Pan head, with a washer, for the side rails | 7 | hardware store | 12 mm goes in the rail. Drill the rail first |

## Coil of the trough

The trough is sold as unpopulated, and the shop doesn't say what is missing. Look first which of these it already has. From the parts lists of Williams' games with an A-19963-1. Not counted by the script.

| Part | What | Need | Shop | Notes |
|---|---|---|---|---|
| `AE-26-1500` | [Coil](https://www.pinballlife.com/williamsbally-ae-26-1500-coil.html) | 1 | Pinball Life | The page mentions no diode |
| `01-11586` | [Mounting bracket of the coil](https://www.pinballlife.com/ball-trough-coil-mounting-bracket.html) | 1 | Pinball Life | |
| `A-6306-2` | [Plunger](https://www.pinballlife.com/williamsbally-bell-armature-plunger-assembly-a-6306-2.html) | 1 | Pinball Life | |
| `01-8-508-T` | [Retaining bracket of the coil](https://www.pinballlife.com/coil-retaining-bracket.html) | 1 | Pinball Life | Sold as `535-5203-03`, the same one as in the kicking target |
| `03-7067-5` | [Coil sleeve, 2-1/16 in](https://www.pinballlife.com/2-116-flanged-coil-sleeve.html) | 1 | Pinball Life | Sold as `03-7067-3` |
| `10-135` | [Spring of the plunger](https://www.pinballlife.com/pop-bumper-spring-large.html) | 1 | Pinball Life | |

## Kicking target, after stage 1

Stage 1 has a plain stand-up target there. Get the parts along with those of stage 1, so that the real one can be measured and drawn.

Stern's `500-6414-00-68`, built from parts. Not counted by the script. Why these parts: [QUESTIONS.md](QUESTIONS.md).

| Part | What | Need | Shop | Notes |
|---|---|---|---|---|
| `535-8642-00` | [Housing](https://www.marcospecialties.com/pinball-parts/535-8642-00) | 1 | Marco | Measure it for the cam |
| `535-8641-00` | [Target arm](https://www.marcospecialties.com/pinball-parts/535-8641-00) | 1 | Marco | Measure it for the cam |
| `A-17808` | [Bracket with coil stop](https://www.marcospecialties.com/pinball-parts/A-17808) | 1 | Marco | For `515-6435-00` |
| `535-5203-03` | [Coil retaining bracket](https://www.marcospecialties.com/pinball-parts/535-5203-03) | 1 | Marco | |
| `23-700` | [Coil](https://www.pinballlife.com/stern-090-5022-ot23-700-coil.html) | 1 | Pinball Life | Sold as `090-5022-OT/23-700`, for `090-5022-00T` |
| `545-5031-00` | [Coil sleeve, 1-3/4 in](https://www.marcospecialties.com/pinball-parts/03-7066) | 1 | Marco | Marco sells it as `03-7066` |
| `A-8050` | [Plunger and link, 2-1/4 in](https://www.marcospecialties.com/pinball-parts/A-8050) | 1 | Marco | For `515-5338-03-68` |
| `266-5020-00` | [Spring](https://www.marcospecialties.com/pinball-parts/266-5020-00) | 1 | Marco | |
| `180-5054-00` | [Blade switch](https://www.pinballlife.com/data-eastsegastern-slingshot-leaf-switch.html) | 1 | Pinball Life | A second one, besides the one behind D-I-G. Marco has it too |
| `270-5001-00` | [Retaining ring, 3/16 in shaft](https://www.marcospecialties.com/pinball-parts/20-8712-18) | 2 | Marco | Marco sells it as `20-8712-18` |
| `270-5002-00` | [Retaining ring, 1/4 in shaft](https://www.marcospecialties.com/pinball-parts/20-8712-25) | 1 | Marco | Marco sells it as `20-8712-25` |
| `Heyco 2010` | [Bushing, 3/16 in inside, for a 5/16 in hole](https://azcus.digikey.com/en/products/detail/heyco-products-corporation/2010/15907071) | 1 | Digi-Key | For `545-5948-00` |
| `8-32 x 1/4 in screw` | Machine screw with lock washer | 2 | hardware store | For `232-5300-00` |
| `6-32 x 3/4 in screw` | Machine screw with locknut | 2 | hardware store | For `237-5976-04` |
| `cam` | Cam, `515-7062-00` | 1 | we make it | After measuring. A printed one first |
| `shaft` | Shaft, 3/16 in, `530-5557-00` | 1 | we make it | After measuring |
| `switch plate` | Switch plate, `535-5045-00` | 1 | we make it | Flat, two holes 9.16 mm apart |

## Not in the drawing yet

These are known, but the script can't count them. Plastics, wiring, the ore cart, guides and the cabinet still come on top of this.

| Part | What | Need | Shop | Notes |
|---|---|---|---|---|
| `ball` | [Pinball, 1-1/16 in](https://www.pinballlife.com/1-116-pinball-standard-size.html) | 7 | Pinball Life | Six in the trough, one captive |
| `rubber 2-3/4 in` | [Rubber ring, PerfectPlay](https://www.pinballlife.com/PBL-700-0017-00-XX) | 3 | Pinball Life | Posts 01 to 03 and 04 to 06, and 11 to 14: 16% stretch |
| `rubber 2-1/2 in` | [Rubber ring, PerfectPlay](https://www.pinballlife.com/perfectplay-2-12-silicone-rubber-ring.html) | 1 | Pinball Life | Posts 07 to 10: 17% stretch. A ring of 2-3/4 in would be loose there, at 7% |
| `rubber 2 in` | [Rubber ring, PerfectPlay](https://www.pinballlife.com/perfectplay-2-silicone-rubber-ring.html) | 1 | Pinball Life | Behind D-I-G: tight, at 23% stretch. 2-1/4 in would be 10%, but PerfectPlay doesn't have that size |
| `rubber 1-3/4 in` | [Rubber ring, PerfectPlay](https://www.pinballlife.com/perfectplay-1-34-silicone-rubber-ring-21485.html) | 1 | Pinball Life | Behind the upper flipper: 10% stretch |
| `rubber 7/16 in` | [Small ring for the mini-posts, 7/16 in outside, PerfectPlay](https://www.pinballlife.com/perfectplay-716-od-silicone-mini-post-rubber.html) | 6 | Pinball Life | The shop names this one by its outside |
| `flipper rubber` | [Flipper rubber, 1-1/2 in, PerfectPlay](https://www.pinballlife.com/perfectplay-silicone-flipper-rubber-standard-size.html) | 3 | Pinball Life | Standard size, for the 3 in bats |
| `535-6896-00` | [Bracket for a stand-up target](https://www.pinballlife.com/data-eastsegastern-standup-target-mounting-bracket.html) | 4 | Pinball Life | Behind the Mana Well targets |
| `1N4004` | Diode, 1N4001, 1N4004 or 1N4007 | 20 | | **FAST wants one on every coil and magnet,** stripe to the lug with the 48 V wire. Many coils come with them: count what is missing |
| `PETG 1 kg` | Filament for all printed parts: 1.64 kg without supports or failed prints | 2 | | |
| `511-6770-00` | [Stern ball lock with latch](https://www.pinballlife.com/stern-ball-lock-assembly-20104.html), later | 1 | Pinball Life | Its holes are already in the board. Marco sells it too |

## Control boards

Which switch and coil goes where, and how they are wired: [BOARDS.md](BOARDS.md). The last three are for stage 2.

| Part | What | Need | Shop | Notes |
|---|---|---|---|---|
| `FP-CPU-2000` | Neuron controller | 1 | FAST | |
| `FP-I/O-0024` | Cabinet I/O board | 1 | FAST | |
| `FP-I/O-3208` | Board for 32 switches and 8 coils: bottom and top | 2 | FAST | |
| `FP-I/O-0804` | [Board for 8 switches and 4 coils](https://shop.fastpinball.com/product/fp-io-0804/2): left | 1 | FAST | |
| `trough opto board` | [Opto boards for the Williams trough](https://shop.fastpinball.com/product/fast-trough-opto-emitter-detector-boardset/34), `FP-AUX-0001` and `FP-AUX-0002` | 1 | FAST | The pair |
| `FP-PWR-0030` | [Playfield interchange board](https://shop.fastpinball.com/product/fast-playfield-interchange-board/50) | 1 | FAST | All power and the network come in here, so the playfield swaps with LotKO's by a few plugs |
| `FP-PWR-0881` | [Snubber board for 4 coils](https://shop.fastpinball.com/product/fast-snubber-board-4-driver-2-snubber-/59) | 1 | FAST | Only for the Mana Well magnet |
| `NB-SW4-1` | Our switch breakout, 4 switches | 9 | JLCPCB | All in stage 1. Not tested yet |
| `NB-DR4-1` | Our driver breakout, 4 coils | 4 | JLCPCB | Three in stage 1. Not tested yet |
| `FP-AUX-040` | 4-channel opto driver, 12 V | 1 | FAST | For the hoist and both spinners |
| `FP-EXP-0081` | Lamp board, 256 lamps | 1 | FAST | Stage 2 |
| `FP-EXP-0051` | Motor board, 2 DC motors and 128 lamps | 1 | FAST | Stage 2, for the pulley of the head frame |
| `head frame motor` | Geared DC motor for that pulley | 1 | | Stage 2. First ask FAST what the board can drive |

## Connectors and wire

Worked out by hand for the whole game, from [BOARDS.md](BOARDS.md) and the cables of [WIRING.md](WIRING.md). The controller, the cabinet's boards and the lamps are not in it.
All from DigiKey, none from FAST. The cables of the switch breakouts are bought with their plug on. **Don't order the Molex housings and crimps** unless those cables turn out to be no good.

| Part | What | Need | Shop | Notes |
|---|---|---|---|---|
| `22-27-2051` | Molex KK 254, 5 pins, on the board | 9 | DigiKey | Input of each switch breakout |
| `22-27-2021` | The same, 2 pins | 36 | DigiKey | Its four outputs |
| `22-01-3057` | Housing for it, 5 pins | 9 | DigiKey | Not needed with bought cables |
| `22-01-3027` | Housing for it, 2 pins | 36 | DigiKey | Not needed with bought cables. Stage 1 uses 31, the whole game 35 |
| `08-50-0114` | Crimp for both, 22 to 30 AWG | 130 | DigiKey | Not needed with bought cables. Stage 1 uses 107. DigiKey marks it obsolete and offers `08-50-0160`: same series, same wire |
| `KK 254 cable, 2 pins, 30 cm` | [Plug at one end, bare wire at the other, 22 AWG](https://keszoox.com/products/molex-kk254-2-54mm-kf2510-2-12pin-single-head-cable-22awg-ul1007) | 36 | Keszoox | Switch breakouts to switches. Stage 1 uses 30. It must say KK 254 or KF2510, not TJC8A: that is another plug. Lengths: [WIRING.md](WIRING.md) |
| `KK 254 cable, 2 pins, 40 cm` | The same, longer | 3 | Keszoox | Stage 1 uses 1: upper loop. Later the diverter's target |
| `KK 254 cable, 5 pins, 50 cm` | The same, 5 pins | 8 | Keszoox | FAST's boards to switch breakouts. Stage 1 uses 7 |
| `KK 254 cable, 5 pins, 80 cm` | The same, longer | 2 | Keszoox | Mana Well and lower left. 60 cm is just enough for them |
| `640445-4` | TE MTA-156, 4 pins, on the board | 4 | DigiKey | Drivers of each driver breakout. Stage 1: 3 |
| `640445-3` | The same, 3 pins | 5 | DigiKey | 48 V. Two on the left board, for the cable to the top one. Stage 1: 3 |
| `640445-2` | The same, 2 pins | 16 | DigiKey | Coils. Stage 1: 12 |
| `3-770476-1` | Crimp for every 0.156 plug, TE, 18 to 24 AWG, tin | 120 | DigiKey | Stage 1 uses 75. `770476-1`, the one on FAST's own list, is the same with tin-lead |
| `1-770849-2` | Housing 0.156 in, 12 pins | 2 | DigiKey | Coils of the two 3208 |
| `770849-7` | Housing 0.156 in, 7 pins | 2 | DigiKey | One at the 0804, one at the snubber board |
| `770849-4` | Housing 0.156 in, 4 pins | 9 | DigiKey | Four at the interchange board, one at the snubber board and at each driver breakout. Stage 1: 8 |
| `770849-3` | Housing 0.156 in, 3 pins | 5 | DigiKey | 48 V at the driver breakouts. Stage 1: 3 |
| `770849-2` | Housing 0.156 in, 2 pins | 16 | DigiKey | Coils: two for a flipper. Stage 1: 13 |
| `1375819-1` | Crimp for 0.100 plugs of TE, 22 to 26 AWG | 100 | DigiKey | At FAST's boards. Stage 1 uses 83 |
| `1-1375820-1` | Housing 0.100 in, 11 pins | 7 | DigiKey | Switches: three on the bottom 3208, two on the top one, one on the 0804, one on the detector of the trough |
| `1375820-3` | Housing 0.100 in, 3 pins | 5 | DigiKey | 12 V for the trough, the opto driver and D-I-G. Which plug D-I-G has itself is not known yet |
| `1375820-2` | Housing 0.100 in, 2 pins | 5 | DigiKey | Lamps of the optos, and the switch in the shooter lane. Stage 1: 4 |
| `network cable` | Network cable (RJ-45), 2 ft | 2 | any | Bottom to left, top to interchange |
| `network cable, 3 ft` | The same, 3 ft | 1 | any | Left to top |
| `network cable, long` | The same, 5 ft | 1 | any | Interchange to the bottom 3208 |
| `wire 18 blue` | Wire, 18 AWG stranded copper, 48 V | 50 ft | | Stage 1: about 32 |
| `wire 18 white` | The same, from drivers to coils, white or gray | 55 ft | | Stage 1: about 47 |
| `wire 18 black` | The same, ground of the drivers | 50 ft | | Stage 1: about 28 |
| `wire 22 orange` | Wire, 22 AWG stranded copper, switches | 35 ft | | For the trough and the launch switch: about 20 ft. The rest are bought cables. All by hand it is 140 ft |
| `wire 22 purple` | The same, ground of the switches | 5 ft | | The same: about 3 ft. All by hand it is 55 ft |
| `wire 22 yellow` | The same, 12 V for the optos | 25 ft | | Stage 1: about 18 |
| `wire 22 black` | The same, ground of that 12 V | 25 ft | | Stage 1: about 18 |
| `cable clamp` | Nylon clamp with a screw hole, or a saddle for cable ties | 110 | | One every 10 cm. The thickest bundle is about 11 mm |

No copper-clad aluminum (CCA). The lengths are those of the cables in WIRING.md, with 20% on top. The colors are [FAST's](https://fastpinball.com/wiring/standards/).
