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
	-- Whether the driver has turned the heater up
	IsHeaterHigh: boolean?,
}

const HEATER_WARM_AT = 60
-- What a running engine gives before its heater is warm
const COLD_HEATER = 3
-- How much warmer than usual a warm heater makes the cabin once it is turned up
const HIGH_HEATER = 4

-- The part of the gap that closes in a second
const WARMING = 0.1
const HIGH_WARMING = 0.2
const COOLING = 0.01

local function targetOf(outside: number, engine: Engine, warmValue: number): number
	if not engine.IsRunning then
		return outside
	end
	local lukewarm = outside + COLD_HEATER
	if engine.Temperature < HEATER_WARM_AT then
		return lukewarm
	end
	local warmest = if engine.IsHeaterHigh then warmValue + HIGH_HEATER else warmValue
	return math.max(warmest, lukewarm)
end

--[[
	The cabin some seconds later. warmValue is where a warm heater of this car
	brings it: 20 °C in the van. Turned up, it gets there twice as fast and then a
	bit warmer still.
]]
function Module.step(
	air: number,
	outside: number,
	engine: Engine,
	warmValue: number,
	seconds: number
): number
	local target = targetOf(outside, engine, warmValue)
	local warming = if engine.IsHeaterHigh then HIGH_WARMING else WARMING
	local part = if target > air then warming else COOLING
	return target + (air - target) * (1 - part) ^ seconds
end

return Module
