# Test prints

Small flat plates with the holes of one part. If the real part fits the plate, its cutout in the playfield is right. Files with a number are in
the `to_confirm` folder of `pinball-hardware`, with that number on a small tab. The others are in `physical/parts`. Print them flat, without supports. Printed holes come
out a bit small, so measure the hole before you call it wrong.

These are the ones for parts that Violet Core uses, most important first. Tick the box when it fits, or write down what doesn't.

| | No. | File | Part here | It fits when |
|---|---|---|---|---|
| [ ] | | [WPC-trough-exit-test.stl](parts/mechs/WPC-trough/WPC-trough-exit-test.stl) | Trough, ball exit | As thick as the board, 12 mm, and only the part around the exit, 82 x 62 mm. The chute goes up through it from below, the piece lies flat on the trough, and the lip of the chute ends just before the edge of the opening, a little above the top. How much room is left there? The chute leans over by 30 degrees, so on the thin plate it looks like far more |
| [x] | | [WPC-trough-test.stl](parts/mechs/WPC-trough/WPC-trough-test.stl) | Trough | **Fits** a real one, 25 December 2026, except for the question above. Second try: the opening is 2 mm wider and without notches. 2 mm thick and as long as the whole trough. The exit chute goes in, the plate lies flat, balls can drop through the long opening, and the holes line up: three pairs (4.8 mm) over the threaded inserts and three pairs (4.7 mm) for wood screws. Use this one, not number 9 |
| [x] | | [rear-target-1in-test.stl](parts/switches/rear-target-1in/rear-target-1in-test.stl) | Mana Well targets | The target goes up through the slot, both screws line up, and it can bend back freely. **Fits**, tried with two real targets on 25 December 2026 |
| [ ] | 8 | `500-9818-02-test.stl` | Auto launch | The bracket sits flat, with the post and stub in their holes and all four screws lined up. Also look where the switch comes up |
| [ ] | 23 | `PBL-100-0007-00-test.stl` | Mana Well magnet | Second try. The hole for the core fits already. New are the pocket, 8 mm wider, and the screw holes: the coil drops in with its tape and wires, the bracket sits flat and the four holes line up |
| [x] | 7 | `PBL-100-0078-00-test.stl` | D-I-G drop targets | The holes line up, and all three targets drop and reset without rubbing. **Fits** a real one, December 2026 |
| [ ] | 10 | `PBL-100-0033-00-test.stl` | Hoist (scoop) | The box slides in and all three tabs sit flat with their holes lined up |
| [ ] | 24 | `PBL-5849-01-test.stl` | Slingshots | Second try. The bracket holes and the arm fit already (the board has twist screws `237-5957-00` there: try one in the bracket too). New are the switch pockets, 2 mm further in: the switches sit in the middle of them, and the blades don't touch when they bend |
| [ ] | | [flipper-spacer.stl](parts/spacers/flipper-spacer/flipper-spacer.stl) | Flipper spacer | It drops over the bearing, all eight holes line up with the bracket, and the top of the bearing is flush with the board |
| [ ] | 22 | `SP-SW-002-test.stl` | Rollover switches | Both holes line up, the wire moves freely and clicks, and its tail stays under the plate |
| [x] | 17 | `A-18530-test.stl` | Captive ball target. Also the stand-ins for the ore cart wheels | The target goes up through the slot, and both screws line up. **Fits** a real one, December 2026 |

Number 11, the 1 in stand-up target, **fits** a real one too. It only stands in for the kicking target on the first whitewood, until that has a mech of its
own. The mech will need another cutout and its own test print.

The prints that fit are gone from `to_confirm`: 7, 11 and 17.

The magnet, slings, trough, scoop and targets move or hang deeper than the 2 mm plate. Slide the plate along the part to check that nothing
rubs in 12 mm of wood.
