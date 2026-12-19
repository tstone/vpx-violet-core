# Violet Core rules

How the game plays, and what each light means. This file follows the table: when a rule changes in `table/script.vbs`, change it here too.
All points and times are first guesses and will be tuned.

Parts marked **planned** are not in the table yet.

## The goal (planned)

Three crystals, teal, violet and cobalt, with three modes each. Finish all nine modes to reach the wizard mode.
The three modes of one crystal go in order, 1, 2, 3, and get harder. You can switch between crystals whenever you like.

## What the colors mean

| Color | Meaning |
|---|---|
| Red | Always bad: the outlanes and TOO DARK |
| Cobalt blue | Your ball: Shoot Again, ball save, and the extra ball at the hoist |
| Amber | The lantern: its bonus, and the arrows that flash when it needs light |
| Gold, green, blue | Gems, always on the gem-shaped inserts |
| Teal and violet arrows | Shots. They are kept for the modes |

The pistons' lights are the exception: red is out, green is in.

## Game basics

- 1 to 4 players, 3 or 5 balls (F12 menu), free play.
- **Ball save:** 10 seconds from the moment the ball drops out of the helix onto the playfield, plus a hidden 2 seconds. It saves one ball. Shoot Again flashes, and flashes faster for the last 3 seconds.
- **Shoot Again lit steadily:** you have an extra ball.
- **Tilt:** two warnings per ball, the next one tilts. A tilt loses the end-of-ball bonus.

## The lantern

The lantern in the middle burns down while the ball is in play, and the general lighting dims with it.
**Either spinner charges it**, and it flares up with every turn. Every player has their own lantern, and it carries over from ball to ball.

| | |
|---|---|
| Start of the game | 70% |
| From full to empty | 90 seconds of play |
| One turn of a spinner | +2% |
| 80% or more | all points +10%, the insert with **one flame** is lit |
| 90% or more | all points +15%, the insert with **two flames** is lit |
| Below 25% | the flame flickers |
| Empty | **TOO DARK** flashes red, and no mode can start (modes are planned) |
| Back to 10% | modes can start again |

- It does not burn at the plunger, or while the hoist or the center spire holds the ball.
- Left alone, a full lantern gives +15% for 9 seconds and then +10% for 9 more.
- When it is empty, the arrows at the two spinner lanes flash amber. A mode or gem rush that is running goes on.
- The end-of-ball bonus does not get the extra points.

## Gems

Every player starts the game with two lit gems, both in one color. After that:

1. Light more gems. Knocking down **D-I-G** adds 3, and the stamp mill adds 2 when it strikes. Gems that light together share one color:
   gold, green or blue. There are six gems at most; with all six lit, nothing is added.
2. Make a shot with a lit gem to collect it. Lit gems stay until you collect them, also on your next ball.

There are six gem shots: left orbit, hoist, left ramp, upper loop, right orbit and right lane.

**Sets.** A gold, a green and a blue gem make a set. The first set pays 50,000, the second 100,000, the third 150,000 and so on.

**Mine cart.** Every gem also goes into the cart. The score display counts them as GEMS, up to 20:

| Gems in the cart | Reward |
|---|---|
| 5 | bonus multiplier up by one, to 5X at most, for the rest of the game |
| 10 | extra ball lit at the hoist, whose arrow flashes cobalt blue |
| 20 | 250,000, and the cart starts again |

## Gem rush

Every third set earns a gem rush. The crystal in the mine cart at the back left flashes, and 3 seconds later all six gems flash for 20 seconds.

- Every gem shot pays 30,000, as often as you make it.
- These gems fill the cart and count for the bonus, but not for sets.
- If a mode is running, the rush waits until it is over, and then 3 seconds more.
- If the ball drains before the rush starts, it waits for your next ball. A drain during the rush ends it.

## Flux Well

Four targets, one bolt each. Every hit makes the magnet throw the ball around. With all four bolts lit, the throw is bigger and the mine lamps flash. Then the bolts start again.

## Stamp mill

Two pistons feed the stamp mill. A hit drives a piston in, and it stays in for 11 seconds; its light turns green, and blinks for the last 3 seconds.
With both pistons in at the same time, the mill strikes, pays 25,000 and lights 2 gems.

## End of the ball

Bonus: 1,000 for every gem collected on this ball, times the bonus multiplier.

After a drain the score display shows the gems of this ball, the multiplier, and the bonus running into the score. Then it shows the
total score, or the final score after the last ball, and the next ball comes up. Hold both flippers to skip to the total.
After a tilt there is no bonus, and the next ball comes up right away.

## Points

| | |
|---|---|
| Spinner, per turn | 100 |
| Slingshots and the striker | 500 |
| Targets and lanes | 1,000 |
| Shots, and driving in a piston | 5,000 |
| D-I-G completed | 10,000 |
| Gem | 15,000 |
| Stamp mill | 25,000 |
