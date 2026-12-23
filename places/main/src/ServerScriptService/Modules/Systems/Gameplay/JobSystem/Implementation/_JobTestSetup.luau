--!strict

const DevToolsClientService = require(
	"@game/ServerScriptService/Modules/Systems/Tooling/DevToolsSystem/SystemPackage/DevToolsClientService"
)
const JobTest = require("./JobTest")

--[[
	The test panel's job button.
]]
local Module = {}

function Module:Init()
	DevToolsClientService:AddButton({
		Group = "Jobs",
		Text = JobTest.Text,
		OnTap = function()
			DevToolsClientService:Send(JobTest.Command)
		end,
	})
end

return Module
