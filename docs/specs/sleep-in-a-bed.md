# Sleep in a bed

Branch `sleep-in-a-bed`, on top of `day-base-27`. The developer saw four beds and could not use one: "why 4 beds, there is no
story that I have something".

## What the player does

1. It is evening, 18:00 or later. The player goes to a bed and taps **Sleep** (E, or the button on a phone).
2. They lie down on it and look into the room through their own eyes, also when they walk with the view from behind. Alone on
   the server, the screen gets dark after two seconds.
3. The dark screen shows the time and the day, and the clock on it runs on to "06:00, Tuesday".
4. They stand at the foot of their bed and look to the doorway of the room, as when they come back to their farm. The woodbox
   is full.

With other players on the server the night waits for all of them. The one in bed reads "1 of 2 in bed. The night goes by
when everybody sleeps. Jump to get up." A jump gets them up, with the jump button on a phone too. The others read "Anna is in
bed. The night goes by when everybody sleeps." When the morning comes by itself, everybody in bed gets up.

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
| `HomeSystem/SystemPackage/SleepRules.luau`, new | When one may sleep and until when, and the words. No Roblox in it |
| `HomeSystem/SystemPackage/HomeServerService.luau` | `PassTime`: moves every house through the night and gives the air of each |
| `HomeSystem/Implementation/_SleepSetup.luau`, new | The button at each bed, who lies where, and the night when all are in bed |
| `HomeSystem/Implementation/_SleepBodySetup.luau`, new | The sleeper's own device: the lying body, its eyes, and getting up |
| `HomeSystem/Implementation/_SleepViewSetup.luau`, new | The dark screen with the clock on it |
| `HomeSystem/Implementation/SleepSigns.luau`, new | The names of the two attributes that a device reads |
| `HomeSystem/Implementation/BedPlaces.luau`, new | Where one lies in a bed, and where one stands who gets up from it, with the doorway in view |
| `HomeSystem/Implementation/turnCameraAsync.luau`, new | Turns a player's camera. It was a part of `_WakeLookSetup.luau`, which still turns it to the stove after fainting |
| `SurvivalSystem/SystemPackage/SurvivalServerService.luau` | `Sleep`: moves the bars of one player through the night. Only this service changes them |
| `ArrivalSystem/Implementation/_ArrivalSetup.luau` | It takes the place at the foot of a bed from `BedPlaces`, so coming home and waking up end at the same one |

- Each bed gets a hidden `Seat` on its mattress. Roblox's own way of sitting then does the rest: jumping gets up on every
  device, and everybody sees who lies there. It can't be touched, so nobody lies down by jumping on a bed.
- The seat bends the knees. The sleeper's own device plays Roblox's standing pose over that, so they lie flat, and everybody
  sees it.
- The sleeper's own device also puts them on their feet at the foot of the bed, at once when they leave the seat. A body that
  leaves a seat while it lies swings up so fast that it can fall over. On a device that hung for 0.9 seconds just then it
  fell in 3 of 6 tries, and in none of 7 since.
- The server writes two attributes: on a player that the night goes by, and on the seat where one stands who gets up. The
  device follows them. The lines go through `HudServerService`. So there is no new remote.
- Nothing is saved.

## Chosen while the developer slept

| Question | Chosen | Why |
|---|---|---|
| File 02 (2.1) says "Sleep never skips time, because 8 players share the clock" | The night goes by only when everybody on the server is in bed | It keeps the reason of that rule: nobody loses their evening because of somebody else |
| Question 45 keeps sleep out of Phase 1 | A small sleep, without the energy bar and without naps | The developer asked for "sleeping in a bed" in their own words on 27 December, after that question was settled. Nothing else needs it, so it can also go again |
| Whose bed? | Any free bed of the farm | A crew sorts that out by itself, and Halvor's paper says which room is the owner's |
| "You wake up looking at the stove" (the board) | At the foot of the bed, looking to the doorway | Since the house has rooms, a wall stands between the beds and the stove. From the pillow of the blue bed one sees it through the doorway |
| From when? | 18:00 | It is dark from 17:00, and the last errands of a day still fit before |

## How it is tested

Specs: `SleepRules.spec` (hours, the next morning, the words), `BedPlaces.spec` (the doorway that somebody at a bed looks to),
`HomeServerService.spec` (the night of two farms, with a fire that goes out in it) and `SurvivalServerService.spec` (hunger,
warmth, and that nobody faints in their sleep).

Played in Studio on 27 December 2026:

- Whole nights from 22:00 and 23:00. With three logs the stove still burned in the morning and the room had 22 °C. With one it
  was out, and the room had 9 °C. Both times warmth went from 55 to 100 and hunger from 100 to 91, and the woodbox was full.
- "Too early to sleep", "Too cold to sleep", a jump out of bed, and the morning that comes by itself.
- With the view from behind, which comes back after getting up. On a small phone screen (568 x 320) with its buttons.
- Coming home beside the bed with "Leave and come back", and waking up at the stove after fainting.

**Not tried:** two real players and a real phone. The lines for a crew were seen on a server that was told of a second player.

Not in this piece: energy, naps on the sofa or in the car, a storm that wakes somebody, and an engine that cools overnight.
