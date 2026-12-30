# Inserts

An insert needs three things in one place: a hole in the wood, a light below it, and a player who can see it. Mechs want the same
space. So inserts are reserved early, before anything that can still turn or move.

## 1. Say what each insert is for

Make a list before placing anything: name, what it tells the player, group, shape. Drop those that say the same as another one.

| Class | Examples | How free is its place |
|---|---|---|
| A. Tied to a shot | arrows, gem or mode light of a shot | Only along the line of the shot |
| B. Tied to a part | rollover lanes, D-I-G beside its targets, spinner | A few cm, still next to its part |
| C. A group | gem grid, bonus X, map | The whole group moves, its order stays |
| D. Free | Shoot Again, status lights | Anywhere the eye goes, mostly between the flippers |

## 2. Choose sizes

Printed inserts can have any shape, bought ones can't. Violet Core's are printed in PCTG, so the first point below and the 1.5 mm corners count.

- Few sizes and shapes, and the same size for the same meaning. Another size needs a reason.
- Common round sizes are 5/8, 3/4, 1, 1-3/16 and 1-1/2 in. Arrows are sold at 1-1/2 in long.
- Own shapes (a crystal) have to be milled or cast. Decide that per shape, not per insert. The router leaves 1.5 mm corners.
- Measure the inserts you really bought before cutting. They are made a bit too high, and are sanded flush.

## 3. Reserve the place

- The hole: 3 mm of wood to every other cut and every other insert. The pocket is 6.35 mm deep, with a smaller hole through the rest,
  so the insert sits on a ledge 1.57 mm wide.
- The light: a board of 31.8 x 10.2 mm in one of 36 directions, 1 mm away from every mech, bracket and T-nut, and clear of
  the boards of its neighbors. For a tight group (gem grid, map) one board of our own with all the LEDs is simpler than many small ones.
- The height: 3 mm below the board is enough for a light board. A thin bracket may pass below it, a coil may not.
- The view: not under a ramp or plastic, and not hidden behind a flipper bat at rest.
- The ball: not in a pocket, slot or scoop opening. Rolling over it is fine.

The drawing and `playfield.sc` show all this as layers to look at, for checking only: `MARK_INSERTS` for the inserts, `MARK_LIGHTS` for
their light boards.

## 4. When it doesn't fit

Try these in order. The first ones cost the least.

1. **Turn the mech** to another direction (`free` in `parts.toml`).
2. **Turn the light board,** or use one board for the group.
3. **Move the insert** along its shot, or its whole group (`[inserts.shift]`). Never move one insert out of a row.
4. **Move the switch** along its lane. It must stay where a ball can't miss it, see "Switches" in [SKILL.md](SKILL.md).
5. **Another mount of the same part.** A target's bracket can be in front or behind.
6. **Another mech** for the same job.
7. **Move the shot.** That is a change of the game: do it in the virtual table, and play it.

Never solve it by making one insert smaller than the others of its kind.

A light that can't be right below its insert can be next to it, shining into a white printed cup. Last resort: it is dimmer.

## 5. When to cut

- Stage 1: marked, checked, not cut.
- During stage 1: every shot that moves takes its class A inserts with it.
- Stage 2: test a real insert of each size in scrap of the same sheet, then cut them all.

## State of Violet Core

50 inserts are checked by `make.py`: wood to other cuts, wood to each other, mechs below, a light board for each.

- All 50 are clear of the mechs and can have their own light board.
- The table uses ten sizes, some almost the same: rounds of 16.1, 16.7, 19.4 and 20.1 mm. As 3/4 in rounds (19.05 mm) all of
  these, and the 27 gem lights, still have at least 3 mm of wood around them.
- The three groups of six gems of the cart are 21 to 24 mm apart, tighter than the light boards are long. `make.py` finds a place for every light board, but plan one board of our own per group, about 75 x 70 mm. Nothing hangs below them now: keep it so.
- Three dots of 10.2 mm (`MinerDot1` to 3) are smaller than any size found in shops: one light board with a printed cover, or 5/8 in.
