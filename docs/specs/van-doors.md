# The van's front doors open

Branch `van-doors`, on top of `van-seat-back`. The third of three small pieces for the van's cab. It answers your
finding of 24 December that the van's doors should open as the Kettu's door does.

## What you see now

- **You get in with one press, as before.** Press E at the seat: the door beside it swings open, you sit down, and it
  shuts behind you.
- **You get out, and the door opens and shuts again** a second later. You stand a little further back than before, so
  it swings past you.
- **The left door** is the driver's. **The right door** is for both passengers in the front. Whoever sits on the wooden
  box has none, because the back doors stay shut.
- **Everybody near the van sees the door swing and hears it**, with the two sounds of the Kettu's door.

## How it works

- Each finished door hangs with its glass on a motor at its hinges: `door_l` and `door_r`, two points that the model
  maker had put there for this. `CarBuilder:HangDoor` does that.
- Each seat names the door beside it in its attribute `SeatDoor`. A seat without that name works as before, and so does
  a car without these motors: the Kettu of the driving test, and the van out of plain blocks.
- `CarDoors.openFor` opens a door for some seconds, on the server. If somebody opens it again in that time, the old
  seconds no longer count, so a door never shuts on the next one.
- `standBeside` puts whoever gets out beside such a door 1.7 studs further back. Beside a car whose doors don't open by
  themselves, such as the Kettu, everything is as before.
- The server only says that a door is open. `CarDoorClientService` lets it swing on each player's device, as the doors in
  the village do. `CarDoorClientService.Moved` tells the sounds of it.

## Chosen while the developer slept

| Question | Chosen | Why |
|---|---|---|
| Does the door need a press of its own, as on the Kettu? | No | You get in and out of the van all the time, and each time would take two presses |
| When do you sit? | 0.35 seconds after the press | The door is most of the way open then. Any longer and the button feels slow |
| How far does it open? | 75 degrees | As far as the model maker swung it without touching the van |
| Where do you stand after you got out? | Beside the van as before, but 1.7 studs (48 cm) further back | On the old place the door swung through your arm. You didn't see it yourself, but your friends did |
| Can you bump into an open door? | No, you walk through it | Only the van's two hidden blocks touch the world, and they decide how it drives |
| Does it move by itself on every device? | Yes | The Kettu stands still, so the server can move its door. On a moving van that would jerk |
| Do the back doors open too? | Not yet | They turn see-through when you reach the cargo. How that goes together with a door that opens is a piece of its own |

At the start of the game you sit in the van already, so no door opens then.

## Specs

- `CarDoors`: a seat finds its door, both doors swing outwards, a door shuts by itself, and a late shut never shuts a
  door that somebody opened again.
- `FinishedCars`: both doors rest where the model maker has them, turn on their front edge, and take their glass along.
- `buildStandInValko`: which seat has which door.
- `VehicleServerService`: the door opens before somebody sits down and again when they get out, and somebody who faints
  meanwhile isn't seated.
- `standBeside`: whoever gets out at a front door stands clear of it on both sides.

## What was tried

Played in Studio on 27 December, by one player: in and out many times at both front doors, E pressed twice quickly, the
wooden box, and getting out of the van while it rolls.

- Getting in: the door starts at once, you sit after less than half a second, and it is shut 1.3 seconds after the
  press.
- Getting out: you are outside at once. The door swings open in front of you and is shut after 1.7 seconds.
- You hear it open once and shut once, each time. From the wooden box no door opens.
- On the rolling van the door and its glass stay on their hinges.
- **The first try showed the door swinging through the arm of whoever got out.** Since then you stand further back, and
  it swings past you. At most your hand touches it for a moment while it shuts.

Not tried: a second player who watches and listens, a phone, and a controller.
