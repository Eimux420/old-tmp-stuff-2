--!strict

--[[
	How cold it is in a barn, in °C. File 02, section 7.3, has the numbers. The
	garage heater comes later.
]]
local Module = {}

-- How much warmer than outside, with the big door shut and open
const SHUT = 6
const OPEN = 2

-- The part of the gap that closes every two seconds
const SHUT_PART = 0.011
const OPEN_PART = 0.05
const GAP_SECONDS = 2

function Module.new(outside: number): number
	return outside + SHUT
end

function Module.step(air: number, outside: number, isDoorOpen: boolean, seconds: number): number
	local target = outside + (if isDoorOpen then OPEN else SHUT)
	local part = if isDoorOpen then OPEN_PART else SHUT_PART
	return target + (air - target) * (1 - part) ^ (seconds / GAP_SECONDS)
end

return Module
