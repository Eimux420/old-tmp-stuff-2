# Clock and test panel

Branch `clock-and-panel`, on top of `order-1`. Order 2 of Phase 1.

## What it does

- **The server has a clock.** A new server opens at 07:30 on a Monday. The sky, the light and the street lamps
  follow it on every device.
- **It snows a little all the time**, and the season stays winter.
- **A test panel**, behind the button "Test" at the top right, or the key **T**. On foot the game holds the mouse, and
  while the panel is open it lets go of it. Only the owner of the game sees the button, and everybody
  in Studio.

| Rule | Value |
|---|---|
| An hour from 06:00 to 22:00 | 75 real seconds |
| An hour from 22:00 to 06:00 | 37.5 real seconds |
| A whole day | 25 real minutes |
| Dawn, day, dusk, night | from 07:00, 08:30, 15:30 and 17:00 |
| Street lamps | on from 15:30 to 08:30 |
| Air | coldest at 05:00 with -15 °C, warmest at 13:00 with -7 °C |

The numbers come from file 02, sections 2 and 3.1.

## The panel

| Part | What it does |
|---|---|
| Two lines at the top | Pictures a second and memory, then the day, the time and the air |
| Go to | Village, Farm 1, Farm 2, Old tests |
| Test boxes | Puts 1,000 more boxes in the air around you, for `phone-day`. Up to 10,000. "None" takes them all away |
| Time | Dawn (07:30), Day (12:00), Dusk (16:00), Night (23:00), for everybody on the server |

In Studio the memory is that of Studio with the game in it. Only a published place shows the game's own.

## For the other systems

```lua
ClockSharedService:GetHour()      -- 0 to 24, on both sides
ClockSharedService:Read()         -- { Day, Weekday, Hour, Minute }
ClockSharedService:GetAir()       -- °C outside
ClockSharedService:AreLampsOn()
ClockRules.nextTime(moment, 7)    -- the next 07:00, for deliveries
```

A system puts its own buttons on the panel from its own folder. In the Init of its module for the players'
devices:

```lua
DevToolsClientService:AddButton({ Group = "Engine", Text = "Warm engine", OnTap = function()
	DevToolsClientService:Send("EngineWarm")
end })
```

And in the Init of its module on the server:

```lua
DevToolsServerService:On("EngineWarm", function(player, args) ... end)
```

The server runs it only for a developer. `OnFromAnybody` hears every player's device, for a report. `DevToolsClientService:AddLine(read)` adds a line of text at the top.

## How it is built

- The server keeps one number, the server time at which the clock showed the first midnight. Every device works
  out the time from it, so nothing has to be sent again.
- The clock never goes back. "Dawn" at noon means the dawn of the next day.
- The sky is the one of the season test (`SeasonSystem`). It asks the clock for the hour. The season test can hold
  the hour and turn the year while somebody is on its map. Once the last one has left, the sky goes back to the
  clock, to winter and to snow.
- The `Dev` message to the server belongs to `DevToolsSystem` now, which hands each command to its owner.

## Chosen while the developer slept

- **No buttons for Roblox's two light styles.** Studio refuses it: "The current thread cannot write
  'LightingStyle' (lacking capability PluginOrOpenCloud)". A game can't change its style while it runs. So file
  04, section 8.4 is wrong where it says a script can set Soft on a weak phone. To compare them, see below.
- **The same temperatures every day.** File 02 also moves each day by up to 3 degrees. Phase 1 promises -15 to
  -7 °C, so that waits until the weather changes.
- **The night and the snow look as in the season test.** Both are easy to change: `WinterNight` in `SeasonLook`,
  and `Rate` of the snow in `SeasonWeather`.
- **The windows glow by day too.** They belong to the map.

## How it was tried

In Studio, in the joined game: the village at dawn, day, dusk and night. The way to Farm 1 and the old tests.
1,000 boxes and none. The season test, there and back. The panel on a simulated iPhone 13. It ran at 60 pictures a
second on the PC, and the only red line was the one about the light style.

The review came after that. So these are not tried in Studio: leaving the season test without its button, and "Go
to" from the seat of a car. The first has specs for its rule.

Also not tried: a real phone, two players, a published place, and the buttons Farm 2 and Village.

## To compare the light styles by hand

1. Stop Play. In the Explorer, click **Lighting**.
2. In the Properties, set **LightingStyle** to **Soft**.
3. Press Play and look. Then set it back to **Realistic**.
