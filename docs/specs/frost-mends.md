# Two mends for the ice on the windscreen

Branch `frost-mends`, on top of `day-base-37`. Finds 4 and 5 of [the second play](second-play.md).

## What was wrong

- The page of the frost promised that the first drive is always clear. It meant the short way to the house. A new
  player stops the engine there, puts four wheels on for 5 to 10 minutes, and then their first way to the village was
  behind ice. The ice needs a warm engine to melt, which takes two and a half minutes, and by then the moose crosses
  the road. On the phone the van ran into it by day.
- A small phone shows only the first sentence of a warning in a car. The driver read "Windows frozen?" and not what
  helps.

## What you see now

- A van's windscreen freezes over only once its engine has been warm (60 °C). On the first day that is on the way to
  the village. So the ice comes after the first visit there, or on the next morning, and the way there is clear.
- The driver reads what to do in the first words: **"Ice: turn the heater up"**, and below it "It melts once the engine
  is warm". With the heater up already it says "The ice melts soon" and "The engine has to get warm first", because the
  heater's button would turn it down again.
- The words come one second after the engine starts, and no longer when the driver sits down. Before that there is no
  button for the heater. They wait while something else stands in their place, such as "Petrol is low".

Everything else about the ice stays as it was: when it grows, how much of the glass it covers, and how it melts.

## Where it is

| File | What |
|---|---|
| `SurvivalSystem/SystemPackage/WindscreenRules` | `step` takes a car without hours, and gives it 0 once its engine is warm |
| `SurvivalSystem/Implementation/_CabinSetup` | Asks the rule, where it looked at a running engine before |
| `EngineSystem/Implementation/_EngineViewSetup/WindscreenFrost` | The words, and when they come |

## Chosen while the developer slept

| Question | Chosen | Why |
|---|---|---|
| When does a new van get its first ice? | After its engine has been warm once | It needs no new number in the save, and nobody has to count drives. A new player warms the engine on the way to the village |
| What about a night before that first drive? | The glass is clear in the morning | "The first drive is clear, whenever that is" stays true |

## Specs

- `WindscreenRules`: a car whose engine was never warm stays clear for a whole night, and one that was warm freezes
  over in two hours.
- `WindscreenFrost`: the first sentence says what to do, and nobody is sent to a heater that is up already.

## Try it

1. Press **Play**, start the van, drive to the house, stop the engine and get out.
2. Wait three minutes, or put the wheels on. Sit down in the van again. The windscreen is clear.
3. Press **T** for the test panel, tap **Warm engine**, and start the engine. Stop it and get out. Wait three minutes
   again, or tap **Night** on the test panel. Now there is ice.
4. Start the engine. After a second you read "Ice: turn the heater up".
5. Press **H**, or tap **Heater**. Stop the engine and get out and in again. With the next start you read "The ice melts
   soon".

## What was tried

Played in Studio on a PC's screen:

- **Before the engine was ever warm** the glass stayed clear, also when the clock jumped to 23:00 and ran on until 3 in
  the morning.
- **After a warm engine**, with the engine off, a jump of the clock brought ice at once.
- **A start behind ice** said "Ice: turn the heater up" and "It melts once the engine is warm". With the heater up, and
  after getting in again, it said "The ice melts soon" and "The engine has to get warm first".

Not tried: these words on a small phone.
