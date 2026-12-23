# Whose device moves the car

Branch `friends-move-car`, the third step of `friends-see-you` (07). It stands on `friends-hear-engine`.

A car is moved by one device at a time. That one works out its wheels and its engine, and everybody else sees the result.

## The rule

| When | Who moves the car |
| --- | --- |
| Somebody sits at the wheel | Their device |
| A friend sits down beside the driver, or gets out | Still the driver's device |
| The driver gets out | The server. It brakes, and the car is parked once it stands |
| Only a friend sits in it, with nobody at the wheel | The server |
| The driver leaves the game or loses the connection | The server, as soon as Roblox says that they are gone |
| The car hangs on a tow rope | The device that moves the car in front |
| The car did what no car can do, or it was helped out of a ditch | The server for half a second, then the driver again |
| Somebody turns a bolt on it | Nobody new. The server turns the bolt, and that changes no owner. The Kettu stands still in the barn anyway |

Most of this was built with the van. `ServerCar.getOwner` holds the rule, and `wake` in `VehicleServerService` applies it
each time somebody sits down or gets up.

## What is new

When a driver left the game, only the empty seat told the server. Until then the car still had a driver who was gone, and
Roblox gives no car to such a player. Now `Players.PlayerRemoving` takes the wheel from them first.

## What was tried

Specs for the rule, also with a driver who leaves and a car on their rope. Played with two players on one PC, 23 December:

- The guest drove at 39 km/h, the owner of the farm rode along, and the guest's window closed. The server had the van within
  half a second. It stood after 1.4 seconds and 26 studs, upright, with the friend still in their seat.
- The friend got out, pressed **E** at the driver's door and drove on at 37 km/h. The engine had kept running.
- When the owner of the farm leaves, their farm and its van go with them, as before. The friend gets a farm of their own.
- The wheels of a friend's van: 1.09 studs for each radian, steering up to 0.39 rad, no jump over 0.28 studs in 391
  pictures. The engine's speed rose to 2750 and fell again with the van.
