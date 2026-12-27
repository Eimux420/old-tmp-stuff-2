# "You are hungry" comes once

Branch `hungry-once`, from `day-base-38`. Find 6 of the second play (`second-play.md`).

## What was wrong

The red tape "You are hungry" comes at 40 % and is only for new players. One slice of rye bread brings 12 %, which lasts for
3 and a half minutes. Then the same tape came back. In the second play that was four times in eleven minutes, though the
player ate a slice each time.

## What the player gets

| The tape | Comes | Comes again |
|---|---|---|
| You are hungry (new players) | At 40 % | Only after hunger was over 60 %. Before, over 40 % |
| You are very hungry. You walk slower | At 20 % | Only after hunger was over 40 %. Before, over 20 % |
| You are about to faint | At 7 %, until they eat | Each time, as before |

- Two slices of bread or a meat pie are enough to be over the line.
- Whoever eats while a tape is there has understood it, also when they saw it for only two seconds.
- Somebody who was very hungry and eats a slice no longer reads "You are hungry" right after it.
- The slice of bread on the screen and the pulse are as before, so a hungry player still sees it all the time.

It is all in `SurvivalSystem/SystemPackage/HungerWarnings`. Each step has a number more, `AgainOver`.

## Chosen while the developer slept

| Question | Chosen | Why |
|---|---|---|
| Only once in a whole game? | No, again after they have eaten well | Somebody who ate a lot forgets it over 6 minutes, and it costs 12 seconds |
| The second tape as well? | Yes | It had the same fault, 20 % lower |

## How it was tried

In Studio, alone, on a PC on 27 December 2026, with the buttons of the test panel and a real **B**.

| What was done | What the red tape said |
|---|---|
| Hunger 100%, then 30% | You are hungry |
| One slice of bread | Nothing |
| Hunger 30% again | Nothing |
| Hunger 100%, then 30% | You are hungry |
| Hunger 100%, then 15% | You are very hungry |
| One slice, which brings 24 % | Nothing for 18 seconds |

Not tried: a whole day of play. A spec counts the minutes instead: three slices, 216 seconds each, and no tape.

## Try it

1. Press Play and get out of the van with **X**. Press **T** and then **Hunger 30%**. The red tape says "You are hungry". If it
   doesn't, press **New player on, off** once.
2. Press **B**. You eat a slice of the bread in your bag, and the tape goes.
3. Press **T** and **Hunger 30%** again. The tape doesn't come back, because you know it.
4. Press **Hunger 100%** and then **Hunger 30%**. Now it comes again.
5. Press **Hunger 100%** and then **Hunger 15%**, and press **B** once. "You are hungry" does not come after "You are very hungry".
