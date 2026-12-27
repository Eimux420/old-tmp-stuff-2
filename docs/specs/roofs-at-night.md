# The barn, the shop and two homes at night

Branch `roofs-at-night`, from `day-base-34`. The farm house is warm inside at night since `house-mends`. Now the same goes
for every other building that players can go into: the barn, Mirja's shop, and the two village houses with a door that opens
(numbers 3 and 4).

## What was wrong

- **The blue.** At night everything in these rooms that no lamp shines at was strong blue: your back, the dark sides of
  things, the ceiling. A finished building is one thin mesh. Roblox sees no roof in it and lights its rooms with the colour
  of the night sky, as if they stood outside.
- **Dark corners in the farm house, in the simple light of a phone.** `house-mends` put 21 plain blocks into its walls and
  one over its ceiling. The simple light is worked out in cubes 4 studs wide. Blocks in the walls make the cubes just outside
  dark, and that dark comes through the thin walls into the corners of the rooms. The block over the ceiling does the job
  alone.

## What you see now

- On a winter night the dark sides of things in all five buildings are a soft grey, and their ceilings are warm.
- In simple light, the corners and the fridge of the farm house are lighter than after `house-mends`.
- Outside, the night stays blue, also when you look out through the shop's windows or the open barn door.
- In summer they look as before.

## How

- Each finished building with a room gets a **light lid**: one plain block between its ceiling and its roof, where nobody
  sees it. It keeps the light of the sky out, and nobody can bump into it. `addLightLid` makes it, for the farm and for the
  village.
- The 21 blocks in the walls of the farm house are gone.
- Every room has a **room light** now, the same colour for all: `SeasonSharedService.LampLight`. While the camera of a device
  is in there on a winter night, that colour lights what no lamp shines at. It is no new lamp.
- `Rooms` and `Houses`, which build the shop and the homes, get only these two things. What players bump into stays the same.

## Chosen while the developer slept

- **One light colour for all rooms.** All of them have the same warm bulbs.
- **A little less red in it**, 80, 76, 52 and not 88, 78, 50 as the farm house had. The colour also reaches the snow outside.
  Through the wide barn door one sees much of that snow, and it turned violet.
- **The two homes too.** They are built by the same code as the shop and had the same blue nights.
- **Nothing for the houses that nobody can go into.** One never sees them from inside.

## How it was tried

Played alone in Studio on 27 December, before and after from the same places, with the colours of the pictures measured. The
first form had blocks in the walls of all five buildings. I switched those off in the running game, looked again, and took
them out of the code.

Then the final code was played in all five buildings.

| Winter, 23:00 (red, green, blue) | Before | Now |
|---|---|---|
| Shop, dark end of the counter | 15, 29, 62 | 21, 30, 44 |
| Shop, ceiling | 134, 132, 142 | 151, 135, 103 |
| House 4, wall | 194, 194, 186 | 219, 208, 175 |
| Barn, ceiling | 142, 115, 92 | 139, 103, 72 |

- At noon the shade in the barn is about a tenth darker than before.
- The shop and the barn look right as an iPhone 7 too.
- Nothing of a block shows in the doorways or from outside.

Not tried: a real phone, and two players.
