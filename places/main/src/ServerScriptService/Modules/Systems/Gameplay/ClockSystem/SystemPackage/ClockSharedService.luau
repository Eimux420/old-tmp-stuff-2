--!strict

const ClockRules = require("./ClockRules")

-- The server time at which the clock showed the midnight before day 1. All
-- the rest follows from it, so the server never has to send the time again.
const ZERO = "ClockZero"

--[[
	What the server's clock shows, on both sides. The server moves it
	(ClockServerService).
]]
local Module = {}
Module.__index = Module

Module.ZeroAttribute = ZERO

--[[
	The moment now, as ClockRules counts it.
]]
function Module:GetMoment(): number
	local zero = workspace:GetAttribute(ZERO)
	if typeof(zero) ~= "number" then
		return ClockRules.Opening
	end
	return ClockRules.after(0, workspace:GetServerTimeNow() - zero)
end

-- The hour of the day, from 0 to 24.
function Module:GetHour(): number
	return Module:GetMoment() % 24
end

function Module:Read(): ClockRules.Reading
	return ClockRules.read(Module:GetMoment())
end

-- How cold it is outside, in °C.
function Module:GetAir(): number
	return ClockRules.airAt(Module:GetMoment())
end

function Module:AreLampsOn(): boolean
	return ClockRules.areLampsOn(Module:GetMoment())
end

return Module
