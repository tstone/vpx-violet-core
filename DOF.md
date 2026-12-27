# Violet Core on a cabinet with toys (DOF)

The table tells [DOF](https://github.com/vpinball/libdof) what happens in the game. Your own DOF config decides which toys answer.
There is no entry for this table in the public DOF config yet, so you have to make one.

**The name of the table in the config is `violet core`,** with the space. Capital letters don't matter.

It works with the DOF and B2S plugins of Visual Pinball X 10.9. When it runs, `DirectOutput.log` says *Config for RomName violet core exists*
once your config has the entry, and *No config for table found* before that.

## The events

An event keeps its number and its meaning from version to version. New ones get a new number.

**Coils.** The flippers stay on as long as they are held, all others are a single hit.

| Event | What happens | Where on the table |
|---|---|---|
| E101 | Left flipper | Left |
| E102 | Right flippers, the upper one too | Right |
| E103 | Left slingshot | Left |
| E104 | Right slingshot | Right |
| E105 | Kicking target | Back, middle |
| E106 | A ball comes out of the trough | Front, right |
| E107 | A ball is shot out by itself | Front, right |
| E108 | The mine hoist kicks a ball up | Back, left |
| E109 | The fork at the center crystal comes up, or goes down | Back, middle |
| E110 | The boards in the clear ramp swing up | Right |

**Big moments.** E120 lasts as long as the throw, the others are a single hit.

| Event | What happens |
|---|---|
| E120 | The Mana Well's big throw, after all four bolts |
| E121, E122, E123 | The teal, purple or cobalt crystal is activated |
| E124 | The Mana Well bursts, and the Mother Lode begins |
| E125 | Jackpot in the miner's multiball |
| E126 | Jackpot in Resonance |
| E127 | Skill shot |
| E128 | A mine cart ships |
| E129 | Extra ball |
| E130 | The hoist pulls up a full cart. Stays on for as long as that takes |

**Small lights.** Each is a single hit.

| Event | What happens |
|---|---|
| E131, E132, E133 | A teal, purple or cobalt gem is collected |
| E134, E135 | One turn of the left or right spinner |
| E136 | Ball saved |
| E137 | A ball drains |

**What is going on.** Each stays on until it is over. They all go off with the lights of the mine: after a drain, on a tilt and at the end of the game.

| Event | What is going on |
|---|---|
| E140 | A game, with the lights on |
| E141 | The teal crystal's mode |
| E142 | The purple crystal's mode |
| E143 | Resonance |
| E144, E145, E146 | The run of the teal, purple or cobalt cart |
| E147 | Gem rush |
| E148 | The miner's multiball |
| E149 | The lantern is out |
| E150 | The lights run into the Mana Well, before the Mother Lode |
| E151 | The Mother Lode |
| E152 | Overload: everything flickers, until the lights go out |

## A place to start

These lines are for the user configuration in the DOF Config Tool, with its names for the toys. DOF accepts all of them, but they are a first guess,
not tuned on a cabinet yet. Leave out what you don't have. Start with the flippers, slingshots and knocker, then add the shaker and the lights.

| Toy | Effect |
|---|---|
| Start Button | `E140` |
| Extra Ball | `E129 3000 10` |
| Slingshot Left | `E103/E108` |
| Slingshot Right | `E104/E105/E106/E107/E109/E110` |
| Flipper Left | `E101` |
| Flipper Right | `E102` |
| Knocker | `E129` |
| Shaker | `E120 1500 I15/E121 500 I20/E122 500 I20/E123 500 I20/E124 1500 I30/E152 3000 I20` |
| Gear | `E130` |
| Beacon | `E148/E151/E152` |
| Fan | `E151/E152` |
| Strobe | `E124 800 10/E125 300 5/E126 300 5/E127 300 5/E128 500 8` |
| RGB Flippers | `ON Blue_violet` |
| RGB Undercab Complex MX | `E140 Amber L1 AL0 AT0/E141 Dark_turquoise L2 AL0 AT0/E144 Dark_turquoise L2 AL0 AT0/E142 Blue_violet L2 AL0 AT0/E145 Blue_violet L2 AL0 AT0/E143 Blue L2 AL0 AT0/E146 Blue L2 AL0 AT0/E147 Gold L2 Blink fu500 fd500 AL0 AT0/E148 Lime L2 AL0 AT0/E149 Red L3 Blink fu500 fd600 AL0 AT0/E150 Blue_violet L2 fd2000 AL0 AT0/E151 Blue_violet L2 Blink fu300 fd300 AL0 AT0/E152 White L4 Blink AL0 AT0/E136 White 400 4 L5 AL0 AT0` |
| PF Left Effects MX | `E103 White 50 AH100 ADU AS300 L3/E134 Amber 60 AH20 ADU AS400 L2/E131 Dark_turquoise 300 F200 L1 AL0 AT0/E132 Blue_violet 300 F200 L1 AL0 AT0/E133 Blue 300 F200 L1 AL0 AT0/E108 White 40 AH15 ADU AS500 L3/E137 Red 400 AH30 ADD AS200 L4` |
| PF Right Effects MX | `E104 White 50 AH100 ADU AS300 L3/E135 Amber 60 AH20 ADU AS400 L2/E131 Dark_turquoise 300 F200 L1 AL0 AT0/E132 Blue_violet 300 F200 L1 AL0 AT0/E133 Blue 300 F200 L1 AL0 AT0/E107 White 40 AH15 ADU AS500 L3/E110 Amber 300 F200 L3 AL0 AT0/E137 Red 400 AH30 ADD AS200 L4` |
| PF Back Effects MX | `E131 Dark_turquoise 400 F200 AL0 AW33/E132 Blue_violet 400 F200 AL33 AW34/E133 Blue 400 F200 AL67 AW33/E121 Dark_turquoise 1000 8 L2 AL0 AT0/E122 Blue_violet 1000 8 L2 AL0 AT0/E123 Blue 1000 8 L2 AL0 AT0/E124 White 1000 10 L4 AL0 AT0/E120 Blue_violet 1500 20 L3 AL0 AT0` |
| PF Back Strobe MX | `E125 White 300 5 AL0 AT0/E126 White 300 5 AL0 AT0/E127 White 300 5 AL0 AT0/E128 Gold 500 8 AL0 AT0` |

- The slingshots also take the other coils on their side, for cabinets without contactors at the back. If you have those, move E108 to the back left,
  E105 and E109 to the back center, and E106, E107 and E110 to a contactor on the right.
- `I` is the strength of the shaker. It never runs longer than 3 seconds at a time.
- The MX lines need an area (`AL0 AT0` is the whole strip). Without one, DOF takes the strip for a single lamp.
- Colors: teal is `Dark_turquoise`, purple `Blue_violet`, cobalt `Blue`, and the lantern `Amber`. `Red` is only for bad things: the lantern is out, or a ball drains.

In Visual Pinball's own settings you can choose for flippers and for contactors whether you want the toy, the sound, or both. The table follows that.
