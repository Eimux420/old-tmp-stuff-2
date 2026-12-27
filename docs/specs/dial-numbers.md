# Numbers that no needle covers

Branch `dial-numbers`, on top of `petrol-pump`. The tester chat played the van on 27 December and found two things on its
dials: 60 and 80 stood so close that they read as "6080", and at rest the needles lay over the 0 and the C.

## What the driver sees now

| Where | Before | Now |
|---|---|---|
| Speed | 0 to 140, with 60 and 80 side by side at the top | **0 to 120**, which is as fast as the van gets. 60 stands alone at the top |
| Revs and speed, needle at rest | It lay over the 0 | It points at the first mark, and the 0 stands just under it |
| TANK and ENGINE, needle at rest | It lay over the E or the C | The letters stand in the two lower corners, under the needle |
| The words TANK and ENGINE | Inside the small dials | Under them, a bit bigger. TANK still lights up yellow at 6 litres |
| The gear | A white number under KM/H | On a small light plate in the middle, so nobody reads it as a speed. No gear, no plate |
| RPM x1000 and KM/H | In the middle | At the bottom of both big dials |

The numbers are a little bigger than before. Needles, colours and lamps work as they did.

## Where it is

- All of it is in `_EngineViewSetup/dialPanel`. No model changed, and nothing was uploaded.
- The specs of `dialPanel` measure it: with every needle at rest nothing that is written lies under one, and no two
  writings on a dial come closer than about 2 pixels of the glass.

## Tried in Studio

On 27 December, alone, with the finished van:

- From the driver's seat and from close by, by day and at night, 60 stands alone, and no needle at rest lies over a number
  or a letter.
- All of it can be read on a pretend phone of 568 x 320 too.
- Mended: a thin orange line of every needle showed behind its cap.
- Not tried: a real phone.

## Chosen while the developer slept

| Question | Chosen | Why |
|---|---|---|
| Smaller numbers, or fewer? | Fewer: the dial ends at 120 | Most players are on phones, where small numbers can't be read |
| What if the van rolls faster than 120 downhill? | The needle stays at its last mark | It can only be a little, and the taped display in the view from behind counts on |
| Should the needles rest a bit lower than the first mark? | No, the numbers moved instead | A needle at 0 still points exactly at the mark of the 0 |
