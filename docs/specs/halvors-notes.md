# Halvor's notes

Branch `halvors-notes`, from `order-1`. The piece of the same name in `docs/game-design/07_phase_1.md`.

The notes about the box MOTOR and the engine are passed by themselves until the game can see them. Since `notes-facts` the
letters, the battery and the seat count.

## How it works

- `NoteCatalog` has the nine notes in their order: stove, wheels, shop, letters, parts, battery, motor, engine, supper.
  Each has its words, its place, the line on the screen and its **facts**: what has to be true before the next one comes.
- `NoteRules` finds the note of a farm and counts, such as "Wheels 2 of 4". A slot of the Kettu is a fact under its own
  id, so a wheel that comes off again counts back. A note that is done stays done.
- Work that somebody did before its note came counts too. Then that note is passed.
- The first wheel comes with a **lesson**: "Step 1 of 3: Take a wheel from the barn wall", then put it on the Kettu, then
  work on its bolts. It stands where the goal stands, for each player by what they hold. The first tight wheel ends it.
  A new player reads it in two short lines (`goal-says-where.md`).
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
| `wheel_fl`, `wheel_fr`, `wheel_rl`, `wheel_rr` | `PartServerService.SlotChanged`, then `IsTight` | `order-1`, connected |
| `battery`, `seat_d` | the same signal, and the battery has to give power | `notes-facts`, connected |
| the engine's six slots | the same signal, on the engine stand | not there yet |
| `bought_battery_std`, `bought_oilpump`, `bought_headgasket` | `ShopServerService.Bought` | `order-1`, connected |
| `letters` | `JobServerService.Paid` | `notes-facts`, connected |
| `motor` | needed from `seat-and-battery`: a signal with the farm once the box MOTOR is opened | not there yet |
| `food` | needed from the piece that sells food: the same `Bought` signal | not there yet |

**A goal that is not built yet never stops a player.** The game says which facts it can report, with
`StoryServerService:AddFacts`. A note doesn't wait for the others, and a note with only such facts is passed.

The test panel has **Next note** under "Notes". It goes on to the next note, whatever the goal says.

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
- **The card stops the player**, as everything does that is read. N, E, a tap on the card or the button closes it.
- **Buying counts for good.** Whoever loses the battery on the way home doesn't go back to the note about the shop.

## What was tried

One review, with six findings, all worked in. Played in Studio, alone, with keys on a big screen and with taps on a
Galaxy A06 screen:

- The goal stands at the top from the first picture. **Read** at the house door opens the card. N, a tap on the card and
  the button **Note** work, and the button covers nothing on the phone.
- The stove, lit with its own button while the barn stood open, brought the next note at once. Its paper hung flat on the
  back wall. The Kettu hid it, so now it hangs beside the car.
- The goal counted "Pump and gasket 1 of 2", and the paper on the job board could be read. For this I only fired the
  shop's signal and bought nothing at the counter.
- After "Leave and come back" the same goal stood there with its count, and one paper hung there, not two.
- A reset with the card open: the card went away, and the player could walk.
- The last note takes the goal off the screen.
- The lesson went from step 1 to 2 with a wheel in the hands, and to 3 once it was fitted. The first tight wheel ended it,
  and the goal said "Wheels 1 of 4". After the fourth came the note about the shop. "Leave and come back" after the third
  wheel lost nothing. A script moved the player and turned the nuts, through the same functions as the buttons.

In Studio's Edit mode all specs pass but one, "cargo places leave the van with the one who moves it" of `hands-cargo`. On
GitHub it passes. It asks who owns the van's physics.

Not tried: the lesson with your own hands, what the goal says when somebody loosens a wheel again (only a spec), a real phone, a gamepad, a second player as a guest, and buying the parts at Mirja's counter.
