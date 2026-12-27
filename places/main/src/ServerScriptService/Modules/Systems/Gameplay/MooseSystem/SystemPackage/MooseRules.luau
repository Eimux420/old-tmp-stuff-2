--!strict

const MooseCatalog = require("./MooseCatalog")

-- Seconds that the moose looks at a car that doesn't come, before it goes anyway
const MOST_LOOKING = 25
-- Seconds before something in its way before it turns round
const TURN_AFTER = 10
-- Seconds before something in its way until it is gone, when it can't turn either
const GIVE_UP = 60

--[[
	How a moose crosses a road, step by step. The server runs it. A crossing changes
	in place.
]]
local Module = {}

export type Crossing = {
	-- Studs from the middle of the road. It begins below 0 and ends above.
	Off: number,
	-- 1 while it goes across, and -1 when it goes back
	Facing: number,
	IsWalking: boolean,
	-- It has looked at the road, and goes across now.
	HasLooked: boolean,
	IsTouched: boolean,
	ShakeSeconds: number,
	LookedSeconds: number,
	-- Since it last walked, and in all, with something in its way
	BlockedSeconds: number,
	AllBlockedSeconds: number,
}

-- What is around the moose now
export type Sight = {
	-- Seconds until the next car is there, or math.huge when none comes
	Arrival: number,
	-- A car touches it.
	IsTouched: boolean,
	-- A car or a person stands right before it.
	IsBlocked: boolean,
	-- Nothing is so near that it would push it by turning.
	CanTurn: boolean,
}

function Module.new(): Crossing
	return {
		Off = -MooseCatalog.Start,
		Facing = 1,
		IsWalking = false,
		HasLooked = false,
		IsTouched = false,
		ShakeSeconds = 0,
		LookedSeconds = 0,
		BlockedSeconds = 0,
		AllBlockedSeconds = 0,
	}
end

-- Whether it stands this time. It says why by what it counts.
local function hasToStand(crossing: Crossing, sight: Sight, dt: number): boolean
	if sight.IsTouched and not crossing.IsTouched then
		crossing.ShakeSeconds = MooseCatalog.ShakeSeconds
	end
	crossing.IsTouched = sight.IsTouched
	if crossing.ShakeSeconds > 0 then
		crossing.ShakeSeconds = math.max(crossing.ShakeSeconds - dt, 0)
		return true
	end
	if sight.IsBlocked then
		crossing.BlockedSeconds += dt
		crossing.AllBlockedSeconds += dt
		if crossing.BlockedSeconds >= TURN_AFTER and sight.CanTurn then
			crossing.Facing = -crossing.Facing
			crossing.HasLooked = true
			crossing.BlockedSeconds = 0
		end
		return true
	end
	crossing.BlockedSeconds = 0
	if not crossing.HasLooked and crossing.Off >= -MooseCatalog.Edge then
		crossing.LookedSeconds += dt
		crossing.HasLooked = sight.Arrival <= MooseCatalog.GoSeconds
			or crossing.LookedSeconds >= MOST_LOOKING
		return not crossing.HasLooked
	end
	return false
end

--[[
	Goes on by dt seconds. Answers whether the moose is gone, back in the forest.
]]
function Module.step(crossing: Crossing, sight: Sight, dt: number): boolean
	crossing.IsWalking = not hasToStand(crossing, sight, dt)
	if crossing.IsWalking then
		crossing.Off += crossing.Facing * MooseCatalog.Speed * dt
	end
	return crossing.Off * crossing.Facing >= MooseCatalog.Start
		or crossing.AllBlockedSeconds >= GIVE_UP
end

return Module
