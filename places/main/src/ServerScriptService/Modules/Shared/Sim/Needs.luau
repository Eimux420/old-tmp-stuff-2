--!strict

--[[
	The rules for the bars a player has to look after (file 02, sections 4 and
	5): how fast the cold drains warmth and a warm room brings it back, how fast
	hunger comes, and what a low bar does to the player.

	A bar runs from 0, empty, to 100. The server steps the bars about once a
	second, and a player's device only shows them. Thirst and energy come in
	Phase 2.
]]
local Module = {}

export type Need = "Warmth" | "Hunger"

export type Bars = {
	Warmth: number,
	Hunger: number, -- 100 is full, 0 is starved
	-- Seconds in a row in which warmth was low enough for frostnip.
	FrostSeconds: number,
	-- Stays on until the player is really warm again, not only a little.
	IsFrostnipped: boolean,
}

export type Buff = "WarmDrink" | "WellFed"

-- Where the player is and what they do.
export type Situation = {
	-- What the body meets, in °C: Module.outdoors, or the air of a room, the
	-- barn or a cabin.
	Exposure: number,
	-- 8 in the starter clothes and 25 in full winter gear. It is also the
	-- minutes that a full bar lasts at -15 °C without wind.
	ClothingWarmth: number,
	IsSprinting: boolean?,
	-- Chopping, shovelling or pushing a car.
	IsWorkingHard: boolean?,
	-- In their first 45 minutes of all play.
	IsRookie: boolean?,
	Buffs: { Buff }?,
	-- How fast warmth and hunger are lost, in percent of the plan. 100 without
	-- them.
	ColdPercent: number?,
	HungerPercent: number?,
}

export type WarmthStage = "Warm" | "Chilly" | "Shivering" | "Frostnip"
export type HungerStage = "Fed" | "Hungry" | "Starving"

-- What the low bars do to the player.
export type Effects = {
	-- Multiplies how fast the player walks.
	Speed: number,
	CanSprint: boolean,
	-- Bolts and tools take this many times as long.
	WorkTime: number,
}

const FULL = 100
const MINUTE = 60

const CHILL_PER_WIND = 0.8
const MOST_CHILL = 16

-- The bar stays as it is between these two.
const COLD_BELOW, WARM_ABOVE = 10, 15
const LOSS_PER_DEGREE = 4
const GAIN_PER_DEGREE = 3
const MOST_GAIN = 80
const HARD_WORK_HEAT = 5
const SPRINT_HEAT = 2

const HUNGRY_LOSS = 1.1
const ROOKIE_LOSS = 0.7
const BUFF_CUTS: { [string]: number } = {
	WarmDrink = 0.5,
	WellFed = 0.15,
}
const MOST_CUT = 0.6

const CHILLY, SHIVERING, FROSTY = 50, 35, 15
const FROSTNIP_SECONDS = 10
const HUNGRY, STARVING = 40, 20

const HUNGER_MINUTES = 30
const HARD_WORK_HUNGER = 1.5
const SPRINT_HUNGER = 1.25
const SHIVERING_HUNGER = 1.5

const NEW_PLAYER_WARMTH, NEW_PLAYER_HUNGER = 55, 75
const RESTED_HUNGER = 60
const AFTER_FAINTING = 50

local function makeBars(warmth: number, hunger: number): Bars
	return { Warmth = warmth, Hunger = hunger, FrostSeconds = 0, IsFrostnipped = false }
end

--[[
	The bars of somebody who has never played. Warmth starts just above the
	first frost on the screen, so the cold is felt in the first minutes. Hunger
	starts just above the first bite in the slice on the screen, so they see what
	their first bread does.
]]
function Module.forNewPlayer(): Bars
	return makeBars(NEW_PLAYER_WARMTH, NEW_PLAYER_HUNGER)
end

--[[
	The bars of a player who comes back another time. They have slept and
	eaten something meanwhile.
]]
function Module.afterBreak(bars: Bars): Bars
	return makeBars(FULL, math.max(bars.Hunger, RESTED_HUNGER))
end

--[[
	The bars of a player who fainted and wakes up at home. The other bar comes
	up too, or they could faint again a moment later.
]]
function Module.afterFainting(bars: Bars): Bars
	return makeBars(math.max(bars.Warmth, AFTER_FAINTING), math.max(bars.Hunger, AFTER_FAINTING))
end

--[[
	What the body meets outdoors, in °C. The wind is in metres a second, as it
	blows where the player is: a forest stops half of it.
]]
function Module.outdoors(air: number, wind: number): number
	return air - math.min(CHILL_PER_WIND * wind, MOST_CHILL)
end

function Module.warmthStage(bars: Bars): WarmthStage
	if bars.IsFrostnipped then
		return "Frostnip"
	elseif bars.Warmth < SHIVERING then
		return "Shivering"
	end
	return if bars.Warmth < CHILLY then "Chilly" else "Warm"
end

function Module.hungerStage(bars: Bars): HungerStage
	if bars.Hunger < STARVING then
		return "Starving"
	end
	return if bars.Hunger < HUNGRY then "Hungry" else "Fed"
end

local function buffCut(buffs: { Buff }?): number
	if not buffs then
		return 0
	end
	local cut = 0
	for _, buff in buffs do
		cut += BUFF_CUTS[buff]
	end
	return math.min(cut, MOST_CUT)
end

--[[
	How fast warmth changes, in % a minute: below 0 in the cold, above 0 in a
	warm room.
]]
function Module.warmthChange(bars: Bars, situation: Situation): number
	local gain = math.max(situation.Exposure - WARM_ABOVE, 0) * GAIN_PER_DEGREE
	local loss = math.max(COLD_BELOW - situation.Exposure, 0)
		* LOSS_PER_DEGREE
		/ situation.ClothingWarmth
		* (1 - buffCut(situation.Buffs))
	if bars.Hunger < HUNGRY then
		loss *= HUNGRY_LOSS
	end
	if situation.IsRookie then
		loss *= ROOKIE_LOSS
	end
	local bodyHeat = (if situation.IsWorkingHard then HARD_WORK_HEAT else 0)
		+ (if situation.IsSprinting then SPRINT_HEAT else 0)
	local change = math.min(gain, MOST_GAIN) - loss + bodyHeat
	return if change < 0 then change * (situation.ColdPercent or FULL) / FULL else change
end

--[[
	How fast hunger changes, in % a minute. Only food brings it up again.
]]
function Module.hungerChange(bars: Bars, situation: Situation): number
	local change = -FULL / HUNGER_MINUTES
	if situation.IsWorkingHard then
		change *= HARD_WORK_HUNGER
	end
	if situation.IsSprinting then
		change *= SPRINT_HUNGER
	end
	if bars.Warmth < SHIVERING then
		change *= SHIVERING_HUNGER
	end
	return change * (situation.HungerPercent or FULL) / FULL
end

-- Frostnip comes after some seconds of deep cold, and goes only when the
-- player is warm again.
local function withFrostnip(bars: Bars, seconds: number): Bars
	bars.FrostSeconds = if bars.Warmth < FROSTY then bars.FrostSeconds + seconds else 0
	if bars.FrostSeconds >= FROSTNIP_SECONDS then
		bars.IsFrostnipped = true
	elseif bars.Warmth > CHILLY then
		bars.IsFrostnipped = false
	end
	return bars
end

--[[
	The bars after some more seconds in one situation. It takes the change at
	the start of them for all of them, so a step should be about a second.
]]
function Module.step(bars: Bars, situation: Situation, seconds: number): Bars
	local minutes = seconds / MINUTE
	return withFrostnip({
		Warmth = math.clamp(bars.Warmth + Module.warmthChange(bars, situation) * minutes, 0, FULL),
		Hunger = math.clamp(bars.Hunger + Module.hungerChange(bars, situation) * minutes, 0, FULL),
		FrostSeconds = bars.FrostSeconds,
		IsFrostnipped = bars.IsFrostnipped,
	}, seconds)
end

--[[
	The bars after food, a hot drink or a button of the test panel. Below 0
	takes away.
]]
function Module.add(bars: Bars, gains: { Warmth: number?, Hunger: number? }): Bars
	return withFrostnip({
		Warmth = math.clamp(bars.Warmth + (gains.Warmth or 0), 0, FULL),
		Hunger = math.clamp(bars.Hunger + (gains.Hunger or 0), 0, FULL),
		FrostSeconds = bars.FrostSeconds,
		IsFrostnipped = bars.IsFrostnipped,
	}, 0)
end

--[[
	The bar that is empty, so the player faints. With both empty it is the cold.
]]
function Module.emptyBar(bars: Bars): Need?
	if bars.Warmth <= 0 then
		return "Warmth"
	end
	return if bars.Hunger <= 0 then "Hunger" else nil
end

function Module.effects(bars: Bars): Effects
	local stage = Module.warmthStage(bars)
	local isFrostnipped = stage == "Frostnip"
	local speed = if isFrostnipped then 0.8 else 1
	if Module.hungerStage(bars) == "Starving" then
		speed *= 0.85
	end
	return {
		Speed = speed,
		CanSprint = not isFrostnipped,
		WorkTime = if isFrostnipped then 1.6 elseif stage == "Shivering" then 1.3 else 1,
	}
end

return Module
