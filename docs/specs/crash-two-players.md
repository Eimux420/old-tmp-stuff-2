# When two driven cars crash

Measured on 23 December. This page replaces the one on `crash-stays-low`, **whose main result was wrong**.

## What was wrong

That page said that cars go up and roll over at a crossing. The test stood too close to the edge of the test ground, where a bank of
snow rises 7 studs, about 35 studs behind the crossing. The cars slid into the bank and climbed it. All those crossings, with two
players too, were driven at that place.

## What it looks like in the open

One player drove the van and the server moved the Kettu, both at 50 studs a second, without any limit, in the untouched game.

| Crash | Level afterwards | Highest |
| --- | --- | --- |
| Crossing, asphalt | 8 of 8 | 0.8 studs |
| Head on | 8 of 9. Once the Kettu lay on its side | 1.2 studs |
| Into the side of a standing car | 1 of 1 | 0.1 studs |

In a window with test code in it, 14 more crossings on asphalt and 8 on snow, and 8 crashes into the side of a standing car, all stayed
level too. With no driver at all, a standing Kettu was hit straight in the side on asphalt once without the limit, and rolled over.
With the limit it stayed level, also once.

At the old place, with the bank, 2 of 3 still went wrong.

## The limit on this branch

`CrashLimit.luau`: for a second after two cars touch, a car rises at most 4 studs a second and tips at most 1.2 rad a second, and
only so far from the ground.

- Crossing in the open: 8 of 8 level, the same as without it.
- Head on: 9 of 9 level. But in 7 of them the van rides up by about 2 studs, and without the limit it doesn't.
- At the bank: 2 of 3 still climb it, up to 11 studs.

**Recommended: don't join it.** It cures nothing that happens often, and makes the head on crash a little worse. "Unstuck" helps a
car that lies on its side.

## Not known yet

Crossings in the open with two real players, a car on a tow rope, and a crash next to a real slope of the map.
