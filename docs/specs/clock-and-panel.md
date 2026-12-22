# Clock and test panel

Branch `clock-and-panel`, on top of `phase-1-shared-2`. Order 2 of Phase 1. **So far only the clock's rules
are here.** Nothing in the game uses them yet, and you can't see anything new.

## The rules

They are in `ClockSystem/SystemPackage/ClockRules.luau`. The numbers come from file 02, sections 2 and 3.1.

| Rule | Value |
|---|---|
| A new server opens at | 07:30 on a Monday |
| An hour from 06:00 to 22:00 | 75 real seconds |
| An hour from 22:00 to 06:00 | 37.5 real seconds |
| A whole day | 25 real minutes |
| Dawn, day, dusk, night | from 07:00, 08:30, 15:30 and 17:00 |
| Street lamps | on from 15:30 to 08:30 |
| Air | coldest at 05:00 with -15 °C, warmest at 13:00 with -7 °C |

`nextTime` gives the next 07:00, for deliveries.

## Chosen while the developer slept

- **The same temperatures every day.** File 02 also moves each day by up to 3 degrees. Phase 1 promises -15 to
  -7 °C, so that waits until the weather changes.
- **The season isn't in the clock's rules.** `SeasonSystem` from `season-test` answers "which season is it?",
  and there should be only one place that does. The clock will tell it to stay winter.
- **The blue night isn't here either.** The sky of `season-test` already draws a night that is blue and not
  black. The clock only has to give it the hour.

## Still to do, once `grey-map` is joined in

- The clock itself: the server keeps the moment and the devices work out the time in between.
- The sky, the street lamps and the snow follow it.
- The test panel.

## How it was tested

Specs only. The times in them were counted by hand from the table in file 02.
