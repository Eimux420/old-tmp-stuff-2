--!strict

const ClockRules = require("./ClockRules")
const ClockSharedService = require("./ClockSharedService")

--[[
	Sets the server's clock. It goes on by itself.
]]
local Module = setmetatable({}, ClockSharedService)
Module.__index = Module

local function show(moment: number)
	local zero = workspace:GetServerTimeNow() - ClockRules.secondsBetween(0, moment)
	workspace:SetAttribute(ClockSharedService.ZeroAttribute, zero)
end

--[[
	Moves the clock on to the next time it shows this hour, from 0 to 24. It
	never goes back, because what waits for a morning counts on that.
]]
function Module:MoveTo(hour: number)
	show(ClockRules.nextTime(ClockSharedService:GetMoment(), hour))
end

function Module:Init()
	show(ClockRules.Opening)
end

return Module
