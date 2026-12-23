# The Kettu on its blocks, and down on its own wheels

Branch `kettu-on-blocks`, from `hands-cargo` with `order-1` joined in. Order 4 in
`docs/game-design/07_phase_1.md`.

You put the four wheels on your own Kettu in your own barn, and let it down. The old bolt test and its car
go. Everything is in plain blocks: the finished models come later, and `Shared/Models` puts them in by name.

## What a player can do

| Where | Button | What happens |
| --- | --- | --- |
| At a corner of the Kettu, with a wheel in the hands | Fit wheel | It sits there with four loose nuts |
| At a fitted wheel | Work on wheel | Work mode opens, as in the bolt test |
| In Work mode, from the fourth wheel on | Tighten all, held for 1 s | The nuts turn one after another |
| At the front of the car, once all 16 nuts are tight | Lower the car | It comes down on its wheels, and the blocks go |

- The two front corners are real parts too: they come off, and go on again. The other parts that are on the
  car on the first day show on it, but nobody can take them off yet.
- Once the car stands on its wheels, a wheel can't come off. Otherwise the car would hang in the air.
- Only the farm's own wheels carry the car. One of another farm fits and gets tight, but there is no button to
  lower the car on it, because that wheel goes home with its own farm.
- It stays parked there for all of Phase 1.

## The part system

- **A place is found by its name anywhere on the car.** `AddCar` looks at every attachment in the model whose
  name is a slot of `Data/Parts`. A slot can be on any part of the car. So the engine stand can be a "car"
  later without new code. A model with two places for one slot is a mistake, and `AddCar` says so.
- The places get the tag `CarSlot` and the attribute `Car`, the car's id. A player's device finds them that
  way.
- **`RemoveCar(carUid)`** forgets a car, and nothing of any other one.
- **`HoldParts(carUid, slotIds)`** says which parts carry the car. They stay on, and their nuts only go tighter. A
  nut that somebody was loosening in that moment stops where it is.
- **`PartIn(carUid, slotId)`**, **`IsTight(carUid, slotId)`** and the signal **`SlotChanged(carUid, slotId)`**: a part went on or came off, or
  its bolts became tight or are not any more.

## Know-how in the player's record

- The drawer `knowhow` of a player's record holds how often they fitted each part type:
  `{ wheel_steel = 3 }`. It is empty for a new player, and for a save from before it.
- A fit counts when the part gets tight and the player turned at least one of its bolts. Everybody who helped
  gets it. The same part counts once per in-game hour for each player.
- That hour is not in the save. Somebody who leaves and comes back can count a part again sooner.
- A part that comes back from the save half tight counts for whoever finishes it.
- What a player learned before their save was open goes into it when it opens.

## On its blocks or not

- The vehicle's value `blk` (`Data/PartValues`) is 1 for a new farm's Kettu, and 0 once it was let down. A
  Kettu without the value stands on its blocks, and so does one that lacks a wheel in the save.
- `FarmServerService.KettuLowered` fires with the farm's id when it was let down.
- The use is on `UseSystem`'s list only while all four wheels are tight and the car is on its blocks.

## Chosen while the developer slept

- **What is real on the car.** The four wheels and the two front corners. The rear axle, rear brakes, steering
  rack, heater, dashboard, left door and windscreen are drawn on the car. Their records stay as they are, so a
  later pull request makes one real by giving it a place on the car.
- **The blocks go away** when the car comes down. They don't lie about in the barn.
- **The car stays anchored**, on its blocks and on its wheels. A parked car that nobody drives needs no physics.
- **The wheel and the battery to try things with are gone** from the village street. The farm and Mirja's shop
  have real ones.
- **No way back up.** Phase 1 has no jack. So a wheel stays on once the car is down.

- **"Lower the car" is one press for now.** The plan has it held for three seconds. `UseSystem` can't hold a use
  yet: coder-d adds `Hold` there. Then it is one line in `FarmKettu.luau`, `Hold = 3`.

## Tried in Studio

- With keys and mouse, and with touch on a simulated iPhone 13: all four wheels from the wall, 16 nuts, "Tighten
  all" on the fourth, and "Lower the car". Two of the wheels at night, by the work lamp.
- "Leave and come back" with keys: the car stood on its four wheels, with no blocks, and the Know-how was still 4.
- A battery bought at Mirja's shop with keys (300 D became 180 D), carried out and loaded into the farm's van.
- A script moved the player between the wall, the car and the shop. So nobody has walked the whole way yet, and
  the two to three minutes of the plan are not measured. Two players at one car are not tried either.

## Not in here

- Finished models, the left door as a real part, and the other parts.
- "Loosen all" (question 36).
