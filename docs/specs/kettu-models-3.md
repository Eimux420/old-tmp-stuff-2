# Kettu models 3

Branch `kettu-models-3`, on top of `farm-models`. Set 7 of the Kettu.

**State:** all models are made and painted. The shapes, the paint and the upload each wait for the developer's yes.

## What is there

33 parts. With them every slot of the Kettu in `Data/Parts.luau` has the model of at least one part.

| Group | Models |
|---|---|
| Outside | `bumper_front` with the grille, `bumper_rear` with the number plate, `headlights`, `rearlights`, `wipers` |
| Cabin | `wheel_steer`, `radio`, `seat_rear`, `handbrake` |
| Under the bonnet | `radiator`, `waterpump`, `thermostat`, `valvecover`, `exmani_stock`, `dist_stock`, `plugs`, `alternator`, `starter`, `fuelpump`, `master_cyl`, `loom` |
| Below | `gearbox_4` with the gear lever, `clutch_stock`, `driveshaft`, `exhaust_stock`, `tank_40`, `shocks_rear`, `fuellines`, `brakelines` |
| Tuning | `rollcage`, `lightbar`, `skidplate`, `arb_front` |

Where each one goes is in `SLOTS` in `scripts/kettu_shape.py` and under `slots` in `scripts/wanted.json`. Every zero point lies in
its slot, with no turn.

## For the chat that puts it into the game

- `upload/points.json` has the bolts, the middle and size of each mesh, and the named points.
- **Lamps.** `Lens` in `headlights` and `lightbar`, `Red` and `White` in `rearlights`, and `AmberLeft` and `AmberRight` in both
  are meshes of their own. To light one, make it Neon. The points `Left` and `Right`, and `Lamp1` to `Lamp4` on the bar, look
  the way the light goes. The front indicators belong to `headlights`.
- **Things that move** turn around a point: `wheel_steer` and the `Lever` of `gearbox_4` and `handbrake` around `Turn`, the
  `Fan` of `waterpump` around `Turn`, `WiperLeft` and `WiperRight` around `Left` and `Right`.
- `Lower` of `shocks_rear` goes up and down with the rear axle. `Upper` stays on the body.
- `exhaust_stock` has the point `Smoke`. `loom` has `Plug1` to `Plug9`.
- The steering column came with `rack`, so `wheel_steer` is only the wheel.
- The lever of `gearbox_4` goes through the tunnel, and the case of `radio` into the dashboard. That is meant so.
- **Triangles.** The Kettu with every part of the list on it has about 21,700. Pistons, camshaft, oil pump, gasket and clutch
  are never seen once the engine is closed, so the game can hide them.

## Chosen without asking

| Question | Chosen | Why |
|---|---|---|
| Who brings the number plates? | The bumpers. They say KTU-327 | No part of the catalog has them, and the plate sits on the bumper of many old cars |
| Who brings the front indicators? | `headlights` | It has a plug, and the rear ones are in `rearlights` too |
| Which side is what on in the engine? | Exhaust and spark plugs on the left, carburettor, distributor, starter and fuel pump on the right | The head and the carburettor were already made so |
| What does the rear seat look like? | Like the front seats: brown vinyl with the checked cloth | One car, one cloth |
| How does the loom look? | A fuse box on the left, one cable to the front and one along the wall | The player sees where each plug belongs |
| How sure must a bolt be seen? | From 8 of 100 directions. It was 10 | With all parts on, the hinge of the left door and the heater came down to 9. One free direction is enough for a hand |

## Not in this set

- The pedals. No part of the catalog has them. The body has room for them.
- The other tuning parts, such as `carb_twin`, `seat_race` or the wide wheels.
- The gear pattern and lit gauges, which belong to the game's screens.

## Tried, and not tried

- `check_models.py`: each part alone, all parts together on the car, no part in another one, doors and bonnet open, the wheels
  steer and go up and down, and a player sees each bolt.
- Pictures of the whole car, the open engine bay, the cabin and the car from below.
- Not tried: Studio, a phone, the upload, turning the wheel or the wipers, and how the lamps look when they are lit.
