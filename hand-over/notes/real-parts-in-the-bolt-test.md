# The real parts in the bolt test: what I found by reading

From Coder B, 23 December 2026, 00:35. **Nothing is built yet.** The main chat asked me not to start it.

`kettu-models-handover.md` has the model maker's six points, and `assets/models/Models done.md` the
section "For the coders". I read both against the code on `main` (f11e249). All six are right. Here is
where each one goes. All files are in `PartSystem/SystemPackage`, unless it says otherwise.

| Point | Where | What to do |
|---|---|---|
| The ghost has to lose the pictures | `PartClientService/_Ghost.luau`, `newCopy`, the loop at line 49 | `TextureID = ""` on each MeshPart, and destroy each `SurfaceAppearance`. `Show` at line 106 already uses the slot and `Mount`, so it stays |
| A door has two models | `PartServerService/_CarPart.luau` | A part has one `Model` for its whole life. A door that changes sides has to change what is inside it, after the joint is broken and before the part gets solid |
| Measure a fitted part from its slot | `PartClientService/_Offers.luau:110` (7 studs), `PartClientService/init.luau:78` (`isInReach`, 8 studs), `PartServerService/init.luau:474` (`Update`, 8 studs) | All three measure to `Root` today. Change them together. `findFitted` on the server does it right already |
| Two places put a wheel down by its pivot | `Implementation/_BoltTest/init.luau:98` (`layDown`), `Implementation/_BoltTest/_TestCar.luau:126` (rear wheels) | Add `* mount.CFrame:Inverse()` at the end of the place |
| The Work camera needs a first view for some slots | `PartClientService/_WorkCamera.luau` | See below |
| Something has to open the doors and the bonnet | Nothing does it yet | The test car has no bonnet, so the battery and the carburettor can be reached without one |

## The Work camera

- Today every slot starts 16 degrees to the side and 12 degrees up. The most sideways is 75 degrees, and
  up and down go from 18 below to 70 above.
- `Models done.md` ("First views in Work mode") has the numbers: `door_l` -50 and 15, `door_r` 50 and
  15, `battery` 0 and 65, counted from the front of the car, and `carb` 75 and 65. With the first view of
  the carburettor at the limit you can't turn further, so raise the limit to 85.
- The package names no slot, on purpose. Pass the views in from the test, as `SetAreas` and `SetSides` do.

## The test car

- `SLOTS` in `_TestCar.luau` has both front wheels, both corners and the carburettor, and no battery.
  The battery needs a slot, and nothing has to be on the car before it. The carburettor needs `head`,
  which is built in.

## An order that keeps the risk small

1. The wheel, the battery and the carburettor first. They store nothing in the developer's account. Each
   is one line in `places/main/default.project.json`, in a folder in ReplicatedStorage, so the client can
   copy them for its ghost.
2. Then the doors and the bonnet. **Ask the developer before a window connects with them in it**, because
   Studio may store one more small file in the developer's account.

Meshes that arrive while a window is connected come in empty. So disconnect Rojo, pull, and connect
again. The specs that count bolts and weights use the stand-ins and should stay as they are, because CI
doesn't need the meshes for them.
