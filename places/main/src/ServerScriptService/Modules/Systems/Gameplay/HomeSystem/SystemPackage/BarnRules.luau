--!strict

--[[
	How cold it is in a barn, in °C. File 02, section 7.3, has the numbers, all
	but those of the work lamp. The garage heater comes later.
]]
local Module = {}

-- How much warmer than outside, with the big door shut and open
const SHUT = 6
const OPEN = 2

-- The part of the gap that closes every two seconds
const SHUT_PART = 0.011
const OPEN_PART = 0.05
const GAP_SECONDS = 2

-- The work lamp warms whoever is near it by so much, but never to more than the
-- air in which warmth stays as it is. To get warm you go to the stove.
const LAMP = 15
const LAMP_MOST = 10

function Module.new(outside: number): number
	return outside + SHUT
end

function Module.step(air: number, outside: number, isDoorOpen: boolean, seconds: number): number
	local target = outside + (if isDoorOpen then OPEN else SHUT)
	local part = if isDoorOpen then OPEN_PART else SHUT_PART
	return target + (air - target) * (1 - part) ^ (seconds / GAP_SECONDS)
end

--[[
	What the body meets in the barn, in °C, for Shared/Sim/Needs.
]]
function Module.exposure(air: number, isByLamp: boolean): number
	return if isByLamp then math.max(air, math.min(air + LAMP, LAMP_MOST)) else air
end

return Module
