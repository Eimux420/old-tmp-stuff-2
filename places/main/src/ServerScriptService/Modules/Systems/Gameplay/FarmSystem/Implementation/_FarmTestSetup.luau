--!strict

const DevToolsClientService = require(
	"@game/ServerScriptService/Modules/Systems/Tooling/DevToolsSystem/SystemPackage/DevToolsClientService"
)
const FarmTest = require("./FarmTest")

const GROUP = "Farm"

-- Puts the farm's buttons on the test panel.
local Module = {}

local function addButton(text: string, command: string)
	DevToolsClientService:AddButton({
		Group = GROUP,
		Text = text,
		OnTap = function()
			DevToolsClientService:Send(command)
		end,
	})
end

function Module:Init()
	addButton("Leave and come back", FarmTest.ComeBack)
	addButton("Van home", FarmTest.VanHome)
	addButton("Barn", FarmTest.ToBarn)
	addButton("Pump, gasket", FarmTest.EngineParts)
end

return Module
