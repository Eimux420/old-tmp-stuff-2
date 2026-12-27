# Chassis test

Phase 0, order 2 (`docs/game-design/05_ai_team_workflow.md`, section 8). Branch `chassis-test`. A
stand-in Kettu made of simple parts, which you drive on asphalt, snow and ice.

## The two questions

**Does the raycast car drive well on asphalt, snow and ice, by touch too?** As far as I can measure,
yes. On all five surfaces it pulls away, steers and stops straight, and it lands softly after a
jump. The keys work, and so does a finger on the pedals and arrows in Studio's phone simulator. On
ice with studded tyres it stops from 50 km/h in 25 m, as file 01 asks. The developer drove it on the
PC on 22 December 2026 and said about the three tests: "All three feel good". A real phone is still
open. With every assist off, full gas in a bend on snow spins the car round, as it does with a real
car that drives its rear wheels. So a drive with keys starts with the grip helper on (see "Which
assists are on at the start").

**Which material does each wheel's ray see?** The one it stands on: Asphalt, Glacier (packed snow),
Snow (fresh snow), Mud (slush) or Ice, and the screen shows it for each wheel. On a custom terrain
slot the ray returns the slot's base material, tested with Snow, Ice and Asphalt. So our own terrain
looks work with the grip table, but two slots with the same base look the same to a wheel.

Two things about terrain that the real map needs: its surface stands 2 studs above the block that
fills it, and Ice terrain is bumpy (up to 0.55 studs, 15 cm). Ice here is a flat part instead.

## What it is

In Studio you start in the village now. The board "TEST GROUNDS" beside the start takes you to the
old start, and the directions here count from there.

- **The car**: the Kettu's real size and weight, with the driver on the left. Its engine always
  runs. Coder C's cold start and the real models come later.
- **The test ground**: east of the spawn, behind the board "DRIVE THE KETTU". Five straight lanes of
  1,500 studs each (dry asphalt, packed snow, fresh snow, slush, ice), a wide field of ice, a hill,
  a jump, and snow banks all around so you never fall off.
- **On the screen**: your speed, gear and engine speed, and for each wheel the material its ray
  sees, the grip it gets, and a bar that shows how much of that grip it uses. A wheel that slides
  gets an orange frame. After a stop from 50 km/h or more you see how many metres it took. With the
  gears by hand, a hint says when to shift and how to back up.
- **The Setup list**: summer, winter or studded tyres, and every driving assist, to switch while you
  drive. By touch every assist starts on, with keys only the grip helper, and with a gamepad none
  (file 01, section 12.7). On a phone and in a small window the Setup button opens and closes the
  list.
- **Two views**: from your seat, and from behind the car.
- **Riding along**: three more seats. A passenger has the same two views, and sees two buttons at
  the top right: "View" and "Get out", with their keys.

| | Keys | Gamepad | Touch |
|---|---|---|---|
| Gas and brake | W and S, or the arrows | RT and LT | Pedals under the right thumb. The higher the thumb, the harder it presses |
| Steer | A and D, or the arrows | Left stick | Two arrows under the left thumb |
| Handbrake | Space | B | Button above the pedals |
| Gear up and down | E and Q | RB and LB | Buttons above the arrows, when the gears are not automatic |
| Change the view, from any seat | V | Right stick press | View button |
| Put the car on its wheels | R | D-pad down | Upright button |
| Tyres and help | A click in the Setup list | View button, then the stick and A | Setup button |
| Get out, from any seat | X | Y | Get out button |

Those are the Xbox names of the gamepad's buttons. A PlayStation gamepad shows its own names on the
screen: R2 and L2, Circle, R1 and L1, Triangle, Cross, and Create for the View button.

## How the car works

Each wheel is a ray that looks for the ground. Everything else is pure, with numbers in and numbers
out: `Shared/Sim/Chassis.luau` has the springs, tyres, brakes and weight,
`Shared/Sim/EngineSim.luau` the engine, clutch and gears, and `DrivingAssists.luau` the help for the
driver. `VehicleSim.step` runs all three as one step. The car in the game and the car in the specs
both use it, and the week 2 `authority-test` can run it under Server Authority.

The driver's device owns the car's physics (file 04, section 4.3, option B). When you get out, the
server takes the car over and holds it with the same code and all its brakes on. Your device keeps
holding it for one more second, until the server has it. A car that has stood still for 10 seconds
with nobody within 30 studs is anchored.

**People go through the car they sat in until they are out of it.** Your own device puts you beside
the car at once. The server and a driver see you in the seat about 0.25 seconds longer, and there
the car pushed itself away from you: it jumped 0.4 to 0.6 studs, and once 2.7. So nothing of a body
touches the car from the moment it sits down until it has been outside for up to a second. Now the
car jumps 0.00 studs, in ten exits from all four seats.

**The car goes by the seat, and not by the news that you sit.** Your device learns that you sit and
in which seat in two steps. When a lot comes into the world at that moment, such as the body of
somebody who joins, the seat comes a frame later, and Roblox's `Seated` event then names no seat.
The car used that event, so you sat at the wheel without controls, and X didn't let you out: 21 of
24 times with four new bodies. Now it uses `Humanoid.SeatPart`. The event named no seat 17 times in
27, and the controls came on every time.

Roblox can also leave `SeatPart` on a seat that nobody sits in. Taking the seat's weld away as the
player sits down does it every time: the player runs around, and `Seated` never comes. The car would
then keep its camera and its keys, and X would do nothing. `Humanoid.Sit` is right all the while, so
the car asks that too. It looks again when `Sit` turns true, but not when it turns false: after X,
`Sit` is false a moment before the seat lets go. Whoever moved the player in that moment would move
the car along, 6.3 studs in a test.

**The car lives in real gravity.** Roblox pulls 5.6 times harder than the real world, and file 01's
numbers are real ones. While its wheels carry it, the chassis holds up the rest of that pull.
Springs, hills, body roll and braking then work with file 01's numbers as they are. In the air the
car falls like everything else in Roblox. Dividing the forces by 5.6 would have done it too, but it
makes the weight that moves in a bend 5.6 times too small. File 04, section 5.2 has it this way now.

**One steady force, not a push each frame.** I compared `VectorForce` with `ApplyImpulseAtPosition`,
and file 04, section 5.2 has the answer now. In a simulation outside Studio, a parked car held by a
`VectorForce` stands still at its right height. Held by one push per frame, it hangs 34 mm too high
at 60 frames a second and 94 mm too high at 30, and shakes by 2 to 8 mm. The chassis uses one
`VectorForce` and one `Torque`.

**It drives the same at 60, 30 and 15 frames a second.** The springs and the tyres are worked out
together for the end of each step. That keeps the car on its wheels when one frame takes 0.2 seconds
in a hard bend. With each spring worked out by itself, a frame like that threw the car on its side.
The driving assists look at the car once a step, so they need short steps to catch a slide early. A
frame that takes longer than 1/60 second is split into up to six steps, and the car gets the middle
of their forces. With every assist on, a stop from 50 km/h on packed snow takes 22.4 m at 60, 30 and
15 frames a second. With one step a frame it took 24.1 m at 30 and 27.6 m at 15.

## What I picked, and why

| Open detail | What I picked | Why |
|---|---|---|
| Reverse with the automatic gearbox | Stop, keep holding the brake, and the car backs up. The gas drives forwards again | Most car games do it, and touch needs no extra button |
| Rolling the wrong way with the automatic gearbox | The car brakes to a stop first, and then changes direction | Else the held brake would push a car faster down an icy slope |
| Clutch with gears by hand | It works by itself | Without that the engine would stall at every stop |
| Ground without a grip value | Drives like dry asphalt, and the screen shows its real name | You see at once that a surface is missing |
| Handbrake while driving | It also opens the clutch | The engine would fight the locked wheels |
| Tyres | Summer, winter and studded | Chains and race studs come with the feature that needs them |
| How a tyre lets go | It pulls hardest at 12% slip on asphalt, 15% on ice, 20% on packed snow and slush, and 28% in fresh snow. Sliding, it keeps 80 to 95% of its grip | File 01 gives only the grip. Loose snow lets a tyre slip more before it lets go, so slides start softly there |
| Fresh snow | Holds the car back with 3% of its weight | File 01's snow level 1 |
| Which wheels lock first | The front ones, always | The car then slides straight on instead of spinning round |
| Steering with keys, assists off | The hands turn the wheel more slowly at speed | A key is all or nothing, and full lock at 60 km/h always spins the car |
| Steering back along the road | Only while the car points within 40° of the road, and no arrow is held | You can drive straight across a road |
| Backing up with the steering assist | The faster you go, the less the front wheels turn. They use at most half of the grip | They are the car's tail then. Without this, a held arrow at 30 km/h spun the car round on every surface |
| Grip helper | It also eases the gas when the rear wheels slide sideways | With the gas down in a slide, a car with rear-wheel drive spins round |
| Prompts of other things | Hidden while you sit in the car | E is gear up, and it would also pick something up |
| Getting out | You stand beside the car on your own side. With something in the way there, you stand on the other side, and else on the roof | Your body would get stuck in the car, and a rolling car would trip you |
| The gear keys right after you sit down | They do nothing for half a second | E sits you down, and it is also gear up. Three quick presses left the car standing in third gear |
| After a ride | You always get the normal camera and the thumbstick back, whatever was there as you sat down | The bolt test can hold the camera at that moment. Giving that back would leave you with a camera that stands still, and on a phone you could not walk |
| Upright | Works for a car that leans far over or nearly stands still | It would otherwise stop a car that drives fast |
| A pick in the Setup list on a phone | Closes the list | It covers the steering |
| The chat window | Closes while you drive, and opens again when you get out | It lies over the wheels' panel and takes the clicks of the Setup list |
| Another window in front of the game, or a gamepad that goes away | The car lets go of every key and button | A key that comes up in another window never comes up in the game, and the car would drive on by itself |
| The right trigger of a gamepad | It is only the gas while you drive | Roblox also makes it click whatever lies under the pointer. With the Setup list there, the list took the click and the car got no gas |
| The View button of a gamepad | Picks buttons on the screen, and D-pad down puts the car upright | Roblox keeps the View button for that, so the car never heard it. It also opens the Setup list to a gamepad |
| Space and the jump button | The driving keys come before Roblox's own (priority 1000, file 04, section 10.1), and the driver can't jump | A jump would throw you out of the seat |
| Ice | A flat part, and not terrain | Ice made of terrain is bumpy, and a lake is flat |
| Look around | Drag with the right mouse button or with a finger beside the buttons, or use a gamepad's right stick | The driver's view turns back to the road by itself. A passenger's stays where they look |

## Numbers

Measured in Studio in Play on 22 December 2026, on the developer's PC, at 47 to 60 frames a second.
The car always stopped straight. "Assists on" is every assist, as a phone starts.

| From 50 km/h to a standstill | Winter tyres | Winter, assists on | Studded tyres | Studded, assists on |
|---|---|---|---|---|
| Ice | 51.3 m | 48.4 m | **25.1 m** | **24.8 m** |
| Packed snow | 21.5 m | 21.8 m | 19.2 m | 19.5 m |
| Fresh snow | 24.2 m | 27.1 m | 21.5 m | 24.5 m |
| Slush | 19.4 m | 19.6 m | 19.2 m | 19.3 m |
| Dry asphalt | 12.7 m | 11.9 m | 13.7 m | 12.5 m |

- **Ice with studs**: file 01, section 12.1 asks for about 25 m.
- **Fresh snow**: the brake helper makes the stop 3 m longer. It lets go of a wheel that starts to
  lock, and in loose snow a locked wheel holds almost as well as a rolling one. Real ABS stops later
  there too.
- **Hard landing**: after the jump at 60 km/h, 1.4 m above the road, and after a 3 m drop at 40
  km/h, the car bounces 42 mm.
- **Parked car**: on the flat, with a player beside it, it moved 0.0000 studs in 2 seconds, and the
  server sent no force changes. On the hill it settled by 9 mm in 8 seconds and then stood still.
- **Time**: at 60 frames a second on this PC the driving code takes 0.34 ms a frame, at most 0.48
  ms, and the screen 0.07 ms. Physics takes 0.80 ms for server and client together. File 04, section
  13.1 allows 2 ms for scripts and 2 ms for physics on a PC. The 0.34 ms are spread over the rays,
  the physics step, the attributes and the forces, so there is no cheap win in it.
- **What the screen draws**: as a Galaxy A06 in the simulator 109 draw calls and 65,585 triangles.
  The low phone may have 600 and 500,000.

## Which assists are on at the start

By touch all of them, and with a gamepad none (file 01, section 12.7). With keys only the **grip
helper**: a key is full gas or none, and the Kettu drives its rear wheels. The developer chose that
on 22 December 2026 ("On is better"). It is one table in the code, `KEY_SETTINGS` in
`VehicleClientService`, so it is quick to change if they like the car better without it.

This is what it does in a bend, played in Studio with real keys. Full gas and D were held for 4
seconds, on winter tyres:

| | Grip helper on | Grip helper off |
|---|---|---|
| Packed snow, first gear | Slides 3° at most, and drives on at 18 km/h | Slides 108°: it spins round and nearly stops |
| Ice, from 40 km/h in second gear | Slides 18° at most | Slides 153°: it ends up backwards |

It costs no speed. In the simulation outside Studio, the car gets from a standstill to 50 km/h on
packed snow in 8.1 seconds with it and in 8.8 without, on ice with studded tyres in 9.2 and 10.5,
and on asphalt in 5.2 both ways.

I also let a simulated beginner weave from side to side for 30 seconds with the gas key held down,
12 times for each box, with automatic gears. This is how often the car spun round:

| | Assists off | Only the light steering assist | Only the grip helper |
|---|---|---|---|
| Dry asphalt, winter tyres | 3 of 12 | 12 of 12 | 0 of 12 |
| Slush, winter tyres | 11 of 12 | 12 of 12 | 0 of 12 |
| Packed snow, winter tyres | 12 of 12 | 12 of 12 | 0 of 12 |
| Ice, studded tyres | 12 of 12 | 12 of 12 | 0 of 12 |
| Fresh snow, winter tyres | 0 of 12, but only 9 m driven | 0 of 12, 9 m | 0 of 12, 46 m |
| Ice, winter tyres | 0 of 12, but only 5 m driven | 0 of 12, 5 m | 0 of 12, 44 m |

The steering assist alone does not help, because it is the gas that throws the back of the car out.

## What the specs check

Most of them drive a Kettu without a place around it, on a flat plane.

- **Chassis**: a parked car stays within 2 cm for 20 seconds, on the flat and on a 10% slope. It
  stops within 10% of the design's distances on ice, packed snow and asphalt. It keeps its nose
  ahead when it brakes in a slight turn on ice. It stays down after a 3 m drop, at 60, 30 and 15
  frames a second. A hitch of 0.2 seconds in a landing, a stop or a hard bend throws it nowhere.
- **Engine**: it idles at a stop, drives in the right direction in every kind of gear, stops pushing
  at the rev limit and during a gear change, and holds the car back when you let go of the gas.
- **Assists**: the gearbox shifts up and down, and backs up when you hold the brake. The grip helper
  pulls away faster on ice. The brake helper lets you steer while braking hard, forwards and
  backwards. With all assists on, full gas and full steering never spin the car on snow or ice, and
  nor does full steering while it backs up at 30 km/h. With only the grip helper on, as keys start,
  full gas and full steering don't spin it on slush, snow or ice either. The held brake stops a car
  that rolls the wrong way down a slope. The steering turns the car back along the road, and lets it
  cross one.
- **Frame rate**: with every assist on, a stop takes the same metres at 60, 30 and 15 frames a
  second, and weaving over ice at full gas ends in no spin. One press of a gear key is one gear,
  however long the frame is.
- **Wheel rays**: with asphalt, packed snow, ice and nothing under the four wheels, each wheel reads
  its own material and grip. The forces of a car that stands still don't change.
- **People in the car**: they weigh nothing and go through the car, and so does what they take in
  hand. They get their weight back when they get up.
- **Sitting down**: a seat that comes later than the news that you sit still counts, and so does a
  seat you are in already. Each change is told once.
- **Grip table**: the numbers of file 01, section 12.1, for each terrain material of file 04,
  section 5.8.

## Trying it in Studio

The pull request has the exact clicks, once with mouse and keyboard and once as a phone.

| Try this | This should happen |
|---|---|
| Full gas on the asphalt lane | 50 km/h after about 5 seconds, 100 km/h after about 20 |
| Full brake from more than 50 km/h, on each lane | The car stops straight, and the screen shows how many metres it took |
| Full gas in a bend on packed snow with keys, first as it starts, then with the grip helper off | As it starts: it slides a little and stays on the road. Off: the back of the car swings round |
| The ice lane with winter tyres, then with studded tyres | With winter tyres it barely pulls away. With studded tyres it stops in half the distance |
| Slowly across all the lanes | Each wheel shows the new material as it gets there |
| The jump at about 60 km/h | The car lands and stays down |
| Get out halfway up the hill | The car stays where it is, and you stand beside it |

## The place it was tested in

A new Baseplate, set like Cold Start Staging: no streaming, the lighting of a Rojo build, and the
same jumping and camera settings. No script can set these two:

- `Lighting.Technology` stayed as it was, so the light can look a bit different in Cold Start
  Staging.
- `Workspace.SignalBehavior` can't be read either, but a test showed that events run deferred there
  too.

A new Baseplate runs Roblox's newer walking scripts. The older ones take the left stick before the
car hears it, so a gamepad can't steer. Cold Start Staging has the newer ones since the branch
`place-settings`.

The main chat has also played it in Cold Start Staging, joined with the bolt test and the cold start
test.

## Not tried yet

- Two players at once.
- A real gamepad in the hand. Every button works on the Xbox and PlayStation 5 gamepads that Studio
  simulates.

## Still needs a real phone

- Two thumbs at once: steering with one while the other is on the gas.
- Whether your thumbs find the arrows and the pedals while you look at the road.
- Frame rate, heat and memory on a cheap phone.

## Notes for later pull requests

- **`authority-test`**: `VehicleSim.step` can run as it is. Rpm, gear and the gear change live in
  attributes on the car already. The wheels' spin and the assists' memory are still in a table of
  `ChassisRunner`, and have to move to attributes before the server can roll the car back.
- **Joining the cold start**: here the engine always runs, and nothing reads the `Running` attribute
  yet. Once Coder C's engine sets it, `VehicleSim` has to give the wheels no drive while it is off.
- **Acceleration**: file 01's torque, gears and air drag give 0 to 100 km/h in 19.5 s and a top
  speed of 127 km/h. Its targets are 16 s and 130 km/h. Row 40 of `Questions to decide.md` asks
  what to do about it, and one number moves both, the part of the engine's power that reaches the
  wheels:

  | `Efficiency` in `VehicleCatalog` | 0 to 100 km/h | Top speed |
  |---|---|---|
  | 0.85, as it is now | 19.5 s | 127 km/h |
  | 0.88 | 18.5 s | 130 km/h |
  | 0.93 | 17.0 s | 134 km/h |
  | 0.97, the same as 14% more torque | 16.1 s | 138 km/h |

  Measured outside Studio with the specs' `TestCar`: flat dry asphalt, summer tyres, 60 frames a
  second. The top speed is where the car stops getting faster, and that takes about two minutes.
  After one minute it is still 4 km/h slower.
- **Gamepad triggers**: they do move a Direction1D action, and file 04, section 10.2 says so now. A
  half pull is half gas. The first tenth of the way does nothing: a trigger at 0.21 gives 0.13, at
  0.63 it gives 0.59, and at 0.90 it gives 0.89.
- **Screen facts**: `ScreenFacts` knows the device, the scale and the small screens. Every screen of
  the game needs that, so it can move to the shared code.

## Not in this pull request

- Other players see your car move, but its wheels don't turn on their screens yet.
- The server's check for flung or cheating cars (file 04, section 5.6) comes with the
  `authority-test`, whose table has a line for it.
- People weigh nothing yet. File 04, section 5.3 counts 75 kg for each person in the car. That
  belongs to the build stats, which come with the parts.
- The wheels use plain rays everywhere. File 04, section 5.2 asks for a sphere cast at the edges of
  snow banks.
- Lights, horn, sounds, damage, fuel, and the parts of the real car.
- Tilt steering. File 01 has it as a setting.
