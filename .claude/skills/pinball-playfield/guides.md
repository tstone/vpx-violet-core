# Ball guides

The walls that a ball rolls along. On a finished machine they are strips of stainless steel. In stage 1 they are printed, and the ball side stands exactly where the steel will be, so the
shots stay the same later. `guide.py` beside this file draws them from a `draft.toml` in `physical/parts/guides/NAME`.

## How LotKO does it

Measured on the owner's 3D model. This is the goal for stage 2.

- Steel strip, 1.5 mm thick and 25.4 mm high. It floats 2.5 mm above the board, on narrow legs that go into holes in the board.
- **Guides that may need adjusting have a bent tab with a slot:** 4.2 mm wide, 7.5 to 10.6 long, on a tab about 18 mm wide.

## Stage 1, printed

| | |
|---|---|
| Wall | 3 mm thick, 27.9 high: the top of a steel one. All of the thickness is behind the ball side |
| `[[foot]]` | Behind the wall, for a #6 wood screw with a washer from above. **A slot across the guide,** 4.2 mm wide, moves it 3 mm each way. Two ribs carry the hit from the wall into the foot |
| `[[strip]]` | 8 mm wide and 5 high, along the bottom of the back. Without it a printed wall bends 6 mm between two feet on a hard hit. With it, it is as stiff as 1.5 mm steel |
| `[[block_foot]]` | Where no screwdriver gets to it from above, below a ball path: an M3 insert, and a screw from below through a 5.5 mm hole with a wide washer. Moves about 1 mm |
| `[[solid]]` and `from_below` | Where a ball passes on both sides, there is no room for feet: a solid piece at least 8 mm wide, with M3 from below. Doesn't move |
| `[[slot]]` and `[[solid]]` with `high` | The same slot in the floor of a hollow guide, for a corner that no ball gets to |
| `[[seat]]` | Below the spacer of a ball path that hangs over the guide: a foot of 1/8 in with a 5.5 mm hole. The screw of the spacer holds both. `out` is how far its middle is behind the ball side |
| `loose = true` | Wide holes for `from_below`: a guide without feet that still moves about 1 mm |
| `high` and `[[cut]]` | A wall higher than the others, and room for something else: a rail, a hood, a ball that comes over it |

- **A foot every 70 to 100 mm,** and one near each end. A side rail right behind the wall also holds it.
- A foot needs 17 mm behind the wall, and room for a screwdriver above it. Plan the order: guides go on before the ball paths above them.
- Not every guide has to move. Fix the end that belongs to something else (a captive ball, a spinner) and put slots in the rest: the plastic gives enough.
- Start with every screw in the middle of its slot. When a shot is right, measure where the guide ended up, and move it in the virtual table.
- **Where one part takes over from another, the second one stands a few tenths further back,** seen from the ball that comes along. Check the height too: a plunged ball is 21 mm higher than the others.
- **Never cut a wall to less than 1.5 mm,** and only where something stands right behind it. Look at every cut close up: one had gone right through.
- `check` also says which screws can't be reached. "Put the guide on first" is fine, a screw from below with a mech in its way is not.
- Butt a guide against the upright of a spinner, half a millimeter behind it, so a ball never meets an edge.
- Below a ball path the guide has to stay under 28.5 mm.
- **At an opening in the board the opening decides, not the table's wall.** Around the trough the guide goes along the edge of the real cut, and closes the end where a ball could roll past. That was up to 16 mm from the table's wall.

**From below** a printed part is held by an M3 x 20 socket head screw with a washer, through a 3.4 mm hole in a 12 mm board, into a heat-set M3 insert (hole in the print 4.0 mm wide, 8 deep, insert up to 6 mm long). With `loose` or a
`[[block_foot]]` the hole in the board is 5.5 mm and the washer 9 mm wide. The assembly shows these screws.

**It has to print flat:** one side on the printer, nothing below it. A guide stands on the board, so that is its underside: every foot, strip and block starts there.

## Order of work

1. Ball side from the table: half the width of the VPX ramp beside its line, on the side of the ball. Fit two to five lines and arcs to it that touch without a corner. Within 1.5 mm is fine, less where the lane is narrow.
2. `plan`, `draw`, `check`, `look`. Then a `[[mech]]` in `parts.toml` with `replaces`, `make_parts.py`, `model.py`, `bom.py`.
3. After `draw` the `.sc` file is the original, as with the ramps. Before you change the draft of a drawn guide, run `same`: it says whether the file still is what the draft draws. `by_hand = true` in the draft when somebody changed it there.

Print them standing, as they are used, with a brim: 4 walls, PETG or ASA. Nothing has been printed yet.
