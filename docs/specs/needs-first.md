# The rules for warmth and hunger

Branch `needs-first`, from `order-1`. The small shared pull request of order 4 in
`docs/game-design/07_phase_1.md`. It has only rules and a value. Nothing new shows in the game yet.

## For `warmth-stove` and `hunger-food`

`Modules/Shared/Sim/Needs.luau` has the bars and every number of file 02, sections 4 and 5, that Phase 1
needs. The server keeps one `Bars` for each player and steps it once a second:

```luau
local bars = Needs.forNewPlayer() -- or Needs.afterBreak(saved) for a player who comes back

bars = Needs.step(bars, {
	Exposure = Needs.outdoors(air, wind), -- or the air of the room, the barn or the cabin
	ClothingWarmth = 8, -- the starter clothes
	IsSprinting = true,
	IsRookie = playedMinutes < 45,
	Buffs = { "WarmDrink" },
}, 1)

if Needs.emptyBar(bars) then
	bars = Needs.afterFainting(bars) -- and the player wakes up at home
end
```

- `Needs.warmthStage(bars)` says Warm, Chilly, Shivering or Frostnip, for the frost on the screen and the sounds.
  `Needs.hungerStage(bars)` says Fed, Hungry or Starving.
- `Needs.effects(bars)` says what the low bars do: how fast the player walks, whether they can run, and how much
  longer bolts take.
- `Needs.warmthChange(bars, situation)` is the change in % a minute, for the arrows on the bar.
- `Needs.add(bars, { Hunger = 45, Warmth = 20 })` is food, a hot drink, or a button of the test panel.

How warm a room, the barn and a cabin are stays with the system that owns them. File 02, section 7.1 and 7.3, and
file 01, section 12.5 have those rules.

## For `kettu-on-blocks`

A vehicle has the new saved value `blk`: 1 while it stands on its blocks, 0 once it is let down
(`Shared/Data/PartValues.luau`).

## Chosen while the developer slept

- **A new player starts with 55% warmth.** Question 49 says about half. With 55 the screen is clear at first, and
  the frost comes in after about half a minute outdoors. So the player sees what the cold does.
- **After fainting both bars stand at 50% or more.** With only the empty one filled, a player who fainted from
  hunger in the cold could faint again a moment later.
- **With both bars empty it is the cold** that made the player faint.
- **Wet clothes, a crewmate's warmth and the sauna are left out.** Phase 1 has no water to fall into and no sauna.
  Each of them is one more line in the rules later.
- **Hunger below 10% does nothing extra.** The plan lets the player stop and hold their stomach then. That needs an
  animation.

## How it was tested

`Tests/Specs/Shared/Sim/Needs.spec.luau` compares the rules with the plan's own tables: how many minutes a full
bar lasts in three outfits, and how fast each warm place fills it.
