# The finished Kettu and van in the game

The piece `finished-cars`: the finished models take the place of the grey blocks. The files are not in the game yet,
because an upload waits for the developer's yes. So the code is ready before them, and **without the files the game
looks as it does today**. This file grows with the steps.

## Step 1: stand-ins for the tests

`Tests/Fixtures/FinishedModels` builds a stand-in for each finished model of the Kettu and the van, out of plain boxes.
They have the names, the sizes, the places and the points of the real files. `put()` lays them into
`ReplicatedStorage.Models`, where the game looks for finished models, and gives back what takes them away. Nothing of
it is in the game itself.

They copy what is easy to get wrong with the real files:

- Roblox turns every mesh half around, so a part's main piece looks the wrong way. Only `Mount` tells where it goes.
- The pivot is the middle of the main piece, and not the zero point.
- The paint is in the `Color` of the doors, the bonnet and the body. Everything else has a picture, and its `Color`
  shows nothing.

`Data.json` beside it comes from the model maker's own lists. After a change there, run this from the top of the repo:

```
python tools/stand-ins.py origin/all-models
```

A spec holds each finished model against the game's part list: all have as many bolts as `Parts.luau` gives them, and
each has a slot of the game. So nothing that is saved has to change.

## Step 2: the parts

A part looks finished as soon as its file is there, in the hands, on the ground, in the van and on the car. Until then
it is the plain block of today.

- **Where it sits:** a finished part gets the pivot of its plain block, counted from `Mount`. So it lies, stands and
  hangs on the wall by the same numbers as today, and the bolts, the rings and the wrench go where the file has them.
- **In the hands** it sits where the model maker put it (`Hold`).
- **Left and right:** the doors, the front corners and the front seats have a model for each side. A loose one shows
  the left one. When it goes on the right side it becomes the right one, and stays that. The see-through copy on the
  car shows the right side already. The save knows only one part type, as before.
- **Broken parts:** a picture hides the colour under it. So a broken part goes without its picture and shows the rusty
  colour of today.
- **A file with a mistake** (no `Mount`, or a bolt too few or too many) is left out, with a line in the output. The
  plain block stands for it.

## Step 3: the bodies

The finished bodies go over the plain blocks as soon as their files are there. Until then every block is as today.

- **The van:** `van_body` and `van_inside` take the place of the model `Body`, and `van_wheel` hangs on the four motors.
  The hidden blocks that collide, the seats, the cargo places and the lamps' lights stay. The fan, the choke knob, the
  key and the pedal move on the motors of today, at the finished places. The game's own dials lie on a flat glass over
  the painted gauges. Both back doors get see-through when you reach the cargo.
- **The Kettu in the barn:** `kettu_shell` and the parts that are built in go over the blocks, which still collide. The
  left door hangs on its real hinge and opens 65 degrees, as the model maker says. The windscreen keeps its cracks. The
  four warning lamps sit on the lower edge of the gauges. Under the car stand four stacks of finished wood.
- **The engine stand** and the bare block on it.
- **The Kettu of the driving test:** the whole finished car. Its seats are lower and narrower, because the finished roof
  is lower. It has no cracks, and it takes the paint of the test yard.

## What must happen for the real files

1. The developer's yes to the upload.
2. The files go into `ReplicatedStorage.Models`, with a line `Models` in `default.project.json`.
3. A look at all of it in Studio. The stand-ins are boxes, so nobody has seen the real shapes in the game yet. Look at
   the warning lamps on the gauges, the dials in the van, and the door of the Kettu when it is open.

For the owner of `EngineSystem` and `VehicleSystem`, then:

- The choke knob of the finished van has a rod for 0.38 studs, and `VanView` pulls it out by 0.6 (`CHOKE_TRAVEL`).
- `WheelRig` lifts a wheel past its bump stop. The model maker asks for 0.08 m at the most, or the tyre comes through
  the wing of the Kettu.
- The eye of the test Kettu's driver is at x -1.15 (`VehicleCatalog`), and the finished seat is at -1.38.

## Chosen while the developer slept

- A part without its picture is a plain look for a broken one. The models have no broken versions yet. A better one is a
  second picture for each sheet, and that is the model maker's.
- Parts that have no finished model yet, such as the sport ones, stay plain blocks.
- The finished door of the Kettu opens 65 degrees and not 85, because its hinge is made for that.

## Tried in Studio

One player, on 23 December, with the stand-ins of all 62 models in `ReplicatedStorage.Models` and no real file:

- The battery and all four wheels went from the barn's floor and wall into the hands and onto the Kettu, each exactly
  on its slot. The see-through battery lay on its slot too. The rims looked outwards on both sides.
- The left door opened on its hinge.
- The van started with the key, drove at 21 km/h, and body and wheels stayed in place. The pedal, the dials and the
  headlights worked.
- A wheel lay flat on the floor of the cargo bay, and both back doors turned see-through.

Not tried: the real shapes, a second player, a phone, turning bolts, lowering the car, and a corner that changes sides
in play (a spec does that). The game without any files was not played again. The specs for the plain blocks pass.
