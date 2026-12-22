# Joining pull requests 12 (`season-test`) and 19 (`authority-test`)

From Coder B, 23 December 2026, 00:15. For whoever is merged second: Coder A or me.

I joined both branches on paper (`git merge-tree`). Three files clash, all in
`VehicleSystem/SystemPackage`. In each both sides stay, apart from one function that moved.

| File | What to do |
|---|---|
| `VehicleSharedService.luau` | Keep both: `SetRoadFinder` and `FindRoad` from 19, `SetGroundReader` and `ReadGround` from 12, with their two locals |
| `VehicleClientService.luau` | `SetRoadFinder` is gone here, because 19 moved it to the shared service. Keep `GetReadings` from 12. In `step`, keep the block from 12 that clears the speed while `current.Block.Anchored`, after 19's `profilebegin` |
| `VehicleServerService.luau` | See below |

`ChassisRunner.luau` and `GLOSSARY.md` join by themselves.

## The one that isn't only text

`CarGuard` puts a driven car back when the server moves it. A turn of the year does move cars, always
between `HoldCars` and `LetGoOfCars`. So the guard has to look away meanwhile, and start again from the
car's new place:

1. `IsHeld: boolean` goes into the type `ServerCar` (`ServerCar.luau`), and `IsHeld = false` into
   `AddCar`. The specs that build a `ServerCar` by hand need it too.
2. `wake`: keep `if car.IsHeld or not car.Block:IsDescendantOf(workspace) then return end` from 12.
3. `LetGoOfCars`: one more line before `wake(car)`: `car.Guard = nil`. Then `setOwner` makes a new
   guard at the place where the car stands now.
4. `guardCars`: leave out held cars, first thing in the loop: `if car.IsHeld then continue end`.
5. `freezeParkedCars`: `if car.Driver or car.IsHeld or ServerCar.getFront(car).Driver then`.

Not tried in Play yet. To see that it works: the season test's whole run ("Start season test"). Its
line 4 lets a driven car roll over 11 kinds of ground, and the server moves the car before each. With
the guard in the way that line gets red.

## Read by Coder A against the last commit of 19 (`7629fb1`), 23 December 2026, 00:10

The five points fit, also for cars on a tow rope: `wake` leaves out a towed car that is still held, and
`LetGoOfCars` comes to it in the same loop. Set `car.Guard = nil` before `wake(car)`, not after it,
because `wake` calls `setOwner`, and that one makes the new guard.
