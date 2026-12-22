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
| Shift + C in the van also turned on Roblox's shift lock, for players who use it | Shift only goes with C there. The van's keys take it before Roblox's shift lock hears it |
| "Get out" of the van put you on one fixed spot, whatever stood there | It looks for room, like the Kettu: your own side first, then the other side, then on top |

## What I picked, and why

| Open detail | What I picked | Why |
|---|---|---|
| Where a passenger looks from | As high over their seat as the driver over theirs | Every seat looks over the seat in front of it, and a new car needs no new numbers |
| A passenger who looks around | The view stays where they look. The driver's still turns back to the road | The driver needs the road. A passenger watches the lake or reads the map |
| The right stick of a gamepad | Looks around in the car, for the driver too, always at the same speed | The view for walking did that for passengers, so they would have lost it. Roblox's own setting for the stick's speed can come with our settings screen |
| Looking up from behind the car | At most 15 degrees. From the seat it is 40 | Looking up lowers that camera, and from about 21 degrees it was under the road |
| Up and down the other way round | The car follows Roblox's own setting for it | The view for walking does, and passengers had that view before |
| How the van and the Kettu keep Shift for themselves | Both Shift keys have an action of their own among the car's keys. With the newer walking scripts, Roblox's shift lock is an action too, with a lower priority | The setting that turns shift lock off (`DevEnableMouseLock`) is closed to a player's own script. The first try used it, and then the van's screen and keys never came up. The specs run with more rights, so they could not show that |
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

The main chat played it in the developer's window, joined with pull request 10 (`thrown-car`):

- As a passenger, V and the View button change between the two views, on the PC and on the screen of
  a simulated Galaxy A06. From the back seat you look over the front seat. You get out on your own
  side.
- With a wheel in your hands, E does not seat you. Put it down with Q, and E does.
- In the van the seat buttons of other cars are gone. With a wall beside the door you get out on the
  other side, and without one on your own.
- The right trigger, with a test button under the pointer: one click on foot, none in the van, and
  none in Work mode, where it turns the bolt.
- Shift with shift lock on: Roblox heard none of three presses in the van. Shift + C pushes the
  choke in. The Kettu got the same action after that round.
- On the phone screen two quick taps on "Get out" leave the view as it was. One tap on View a second
  later changes it.

## Trying it in Studio

Once this is merged, wait until "Publish to staging" is green. Then the changes are in your place.

1. Open your place **Cold Start Staging** in Studio. If Studio asks about a recovery file, click
   **Ignore**.
2. Click the blue triangle at the top left to play (or press F5).
3. Turn left at the sign BOLT TEST, look at a wheel on the bench and press E. Carry it to the half
   van in the snow, next to the blue sign. No "Sit down" button comes up while your hands are full.
4. Press Q to put the wheel down. Now the button is there. Press E to sit down.
5. Press C three times: the choke comes out. Hold Shift and press C: it goes back in, a step each
   time.
6. Press X. You stand on your own side of the van.
7. Hold the right mouse button and drag to the right until you see the blue board DRIVE THE KETTU.
   Hold W for about 15 seconds.
8. Go to the passenger side of the orange car and press E at "Ride along". Press V twice: you see
   the car from behind, and then from your seat again. Press X to get out.
9. Click the red square at the top left to stop. If Studio asks you to save, choose **Don't Save**.

## Not tried

- Three things that came in after that round: the limit when you look up from behind the car, the
  setting for up and down, and Shift in the Kettu.
- A real phone, and a real gamepad in the hand.
- Two players at once. The rules for that are in the specs.
