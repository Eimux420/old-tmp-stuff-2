# The driver's seat, the battery, and a dashboard that glows

Branch `seat-and-battery`, from `kettu-on-blocks`. Order 5 in `docs/game-design/07_phase_1.md`.

You open the boxes in the barn, put the driver's seat into the Kettu and Mirja's battery into its engine bay.
Then the dashboard glows, and you can sit down in front of it. Everything is in plain blocks.

## What a player can do

| Where | Button | What happens |
| --- | --- | --- |
| At the box MOTOR or SEATS | Open box | A list shows what is inside. One tap puts a thing in your hands and shuts the list |
| At the box BODY | none | Boards are nailed over it, and Halvor has written on its lid |
| At the Kettu's left door | Open door, Close door | The door swings. It works with full hands |
| At the driver's place, with the seat in the hands | Fit front seat | It sits there with four loose bolts, and the left door opens |
| In the engine bay, with a battery in the hands | Fit battery | It sits there with three loose bolts |
| At the Kettu, once the seat is tight | Sit down | You sit in front of the dashboard. "Get out" puts you beside the car |

- The dashboard glows while a battery is tight in the car and has charge. The old one from the barn is frozen and
  dead: it fits, and nothing glows. A button calls a thing like that by its state: "Pick up broken battery".
- A seat with a loose bolt keeps the left door open, because its bolts are behind it. "Work on front seat" is
  only there while the door is open. If somebody shuts the door on a tight seat that another player works on, their
  Work mode ends.
- Somebody can loosen the seat that another player sits in. The other one gets up then, and stands beside the car.

## Boxes in the item system

- `ItemServerService:AddBox({ Id, At, Title })` makes a box of a part in the world. What is in it are the things of
  the farm whose place is `box:<id>`. Nobody sees them, so they have no model.
- The remote `Take` works for a box as it does for a van: the server checks the reach, the right, the empty hands
  and that the thing is still in there. Two players who tap the same thing get it once.
- The part has the tag `ItemBox` and its contents in an attribute, so a player who joins late sees the same.
- `ItemServerService:Read(uid)` gives a copy of a thing's record.

## The close view

Bolts that look straight up have no side of their own. So `PartSharedService:SetViews` says from where Work mode
looks at a slot first: through the left door for the seat, and over the nose for the battery. Both parts have their
bolts where the finished models have them, so those fit in later.

## Chosen while the developer slept

- **The list shows everything that is in the box**, also what is broken, with a word for its state. The good things
  come first. MOTOR holds nine things on the first day, and four of them are the ones the engine needs next.
- **Nothing goes back into a box.** The plan doesn't ask for it.
- **The door opens by itself when the seat goes in**, for everybody and not only for the one who works. So all see
  the same car.
- **The Kettu's seat is not a vehicle's seat.** The car can't drive in Phase 1. It has only "Get out".
- **"Sit down" needs a tight seat**, and works with the door shut too, as in the van. Its button is at the back of the
  seat, and the one for the seat's bolts is on the cushion. So whoever looks into the car can sit down, and whoever looks
  at the cushion can take the seat out again.
- **Sitting is always first person**, and the view starts ahead and a little down, at the gauges. The eyes are at the
  same height for a tall and a small player, because the roof is low.
- **A long name is cut at its comma** on buttons: "front seat" for "Front seat, with belt".

## How it was tried

In Studio, in Play, on 23 December 2026, with one player:

- With keys and mouse: the seat out of the box, fitted and tightened. The battery bought at Mirja's (300 D to 180 D),
  picked up, fitted and tightened, then Night on the panel and sitting down. The way from the shop to the barn was
  a jump by script. In the later rounds the seat was put in by script too.
- On a phone screen (844 x 390) with taps: the box MOTOR, a double tap on "Open box", the battery and its bolts, sitting
  down and getting out.
- The seat gets loose under a player (made by script), and the farm leaves and comes back while the player sits: both
  times the player stands beside the car after it.
- Not tried in Play: a gamepad, a real phone, two players at once, and shutting the door by hand.

## Not in here

- The passenger's seat, finished models, and taking the engine parts further than your hands: that is `engine-stand`.
