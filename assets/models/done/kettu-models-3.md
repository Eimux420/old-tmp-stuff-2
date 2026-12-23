# Set 7: the rest of the Kettu

Lines for `Models done.md`. Branch `kettu-models-3`, spec `docs/specs/kettu-models-3.md`.

## For "Where we are"

Set 7 is made: 33 parts. Every slot of the Kettu in `Data/Parts.luau` has a model now. Nothing of it is in Roblox yet.

## For the table "The models"

| Model | Part id | Slot | Size | Meshes | Triangles, at most | Bolts |
|---|---|---|---|---|---|---|
| `bumper_front` | `bumper_front` | `bumper_f` | 5.64 x 1.60 x 0.52 | `Bumper` | 350 | 3 |
| `bumper_rear` | `bumper_rear` | `bumper_r` | 5.64 x 0.78 x 0.52 | `Bumper` | 240 | 2 |
| `headlights` | `headlights` | `headlights` | 4.79 x 1.14 x 0.42 | `Lamps`, `Lens`, `AmberLeft`, `AmberRight` | 580 | 4 |
| `rearlights` | `rearlights` | `rearlights` | 4.77 x 0.57 x 0.12 | `Lamps`, `Red`, `White`, `AmberLeft`, `AmberRight` | 180 | 4 |
| `wipers` | `wipers` | `wipers` | 3.93 x 0.36 x 0.45 | `Base`, `WiperLeft`, `WiperRight` | 230 | 2 |
| `wheel_steer` | `wheel_steer` | `wheel_steer` | 1.28 x 1.17 x 0.61 | `Wheel` | 320 | 1 |
| `radio` | `radio` | `radio` | 0.85 x 0.31 x 0.50 | `Radio`, `Case` | 140 | 2 |
| `seat_rear` | `seat_rear` | `seat_r` | 3.26 x 1.94 x 1.40 | `Seat` | 210 | 2 |
| `handbrake` | `handbrake` | `handbrake` | 0.34 x 0.46 x 1.14 | `Base`, `Lever` | 150 | 3 |
| `arb_front` | `arb_front` | `arb` | 3.16 x 0.15 x 0.47 | `Bar` | 320 | 4 |
| `skidplate` | `skidplate` | `skidplate` | 2.68 x 0.14 x 2.00 | `Plate` | 150 | 4 |
| `lightbar` | `lightbar` | `lightbar` | 3.40 x 0.55 x 0.38 | `Bar`, `Lens` | 820 | 4 |
| `rollcage` | `rollcage` | `seat_r`, in place of `seat_rear` | 4.38 x 3.95 x 1.70 | `Cage` | 620 | 12 |
| `brakelines` | `brakelines` | `brakelines` | 2.21 x 1.43 x 7.59 | `Lines` | 390 | 6 |
| `fuellines` | `fuellines` | `fuellines` | 0.39 x 1.37 x 9.65 | `Lines` | 300 | 4 |
| `fuelpump` | `fuelpump` | `fuelpump` | 0.30 x 0.18 x 0.33 | `Pump` | 240 | 2 |
| `alternator` | `alternator` | `alternator` | 1.11 x 0.75 x 0.46 | `Alternator`, `Belt` | 440 | 2 |
| `starter` | `starter` | `starter` | 0.36 x 0.48 x 0.57 | `Starter` | 220 | 2 |
| `clutch_stock` | `clutch_stock` | `clutch` | 0.55 x 0.55 x 0.18 | `Clutch` | 360 | 6 |
| `dist_stock` | `dist_stock` | `dist` | 1.70 x 1.27 x 2.14 | `Distributor`, `Wires` | 690 | 3 |
| `plugs` | `plugs` | `plugs` | 0.15 x 0.08 x 1.15 | `Plugs` | 290 | 4 |
| `exmani_stock` | `exmani_stock` | `exmani` | 0.45 x 1.25 x 1.85 | `Manifold` | 380 | 4 |
| `valvecover` | `valvecover` | `valvecover` | 0.36 x 0.34 x 1.53 | `Cover` | 180 | 4 |
| `waterpump` | `waterpump` | `waterpump` | 0.79 x 0.83 x 0.48 | `Pump`, `Fan` | 490 | 4 |
| `thermostat` | `thermostat` | `thermostat` | 0.42 x 0.24 x 0.29 | `Thermostat` | 140 | 2 |
| `loom` | `loom` | `loom` | 4.11 x 0.35 x 3.98 | `Loom` | 580 | 0 |
| `master_cyl` | `master_cyl` | `master` | 0.46 x 0.65 x 0.49 | `Cylinder` | 220 | 2 |
| `radiator` | `radiator` | `radiator` | 1.72 x 1.36 x 1.49 | `Radiator`, `Hoses` | 560 | 6 |
| `shocks_rear` | `shocks_rear` | `shocks_r` | 2.28 x 0.78 x 0.58 | `Upper`, `Lower` | 430 | 4 |
| `tank_40` | `tank_40` | `tank` | 2.37 x 0.45 x 1.68 | `Tank` | 340 | 4 |
| `exhaust_stock` | `exhaust_stock` | `exhaust` | 0.83 x 0.75 x 10.57 | `Exhaust` | 450 | 4 |
| `driveshaft` | `driveshaft` | `driveshaft` | 0.28 x 0.31 x 4.72 | `Shaft` | 310 | 4 |
| `gearbox_4` | `gearbox_4` | `gearbox` | 1.08 x 1.47 x 2.77 | `Gearbox`, `Lever`, `Boot` | 550 | 6 |

The car with every part on it, tuning parts too, has 22,780 triangles, and 23,194 with the roll cage in place of the rear seat.

## For "The texture sheets"

| Sheet | Size | Rooms (x, y, width, height in pixels) |
|---|---|---|
| `fittings.png` | 1024 x 1024 | `bumper_front` 0, 0, 512, 256. `bumper_rear` 512, 0, 256, 160. `headlights` 768, 0, 256, 256. `rearlights` 512, 160, 256, 96. `wipers` 768, 256, 256, 128. `wheel_steer` 320, 256, 256, 256. `radio` 576, 256, 192, 128. `seat_rear` 0, 256, 320, 256. `handbrake` 576, 384, 192, 128. `arb_front` 832, 768, 192, 128. `skidplate` 640, 896, 192, 128. `lightbar` 640, 768, 192, 128. `rollcage` 384, 768, 256, 256. `thermostat` 832, 896, 192, 128. `master_cyl` 768, 384, 256, 128. `radiator` 288, 512, 288, 256. `shocks_rear` 0, 896, 192, 128. `tank_40` 576, 512, 224, 256. `exhaust_stock` 800, 512, 224, 256. `driveshaft` 0, 768, 192, 128. `gearbox_4` 0, 512, 288, 256. |
| `engine_3.png` | 1024 x 1024 | `brakelines` 256, 512, 256, 192. `fuellines` 0, 512, 256, 192. `fuelpump` 768, 256, 160, 192. `alternator` 256, 0, 256, 256. `starter` 320, 256, 224, 192. `clutch_stock` 544, 256, 224, 256. `dist_stock` 512, 0, 256, 256. `plugs` 928, 256, 96, 192. `exmani_stock` 0, 256, 320, 256. `valvecover` 768, 0, 256, 256. `waterpump` 0, 0, 256, 256. `loom` 512, 512, 256, 256. The lower quarter and more is free, for the tuning parts of the engine |

## For "Places on the body"

No part of that table is missing any more. The front indicators came with `headlights`, and the number plates (KTU-327) with the two
bumpers. The pedals still belong to no part.

## For "Building and checking"

- `fitting.py` has what these parts share. Draw a part where it sits on the car, in the car's own places. `at_home` moves it to its slot.
- The zero point `"in its place"` in `wanted.json` means that: the slot decides, and the checker only looks at the fit.
- `python pictures_01_kettu.py` has two new kinds: `whole` (the finished car from the front, from behind and open) and `near` (the
  engine bay, the cabin and the car from below).
- `FREE_VIEWS` is 0.08 now. It was 0.10. The spec says why.

## For "Found out"

- Two faces that look the same way need 0.015 studs between them. A plate on a plate is safest when one is wider by 0.02 on each side.
- When a player can't see a bolt, count which part hides it before moving it. With the distributor it was its own body, so the bolt
  went to the front side.
- A belt or a wire that turns a little at each bar looks smoother, and flickers less, when bars that are nearly straight become one.

## The upload

The models go up in packs, together with the other sets. The list is in `upload.md`.
