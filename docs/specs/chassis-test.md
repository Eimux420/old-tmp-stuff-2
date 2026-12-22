# Chassis test

Phase 0, order 2 (`docs/game-design/05_ai_team_workflow.md`, section 8). Branch `chassis-test`. A
stand-in Kettu made of simple parts, which you drive on asphalt, snow and ice.

## The two questions

TODO after Studio.

## What it is

- **The car**: the Kettu's real size and weight, with the driver on the left. Its engine always
  runs. Coder C's cold start and the real models come later.
- **The test ground**: east of the spawn, behind the board "DRIVE THE KETTU". Five straight lanes of
  1,500 studs each (dry asphalt, packed snow, fresh snow, slush, ice), a wide field of ice, a hill,
  a jump, and snow banks all around so you never fall off.
- **On the screen**: your speed, gear and engine speed, and for each wheel the material its ray
  sees, the grip it gets, and a bar that shows how much of that grip it uses. A wheel that slides
  gets an orange frame.
- **The Setup panel**: summer, winter or studded tyres, and every driving helper, to switch while
  you drive.
- **Two views**: from the driver's seat, and from behind the car.

| | Keys | Gamepad | Touch |
|---|---|---|---|
| Gas and brake | W and S, or the arrows | RT and LT | Pedals on the right. The higher your thumb, the harder it presses |
| Steer | A and D, or the arrows | Left stick | Two arrow buttons on the left |
| Handbrake | Space | B | Button on the left |
| Gear up and down | E and Q | RB and LB | Buttons in the middle, when the gears are not automatic |
| Change the view | V | Right stick press | View button |
| Put the car on its wheels | R | View button | Upright button |
| Get out | X | Y | Get out button |

## How the car works

Each wheel is a ray that looks for the ground. Everything else is in two pure modules, which take
numbers in and give numbers out: `Shared/Sim/Chassis.luau` has the springs, tyres, brakes and
weight, and `Shared/Sim/EngineSim.luau` the engine, clutch and gears. The week 2 `authority-test`
can run the same two under Server Authority.

The driver's device owns the car's physics (file 04, section 4.3, option B). When you get out, the
server takes the car over and holds it with the same code and the handbrake on. A car that has stood
still for 10 seconds with nobody within 30 studs is anchored.

**The car lives in real gravity.** Roblox pulls 5.6 times harder than the real world, and file 01's
numbers are real ones. While its wheels carry it, the chassis holds up the rest of that pull.
Springs, hills, body roll and braking then work with file 01's numbers as they are. In the air the
car falls like everything else in Roblox. This replaces the "divide by 5.6" step of file 04, section
5.2, which would also have made the weight that moves in a bend 5.6 times too small.

**One steady force, not a push each frame.** File 04, section 5.2 asks to compare `VectorForce` with
`ApplyImpulseAtPosition`. In a simulation outside Studio, a parked car held by a `VectorForce`
stands still at its right height. Held by one push per frame, it hangs 34 mm too high at 60 frames a
second and 94 mm too high at 30, and shakes by 2 to 8 mm. The chassis uses one `VectorForce` and one
`Torque`.

**It drives the same at 60, 30 and 15 frames a second.** Springs and tyres are worked out for the
end of each step, so a slow phone doesn't need extra small steps.

## What I picked, and why

| Open detail | What I picked | Why |
|---|---|---|
| Reverse with the automatic gearbox | Stop, keep holding the brake, and the car backs up. The gas drives forwards again | Most car games do it, and touch needs no extra button |
| Clutch with gears by hand | It works by itself | Without that the engine would stall at every stop |
| Ground without a grip value | Drives like dry asphalt, and the screen shows its real name | You see at once that a surface is missing |
| Handbrake while driving | It also opens the clutch | The engine would fight the locked wheels |
| Tyres | Summer, winter and studded | Chains and race studs come with the feature that needs them |
| How a tyre lets go | It pulls hardest at 12% slip on asphalt, 15% on ice, 20% on packed snow and slush, and 28% in fresh snow. Sliding, it keeps 80 to 95% of its grip | File 01 gives only the grip. Loose snow lets a tyre slip more before it lets go, so slides start softly there |
| Fresh snow | Holds the car back with 3% of its weight | File 01's snow level 1 |
| Which wheels lock first | The front ones, always | The car then slides straight on instead of spinning round |
| Steering with keys, helpers off | The hands turn the wheel more slowly at speed | A key is all or nothing, and full lock at 60 km/h always spins the car |
| Look around | Drag with the right mouse button, or with a finger beside the buttons | The view turns back to the road by itself |

## Numbers

TODO after Studio.

## What the specs check

They drive a Kettu without a place around it, on a flat plane.

- **Chassis**: a parked car stays within 2 cm for 20 seconds, on the flat and on a 10% slope. It
  stops within 10% of the design's distances on ice, packed snow and asphalt. It keeps its nose
  ahead when it brakes in a slight turn on ice. It stays down after a 3 m drop, at 60, 30 and 15
  frames a second.
- **Engine**: it idles at a stop, drives in the right direction in every kind of gear, stops pushing
  at the rev limit and during a gear change, and holds the car back when you let go of the gas.
- **Helpers**: the gearbox shifts up and down, and backs up when you hold the brake. The grip helper
  pulls away faster on ice. The brake helper lets you steer while braking hard. With all helpers on,
  full gas and full steering never spin the car on snow or ice.
- **Grip table**: the numbers of file 01, section 12.1, for each terrain material of file 04,
  section 5.8.

## Trying it in Studio

TODO.

## Notes for later pull requests

- **`authority-test`**: `Chassis.step` and `EngineSim.step` can run as they are. Rpm, gear and the
  gear change live in attributes on the car already. The wheels' spin and the helpers' memory are
  still in tables of `ChassisRunner`, and have to move to attributes before the server can roll the
  car back.
- **Joining the cold start**: here the engine always runs. When Coder C's engine runs or stalls, it
  sets the `Running` attribute, and `ChassisRunner` gives the wheels no drive while it is off.
- **Acceleration**: file 01's torque, gears and air drag give 0 to 100 km/h in 19.5 s, and its
  target is 16 s. About 20% more torque closes the gap, and lifts the top speed from 124 to 138
  km/h. The design files decide which number moves.
- **Screen facts**: `ScreenFacts` knows the device, the scale and the small screens. Every screen of
  the game needs that, so it can move to the shared code.

## Not in this pull request

- Other players see your car move, but its wheels don't turn on their screens yet.
- The server's check for flung or cheating cars (file 04, section 5.6) comes with the
  `authority-test`, whose table has a line for it.
- Lights, horn, sounds, damage, fuel, and the parts of the real car.
- Tilt steering. File 01 has it as a setting.
