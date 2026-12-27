# Hands on the steering wheel

Branch `hands-on-the-wheel`, from `day-base-29`. It goes on with "adding hands to the game, a little bit of The Long Drive
mechanics".

The van drove itself: from the driver's seat you saw a steering wheel that turns, and no hands on it.

## What you see

- **Two hands in work gloves hold the steering wheel** while you drive and look out of your seat. They are the same gloves as
  when you carry something, with a sleeve in your crew colour.
- **They go with the wheel.** Steer to the right, and the left glove comes up while the right one goes down, out of the
  picture. Then the wheel slides through your hands, so your arms never cross.
- **The dials and their lamps stay free** while the wheels stand straight, and so does the wide strip of tape at the top.
- Look down, and you see both hands and the whole wheel.
- With the view from behind (**V**) they are gone, and a friend beside you has none.

## How

- `SteeringHands` in `VehicleSystem/SystemPackage` holds the sums and the two gloves. It reads how far the wheel is turned from
  the motor that turns it, so it needs no numbers of the van.
- `DrivingCamera` owns them. It hides the driver's own body in the seat view and shows it from behind, and the gloves are the
  other way round. They move right after the camera.
- A car whose steering wheel stands still, such as the Kettu now, has no hands.
- Only the driver's own screen shows them. Nothing is sent.

## Chosen while the developer slept

| Question | Chosen | Why |
|---|---|---|
| Where on the wheel? | 45 degrees from the top, to each side | By the numbers they show in the lowest tenth of the picture there. Higher up they cover the lamps, and from 60 degrees on nobody sees them |
| Do they go all the way round with it? | No, each stays on its own half | Over the top of the wheel a glove would cover the lamps and a third of the speedometer in every bend |
| How do they lie on the rim? | Turned 22 degrees towards the elbows | Square to the rim, the wrists bend by 66 degrees and look broken. A drawing with the real numbers showed it before anybody played |
| Bare hands? | No, the gloves | They are the hands that players know from carrying, and it is winter |

## How it was tried

Played on 27 December in Studio by one player, on a PC and on a phone (Samsung Galaxy A16, on its side).

- **Straight ahead** both gloves are right under the dials, and IGNITION, BATTERY and CHOKE can be read.
- **All the way to one side** the glove on the other side comes up beside the tape. It covers a few letters of the word next to it
  until the wheel goes back. The dials stay free, by day and at night.
- **Looking down**, both gloves with their sleeves hold the rim.
- **V** takes them away, and the next press brings them back. The same for getting out and in again. A passenger has none.
- **On the phone** all buttons stay free, and steering and gas with two fingers works as before.

## The step after it

Friends see the driver with hanging arms, and the left one sticks out through the shut door. Those arms can hold the wheel at the
same two places. The seat stands about a stud too far back for them, so the body has to lean forwards.
