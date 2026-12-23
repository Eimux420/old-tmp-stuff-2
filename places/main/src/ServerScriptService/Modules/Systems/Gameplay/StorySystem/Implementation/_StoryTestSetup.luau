--!strict

const DevToolsClientService = require(
	"@game/ServerScriptService/Modules/Systems/Tooling/DevToolsSystem/SystemPackage/DevToolsClientService"
)
const StoryTest = require("./StoryTest")

-- Puts the button that skips a goal on the test panel.
local Module = {}

function Module:Init()
	DevToolsClientService:AddButton({
		Group = "Notes",
		Text = "Next note",
		OnTap = function()
			DevToolsClientService:Send(StoryTest.NextNote)
		end,
	})
end

return Module
