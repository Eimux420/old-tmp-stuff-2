# Halvor's notes

Branch `halvors-notes`, from `order-1`. The piece of the same name in `docs/game-design/07_phase_1.md`.

**So far there are only the rules, the save and the service, with their specs. Nothing shows in the game yet.** The paper
on the walls, the line on the screen, the button for the last note and the lesson of the first wheel come next.

## How it works

- `NoteCatalog` has the nine notes in their order: stove, wheels, shop, letters, parts, battery, motor, engine, supper.
  Each has its words, its place, the line on the screen and its **facts**: what has to be true before the next one comes.
- `NoteRules` finds the note of a farm and counts, such as "Wheels 2 of 4". A slot of the Kettu is a fact under its own
  id, so a wheel that comes off again counts back. A note that is done stays done.
- Work that somebody did before its note came counts too. Then that note is passed.
- `StoryDrawer` keeps the note and the facts in the farm's record, so a friend sees the same goal.
- `StoryServerService` is what other systems see.

## For the other coders

You don't have to call anything. This piece listens to the signals you have already:

| Fact | Signal | Branch |
| --- | --- | --- |
| `stove` | `HomeServerService.StoveLit` | `warmth-stove` |
| `wheel_fl` and every other slot | `PartServerService.SlotChanged`, then `IsTight` | `kettu-on-blocks` |
| `bought_battery_std`, `bought_oilpump`, `bought_headgasket` | `ShopServerService.Bought` | `order-1` |
| `letters` | needed from `starter-job`: a signal with the player once the last letter is delivered | not there yet |
| `motor` | needed from `seat-and-battery`: a signal with the farm once the box MOTOR is opened | not there yet |
| `food` | needed from the piece that sells food: the same `Bought` signal | not there yet |

**A goal that is not built yet never stops a player.** The game says which facts it can report, with
`StoryServerService:AddFacts`. A note doesn't wait for the others, and a note with only such facts is passed.

## Chosen while the developer slept

- **The last note** has no words in the plan. It says: "That is a good day's work. Go in and eat something warm." It hangs
  on the house door.
- **The two extra lines.** Note 5: "The driver's seat too. It is in the box SEATS." Note 12: "The camshaft goes in before
  the gasket."
- **Where they hang:** the stove and the last one on the house door, the letters and the parts on the job board, all the
  others on the barn wall.
- **Buying counts for good.** Whoever loses the battery on the way home doesn't go back to the note about the shop.

## What was tried

Type check, linter and format are clean. The specs run on GitHub only, because no Studio window was free.
