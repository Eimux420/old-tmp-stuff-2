# Frost on the van's windscreen

Branch `windscreen-frost`, on top of `day-base-28`. Number 3 of the board's next pieces (file 01, section 12.4).

## What you see now

- A van that stood in the cold for two in-game hours, or overnight, has ice on its windscreen. Whoever sits in it sees
  the ice on the glass, with a clear part before the driver and one before the passenger.
- A warm engine melts it from the bottom edge up in a minute. With the heater turned up it takes half a minute.
- From behind the van (the key V) thinner ice lies round the screen, so that view is no way round it.
- A driver who starts the engine behind a frozen windscreen reads once: "Ice: turn the heater up. It melts once the
  engine is warm."
- The first drive is always clear, and so is the first way to the village ([frost-mends](frost-mends.md)).

## The rule

`WindscreenRules` keeps one number for each windscreen: the in-game hours it has stood in the frost, from 0 to 2.

| | |
|---|---|
| Freezes | Air of -2 °C or colder, engine off, nobody in the van |
| First hour (75 seconds by day) | The glass is still too warm, so nothing shows |
| Second hour | The ice grows to 60% of the glass, and never more |
| Melts | Engine running at 60 °C or more: all of it in 60 seconds, with the heater up in 30 |
| Thaws | Air above 0 °C, so summer has no ice |

The hours come from the clock, so a night's sleep freezes the glass over in one step.

## How it works

- `_CabinSetup` looks once a second and writes `WindscreenFrost` on the van: how much of the glass is covered, from 0 to
  0.6 in hundredths. A van gets its number when its engine is warm for the first time, so a new one stays clear until
  then.
- `FrostPatches` says where the ice lies. It is 132 soft patches, and each one is there once more of the glass is
  covered than its own share. So one number gives the whole picture, the same for everybody.
- `WindscreenFrost` draws them on `FrostPane`, an unseen part right behind the glass that `buildStandInValko` makes. The
  dials, the choke and the key stand before it, so they are as easy to read as ever.
- The patches are a puff of smoke that every device has. No picture was made, and nothing was uploaded.
- The ice is as bright as the sky behind it, white by day and blue at night. In the light inside the van it looked like
  dirt.
- The player's own frost looks different: blue needles from the edges of the screen.

## Chosen while the developer slept

| Question | Chosen | Why |
|---|---|---|
| Does a short stop bring ice? | No, not in the first in-game hour | A quick visit to the shop shouldn't cost a minute of waiting |
| Does the plan's one hour in snowfall count? | Not yet | In Phase 1 it always snows a little, so two hours would never happen |
| Does it freeze while somebody sits in the van? | No | The plan says parked, and nobody's view should close while they look |
| Who sees the ice? | Only people in that van | From outside, it would need a second picture on the front of the glass |
| How does the driver see enough to drive? | The clear part reaches a little above the horizon | The plan covers 60% at most, and doesn't say which |
| Is there a scraper? | Not tonight | It is a piece of its own |
| Does a saved farm remember the ice? | No | Everybody starts at the gate with a clear van |

## Specs

- `WindscreenRules`: when it freezes, melts and thaws, a night in one step, and never more than 60%.
- `FrostPatches`: the share that is covered, the clear parts before the eyes, and melting from the bottom up.
- `WindscreenFrost`: the pane is there, unseen, on the plain van and on the finished one.

## Try it

1. Press **Play**, start the van, and drive a little.
2. Press **T** for the test panel and tap **Frozen windscreen**. The ice comes within two seconds.
3. Press **V** to look from behind, and **V** again.
4. Tap **Warm engine** on the panel, close it, and start the engine. The ice melts from the bottom up in a minute.
5. Do it again and press **H** for the heater. It takes half a minute.
6. Without the panel: once the engine is warm, stop it, get out, and wait two and a half minutes. Then sit down again.

## What was tried

Played in Studio on 27 December, by one player.

- **The first drive** is clear.
- **The real way:** the engine ran once, was stopped, and nobody was in the van. Nothing showed for 75 seconds. Then the
  ice grew, and after 150 seconds it covered 60%. When the clock jumped ahead, as after a night's sleep, it came in one
  step.
- **Melting:** with a warm engine the ice went from the bottom edge up in 60 seconds. With the heater up it went twice as
  fast.
- **Every view:** the driver, the passenger, the box in the back, and from behind the van, by day and at night with the
  lights on. The driver and the passenger both see the road through their clear part.
- **A small phone (568 x 320):** the same, and the hint fits.
- **The hint** comes once each time the driver sits down, and not again when the glass freezes while they sit. Its
  words and its moment are new since [frost-mends](frost-mends.md).
- **Looking around** with the right mouse button works over the ice, and the ice doesn't take a finger's touch.
- No script errors.

The play changed one thing: the ice was too dark at first, so it gets the light of the sky now.

Not tried: two players in one van, a real phone, a controller, and a real night's sleep with the van outside.
