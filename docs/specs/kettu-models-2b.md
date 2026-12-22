# The parts that stand on the Kettu on the first day

Branch `kettu-models-2b`, on top of `kettu-body`. The model maker's third set: the front corners, the rear
axle, the rear brakes, the steering rack, the heater, the dashboard, the cracked windscreen and the wooden
blocks. No game code changes.

## What the developer decided

| Question | Answer |
|---|---|
| Are the shapes right, from the pictures? | open |
| Is the paint right, from the pictures? | open |
| Upload them to Roblox? | open |

## Chosen while the developer slept

On 23 December 2026 the developer told the main chat to go on all night without questions. Everything comes
from scripts, so all of this can change.

| Question | Taken | Why |
|---|---|---|
| Parts that move with the wheels | two meshes: one stays on the body, one moves. `corner_front` has `Strut` and `Hub`, `axle_rear` has `Springs` and `Axle`, and `brakes_rear` moves as a whole | a stretching spring would need bones. This way the code moves one piece |
| `corner_front` for two sides | two models, `corner_front_l` and `corner_front_r`, like the doors | Roblox can't mirror a mesh |
| The right corner is broken on the first day (leaking strut, sticking brake) | it looks like the left one | the player has to find out, and wear belongs to the game's own marks |
| Where are the two lower bolts of a corner? | on the frame rail in the engine bay | a player sees them there through the open bonnet. Under the arch the brake disc hides them |
| The bolts of the axle | on the ends of the springs, seen from below | that is where they are on a real car. The player lies under it |
| The bolts of the rear brakes | on the front of each drum, behind the wheel | the wheel has to come off first |
| The rear brakes are one part | a brake pipe joins the two drums | in the hands two loose drums would look like a mistake |
| The cracks in the windscreen | a mesh of their own, `Cracks` | the game hides it for a new glass, so both share one model |
| Where do the cracks start? | at the upper edge, and they fan down from there | file 01 says an icicle fell on it. A star around a hole looked like a gunshot |
| The three gauges | a mesh of their own, `Gauges` | the game can light them at night |
| The wooden blocks | not a car part. They have places of their own, `stands` in `points.json` | nobody bolts them on, and file 01 has no slot for them |
| Texture sheets | `chassis.png` and `cabin.png`, 512 x 512 each | the old sheets are full or already in Roblox. The cabin sheet keeps room for the seats and the steering wheel |

| The needles of the gauges | not painted on. The scales are | the game turns them, so they are its own pieces |
| What do the lights on the dashboard show? | battery, oil, brakes and fuel, all off, and the orange lamp of the choke | file 01, section 8.6 lists them |
| Where is the fuel gauge? | in the lower half of the small gauge, under the temperature | file 01 wants three round gauges, and four things to show |
| The radio | an empty frame with three loose wires | file 01 says it is missing on the first day |
| How old does it look? | rust on the brakes and the springs, a sun-bleached dashboard with two cracks | it stood in a barn for years, and the body looks like that too |
| The brake disc is rusty all over | yes | nobody drove it for years. It can get a bright one when it is changed |

Nothing was downloaded. The seven photo textures of set 1 are enough.

## What has to be true

- Each part fits into its slot on the painted body without sticking into it or into another part.
- The front wheels turn 40.9 degrees inside and 30.4 outside, go up 0.286 studs, and hang down 0.453 in front
  and 0.347 behind. The hubs, the axle and the drums go with them and touch nothing.
- A player can see every bolt from somewhere they can stand or lie, with the parts off that hide it.
- The whole car with everything on it stays under 8,700 triangles. The finished Kettu may have about 12,000.
- The blocks carry the body, so the car doesn't float over them.
- All names are our own, and no part copies another game.
- The skin is closed, and nothing flickers.

## Not in it

The steering wheel, the seats, the wipers, the lamps and the engine. `rack` has a point `Wheel` for the
steering wheel. The needles of the gauges are not in it either. The game puts them on the points `Speed`,
`Revs`, `Temperature` and `Fuel`.
