# The driver's arms on the steering wheel

Branch `arms-on-the-wheel`, on top of `hands-on-the-wheel`. That one shows the driver their own two hands. This one is
for everybody else: a friend who sat behind the wheel had their hands in their lap, and the wheel turned by itself.

## What you see

- **Whoever drives holds the steering wheel with both hands.** You see it from the seat beside them, through the
  windows, and on your own body when you press V.
- **The hands go along when they steer.** Each stays on its own half of the wheel, as in the driver's own view.
- **They lean forwards a little and sit at the front of the seat.** The arms of a Roblox body are short. So each body
  goes as far forwards as its own arms need, and no further.
- **Their elbows stay inside the car.** They point across the wheel, and none goes out through the shut door.
- **When they get out, the body is as before.**

The Kettu's steering wheel stands still, so nothing changes there yet.

## How

- `DriverArms` finds the weld that Roblox makes for whoever sits down, works out how far forwards this body has to go,
  and gives each arm an `IKControl`. Roblox bends the arms by itself then. No animation is needed.
- Each `IKControl` has a `Pole` in the car, which says where the elbow points. Without it Roblox bent the left arm out
  through the door, by half a stud. I tried all directions in the game: from 20 degrees under level to 40 over it the arm
  bends the same way for every turn of the wheel. Further down it jumps between two ways. 20 over it is what I took.
- `DriverArmsClientService` looks five times a second who drives, on each player's device. The server knows nothing of
  it, and the body moves on that device only.
- `SteeringRim` is where on the rim a hand is. It was in `SteeringHands`, and both use it now.
- `BodyArms` finds the arms of a body, measures them and bends them. It was in the arms that carry things (`_Arms`), and
  both use it now.

## Chosen while the developer slept

| Question | Choice | Why |
| --- | --- | --- |
| How does the body get to the wheel? | It leans 12 degrees and slides forwards, by up to 1 stud | With its back at the seat, the hands of a body made of blocks end almost a stud before the wheel. Only sliding brings it off the seat |
| Where are the hands? | Almost at the sides of the wheel, lower than in the driver's own view | Most arms don't reach further up. Nobody sees both at once |
| How is a hand turned? | As straight as the arm | Turned like the rim, the wrist of a body made of blocks looks broken |
| What about the arm in the shut door? | The elbows point inwards, and the body moves 0.35 studs to the middle of the van | A wide body has its left arm outside the door. More than that and it sits in the friend beside it. The arm of a wide body is still a little in the door |
| Does the server do it? | No, each device does it | It is only a look. The place of the body in the van stays the same for everything else |

## How it was tried

Played on 27 December in Studio by one player. For the pictures the camera stood beside the van and in the friend's seat.

- **The first try found the elbow.** The left one was half a stud outside the shut door. Now the arm stays inside for the whole way
  of the wheel, from one side to the other. The hand goes 0.15 studs into the inner side of the door, and nothing shows outside.
- **No jumps.** In 197 pictures in a row an elbow never moved more than 0.06 studs from one to the next.
- **The hands** end 0.3 studs before the rim, and 0.4 with the wheel all the way to the left. The arms of that body are made of
  blocks and no longer than that. From outside it looks as if they hold it.
- **Getting out** leaves nothing behind. After getting in again both hands are back. A passenger's hands stay in their lap.

Not tried: two real players. One Studio window has only one.

## Left out

- The driver's head doesn't turn, and nobody presses the pedals.
- The horn, the key and the choke: the hand that reaches for them is a piece of its own.
