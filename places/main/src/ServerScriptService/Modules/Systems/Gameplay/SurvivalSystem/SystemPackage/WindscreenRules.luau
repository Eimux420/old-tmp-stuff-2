--!strict

--[[
	How much of a car's windscreen is frozen over (file 01, section 12.4).

	What is kept of a windscreen is how many in-game hours it has stood in the
	frost. In the first one the glass is still too warm, so a short stop does
	nothing. In the second one the frost grows until it is as thick as it gets.

	Before its engine is warm for the first time, a car has no hours, and its glass
	stays clear however long it stands. A new player starts it for the short way to
	the house, and works on the farm for a while. Their first way to the village
	should not be behind ice.
]]
local Module = {}

-- As in CabinRules, which only the server has
export type Engine = {
	IsRunning: boolean,
	Temperature: number,
	-- Whether somebody has turned the heater up
	IsHeaterHigh: boolean?,
}

-- What went by since the last look: in-game hours, which jump over a night's
-- sleep, and real seconds
export type Passed = { Hours: number, Seconds: number }

-- On a car: the share of its windscreen that is covered, from 0 to Most. One
-- without it has clear glass.
Module.Attribute = "WindscreenFrost"
-- A driver always sees something of the road.
Module.Most = 0.6
-- The hours after which it gets no worse
Module.Longest = 2

const FIRST_FROST = 1
-- °C of the air
const FREEZES_AT, THAWS_ABOVE = -2, 0
-- °C of an engine that makes the heater blow warm
const HEATER_WARM_AT = 60
-- Real seconds in which a warm heater melts all of the frost, and in which one
-- that is turned up does
const CLEARS_IN, CLEARS_IN_HIGH = 60, 30

--[[
	The hours of a windscreen after some time, or nil for a car whose engine was never
	warm. Nobody's glass freezes over while they sit behind it.
]]
function Module.step(
	hours: number?,
	air: number,
	engine: Engine,
	isEmpty: boolean,
	passed: Passed
): number?
	const isWarm = engine.IsRunning and engine.Temperature >= HEATER_WARM_AT
	if hours == nil then
		return if isWarm then 0 else nil
	elseif isWarm then
		local seconds = if engine.IsHeaterHigh then CLEARS_IN_HIGH else CLEARS_IN
		return math.max(hours - passed.Seconds / seconds, 0)
	elseif air > THAWS_ABOVE then
		return math.max(hours - passed.Hours, 0)
	elseif air <= FREEZES_AT and isEmpty and not engine.IsRunning then
		return math.min(hours + passed.Hours, Module.Longest)
	end
	return hours
end

--[[
	The share of the glass that is covered after so many hours, in whole
	hundredths, because every new number goes to all the devices.
]]
function Module.cover(hours: number): number
	local part = math.clamp((hours - FIRST_FROST) / (Module.Longest - FIRST_FROST), 0, 1)
	return math.round(part * Module.Most * 100) / 100
end

return Module
