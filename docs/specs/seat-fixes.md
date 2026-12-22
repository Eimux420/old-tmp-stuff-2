# Seat fixes

Branch `seat-fixes`. The bolts, the van and the Kettu are in one game since pull requests 5, 6 and
7. Playing and reading them together showed small faults where one meets the other. These are the
ones about seats and about the bolts.

## What changes

| Before | Now |
|---|---|
| A passenger in the Kettu had only the view for walking, and V did nothing | They have the driver's two views, from their own seat. V, a press on the right stick or the View button changes between them. View stands to the left of "Get out" |
| On a phone a quick second tap on "Get out" also changed the view | View does nothing in the first half second after a seat |
| In Work mode and in the van, the right trigger of a gamepad pressed whatever lay under the pointer | It presses nothing there. `Utilities/RightTrigger` knows who has the trigger, and gives the press back when the last one lets go |
| The server gave a wheel to a player who was just sitting down | A player in a seat picks nothing up, fits nothing and turns no bolt |
| The server gave a seat to a player who had just picked up a wheel | Nobody sits down with a part in their hands. The Kettu and the van ask the same way, in `findSitter` |
| In the van, the seat buttons of other cars stayed on and did nothing | They are gone while you sit |
| Shift + C in the van also turned on Roblox's shift lock, for players who use it | Shift lock is off while you sit, and comes back as it was |
| "Get out" of the van put you on one fixed spot, whatever stood there | It looks for room, like the Kettu: your own side first, then the other side, then on top |

## What I picked, and why

| Open detail | What I picked | Why |
|---|---|---|
| Where a passenger looks from | As high over their seat as the driver over theirs | Every seat looks over the seat in front of it, and a new car needs no new numbers |
| A passenger who looks around | The view stays where they look. The driver's still turns back to the road | The driver needs the road. A passenger watches the lake or reads the map |
| The right stick of a gamepad | Looks around in the car, for the driver too | The view for walking did that for passengers, so they would have lost it |
| A player who already sits when the wheel comes | The server drops the request without an answer | It does that with every request that is not possible |

## How it was checked

The specs try what the server decides, where somebody comes to stand and from where they look:

- A player who sits picks nothing up, fits nothing, turns no bolt and lifts nothing off. A bolt
  stops when its player sits down.
- Nobody sits down who is too far away, dead, already in a seat or carrying a part, or when the
  seat is taken. Once the part is on the ground, they can.
- Getting out of the Kettu and of the van: on your own side, on the other side when a wall is
  there, and on top of the Kettu when both sides have one.
- The eyes of all four seats, in a car that is turned and on a slope.
- The right trigger stays taken until everybody who took it has given it back.
