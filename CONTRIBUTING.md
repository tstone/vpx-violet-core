# Working on Violet Core

The table is checked in as a folder of separate files, `virtual/table/`, so changes can be reviewed and merged.
One script, `virtual/scripts/vc.py`, turns that folder into a playable `.vpx` and back.

## Set up

You need git and [uv](https://docs.astral.sh/uv/getting-started/installation/). uv downloads the right Python and the
libraries the script uses, so there is nothing else to install.

```
uv run virtual/scripts/vc.py setup
uv run virtual/scripts/vc.py build
```

`setup` downloads the exact VPX build the table is made with (118 MB, Windows). If you already have VPX 10.9, point to it
instead: `uv run virtual/scripts/vc.py setup --vpx <path to the VPX program>`.

`build` puts the playable table in `dist/`, with its backglass beside it.

Everything is tested on Windows only. VPX also runs on Mac and Linux, and the script should work there with `setup --vpx`,
but nobody has tried it yet.

## Make a change

Edit the files in `virtual/table/` and build again, or use the VPX editor:

1. `uv run virtual/scripts/vc.py build`, then open `dist/Violet Core.vpx` in VPX.
2. Make your changes, save, and close VPX.
3. `uv run virtual/scripts/vc.py unpack` brings them back into `virtual/table/`.
4. `uv run virtual/scripts/vc.py test` checks that the plunger still sends the ball where it should.
5. Commit, and open a pull request.

To try the table without building it, choose **Open Pack Folder** in VPX 10.9 and pick the `virtual/table/` folder.

`build` stops if the built table has edits you have not unpacked, and `unpack` stops if `virtual/table/` has uncommitted changes,
so neither one overwrites your work.

## Commands

Run each one as `uv run virtual/scripts/vc.py <command>`. Add `-h` to see its options.

| Command | What it does |
|---|---|
| `setup` | Gets VPX (once) |
| `build` | Builds the table into `dist/`. First it compiles the script with Windows' own VBScript, which is stricter than the script engine of some VPX versions, and stops at a syntax error. `test` does the same (on other systems this check is skipped) |
| `unpack` | Brings VPX editor changes back into `virtual/table/` |
| `test` | Plays a copy with a scripted ball and checks how high it got. `test game` (`--seconds 240`) plays a whole two-player game. `test modes` (`--seconds 165`) plays the crystal modes. `test reverse-ramp`, `test switches` (`--seconds 110`), `test effects`, `test ball-traps`, `test hoist` (shots at the mine: how many it catches, and whether the coil gets them up), `test fork` (the ball lock of the center crystal: catching, holding, letting go), `test diverter` (the flag in the clear ramp, and its target), `test dof` (the events for the toys of a cabinet, and that none stays on), `test tilt` (`--seconds 150`, tilts at the start of a multiball: the game has to go on), `test inlanes` (`--seconds 150`, balls roll through both inlanes, and it counts how many get in), `test magnet` (Mana Well throws stay off the drain), `test well` (the well's targets, the shot at the right lane beside them, and both spinners), `test dig` (`--seconds 260`, the left orbit and the D-I-G bank beside it), `test outlanes`, `test crystal-saves` (the ball save when the center crystal lets the ball go), `test multiball-saves` (ball saves during a multiball, and the check of GLF's ball count at every drain), `test skill` (`--seconds 170`, the skill shots), `test cart` (`--seconds 130`, the ore cart), `test apron` (hopping balls don't end up on the apron), `test power` (the lights going out after a drain), `test finale` (`--seconds 300`, the Mother Lode and the end of the game after it), `test callouts` and `test music` run the others (give ball-traps `--seconds 530`, music `--seconds 280`, callouts `--seconds 200`) |
| `sounds` | Cuts the effects and cave ambience out of the recordings in `sounds/raw/` |
| `capture` | Saves a picture of the table to `dist/shots/` |
| `render-art` | Renders the playfield print from `art/playfield/`; `--apply` puts it in the table and in the baked light on the floor. Needs Edge or Chrome |
| `release` | Maintainers only, see below |
| `web` | Makes the browser version in `dist/web/`, see below |

On Windows, `test` and `capture` run VPX on a hidden desktop, so you can keep working. On other systems a window opens.

To add a ball test, copy `virtual/scripts/rigs/plunge.vbs` and change its shots (`PTShoot x, y, speed x, speed y`).
`_start.vbs` goes in front of every test: `PTReady` starts a game and `PTLive` is the ball in play. Let a ball roll off a switch
before you move it, or VPX thinks it is still there and that ball won't trigger the switch again.

## What is where

The repo has two halves. `virtual/` is the Visual Pinball table with everything that builds it, and `physical/` is the real machine,
which is only starting (see `PLAN.md`). What both use is at the top: the art, the sounds, the music and the rules.

| Folder | What it holds |
|---|---|
| `LICENSE.md` | Which license covers what, and the files that are not ours. Add anything you bring in from somewhere else to its list. `LICENSES/` holds the full texts |
| `PLAN.md`, `PROBLEMS.md` | What comes next, including the real machine, and what is wrong with the table now |
| `RULES.md` | How the game plays. Keep it in step with `virtual/table/script.vbs` |
| `DOF.md` | The events that the table sends to the toys of a cabinet. Keep it in step with "Toys of a cabinet" in `virtual/table/script.vbs`. Nothing about one cabinet belongs in there or in the script |
| `virtual/table/` | The table: `script.vbs`, one JSON file per part in `parts/`, and the pictures, 3D models, sounds and materials |
| `virtual/backglass/` | The backglass, 16:9. It comes without window settings, so everybody keeps their own screen setup |
| `virtual/dmd/` | Pictures and fonts of the score panel, made by `uv run art/dmd/build.py`. The script draws the score on them: see `PanelDraw` in `script.vbs` |
| `virtual/table.ini` | Optional, and ignored by git: your own VPX settings for **Open Pack Folder** |
| `art/raw/` | Source pictures (so far all from Midjourney), in the order they were made; `set1/cut/` holds the cut-out pieces. `set6` is the three mine carts and `set8` the FILL MINE CARTS, ACTIVATE CRYSTALS and KEEP OUT signs: their `cut.py` cuts them out |
| `art/playfield/` | The script that composes the playfield print, and its data. `gems.py` makes the gem inserts, `carts.py` the gem pyramids in the carts, `bonus.py` the clear 2X to 4X inserts, `lantern.py` the lantern, its inserts, the flames under the spinners and the lantern on the spinner blades, `targets.py` the tools on the D-I-G drop targets and the mine lamp's light on them, `vein.py` the crack to the Mana Well, which lights up through the print, `miner.py` the three dots behind the captive ball's insert, `spots.py` the gem inserts at the captive ball and the ore cart and the circle at the kicker target |
| `art/apron/` | `apron.py` builds the 3D apron (timber wall, rocks, crystals, card boards, plunger cover) with Blender 5.3: `blender -b --factory-startup -P art/apron/apron.py`, and `-- draft` at the end for a quick look. `cards.py` makes stand-in pictures for its two cards; to use your own, save them over `virtual/table/images/ApronCard_Rules.png` (left) and `ApronCard_Title.png` (right), 1620x882 or the same shape |
| `art/spires/` | `gradient.py` paints the light of the three crystal spires from blue at the foot to pinkish purple at the tips, by height on their meshes: `uv run --with numpy --with pillow art/spires/gradient.py` |
| `art/props/` | Finished art pieces, and the one-off Blender scripts that made them, kept for reference. `scripts/chute.py` makes the ore chute at the end of the left wireform, `scripts/shed.py` the mine shed over the lane into the hoist, `scripts/loop_ramp.py` the clear ramp around the right crystal. `scripts/mine_entry.py` makes the hole and the steel hood under the shed, and needs only uv, and so does `scripts/fork.py`, which makes the target and the two pins at the center crystal, and `scripts/side_bands.py`, which lays out the posts, rubbers and plastics above the outlanes (then `art/playfield/plastics.py` draws the plastics' picture again) |
| `sounds/` | `clips.toml`, the list of effects to cut from recordings, `cave.flac`, the reverb they share, and where the recordings come from |
| `virtual/scripts/` | `vc.py`, the ball tests, the library that runs the game (see below), and the VPX settings the tests use |

## Game

Players, balls, the trough, ball save and tilt are run by the [VPX Game Logic Framework](https://github.com/mpcarr/vpx-glf)
(GLF). `virtual/scripts/vpx-glf.vbs` is a fixed copy; the top of the file says which version, and what was changed in it. `build` puts it next
to the table, where the table script loads it. If you open the `virtual/table/` folder itself in VPX, it is read from `virtual/scripts/`. Its settings for this table are in `virtual/table/script.vbs`, under "Game", together with
the points. GLF saves the last scores in `VioletCore_glf.ini`.

The trough is under the apron: kickers `swTrough1` to `swTrough3`, in a line from the drain to the plunger lane. GLF kicks the balls
along it at a fixed angle, so keep them in line. GLF has its own `Hit` and `UnHit` code for `Drain`, the trough kickers and everything
in the `glf_switches` collection, so `virtual/table/script.vbs` can't have those.

## Physics

The physics follow VPin Workshop's (VPW) example table, set up for this table by apophis. What a ball hits gets its bounce and friction from one of
the `zCol_` materials (metal, wood, ramp, rubber and so on), so give a new part the right one instead of numbers of its own. The rubbers
you see are only for looks: balls hit the invisible `zCol_Rubber_` parts in the same place, so move both. The script side is in
`virtual/table/script.vbs`, under "VPW physics".

`Ramp006`, the entry of the left ramp, has numbers of its own: the ramp material, but with a bounce of 0.3 instead of 0.5. With 0.5 the usual shots
from the upper flipper bounced back down at the bend. It has the same shape as the printed ramp in `physical/parts/ramps`,
and so do `Ramp005` and `Ramp005_Top`, `Ramp013` and `Ramp015`: change both together. Their invisible lids (`LeftLid`, `CornerLid`) stand in for walls that lean in.

The way from the plunger to the upper flipper has its own numbers too, so that every ball gets there, waits the same short time and drops straight down:

- `ShooterGuard`, the guide in the top corner: friction 0.1. With the metal material the ball lost most of its speed there, and some full plunges rolled back.
- `Ramp009` and `Ramp010`, the clear ramp: bounce 0.3, friction 0.05 on the climb and 0.3 on the level part, which brakes the ball before the drop.
- `BallDropU_Stop`, the ring at the end: hardly wider than the ball, friction 0.3.

## Sounds

The machine's own sounds (flippers, slings, ball hits) are plain files in `virtual/table/sounds/` and stay without reverb.

Effects, callouts and ambience (`SFX_`, `VO_` and `Amb_`) are cut from longer recordings. `sounds/clips.toml` says where each cut goes and how
much of the shared cave reverb it gets. That reverb is `sounds/cave.flac`, a click recorded through a reverb plugin, so you
don't need the plugin. Change the list, then run `uv run virtual/scripts/vc.py sounds`. You only need this to change the
clips: the finished ones are already in `virtual/table/sounds/`. The recordings are not in the repo, because their license does
not allow passing them on as they are. `sounds/SOURCES.md` lists them, to download into `sounds/raw/`.

How loud and how often they play is set in `virtual/table/script.vbs`, under "Effects and cave ambience".

## Music

The music is made in Ableton Live; the set is in `music/`. The table plays 8-bar clips from it, the `Mus_` files in
`virtual/table/sounds/`, and the script picks which ones play together: see "Music" in `virtual/table/script.vbs`. Each clip is recorded on
its own from the first beat, at 90 beats per minute, with 8 seconds after its last beat for the echo to die away. Clips that can
follow themselves are in there twice, as 1 and 2.

## Lighting

The light is baked: glow models with the lamp light painted in, laid over the table and switched by the table script.
The bake scripts and the Blender scripts for the 3D models, except the apron's, are not in the repo yet, so the light and most models
can't be rebuilt from here for now. Moved parts may keep some glow in their old place until the next bake.

## Make a release

Needs the [GitHub command line tool](https://cli.github.com), logged in once with `gh auth login`. Commit and push first, then:

```
uv run virtual/scripts/vc.py release 0.1.0
```

This uploads the zip as a **draft** release. Check it on GitHub and publish it there, or add `--publish` to skip the draft.
`--dry-run` builds the zip and uploads nothing.

## Browser version

The repo's GitHub Pages site is VPX's own web player, with the newest release's zip next to it. `virtual/web/violet-core.js` is
added to the player's page: it downloads that zip and opens the table, instead of showing the table picker.
`.github/workflows/web.yml` makes and publishes it each time a release is published (not a pre-release), or when you run it from the
Actions tab. It needs **Settings → Pages → Source: GitHub Actions** once.

To try it on your computer:

```
uv run virtual/scripts/vc.py web --serve
```

This builds the table, makes the site in `dist/web/` and serves it at `http://localhost:8000/`; `--table <zip>` uses a release zip
instead of building. Open it in Chrome, Edge or Firefox. The player's service worker turns on what it needs (cross-origin isolation)
and reloads the page once.

`vc.py` pins the web player's VPX build (`VPX_WEB_ZIP`, its checksum and its source commit). To move to a new one, change all four lines.
`web` stops if VPX's page no longer has the spots `violet-core.js` is added at. The loader calls the page's own functions
(`importTableFiles`, `setStatus`), so check it against the new page.
