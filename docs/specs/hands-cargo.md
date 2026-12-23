# One pair of hands, and the van's cargo places

Branch `hands-cargo`, from `items-first`. Order 3 in `docs/game-design/07_phase_1.md`.

You can load a wheel and a battery into the van, drive away and take them out again. A thing stays where
you put it, however far you go.

## What a player can do

| Where | Button | What happens |
| --- | --- | --- |
| Beside a loose thing | Pick up wheel | It is in your hands. A heavy one makes you slower |
| Behind the van, with full hands | Load wheel | It lies in the first free cargo place |
| Behind the van, all four places full | No room left in here | Nothing |
| Behind the van, with empty hands | Take out wheel | It is in your hands |
| Anywhere, with full hands | Drop wheel (Q, B, or the button) | It falls down in front of you |

- What is loaded is held fast, bumps into nothing and weighs nothing. So the van drives as if it were
  empty.
- A thing that falls out of the world comes back to where it lay still last. That is the only time it moves by
  itself.
- When a player leaves with something in their hands, it goes back to its farm. When a player dies, it falls
  down where they are.

## What the save gets

- What somebody holds gets a place at its farm: where the farm says (`Return` of the yard), or else the
  middle of the yard.
- What lies in the farm's own van keeps its cargo place, `cargo:<van>:<1 to 4>`, and comes back in it.
- What lies in a van of nobody, or of another farm, counts as lying on the ground behind it.
- A part on somebody else's car goes home, because that car may not be there next time.
- When a farm's own car or van is gone, for example because it fell out of the world, the parts on the car
  wait for it and come back with it. What lay in the van lies where the van was last.

## For the other systems

```luau
-- The farm's van. The Uid comes before AddCar, and then its cargo places work by themselves.
van:SetAttribute("Uid", vanId)
VehicleServerService:AddCar(van)

-- Where things go that somebody held when the farm was saved
ItemServerService:PutBack(farmId, { Middle = middle, Size = plot.Yard, Return = besideTheBarnDoor })

-- What somebody did with a thing
ItemServerService.Moved:Connect(function(uid, at, player) end)

ItemServerService:GetCarried(player) -- the thing in their hands, or nil
ItemServerService:Find(uid) -- where a thing is, or nil
ItemServerService:Remove(uid) -- takes one thing out of the world and out of the save for good
```

The four calls of `items-first` stay as they are. A van and its things can come in any order.

## How it is built

- `ItemSystem` owns every thing: its record, its model, who holds it, and what lies in which cargo place. It
  hears `PickUp`, `Drop`, `Store` and `Take`.
- `PartSystem` keeps the slots of a car and the bolts. It hears `FitPart`, `RemovePart` and `Bolt`, and asks
  `ItemSystem` for the thing in a player's hands.
- `ItemClientService` puts "Pick up", "Load" and "Take out" on the list of the one button. Drop's button is
  still drawn by the screen of `PartSystem`, in the same row as before.
- Loading keeps the owner of the van's physics (`_Item.HoldFast`). A weld would hand the van to the device of
  whoever stands near, while the server still works its springs, and then the van tips over.
- `PartServerService` still has `PickUp`, `Drop` and `IsCarrying`, because the seats of `VehicleSystem` ask
  there. They only pass the question on.

## Chosen while the developer slept

- **You load from behind.** At the side of the van there is a wall between you and the things.
- **The first free place is the one furthest from the door.** The player doesn't choose the place.
- **The closed back door turns see-through while you stand at it,** only on your own screen. The van's doors can't
  open yet, and without this you would not see what you loaded.
- **One thing takes one place, however big it is.** An engine block takes one like a battery does.
- **The wheel and the battery in the village belong to nobody,** so no save keeps them. They are only there to
  try this. They go when Mirja's shop sells things.
- **Plain blocks for the things,** as in `items-first`.

## Known and left as it is

- The van of the village gets its `Uid` from `EngineSystem` (`van1`, `van2`). In `farm-yard` the farm sets it
  before `AddCar`, so the cargo places follow the farm's van there without a change here.
- The black line in the middle of the back door stays while the door is see-through.

## How it was tested

Specs for carrying, loading, taking out, a full place, a wrong place, a van that is gone, a car that is gone, a
thing that falls out of the world, the buttons, and what the save gets.

Played in Studio with the keys, in a new Baseplate:

- Wheel and battery picked up and loaded in the village. The van stood still and upright.
- Driven to farm 1, about 1.5 km, with two hard brakes from 59 studs a second. Neither thing moved in the van.
- The battery taken out and put down in the yard. The van went back to the village, far enough that the device
  no longer had the battery. Back at the farm it lay in the same spot. The way back to the farm was a jump and
  not a drive.
- A test script steered on the way, through the same controls that the touch buttons use.

Played as a phone (iPhone 13, lying down): pick up, load, take out and drop by tapping. No drive with a load on
the phone.

Not tried in Studio, only in specs: two players at one van, and a farm's save with things in its van.

