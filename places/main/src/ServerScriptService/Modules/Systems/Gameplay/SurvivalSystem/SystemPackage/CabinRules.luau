--!strict

--[[
	How warm it is in the cabin of a car, in °C. File 01, section 12.5, has the
	numbers. The heater blows the engine's own warmth, so it can do nothing for a
	cold engine.
]]
local Module = {}

export type Engine = {
	IsRunning: boolean,
	-- °C
	Temperature: number,
}

const HEATER_WARM_AT = 60
-- What a running engine gives before its heater is warm
const COLD_HEATER = 3

-- The part of the gap that closes in a second
const WARMING = 0.1
const COOLING = 0.01

local function targetOf(outside: number, engine: Engine, warmValue: number): number
	if not engine.IsRunning then
		return outside
	end
	local lukewarm = outside + COLD_HEATER
	return if engine.Temperature >= HEATER_WARM_AT then math.max(warmValue, lukewarm) else lukewarm
end

--[[
	The cabin some seconds later. warmValue is where a warm heater of this car
	brings it: 20 °C in the van.
]]
function Module.step(
	air: number,
	outside: number,
	engine: Engine,
	warmValue: number,
	seconds: number
): number
	local target = targetOf(outside, engine, warmValue)
	local part = if target > air then WARMING else COOLING
	return target + (air - target) * (1 - part) ^ seconds
end

return Module
