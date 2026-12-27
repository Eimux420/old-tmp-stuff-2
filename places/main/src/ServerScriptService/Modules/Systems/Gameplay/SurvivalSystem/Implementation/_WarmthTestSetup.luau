--!strict

const DevToolsClientService = require(
	"@game/ServerScriptService/Modules/Systems/Tooling/DevToolsSystem/SystemPackage/DevToolsClientService"
)
const WarmthTest = require("./WarmthTest")

--[[
	The test panel's warmth and hunger buttons, the one for who is new, and those for
	the frost on a windscreen.
]]
local Module = {}

local function addButtons(command: string, levels: { number })
	for _, level in levels do
		DevToolsClientService:AddButton({
			Group = command,
			Text = `{command} {level}%`,
			OnTap = function()
				DevToolsClientService:Send(command, tostring(level))
			end,
		})
	end
end

function Module:Init()
	addButtons(WarmthTest.Command, WarmthTest.Levels)
	addButtons(WarmthTest.HungerCommand, WarmthTest.HungerLevels)
	DevToolsClientService:AddButton({
		Group = WarmthTest.HungerCommand,
		Text = "New player on, off",
		OnTap = function()
			DevToolsClientService:Send(WarmthTest.RookieCommand)
		end,
	})
	for _, state in WarmthTest.Windscreens do
		DevToolsClientService:AddButton({
			Group = WarmthTest.WindscreenCommand,
			Text = `{state.Name} windscreen`,
			OnTap = function()
				DevToolsClientService:Send(WarmthTest.WindscreenCommand, state.Name)
			end,
		})
	end
end

return Module
