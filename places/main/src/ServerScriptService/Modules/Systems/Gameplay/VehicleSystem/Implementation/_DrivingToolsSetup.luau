--!strict

const DevToolsClientService = require(
	"@game/ServerScriptService/Modules/Systems/Tooling/DevToolsSystem/SystemPackage/DevToolsClientService"
)
const VehicleClientService = require("../SystemPackage/VehicleClientService")

--[[
	The test panel's button for the grips, the setup and the last stop on the
	driving screen. They are off until somebody turns them on.
]]
local Module = {}

function Module:Init()
	DevToolsClientService:AddButton({
		Group = "Driving",
		Text = "Driving tools",
		OnTap = function()
			VehicleClientService:SwitchTestTools()
		end,
	})
end

return Module
