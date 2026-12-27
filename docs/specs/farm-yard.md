# Farm yard

Branch `farm-yard`, on top of `order-1`. Order 3 of Phase 1, the first of two pull requests. It is described in
`docs/game-design/07_phase_1.md`, order 3.

## What you can do

You start at the gate of Koivuranta, farm 1. Your van waits beside you. The big red barn door is straight ahead,
and the house stands to the left.

1. Start the van and drive in.
2. Open the house. It has a kitchen and living room with a lamp, a stove and a woodbox with 10 logs, and two bedrooms
   with four beds (`house-rooms.md`; it was one room until December).
3. Open the barn. A work lamp shines on the Kettu on its four blocks.
4. Read the boxes MOTOR, BODY and SEATS, and find the engine block on its stand, four wheels at the wall and a
   cracked battery.

## The farm

All places are in studs, seen by somebody who comes in through the gate. The middle of the farm is 0, 0.

| What | Where | Size |
|---|---|---|
| Where players start | 138 before the middle, a bit left | |
| Van | 124 before the middle, on the right half of the lane | |
| House | 42 to the left, with its door to the yard | 40 x 30 |
| Barn | 58 behind the middle, with its door to the gate | 60 x 40 |

- The numbers are in `FarmLayout`. They turn with the lane of the plot, so the same farm fits farm 2 later.
- The house and the barn are real rooms with walls, a floor and a roof. The snow on each roof is a model of its
  own, so summer can take it off (06, section 12.4).
- Each building comes to a player's device whole or not at all.

## What lies where

`StartKit` is the list of what a new farm has. It is made from the barn column of `Shared/Data/Parts`, with these
differences for Phase 1:

| Part | In `Data/Parts` | Here |
|---|---|---|
| Pistons | Box, one cracked | Good, in the box MOTOR |
| Battery | Box, cracked | Cracked, on the floor beside the Kettu |
| Radiator, exhaust | Box | In the box BODY |

A new farm gets the list once, through `ItemServerService:Add`. From then on the record says what is there. A farm
that was here before is put back from it.

- The four wheels and the battery are real things that you can pick up.
- What is fitted on the car, stands on the engine stand or lies in a box is in the record too. The item system can't
  show it yet, so the farm draws it: the shell of the Kettu shows exactly the parts that the record has fitted.
- A box is `<farm>.motor`, `<farm>.body` or `<farm>.seats` in the records, and the engine stand `<farm>.engine`. So
  two farms never share one. `FarmLayout.getHolderId` makes them, and saves keep them.
- `kettu-on-blocks` puts the real car there, and `buildKettuShell` goes.

## Whose farm it is

- The first player's record builds farm 1. Everybody else is a guest, starts at the same gate and may use
  everything.
- When that player leaves, their farm goes. The next player who is there gets the plot.
- `two-farms` changes this rule. It is one function in `_FarmSetup`.

## For the other systems

```luau
FarmServerService.Ready:Connect(function(farmId) ... end) -- everything stands
FarmServerService.Gone:Connect(function(farmId) ... end)
FarmServerService:GetFarm(farmId) -- { Id, PlotId, Frame, Model, KettuId, VanId } or nil
FarmServerService:GetFarms()
FarmServerService:Find(farmId, "Stove") -- also Woodbox, House, Barn, EngineStand, BoxMotor ...
VehicleServerService:Put("Valko", vanId, place) -- a new car in the world
```

## Before the first player walks

The map writes its land in 8 seconds, the village first. A player at the gate of farm 1 would fall through. So nobody
gets a body before there is ground at the farm. `MapSystem` could write farm 1 first. That is a small change in
coder D's folder.

## The test board of the cold start

It is gone from the driving screen. Its buttons are in the group "Engine" of the test panel: Warm engine, Cold engine,
the six mornings, First start, Choke helper, Helper lights and Tap start. They work for the van that you sit in, or
else for the nearest one. The sliders for air and battery and the seconds before the engine can catch are gone: the
six mornings cover them, and the seconds were for one choice in Phase 0.

## Chosen while the developer slept

| Question | Chosen | Why |
|---|---|---|
| Where does a new player start? | At the gate of the farm, no longer in the village | The plan says so for this piece |
| Where is the van that stood in the village? | At the gate. There is one van | "Until the farms have vans" was its rule |
| Which way does the barn look? | Straight at the gate | You see it from the first second and need no sign |
| Shed, sauna, woodshed? | Not yet | Phase 1 needs none of them, and an empty hut would be a promise |
| What lies in the box BODY? | Radiator and exhaust | No body part is in a box, and an empty box says nothing |
| Which doors? | Those of `one-button` (`DoorServerService`), which open away from you. The house door shuts by itself. The barn door stays as you left it | You carry parts and drive cars through the barn door |

## What was tried

In Studio, with real keys and as a Galaxy A06 with taps:

- You stand at the gate and don't fall. From the driver's seat the lane, the house and the barn door are in one view.
  Straight on the gas brings you to the barn.
- Both doors open, with E and with a tap. No snow falls in the house or in the barn: both are rooms now.
- At night the work lamp shows the Kettu and the boxes.
- The farm is whole again on a device that went to the middle of the map and came back.
- All 30 things of a new farm are in its record.

Not tried: a real phone, a second player, and a published place.

Two things for the other folders:

- The barn door shows its button only when you are about 4 studs from it. A door reaches 7 studs from the middle of
  its leaf, and that middle is 6 studs up. `DoorServerService:Add` could take a reach of its own.
- With a mouse you press V before you can press Test, because the first person view holds the mouse.

## Not in this pull request

- One place on the server that builds the farm and both cars in a fixed order, takes them away and builds them again,
  with the button "Leave and come back". That is the second pull request.
- Lighting the stove, taking logs, opening the boxes and fitting parts.
