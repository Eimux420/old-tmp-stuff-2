--!strict

const DevToolsClientService = require(
	"@game/ServerScriptService/Modules/Systems/Tooling/DevToolsSystem/SystemPackage/DevToolsClientService"
)
const JobTest = require("./JobTest")

--[[
	The test panel's job buttons.
]]
local Module = {}

function Module:Init()
	for _, button in { JobTest.NewWork, JobTest.LettersDone } do
		DevToolsClientService:AddButton({
			Group = "Jobs",
			Text = button.Text,
			OnTap = function()
				DevToolsClientService:Send(button.Command)
			end,
		})
	end
end

return Module
