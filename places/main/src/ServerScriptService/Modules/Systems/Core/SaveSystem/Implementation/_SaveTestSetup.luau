--!strict

const DevToolsClientService = require(
	"@game/ServerScriptService/Modules/Systems/Tooling/DevToolsSystem/SystemPackage/DevToolsClientService"
)
const SaveTest = require("./SaveTest")

-- Puts the save system's button on the test panel.
local Module = {}

function Module:Init()
	DevToolsClientService:AddButton({
		Group = "Farm",
		Text = "Saving on, off",
		OnTap = function()
			DevToolsClientService:Send(SaveTest.Switch)
		end,
	})
end

return Module
