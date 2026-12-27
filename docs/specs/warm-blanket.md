# A blanket for a night without a fire

Branch `warm-blanket`, from `day-base-38`. It mends find 10 of the second play (`docs/specs/second-play.md`): you sleep without
a fire and wake up freezing.

## What was wrong

A bed takes you as long as the room isn't below 0 °C. With the stove out the room cools all night, down to -3 to -8 °C, and
your warmth went down with it, to 20 at worst. So the first thing of the new day was the red "You are freezing". Nothing had
said that before.

## What you see now

- **Under the blanket your warmth stops at 50.** That is just before the first frost on the screen. If you were colder when you
  lay down, you stay as you were.
- **The button at the bed says "Sleep" and, in small, "the stove is out"** while there is no fire. That is from 18:00 to 06:00,
  when a bed takes you. Light the stove and the small words go away.
- In the morning the room is as cold as before, and the small red "cold" under the thermometer says so. You have about 2
  minutes to light the stove until the big red warning comes.

| To bed at | Room | Warmth then | In the morning before | Now |
|---|---|---|---|---|
| 18:00 | 15 °C | 55 | 20 | 50 |
| 18:00 | 10 °C | 75 | 26 | 50 |
| 22:00 | 5 °C | 55 | 30 | 50 |
| 22:00 | 5 °C | 40 | 20 | 40 |
| 22:00 | 10 °C | 75 | 59 | 59 |

The numbers are for the stove out, the door shut and a player after their first 45 minutes. New ones cool more slowly.

## How

- `SurvivalServerService:Sleep` has a floor of its own for each bar: 50 for warmth, and 20 for hunger as before.
- `SleepRules.note` has the small words, and `_SleepSetup` puts them on the beds of each farm once a second.
- Nothing is saved, and there is no new remote.

## Chosen while the developer slept

- **A blanket, and no "Light the stove first".** The plan lets people sleep in a room from 0 to 10 °C (file 02, section 4.5). A
  refusal below 10 °C would also not be enough: the first line of the table begins at 15 °C. And with an empty woodbox nobody
  could sleep at all.
- **The small words too.** The blanket alone would hide why the house is cold in the morning.
- **No small words in summer.** The house is warm then without a fire (file 06, section 5.3).
- **"Too cold to sleep. Light the stove." stays** for a room below 0 °C, as the plan says.

## Left open

In a room below 0 °C the bed says "Light the stove", also when the woodbox is empty and new logs come only in the morning.
Then nobody can sleep in that house until 06:00.

## How it was tried

Played alone in Studio on 27 December, on a computer screen and as an iPhone 7. I set the hour, the air of the room and the
warmth by hand.

- To bed at 18:03, stove out, room 10 °C, warmth 55. Up at 06:00 with 50, in a room of -6 °C. "You are freezing" came 140
  seconds later.
- To bed at 20:26 with a tap on the phone, room 10 °C, warmth 63. Up with 50 as well.
- The small words came at 18:00, went away within a second after a log was on the fire, and were not there by day.
- Below 0 °C the bed refused as before.

Not tried: two players, and a real phone.
