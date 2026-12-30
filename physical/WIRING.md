# Wiring below the playfield

Written by `uv run ../pinball-hardware/tools/playfield/wiring.py` from [wiring.toml](wiring.toml) and the drawing: don't change it by hand. Pictures, seen from below:
[stage 1](playfield/wiring-stage-1.pdf) and [the whole game](playfield/wiring.pdf), both at full size. Where each circuit board is screwed on and what goes in which plug, on normal paper: [boards.pdf](playfield/boards.pdf). Which switch and coil goes where, and why: [BOARDS.md](BOARDS.md).

A cable is as long as its way plus the spare at both ends. That spare is a guess, in `wiring.toml`: measure the first ones on the real board before cutting or ordering the rest.

## Cables with their plug on, for stage 1: Keszoox, KK 254 KF2510 single-head cable

For the ends at our switch breakouts. A plug at one end, bare wire at the other. 22 AWG. They have 10, 15, 20, 25, 30, 35, 40, 50, 80 and 100 cm. Few different ones are easier to sort, as the bare end is cut to length anyway. Buy a few more than this, for later and as spares.

| Pins | Length | Number | How many |
|---|---|---|---|
| 2 | 300 |  | 30 |
| 2 | 400 |  | 1 |
| 5 | 500 |  | 7 |
| 5 | 800 |  | 2 |


## Cables with their plug on, for stage 1: DigiKey, Molex 217796

For the ends at our switch breakouts. A plug at both ends: cut one off, or cut it in the middle and it makes two of half the length. 22 AWG.

| Pins | Length | Number | How many |
|---|---|---|---|
| 2 | 600 | 2177961023 | 16 |
| 5 | 600 | 2177961053 | 9 |


## Meters of wire

Without waste. Buy about 20% more.

| Wire | Stage 1 | Whole game |
|---|---|---|
| 22 AWG yellow | 4.8 m, 16 ft | 5.2 m, 17 ft |
| 22 AWG purple | 11.6 m, 38 ft | 12.8 m, 42 ft |
| 22 AWG orange | 28.1 m, 92 ft | 29.2 m, 96 ft |
| 22 AWG black | 4.8 m, 16 ft | 5.2 m, 17 ft |
| 18 AWG white | 11.9 m, 39 ft | 16.1 m, 53 ft |
| 18 AWG blue | 7.9 m, 26 ft | 11.2 m, 37 ft |
| 18 AWG black | 6.7 m, 22 ft | 6.7 m, 22 ft |

## Cables of stage 1

| From | To | Wires | Way | Cable |
|---|---|---|---|---|
| interchange 12 V | D-I-G opto board | 22 AWG: 1 yellow, 1 black | 948 | **1150** |
| interchange 12 V | Opto driver | 22 AWG: 1 yellow, 1 black | 604 | **810** |
| interchange 12 V | trough optos | 22 AWG: 1 yellow, 1 black | 1360 | **1560** |
| bottom switches | Switch breakout Mana Well | 22 AWG: 4 orange, 1 purple | 444 | **600** |
| bottom switches | Switch breakout lower left | 22 AWG: 4 orange, 1 purple | 404 | **560** |
| bottom switches | Switch breakout lower right | 22 AWG: 4 orange, 1 purple | 236 | **390** |
| left switches | Switch breakout D-I-G | 22 AWG: 4 orange, 1 purple | 260 | **410** |
| left switches | Switch breakout hoist and left | 22 AWG: 4 orange, 1 purple | 204 | **360** |
| top switches | Switch breakout back left | 22 AWG: 4 orange, 1 purple | 300 | **450** |
| top switches | Switch breakout center crystal | 22 AWG: 4 orange, 1 purple | 232 | **390** |
| top switches | Switch breakout ore cart | 22 AWG: 4 orange, 1 purple | 300 | **450** |
| top switches | Switch breakout right | 22 AWG: 4 orange, 1 purple | 268 | **420** |
| bottom network | left network | network cable | 296 | **500** |
| interchange network | bottom network | network cable | 1224 | **1430** |
| left network | top network | network cable | 684 | **890** |
| top network | interchange network | network cable | 140 | **340** |
| Opto driver | Wires spinner center | 22 AWG: 1 yellow, 1 black | 332 | **490** |
| Opto driver | Wires spinner left | 22 AWG: 1 yellow, 1 black | 256 | **410** |
| Opto driver | hoist opto | 22 AWG: 1 yellow, 1 black | 180 | **330** |
| Switch breakout D-I-G | D target | 22 AWG: 1 orange, 1 purple | 100 | **220** |
| Switch breakout D-I-G | D-I-G rubber switch | 22 AWG: 1 orange, 1 purple | 108 | **230** |
| Switch breakout D-I-G | G target | 22 AWG: 1 orange, 1 purple | 64 | **190** |
| Switch breakout D-I-G | I target | 22 AWG: 1 orange, 1 purple | 84 | **210** |
| Switch breakout Mana Well | Standup target AnvilTarget1 | 22 AWG: 1 orange, 1 purple | 76 | **200** |
| Switch breakout Mana Well | Standup target AnvilTarget2 | 22 AWG: 1 orange, 1 purple | 36 | **160** |
| Switch breakout Mana Well | Standup target Target001 | 22 AWG: 1 orange, 1 purple | 48 | **170** |
| Switch breakout Mana Well | Standup target Target002 | 22 AWG: 1 orange, 1 purple | 72 | **200** |
| Switch breakout back left | Rollover SwCenterOrbit | 22 AWG: 1 orange, 1 purple | 88 | **210** |
| Switch breakout back left | Rollover SwUpperLoop | 22 AWG: 1 orange, 1 purple | 220 | **340** |
| Switch breakout back left | Wires left ramp | 22 AWG: 1 orange, 1 purple | 76 | **200** |
| Switch breakout center crystal | Center crystal target | 22 AWG: 1 orange, 1 purple | 64 | **190** |
| Switch breakout center crystal | Kicking target | 22 AWG: 1 orange, 1 purple | 108 | **230** |
| Switch breakout center crystal | Wires spinner center | 22 AWG: 1 orange, 1 purple | 36 | **160** |
| Switch breakout hoist and left | Captive ball target | 22 AWG: 1 orange, 1 purple | 44 | **170** |
| Switch breakout hoist and left | Rollover SwLeftOrbit | 22 AWG: 1 orange, 1 purple | 148 | **270** |
| Switch breakout hoist and left | Wires spinner left | 22 AWG: 1 orange, 1 purple | 132 | **260** |
| Switch breakout hoist and left | hoist opto | 22 AWG: 1 orange, 1 purple | 104 | **230** |
| Switch breakout lower left | Rollover LeftInlane | 22 AWG: 1 orange, 1 purple | 40 | **160** |
| Switch breakout lower left | Rollover SwLeftOutlane | 22 AWG: 1 orange, 1 purple | 96 | **220** |
| Switch breakout lower left | Slingshot LeftSlingShot | 22 AWG: 1 orange, 1 purple | 148 | **270** |
| Switch breakout lower left | left flipper switch | 22 AWG: 1 orange, 1 purple | 104 | **230** |
| Switch breakout lower right | Rollover RightInlane | 22 AWG: 1 orange, 1 purple | 56 | **180** |
| Switch breakout lower right | Rollover SwRightOutlane | 22 AWG: 1 orange, 1 purple | 112 | **240** |
| Switch breakout lower right | Slingshot RightSlingShot | 22 AWG: 1 orange, 1 purple | 92 | **220** |
| Switch breakout lower right | right flipper switch | 22 AWG: 1 orange, 1 purple | 164 | **290** |
| Switch breakout ore cart | Ore cart wheel OreWheelL_Target | 22 AWG: 1 orange, 1 purple | 76 | **200** |
| Switch breakout ore cart | Ore cart wheel OreWheelR_Target | 22 AWG: 1 orange, 1 purple | 136 | **260** |
| Switch breakout right | Rollover SwRightLane | 22 AWG: 1 orange, 1 purple | 152 | **280** |
| Switch breakout right | Wires plunger lane | 22 AWG: 1 orange, 1 purple | 36 | **160** |
| Switch breakout right | upper flipper switch | 22 AWG: 1 orange, 1 purple | 80 | **200** |
| trough optos | launch switch | 22 AWG: 1 orange, 1 purple | 104 | **230** |
| bottom switches | trough optos | 22 AWG: 8 orange, 1 purple | 420 | **620** |
| interchange 48 V | Driver breakout bottom left | 18 AWG: 1 blue | 1012 | **1170** |
| interchange 48 V | Driver breakout bottom right | 18 AWG: 1 blue | 1248 | **1400** |
| interchange 48 V | Driver breakout left | 18 AWG: 1 blue | 524 | **680** |
| interchange 48 V | Snubber board right | 18 AWG: 1 blue, 1 black | 480 | **630** |
| Driver breakout bottom left | Slingshot LeftSlingShot | 18 AWG: 1 blue, 1 white | 140 | **340** |
| Driver breakout bottom left | Slingshot RightSlingShot | 18 AWG: 1 blue, 1 white | 188 | **390** |
| Driver breakout bottom right | launch coil | 18 AWG: 1 blue, 1 white | 148 | **350** |
| Driver breakout bottom right | trough coil | 18 AWG: 1 blue, 1 white | 124 | **330** |
| Driver breakout left | D-I-G reset coil | 18 AWG: 1 blue, 1 white | 456 | **660** |
| Driver breakout left | hoist coil | 18 AWG: 1 blue, 1 white | 260 | **460** |
| Snubber board right | Mana Well magnet | 18 AWG: 1 blue, 1 white | 204 | **410** |
| top drivers | Snubber board right | 18 AWG: 1 white | 472 | **630** |
| Driver breakout bottom left | left flipper coil | 18 AWG: 1 blue, 2 white | 168 | **370** |
| Driver breakout bottom right | right flipper coil | 18 AWG: 1 blue, 2 white | 88 | **290** |
| Driver breakout left | upper flipper coil | 18 AWG: 1 blue, 2 white | 212 | **420** |
| bottom drivers | Driver breakout bottom left | 18 AWG: 4 white | 536 | **690** |
| bottom drivers | Driver breakout bottom right | 18 AWG: 4 white | 484 | **640** |
| left drivers | Driver breakout left | 18 AWG: 4 white | 52 | **210** |
| interchange 48 V | bottom drivers | 18 AWG: 3 black | 908 | **1110** |
| interchange 48 V | left drivers | 18 AWG: 3 black | 488 | **690** |
| interchange 48 V | top drivers | 18 AWG: 2 black | 104 | **310** |

## Later

| From | To | Wires | Way | Cable |
|---|---|---|---|---|
| Switch breakout ore cart | ore cart up and down | 22 AWG: 2 orange, 2 purple | 128 | **280** |
| Opto driver | crystal ball opto | 22 AWG: 1 yellow, 1 black | 348 | **500** |
| Switch breakout center crystal | crystal ball opto | 22 AWG: 1 orange, 1 purple | 100 | **220** |
| Switch breakout right | diverter target | 22 AWG: 1 orange, 1 purple | 252 | **380** |
| Driver breakout left | Driver breakout top | 18 AWG: 1 blue | 452 | **610** |
| Driver breakout top | kicking target coil | 18 AWG: 1 blue, 1 white | 148 | **350** |
| top drivers | diverter coil | 18 AWG: 1 blue, 1 white | 992 | **1200** |
| top drivers | ore cart coil | 18 AWG: 1 blue, 1 white | 312 | **520** |
| top drivers | Driver breakout top | 18 AWG: 3 white | 344 | **500** |
| Driver breakout top | ball lock coils | 18 AWG: 2 blue, 2 white | 124 | **330** |

## The thickest bundles

Whole game. Diameter with guessed wire, to choose the clamps.

| Where (x, y) | Cables | Wires | About |
|---|---|---|---|
| 25, 350 to 25, 498 | 10 coils | 19 | 12 mm |
| 85, -202 to 153, -202 | 4 switches and network | 20 | 11 mm |
| 17, 174 to 17, 282 | 9 coils | 15 | 11 mm |
| 125, 70 to 125, 258 | 4 switches and network | 6 | 11 mm |
| 209, 398 to 209, 498 | 3 switches and network | 4 | 10 mm |
| 153, 258 to 153, 398 | 3 switches and network | 4 | 10 mm |
| 217, -202 to 217, 26 | 3 switches and network | 8 | 9 mm |
| 153, -202 to 217, -202 | 3 switches and network | 8 | 9 mm |
| -55, -58 to 69, -58 | 3 coils | 9 | 8 mm |
| 153, -290 to 153, -202 | 3 switches and network | 16 | 8 mm |
| -3, 522 to 129, 522 | 4 switches and network | 14 | 8 mm |
| 109, -390 to 109, -314 | 3 switches and network | 13 | 7 mm |

Together the bundles are 11.2 m long. With a clamp every 100 mm that is about 112 clamps.
