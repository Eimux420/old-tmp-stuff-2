--!strict

const DevToolsClientService = require(
	"@game/ServerScriptService/Modules/Systems/Tooling/DevToolsSystem/SystemPackage/DevToolsClientService"
)
const MoneyTest = require("./MoneyTest")

--[[
	The test panel's money buttons.
]]
local Module = {}

local function addButton(text: string, amount: number)
	DevToolsClientService:AddButton({
		Group = "Money",
		Text = text,
		OnTap = function()
			DevToolsClientService:Send(MoneyTest.Command, tostring(amount))
		end,
	})
end

function Module:Init()
	addButton(`+ {MoneyTest.Gift} D`, MoneyTest.Gift)
	addButton("Take it all", 0)
end

return Module
