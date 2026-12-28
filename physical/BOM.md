# Parts to get

What a real Violet Core needs, and how much of it is in the bin. The bin holds only parts for this machine. Change this list by hand, or ask Claude to.

| Status | Means |
|---|---|
| `needed` | Still to buy or make |
| `in cart` | In a shop's cart, not paid yet |
| `ordered` | Paid, on its way |
| `on hand` | We have it, but it is not in the bin: in storage, in the office, in another machine. Where it is goes in the notes |
| `in bin` | All of them are in the bin for Violet Core. Done |

**In bin** is how many lie in the bin now. The status is about the ones that are not in there yet: need 15, in bin 6, `ordered` means that 9 are on their way.

This counts the parts in the drawing again, and says what is on hand but not in the bin, and where a status and a number don't agree:

    uv run physical/bom.py

It only writes the column Need of the first two tables. A part that is no longer in the drawing gets a 0 and stays in the list, in case it was ordered.
Need is exactly what the drawing has, without spares.

## On the playfield

| Part | What | Need | In bin | Status | Price | Shop | Notes |
|---|---|---|---|---|---|---|---|
| `A-15205-L-2` | [Flipper assembly, left](https://www.pinballlife.com/full-left-flipper-assembly-for-williamsbally-machines-from-021992-to-101998.html) | 1 | 0 | needed | | | |
| `A-15205-R-2` | [Flipper assembly, right](https://www.pinballlife.com/full-right-flipper-assembly-for-williamsbally-machines-from-021992-to-101998-copy.html) | 2 | 0 | needed | | | One is the upper flipper |
| `515-5133-06-06` | [Flipper bat, 3 in, with rubber](https://www.pinballlife.com/flipper-bat-and-shaft-assemblies-no-logo.html) | 3 | 0 | needed | | | Yellow; `-08-06` is white |
| `PBL-5849-01` | [Slingshot assembly](https://www.pinballlife.com/slingshot-assembly.html) | 2 | 0 | on hand | | | In the office |
| `WPC-trough` | [Ball trough `A-19963-1`, 6 balls](https://www.pinballlife.com/williamsbally-ball-trough-assembly-unpopulated.html) | 1 | 0 | needed | | | Sold without coil and opto boards |
| `500-9818-02` | [Auto launch](https://www.pinballlife.com/stern-auto-launch-assembly.html) | 1 | 0 | needed | | | |
| `PBL-100-0033-00` | [Hoist: scoop with open back](https://www.pinballlife.com/scoop-weldment-assembly-with-open-back.html) | 1 | 0 | needed | | | |
| `PBL-100-0078-00` | [D-I-G: 3-bank drop targets](https://www.pinballlife.com/3-bank-drop-target-assembly-with-frosted-drop-targets.html) | 1 | 0 | needed | | | |
| `PBL-100-0007-00` | Mana Well magnet | 1 | 0 | on hand | | | In the office |
| `rear-target-1in` | Mana Well targets, 1 in, bracket behind the target | 4 | 0 | needed | | | Cutout fits. Part number still to be found |
| `A-18530` | [Stand-up target, thin oblong](https://www.pinballlife.com/williamsbally-oblong-stand-up-targets.html) | 3 | 0 | needed | | | One behind the captive ball, two in place of the ore cart wheels |
| `PBL-100-0215-00-71` | [Stand-up target, 1 in square](https://www.pinballlife.com/anti-sway-1-frosted-3-ddeep-square-stand-up-target-assembly-with-diode.html) | 2 | 0 | needed | | | One below the center crystal. One stands in for the kicking target in stage 1 |
| `18-7002-0X` | [Opto spinner, Jersey Jack](https://www.pinballlife.com/jersey-jack-pinball-opto-spinner-assembly.html) | 2 | 0 | on hand | | | Where are they? |
| `SP-SW-002` | [Rollover switch with bracket](https://www.pinballlife.com/rollover-switch-with-mounting-bracket.html) | 8 | 0 | needed | | | |
| `lane-guide` | Lane guide | 2 | 0 | needed | | we make it | Printed first, later 0.074 in stainless |
| `lane-plastic` | Plastic over the lane guide | 2 | 0 | needed | | we make it | 0.118 in acrylic |
| `lane-guide-spacer` | Spacer below and above the lane guide | 16 | 0 | needed | | we make it | Printed |
| `flipper-spacer` | Spacer below the board, one per flipper | 3 | 0 | needed | | we make it | Printed |
| `180-5054-00` | Blade switch behind the rubber of D-I-G | 1 | 0 | in cart | | Marco | Was in the cart for the kicking target, which comes later |
| `rubber-switch-bracket` | Bracket of that switch | 1 | 0 | needed | | we make it | Bent sheet, 1.5 mm. Or printed first |
| `entry-chute` | Mine shaft: subway below the hole | 1 | 0 | needed | | we print it | Open side up, no supports. Try it with a ball first |
| `entry-hood` | Mine shaft: block with canopy and side walls | 1 | 0 | needed | | we print it | Upside down, no supports |
| `rebound-block` | Rebound block beside the clear ramp | 1 | 0 | needed | | we print it | Two 6-32 screws from above |
| `turn-hood` | Mine shaft: hood that turns the ball onto the wireform | 1 | 0 | needed | | we print it | |
| `corner-ramp` | Ramp in the back left corner | 1 | 0 | needed | | we print it | Two wood screws from above and an M3 from below. Three M3 inserts |
| `hex-6-32-ff-1.25in` | Hex spacer 1-1/4 in, 6-32, female on both ends | 3 | 0 | needed | | Pinball Life | `254-5008-XX`, choose 1-1/4 in. Two below the loop ball path, one below the left one |
| `loop-ball-path` | Ball path from the corner ramp, over the upper loop | 1 | 0 | needed | | we print it | On two hex spacers |
| `500-5329-03` | [Playfield support pin](https://www.pinballlife.com/stern-playfield-pivot-bracket-500-5329-03.html) | 2 | 0 | needed | | | Below the board, left and right. The pins rest in `535-5989-00` and `535-5990-00` on the sides of the cabinet |
| `535-5988-01` | [Rear slide](https://www.pinballlife.com/stern-edge-slide-bracket.html) | 2 | 0 | needed | | | Below the back corners of the board, with the rolled end up around the edge |
| `helix-ball-path` | Ball path from the helix ramp to the upper flipper | 1 | 0 | needed |  | we print it | Two screws into the ramp, and a hex spacer of 1-1/8 in that stands on the right orbit's guide |
| `helix-ramp` | Ramp behind the right crystal spire | 1 | 0 | needed |  | we print it | Two wood screws from above and an M3 from below. Three M3 inserts |
| `hex-6-32-ff-1.125in` | Hex spacer, 6-32, 1-1/8 in | 1 | 0 | needed |  | Pinball Life | `254-5008-XX`, choose 1-1/8 in. Below the ball path of the helix ramp, on a foot of the right orbit's guide |
| `left-ball-path` | Ball path from the left ramp, along the back to the right helix ramp | 1 | 0 | needed |  | we print it | 358 mm long: fits the Bambu diagonally. On two hex spacers, 1-3/8 in at the back and 1-1/4 in |
| `left-ramp` | Ramp from the upper flipper, behind the corner ramp | 1 | 0 | needed |  | we print it | Three wood screws from above. Two M3 inserts |
| `plunge-ramp` | Ramp in the plunger lane, front half | 1 | 0 | needed |  | we print it | 297 mm long. Four #6 countersunk wood screws through its floor (the front two 1/2 in, the other two 3/4 in) and two M3 from below. Two M3 inserts |
| `plunge-top` | Ramp in the plunger lane, back half | 1 | 0 | needed |  | we print it | Four M3 from below. Four M3 inserts |
| `return-ball-path` | Ball path from there to the right inlane | 1 | 0 | needed |  | we print it | On star posts 04 and 14 |
| `return-ramp` | Ramp around the Mana Well, from the right flipper | 1 | 0 | needed |  | we print it | Two wood screws from above and an M3 from below. Three M3 inserts |
| `PBL-100-0201-00` | Up post, for the ball lock of the center crystal | 1 | 0 | needed | | | Its sleeve comes off |
| `lock-crossbar` | Ball lock: crossbar on the up post, with the two pins | 1 | 0 | needed | | we print it | Two M3 inserts and M3 screws hold the pins |
| `lock-guide` | Ball lock: guide for the pins, carries the up post | 1 | 0 | needed | | we print it | Four wood screws from below, three M3 inserts for the up post |
| `lock-pin` | Ball lock: pin | 2 | 0 | needed | | we make it | 5/16 in steel rod, 59 mm, with a 6 mm point |
| `left-orbit-inside` | Guide on the inside of the left orbit, with a wall of the captive ball | 1 | 0 | needed | | we print it | Three wood screws with washers in slots, two M3 from below. Two M3 inserts |
| `left-orbit-outside` | Guide on the outside of the left orbit | 1 | 0 | needed | | we print it | 297 mm long. Three wood screws with washers in slots, one M3 with a wide washer from below. One M3 insert |
| `center-crystal-left` | Left wall of the ball lock's lane, and the back of the center crystal | 1 | 0 | needed | | we print it | Two wood screws with washers in slots |
| `center-crystal-right` | Right wall of the ball lock's lane, up to the kicking target | 1 | 0 | needed | | we print it | Two wood screws with washers in slots |
| `loop-entry` | Guide from the kicking target to the upright of the center spinner | 1 | 0 | needed | | we print it | Two wood screws with washers in slots |
| `mine-back` | Guide behind the mine | 1 | 0 | needed | | we print it | A wood screw with a washer in a slot, and an M3 from below. An M3 insert |
| `mine-left` | Left wall of the mine's lane and right wall of the captive ball's | 1 | 0 | needed | | we print it | Two M3 from below. Two M3 inserts |
| `plunger-lane-divider` | Wall between the plunger lane and the right outlane | 1 | 0 | needed | | we print it | Four M3 with wide washers from below. Four M3 inserts |
| `right-crystal` | Guide around the right crystal, inside of the right orbit | 1 | 0 | needed | | we print it | Three wood screws with washers in slots |
| `right-orbit-outside` | Guide on the outside of the right orbit | 1 | 0 | needed | | we print it | 307 mm long and 50 high: fits the Bambu, not the Voron. Three wood screws with washers in slots, and the screw below the helix ball path's spacer |
| `top-lane-inside` | Guide on the inside of the top lane | 1 | 0 | needed | | we print it | Four wood screws with washers in slots |
| `top-lane-outside` | Guide on the outside of the top lane | 1 | 0 | needed | | we print it | 260 x 222 mm. Three wood screws with washers in slots, two M3 with wide washers from below. Two M3 inserts |
| `mine-ball-path` | The same, lower half | 1 | 0 | needed | | we print it | On posts 01 and 10, on a 1-1/2 in spacer, and on the end of the upper half. 320 mm long: fits the Bambu, not the Voron |
| `mine-ball-path-top` | Ball path from the mine to the left inlane, upper half | 1 | 0 | needed | | we print it | Three 1-3/8 in spacers, countersunk screws through the floor. The third goes through the lower half too |
| `hex-6-32-ff-1.375in` | Hex spacer 1-3/8 in, 6-32, female on both ends | 4 | 0 | needed | | Pinball Life | `254-5008-XX`, choose 1-3/8 in. One below the left ball path, at the back. Three below the return of the mine |
| `post-spacer-star` | Loose spacer between the stud of a star post and a ball path, 8.1 mm | 4 | 0 | needed | | we print it | As wide as the star post, 14 mm. For posts 01, 04, 10 and 14 |
| `hex-6-32-ff-1.5in` | Hex spacer 1-1/2 in, 6-32, female on both ends | 1 | 0 | needed | | Pinball Life | `254-5008-XX`, choose 1-1/2 in. Below the lower half of the mine's ball path, behind the left targets |
| `ore-cart-base` | Stand-in for the ore cart: base, all that a ball can hit | 1 | 0 | needed | | we print it | Two 6-32 screws from above. Two M3 inserts in its top |
| `ore-cart-tub` | Stand-in for the ore cart: tub | 1 | 0 | needed | | we print it | Two M3 x 10 screws through its floor |

## Hardware

| Part | What | Need | In bin | Status | Price | Shop | Notes |
|---|---|---|---|---|---|---|---|
| `03-8319-13` | Star post, 1-1/16 in | 10 | 0 | needed | | | |
| `550-5059-XX` | [Narrow plastic post, 1-1/16 in](https://www.pinballlife.com/data-eastsegastern-narrow-plastic-post-1-116-tall.html) | 9 | 0 | needed | | | XX is the color |
| `530-5005-00` | Metal mini-post | 6 | 0 | needed | | | |
| `530-5332-01` | [Metal post for a bumper sleeve](https://www.pinballlife.com/2-14-tall-metal-post-with-threaded-base-and-female-threaded-top.html) | 2 | 0 | needed | | | |
| `515-1935-00` | [Newton ball](https://www.pinballlife.com/stern-newton-ball.html) | 1 | 0 | needed | | | |
| `23-6556` | [Post sleeve, 1-1/16 in](https://www.pinballlife.com/williamsbally-1-116-black-rubber-post-sleeve.html) | 2 | 0 | needed | | | |
| `530-5012-02` | [Post stud, 6-32 both ends](https://www.planetarypinball.com/pinball-530-5012-02) | 23 | 0 | needed | | | For all other plastic posts, and for the lane guides |
| `t-nut-6-32` | T-nut, 6-32 | 27 | 0 | needed | | | Check its size against the drawing before ordering |
| `237-5957-00` | [Twist screw, 6-32 x 1-1/4 in](https://www.pinballlife.com/237-5957-00) | 10 | 0 | needed | | | Auto launch, slings, and two for the drop targets |
| `6-32 nut` | Nut, 6-32 | 26 | 0 | needed | | | On the twist screws, and on top of the lane guide plastic |
| `10-32 nut and washer` | Nut and washer, 10-32 | 9 | 0 | needed | | | Below the metal posts and the Newton ball |
| `#6 x 5/8 in wood screw` | Wood screw for the flippers | 24 | 0 | needed | | | Longer than usual, for the 5 mm spacer |
| `wood screw, other mechs` | Wood screws for the other mechs | 122 | 0 | needed | | | Sizes still to be chosen, see which come with the mechs |
| `#6 washer` | Washer for the rebound block, the ore cart, the spacers of the ball paths and the slots of the guides, 9.5 mm wide | 43 | 0 | needed | | | |
| `6-32 x 1-3/4 in screw` | Machine screw, pan head, for the rebound block and the ore cart | 4 | 0 | needed | | hardware store | |
| `6-32 x 2-1/2 in screw` | Machine screw, pan head, for the mine: through entry, board and subway | 4 | 0 | needed | | hardware store | |
| `M3 insert` | Heat-set insert, M3, for the mine, the ramps, the guides, the ore cart and the ball lock | 42 | 0 | needed | | | Hole in the prints: 4.0 mm wide, 6 deep in the mine, 8 in the ramps, the guides and the ball lock. At most 6 mm long. 21 of them are for screws from below the board |
| `M3 x 35 screw` | Socket head, 4 in the subway and 2 in the hood over the shaft. They hold the layers together | 6 | 0 | needed | | | |
| `6-32 x 1/2 in screw` | Machine screw, pan head, from above into the spacers of the ball paths | 4 | 0 | needed | | | |
| `6-32 x 3/4 in screw, ramp` | Machine screw, pan head, from below the board into the spacers of the ball paths | 8 | 0 | needed | | | |
| `M3 x 10 countersunk screw` | Hold the ball paths to their ramps | 8 | 0 | needed | | | |
| `M3 x 20 screw` | Socket head, with a washer: from below the board into the ramps and guides | 21 | 0 | needed | | | 2.5 mm hex key. For a 12 mm board. Nine in the ramps, twelve in the guides |
| `535-1362-00` | [Side rail](https://www.marcospecialties.com/pinball-parts/535-1362-00) | 2 | 0 | needed | | | On the board, flush with its sides and back. Screw holes come later |
| `backboard` | Backboard, 475.4 x 191.2 mm | 1 | 0 | needed | | we make it | From the same plywood as the playfield. How it is screwed on is still open |
| `6-32 x 1/2 in countersunk screw` | From above into the back spacer of the left ball path, and the three of the mine's | 5 | 0 | needed | | | From above into the back spacer of the left ball path, and the four of the mine's |
| `M3 x 10 screw` | Socket head: three with a washer hold the up post, two press on the pins of the ball lock, two hold the tub of the ore cart | 7 | 0 | needed | | | |
| `plunger screw` | Holds the crossbar on the plunger of the up post | 1 | 0 | needed | | | The one that holds its sleeve, if it is long enough. Probably 8-32 |
| `M3 wide washer` | 9 mm wide, below the 5.5 mm hole of a guide that can move | 7 | 0 | needed | | | |
| `530-5008-00` | Post stud, 6-32 below and 8-32 x 5/8 in on top | 4 | 0 | needed | | | For the four posts that carry a ball path: 01, 04, 10 and 14 |
| `nut-8-32` | Nut, 8-32, 3.2 mm high | 4 | 0 | needed | | hardware store | On top of those studs. A lock nut is too high |
| `M3 washer` | Plain washer, 7 mm wide | 17 | 0 | needed | | | Below the M3 x 20 screws, where the hole is 3.4 mm, and on the up post |
| `6-32 x 1 in screw, ramp` | Machine screw, pan head, from below the board, through the foot of the right orbit's guide into the spacer of the helix ball path | 1 | 0 | needed | | | |

## Kicking target, after stage 1

Not needed yet: stage 1 has a plain stand-up target there. Don't order these now, except the blade switch, which D-I-G needs.

Stern's `500-6414-00-68`, built from parts. Not counted by the script. Why these parts: [QUESTIONS.md](QUESTIONS.md).

| Part | What | Need | In bin | Status | Price | Shop | Notes |
|---|---|---|---|---|---|---|---|
| `535-8642-00` | Housing | 1 | 0 | in cart | $14.99 | Marco | Measure it for the cam |
| `535-8641-00` | Target arm | 1 | 0 | in cart | $17.99 | Marco | Measure it for the cam |
| `A-17808` | Bracket with coil stop | 1 | 0 | in cart | | | For `515-6435-00` |
| `535-5203-03` | Coil retaining bracket | 1 | 0 | in cart | | Marco | |
| `23-700` | Coil | 1 | 0 | in cart | | Marco | For `090-5022-00T` |
| `545-5031-00` | Coil sleeve | 1 | 0 | in cart | | Marco | |
| `A-8050` | Plunger and link, 2-1/4 in | 1 | 0 | in cart | | Marco | For `515-5338-03-68` |
| `266-5020-00` | Spring | 1 | 0 | in cart | | Marco | |
| `180-5054-00` | Blade switch | 1 | 0 | needed | | Marco | A second one: the one in the cart is for D-I-G now |
| `270-5001-00` | Retaining ring, 3/16 in shaft | 2 | 0 | in cart | | Marco | |
| `270-5002-00` | Retaining ring, 1/4 in shaft | 1 | 0 | in cart | | Marco | |
| `Heyco 2010` | [Bushing, 3/16 in inside, for a 5/16 in hole](https://azcus.digikey.com/en/products/detail/heyco-products-corporation/2010/15907071) | 1 | 0 | needed | | Digi-Key | For `545-5948-00` |
| `8-32 x 1/4 in screw` | Machine screw with lock washer | 2 | 0 | needed | | hardware store | For `232-5300-00` |
| `6-32 x 3/4 in screw` | Machine screw with locknut | 2 | 0 | needed | | hardware store | For `237-5976-04` |
| `cam` | Cam, `515-7062-00` | 1 | 0 | needed | | we make it | After measuring. A printed one first |
| `shaft` | Shaft, 3/16 in, `530-5557-00` | 1 | 0 | needed | | we make it | After measuring |
| `switch plate` | Switch plate, `535-5045-00` | 1 | 0 | needed | | we make it | Flat, two holes 9.16 mm apart |

## Not in the drawing yet

These are known, but the script can't count them. Plastics, wiring, the ore cart, guides and the cabinet still come on top of this.

| Part | What | Need | In bin | Status | Price | Shop | Notes |
|---|---|---|---|---|---|---|---|
| `ball` | Pinball, 1-1/16 in | 7 | 0 | needed | | | Six in the trough, one captive |
| `rubber 2-3/4 in` | Rubber ring, 3/16 in thick | 4 | 0 | needed | | | Both slings and both groups above the outlanes. The size is an estimate, for 10 to 16% stretch |
| `rubber 2-1/4 in` | Rubber ring, 3/16 in thick | 1 | 0 | needed | | | Behind D-I-G. Estimate, 10% stretch. A tight one closes the switch better |
| `rubber 1-3/4 in` | Rubber ring, 3/16 in thick | 1 | 0 | needed | | | Behind the upper flipper. Estimate, 10% stretch |
| `rubber 3/16 in` | Small rubber ring for the mini-posts | 6 | 0 | needed | | | |
| `trough opto board` | Opto board for the trough | 1 | 0 | needed | | FAST | |
| `515-6556-03` | [Roll-under switch, plunger lane and left ramp](https://www.pinballlife.com/stern-ball-gate-switch-assembly.html) | 2 | 0 | needed | | | |
