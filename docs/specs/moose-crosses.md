# The moose

Branch `moose-crosses`, first step of `road-and-moose` (file 07, order 8).

## What the player can do

On the first drive to Mirja's shop one slow moose comes out of the forest on the left and crosses the road. A yellow sign warns of
it 260 studs before. Whoever brakes sees it walk by. Whoever doesn't drives into it: the van stops as at a wall, the moose shakes
its head and walks on. Nobody is hurt, and nothing on the van breaks.

## The rules

- **When.** A farm's car drives on the loop road toward the village, and Halvor's notes say that nothing from the shop is there yet.
  It is 260 to 800 studs before the crossing then. Each farm meets the moose once on a server. Nothing new is saved: whoever
  leaves before the shop and comes back can meet it again.
- **Where.** 2,400 studs along the loop road, between farm 1 and the village (`MapCatalog.MooseCrossings`). The other seven
  crossings of file 03 come later.
- **How it times itself.** It walks to the side of the road and looks. When the next car is 6 seconds away, it steps onto the road.
  So a slow driver and a fast one both meet it. After 25 seconds it goes without a car.
- **It never pushes.** It stands while a car or a person is right before it. After 10 seconds it turns round and walks back. With no
  room to turn it is gone after a minute.
- **Everybody sees the same moose.** The server decides when it walks, stands, turns and shakes its head. It writes that down once,
  and each device works out from the server's time where the moose is.
- **One switch.** `IsOn` in `MooseSystem/SystemPackage/MooseCatalog.luau`. With `false` no moose comes. The signs stay, because
  they belong to the map.

## The finished model later

`Models:Get("moose")` takes the finished model as soon as it is in the game, and `sign_moose` the same. The plain moose has the 13
names, sizes and places of `road_points.json`, and `MooseCatalog.Joints` has its 10 joints. A hip swings 20 degrees each way, and a
front leg and the back leg across from it go together, as `road-models.md` asks.

## Chosen

| Question | Chosen | Why |
| --- | --- | --- |
| Which side does it come from? | From the left of whoever drives to the village | It is still in their lane when they get there, and they see it for longer |
| What tells that it is the first drive? | Halvor's note is "shop" or an earlier one, and neither food nor battery was bought | The save stays as it is |
| How big is what a car hits? | One upright block, 2.6 x 8.4 x 8.6 studs. The antlers and the front of the head go through | A flat side stops a car and never lifts it |
| Honking at it | Left out | No car has a horn yet |

