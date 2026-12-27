# Each key once on the driving screen

Branch `keys-once`, on top of `van-speed-dial`. Finding P2 of 24 December: the controls showed twice while driving, on
the buttons at the top right and in a list at the bottom right.

## What the driver sees now

- **Every button at the top says its own key.** Stop had none, and now it says **F**.
- **The key list at the bottom right has only the keys that no button shows:** W gas, S brake, A D steer and Space
  handbrake. With a gamepad it has the same four. On a phone there is no list, as before.
- **Only a new driver sees it**, and only until the car has moved for 30 seconds. That counts again each time they sit
  down at the wheel. Standing with the engine on doesn't count.
- **With the gearbox by hand it is always there**, with the keys for the gears. So it is with the test tools.

## Who is new

Pull request 148 (`hunger-warning`) writes the player attribute `IsRookie`: true for the first 45 minutes of all their
play, and then false. This branch doesn't have it yet, so it reads the attribute by its name:

| `IsRookie` | The list |
|---|---|
| true | The first 30 seconds of driving, each time they sit down |
| false | Never, unless they shift by hand |
| Not there, because `hunger-warning` isn't in this build | As for a new player |

Once both are in, `VehicleClientService` can take the name from `SurvivalSharedService.RookieAttribute`.

## Where it is

- `DrivingScreen/keyList` is the list, and `DrivenTime` counts the seconds.
- The line of the engine's keys is gone from `Starter`. Its two keys stand on the buttons Stop and Lights.

## Tried in Studio

On 27 December, alone, joined with pull request 148:

- The list was there for a new player and went after 30 seconds of driving. It came back at the next time at the wheel.
- With `IsRookie` false it went at once.
- F stands on the Stop button.
- Not tried: a real gamepad, a real phone, and the gearbox by hand.

## Chosen while the developer slept

| Question | Chosen | Why |
|---|---|---|
| Take the keys off the buttons, or out of the list? | Out of the list | On the button the key stands beside what it does |
| How long does a new driver see the list? | 30 seconds of driving | The four keys are in the fingers by then, and the road is free again |
| What about somebody who forgets? | They sit down again, or look in the first 45 minutes | Four keys that nearly every game has |
