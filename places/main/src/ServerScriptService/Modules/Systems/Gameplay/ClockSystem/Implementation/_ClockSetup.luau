--!strict

const ClockServerService = require("../SystemPackage/ClockServerService")
const ClockTest = require("./ClockTest")
const DevToolsServerService = require(
	"@game/ServerScriptService/Modules/Systems/Tooling/DevToolsSystem/SystemPackage/DevToolsServerService"
)
const SeasonServerService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/SeasonSystem/SystemPackage/SeasonServerService"
)

--[[
	Phase 1 is one long winter in which it always snows a little. The map sets
	the season.
]]
local Module = {}

function Module:Init()
	SeasonServerService:SetWeather("Wet")
	DevToolsServerService:On(ClockTest.Command, function(_player: Player, args: string?)
		local hour = tonumber(args)
		-- Not a number fails both comparisons.
		if hour and hour >= 0 and hour <= 24 then
			SeasonServerService:SetHour(nil)
			ClockServerService:MoveTo(hour)
		end
	end)
end

return Module
