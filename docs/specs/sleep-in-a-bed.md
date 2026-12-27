# Sleep in a bed

Branch `sleep-in-a-bed`, on top of `day-base-23`. The developer saw four beds and could not use one: "why 4 beds, there is no
story that I have something".

## What the player does

1. It is evening, 18:00 or later. The player goes to a bed and taps **Sleep** (E, or the button on a phone).
2. They lie down on it. Alone on the server, the screen gets dark after two seconds.
3. The dark screen says the time and the day: "06:00, Tuesday".
4. They stand at the foot of their bed and look into the room, as when they come back to their farm. The woodbox is full.

With other players on the server the night waits for all of them. The one in bed reads "1 of 2 in bed. The night goes by
when everybody sleeps." and "Jump to get up." Jumping, or E once more, gets them up.

## When a bed says no

| When | Words |
|---|---|
| From 06:00 to 18:00 | "Too early to sleep. Come back after 18:00." |
| The room is below 0 °C (file 02, 4.5) | "Too cold to sleep. Light the stove." |
| Somebody lies in it | "Somebody sleeps in this bed." |

With full hands there is no button, as at every other thing.

## What a night does

The night takes as many seconds as it would have taken awake: 300 from 22:00, 600 from 18:00.

- **The stove burns on**, and the room cools once it is out. Three logs last from 22:00 until the morning. So it is worth it
  to put logs in before going to bed.
- **Warmth** follows the air of the room, by the same rules as awake.
- **Hunger** goes down half as fast (file 02, 4.2).
- **Nobody faints in their sleep.** A bar that would fall below 20 stops there, and one that was lower stays as it was.
- The clock moves with `ClockServerService:MoveTo(6)`, as the test panel does it. What waits for a morning, such as new logs
  and a delivery, comes as on every morning.
- The other farm's house gets the same seconds, because the clock is one for the whole server.

## How it is made

| File | What |
|---|---|
| `HomeSystem/SystemPackage/SleepRules.luau`, new | When one may sleep, and what a night does to a house and to a body. No Roblox in it |
| `HomeSystem/SystemPackage/HomeServerService.luau` | `PassTime`: moves every house through the night and gives the air of each |
| `HomeSystem/Implementation/_SleepSetup.luau`, new | The button at each bed, who lies where, and the night when all are in bed |
| `HomeSystem/Implementation/SleepSigns.luau`, new | The names of the two attributes on a player that their device reads |
| `HomeSystem/Implementation/_SleepViewSetup.luau`, new | The lying body, the line for the one who waits, and the dark screen |
| `SurvivalSystem/SystemPackage/SurvivalServerService.luau` | `Sleep`: moves the bars of one player through the night. Only this service changes them |
| `ArrivalSystem/Implementation/_ArrivalSetup.luau`, new `placeAtBed.luau` | The place at the foot of a bed, for coming home and for waking up |

- Each bed gets a hidden `Seat` on its mattress. Roblox's own way of sitting then does the rest: jumping gets up on every
  device, and everybody sees who lies there. It can't be touched, so nobody lies down by jumping on a bed.
- The server writes two attributes on the player, and the device follows them. So there is no new remote.
- Nothing is saved.

## Chosen while the developer slept

| Question | Chosen | Why |
|---|---|---|
| File 02 (2.1) says "Sleep never skips time, because 8 players share the clock" | The night goes by only when everybody on the server is in bed | It keeps the reason of that rule: nobody loses their evening because of somebody else |
| Question 45 keeps sleep out of Phase 1 | A small sleep, without the energy bar and without naps | The developer missed a use for the beds and asked for ideas that polish the game. When they don't want it, this pull request stays closed and nothing else needs it |
| Whose bed? | Any free bed of the farm | A crew sorts that out by itself, and Halvor's paper says which room is the owner's |
| "You wake up looking at the stove" (the board) | At the foot of the bed, looking into the room | Since the house has rooms, a wall stands between the beds and the stove |
| From when? | 18:00 | It is dark from 17:00, and the last errands of a day still fit before |

## How it is tested

Specs: `SleepRules.spec` (hours, cold, the fire that ends in the night, hunger, nobody faints), `HomeServerService.spec` (the
night of two farms) and `SurvivalServerService.spec` (the bars of one player).

Not in this piece: energy, naps on the sofa or in the car, a storm that wakes somebody, and an engine that cools overnight.
