# Four mends on the screens

The tester played day-base-27 on 27 December and found things on the screens that a player reads wrongly or can't read.
Each one here is small. No new picture was uploaded for any of them.

## What a player sees now

| What | Before | Now |
|---|---|---|
| The button Heater | A snowflake, which looks like cold | Three warm waves |
| Work mode at a PC | The thermometer and the bread became tiny and jumped to the top | They stay as large as before, in the same place. Back and Undo stand beside them |
| The wrench on the tool board | An open-ended spanner, but the hand holds an adjustable wrench with a red grip | The same wrench as in the hand |
| The bread when you are hungry | At 24 % and less only a corner and a few crumbs, which nobody knows as bread | What is eaten stays as a dark shape from the first bite on. The last crumbs still look like a slice |

The tester's fifth find is the driving screen on a small phone with a notch (568 x 320). Two other branches solve it:
`small-phone-places` (pull request 188) makes room between the buttons and the dials, and `goal-beside-the-bread` (182)
moves the goal note beside the bread.

## How it works

- **The warm sign** is the steam over the bowl, which is on our sheet of pictures already. `Sheet` knows now that a picture
  can be a piece of another one.
- **The wrench on the board** is drawn from the finished model `wrench`, as the food in the bag is. So a new model changes
  both. A tool without a finished model keeps its drawn picture.

## The files

| File | What changed | Whose it is tonight |
|---|---|---|
| `Shared/Look/Sheet`, `Icon` | The sign `Warm`, a piece of the bowl's picture | ui-designer |
| `Shared/Look/ModelPicture` | A model can be shown from any side, as large as it fits | ui-designer |
| `SurvivalSystem/…/_WarmthViewSetup/Bread`, `SurvivalSystem/SystemPackage/NeedLooks` | The dark shape, and large in Work mode at a PC | coder-c |
| `PartSystem/…/PartClientService/_ToolBoard`, `_Hud` | The model on the board, and the column beside the thermometer | coder-b |
| `EngineSystem/…/_EngineScreenSetup/init` | One word: the heater's sign | coder-d |

## Chosen while the developer slept

- **A dark shape for the eaten bread, and not a plate.** The tool board shows a missing tool in the same way. A plate was
  easy to read, too, but it would be a new thing in the look that you picked.
- **Back and Undo move, and not the thermometer.** So the two gauges are always in the same place at a PC.

## What was tried

Played in Studio on 27 December, in one file with the pull requests 173, 178, 181, 182 and 188: on a PC (1869 x 926), on a
phone with a notch (844 x 390) and on the smallest one (568 x 320, with a notch).

| What | Seen |
|---|---|
| Heater | Three warm waves, on the PC and on the smallest phone |
| Work mode at a wheel, on the PC | The thermometer and the bread stay large in their place, with Back and Undo beside them. The bolts turn as before |
| Work mode in a low window (1280 x 500) | The small gauges at the top, as on a phone. Nothing lies on anything |
| The tool board | The adjustable wrench with the red grip, the same as in the hand |
| The bread at 60, 38, 15 and 1 % | At each step a slice with a dark part where it is eaten |
