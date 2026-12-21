# Violet Core

A pinball table for [Visual Pinball X](https://github.com/vpinball/vpinball): an aetherpunk crystal mine with
three crystal spires, a mine-shaft hoist, a clear ramp and a captive-ball tube.

![Violet Core with its backglass](docs/violet-core.png)

**Status: early.** You can play a full game with 1 to 4 players, 3 balls, ball save and tilt, collect gems into three
mine carts and ship them, and play a stand-in mode for each of the three crystals. The points are first guesses.
The plan is a real mode for each crystal, the Flux Well as a fourth power-up, then a wizard mode.

## Play it

1. Get [Visual Pinball X 10.9](https://github.com/vpinball/vpinball/releases).
   The table is made and tested with build `10.9.0-7328` on Windows.
2. Download the newest `Violet-Core` zip from this repo's [Releases](../../releases) and unzip it.
   Keep the files together: the table, its backglass, the `dmd` folder (the score panel), and `vpx-glf.vbs`, which runs the game.
3. Open `Violet Core.vpx` in Visual Pinball X and press play.
4. On a cabinet, give the backglass and the score view their own screens in the settings of Visual Pinball X.
   The score panel is made for a full DMD screen (16:9). On a normal computer it shows at the top right by itself.
5. Press Start (the `1` key unless you changed it). No coins needed. Press it again during ball 1 to add a player, up to four.

[RULES.md](RULES.md) explains how to score, and what the lights mean.

Press F12 during play to choose 3 or 5 balls and how easily the table tilts.

## Report a problem

[Open an issue](../../issues) and include:

- what happened, and what you expected
- the table version (in the zip's name) and your VPX version
- a screenshot, which helps most when a ball gets stuck or something looks wrong

## Credits

The game logic is the [VPX Game Logic Framework](https://github.com/mpcarr/vpx-glf) by mpcarr, under the MIT License.

The score panel uses the typeface Fredoka One by Milena Brandao, under the SIL Open Font License.

## Work on it

See [CONTRIBUTING.md](CONTRIBUTING.md) for building the table and changing it.
