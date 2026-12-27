# Violet Core rules

How the game plays, and what each light means. This file follows the table: when a rule changes in `virtual/table/script.vbs`, change it here too.
All points and times are first guesses and will be tuned.

Parts marked **planned** are not in the table yet.

## The goal

Collect gems and fill the three mine carts, one for each gem color. Ship full carts out of the mine for rewards.
Activate the three crystals: each one makes the playfield multiplier 1X bigger for the rest of the game. The center one has its own mode, **Resonance**.
The outer two can be lit once you have collected 6 gems.
Fill every cart and activate two crystals, and the Mana Well is ready for the finale: the **Mother Lode**. Whether you start it, and when, is up to you.

**Planned:** real modes for the left and the right crystal (the ones in the table now stand in for them), and an energy multiball from the High Voltage target.

## What the colors mean

| Color | Meaning |
|---|---|
| **Lit** | Shoot here. What you have hit goes dark |
| Red | Always bad: TOO DARK |
| White arrows | Arrows to shoot for, to light the left or the right crystal |
| White circle and light | Your ball: Shoot Again and ball save. The light in the plunger lane blinks while a ball waits there, and fast after a ball save |
| Warm white diamonds | In the outlanes: an outlane save is lit |
| Cyan, flashing fast | The skill shots of a new ball |
| Blue turning pink | The crystals: the center crystal's insert flashing starts a mode, lit arrows are its shots. 2X to 4X, the playfield multiplier |
| The four bolts of the Mana Well, pulsing, and light trickling down the crack into the well | The Mother Lode is ready |
| All three gem colors, flashing fast | The target under the center crystal: the Mother Lode starts here. In it: every shot that holds gems |
| Teal, purple, cobalt | Gems and their carts. A gem insert behind a large arrow: a gem to collect. The hoist flashing in a cart's color: that full cart goes next. In a cart run: its shot |
| Yellow and green arrows | The miner: hits on the captive ball, and the jackpots of the miner's multiball |
| Orange gold | The lantern: how full it is, the two spinner lanes when it is empty or the center crystal needs more light, and the flames under the spinners, which flash as they charge it |
| Green | What brings gems: D-I-G. The left ramp flashing green: a switchback is on |

An arrow that means more than one thing takes turns between the colors.

## Game basics

- 1 to 4 players, 3 or 5 balls (F12 menu), free play.
- **Ball save:** 10 seconds from the moment the ball drops out of the helix onto the playfield, plus a hidden 2 seconds. It saves one ball. Shoot Again flashes, and flashes faster for the last 3 seconds.
- **The striker saves too:** the first 3 hits on the kicking target each turn on a ball save of 3 seconds, plus a hidden second. That is per player
  and game. A hit while a longer ball save is running does not use one up.
- **Shoot Again lit steadily:** you have an extra ball.
- **Extra balls:** one for the first cart you ship, and one for the second crystal you finish. Each comes once per game.
- **The center crystal saves too:** when it lets go of the only ball in play, that ball is saved for 5 seconds, plus a hidden second.
- **Outlane saves:** a lit diamond in an outlane saves the next ball that goes down that outlane, and then goes dark. It stays lit
  from ball to ball until it is used, and a ball save that is on anyway goes first. Each one takes a bit more every time you light it:

  | | How to light it | 1st time | 2nd | 3rd | After that |
  |---|---|---|---|---|---|
  | Left | hits on the striker | 3 | 4 | 5 | one more each time |
  | Right | all four bolts of the Mana Well | once | twice | 3 times | 3 times |

  What you have carries over from ball to ball. Hits don't count while that save is lit.
- **Tilt:** two warnings per ball, the next one tilts. A tilt loses the end-of-ball bonus.

## What can run at the same time

Gems, D-I-G, the lantern and the switchback go on through everything except a cart run and the Mother Lode.

| While this runs | you can start |
|---|---|
| A crystal mode (left or right) | the miner's multiball, and then you play both |
| A cart run | nothing |
| A multiball: the miner's, the gem rush or Resonance | nothing |
| The Mother Lode | nothing |
| Nothing, but the lantern is empty | the miner's multiball, and the Mother Lode if it is ready |

What has to wait is not lost: a full cart, a crystal mode that is ready and a charged center crystal are still there when the other thing is over.

## Skill shots

A new ball drops out of the helix right onto the upper flipper. Its three shots flash fast in cyan. Make one of them before the ball hits anything else:

| Skill shot | When to flip | |
|---|---|---|
| Ore cart, either wheel | early | 5,000,000 |
| Left ramp | a little later | 5,000,000 |
| Upper loop | last, and it is tight | 10,000,000 |

- That comes on top of what the shot pays anyway, and it still counts for everything else: its gem, a white arrow.
- The first target, lane, slingshot, spinner or shot that the ball hits ends them all, so there is one skill shot for each ball. Missing with the upper flipper alone does not
  end them: as long as the ball has hit nothing, you can still try for the ore cart from the lower flippers.
- Every new ball has them, extra balls too. A saved ball gets them only if it had not hit anything yet.

## The crystals

**Start a mode**

This is about the modes of the left and the right crystal. The center one has its own rules, see [Resonance](#resonance), but it is where all of them start.

Nothing about them is lit until you have collected 6 gems in the game. Then you always start the left one first, and the right one after it.

1. Five large arrows are lit white: left orbit, left ramp, upper loop, right orbit and right lane. The hoist is not one of them.
   Hit any three different ones; each goes out when you hit it.
2. The white arrows go off, and the center crystal is ready to start the mode: light climbs it over and over, its insert flashes blue and pink, and the crystal
   that is next swells with it. Hit the target under the center crystal.

| Next | Skill |
|---|---|
| Left crystal | flow |
| Right crystal | combos |

- Each of the two has one mode. A crystal that is done does not start again.
- While a mode is ready to start, the center crystal is there for that only: hits don't charge it for Resonance, and Resonance can't start. It keeps the charge it has.
- The score display does not explain any of this. The arrows and the crystals show where you are.
- White arrows you have hit, and a start that is ready, carry over to your next ball.
- White arrows count during a gem rush too. A start they make ready lights up when the rush is over.
- When the lantern is empty, or a cart run or a multiball is on, the start is not lit and nothing starts.

**During a mode**

Two pins come up and hold the ball under the center crystal, and the lantern waits. All light runs into that crystal, in blue, and from there over to the crystal of the
mode, in pink. When the light show is over and the miner has finished talking, the ball comes out. It is saved for 5 seconds, plus a hidden second.

The next X insert flashes (the one this crystal will light), and its spire goes dark and fills up again as you make progress. There is no time limit.
The mode runs until you finish it or lose the ball. Losing the ball keeps your progress: get the start ready
again, shoot the same crystal, and you go on where you were.

| Crystal | Skill | Mode | Each shot | Finished |
|---|---|---|---|---|
| **Left** | flow | Left orbit, hoist, right orbit and right lane are lit. Make each one once, in any order | 3,000,000 | 35,000,000 |
| **Right** | combos | Make 3 combos. After a flowing shot you have 7 seconds for the next one | 3,000,000 for the second shot in a row, 6,000,000 for the third, 9,000,000 for the fourth and so on | 60,000,000 |

These modes stand in until the real ones are designed.

**Playfield multiplier.** Every crystal you finish adds 1X to everything you score for the rest of the game, the bonus included.
The second crystal you finish also gives an extra ball.
The 2X to 4X inserts on the plank above the flippers show it, and they are the crystals' progress too: a crystal is printed behind
each. The first crystal you activate lights 2X, the second one 3X and the third one 4X, whichever they are. While a crystal
mode runs, the X it will light flashes.

The flowing shots of the combo mode are the left orbit, left ramp, upper loop, right orbit and right lane.
Its arrows flash while the 7 seconds run, and faster at the end. The start counts as the first one, and its 7 seconds begin when the ball comes out. The same
shot twice in a row counts as a combo, and the third shot in a row is the second combo.

## Resonance

The mode of the center crystal. You play it beside the gems: they stay lit, and you can go on collecting them. It needs no white arrows and no 6 gems.

1. **Charge the crystal:** hit the target under it, at the end of its lane, 3 times. The crystal fills up with every hit, and keeps its charge from ball to ball.
   Next time it takes 4 hits, then 5, and so on.
2. **Start it:** with the lantern at 50% or more, a charged crystal pulses, and its insert flashes blue and pink. Hit the target once more. Two pins
   come up and hold that ball, and you get another one, which is saved for 10 seconds, plus a hidden 2 seconds.
3. **Play it:** shoot the new ball at the held one. Every second hit is a jackpot:

| Jackpot | 1st | 2nd | 3rd | 4th | 5th |
|---|---|---|---|---|---|
| Hits | 2 | 4 | 6 | 8 | 10 |
| Points | 3,000,000 | 6,000,000 | 9,000,000 | 12,000,000 | 30,000,000 |

- **It needs light.** Below 50% the crystal goes dim, hits don't count, and the arrows at the two spinner lanes flash amber. Charge the lantern, and it goes on.
- **A better lantern:** every jackpot makes a full lantern last 15 seconds longer for the rest of the game, from 90 up to 165 seconds.
- **The crystal is activated** by your second jackpot of the game, also if you made the two in different tries.
- **The end:** the fifth jackpot lets the held ball go, and you play on with both. If you lose the ball in play before that, the held one is let go,
  it is saved for 5 seconds, you go on with it, and Resonance is over. The next time starts again at the first jackpot.
- It doesn't start, and hits don't charge it, during a cart run or a multiball. During a mode of another crystal hits do charge it, but it waits.
- While two balls are out, no cart run, crystal mode or other multiball starts, and the captive ball doesn't count.

## Miner's multiball

Hit the captive ball to start a multiball with three balls: **4 hits** the first time, 6 the second time, then 8, and so on.

- Three yellow dots behind the captive ball's gem insert show how far you are. The first time, every hit lights one. Later they need more hits, so each
  hit fills them a bit more. When all three are full, the arrow flashes: one more hit.
- Hits count during a crystal mode too. They don't during a multiball or a cart run, or while the Mana Well is awake, and the dots are dark. The hits you have carry over to your next ball.
- The other two balls come by themselves. All balls are saved for 10 seconds, plus a hidden 2 seconds.
- It ends when only one ball is left, and that ball plays on.

All six large arrows are jackpots. Each one pays once and goes dark:

| Arrow | Shots | Jackpot |
|---|---|---|
| Green | the three with the miner's gear: left ramp, upper loop, right orbit | 5,000,000 |
| Yellow | left orbit, hoist, right lane | 2,500,000 |

Make all six and they light once more. After that second round there are no more jackpots until the next miner's multiball.

**With a crystal mode:** a mode that is running goes on in the multiball. Its shots and the jackpots take turns on the arrows, and one shot pays for both.

No crystal mode starts during the multiball. The shots still count towards one, although the white arrows make way for the jackpots,
and its start lights up once the multiball is over.

## The lantern

The lantern in the middle burns down while the ball is in play, and the general lighting and the spotlights dim with it.
**Either spinner charges it**: both carry the lantern on their blades, the flame under the spinner flashes, and the lantern flares up with every turn. Every player has their own lantern, and it carries over from ball to ball.

The fuller it is, the sooner new gems come.

| | |
|---|---|
| Start of the game | 70%: a new gem every 8 switch hits |
| Full | a new gem every 5 switch hits |
| From full to empty | 90 seconds of play, and 15 more for every jackpot of Resonance, up to 165 |
| One turn of a spinner | +2% |
| Below 25% | the flame flickers |
| Empty | **TOO DARK** flashes red: no new gems at all, and no crystal mode, Resonance or cart run can start |
| Every 8 seconds it stays empty | one gem on the playfield fades away, until only one is left |
| Back to 10% | new gems, modes and cart runs come back, and if no gem is lit, one is there at once |

- It does not burn at the plunger, or while the hoist or the center crystal holds the only ball.
- A gem that fades dims and flickers for its last 2.5 seconds. You can still collect it, and light saves it. Gems don't fade during a cart run or a gem rush.
- When it is empty, the arrows at the two spinner lanes flash amber. A mode, cart run or gem rush that is running goes on.

## Gems

Gems are teal, purple or cobalt, at random. You start the game with three, one of each color, and one of them is always on the
left ramp. They light up on the gem inserts behind the six large arrows: left orbit, hoist,
left ramp, upper loop, right orbit and right lane. Shoot the arrow to collect its gem. They can also wait at three small shots,
whose inserts are gems themselves: the captive ball and the two wheels of the ore cart. Hit the captive ball or that wheel
to collect it. Those inserts also light when a crystal's mode or a cart run wants that shot; when the captive ball's has the miner's yellow to show as well, it takes turns with the gem's color.

**Where gems come from**

- Every player starts the game with three.
- Knocking down **D-I-G** gives 3: the pickaxe, shovel and rope targets (their letters are lit green, and each goes dark when its target is down).
- The bank then stays down for 8 seconds while the letters flash. Hit the **rubber behind it** in that time for 1 more gem and 1,000,000. The
  letters flash faster when the time is almost over. The bank comes back up after your hit, or when the time is over.
- Every few switch hits: slings, targets, lanes and shots. A spinner counts once each time the ball goes through its lane. How
  many hits depends on the lantern, see above.
- There is always one: when you collect the last gem, a new one lights at once.
- Not in the color of a full cart, see below. With all three carts full, no gems come until you ship one.
- Not while the lantern is empty.

A new gem goes to a random spot that has none. Each spot holds one gem; when every spot has one, the playfield is full and no
more come until you collect some. A new gem flashes twice before it stays lit.
Gems stay until you collect them or their cart is full, also on your next ball. Only a lantern that stays empty takes them away. Each color has its own sound.
Your first gem of the game and your second each make the mine carts flash in their color.

**Gem combo:** collect 3 gems within 8 seconds for 3,000,000. Then it counts from nothing again.

## Mine carts

The three carts above the flippers hold teal, purple and cobalt gems, 6 each, shown as a pyramid of 3, 2 and 1.
Every gem you collect goes into the cart of its color and pays 1,000,000.

**A full cart** flashes fast, and all other gems of its color go away: ship the cart, and that color comes back. The hoist (the mine head) flashes in its color: shoot it to start the
cart's **run**. The hoist is for carts only, and they leave like a train:
with more than one full cart, the one that filled first goes first, and the hoist shows its color. If you lose the ball in its run, it is still first in line. The hoist waits while a crystal mode or
a multiball runs, and while the lantern is empty.

## Cart run

The hoist holds the ball, the lights go down and the cart's color runs over the playfield. Then the ball comes back out, and the
cart has to make it up and out of the mine:

- Everything else goes dark: no gems, no crystal mode, no miner. Only the shot of the run is lit, in the cart's color, or the ore cart in white.
- **The last shot is always the ore cart:** its crystals and both wheel inserts flash. Hit a wheel and that side stays lit. With both
  lit the ore cart tips over and the cart ships. The first run of each color is only that: up the hoist, then both wheels.
- Later runs first need large arrows. The lit arrow moves on every 4 seconds, each cart in its own way:

| Cart | How its shot moves |
|---|---|
| Teal | left to right and back: left orbit, upper loop, left ramp, right orbit, right lane |
| Purple | top to bottom, from side to side, then from the top again: right orbit, left ramp, upper loop, right lane, left orbit |
| Cobalt | jumps anywhere, never twice to the same shot |

- A run needs one shot the first time its color ships, two the second time (one arrow, then the ore cart), and so on: deeper into the mine. Each pays 5,000,000.
  After a hit the shot moves on at once. A shot that was lit until a moment ago still counts.
- The last shot ships the cart: 20,000,000, the mine cart at the back left glows in its color, and the **gem rush** starts.
  The first cart you ship also gives an extra ball.
- Lose the ball and the run is over, but the cart stays full at the hoist and keeps the shots it made. There is no time limit.

## Gem rush

A multiball with two balls, won with a cart run. Your gems come back as they were before the run. Three new gems light to start it.

- Every gem pays 2,000,000 instead of 1,000,000, and still goes into its cart.
- The crystal in the mine cart at the back left flashes while it lasts.
- It ends when only one ball is left. A full cart waits at the hoist until then, and the miner's multiball can't start.

## Mana Well

Four targets, one bolt each. Every hit makes the magnet throw the ball around, but never straight down between the flippers. With all four bolts lit, the throw is bigger, the mine lamps flash, and it counts towards the right outlane save. Then the bolts start again.

The swirl in the well glows brighter as your lantern burns down, and with every crystal you activate.

## The creaking boards

The clear ramp around the Mana Well normally brings the ball to the right flipper. The violet target beside the start of that ramp swings a few boards across it for 15 seconds: now the ball
leaves the ramp early and crosses to the left flipper. Hit the target again and the 15 seconds start over. The mine creaks when the boards move.

## The Mother Lode

The finale. It ends your game with a bang, so it only starts when you want it to.

**Getting it ready.** Fill each of the three carts at least once, and activate two crystals. When you have all
of that, the four bolts of the Mana Well pulse, and light trickles down the crack
in the rock into the well. Nothing makes you start it: you can go on for the third crystal, or for more gems.

**Starting it takes two steps:**

1. Light all four bolts of the Mana Well. That wakes it, and the target under the center crystal flashes in all three gem colors for 15 seconds.
2. Shoot that target. If you don't, the well goes back to sleep and the game goes on. Light the four bolts to wake it again.

While the well is awake, no crystal mode, cart run or miner's multiball starts. It can't be woken during one of those either.

**What happens.** All light runs into the well. Then it bursts: your lantern is full and stays full, and you have three balls, which are
saved until the end. There are four phases of 15 seconds. The shots of a phase are always full of gems, as often as you make them,
and everything else is dark:

| Phase | Shots |
|---|---|
| 1, left | left orbit, hoist, captive ball |
| 2, middle | left ramp, upper loop, target under the center crystal, right orbit, striker |
| 3, right | both wheels of the ore cart, right lane, Mana Well |
| 4 | all of them |

**What you did before pays off here.** Every gem is worth 5,000,000 times your playfield multiplier: 3X with two crystals, 4X with three.
And the more gems you have collected in the game, the more each shot holds:

| Gems in the game | Gems at every shot |
|---|---|
| up to 39 | 2 |
| 40 to 59 | 3 |
| 60 or more | 4 |

**Overload.** After the fourth phase the lights are brighter than ever, and start to flicker. Then the mine goes dark, from the back to
the flippers. What is still lit still pays. The lantern goes out last, and with it the flippers.

That is the end of your game, whichever ball you were on. Every ball you had left, extra balls included, pays 50,000,000, times the playfield
multiplier. Other players play on.

## Switchback

The left ramp, up from the upper flipper, brings the ball back to the upper flipper. Shoot it to start a switchback: its arrow
flashes slowly in green. Every ramp after it, each within 4 seconds of the one before, pays more and makes
the arrow flash faster:

| Ramp | |
|---|---|
| 2nd | 1,000,000 |
| 3rd | 2,000,000 |
| 4th | 3,000,000 |
| 5th and every one after it | 5,000,000 |

It goes on for as long as you keep looping. After 4 seconds without a ramp it starts again from the first. It stops at the end of the ball and during a cart run.

## Ore cart

The two front wheels of the mine cart on the upper playfield are targets. Most of the time they are just that, and can have
a gem to collect. The cart does not tip.

It tips only at the end of a cart run:

1. The hoist brings a load up. The crystals in the ore cart flash, and both wheel inserts flash white.
2. Hit a wheel, and that half of the crystals and that insert stay lit. There is no time limit.
3. With both wheels lit the cart tips over, and the run is finished.

A cart run that ends with the ball starts its ore cart over.

## End of the ball

Bonus: 250,000 for every gem collected on this ball and 5,000,000 for every cart shipped on it, times the playfield multiplier. After the Mother Lode also 50,000,000 for every ball you had left.

After a drain the score display shows the gems and carts of this ball, the multiplier, and the bonus running into the score. Then it shows the
total score, or the final score after the last ball, and the next ball comes up. Hold both flippers to skip to the total.
After a tilt there is no bonus, and the next ball comes up right away.

## Points

| | |
|---|---|
| Spinner, per turn | 10,000 |
| Slingshots and the striker | 50,000 |
| Targets and lanes | 100,000 |
| Shots, and each wheel of a loaded ore cart | 500,000 |
| D-I-G completed | 1,000,000 |
| Rubber behind D-I-G, while the bank is down | 1,000,000 |
| Gem | 1,000,000 |
| Shot of a cart run | 5,000,000 |
| Shipping a cart (its last run shot) | 20,000,000 |
| Gem in a gem rush | 2,000,000 |
| Gem combo (3 gems within 8 seconds) | 3,000,000 |
| Switchback, ramps 2 to 5 | 1,000,000, 2,000,000, 3,000,000, 5,000,000, and 5,000,000 for every one after that |
| Skill shot | 5,000,000, and 10,000,000 for the upper loop |
| Shot of a crystal mode | 3,000,000 and up, see above |
| Jackpots of Resonance | 3,000,000, 6,000,000, 9,000,000, 12,000,000 and 30,000,000 |
| Jackpot of the miner's multiball | 2,500,000 yellow, 5,000,000 green, each up to twice in one multiball |
| Gem of the Mother Lode | 5,000,000, with 2 to 4 at every shot |
| Ball left after the Mother Lode | 50,000,000 |

Everything is times the playfield multiplier.
