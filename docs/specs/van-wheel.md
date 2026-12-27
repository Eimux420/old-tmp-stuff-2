# The van's steering wheel turns

Branch `van-wheel`, on top of `day-base-20`. The first of three small pieces for the van's cab. It answers your finding
of 24 December that the steering wheel of the van doesn't work as it should.

## What was wrong

Nothing in the code turned the steering wheel. It was held fast to the dashboard, so it stood still while the front
wheels steered.

## What you see now

- **The steering wheel turns with the front wheels**, clockwise for right and the other way for left. With the front
  wheels all the way over it is 150 degrees round. Let go of the steering, and it comes back.
- **You see it on a friend's van too**, also from outside through the glass.

## How it works

- The finished steering wheel hangs on a motor of its own, `steering_wheel`, at the point where the model maker has the
  end of the steering column. `CarBuilder:HangMover` makes a motor for a piece that had none.
- `WheelRig` turns it. It turns the four road wheels already, on the driver's device and on everybody else's. Nothing new
  is sent.
- A car without that motor works as before: the Kettu of the driving test, and the van out of plain blocks.

## Chosen while the developer slept

| Question | Chosen | Why |
|---|---|---|
| How far does it turn? | 150 degrees, the same share all the way | A real van's wheel goes round about twice. With a key, that would be over in half a second |
| Does it follow the key or the front wheels? | The front wheels | They hang together in a real van. When the driving help steers against a slide, you see it in the wheel |

## Still open

Your note can also mean that the wheel lies wrong while nobody steers. It leans 50 degrees, as in a real van of 1995.
That is part of the model, so another angle needs a new file and your yes to an upload. This piece leaves it.

## Specs

- `WheelRig`: right is clockwise and left is as far the other way, straight front wheels bring it back to rest, a friend
  sees the same angle as the driver, and a car without that motor works.
- `FinishedCars`: the wheel rests where the model maker has it, and turns around its middle on a line that points at the
  driver.

## What was tried

Played in Studio on 27 December, by one player, with the van parked and on a drive with a bend each way.

- D brings the wheel 150 degrees round to the right in half a second, and A as far to the left. It is back about a third
  of a second after you let go.
- On the drive it follows the front wheels and stays in its place on the dashboard.
- It looks right from the driver's seat and from outside through the glass.

Not tried: a friend's van with a second player, a phone, and a controller.
