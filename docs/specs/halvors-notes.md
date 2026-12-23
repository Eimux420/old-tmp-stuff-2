# Halvor's notes

Branch `halvors-notes`, from `order-1`. The piece of the same name in `docs/game-design/07_phase_1.md`.

**Not played yet.** The papers, the line at the top, the card and the button are built, but nobody has seen them in Studio.
The tool refused to open a window (see `docs/specs/van-fixes.md`). **Still missing:** the lesson of the first wheel and the
facts of the Kettu's slots. Both need `PartServerService.SlotChanged` from `kettu-on-blocks`. Until then the notes about
the wheels, the box MOTOR and the engine are passed by themselves, and so is the letters' one.

## How it works

- `NoteCatalog` has the nine notes in their order: stove, wheels, shop, letters, parts, battery, motor, engine, supper.
  Each has its words, its place, the line on the screen and its **facts**: what has to be true before the next one comes.
- `NoteRules` finds the note of a farm and counts, such as "Wheels 2 of 4". A slot of the Kettu is a fact under its own
  id, so a wheel that comes off again counts back. A note that is done stays done.
- Work that somebody did before its note came counts too. Then that note is passed.
- `StoryDrawer` keeps the note and the facts in the farm's record, so a friend sees the same goal.
- `StoryServerService` is what other systems see.
- `NotePapers` hangs the paper up: beside the house door, on the back wall of the barn, or on the job board. **Read** opens
  the card.
- `_StoryViewSetup` shows the goal in the line at the top, and the card. The button **Note** (key N, right on the D-pad)
  stands under View and shows the card again. It is blue while there is a note that the player didn't read.

## For the other coders

You don't have to call anything. This piece listens to the signals you have already:

| Fact | Signal | Branch |
| --- | --- | --- |
| `stove` | `HomeServerService.StoveLit` | `order-1`, connected |
| `wheel_fl` and the other slots that a note names | `PartServerService.SlotChanged`, then `IsTight` | `kettu-on-blocks` |
| `bought_battery_std`, `bought_oilpump`, `bought_headgasket` | `ShopServerService.Bought` | `order-1`, connected |
| `letters` | needed from `starter-job`: a signal with the player once the last letter is delivered | not there yet |
| `motor` | needed from `seat-and-battery`: a signal with the farm once the box MOTOR is opened | not there yet |
| `food` | needed from the piece that sells food: the same `Bought` signal | not there yet |

**A goal that is not built yet never stops a player.** The game says which facts it can report, with
`StoryServerService:AddFacts`. A note doesn't wait for the others, and a note with only such facts is passed.

The test panel has **Next note** under "Notes". It goes on to the next note, whatever the goal says.

## What has to be played

1. The goal "Light the stove" stands at the top, and the paper hangs beside the house door. **Read** opens the card.
2. N closes the card and opens it again. On the phone the button **Note** stands under View and covers nothing.
3. Lighting the stove brings the next goal at once, and the paper on the barn's back wall can be read over the Kettu.
4. **Next note** on the panel, until the last one. The papers on the job board hang straight, and in front of the board.
5. "Leave and come back" on the panel. The same note hangs there again, and only once.
6. A reset while the card is open. The card goes away, and the player can walk.

## Chosen while the developer slept

- **The last note** has no words in the plan. It says: "That is a good day's work. Go in and eat something warm." It hangs
  on the house door.
- **The two extra lines.** Note 5: "The driver's seat too. It is in the box SEATS." Note 12: "The camshaft goes in before
  the gasket."
- **Where they hang:** the stove and the last one on the house door, the letters and the parts on the job board, all the
  others on the barn wall.
- **The barn's paper hangs inside on the back wall**, because somebody looks there who opens the doors, and an open door
  would cover a paper beside it.
- **A guest sees the goal of the farm that stands**, and what they buy counts there. Crews come later.
- **The card stops the player**, as everything does that is read. N, a tap on the card or the button closes it.
- **Buying counts for good.** Whoever loses the battery on the way home doesn't go back to the note about the shop.

## What was tried

Type check, linter and format are clean. The specs run on GitHub only, because no Studio window was free.
