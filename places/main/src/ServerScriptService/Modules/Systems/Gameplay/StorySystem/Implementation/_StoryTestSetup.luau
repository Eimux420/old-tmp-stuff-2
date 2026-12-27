--!strict

const DevToolsClientService = require(
	"@game/ServerScriptService/Modules/Systems/Tooling/DevToolsSystem/SystemPackage/DevToolsClientService"
)
const StoryTest = require("./StoryTest")

-- Puts two buttons on the test panel: one skips a goal, and one shows the thank-you
-- card without a mark in the save.
local Module = {}

function Module:Init()
	DevToolsClientService:AddButton({
		Group = "Notes",
		Text = "Next note",
		OnTap = function()
			DevToolsClientService:Send(StoryTest.NextNote)
		end,
	})
	DevToolsClientService:AddButton({
		Group = "Notes",
		Text = "Thank-you card",
		OnTap = function()
			DevToolsClientService:Send(StoryTest.ThankYou)
		end,
	})
end

return Module
