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

## Fixed, not released yet

| # | Problem | Fix |
|---|---|---|
| 4 | With more than one ball in play, a ball save could go wrong, or the count of balls in play could be off, so a ball ended too early or not at all | On `main` since 0.4.0. `test multiball-saves` checks it |
| 5 | Seen twice in play: a ball got stuck behind the right crystal, where the upper track ends at the clear ramp | There was a hole down to the playfield between the ramp, the cave wall and the orbit guide. The ramp now has a clear flange over it that rolls the ball back into the ramp, and the slot behind the track is filled. `test ball-traps` checks it |

## Fixed

Nothing here yet. Fixes up to 0.4.0 are in the git history.
