--!strict

const ClockSharedService = require("../SystemPackage/ClockSharedService")
const ClockTest = require("./ClockTest")
const DevToolsClientService = require(
	"@game/ServerScriptService/Modules/Systems/Tooling/DevToolsSystem/SystemPackage/DevToolsClientService"
)
const SeasonClientService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/SeasonSystem/SystemPackage/SeasonClientService"
)
const SeasonSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/SeasonSystem/SystemPackage/SeasonSharedService"
)
const StreetLamps = require("@self/StreetLamps")

--[[
	Lets the sky and the street lamps follow the server's clock on this
	player's device, and adds the clock to the test panel.
]]
local Module = {}

local function getLine(): string
	local now = ClockSharedService:Read()
	return string.format(
		"%s, day %d, %02d:%02d, %.0f °C",
		now.Weekday,
		now.Day,
		now.Hour,
		now.Minute,
		ClockSharedService:GetAir()
	)
end

function Module:Init()
	SeasonSharedService:FollowClock(function()
		return ClockSharedService:GetHour()
	end)
	DevToolsClientService:AddLine(getLine)
	for _, time in ClockTest.Hours do
		DevToolsClientService:AddButton({
			Group = "Time",
			Text = time.Name,
			OnTap = function()
				DevToolsClientService:Send(ClockTest.Command, tostring(time.Hour))
			end,
		})
	end
end

function Module:Start()
	SeasonClientService:SetOn(true)
	StreetLamps.start()
end

return Module
