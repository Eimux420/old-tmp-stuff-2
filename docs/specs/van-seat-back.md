# The van's front seats stand further back

Branch `van-seat-back`, on top of `van-wheel`. The second of three small pieces for the van's cab. It answers your
finding of 24 December that the seat stands in the door opening and has to move back.

## What you see now

- **The three front seats stand 1 stud (28 cm) further back.** Their backs are at the pillar behind the door, and not
  in the middle of the door's window. The whole door is free to get in.
- **What you see from a front seat is the same as before.** The dials, the key and the choke are as large as they were.
- **The seat on the wooden box** and its view stay as they were.

## How it works

- `SEATS_Z` in `buildStandInValko` says where the front seats are. The seats that players sit on and the finished ones
  that you see go by it, and so do the plain blocks.
- The finished seats go to that place wherever their file has them. So the model maker can put them there in the file
  too, and nothing moves twice.
- One stud is as far as it goes. After 1.07 the back of the seat stands over the wooden box, and after 1.15 the foot of
  the seat goes into the step of the cargo floor.

## Chosen while the developer slept

| Question | Chosen | Why |
|---|---|---|
| How far back? | 1 stud | The back of the seat is behind the window then, and it stays clear of the box |
| Do the driver's eyes go back too? | No | The dials would be a third smaller, and a phone shows them small already |
| And the eyes of the friend on the box? | They stay over the box | They went by the driver's seat, so they would have moved forward, between the heads of the friends in front |

## For the model maker

In `valko_shape.py` the three front seats are at z -2.00, and `part_van_inside.py` has the cushions from -2.92 to -1.05.
In the game all of it is 1.00 further back. When the file changes, `Data.json` of the stand-ins has to be made again.

## Specs

- `FinishedCars`: the backs of the finished seats end behind the door's window and before the box, and the driver sits on
  the cushion.
- `VehicleSharedService`: the rider's eyes stay over the box, and the passenger's are as far from their seat as the
  driver's.
- `UseRules`: which seat the button takes, now with the seats in their new places.

## What was tried

Played in Studio on 27 December, by one player.

- From the side, the back of the seat stands at the rear edge of the door's window.
- From the driver's seat the dials, the key and the choke look as before. The engine started, and the van drove a bend
  each way.
- The button is right at both front doors and behind the van. In front of the nose "Drive" still comes, up to 2.5 studs
  before the bumper.
- From the wooden box you look out through the windscreen, over the front seats.

Not tried: a friend in front of you while you sit on the box, a phone, and a controller.

Seen on the way and left alone: from outside, the driver's left arm and foot stick out through the shut door. The seat
is as near to the door as before, and the body is wider than the room there. A pose with both hands on the steering
wheel would solve it.
