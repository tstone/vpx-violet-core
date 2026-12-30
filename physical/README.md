# The real machine

The design of a Violet Core you can build. It is a first draft: good for a paper print, not for cutting. [PLAN.md](../PLAN.md) says
what comes when.

| | |
|---|---|
| [parts.toml](parts.toml) | Which real part belongs to each part of the virtual table, what has to be made, and what only exists in the simulation |
| [playfield/playfield.pdf](playfield/playfield.pdf) | The playfield at full size, for a paper print |
| [playfield/playfield.dxf](playfield/playfield.dxf) | The same drawing for CAD and CNC, in mm |
| [playfield/playfield.sc](playfield/playfield.sc) | The board in 3D with all its cuts, for SolidCraft |
| `playfield/assembly.sc` | The board with the real parts on it. Not in the repo, make it yourself: see below |
| `parts/make_parts.py` | Makes the parts that only this table has, and exports those below. Everything that another table can use too, like screws, spacers, lane guides and control boards, is in `pinball-hardware` |
| `parts/*/*/*.sc` | This table's own parts, drawn in SolidCraft. Change these by hand, then run `make_parts.py` and `model.py`. `-flat.dxf` is for SendCutSend |
| `parts/mechs/*/assembly.toml` | What is in a mech of our own: kicking target, mine head shaft, ore cart. Each of their parts is a `.sc` file next to it, drawn where it sits in the mech. Change those by hand |
| `parts/ramps/*` | The printed ramps and their ball paths: `draft.toml` has the numbers of the first drawing, the `.sc` file is the original. How they are made is in the skill `pinball-printed-ramps`, see below |
| `parts/guides/*` | The printed walls that a ball rolls along, made the same way. See `guides.md` in the skill `pinball-playfield` |
| `mechs.py` * | Puts each mech together from its parts, as a `.sc` and a STEP file. `make.py` and `model.py` do that by themselves after a change. `--check` also lists what runs into each other, at rest and moving |
| `prints.py` * | Puts everything that has to be printed in one folder, `dist/prints`, turned the way it lies on the printer. The name of each file says how many |
| [BOM.md](BOM.md) | The master list: every part of the machine, and how many. `bom.py` * counts them from the drawing |
| [BOARDS.md](BOARDS.md) | Which FAST control boards, and which switch and coil goes on which |
| [wiring.toml](wiring.toml), `wiring.py` * | The list of cables, and the script that finds their way below the board. It writes [WIRING.md](WIRING.md) with every length, and three drawings, all seen from below: `playfield/boards.pdf` on normal paper (where each circuit board is screwed on, and what goes in which plug), and at full size `playfield/wiring-stage-1.pdf` and `playfield/wiring.pdf` |
| [QUESTIONS.md](QUESTIONS.md) | What still has to be measured or decided |
| [TEST_PRINTS.md](TEST_PRINTS.md) | Small prints that show whether a part fits its cutout |
| `make.py` * | Makes the PDF and DXF from the virtual table and the parts list. Also says what is in the table but not on the board yet |
| `playfield/table-seen.json` | How the parts of the table were when we last compared them with the real parts drawn by hand. `make.py` says which have changed since, `make.py --seen` writes it again |
| `model.py` * | The same, and the two 3D files |
| `playfield/lotko.py`, `playfield/lotko-board.dxf` | The board outline, apron holes and auto launch holes, taken from [LotKO](https://github.com/tstone/lotko-homebrew) |

The scripts with a * work for every table. They are in `tools/playfield` of the `pinball-hardware` repo, and you run them from this project. So this repo alone is enough to read and print the design, but not to make it again.

Still to come: the tipping ore cart. A stand-in keeps its room free.

## Making the drawing

After every change of the table or the parts list:

    uv run ../pinball-hardware/tools/playfield/make.py

It needs the `pinball-hardware` repo, with the cutouts and models of the real parts and the scripts for ramps and guides, next to this one. It stops when the table has a
part that the ball can touch and `parts.toml` doesn't mention, and it lists everything that doesn't fit yet,
and every rollover switch that a ball could miss.

How the playfield is designed, and what went wrong before, is in two skills for Claude Code: `pinball-playfield` and `pinball-printed-ramps`. They are in `.claude/skills` of the
`pinball-hardware` repo, as they are for every table. To use them here, link both folders into `~/.claude/skills`.

## The 3D files

    uv run ../pinball-hardware/tools/playfield/model.py [--up]

This makes the drawing and both SolidCraft files, and lists the parts that run into each other. It needs SolidCraft. Don't change these
two by hand: the next run writes them again. Change the table, `parts.toml` or the script.

`assembly.sc` links the models in `pinball-hardware`. A linked model is also copied into the file, and most of those models are not ours
to share. So git leaves `assembly.sc` out: **don't publish it**. The same goes for the assembly of the mine head shaft, but not for the parts in them. `playfield.sc` holds only our own board.

Studs, T-nuts, sleeves, twist screws and other machine screws are in it too, and the script prints how many of each. They come from the
`[[hardware]]` rules in `parts.toml`, so a new post gets its stud without extra work. Other nuts, washers and wood screws are not in it: they follow from the holes
in the board.

The parts are in groups, each a component of its own: board, lower third, plunger lane and trough, left orbit with D-I-G, mine, center crystal, back left ramps, right side with the helix, and Mana Well. `[[group]]` in `parts.toml` says what
goes where, and the script stops when a new part is in none. A part is called after what it does there, and then its part number.

**Another thickness of the board** goes in one place, `thickness` in `parts.toml`. Then run `parts/make_parts.py` and `model.py`. The spacers of the flippers, the ball lock and the backboard get their new size (a part of `pinball-hardware` gets a copy in `parts` for that), and
everything below the board moves along. Lengths of screws stay: look at those yourself when it changes by more than about half a millimeter.

The rubbers are in it too: `[rubbers]` in `parts.toml` says which posts they go around.

The flipper bats stand at rest, at the angle of the virtual table. `model.py --up` makes a second assembly in `.work` with all of them up, and lists what they run into there.

The captive ball is not in it yet.

## The drawing

Seen from above, up is away from the player, 0,0 is the middle of the 514.1 x 1143 mm (45 in) board. Each layer says what to do:

| Layer | |
|---|---|
| `BOARD`, `THROUGH` | Cut all the way through |
| `CBORE_1.65`, `CBORE_1.3` | Cut that many mm deep from the top, for screw heads. The shallow ones are where the ball rolls |
| `CARVE_SHOOTER_LANE` | The edge and the middle of the shooter lane. Carve it from `playfield.sc`: a half round groove, 9.5 mm deep at the front edge and level with the board at its end |
| `POCKET_BELOW_7.5` | Cut 7.5 mm deep from below |
| `SCREWS_BELOW`, `SCREWS_TOP` | Places for wood screws. Don't cut them |
| `MARK_...`, `TEXT` | Only to look at: guides, blocks, ramps, inserts with their light boards, and the room that mechs take below the board |

The shooter lane needs a ball bit: 1/4 in, and 1/8 in for the last 90 mm. At the front edge only 2.5 mm of wood is left below it.

The PDF is one page of 554 x 1218 mm. Print it at 100%, and measure the 200 mm line at the top first.

You may build the machine for yourself, not sell it: see [LICENSE.md](../LICENSE.md).
