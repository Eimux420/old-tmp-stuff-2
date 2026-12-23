--!strict

const DevToolsClientService = require(
	"@game/ServerScriptService/Modules/Systems/Tooling/DevToolsSystem/SystemPackage/DevToolsClientService"
)
const WarmthTest = require("./WarmthTest")

--[[
	The test panel's warmth buttons.
]]
local Module = {}

function Module:Init()
	for _, level in WarmthTest.Levels do
		DevToolsClientService:AddButton({
			Group = "Warmth",
			Text = `Warmth {level}%`,
			OnTap = function()
				DevToolsClientService:Send(WarmthTest.Command, tostring(level))
			end,
		})
	end
end

return Module
