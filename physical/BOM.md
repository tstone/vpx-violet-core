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
| `PBL-100-0215-00-71` | [Stand-up target, 1 in square](https://www.pinballlife.com/anti-sway-1-frosted-3-ddeep-square-stand-up-target-assembly-with-diode.html) | 1 | 0 | needed | | | Stands in for the kicking target in stage 1 |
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

## Hardware

| Part | What | Need | In bin | Status | Price | Shop | Notes |
|---|---|---|---|---|---|---|---|
| `03-8319-13` | Star post, 1-1/16 in | 10 | 0 | needed | | | |
| `550-5059-XX` | [Narrow plastic post, 1-1/16 in](https://www.pinballlife.com/data-eastsegastern-narrow-plastic-post-1-116-tall.html) | 9 | 0 | needed | | | XX is the color |
| `530-5005-00` | Metal mini-post | 6 | 0 | needed | | | |
| `530-5332-01` | [Metal post for a bumper sleeve](https://www.pinballlife.com/2-14-tall-metal-post-with-threaded-base-and-female-threaded-top.html) | 3 | 0 | needed | | | |
| `515-1935-00` | [Newton ball](https://www.pinballlife.com/stern-newton-ball.html) | 1 | 0 | needed | | | |
| `23-6556` | [Post sleeve, 1-1/16 in](https://www.pinballlife.com/williamsbally-1-116-black-rubber-post-sleeve.html) | 3 | 0 | needed | | | |
| `530-5012-02` | [Post stud, 6-32 both ends](https://www.planetarypinball.com/pinball-530-5012-02) | 27 | 0 | needed | | | For the plastic posts and the lane guides |
| `t-nut-6-32` | T-nut, 6-32 | 27 | 0 | needed | | | Check its size against the drawing before ordering |
| `237-5957-00` | [Twist screw, 6-32 x 1-1/4 in](https://www.pinballlife.com/237-5957-00) | 8 | 0 | needed | | | Auto launch and slings |
| `6-32 nut` | Nut, 6-32 | 22 | 0 | needed | | | On the twist screws, and on top of the lane guide plastic |
| `10-32 nut and washer` | Nut and washer, 10-32 | 10 | 0 | needed | | | Below the metal posts and the Newton ball |
| `#6 x 5/8 in wood screw` | Wood screw for the flippers | 24 | 0 | needed | | | Longer than usual, for the 5 mm spacer |
| `wood screw, other mechs` | Wood screws for the other mechs | 65 | 0 | needed | | | Sizes still to be chosen, see which come with the mechs |
| `#6 washer` | Washer below the nuts of the rebound block | 2 | 0 | needed | | | |
| `6-32 x 1-3/4 in screw` | Machine screw, pan head, for the rebound block | 2 | 0 | needed | | hardware store | |
| `6-32 x 2-1/2 in screw` | Machine screw, pan head, for the mine: through entry, board and subway | 4 | 0 | needed | | hardware store | |
| `M3 insert` | Heat-set insert, M3, for the mine | 12 | 0 | needed | | | Hole in the prints: 4.0 mm wide, 6 deep |
| `M3 x 35 screw` | Socket head, front of the subway | 2 | 0 | needed | | | |
| `M3 x 60 screw` | Socket head, 6 in the subway and 4 in the hood over the shaft | 10 | 0 | needed | | | Holds the layers together |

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

These are known, but the script can't count them. Plastics, wiring, the ore cart, ramps and the cabinet still come on top of this.

| Part | What | Need | In bin | Status | Price | Shop | Notes |
|---|---|---|---|---|---|---|---|
| `ball` | Pinball, 1-1/16 in | 7 | 0 | needed | | | Six in the trough, one captive |
| `rubber 2-3/4 in` | Rubber ring, 3/16 in thick | 4 | 0 | needed | | | Both slings and both groups above the outlanes. The size is an estimate, for 10 to 16% stretch |
| `rubber 2-1/4 in` | Rubber ring, 3/16 in thick | 1 | 0 | needed | | | Behind D-I-G. Estimate, 10% stretch. A tight one closes the switch better |
| `rubber 1-3/4 in` | Rubber ring, 3/16 in thick | 1 | 0 | needed | | | Behind the upper flipper. Estimate, 10% stretch |
| `rubber 3/16 in` | Small rubber ring for the mini-posts | 6 | 0 | needed | | | |
| `trough opto board` | Opto board for the trough | 1 | 0 | needed | | FAST | |
| `535-1362-00` | [Side rail](https://www.marcospecialties.com/pinball-parts/535-1362-00) | 2 | 0 | needed | | | |
| `515-6556-03` | [Roll-under switch, plunger lane](https://www.pinballlife.com/stern-ball-gate-switch-assembly.html) | 1 | 0 | needed | | | |
