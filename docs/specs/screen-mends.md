# Five mends on the screens

The tester played day-base-27 on 27 December and found five things on the screens that a player reads wrongly or can't
read. Each one is small. No new picture was uploaded for any of them.

## What a player sees now

| What | Before | Now |
|---|---|---|
| A small phone with a notch, while you start the van | The strip "Good" lay on View, and Lights was under the strips | Only Get out stands beside the three strips. Lights and View come once the van drives |
| The same phone, while you drive | The arrows and the brake covered half of two dials | The arrows and the pedals are narrower there, 59 units each. All three dials are free |
| The button Heater | A snowflake, which looks like cold | Three warm waves |
| Work mode at a PC | The thermometer and the bread became tiny and jumped to the top | They stay as large as before, in the same place. Back and Undo stand beside them |
| The wrench on the tool board | An open-ended spanner, but the hand holds an adjustable wrench with a red grip | The same wrench as in the hand |
| The bread at 24 % and less | A corner and a bit of crust | The whole slice stays as a dark shape behind the crumbs |

"Small phone with a notch" is 568 x 320, where the notch leaves 473 units for buttons. On wider phones the driving screen
stays as it was.

The tester also saw the bread hidden behind the goal note on that phone. The branch `goal-beside-the-bread` (pull request
182) moves the note beside the bread, so nothing is done about it here.

## How it works

- **The warm sign** is the steam over the bowl, which is on our sheet of pictures already. `Sheet` knows now that a picture
  can be a piece of another one.
- **The wrench on the board** is drawn from the finished model `wrench`, as the food in the bag is. So a new model changes
  both. A tool without a finished model keeps its drawn picture.
- **The narrow pads** leave the middle of the view free for as much as the dials take, and never get narrower than a finger
  needs.

## The files

| File | What changed | Whose it is tonight |
|---|---|---|
| `Shared/Look/Sheet`, `Icon` | The sign `Warm`, a piece of the bowl's picture | ui-designer |
| `Shared/Look/ModelPicture` | A model can be shown from any side, as large as it fits | ui-designer |
| `SurvivalSystem/…/_WarmthViewSetup/Bread`, `SurvivalSystem/SystemPackage/NeedLooks` | The dark shape, and large in Work mode at a PC | coder-c |
| `PartSystem/…/PartClientService/_ToolBoard`, `_Hud` | The model on the board, and the column beside the thermometer | coder-b |
| `EngineSystem/…/_EngineScreenSetup/init`, `Controls`, `HelperPlace` | The heater's sign, and which buttons stand beside the strips | coder-d |
| `VehicleSystem/SystemPackage/ScreenFacts`, `DrivingScreen/init`, `PedalPad`, `touchControls`, `touchPad` | The narrow pads, and View can be hidden | coder-d |

## Chosen while the developer slept

- **Lights and View go away while the van is started, and not the strips.** Whoever starts a cold engine reads the strips
  all the time. The two buttons are back a second later.
- **Start may lie on the speed dial.** The van stands still then, so the dial says 0.
- **A dark shape for the eaten bread, and not a plate.** The tool board shows a missing tool in the same way. A plate was
  easy to read, too, but it would be a new thing in the look that you picked.
- **Back and Undo move, and not the thermometer.** So the two gauges are always in the same place at a PC.

## What was tried

Not tried in Studio yet. The rules have their specs.
