# Four calls for things

Branch `items-first`, from `order-1`. The small pull request of order 3 in
`docs/game-design/07_phase_1.md`: the new `ItemSystem` with the four calls that `farm-yard` and
`mirja-shop` need. Nothing new shows in the game yet.

```luau
const ItemServerService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/ItemSystem/SystemPackage/ItemServerService"
)
```

## 1. Put a new thing into the world

```luau
-- What Mirja sold, on her counter
local uid = ItemServerService:Add(farmId, { Type = "battery_std", At = counter.WorldCFrame })

-- A used wheel that is on the Kettu already, with all nuts tight
ItemServerService:Add(farmId, {
	Type = "wheel_steel",
	At = Places.onCar(kettuId, "wheel_fl"),
	Bolts = "8888",
	Condition = 60,
})
```

- `Type` is a part type id from `Shared/Data/Parts`: `battery_std`, `oilpump`, `headgasket`,
  `wheel_steel`, and so on.
- `At` is where the middle of the thing goes, or a place from `Shared/Places`. Set it a little above the
  counter or the floor, and it falls the rest.
- `Condition` (100), `Quality`, `Bolts` and `Values` can be left out.
- The answer is the id of the thing. The farm has to be open, so call it after `FarmOpened`.

## 2. List where everything is

```luau
for _, record in ItemServerService:List(farmId) do
	print(record.t, record.at, record.p) -- battery_std  ground  { 12.5, 6.4, -2890 }
end
```

The records are the ones of the save (`Shared/Types`), in copies. `world` is in the farm's yard, and `p`
counts from its middle. `ground` is anywhere else, and `p` is the place on the map. What somebody has in
their hands counts as lying where they stand.

## 3. Put it all back

```luau
-- In this order: first the cars, then the things
PartServerService:AddCar(kettuId, kettu, builtIn)
ItemServerService:PutBack(farmId, {
	Middle = CFrame.new(plot.Middle.X, plot.Height, plot.Middle.Y),
	Size = plot.Yard,
})
```

It puts out what the farm's drawer `parts` holds, and answers how many things the farm has. A new farm has
none. Call it once for every farm when its yard is ready, also for a new one, because from then on the
farm knows where its yard is. A second call only adds what is missing.

## 4. Take away everything of one farm

```luau
-- "Leave and come back" on the test panel
ItemServerService:TakeAway(farmId)
-- ... take the cars away, build them again ...
ItemServerService:PutBack(farmId, yard)
```

The drawer gets the list first, so `PutBack` brings the same things again. When a farm closes, this
happens by itself, and before every save the drawer gets the list by itself too. Nobody else writes in the
drawer `parts`.

## What it still does like before

The calls stand on today's code in `PartSystem`. `hands-cargo` moves the carrying over, and the four calls
stay as they are. Until then:

- **A loose thing that is more than 90 studs from where it first lay jumps back there.** So a battery
  can't be carried from the shop to the farm yet.
- Things in a box, a backpack, on an engine stand or in the van's cargo stay in the list with their place,
  but nobody sees them.

## Chosen while the developer slept

- **Things that can't be shown wait in the list.** A wheel for a car that isn't there is not lost and not
  thrown on the ground. The next `PutBack` tries again.
- **A thing comes back lying the way its kind does.** A save has only its position, not how it was turned.
  It is lifted out of the ground if it has to be.
- **Plain blocks for now.** Wheel, battery, oil pump, head gasket, engine block, cylinder head, seat and door have their
  own size and colour, and every other part is a dark cube, larger when it is heavier. A finished model
  with the name of the part type comes in by itself through `Shared/Models`.

## How it was tested

Specs for the four calls with the real save service, two farms, a car, a floor and a moved plot, and for
the model of every part type. Two more for taking a part out of hands and off a car. Not played, because
nothing in the game calls it yet.
