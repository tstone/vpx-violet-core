# Violet Core

A gem mining adventure for [Visual Pinball X](https://github.com/vpinball/vpinball)

![The Violet Core table with its score panel](docs/violet-core.png)

**Status: in-development.** You can play a full game with 1 to 4 players, 3 balls, ball save and tilt, collect gems into three
mine carts and ship them, play the modes of the three crystals, and end it with the Mother Lode, a finale at the
Mana Well. The points are first guesses. The plan is real modes for the outer two crystals, and music for the finale.

## Play it

1. Get [Visual Pinball X 10.9](https://github.com/vpinball/vpinball/releases).
   The table is made and tested with build `10.9.0-7328` on Windows.
2. Download the newest `Violet-Core` zip from this repo's [Releases](../../releases) and unzip it.
   Keep the files together: the table, its backglass, the `dmd` folder (the score panel), and `vpx-glf.vbs`, which runs the game.
3. Open `Violet Core.vpx` in Visual Pinball X and press play.
4. On a cabinet, give the backglass and the score view their own screens in the settings of Visual Pinball X.
   The score panel is made for a full DMD screen (16:9). On a normal computer it shows at the top right by itself.
   For solenoids, a shaker, lights and other toys, see [DOF.md](DOF.md).
5. Press Start (the `1` key unless you changed it). No coins needed. Press it again during ball 1 to add a player, up to four.

### In your browser

[Play Violet Core in your browser](https://tstone.github.io/vpx-violet-core/), with no install. It runs the web version of
Visual Pinball X 10.9, which is still in beta, so expect some rough edges. It needs a recent Chrome, Edge or Firefox on a
computer. The first visit downloads about 160 MB. High scores and settings may not be kept between visits.

[RULES.md](RULES.md) explains how to score, and what the lights mean.

Press F12 during play to choose 3 or 5 balls and how easily the table tilts.

## Report a problem

[Open an issue](../../issues) and include:

- what happened, and what you expected
- the table version (in the zip's name) and your VPX version
- a screenshot, which helps most when a ball gets stuck or something looks wrong

## Credits

The game logic is the [VPX Game Logic Framework](https://github.com/mpcarr/vpx-glf) by mpcarr, under the MIT License.

The physics are tuned by apophis, on the VPW physics code by nFozzy, rothbauerw,
iaakki, Wrd1972, apophis and the VPW team.

The score panel uses the typeface Fredoka One by Milena Brandao, under the SIL Open Font License.

The callouts are made with [elevenlabs.io](https://elevenlabs.io), and the effects come from recordings on [Pixabay](https://pixabay.com),
listed in [sounds/SOURCES.md](sounds/SOURCES.md).

## License

Play it, share it, change it and build it for yourself, but don't sell it, on its own or as part of something else (CC BY-NC-SA 4.0).
The tools in `virtual/scripts/` and `virtual/web/` are MIT. Some sounds and pictures belong to others. [LICENSE.md](LICENSE.md) has the details.

## Work on it

See [CONTRIBUTING.md](CONTRIBUTING.md) for building the table and changing it.
