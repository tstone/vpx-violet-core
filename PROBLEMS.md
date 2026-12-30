# Problems

What is wrong with the virtual table right now, found by players or by the tests. New ideas go in [TODO.md](TODO.md), and work on
the real machine in [PLAN.md](PLAN.md).

The first question for a new one: does it change something in the CAD? That decides which list it goes in. Each problem has a number that stays the same. A fixed one moves to the bottom, with the release that has the fix.

## From testers

New reports go here first. For each one:

- what happened, and what should have happened
- where on the table, or which mode was running
- the table version, and desktop, cabinet or browser
- how often: once, sometimes, every time

## Open, and it affects the real machine

The shape or place of something that the CAD has too. Gone over with the owner one by one.

| # | Problem | What we know | Next step |
|---|---|---|---|
| 7 | With the new physics, balls bounce more at the entry of the mine shaft (the hoist) | Seen in play. Of 72 balls into the entry, 24 came back out | On trial: the ball now drops in a hole under the shed, and 3 of 72 come back out (`test hoist`). The user is fine with it. The roof now hides the hole. The real mech is drawn, with a deeper hole (38 mm) and a printed hood with one even curve. Once a printed one works, the table should follow |
| 8 | With the new physics, the left ramp is harder to hit from the upper flipper | About half as many flip times make the shot: 5 of 28 evenly spaced ones, against 10 of 28 with the old physics. The fix of the feed (number 6) didn't change that. The printed ramp has the same entry, 65 mm wide. It is held by wood screws and tabs, so moving it later costs a print, not a new board | Play it first. If it is too hard, make the entry of the ramp more forgiving |
| 10 | The D-I-G targets and their inserts are not where the real machine will have them | A real target bank is wider, so in the drawing of the real playfield it is 5 mm (10 units) further up. Its inserts, the left orbit's gem, and the arrow and gem of the right lane moved too, see `shift` in `physical/parts.toml` | Move them in the table in one go, as the print has to be composed again: the frames of the inserts are in it. The shots are fine there: tested with the targets at their real place and as far apart as the real ones, the left orbit lets as many shots through as before, and all three targets can be hit without a gap (`vc.py test dig`). So the board can be cut like this |
| 16 | A ball dropped from the air behind the hood of the mine can come to rest there | Only in `test ball-traps` (shots 346 and 351 of 384), not on every run, and never reported from play. The roof of the shed is above that spot. On the real board a ball that rolls can't come to rest anywhere but in the trough (worked out from the 3D assembly, for a machine at 6.5°). The spot right behind the hood is covered there. Behind it, between the guides around x -158, y 242, is a closed pocket that a ball could only fall into from above | Decide whether that pocket needs a cover in stage 1, or a plastic in stage 2 like the others behind the guides |

## Open, only the virtual table or the rules

Nothing in the CAD depends on these, so they wait. One that stays here for long without anybody running into it again probably wasn't a problem: take it out.

| # | Problem | What we know | Next step |
|---|---|---|---|
| 1 | The combo mode of the right crystal doesn't feel good to play | Said during play, without a decision on what should change | Decide what to change |
| 18 | `test magnet` fails in 2 of 3 runs, always on its last throw | A very fast ball from the right side of the Mana Well sometimes gets pushed far to the left. It hits the left slingshot, bounces around for a while and then drains down the middle. It doesn't go straight to the drain, which is what the test is for | Look at what pushes it, then make the test count only the first way down |

## Fixed, not released yet

| # | Problem | Fix |
|---|---|---|
| 9 | With the new physics, a plunge below about 75% of full strength can roll back down the clear ramp | Closed, no change: a full plunge always makes it, and a ball that rolls back just returns to the plunger |
| 12 | The track of the plunger lane starts earlier than on the real machine | Closed, no change: with the printed shape the balls land in the same places |
| 13 | The four targets around the Mana Well were 6.5 mm (12 units) further back on the real machine | Moved in the table, with the machine behind them and its baked light. The block behind them has the outline of the real one. They move away from the shot at the right lane: the same 17 of 24 shots across a fan go in as before, and none touches a target (`test well`) |
| 14 | The two spinners were 9 and 7 mm (17 and 13 units) from where the real machine has them | Moved in the table. Both still turn (`test well`). The flame inserts below them stay where they are, on the board too |
| 19 | A tilt right after a multiball started stopped the game for good: the flippers stayed dead, and no new ball came. If an extra ball was just on its way to the plunger, the game went on, but no multiball sent its extra balls any more | GLF waited for balls that the tilt had kept in the trough: the script now ends the tilt once all balls have been in there for 2 seconds. And GLF ignored the switch in the plunger lane during a tilt, so it lost track of the ball there: now it keeps counting. `test tilt` checks both |

## Fixed

### 0.5.0

| # | Problem | Fix |
|---|---|---|
| 2 | The full game test failed twice, then passed 4 of 4 | It was most likely the ball count (number 4). It has passed every time since that fix |
| 3 | The note at the top of `virtual/scripts/vpx-glf.vbs` left out some of its changes for this table | The note is complete now |
| 4 | With more than one ball in play, a ball save could go wrong, or the count of balls in play could be off, so a ball ended too early or not at all | `test multiball-saves` checks it |
| 5 | Seen twice in play: a ball got stuck behind the right crystal, where the upper track ends at the clear ramp | There was a hole down to the playfield between the ramp, the cave wall and the orbit guide. The ramp now has a clear flange over it that rolls the ball back into the ramp, and the slot behind the track is filled. `test ball-traps` checks it |
| 6 | With the new physics, the ball sometimes dropped forward out of the clear ramp, so there was much less time before the upper flipper shot. Some full plunges didn't make it up that ramp and rolled back | The guide in the top corner no longer brakes the ball, the level part of the ramp does, the end of the ramp is tighter, and the guide that the plunged ball flies over is lower |
| 15 | The apron was too tall for a real machine's glass: its crystals reached 111 mm, its rock 84 mm | The crystals now stay in the rock and only their tips break through. The highest point is 70 mm, where there should be about 85 mm. That space is worked out from the LotKO cabinet, not measured: see `physical/QUESTIONS.md` |
| 17 | On a cabinet the table stood crooked and off center, and its front was cut off | The cabinet view was still the one of the empty template. It is now centered and fills a 16:9 screen |

Fixes up to 0.4.0 are in the git history.
