# Working on Violet Core

The table is checked in as a folder of separate files, `table/`, so changes can be reviewed and merged.
One script, `scripts/vc.py`, turns that folder into a playable `.vpx` and back.

## Set up

You need git and [uv](https://docs.astral.sh/uv/getting-started/installation/). uv downloads the right Python and the
libraries the script uses, so there is nothing else to install.

```
uv run scripts/vc.py setup
uv run scripts/vc.py build
```

`setup` downloads the exact VPX build the table is made with (118 MB, Windows). If you already have VPX 10.9, point to it
instead: `uv run scripts/vc.py setup --vpx <path to the VPX program>`.

`build` puts the playable table in `dist/`, with its backglass beside it.

Everything is tested on Windows only. VPX also runs on Mac and Linux, and the script should work there with `setup --vpx`,
but nobody has tried it yet.

## Make a change

Edit the files in `table/` and build again, or use the VPX editor:

1. `uv run scripts/vc.py build`, then open `dist/Violet Core.vpx` in VPX.
2. Make your changes, save, and close VPX.
3. `uv run scripts/vc.py unpack` brings them back into `table/`.
4. `uv run scripts/vc.py test` checks that the plunger still sends the ball where it should.
5. Commit, and open a pull request.

`build` stops if the built table has edits you have not unpacked, and `unpack` stops if `table/` has uncommitted changes,
so neither one overwrites your work.

## Commands

Run each one as `uv run scripts/vc.py <command>`. Add `-h` to see its options.

| Command | What it does |
|---|---|
| `setup` | Gets VPX (once) |
| `build` | Builds the table into `dist/` |
| `unpack` | Brings VPX editor changes back into `table/` |
| `test` | Plays a copy with a scripted ball and checks how high it got. `test reverse-ramp` runs the other ball test |
| `capture` | Saves a picture of the table to `dist/shots/` |
| `render-art` | Renders the playfield print from `art/playfield/`; `--apply` puts it in the table. Needs Edge or Chrome |
| `release` | Maintainers only, see below |

On Windows, `test` and `capture` run VPX on a hidden desktop, so you can keep working. On other systems a window opens.

To add a ball test, copy `scripts/rigs/plunge.vbs` and change its shots (`PTShoot x, y, speed x, speed y`).

## What is where

| Folder | What it holds |
|---|---|
| `table/` | The table: `script.vbs`, one JSON file per part in `parts/`, and the pictures, 3D models, sounds and materials |
| `backglass/` | The backglass and its window settings |
| `art/raw/` | Source pictures (so far all from Midjourney), in the order they were made; `set1/cut/` holds the cut-out pieces |
| `art/playfield/` | The script that composes the playfield print, and its data |
| `art/props/` | Finished art pieces, and the one-off Blender scripts that made them, kept for reference |
| `scripts/` | `vc.py`, the ball tests, and the VPX settings the tests use |

## Lighting

The light is baked: glow models with the lamp light painted in, laid over the table and switched by the table script.
The bake scripts and the Blender scripts for the 3D models are not in the repo yet, so the light and models can't be
rebuilt from here for now. Moved parts may keep some glow in their old place until the next bake.

## Make a release

Needs the [GitHub command line tool](https://cli.github.com), logged in once with `gh auth login`. Commit and push first, then:

```
uv run scripts/vc.py release 0.1.0
```

This uploads the zip as a **draft** release. Check it on GitHub and publish it there, or add `--publish` to skip the draft.
`--dry-run` builds the zip and uploads nothing.
