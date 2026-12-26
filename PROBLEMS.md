# Problems

What is wrong with the virtual table right now, found by players or by the tests. New ideas go in [TODO.md](TODO.md), and work on
the real machine in [PLAN.md](PLAN.md).

Each problem has a number that stays the same. A fixed one moves to the bottom, with the release that has the fix.

## From testers

New reports go here first. For each one:

- what happened, and what should have happened
- where on the table, or which mode was running
- the table version, and desktop, cabinet or browser
- how often: once, sometimes, every time

## Open

| # | Problem | What we know | Next step |
|---|---|---|---|
| 1 | The combo mode of the right crystal doesn't feel good to play | Said during play, without a decision on what should change | Decide what to change |
| 2 | The full game test failed twice, then passed 4 of 4 | Cause not found. It may have been the ball count (number 4): since that fix it passed 2 of 2 | Close it if it keeps passing until the next release |
| 3 | `virtual/scripts/vpx-glf.vbs` says at the top that it has two changes for this table, but it has more | The ball save and ball count fixes changed it too. They are marked `VC` in the code | Correct the list at the top |
| 7 | With the new physics, balls bounce more at the entry of the mine shaft (the hoist) | Seen in play. Of 72 balls into the entry, 24 came back out | On trial: the ball now drops in a hole under the shed, and 3 of 72 come back out (`test hoist`). The user is fine with it. The roof now hides the hole. The real mech is drawn, with a deeper hole (38 mm) and a printed hood with one even curve. Once a printed one works, the table should follow |
| 8 | With the new physics, the left ramp is harder to hit from the upper flipper | About half as many flip times make the shot: 5 of 28 evenly spaced ones, against 10 of 28 with the old physics. The fix of the feed (number 6) didn't change that | Play it first. If it is too hard, make the entry of the ramp more forgiving |
| 9 | With the new physics, a plunge below about 75% of full strength can roll back down the clear ramp | It was about 60% with the old physics | Decide whether that is fine, since a full plunge always makes it |
| 10 | The D-I-G targets and their inserts are not where the real machine will have them | A real target bank is wider, so in the drawing of the real playfield it is 8 mm (15 units) more to the middle and 4 mm (7 units) further up. Its inserts, the left orbit's gem, and the arrow and gem of the right lane moved too, see `shift` in `physical/parts.toml` | Move them in the table in one go, as the print has to be composed again: the frames of the inserts are in it. Then check that the left orbit is still easy enough to hit: the targets stick out a bit further beside it |
| 12 | The track of the plunger lane starts too early for the real machine | The ball lies in a carved groove first, which ends 162 mm (300 units) further up | Start `PlungeWire4` at y 1435, then run `test skill` and check the plunge strength |
| 13 | The four targets around the Mana Well are 6.5 mm (12 units) further back on the real machine | Real 1 in targets need wood between their slots, and room for the magnet's coil | Move them back by that much along the way they face, then check that the ball still gets in and out of the Mana Well |
| 14 | The two spinners are 9 and 7 mm (17 and 13 units) from where the real machine will have them | The real spinners are wider, and need room for their optos: see `shift` in `physical/parts.toml` | Move them once the left return ramp has been designed, as that decides the place of the left one. The lanterns and their light move with them |
| 16 | A ball dropped from the air behind the hood of the mine can come to rest there | Only in `test ball-traps` (shots 346 and 351 of 384), not on every run, and never reported from play. The roof of the shed is above that spot | Find out if a shot can get there. If so, close the spot |

## Fixed, not released yet

| # | Problem | Fix |
|---|---|---|
| 4 | With more than one ball in play, a ball save could go wrong, or the count of balls in play could be off, so a ball ended too early or not at all | On `main` since 0.4.0. `test multiball-saves` checks it |
| 5 | Seen twice in play: a ball got stuck behind the right crystal, where the upper track ends at the clear ramp | There was a hole down to the playfield between the ramp, the cave wall and the orbit guide. The ramp now has a clear flange over it that rolls the ball back into the ramp, and the slot behind the track is filled. `test ball-traps` checks it |
| 6 | With the new physics, the ball sometimes dropped forward out of the clear ramp, so there was much less time before the upper flipper shot. Some full plunges didn't make it up that ramp and rolled back | Only on `main`, never released. The guide in the top corner no longer brakes the ball, the level part of the ramp does, the end of the ramp is tighter, and the guide that the plunged ball flies over is lower |
| 15 | The apron was too tall for a real machine's glass: its crystals reached 111 mm, its rock 84 mm | The crystals now stay in the rock and only their tips break through. The highest point is 70 mm, where there should be about 85 mm. That space is worked out from the LotKO cabinet, not measured: see `physical/QUESTIONS.md` |

## Fixed

Nothing here yet. Fixes up to 0.4.0 are in the git history.
