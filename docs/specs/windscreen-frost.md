# Frost on the van's windscreen

Branch `windscreen-frost`, on top of `day-base-25`. Number 3 of the board's next pieces (file 01, section 12.4).

**Not finished.** Only the rule and its spec are built. The server doesn't use it yet, and nothing is drawn.

## The rule

`WindscreenRules` keeps one number for each windscreen: the in-game hours it has stood in the frost, from 0 to 2.

| | |
|---|---|
| Freezes | Air of -2 °C or colder, engine off, nobody in the van |
| First hour | The glass is still too warm, so nothing shows |
| Second hour | The frost grows to 60% of the glass, and never more |
| Melts | Engine running at 60 °C or more: all of it in 60 s, with the heater up in 30 s |
| Thaws | Air above 0 °C, so summer has no frost |

The hours come from the clock, so a night's sleep freezes the glass over in one step.

## Still to build

1. The server's step in `_CabinSetup`, which writes the attribute `WindscreenFrost` on the van. A van whose engine has
   not run yet stays clear, so the first drive is clear.
2. Two buttons on the test panel: frozen and clear.
3. The frost on the glass, for people who sit in that van, and a softer one for the view from behind.
4. One hint for a driver who sits down behind a frozen windscreen.

## Chosen while the developer slept

| Question | Chosen | Why |
|---|---|---|
| Does a short stop bring frost? | No, not in the first in-game hour (75 s by day) | A quick visit to the shop shouldn't cost a minute of waiting |
| Does the plan's one hour in snowfall count? | Not yet | In Phase 1 it always snows a little, so two hours would never happen |
| Is there a scraper? | Not tonight | It is a piece of its own |
