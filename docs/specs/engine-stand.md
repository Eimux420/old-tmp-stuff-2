# The engine on its stand

Branch `engine-stand`, from `order-1`. Order 6 in `docs/game-design/07_phase_1.md`.

You build the Kettu's engine in the barn, from the bare block up to its cylinder head. The stand takes parts as the car
does, so the same buttons, the same orange shape and the same Work mode are there. Everything is in plain pieces.

## What a player can do

| Part | Comes from | Goes on after | Bolts |
| --- | --- | --- | --- |
| Pistons | the box MOTOR | the block, which is on the stand from the start | 8 |
| Camshaft, with chain and cover | the box MOTOR | the block | 4 |
| Oil pump | Mirja | the pistons | 3 |
| Oil pan | the box MOTOR | the oil pump | 7 |
| Head gasket | Mirja | the pistons and the camshaft | none, so it is done once it is on |
| Cylinder head | the box MOTOR | the gasket | 8 |

That is 30 bolts. The order is the one in `Shared/Data/Parts.luau`, and this branch changes nothing in it. A part that
comes too early has an orange shape, and a line says what goes on first: "First fit head gasket".

## How it works

- `PartServerService:AddStand(standUid, model, builtIn)` takes the stand over. To the part system it is a car: only the
  place in the records says `stand:<farm>.engine:<slot>` instead of `car:`. `RemoveCar` takes it away.
- The block is built into the stand and can't come off yet. Its record stays in the farm's drawer as it is.
- `FarmServerService` says the stand's id as `Farm.StandId`. Whoever wants to know that a part is tight on it asks
  `PartServerService:IsTight(farm.StandId, slotId)` and listens to `SlotChanged`.
- `PlainEngine` in `ItemSystem` has the shapes. Their sizes, zero points and bolts are the numbers of the finished models
  on `engine-models`, and `buildEngine` in `FarmSystem` has the slots at the same places. So the finished models can go in
  later without a change to the stand.
- Work mode starts from the front of the engine. The bolts of the pistons, the pump and the pan look down, so the
  camera starts low there.
- The test panel has **Barn**, which puts a developer in front of the stand, and **Pump, gasket**, which lays both down in
  front of them.

- `IsTight` knows bolts only, and nothing of a part's condition. The blown gasket from the box MOTOR fits as the frozen
  battery does. Whoever wants to know that the engine is good reads the condition too, with `ItemServerService:Read`.

## Small things from the tester

- The engine stand and the work lamp are out of the way: neither is where the big door swings or where you walk from
  the wheels to the car.
- "Front corner: the wheel comes off first" shows only if everything there was tight when you came. It no longer
  shows while you put the wheel on.
- "Load" and "Take out" show from 6 studs behind the van, and not from 4.5. Both always showed from the same place, as
  long as the player looks into the van.
- A long name is cut at "with" too: "oil pan" for "Oil pan with drain plug".
- A broken part has the colour of rust and dirt, so the old battery and Mirja's new one look different.
- The wheels lean on the barn's wall again after "Leave and come back". A save only knows where a thing was, so the yard
  has a list of turned places for that.

## Chosen while the developer slept

- **No finished models tonight.** They need an upload to Roblox, and that waits for the developer's yes.
- **The valve cover stays out.** The plan's list ends with the cylinder head, so the stand has no slot for it.
- **One button gives both the pump and the gasket.** The panel is long already.
- **The block can't be taken off the stand.** Without the hoist there is nowhere to put it.
- **A broken part is recoloured**, and has no cracks. That works for every part at once, and on a phone too.

## How it was tried

Played alone in Studio on 23 December 2026, with keys and mouse, and with touch on an iPhone 13.

- The box MOTOR gave the pistons and the cylinder head. The gasket and the head came too early: orange shape, and the
  line said what to fit first.
- The whole engine was built in the right order with the ratchet: 8, 3, 7, 4, none and 8 bolts, all tight. For the later
  parts a new part was put straight into the hands, to save time, so nobody has built it from start to end with a watch.
- After "Leave and come back" every part and every bolt was still there, and the wheels leaned on the wall as before.
- With touch: open the box, take the pistons, fit them, choose the ratchet, tighten three bolts, go back.
- A wheel went on the front corner, and no line said that it has to come off.
- Both leaves of the barn door open and shut from inside and from outside. No leaf touches the lamp or anything else on
  its way.
- The lamp warms at the four wheels, all round the Kettu and at the stand. It does not reach the box MOTOR.
- A player walked with a wheel from the wall to the Kettu's rear right corner on three ways, and nothing stopped them.
- "Load" showed from 6 studs and worked there. The van drove round a bend with the wheel in the back, and it stayed in
  its place. With a wheel in the hands there is no "Drive", which is the rule of the one button.

Not tried: two players at one engine, a tablet, a gamepad, and a real phone.
