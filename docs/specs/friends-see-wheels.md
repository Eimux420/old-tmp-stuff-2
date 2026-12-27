# Friends see your wheels turn and steer

Branch `friends-see-wheels`, the first step of `friends-see-you` (07). It starts from `order-1`.

Until now the wheels of a car turned only on the screen of its driver. On every other screen it slid along like a sledge.

## What the player can do now

Watch a friend drive past: all four wheels roll, the front ones steer, and each goes up and down with the ground. A van
that is parked keeps its wheels as its driver left them. The headlights, the smoke and the fan were there for everybody
before, because the server sets them.

## How it works

- **Each device turns the wheels itself.** `FriendCars` finds every car by the tag `Vehicle`, and `WheelRig:Roll` turns
  each wheel as far as the car went since the last frame. Nothing is sent for that.
- **The steering is sent.** The driver's device tells the server how far the front wheels are turned, in steps of a tenth
  and at most 6 times a second, with the CarControl message `steer`. The server writes it on the car as the attribute
  `Steer`. So no shared file changed.
- **Four rays for each car** find the ground under its wheels. A car farther than 300 studs from the camera gets none, and
  neither does one that stood still for a second.

## Chosen without asking

- **The steering comes from the driver and is not guessed from the van's path.** A guess shows nothing while the van
  stands, and the wrong way in a slide on ice.
- **A friend doesn't see wheels spin on the spot or lock.** They always roll as far as the car goes.
- **Cars without an engine to start, such as those on the test ground, don't steer for friends.** They have no
  CarControl. Their wheels do roll.
- **No brake lights.** They came later, with `van-lights.md`.

## What was tried

Specs for the rolling, the steering, a car that was put somewhere else, a car far away, and the player's own car.

Played alone in Studio. The server pushed the van at 15 studs a second while the player stood beside it, so their device
saw it as it sees a friend's van:

- All wheels rolled with the way the van went, one radian for each 1.18 studs. The front ones stood 0.37 rad to the
  right at `Steer` 0.6, and the rear ones straight.
- With **A** held at the wheel, the van's `Steer` on the server went to the left.

Not tried: two players, and how smooth it looks when the van comes from another device.
