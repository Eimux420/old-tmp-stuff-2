# Van cold start

Branch `van-cold-start`, order 2 of Phase 1. **This page is the plan. Nothing of it is built yet.**
Building starts when the board says that `van-body`, `grey-map`, `phase-1-shared` and
`engine-running` are joined. The piece is described in `docs/game-design/07_phase_1.md`, order 2.

The question it answers: is it fun to start a cold van and drive off in it, on every device?

Today there are two vans. Half a van in the snow has the cold engine and can't drive. The Valko
drives, and its engine simply runs. This branch makes one van of the two, and the half van goes.

## What you will be able to do

1. Sit down in the cold Valko. The engine is off, so W does nothing.
2. Pull the choke out, hold Start until the engine catches, and drive off.
3. Turn the engine off while you roll. The van rolls out, and you can still steer and brake.
4. Hear, see and feel it: the starter, the smoke behind the van, the dials, a cab that shakes a
   little, and one short buzz of the phone when the engine catches.
5. Drive along the road west with a phone, let go of the steering, and stay on the road.

## The controls

| | Phone | Keyboard and mouse | Gamepad |
|---|---|---|---|
| Choke | Slider on the left, while the engine is off | C out by 25%, Shift + C in | D-pad up and down, 10% a press |
| Start | Hold the round button | Hold F | Hold A |
| Stop | Small button at the top | F | A |
| Gas | The pedal | W | Right trigger |
| Brake and steering | As in `van-body` | As in `van-body` | As in `van-body` |
| Headlights | Small button at the top | L | D-pad left |
| Get out, view | Buttons at the top | X, V | Y, R3 |
| Put the car back on its wheels | Its button, as now | R | **X, no longer D-pad down** |

- **One set of keys.** The cold start loses its own gas, get out and view, and asks the driving for
  them. Its context keeps only the choke, Start and the lights.
- **The gamepad's D-pad down** pushes the choke in and nothing else. X is free, because the button
  for using things works only while you walk.

## The screen of a phone

There are two sets of controls, and only one of them is there at a time.

| Set | When | What is on the screen |
|---|---|---|
| Starting | The engine is off and the van stands | Choke on the left. Start and the gas pedal on the right. The helper lights and the line of words |
| Driving | The engine runs, or the van rolls | Steering, brake and gas. A small button at the top: Stop, or Start while the engine is off |

- The gas pedal is the same one in both sets and stays in its place. You need it to dry out a
  flooded engine, and a thumb still slides from Start onto it.
- The sets change one second after the catch, and only once no finger is on Start or the choke. So
  no pedal appears under a thumb that was doing something else.
- "The van stands" means under 3 km/h for half a second. An engine that dies on the road leaves you
  the brake and the steering.
- While you drive, the choke goes in by itself (the choke helper). On a keyboard and a gamepad the
  choke's keys still work.

## How it works

### One engine, two halves

`ColdStart` knows whether the engine runs. `EngineSim` knows what a running engine does to the
wheels. They meet in one question, "does it run?", which `EngineSim` learned in `engine-running`.

- `VehicleSharedService:SetEngineReader(reader)` is new and works like `SetRoadFinder`. The reader
  gets a car's model and says whether its engine runs. `EngineSystem` sets it. A car without a cold
  engine, such as the test Kettu, counts as running.
- `VehicleSim.Driver` gets `IsEngineRunning`. The driver's device and the server's own car holder
  both fill it from the reader, and `VehicleSim` hands it on to `EngineSim`.
- So `VehicleSystem` never requires `EngineSystem`. The other way round is fine.

The review of `engine-running` found three things that go wrong once an engine can be off:

- **The brake pedal must stay a brake.** With automatic gears, holding the brake at a standstill changes
  into reverse, and the pedal becomes the gas. With the engine off the van would roll down a hill. So
  `DrivingAssists` hears whether the engine runs, and changes into reverse only while it does.
- **No jolt when the engine catches with the gas held.** The clutch stays open until the engine idles.
- **No "gear down"** on the dial while the engine is off.

### Who decides

Nothing changes here. The server runs the cold start and owns the battery, and the driver's device
runs the same rules with the same dice. The driver's device moves the van. It drives with its own
answer to "does it run?", so the van pulls away the moment you hear the catch. When the server
disagrees for more than 1.5 seconds the engine stalls, and the van rolls out.

A cheater could tell their own device that the engine runs. They then drive a van as fast as any
van drives, which `CarGuard` checks as it does today. The battery and the engine's state stay the
server's.

### The gas

The driving reads the pedal, and the cold start asks it: `VehicleClientService:GetThrottle()`. The
value is what the driver presses, before the grip helper. The gas still goes to the server as the
CarControl message `throttle`, because the server's cold start needs it.

### The revs

| Who | Standing | Driving |
|---|---|---|
| The driver | `EngineRevs`, with the choke's fast idle, the flare and the uneven cold running | The revs of `EngineSim`, with the uneven running on top |
| Everybody else | The same, from the attributes | Worked out from the van's speed, by the same rule by which the gears change |

A friend outside hears a driver who changes gears by hand a little wrong. That saves a message for
every gear.

### What moves on the van

`VanView` puts parts at fixed places in the world today. In a van that drives they have to hang on
it. Each one gets a Motor6D on the `MassBlock`, and every device moves its `Transform`, as
`WheelRig` does with the wheels.

The Valko's engine is under the bonnet, and nobody opens that in Phase 1. So the red engine of the
half van is not built again. Its fan turns behind the bars of the grille, and what the engine did by
shaking, the driver's view does now: a small jolt at a cough and at the catch, and a light tremble while
it cranks. A player who asked their device for less motion (`Screen.isCalm`) gets none of it.

| Name | What it is |
|---|---|
| `fan` | Motor6D behind the grille, which gets bars instead of one plate |
| `choke_knob`, `key`, `gas_pedal` | Motor6Ds on the dashboard and the floor |
| `exhaust` | Attachment at the back of the van, with the smoke |
| `Gauges` | The part that shows the dials: revs, temperature and the three lamps |
| `headlight_l`, `headlight_r` | They are there. Each gets a SpotLight |

These parts hang on Motor6Ds, so they stay beside the van's `Body` and not in it, as the wheels do. The
finished `van-model` needs a dashboard without a knob and a key of its own, or with them as separate
parts. So the model maker should read this table before the van's inside is made.

### The road

`VehicleSharedService:SetRoadFinder` gets `MapSharedService:GetWay` of `grey-map`. The old test lanes
answer where the map has no road.

### The camera, the thumbstick and the chat

`VehicleClientService` and `Seating` both take these from the player today. `Seating` goes, and
`VehicleClientService` borrows them from `Utilities/PlayerControls` of `phase-1-shared`. The files
`ScreenFacts` and `Screen` go, and both screens use `Utilities/Screen` and `Shared/Theme`.

### Rules of Phase 1

- The battery never falls below 50%. `EngineServerService` holds it there after each step, and the
  number stands in one place, so Phase 2 can take it out.
- The air is -10 °C until `clock-and-panel` has the weather, which goes from -15 to -7 °C.
  One function answers it.
- A new player's first cold start works within three tries (01, section 7.4). `ColdStart` can do
  that already. Whether they have started an engine is remembered in a drawer of the player's save
  (`EngineDrawer`). Until saves are real, it lasts until they leave.
- The petrol comes with `van-on-the-road`.

## Which files

| What | Where it goes |
|---|---|
| `EngineSystem` | Goes over from Coder C to Coder A |
| `_EngineSetup/TestVan` and its sign, `Seating` | Out |
| `_EngineSetup` | Puts an engine into each Valko that `VehicleServerService` adds |
| `Inputs`, `Controls`, `Screen`, `Drag`, `Theme` | The starting set moves into the driving's screen. One ScreenGui |
| `VanView`, `Dials`, `EngineVoice` | Stay, and learn to move with a car |
| `TestPanel` | Stays, for its owner only, behind a line in the small Setup list. `farm-yard` moves it to the new test panel |

It goes in these steps, each a commit that runs:

1. `SetEngineReader`, `IsEngineRunning`, and the specs. The test Kettu drives as before.
2. The cold engine in the Valko, with today's keys. The half van goes.
3. One set of keys, one camera, one screen.
4. The parts, the sound, the smoke and the headlights move with the van.
5. The real road, automatic gears for everybody, the buzz, the first cold start.

## Specs first

- `VehicleSim`: an engine that is off gives no drive at full gas, and the car rolls on.
- `DrivingAssists`: with the engine off the brake pedal holds the van on a hill, also when it was in
  reverse. An engine that catches with the gas held pulls away without a jolt.
- `VehicleSharedService`: a car without a reader's answer counts as running.
- Which set of controls shows (a function of its own): off and standing, off and rolling, running,
  a finger still on Start, one second after the catch.
- Which gear a van at this speed is in, for everybody else's sound.
- `EngineServerService`: the battery stops at 50%, and the third try of a new player catches.
- No key is in both contexts, on any device.

## How the developer tries it

1. Open Cold Start Staging in Studio, write "connect van-cold-start" to the main chat, wait for
   "ready" and press Play (F5).
2. Press E at the Valko's left front door and hold W. Nothing happens, because the engine is off.
3. Press C three times and hold F until the engine catches. Let go of F.
4. Hold W and drive off. Press Shift + C until the choke is in.
5. Press F while you roll. The engine stops, and the van rolls out. Steer, and brake to a stop. Hold S
   on the hill of the test ground: the van stays where it is.
6. In Studio choose the Samsung Galaxy A06 as the device, press Play and do it again by touch. Choke,
   Start and the pedals never cover each other.
7. Drive onto the road west, let go of the steering in a gentle bend, and watch the van stay on it.

A real phone has to show the buzz. Studio can't.

## Chosen while the developer slept

The first two are questions of the plan, and the recommended answer is yes for both.

| Question | Chosen | Why |
|---|---|---|
| Do the gears change by themselves for everybody? | Yes. By hand stays in the Setup list | A stranger with keys would have to shift by hand on ice |
| Does the phone buzz when the engine catches? | Yes, once and short, only for the driver | You feel the catch even with the sound off |
| Which of its two jobs does D-pad down keep? | The choke | Up and down belong together. Turning a car over is rare |
| Can you start the engine while the van rolls? | Yes, with Start. Not by letting the wheels turn it | The plan files know no push start, and this keeps the rule simple |
| Does the engine brake the van when it is off? | No, the van rolls out | The plan says "rolls out". The brake works all the same |
| Does the engine keep running when you get out? | Yes, as in the half van today | You can warm it up while you load. Phase 1 has petrol that never runs out |
| Do friends get the choke or Start? | No, only the driver | One hand on the battery |
| Is the gas pedal there while the engine is off? | Yes | A flooded engine needs gas and Start at once |

## What could go wrong

- **The catch and the first metre.** Between the two devices up to 1.5 seconds of disagreement are
  allowed. A van that drove off and then stalls would feel unfair. To try with 200 ms of delay in
  the Network Simulator.
- **Choke, Start and gas under two thumbs** on the smallest phone. Take pictures of both sets at the size of
  the Galaxy A06 before anything gets pretty.
- **The sound of a driving engine.** The half van's idles were chosen for standing still. In a long
  drive at high revs the loop may tire the ear. Chats can't hear it, so the developer has to.
- **Two others build at the same time.** `one-button` changes how the seats' buttons come up, and
  `clock-and-panel` brings the air's temperature. Neither owns these folders, so a word on the board is
  enough.

## Not in this branch

Petrol, the heater and the warmth in the cab, a battery that can run down, worn parts, the finished
van, the radio.
