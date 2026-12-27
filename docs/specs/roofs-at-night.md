# The barn, the shop and two homes at night

Branch `roofs-at-night`, from `day-base-34`. The farm house is warm inside at night since `house-mends`. The same goes for
every other building that players can go into: the barn, Mirja's shop, and the two village houses with a door that opens
(numbers 3 and 4).

## What was wrong

At night everything in these rooms that no lamp shines at was strong blue: your back, the dark sides of things, the ceiling.
A finished building is one thin mesh. Roblox sees no roof in it and lights its rooms with the colour of the night sky, as if
they stood outside.

## What you see now

- On a winter night the dark sides of things in these four buildings are a soft grey, and their ceilings are warm.
- Outside, the night stays blue, also when you look out through the shop's windows or the open barn door.
- In summer they look as before.

## How

- Each of these rooms has a **room light** now, the same colour as the farm house: `SeasonSharedService.LampLight`. While the
  camera of a device is in there on a winter night, that colour lights what no lamp shines at. It is no new lamp.
- Each finished building with a room gets a **light shell**: plain blocks inside its walls and over its ceiling, where nobody
  sees them. They keep the light of the sky out. `LightShell` makes them, for the farm and for the village.
- The windows stay open. Those of the shop are clear glass, so a block behind one would be seen. The plain walls of the shop
  and the homes have no holes for their windows, so `Rooms` cuts the light shell itself, with `wallPieces`, which the farm
  uses already. The two big windows at the front of the shop are wider than the plain ones. Their size stands in the shop's
  `Look`.
- What players bump into stays the same.

| Building | Blocks in its light shell |
|---|---|
| Barn | 13 |
| Shop | 19 |
| Homes 3 and 4 | 19 each |

## Chosen while the developer slept

- **One light colour for all rooms.** All of them have the same warm bulbs, and a warmer colour would turn the snow outside
  violet.
- **The two homes too.** They are built by the same code as the shop and had the same blue nights.
- **Nothing for the houses that nobody can go into.** One never sees them from inside.

## How it was tried

Not played yet.
