# Control boards

What the real machine needs from FAST Pinball's boards, counted from `parts.toml` and the table on 28 December 2026. Nothing is wired yet. Prices are from FAST's shop on that day.

**Two 3208 and one 0804:** a 3208 for the lower half, the 0804 on the left, and the other 3208 for the back and the right side. We have all three. That gives 72 switches and 20 drivers, and the whole game needs 43 and 18, so nothing has to be added after stage 1.

| | Switches | Drivers | |
|---|---|---|---|
| Needed in stage 1 | 39 | 13 | |
| Needed later | 43 | 18 | with ball lock, kicking target, ore cart and diverter |
| **Two 3208 and one 0804** | **72** | **20** | |

On top of that come the Neuron controller ($219) and the Cabinet I/O board ($159), for the flipper buttons, start, coin door and tilt. FAST allows nine I/O boards in one loop, so each small board only costs one more network cable and a
ground wire for its coils.

## Which board gets what

| Board | Switches in stage 1 | Later | Drivers in stage 1 | Later |
|---|---|---|---|---|
| **Bottom, 3208** | left and right flipper (2), slings (2), trough (7), shooter lane (1), inlanes and outlanes (4), Mana Well (4) | | left and right flipper (4), slings (2), trough (1), launch (1) | |
| | **20 of 32** | 20 | **8 of 8** | 8 |
| **Left, 0804** | D-I-G and the rubber behind it (4), hoist (1), captive ball (1), left spinner (1), left orbit (1) | | D-I-G reset (1), hoist (1), upper flipper (2) | |
| | **8 of 8** | 8 | **4 of 4** | 4 |
| **Top, 3208** | upper flipper (1), right lane (1), plunger lane (1), ore cart's targets (2), kicking target (1), center crystal's target (1), upper loop (1), center orbit (1), center spinner (1), left ramp (1) | ore cart up and down (2), diverter's target (1), ball held at the center crystal (1) | Mana Well magnet (1) | ball lock up and release (2), kicking target (1), ore cart (1), diverter (1) |
| | **11 of 32** | 15 | **1 of 8** | 6 |

Flippers take two drivers each, for power and hold. The bottom and the left board have no driver left, the top one has two.
The upper flipper is on the left board so that the magnet is alone on its 48 V circuit, see [Wiring](#wiring). Its switch is on the top board, as the buttons of the lower flippers are on another board than their coils too.
The ore cart's coil gets a driver of the top board later, but its 48 V has to come from J11, not from the magnet's snubber board.

## Where they hang

They are in the drawing and in the 3D assembly, group "Control boards", and touch nothing. All but the bottom 3208 hang flat, their plugs down, with a wood screw and a printed spacer in each hole.

| Board | Place (x, y) | |
|---|---|---|
| Bottom, 3208 | 104, -152 | **On its edge,** in two printed brackets, its plugs toward the middle and its network plugs down. It reaches 119 mm below the wood, less than the trough (141) and the hoist (163) |
| Left, 0804 | -11, 56 | There is no room further left: D-I-G and the mine are there |
| Top, 3208 | 120, 465 | Flat, at the back on the right. No light of an insert and no screw of a ramp is behind it |
| Snubber board | 61, 128 | Only for the Mana Well magnet |
| Interchange board | 69, 548 | At the back edge |
| Opto driver | -19, 128 | |
| Breakout boards | [boards.pdf](playfield/boards.pdf) | [Below](#breakout-boards) |

**To mount them:** [boards.pdf](playfield/boards.pdf) has every board from below, with its screws measured from the edges, and what goes in which plug. It is for normal paper. The wiring drawings are full size, with a cross at each screw, so a paper print of one can be the template.

- **Why the bottom 3208 stands:** flat, it only fits below nine inserts: the six blue gems of the cart and three bonus lights. The gems of a group are 21 to 24 mm apart, too tight for one light board each, so each group probably gets a board of our own, about 75 x 70 mm. Below the 3208 nobody could
  reach that one without taking the 3208 off. It stands there from stage 1 on, so its wires are cut to length only once. The room below all three groups of gems is free now.
- **How high the plugs are is a guess:** 25 mm below a board, 40 at the network plugs of the interchange board. Measure one with its plugs in. The outlines are FAST's, and the 0881 was measured.
- **The printed holders that exist** ([flat or on their side](https://www.thingiverse.com/thing:5156295), CC-BY) are an option for a board that doesn't fit flat. They take far more filament: about 80 g for an 0804 if printed solid, by its size. Our four spacers take 3 g.

## Wiring

**Every coil and the magnet has a diode.** FAST asks for it without exceptions: 1N4001, 1N4004 or 1N4007 across the lugs, the stripe on the lug with the 48 V wire. The wrong way around it is a short circuit. Look at each coil, also those that come with a mech.

**The interchange board** (`FP-PWR-0030`) at the back edge takes everything from the cabinet: 48 V, 12 V and the network. Another playfield with the same board goes in by moving those plugs, with no wire to cut. Use it on every playfield for this cabinet.

**Every coil and nearly every switch gets a plug of its own,** on one of [our breakout boards](#breakout-boards) beside it. So a mech comes off by pulling a plug, and the driver boards hand out the shared 48 V.

**The way of every cable:** seen from below, in [stage 1](playfield/wiring-stage-1.pdf) and [the whole game](playfield/wiring.pdf), with their lengths in [WIRING.md](WIRING.md). The list of cables is [wiring.toml](wiring.toml): change that one and run `playfield/wiring.py`.
Coils and their 48 V go down the middle, switches and the network down the right side, about 20 mm apart where they run side by side. They cross at right angles.

| 48 V output of the interchange board | Goes to | Coils |
|---|---|---|
| J5 | bottom left driver board: left flipper, both slings | 3 |
| J6 | bottom right driver board: right flipper, trough, launch | 3 |
| J10, the second 48 V circuit (H2) | right snubber board, with only the Mana Well magnet on it | 1 |
| J11 | left driver board: D-I-G, hoist, upper flipper. Later on to the top one: ball lock, kicking target. The ore cart and the diverter take their 48 V from its 48 V plug too | 3, later 8 |

- **Pins,** by the print on the board: J5, J6 and J11 are `H1 TG TG TG`, J10 is `H2 K TG TG`. H1 and H2 are 48 V, TG is ground, K the key. So each output has only one pin with 48 V.
- **J10 is for what makes noise.** FAST means H1 (J5, J6, J11) for most things, flippers too, and H2 for very strong coils and what you want to keep apart, such as magnets. The two have their own fuse and their own ground pins. The grounds only come together in the power filter board.
- **At most two high-current coils on one 48 V wire** is FAST's rule of thumb. High current is the power winding of a flipper, a magnet, and maybe the reset of drop targets. Slings, trough and launch are not, and can share a wire. So all outputs are within it in stage 1: J5 has two, J11 one or two (upper flipper, maybe D-I-G). Look at J11 again when the top's coils come.
- **The magnet goes on an output with a snubber.** Which two those are isn't written down: look at the board or ask.
- **A flipper takes two outputs,** for power and hold. Only one of their two 48 V wires is needed.
- **Keep the plug that comes with a mech,** and make its other half on our side. If a plug has to be added in a wire: Molex .093 for coils and .062 for switches, so they can't be mixed up.
- **Ground:** the ground of a switch goes back to the same I/O board. Drivers have their own black ground wires, from the I/O board back to the interchange board and never to a coil: one for each high-current coil of that board and one for the rest. That is three for the bottom board, three for the left and two for the top.
- **Network:** interchange board, bottom, left, top and back to the interchange board. The loop has to be closed.
- **Wire,** in [FAST's colors](https://fastpinball.com/wiring/standards/), real copper:

  | | 18 AWG | 22 AWG |
  |---|---|---|
  | 48 V | blue | |
  | From driver to coil | white (gray in FAST's diagrams) | |
  | Ground of the drivers | black | |
  | Switch input | | orange |
  | Ground of a switch | | purple |
  | 12 V, for the optos | yellow, if it carries a lot | yellow |
  | Ground of the 12 V | black | black |

How many plugs, pins and meters: [BOM.md](BOM.md).

## Breakout boards

**Decided: everywhere.** Our own small boards, `NB-SW4-1` (4 switches) and `NB-DR4-1` (4 coils), in the private folder `pcbs` of pinball-hardware. Nine and three in stage 1, a fourth driver board later. None has been made or tested yet:
order one batch and try one of each on the bench before the rest is wired.

Plugs: the switch boards have Molex KK 254 (22 to 30 AWG), as that can be bought with cables on. The driver boards have TE's 0.156 in plugs, like FAST's own, as their crimps take the 18 AWG of the coils.

| Switch board | Switches | I/O board |
|---|---|---|
| Lower left | left flipper, sling, inlane, outlane | bottom |
| Lower right | right flipper, sling, inlane, outlane | bottom |
| Mana Well | the four targets | bottom |
| D-I-G | the three drop targets and the rubber behind them | left |
| Hoist and left | hoist, captive ball, left spinner, left orbit | left |
| Right | upper flipper, right lane, plunger lane. Later the diverter's target | top |
| Ore cart | its two targets. Later up and down | top |
| Center crystal | kicking target, center spinner, crystal target. Later the ball held there | top |
| Back left | upper loop, left ramp, center orbit. One free | top |

| Driver board | Coils | I/O board | 48 V |
|---|---|---|---|
| Bottom left | left flipper (2), both slings | bottom | J5 |
| Bottom right | right flipper (2), trough, launch | bottom | J6 |
| Left | D-I-G reset, hoist, upper flipper (2) | left | J11 |
| Top, later | ball lock (2), kicking target. One free | top | from the left one, chained |

- **Not on one:** the trough's seven optos and the shooter lane, as FAST's own trough board has one plug for the 3208, and the Mana Well magnet, which keeps the snubber board on J10. The coils of the ore cart and the diverter come straight from the top I/O board.
- **Switch plugs:** three of the bottom 3208's four are used (trough, the two lower boards, Mana Well), two of the top one's.
- **4 or 8 switches on a board** hardly changes the total wire, about 15 m either way. With 4 the switches are nearer: 80 mm on average, where one 8-way in the place of two takes 90 to 165.
- **Wires that start above the board:** both spinners and both roll-under switches. Each has a hole of 12.7 mm beside it, on the side where no ball comes (`[[wire_hole]]` in `parts.toml`). Everything else has its lugs below the board already.

## Optos

An opto needs a lamp that is always on, and the right current for it. The switch side goes straight to a normal switch input.

| Optos | How many | Power |
|---|---|---|
| Trough | 7 | FAST's own pair of boards, `FP-AUX-0001` and `FP-AUX-0002` ($34), on 12 V |
| D-I-G | 3 | On one board that comes with the bank, with its own resistors. One supply pair |
| Hoist, left spinner, center spinner | 3 | One adapter for all of them |
| Later: ball held at the center crystal | 1 | The fourth channel of that adapter |

**The adapter:** FAST's 4-channel opto driver, `FP-AUX-040` ($14). It takes 12 V and gives each lamp the current it needs, so the game needs no 5 V. Pinball Life has one with resistors, `PBL-600-0256-00` ($6.95), as used in Spooky's games. Its
page doesn't say which voltage it takes, and builders think 5 V.

FAST's powered switch board ($8) is something else: it brings 12 V to inductive switches.

## Expansion boards, stage 2

Stage 1 has no lights and nothing that turns, so it needs none.

| Board | For | Price |
|---|---|---|
| `FP-EXP-0081` | 256 lamps on 8 ports: 50 inserts, the crystals, spotlights and general light | $39 |
| `FP-EXP-0051` | 2 DC motors and 128 more lamps. One motor turns the pulley at the top of the head frame, the other is free | $39 |

- **Which kind of motor:** a geared DC motor on the 0051, as the pulley only has to turn. A stepper, on the `FP-EXP-0061` ($39, 2 steppers), only makes sense if the skip has to stop at an exact place.
- **Before choosing the motor,** ask FAST which voltage and how much current the 0051 can give. Its page doesn't exist yet.
- **No servos:** the ore cart gets a coil, on the top board.

## Undecided parts

- **Diverter in the clear ramp:** one driver and one switch, and both are free here. The work is in the mech: a shaft and a coil below, where there is little room, a new return ramp, and a pocket for its target in the rebound block.

## Check before wiring

- **Optos of the hoist and the spinners:** loose lamps, or on a small board with a resistor? With a resistor, look at which voltage it is for before the adapter goes on.
- **D-I-G:** LotKO has the same bank, so copy how it is wired there. Which plug and which voltage has its opto board?
- **Magnet.** FAST says it can go on a normal driver, but needs some protection. Their page about it isn't finished, so ask them whether the snubber board is enough.
- **Slings:** two switches each, wired together as one input.

Sources: FAST's [shop](https://shop.fastpinball.com/) and its pages about [the 3208](https://fastpinball.com/products/ioboards/3208/), [the 0804](https://fastpinball.com/products/ioboards/0804/), [the 1616](https://fastpinball.com/products/ioboards/1616/),
[the cabinet board](https://fastpinball.com/products/ioboards/cabinet/), [I/O wiring](https://fastpinball.com/wiring/neuron/ioboards/), [drivers](https://fastpinball.com/wiring/neuron/drivers/), [flippers](https://fastpinball.com/wiring/neuron/flippers/),
[magnets](https://fastpinball.com/wiring/neuron/magnets/), [optos](https://fastpinball.com/wiring/neuron/optos/), [the opto driver](https://fastpinball.com/products/aux/4-channel-opto-emitter/), [trough boards](https://fastpinball.com/products/aux/trough-ir-boards/)
and [the 0081](https://fastpinball.com/products/expansion/81/). Pinball Life's [opto power board](https://www.pinballlife.com/4x-opto-power-board-assembly.html) and [3-bank opto board](https://www.pinballlife.com/3-bank-opto-board-pcb-assembly.html).
