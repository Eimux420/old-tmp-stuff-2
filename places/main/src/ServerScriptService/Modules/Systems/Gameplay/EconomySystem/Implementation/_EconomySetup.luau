--!strict

const DevToolsServerService = require(
	"@game/ServerScriptService/Modules/Systems/Tooling/DevToolsSystem/SystemPackage/DevToolsServerService"
)
const EconomyServerService = require("../SystemPackage/EconomyServerService")
const MoneyDrawer = require("./MoneyDrawer")
const MoneyTest = require("./MoneyTest")

--[[
	Tells the economy where a player's money is kept, and does what the test
	panel's money buttons ask for.
]]
local Module = {}

local function onMoneyTest(player: Player, args: string?)
	local amount = tonumber(args)
	if amount and amount == MoneyTest.Gift then
		EconomyServerService:Earn(player, amount)
	elseif amount == 0 then
		local cash = EconomyServerService:GetCash(player)
		if cash and cash > 0 then
			EconomyServerService:TryPay(player, cash)
		end
	end
end

function Module:Init()
	EconomyServerService:Use(MoneyDrawer)
	DevToolsServerService:On(MoneyTest.Command, onMoneyTest)
end

return Module
