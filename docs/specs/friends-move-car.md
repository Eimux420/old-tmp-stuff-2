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

Specs for the rule, also with a driver who leaves and a car on their rope. **It needs two players to be sure:** ride along,
then close the driver's window while the van drives. It has to stop, and the friend has to be able to get out and drive.
