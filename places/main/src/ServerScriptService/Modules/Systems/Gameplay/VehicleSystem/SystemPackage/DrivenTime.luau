--!strict

-- km/h. A car slower than this stands, or is only being moved out of the way.
const LEAST_SPEED = 5

--[[
	How long somebody has really driven since they sat down at the wheel, in
	seconds. Standing with the engine on doesn't count.
]]
local Module = {}

--[[
	One step of dt seconds, with the speed in km/h.
]]
function Module.step(seconds: number, speed: number, dt: number): number
	return if speed >= LEAST_SPEED then seconds + dt else seconds
end

return Module
