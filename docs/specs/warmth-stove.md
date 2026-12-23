# Warmth, frost and the stove

Branch `warmth-stove`, from `order-1`. Order 4 in `docs/game-design/07_phase_1.md`. The rules of the bar come
from `needs-first`.

## What a player can do

1. Stand outside. The bar at the top left falls. Below 50% frost grows in from the edges of the screen, and below
   35% you shiver, which the others see too.
2. Go into the house and press "Light the stove". A log goes from the woodbox into the stove, and the room is warm
   after about a minute. Beside the stove it is warm at once.
3. Watch the bar climb and the frost melt. For three seconds the edges glow orange.
4. Press "Add a log" for two more minutes each. Six logs fit in.
5. Sit in the van. It gets warm once the engine has 60 °C.
6. Stay out until the bar is empty. The screen fades to white, and you wake up at home beside the stove, with half of
   the bar. What you held lies beside you. The van stands at the gate again with its load, unless somebody sits in it
   or a friend is nearer to it than to the farm. They need it to come home.

## How warm it is where

| Place | Air | How fast |
|---|---|---|
| Outdoors | The air of the clock. There is no wind before the weather comes | |
| House with a fire | 22 °C | From 8 °C in about a minute |
| House without | 4 °C above outside | From 22 °C to below 10 °C in about 2 minutes 20 seconds at -20 °C, three times as fast with the door open |
| Within 6 studs of the front of a burning stove | 15 °C more than the room | At once |
| Mirja's shop, and the two houses in the village with an open door | 18 °C | Always. That is 9% a minute, half as fast as in your own warm house |
| Barn | 6 °C above outside | With the big door open it falls to 2 °C above |
| Barn, within 24 studs of the work lamp | 15 °C more than the barn, but at most 10 °C | At once. The Kettu and the wheels at the wall are in it |
| Van, engine running | 3 °C above outside, and 20 °C once the engine has 60 °C | About 20 seconds |
| Van, engine off | Outside | From 20 °C to below 0 °C in about 80 seconds at -20 °C |

- The woodbox has 10 logs when the farm loads, and again at six every morning.
- A house is not in the save. It starts at 8 °C, with the stove out.
- The bars are in the player's drawer `needs`, with the seconds played. A new player starts with 55%, and somebody who
  comes back has a full bar. For the first 45 minutes of play you lose 30% less warmth.
- Whoever faints is in the state `Down` until they wake up. No key and no button works behind the white screen, Work mode
  and the list of a box close, a bolt that turns stops at its last step, and the server drops every request.
- With frostnip you walk slower and can't run, until you are above 50% again.
- On the way down the screen says two things in words: when you start to shiver, that a stove or a running van helps, and
  at frostnip, why you can't run. Each comes once, until you were above 50% again.

## For the other systems

```luau
SurvivalServerService:AddShelter(function(player, body) return air end) -- or nil when they aren't in it
SurvivalServerService:Give(player, { Warmth = 20 }) -- a hot drink
SurvivalServerService:GetBars(player) -- for Needs.effects, such as slower bolts
SurvivalServerService.Fainted:Connect(function(player, need) end)
HomeServerService.StoveLit:Connect(function(farmId, player) end)
HomeServerService:GetHouse(farmId) -- { Air, Fire, Logs }
```

`hunger-food` takes out the line in `SurvivalServerService` that keeps hunger where it is, and puts its bar beside
this one.

## Test panel

The group "Warmth" sets the bar to 100%, 52%, 30% or 1%.

## Chosen while the developer slept

- **Nobody gets hungry yet.** There is nothing to eat before `hunger-food`.
- **The work lamp warms.** Four wheels with the big door open cost a new player about 40%, so many froze over their
  first job. The lamp isn't in file 02. With it they lose about 5% a minute at -20 °C and not 10%. It never fills the
  bar, so the stove and the garage heater still matter.
- **The bar has no number and no time left.** File 02 has a time below 25%. The arrows and the frost already say it, and
  the bar is as small as a finger.
- **The frost is drawn from thin lines.** A real picture of frost would have to be uploaded, and that waits for your
  yes.
- **Everybody wakes up on the one farm there is,** visitors too. `two-farms` changes one function.
- **The Kettu has no warm cabin yet.** It has no engine and no right door. Its numbers are one line in `_CabinSetup`.
- **The stages make no sound yet.** They come with `sounds`.
- **Running doesn't warm you.** It would be 2% a minute, too little to notice.

## How it was tested

Specs for the house, the barn and the cabin against the plan's own numbers, the woodbox in the morning, a player's bar
with a real save, frostnip, fainting and coming back. Played in Studio: the frost at 30%, 12% and 1%, shivering, lighting
the stove with a tap, warming up beside it, the barn, the van's heater, "Leave and come back", and the screen of an
iPhone 13. Fainting in the village in the driver's seat and in the passenger seat, sitting down again while the screen
turned white: you wake up beside the stove, and the van stands at the gate. Fainting on foot with a battery in the
hands: it lies three studs from you beside the stove, and the save has it there.

In the barn with the door open for a minute, at -13 °C outside: 2% a minute at the Kettu and at the wheels, 7% beside the
boxes, 8% in the yard. After fainting twice in the yard, looking away from the house, the camera looks at the stove.
The ceiling around the chimney is still while the camera moves.

Not tried: two players, a real phone, and a whole cold start and drive until the heater blows warm (only with "Warm
engine").

## Not in this piece

- The garage heater, the better stove, matches, wet clothes and wind.
- Coming back within a minute also fills the bar, because the save doesn't know how long you were away.
