# Van cold start

Branch `van-cold-start`, order 2 of Phase 1, on top of `order-1`. The piece is described in
`docs/game-design/07_phase_1.md`, order 2. It is built and was played alone on a computer; the last
two parts of this page say what was tried and what was not.

The question it answers: is it fun to start a cold van and drive off in it, on every device?

Before this there were two vans. Half a van in the snow had the cold engine and couldn't drive. The
Valko drove, and its engine simply ran. This branch makes one van of the two, and the half van is
gone. A Valko waits in the village street, right where players start.

## What you can do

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
| Test panel, for the developer only | "Test" at the top right, group "Engine" (since `farm-yard`) | The same button | The same button |
| Put the car back on its wheels | Its button, as now | R | **X, no longer D-pad down** |

- **One set of keys.** The cold start loses its own gas, get out and view, and asks the driving for
  them. Its context keeps only the choke, Start and the lights.
- **The gamepad's D-pad down** pushes the choke in and nothing else. X is free, because the button
  for using things works only while you walk.
- **A gamepad that picks buttons on the screen** uses A and the D-pad for that. The keys of the cold
  start rest meanwhile, and A presses the picked button.

## The screen of a phone

There are two sets of controls, and only one of them is there at a time.

| Set | When | What is on the screen |
|---|---|---|
| Starting | The engine is off and the van stands | Choke on the left. Start and the gas pedal on the right. The helper lights and the line of words. Lights, View and Get out at the top |
| Driving | The engine runs, or the van rolls | Steering, brake and gas. A small button at the top: Stop, or Start while the engine is off |

- The gas pedal is the same one in both sets and stays in its place. You need it to dry out a
  flooded engine, and a thumb still slides from Start onto it.
- The sets change one second after the catch, and only once no finger is on Start or the choke. So
  no pedal appears under a thumb that was doing something else.
- "The van stands" means under 3 km/h for half a second. An engine that dies on the road leaves you
  the brake and the steering.
- `StartingSet` decides which set is there, and its spec covers each case.
- While the starting set is there, the van holds itself, also in the moment after the catch. So it
  can't roll down a slope under a driver who has no brake pedal yet.
- The starting set lies above the pedals. The pad that feels the thumbs is as wide as brake and gas
  together, and would take a thumb from Start.
- The Upright button comes up in the starting set too, but only when the van has tipped over.
- The helper lights stand at the left on every touch screen, and in the middle on a computer.
- The panel with the grip of the four wheels is a test tool. It shows only where it fits beside the
  row of buttons, so not on a phone.
- While you drive, the choke goes in by itself (the choke helper). On a keyboard and a gamepad the
  choke's keys still work.

## How it works

### One engine, two halves

`ColdStart` knows whether the engine runs. `EngineSim` knows what a running engine does to the
wheels. They meet in one question, "does it run?", which `EngineSim` learned in `engine-running`.

- `VehicleSharedService:SetEngineReader(reader)` is new and works like `SetRoadFinder`. The reader
  gets a car's model and says whether its engine runs. `EngineSystem` sets it. A car without a cold
  engine, such as the test Kettu, counts as running.
- `VehicleSim.Driver` has `IsEngineRunning`. The driver's device fills it from the reader, and
  `VehicleSim` hands it on to `EngineSim`. A car that the server holds has nobody on the gas, so there
  it is always true.
- So `VehicleSystem` never requires `EngineSystem`. The other way round is fine.

The review of `engine-running` found three things that go wrong once an engine can be off:

- **The brake pedal must stay a brake.** With automatic gears, holding the brake at a standstill changes
  into reverse, and the pedal becomes the gas. With the engine off the van would roll down a hill. So
  `DrivingAssists` hears whether the engine runs, and changes into reverse only while it does.
- **No jolt when the engine catches with the gas held.** The engine turns the wheels only once Start
  is let go, and the gas then comes in softly.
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

The driving reads the pedal, and the cold start asks it: `VehicleClientService:GetThrottle()`. With
the engine off that is what the driver presses, and with it running what the engine gets, so backing
up counts as gas too. The gas still goes to the server as the
CarControl message `throttle`, because the server's cold start needs it.

### The revs

| Who | Standing | Driving |
|---|---|---|
| The driver | `EngineRevs`, with the choke's fast idle, the flare and the uneven cold running | The revs of `EngineSim`, never under the idle, with the uneven running on top |
| Everybody else | The same, from the attributes | Worked out from the van's speed, by the same rule by which the gears change (`GuessRpm`) |

A friend outside hears a driver who changes gears by hand a little wrong. That saves a message for
every gear.

### What moves on the van

`VanView` used to put parts at fixed places in the world. In a van that drives they have to hang on
it. Each one has a Motor6D on the `MassBlock`, and every device moves its `Transform`, as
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
| `engine` | Attachment under the bonnet, where the sound comes from |
| `headlight_l`, `headlight_r` | They are there. Each gets a SpotLight |

The Motor6D keeps where a part rests. So a van that streams out with its choke pulled comes back right,
which was the first weak spot in `phase-1-shared-2.md`. The second is gone too: the client stops
waiting for a driver's seat once the van has left the device.

These parts hang on Motor6Ds, so they stay beside the van's `Body` and not in it, as the wheels do. The
finished `van-model` needs a dashboard without a knob and a key of its own, or with them as separate
parts. So the model maker should read this table before the van's inside is made.

### The road

`VehicleSharedService:SetRoadFinder` asks `MapSharedService:GetWay` of `grey-map`. The old test lanes
answer where the map has no road.

`_VillageVan` puts the van into the street. (Since `farm-yard` the van waits at the farm's gate, and
`VehicleServerService:Put` brings it.) The blue test Kettu of `grey-map` is parked 45 studs
further on in the same lane. So the van stands a little before the start place and is turned 15 degrees
towards the road, and full gas takes it past the Kettu.

### The camera, the thumbstick and the chat

`Seating` is gone. `VehicleClientService` borrows all three from `Utilities/PlayerControls`. Both
screens use `Utilities/Screen` and `Shared/Theme`. The driving screen's own `ScreenFacts` and `Theme`
stay as short files over them: they say how much room there is beside the road, and which shared
colour is the brake's.

### Rules of Phase 1

- The battery never falls below 50%. `EngineServerService` holds it there after each step, and the
  number stands in one place, so Phase 2 can take it out.
- The air is -10 °C until `clock-and-panel` has the weather, which goes from -15 to -7 °C.
  It is one number in `ColdStartTest`.
- A new player's first cold start works within three tries (01, section 7.4). `ColdStart` can do
  that already. Whether they have started an engine is remembered in a drawer of the player's save
  (`EngineDrawer`). Until saves are real, it lasts until they leave.
  The server looks twice a second at each engine that is off. So it also counts for somebody who sits
  down before their save is open, or who stops a van that a friend left running.
- The petrol comes with `van-on-the-road`.

## Which files

| What | Where it is |
|---|---|
| `_EngineSetup` | Puts an engine into each Valko that `VehicleServerService` adds (`CarAdded`), and knows about the first start |
| `_EngineSetup/TestControls` | What the test panel changes on the server |
| `_EngineScreenSetup` | The keys, Start, the choke and the lights. It hands them to the driving with `VehicleClientService:SetStarter`, so there is one ScreenGui |
| `StartingSet`, `EngineDrawer`, `Headlights` | New small modules in `EngineSystem/Implementation` |
| `DrivingScreen/PedalPad` | Where the pedals lie, for the pedals and for Start beside them |
| `TestVan`, `Seating`, the old `Screen` and `Theme` of the cold start | Gone |

## Specs

- `VehicleSim`: an engine that is off gives no drive at full gas, and the car rolls on.
- `DrivingAssists`: with the engine off the brake pedal stays a brake and holds the van on a slope.
- `VehicleSharedService`: a car without a reader's answer counts as running. The guessed revs stay
  between idle and the limit, and four gears change up three times.
- `StartingSet`: off and standing, off and rolling, running, a finger still on Start.
- `EngineRevs`: with wheels the engine turns as fast as they make it, and never under its idle.
- `Inputs`: no key is in both contexts, on any device.
- `buildStandInValko`: the four moving parts rest where they were built and move along the van's axes.
- `EngineDrawer` and `Headlights`.

## How the developer tries it

1. Open Cold Start Staging in Studio, write "connect van-cold-start" to the main chat, wait for
   "ready" and press Play (F5).
2. The grey van stands in front of you, across the street. Press E at its left front door and hold W.
   Nothing happens, because the engine is off.
3. Press C two times and hold F until the engine catches. Let go of F.
4. Hold W and drive off. Steer with A and D. The choke goes in by itself. L turns the lights on.
5. Press F while you roll. The engine stops, and the van rolls out. Steer, and brake to a stop.
6. In Studio choose the Samsung Galaxy A06 as the device, press Play and do it again by touch. Choke,
   Start and the pedals never cover each other.
7. Drive onto the road west, let go of the steering in a gentle bend, and watch the van stay on it.

A real phone has to show the buzz. Studio can't.

## Chosen while the developer slept

The first two are questions of the plan, and the recommended answer is yes for both.

| Question | Chosen | Why |
|---|---|---|
| Where does the van stand? | In the village street where players start, until the farms have vans | It is the first thing a new player sees |
| Does the van's engine pull while Start is still held? | No | With full gas, which a flooded engine needs, the van would jump away at the catch |
| Do the gears change by themselves for everybody? | Yes. By hand stays in the Setup list | A stranger with keys would have to shift by hand on ice |
| Does the phone buzz when the engine catches? | Yes, once and short, only for the driver | You feel the catch even with the sound off |
| Which of its two jobs does D-pad down keep? | The choke | Up and down belong together. Turning a car over is rare |
| Can you start the engine while the van rolls? | Yes, with Start. Not by letting the wheels turn it | The plan files know no push start, and this keeps the rule simple |
| Does the engine brake the van when it is off? | No, the van rolls out | The plan says "rolls out". The brake works all the same |
| Does the engine keep running when you get out? | Yes, as the half van did | You can warm it up while you load. Phase 1 has petrol that never runs out |
| Whose first cold start is easy, the crew's or the player's? | The player's. The glossary says so now | The farm has no save of its own yet, and somebody who joins friends has never done it either |
| Do friends get the choke or Start? | No, only the driver | One hand on the battery |
| Is the gas pedal there while the engine is off? | Yes | A flooded engine needs gas and Start at once |

## What is still open

- **The catch and the first metre.** Between the two devices up to 1.5 seconds of disagreement are
  allowed. A van that drove off and then stalls would feel unfair. One start with 200 ms of delay went
  well. More starts should show how often the two disagree.
- **The sound of a driving engine.** The half van's idles were chosen for standing still. In a long
  drive at high revs the loop may tire the ear. Chats can't hear it, so the developer has to.
- **Two others build at the same time.** `one-button` changes how the seats' buttons come up, and
  `clock-and-panel` brings the air's temperature.
- **The speed covers the middle of the dials** while you drive in the view from the seat.
- **The parked Kettu.** Once it leaves the street (`_TestCar` of `grey-map`), the van can stand
  straight, a one-line change in `_VillageVan`.

## What was tried

Alone in Studio, in the village street, with streaming on:

| With | What |
|---|---|
| Keyboard | E at the door, W with the engine off, C twice, F: caught at the first try. Gas, steering, the view from outside, lights, reverse |
| Samsung Galaxy A06, by touch | The choke, Start, then only the gas: the van passed the Kettu, followed the road out of the village and reached 73 km/h in third gear by itself. Stop at 47 km/h, braking to a stand, and the starting set came back |
| Samsung Galaxy A06, after the review | The right edge of Start, over the pedal pad. An 11 degree slope: no movement with the engine off, during the start, or with a finger on the choke after the catch. On its roof with the engine off, Upright put the van back on its wheels |
| iPad (10th generation), after the review | The middle of Start, over the pedal pad. No light covers a button |
| Streaming | 3200 studs away the van left the device. Back again it had its knob where the choke was, and one set of dials, smoke and sound |
| 200 ms of delay | One start and one drive. The device caught first and the server followed |
| The rest | The first start is remembered. A van that loses its body comes back cold in the street. The test panel opens |

Not tried: a second player (the PC had too little memory free), a gamepad (only the words on the
buttons were seen), a real phone and its buzz, the sound by ear, a thumb that slides from Start onto
the gas (the simulator can't move a finger), and a new player who takes over a van that a friend left
running.

## Not in this branch

Petrol, the heater and the warmth in the cab, a battery that can run down, worn parts, the finished
van, the radio.
